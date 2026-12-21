import 'dart:convert';

import '../data/entitlement.dart';
import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';
import '../services/script_sync.dart';
import '../services/usage.dart';

import '../core/l10n.dart';
import '../core/pane.dart';
import '../core/platform.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../services/achievements.dart';
import '../services/ko_reading.dart';
import '../services/tts_service.dart';

/// 언어감각 익히기 — 일본어앱 `sense_course_screen.dart`(빌드 96~112) 꼴, 헝가리어앱 판을 옮김(2026-11-22). L1~L10, 급마다 외울 대화 1회 + 참고.
/// 문장 칸: ar = 이집트 아랍어(`{낱말|번호}` = 익힐 꼴이 든 낱말, 오른쪽에서 왼쪽), rd = 한글 독음(독음 토글), ko = 한국어.
/// 원고 = `tools/sense_course_ar.py`(Claude 글, 사용자 지시 11-22 「언어감각 10급은 클로드로만」). 영상은 서버의 정해진 자리에 올리면 외울 대화 위에 나온다(없으면 칸이 없다, 2026-12-03).
/// 회차 = 문법 짧은 설명(points.tip) → 감 익히는 문장(points.sentences). 데이터 `assets/data/grammar/sense_course.json`.
/// 내용은 간단하게 시작해 차차 늘린다 — 회차를 늘리려면 JSON 에 lessons 만 더하면 된다.
const _kDoneKey = 'sense_course_done';
const _kAsset = 'assets/data/grammar/sense_course.json';

class SenseCourse {
  /// 스텝(급) 개수·제목·순서·문장은 전부 데이터 — 서버 원고가 있으면 그것(사용자 지시 2026-11-23 「늘어날 수도 줄어들 수도」). 코드에 개수를 박지 않는다.

  static Future<Map<String, dynamic>> load({ScriptSync? sync}) async {
    final raw = await (sync ?? ScriptSync.instance).tryLoad(_kAsset.substring('assets/data/'.length));
    final d = raw == null ? <String, dynamic>{'levels': []} : json.decode(raw) as Map<String, dynamic>;
    return {...d, 'levels': visibleLevels(d)};
  }

  /// 내용이 있는 회차만 남기고, 외울 대화·설명 회차가 하나도 없는 스텝은 뺀다(「준비 중」 칸 없음).
  static List<Map<String, dynamic>> visibleLevels(Map<String, dynamic> d) {
    bool filled(Map<String, dynamic> l) =>
        l['open'] != null || ((l['sentences'] as List?)?.isNotEmpty ?? false) || ((l['points'] as List?)?.isNotEmpty ?? false);
    final out = <Map<String, dynamic>>[];
    for (final lv in ((d['levels'] as List?) ?? const []).whereType<Map>()) {
      final ls = [for (final l in ((lv['lessons'] as List?) ?? const []).whereType<Map>()) Map<String, dynamic>.from(l)].where(filled).toList();
      if (!ls.any((l) => l['kind'] != 'ref' && l['open'] == null)) continue;
      out.add({...Map<String, dynamic>.from(lv), 'lessons': ls});
    }
    return out;
  }

  /// 화면 급 이름 S1, S2 …(S = 세션, VI_STANDARD §2) = 원고에 놓인 차례(1부터). id 에서 만들지 않는다 —
  /// 서버 원고에 세션이 늘거나 차례가 바뀌어도 번호가 차례대로 붙는다. 내부 id·열람 기록·영상 주소는 원고의 id 그대로.
  static int pos(List<(Map<String, dynamic>, Map<String, dynamic>)> all, Map<String, dynamic> lv) {
    final ids = <Object?>[];
    for (final e in all) {
      if (!ids.contains(e.$1['id'])) ids.add(e.$1['id']);
    }
    return ids.indexOf(lv['id']) + 1;
  }

  static String label(int pos) => 'S$pos';

  /// 회 제목(화면 언어). 참고 회는 앞 칸에 이미 「참고」가 있어 제목 앞 「참고 ·」를 뗀다(uk 리뷰 3차).
  static String titleOf(Map ls) {
    final t = tr(ls['title'] as String? ?? '');
    final head = '${tr('참고')} · ';
    return ls['kind'] == 'ref' && t.startsWith(head) ? t.substring(head.length) : t;
  }

  static Future<Set<String>> done() async => ((await Prefs.getInstance()).getStringList(_kDoneKey) ?? const []).toSet();

  static Future<void> markDone(String id) async {
    final p = await Prefs.getInstance();
    final s = (p.getStringList(_kDoneKey) ?? <String>[]).toSet()..add(id);
    await p.setStringList(_kDoneKey, s.toList());
    Achieve.changed(); // 달성률
  }

  /// 모든 회차를 순서대로 (레벨, 회차) 쌍으로.
  static List<(Map<String, dynamic>, Map<String, dynamic>)> flat(Map<String, dynamic> d) => [
        for (final lv in (d['levels'] as List).cast<Map<String, dynamic>>())
          for (final ls in (lv['lessons'] as List).cast<Map<String, dynamic>>()) (lv, ls),
      ];
}

class SenseCourseScreen extends StatefulWidget {
  const SenseCourseScreen({super.key});

  @override
  State<SenseCourseScreen> createState() => _SenseCourseScreenState();
}

class _SenseCourseScreenState extends State<SenseCourseScreen> {
  Map<String, dynamic>? _data;
  Set<String> _done = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final d = await SenseCourse.load();
    final done = await SenseCourse.done();
    if (!mounted) return;
    setState(() {
      _data = d;
      _done = done;
    });
  }

  Future<void> _open(int index) async {
    await openFull(context, (_) => SenseLessonScreen(index: index));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final d = _data;
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(tr('언어감각 익히기'))),
      body: d == null ? const Center(child: CircularProgressIndicator()) : _body(d),
    );
  }

  Widget _body(Map<String, dynamic> d) {
    final all = SenseCourse.flat(d);
    bool isRef(Map<String, dynamic> l) => l['kind'] == 'ref';
    final next = all.indexWhere((e) => !isRef(e.$2) && !_done.contains(e.$2['id']));
    final real = all.where((e) => !isRef(e.$2)).toList();
    final children = <Widget>[
      Text(tr('대화를 통째로 외워요. 규칙은 참고에만 있어요.'),
          style: const TextStyle(fontSize: 13, color: AppColors.sumiLight)),
      const SizedBox(height: 4),
      Text(trf('{0}/{1}회 마침', [real.where((e) => _done.contains(e.$2['id'])).length, real.length]),
          style: const TextStyle(fontSize: 12, color: AppColors.muted)),
    ];
    var i = 0;
    var lvNo = 0;
    for (final lv in (d['levels'] as List).cast<Map<String, dynamic>>()) {
      lvNo++;
      // 무료 한도(freeSenseLevels, 기본 5급)를 넘는 급은 자물쇠 → 결제 화면(PAYWALL_SPEC §2)
      final open = Access.open(Access.senseLevelFree(lvNo));
      children.add(Padding(
        padding: const EdgeInsets.fromLTRB(2, 18, 2, 8),
        child: Text('${SenseCourse.label(lvNo)}  ${tr(lv['title'] as String)}',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.sumi)),
      ));
      var n = 1;
      for (final ls in (lv['lessons'] as List).cast<Map<String, dynamic>>()) {
        final idx = i;
        final isDone = _done.contains(ls['id']);
        final isNext = idx == next;
        if (ls['open'] != null) {
          // 다른 메뉴로 가는 버튼(회차 아님)
          children.add(Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton.icon(
              key: ValueKey('sense-${ls['id']}'),
              style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.ai, side: const BorderSide(color: AppColors.ai), minimumSize: const Size.fromHeight(46), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () => _open(idx),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(tr(ls['title'] as String), style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ));
          i++;
          continue;
        }
        children.add(Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: isNext ? AppColors.washiDeep : AppColors.washi,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: isNext ? AppColors.ai : AppColors.line, width: isNext ? 1.4 : 1),
            ),
            child: InkWell(
              key: ValueKey('sense-${ls['id']}'),
              borderRadius: BorderRadius.circular(12),
              onTap: () async {
                if (await Entitlement.gate(context, open) && mounted) _open(idx);
                if (mounted) setState(() {});
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Row(children: [
                  Container(
                    constraints: const BoxConstraints(minWidth: 44, maxWidth: 110),
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: Text(isRef(ls) ? tr('참고') : trf('{0}회', [n]),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.ai)),
                  ),
                  Expanded(
                    child: Text(SenseCourse.titleOf(ls),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.sumi)),
                  ),
                  if (!open)
                    const Icon(Icons.lock_outline, color: AppColors.muted, size: 20)
                  else if (isDone)
                    const Icon(Icons.check_circle, color: AppColors.matcha, size: 20)
                  else if (isNext)
                    Text(tr('다음'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.ai)),
                ]),
              ),
            ),
          ),
        ));
        i++;
        if (!isRef(ls)) n++;
      }
    }
    return ListView(padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)), children: children);
  }
}

/// 한 회차 — 문법 설명 → 문장. 아래 「마침 · 다음 회」 버튼.
class SenseLessonScreen extends StatefulWidget {
  final int index;
  const SenseLessonScreen({super.key, required this.index});

  @override
  State<SenseLessonScreen> createState() => _SenseLessonScreenState();
}

class _SenseLessonScreenState extends State<SenseLessonScreen> {
  List<(Map<String, dynamic>, Map<String, dynamic>)>? _all;

  @override
  void initState() {
    super.initState();
    SenseCourse.load().then((d) {
      if (!mounted) return;
      final all = SenseCourse.flat(d);
      setState(() => _all = all);
      if (widget.index < all.length) {
        final (lv, ls) = all[widget.index];
        final lvNo = (d['levels'] as List).indexOf(lv) + 1;
        if (ls['open'] == null && Access.open(Access.senseLevelFree(lvNo))) Usage.sense('${ls['id']}');
      }
    });
  }

  Future<void> _finish() async {
    final all = _all!;
    if (all[widget.index].$2['kind'] == 'ref') {
      Navigator.of(context).pop(); // 참고는 기록하지 않는다
      return;
    }
    await SenseCourse.markDone(all[widget.index].$2['id'] as String);
    if (!mounted) return;
    var nextIdx = widget.index + 1;
    while (nextIdx < all.length && all[nextIdx].$2['kind'] == 'ref') {
      nextIdx++;
    }
    // 다음 회가 잠긴 급이면 결제 화면, 이용권이 없으면 목록으로
    final levels = [for (final e in all) e.$1];
    final nextLv = nextIdx < all.length ? levels.toSet().toList().indexOf(all[nextIdx].$1) + 1 : 0;
    if (nextIdx < all.length && !await Entitlement.gate(context, Access.senseLevelFree(nextLv))) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    if (!mounted) return;
    if (nextIdx < all.length) {
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => SenseLessonScreen(index: nextIdx)));
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    if (all == null) {
      return const Scaffold(backgroundColor: AppColors.washi, body: Center(child: CircularProgressIndicator()));
    }
    final (lv, ls) = all[widget.index];
    final lessons = (lv['lessons'] as List);
    final isRef = ls['kind'] == 'ref';
    final n = lessons.take(lessons.indexOf(ls) + 1).where((l) => (l as Map)['kind'] != 'ref').length;
    final points = ((ls['points'] as List?) ?? const []).cast<Map<String, dynamic>>();
    final memorize = ls['kind'] == 'memorize';
    final last = !all.skip(widget.index + 1).any((e) => e.$2['kind'] != 'ref');
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(
        title: Text('${SenseCourse.label(SenseCourse.pos(all, lv))} · ${isRef ? tr('참고') : trf('{0}회', [n])}  ${SenseCourse.titleOf(ls)}', overflow: TextOverflow.ellipsis),
        actions: const [KoReadingToggleAction()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        children: memorize ? [_Memorize(lesson: ls)] : [for (final p in points) _Point(point: p)],
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottomInset(context)),
        child: FilledButton(
          key: const ValueKey('sense-finish'),
          style: FilledButton.styleFrom(backgroundColor: AppColors.ai, minimumSize: const Size.fromHeight(48)),
          onPressed: _finish,
          child: Text(isRef ? tr('닫기') : (last ? tr('마침') : tr('마침 · 다음 회'))),
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  final Map<String, dynamic> point;
  const _Point({required this.point});

  @override
  Widget build(BuildContext context) {
    final sentences = (point['sentences'] as List).cast<Map<String, dynamic>>();
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.washi,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
        boxShadow: kCardShadow,
      ),
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(point['head'] as String,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.ai)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: AppColors.washiDeep, borderRadius: BorderRadius.circular(8)),
          child: Text('💡 ${point['tip']}', style: const TextStyle(fontSize: 13, color: AppColors.sumi, height: 1.45)),
        ),
        const SizedBox(height: 6),
        for (final s in sentences)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(
                    width: double.infinity,
                    child: SelectableText(s['ar'] as String,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.sumi, height: 1.5)),
                  ),
                  if (s['rd'] != null) KoReadingText(s['rd'] as String, style: const TextStyle(fontSize: 11.5, color: AppColors.sumiLight)),
                  Text(s['ko'] as String,
                      style: const TextStyle(fontSize: 13, color: AppColors.ai, fontWeight: FontWeight.w600)),
                ]),
              ),
              IconButton(
                tooltip: tr('듣기'),
                icon: const Icon(Icons.volume_up, color: AppColors.beni, size: 22),
                onPressed: () => TtsService.instance.speak(s['ar'] as String),
              ),
            ]),
          ),
      ]),
    );
  }
}

/// 「5문장을 암기하세요」 회차 — 영상 → 안내 한 줄 → 문장만(조사 설명 없음).
/// 문장 표시 `{글자|번호}` = 익힐 꼴이 든 낱말. 같은 번호는 아랍어·한국어에서 같은 색 — 두 말의 어미·조사를 견줘 보게(일본어앱과 같음).
const _kMarkColors = [
  Color(0xFFD83A3A), Color(0xFF2F6FDB), Color(0xFF1E9E5A), Color(0xFFE08A00), Color(0xFF8E44AD),
  Color(0xFF00897B), Color(0xFFC2185B), Color(0xFF5D4037), Color(0xFF3949AB), Color(0xFF7CB342),
];

final _kMark = RegExp(r'\{([^|}]+)\|(\d+)\}');

/// 표시 없앤 본문(듣기용).
String plainMarked(String s) => s.replaceAllMapped(_kMark, (m) => m.group(1)!);

List<InlineSpan> markedSpans(String s, TextStyle base) {
  final out = <InlineSpan>[];
  var i = 0;
  for (final m in _kMark.allMatches(s)) {
    if (m.start > i) out.add(TextSpan(text: s.substring(i, m.start)));
    final c = _kMarkColors[(int.parse(m.group(2)!) - 1) % _kMarkColors.length];
    out.add(TextSpan(
        text: m.group(1),
        style: TextStyle(color: c, fontWeight: FontWeight.w900, decoration: TextDecoration.underline, decorationColor: c.withValues(alpha: 0.5), decorationThickness: 2)));
    i = m.end;
  }
  if (i < s.length) out.add(TextSpan(text: s.substring(i)));
  return out;
}

class _Memorize extends StatelessWidget {
  final Map<String, dynamic> lesson;
  const _Memorize({required this.lesson});

  @override
  Widget build(BuildContext context) {
    final sentences = (lesson['sentences'] as List).cast<Map<String, dynamic>>();
    const arStyle = TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.sumi, height: 1.45);
    const koStyle = TextStyle(fontSize: 14, color: AppColors.sumi, height: 1.45);
    final video = (lesson['video'] as String?) ?? '';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      // 영상 자리 = 원고의 video(서버 파일 이름 「sense_L3」 또는 전체 주소)가 먼저, 없으면 회차 id 에서(sense_L<급>.mp4).
      // 서버에 올리기만 하면 보이고, 없으면 칸째 없다(빈 자리·안내 글자 없음).
      SenseLessonVideo(key: ValueKey('sense-video-${lesson['id']}-$video'), lessonId: '${lesson['id'] ?? ''}', video: video),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.washiDeep, borderRadius: BorderRadius.circular(10)),
        child: Text('💡 ${lesson['note'] ?? ''}', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.sumi, height: 1.45)),
      ),
      const SizedBox(height: 6),
      for (var i = 0; i < sentences.length; i++)
        Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          decoration: BoxDecoration(color: AppColors.washi, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.line), boxShadow: kCardShadow),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${i + 1}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.ai)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (sentences[i]['who'] != null) Text(sentences[i]['who'] as String, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.sumiLight)),
                SizedBox(
                  width: double.infinity,
                  child: Text.rich(TextSpan(style: arStyle, children: markedSpans(sentences[i]['ar'] as String, arStyle)),
                      textDirection: TextDirection.rtl, textAlign: TextAlign.right),
                ),
                if (sentences[i]['rd'] != null)
                  KoReadingText(sentences[i]['rd'] as String, style: const TextStyle(fontSize: 11.5, color: AppColors.sumiLight)),
                const SizedBox(height: 4),
                Text.rich(TextSpan(style: koStyle, children: markedSpans(tr(sentences[i]['ko'] as String), koStyle))),
              ]),
            ),
            IconButton(
              tooltip: tr('듣기'),
              icon: const Icon(Icons.volume_up, color: AppColors.beni, size: 22),
              onPressed: () => TtsService.instance.speak(plainMarked(sentences[i]['ar'] as String)),
            ),
          ]),
        ),
      if ((lesson['footnotes'] as List?)?.isNotEmpty ?? false) ...[
        const SizedBox(height: 16),
        Text(tr('한국어와 다른 곳만 잠깐'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.sumiLight)),
        const SizedBox(height: 4),
        for (final f in (lesson['footnotes'] as List).cast<String>())
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text('· $f', style: const TextStyle(fontSize: 11.5, color: AppColors.sumiLight, height: 1.45)),
          ),
      ],
    ]);
  }
}

/// 회차 영상 — 서버의 정해진 자리(`…/art/video/ar/sense_L<n>.mp4`)에 있으면 외울 대화 위에 보여 준다(앱에 넣지 않는다).
/// 서버에 없거나, 물어보지 못했거나, 틀지 못하면 아무것도 그리지 않는다 — 빈 칸·오류 글자·돌아가는 표시를 남기지 않는다.
class SenseLessonVideo extends StatefulWidget {
  final String lessonId; // 'L3-talk'
  final String video; // 원고의 video — 서버 파일 이름 또는 전체 주소(비면 id 에서)
  const SenseLessonVideo({super.key, required this.lessonId, this.video = ''});

  static const root = 'https://auth.talkverse.uk/art/video/ar/';

  /// 영상이 있을 자리. 외울 대화 회차(`L<n>-talk`)가 아니고 원고에 video 도 없으면 null.
  static String? urlFor(String lessonId, [String video = '']) {
    if (video.startsWith('http')) return video;
    if (video.isNotEmpty) return '$root${video.endsWith('.mp4') ? video : '$video.mp4'}';
    final m = RegExp(r'^L(\d+)-talk$').firstMatch(lessonId);
    return m == null ? null : '${root}sense_L${m.group(1)}.mp4';
  }

  /// 틀 주소 = 자리 주소 + 파일 지문. 지문은 서버가 HEAD 답에 주는 `etag`(없으면 `content-length`)의 글자·숫자 앞 12자.
  /// 서버가 영상을 1년 캐시로 내려 주므로, 영상을 바꿔 올리면 지문이 달라져 주소가 바뀌고 옛 영상이 캐시에서 나오지 않는다.
  static String playUrl(String url, Map<String, String> headers) {
    final tag = (headers['etag'] ?? headers['content-length'] ?? '').replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    return tag.isEmpty ? url : '$url?v=${tag.length > 12 ? tag.substring(0, 12) : tag}';
  }

  /// 서버에 그 파일이 있는지 묻는다(HEAD). 있으면(200) 답 머리글, 없으면 null. 물을 때는 분 단위 시각을 붙여 캐시된 답을 피한다.
  static Future<Map<String, String>?> _head(String url) async {
    final r = await http.head(Uri.parse('$url?t=${DateTime.now().millisecondsSinceEpoch ~/ 60000}')).timeout(const Duration(seconds: 6));
    return r.statusCode == 200 ? r.headers : null;
  }

  /// 시험용 — 서버에 묻는 일을 바꿔 끼운다.
  @visibleForTesting
  static Future<Map<String, String>?> Function(String url) probe = _head;

  @override
  State<SenseLessonVideo> createState() => _SenseLessonVideoState();
}

class _SenseLessonVideoState extends State<SenseLessonVideo> {
  VideoPlayerController? _c;

  @override
  void initState() {
    super.initState();
    appInBackground.addListener(_bg);
    final base = SenseLessonVideo.urlFor(widget.lessonId, widget.video);
    if (base != null) _find(base);
  }

  Future<void> _find(String base) async {
    try {
      final h = await SenseLessonVideo.probe(base);
      if (h == null || !mounted) return;
      final c = VideoPlayerController.networkUrl(Uri.parse(SenseLessonVideo.playUrl(base, h)));
      try {
        await c.initialize();
      } catch (e) {
        debugPrint('SenseLessonVideo: $e');
        c.dispose();
        return;
      }
      if (!mounted) {
        c.dispose();
        return;
      }
      c.addListener(_tick);
      setState(() => _c = c);
    } catch (_) {
      // 서버에 묻지 못했다(오프라인·시간 초과) — 칸 없이 둔다
    }
  }

  void _tick() {
    if (mounted) setState(() {});
  }

  void _bg() {
    if (appInBackground.value) _c?.pause(); // 앱이 뒤로 가면 영상을 멈춘다
  }

  @override
  void dispose() {
    appInBackground.removeListener(_bg);
    _c?.removeListener(_tick);
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    // 틀 준비가 끝난 뒤에만 칸을 그린다 — 그 전과 실패했을 때는 자리도 차지하지 않는다.
    if (c == null || !c.value.isInitialized || c.value.hasError) return const SizedBox.shrink();
    final v = c.value;
    // 영상 자막·말은 한국어로 박혀 있다 — 다른 화면 언어에서는 아래 한 줄로 알린다(사용자 결정 전까지, uk 12-10)
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AspectRatio(
        aspectRatio: v.aspectRatio,
        child: GestureDetector(
          onTap: () {
            if (v.position >= v.duration) c.seekTo(Duration.zero);
            v.isPlaying ? c.pause() : c.play();
          },
          child: Container(
            key: const ValueKey('memorize-video'),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(color: AppColors.washiDeep, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.line)),
            child: Stack(fit: StackFit.expand, children: [
              VideoPlayer(c),
              if (!v.isPlaying) const Center(child: Icon(Icons.play_circle_fill, size: 64, color: Colors.white70)),
              Align(alignment: Alignment.bottomCenter, child: VideoProgressIndicator(c, allowScrubbing: true)),
            ]),
          ),
        ),
      ),
      if (UiLang.code != 'ko')
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(tr('영상은 한국어로 되어 있어요'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.sumiLight)),
        ),
      ]),
    );
  }
}
