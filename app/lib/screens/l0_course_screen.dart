import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/pane.dart';
import '../core/platform.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../services/achievements.dart';
import '../services/ko_reading.dart';
import '../services/learner_prefs.dart';
import '../services/script_sync.dart';
import '../services/dialogue_audio.dart';
import '../services/usage.dart';
import '../widgets/l0_map.dart';

/// L0 — 자주 쓰는 문장 200개, 하루 20문장 × 10일(사용자 12-02 「L0는 리뷰없이 바로 게시」, 베트남어앱 L0 과정과 같은 틀).
/// 2일째부터 맨 위에 **누적 복습**(전날까지 배운 문장 플래시카드: 한국어 뜻 → 뒤집기 → 아는 문장만 체크).
/// 달성률은 낮아도 그대로 보여 주고 칭찬만 한다. 무료. 소리 = 녹음(음성 목록 `l0_day<날>` 을 문장 글자로 찾음)이 있으면 녹음, 없으면 기기 TTS.
/// 자료 `assets/data/sentences/ar_l0_sentences.json`(원고 ../data/review/l0/, 만들기 ../tools/freq/l0_coverage_ar.py).
class L0Item {
  final String id, ar, rd, ko;
  final int day; // 1부터 — 녹음 찾기(음성 목록 episode `l0_day<날>`)
  const L0Item(this.id, this.ar, this.rd, this.ko, this.day);
}

class L0Data {
  static const perDay = 20;
  static const asset = 'assets/data/sentences/ar_l0_sentences.json';
  static const _kDone = 'l0_done_days', _kRate = 'l0_review_rate';

  /// [female] 이면 말하는 이가 여자일 때 달라지는 문장을 여자판(`ar_f`·`rd_f`)으로.
  static List<L0Item> parse(String raw, {bool female = false}) => [
        for (final (i, x) in [
          for (final s in (jsonDecode(raw) as Map<String, dynamic>)['sets'] as List)
            ...((s as Map<String, dynamic>)['sentences'] as List).cast<Map<String, dynamic>>()
        ].indexed)
          L0Item(x['id'] as String, (female ? x['ar_f'] : null) as String? ?? x['ar'] as String,
              (female ? x['rd_f'] : null) as String? ?? x['rd'] as String? ?? '', x['ko'] as String? ?? '', i ~/ perDay + 1),
      ];

  static Future<List<L0Item>> load() async =>
      parse(await ScriptSync.instance.load(asset.substring('assets/data/'.length)), female: LearnerPrefs.gender.value == 'female');   // 서버 원고가 새것이면 그것(없으면 앱 안 것)

  static int days(int n) => (n / perDay).ceil();

  /// 날(20문장 묶음)마다 동네 지도의 장소(assets/data/map_places.json id) — 그날 문장이 가장 자주 쓰일 곳(uk 12-13 「주제별 지도」).
  /// 1 첫 인사 → 공원 · 2 원하는 것·필요한 것 → 구멍가게 · 3 어디·왜 묻기 → 버스 정류장 · 4 말하기·알기 → 학교 · 5 오고 가기 → 지하철역
  /// 6 어떡하지·도와줘 → 병원 · 7 가족·집 → 우리 집 · 8 기분·감정 → 찻집 · 9 초대·핑계 → 회사 · 10 다시 만나기·같이 가기 → 식당
  static const dayPlace = ['park', 'store', 'bus', 'school', 'subway', 'hospital', 'home', 'cafe', 'office', 'restaurant'];
  static String placeOf(int day) => day >= 1 && day <= dayPlace.length ? dayPlace[day - 1] : '';
  static List<L0Item> ofDay(List<L0Item> all, int day) => all.skip((day - 1) * perDay).take(perDay).toList();

  /// 누적 복습 = 전날까지 배운 문장 전부.
  static List<L0Item> reviewFor(List<L0Item> all, int day) => all.take((day - 1) * perDay).toList();

  static Future<Set<int>> doneDays() async =>
      ((await Prefs.getInstance()).getStringList(_kDone) ?? const []).map(int.parse).toSet();

  static Future<void> markDone(int day) async {
    final p = await Prefs.getInstance();
    final s = (p.getStringList(_kDone) ?? <String>[]).toSet()..add('$day');
    await p.setStringList(_kDone, s.toList());
    Achieve.changed(); // 달성률
  }

  /// 날마다 마지막 누적 복습 달성률(%). 없으면 빈 칸.
  static Future<Map<int, int>> rates() async {
    final raw = (await Prefs.getInstance()).getString(_kRate);
    if (raw == null) return {};
    return (jsonDecode(raw) as Map<String, dynamic>).map((k, v) => MapEntry(int.parse(k), (v as num).toInt()));
  }

  static Future<void> saveRate(int day, int pct) async {
    final m = await rates()..[day] = pct;
    await (await Prefs.getInstance()).setString(_kRate, jsonEncode(m.map((k, v) => MapEntry('$k', v))));
    Achieve.touch(); // 누적 복습도 공부한 날
  }

  static String praise(int pct) => pct >= 80 ? tr('아주 좋아요! 거의 다 기억하고 있어요') : pct >= 50 ? tr('잘하고 있어요. 절반 넘게 기억했어요') : tr('해낸 것만으로 충분해요. 내일 또 만나요');
}

/// 날 목록.
class L0CourseScreen extends StatefulWidget {
  const L0CourseScreen({super.key});
  @override
  State<L0CourseScreen> createState() => _L0CourseScreenState();
}

class _L0CourseScreenState extends State<L0CourseScreen> {
  List<L0Item>? _all;
  Set<int> _done = {};
  Map<int, int> _rates = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await L0Data.load();
    final done = await L0Data.doneDays();
    final rates = await L0Data.rates();
    if (mounted) setState(() { _all = all; _done = done; _rates = rates; });
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(tr('L0 자주 쓰는 문장'))),
      body: all == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)), children: [
              Text(tr('이집트 사람들이 정말 많이 쓰는 문장이에요. 하루 20문장, 둘째 날부터는 앞에서 배운 문장을 먼저 복습해요.'),
                  style: const TextStyle(fontSize: 13, color: AppColors.sumiLight, height: 1.5)),
              const SizedBox(height: 4),
              Text(trf('{0}/{1}일 마침', [_done.length, L0Data.days(all.length)]), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              const SizedBox(height: 12),
              _map(all),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                child: Text(tr('장소를 누르면 그곳의 상황이 펼쳐져요'), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              ),
              const SizedBox(height: 14),
              for (var d = 1; d <= L0Data.days(all.length); d++) _dayTile(all, d),
            ]),
    );
  }

  /// 동네 지도 — 장소 핀을 누르면 그곳의 날(하루 20문장)이 열린다. 핀 숫자 = 끝낸 날/날 수.
  Widget _map(List<L0Item> all) => FutureBuilder<List<L0Place>>(
        future: L0Place.load(),
        builder: (context, snap) {
          final at = <String, List<int>>{};
          for (var d = 1; d <= L0Data.days(all.length); d++) {
            final p = L0Data.placeOf(d);
            if (p.isNotEmpty) (at[p] ??= []).add(d);
          }
          final places = [for (final p in snap.data ?? const <L0Place>[]) if (at.containsKey(p.id)) p];
          return L0PlaceMap(
            key: const ValueKey('l0-map'),
            places: places,
            total: {for (final p in places) p.id: at[p.id]!.length},
            done: {for (final p in places) p.id: at[p.id]!.where(_done.contains).length},
            onTap: (p) async {
              final days = at[p.id]!;
              final d = days.firstWhere((x) => !_done.contains(x), orElse: () => days.first);
              await openFull(context, (_) => L0DayScreen(day: d));
              _load();
            },
          );
        },
      );

  Widget _dayTile(List<L0Item> all, int d) {
    final items = L0Data.ofDay(all, d);
    final next = !_done.contains(d) && (d == 1 || _done.contains(d - 1));
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: next ? AppColors.washiDeep : AppColors.washi,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: next ? AppColors.ai : AppColors.line, width: next ? 1.4 : 1)),
        child: InkWell(
          key: ValueKey('l0-day-$d'),
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            await openFull(context, (_) => L0DayScreen(day: d));
            _load();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(children: [
              SizedBox(width: 52, child: Text(trf('{0}일째', [d]), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.ai))),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(items.first.ko, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.sumi)),
                  Text(d == 1 ? trf('{0}문장', [items.length]) : trf('누적 복습 {0}문장 + 새 문장 {1}', [(d - 1) * L0Data.perDay, items.length]),
                      style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
                ]),
              ),
              if (_rates[d] != null) Padding(padding: const EdgeInsets.only(right: 8), child: Text('${_rates[d]}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.matcha))),
              if (_done.contains(d)) const Icon(Icons.check_circle, color: AppColors.matcha, size: 20) else if (next) Text(tr('다음'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.ai)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// 하루치 — (2일째부터) 누적 복습 → 새 문장 20개 → 「오늘 마침」.
class L0DayScreen extends StatefulWidget {
  final int day;
  const L0DayScreen({super.key, required this.day});
  @override
  State<L0DayScreen> createState() => _L0DayScreenState();
}

class _L0DayScreenState extends State<L0DayScreen> {
  List<L0Item>? _all;
  int? _rate;

  @override
  void initState() {
    super.initState();
    Usage.l0Day(widget.day);
    L0Data.load().then((a) async {
      final r = (await L0Data.rates())[widget.day];
      if (mounted) setState(() { _all = a; _rate = r; });
    });
  }

  Future<void> _review(List<L0Item> items) async {
    final pct = await openFull<int>(context, (_) => L0ReviewScreen(items: items));
    if (pct == null) return;
    await L0Data.saveRate(widget.day, pct);
    if (mounted) setState(() => _rate = pct);
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    if (all == null) return const Scaffold(backgroundColor: AppColors.washi, body: Center(child: CircularProgressIndicator()));
    final items = L0Data.ofDay(all, widget.day), review = L0Data.reviewFor(all, widget.day);
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(trf('L0 · {0}일째', [widget.day])), actions: const [KoReadingToggleAction()]),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 16), children: [
        if (review.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.washiDeep, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.ai)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(trf('먼저 누적 복습 · {0}문장', [review.length]), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.sumi)),
              const SizedBox(height: 4),
              Text(_rate == null ? tr('뜻을 보고 아랍어로 말해 본 뒤 카드를 뒤집어요. 아는 문장만 체크해요.') : '${trf('달성률 {0}%', [_rate])} · ${L0Data.praise(_rate!)}',
                  style: const TextStyle(fontSize: 12.5, color: AppColors.sumiLight, height: 1.45)),
              const SizedBox(height: 10),
              FilledButton(
                key: const ValueKey('l0-review'),
                style: FilledButton.styleFrom(backgroundColor: AppColors.ai, minimumSize: const Size.fromHeight(46)),
                onPressed: () => _review(review),
                child: Text(_rate == null ? tr('누적 복습 시작') : tr('다시 복습')),
              ),
            ]),
          ),
        Text(trf('오늘의 문장 {0}', [items.length]), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.sumi)),
        const SizedBox(height: 8),
        for (final (i, x) in items.indexed) _SentenceCard(n: i + 1, item: x),
      ]),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottomInset(context)),
        child: FilledButton(
          key: const ValueKey('l0-finish'),
          style: FilledButton.styleFrom(backgroundColor: AppColors.beni, minimumSize: const Size.fromHeight(48)),
          onPressed: () async {
            await L0Data.markDone(widget.day);
            if (context.mounted) Navigator.of(context).pop();
          },
          child: Text(tr('오늘 마침')),
        ),
      ),
    );
  }
}

class _SentenceCard extends StatelessWidget {
  final int n;
  final L0Item item;
  const _SentenceCard({required this.n, required this.item});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
        decoration: BoxDecoration(color: AppColors.washi, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.line)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 24, child: Text('$n', style: const TextStyle(fontSize: 11, color: AppColors.muted, fontWeight: FontWeight.w700))),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                width: double.infinity,
                child: Text(item.ar, textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.sumi, height: 1.5)),
              ),
              KoReadingText(item.rd, style: const TextStyle(fontSize: 12, color: AppColors.sumiLight)),
              Text(item.ko, style: const TextStyle(fontSize: 13.5, color: AppColors.ai, fontWeight: FontWeight.w600)),
            ]),
          ),
          IconButton(tooltip: tr('듣기'), icon: const Icon(Icons.volume_up, color: AppColors.beni, size: 22), onPressed: () => speakL0(item.day, item.ar)),
        ]),
      );
}

/// 누적 복습 플래시카드 — 뜻 → 뒤집기 → 「알아요」만 체크. 「달성률 보기」로 언제든 끝낸다. 돌려주는 값 = 달성률(%).
class L0ReviewScreen extends StatefulWidget {
  final List<L0Item> items;
  const L0ReviewScreen({super.key, required this.items});
  @override
  State<L0ReviewScreen> createState() => _L0ReviewScreenState();
}

class _L0ReviewScreenState extends State<L0ReviewScreen> {
  late final List<L0Item> _q = [...widget.items]..shuffle();
  int _i = 0, _known = 0;
  bool _flipped = false, _end = false;

  /// 달성률 = 복습한 문장 묶음 가운데 체크한(아는) 문장의 비율.
  int get _pct => (_known * 100 / widget.items.length).round();

  void _next(bool known) => setState(() {
        if (known) _known++;
        _flipped = false;
        if (++_i >= _q.length) _end = true;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(tr('누적 복습')), actions: [if (!_end) TextButton(key: const ValueKey('l0-rate'), onPressed: () => setState(() => _end = true), child: Text(tr('달성률 보기')))]),
      body: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset(context)),
        child: _end ? _result(context) : _card(_q[_i]),
      ),
    );
  }

  Widget _result(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(trf('달성률 {0}%', [_pct]), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: AppColors.beni)),
          const SizedBox(height: 6),
          Text(trf('{0}문장 가운데 {1}문장을 알고 있어요', [widget.items.length, _known]), style: const TextStyle(fontSize: 13, color: AppColors.sumiLight)),
          const SizedBox(height: 10),
          Text(L0Data.praise(_pct), textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.sumi)),
          const SizedBox(height: 18),
          FilledButton(key: const ValueKey('l0-review-done'), onPressed: () => Navigator.of(context).pop(_pct), child: Text(tr('오늘의 문장으로'))),
        ]),
      );

  Widget _card(L0Item x) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('${_i + 1} / ${_q.length}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        const SizedBox(height: 8),
        Expanded(
          child: InkWell(
            key: const ValueKey('l0-card'),
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              setState(() => _flipped = !_flipped);
              if (_flipped) speakL0(x.day, x.ar);
            },
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppColors.washiDeep, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.line)),
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(x.ko, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.ai, height: 1.4)),
                  const SizedBox(height: 16),
                  if (_flipped) ...[
                    Text(x.ar, textDirection: TextDirection.rtl, textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.sumi, height: 1.5)),
                    const SizedBox(height: 6),
                    Text(x.rd, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.sumiLight)),
                  ] else
                    Text(tr('아랍어로 말해 보고 눌러서 확인'), style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
                ]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: OutlinedButton(key: const ValueKey('l0-skip'), style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)), onPressed: () => _next(false), child: Text(tr('다음에 다시')))),
          const SizedBox(width: 10),
          Expanded(child: FilledButton(key: const ValueKey('l0-known'), style: FilledButton.styleFrom(backgroundColor: AppColors.matcha, minimumSize: const Size.fromHeight(48)), onPressed: () => _next(true), child: Text(tr('알아요')))),
        ]),
      ]);
}

/// 지도 장소 이름 — 번역 추출기가 찾도록 한곳에 적어 둔다(이름은 map_places.json, 화면에는 tr(이름)).
// ignore: unused_element
List<String> _placeNames() => [tr('우리 집'), tr('구멍가게'), tr('찻집'), tr('회사'), tr('학교'), tr('지하철역'), tr('식당'), tr('병원'), tr('공원'), tr('버스 정류장')];
