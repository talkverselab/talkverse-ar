import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../core/embed_env.dart';
import '../core/l10n.dart';
import '../core/prefs.dart';
import '../embed.dart' show appDb;
import '../screens/grammar_lesson_screen.dart' show GrammarLesson;
import '../screens/l0_course_screen.dart' show L0Data, L0Item;
import '../screens/sense_course_screen.dart' show SenseCourse;
import 'achievement_service.dart';
import 'arabic_script.dart' show totalGlyphForms;
import 'dialogue_service.dart';
import 'memorized_store.dart';
import 'script_sync.dart';

/// 한 갈래의 달성률 — 한 것 / 전체. [title]·[unit] 은 한국어 키(화면에서 [label]·[count] 로 옮겨 쓴다).
class AchArea {
  final String key, emoji, title, unit;
  final String? arg; // title 의 {0}(회화 단계 이름)
  final int done, total;
  const AchArea(this.key, this.emoji, this.title, this.done, this.total, this.unit, {this.arg});
  double get rate => total <= 0 ? 0 : (done / total).clamp(0, 1).toDouble();
  int get pct => (rate * 100).round();
  bool get complete => total > 0 && done >= total;
  String get label => arg == null ? tr(title) : trf(title, [tr(arg!)]);
  String get count => trf(unit, [done, total]);
}

class AchBadge {
  final String id, emoji, title, how; // title·how = 한국어 키
  final bool earned;
  const AchBadge(this.id, this.emoji, this.title, this.how, this.earned);
}

/// 달성률 계산에 들어가는 기록 — 저마다의 저장소에서 읽어 온 숫자만 담는다(계산은 [Achieve.build], 시험하기 쉽게 나눔).
class AchInput {
  final int glyphDone, glyphTotal; // 글자 시트에서 본 글자 모양
  final int l0Done, l0Days; // L0 「오늘 마침」 한 날
  final int senseDone, senseTotal; // 언어감각 끝낸 회
  final int grammarDone, grammarTotal; // 연 문법 스텝
  final List<(String, int, int)> dialogues; // (단계 키, 끝까지 들은 편, 전체 편)
  final int turnsLearned, turnsTotal; // 이야기 문장 「익힘」
  final int speakDone; // 문장 말하기에서 통과한 문장(전체 = turnsTotal)
  final int cliffDone, cliffTotal; // 절벽 단어 — 눌러 들은 낱말
  final int memorized; // 단어 메뉴에서 외웠다고 체크한 낱말
  final int wordsDone, wordsTotal; // 단어 카드 — 카드 묶음 낱말 중 「외웠어요」
  final Set<String> days; // 공부한 날(yyyy-mm-dd, 기기 날짜)
  const AchInput({
    this.glyphDone = 0,
    this.glyphTotal = 0,
    this.l0Done = 0,
    this.l0Days = 0,
    this.senseDone = 0,
    this.senseTotal = 0,
    this.grammarDone = 0,
    this.grammarTotal = 0,
    this.dialogues = const [],
    this.turnsLearned = 0,
    this.turnsTotal = 0,
    this.speakDone = 0,
    this.cliffDone = 0,
    this.cliffTotal = 0,
    this.memorized = 0,
    this.wordsDone = 0,
    this.wordsTotal = 0,
    this.days = const {},
  });
}

class AchSnapshot {
  final List<AchArea> areas;
  final List<AchBadge> badges;
  final int streak, studyDays;
  const AchSnapshot(this.areas, this.badges, this.streak, this.studyDays);
  AchArea? area(String key) {
    for (final a in areas) {
      if (a.key == key) return a;
    }
    return null;
  }

  int get earned => badges.where((b) => b.earned).length;

  /// 전체 달성률 — 갈래마다 같은 무게.
  int get overall => areas.isEmpty ? 0 : (areas.fold<double>(0, (s, a) => s + a.rate) / areas.length * 100).round();
}

/// 달성률·배지·연속 일수 — 베트남어앱 `achievements.dart` 를 아랍어앱 갈래에 맞춰 옮김(사용자 2026-12-03).
/// 기록은 저마다의 저장소(L0·언어감각·회화 완주·글자 모양·이야기 문장·문장 말하기·외운 단어)를 그대로 읽고,
/// 저장소가 없던 곳(문법 스텝·절벽 단어)만 여기 [mark] 로 적는다.
/// 저장 키는 [Prefs] 가 언어 접두(`ar_`)를 붙인다 — 통합 앱에서 다른 언어의 연속 일수와 겹치지 않는다.
class Achieve {
  Achieve._();

  /// 기록이 바뀔 때마다 오른다 — 화면이 이걸 듣고 다시 그린다.
  static final ValueNotifier<int> tick = ValueNotifier<int>(0);

  static const _kDays = 'ach_days';
  static const _markAreas = ['grammar', 'cliff'];
  static String _k(String area) => 'ach_$area';

  /// 단어표에서 철자를 고친 낱말(옛 → 새) — 옛 글자로 적힌 기록을 새 낱말로 읽는다.
  static const _renamed = {'هوى': 'هوا', 'إنكليزي': 'إنجليزي'};

  static Future<Set<String>> marks(String area) async =>
      {for (final w in (await Prefs.getInstance()).getStringList(_k(area)) ?? const <String>[]) area == 'cliff' ? _renamed[w] ?? w : w};

  /// [area] 의 [id] 를 했다고 적는다(이미 있으면 그대로). 오늘도 공부한 날로 센다.
  static Future<void> mark(String area, String id) async {
    var added = false;
    try {
      final p = await Prefs.getInstance();
      final s = {...?p.getStringList(_k(area))};
      added = s.add(id);
      if (added) await p.setStringList(_k(area), s.toList());
    } catch (_) {}
    await touch(changed: added);
  }

  static String dayKey(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// 오늘 공부했음을 적는다(기기 날짜) — 학습 활동이 하나라도 있으면 부른다. 실패해도 밖으로 던지지 않는다.
  /// [changed] = 다른 저장소의 기록도 바뀌었다(달성률을 다시 읽어야 한다).
  static Future<void> touch({DateTime? now, bool changed = false}) async {
    var added = false;
    try {
      final p = await Prefs.getInstance();
      final s = {...?p.getStringList(_kDays)};
      added = s.add(dayKey(now ?? DateTime.now()));
      if (added) await p.setStringList(_kDays, s.toList());
    } catch (_) {}
    if (added || changed) tick.value++;
  }

  /// 다른 저장소에 기록을 남긴 뒤 부른다 — 오늘을 세고 화면을 다시 그리게 한다.
  static Future<void> changed() => touch(changed: true);

  /// 프로필 「학습 기록 초기화」 — 여기 적은 것(문법 스텝·절벽 단어·공부한 날)과 문장 말하기 최고 단계를 지운다(사용자 12-27).
  static Future<void> clear() async {
    final p = await Prefs.getInstance();
    for (final a in _markAreas) {
      await p.remove(_k(a));
    }
    await p.remove(_kDays);
    for (final k in p.getKeys().where((k) => k.startsWith('speak_best_')).toList()) {
      await p.remove(k);
    }
    tick.value++;
  }

  /// 오늘까지 이어진 날 수. 오늘 아직 안 했으면 어제까지 이어진 날 수(오늘 하면 이어진다).
  static int streakOf(Set<String> days, DateTime now) {
    var d = DateTime(now.year, now.month, now.day);
    if (!days.contains(dayKey(d))) d = DateTime(d.year, d.month, d.day - 1);
    var n = 0;
    while (days.contains(dayKey(d))) {
      n++;
      d = DateTime(d.year, d.month, d.day - 1); // 달력 날짜로 하루 앞(서머타임에도 어긋나지 않게)
    }
    return n;
  }

  static Future<T> _safe<T>(Future<T> Function() f, T fallback) async {
    try {
      return await f();
    } catch (_) {
      return fallback;
    }
  }

  /// 절벽 단어 표에서 눌러 들을 수 있는 낱말(접미 표제 `ـ…` 는 소리가 없어 뺀다).
  /// 절벽 단어 새 표(assets/data/cliff/words_ar.json)에서 가르치는 낱말 — 「제외」 낱말과 접미 표제(ـ)는 뺀다(절벽 단어 화면에서 눌러 들을 수 있는 것과 같게).
  static Set<String> cliffWordsOf(String json) {
    final out = <String>{};
    for (final x in ((jsonDecode(json) as Map<String, dynamic>)['words'] as List).cast<Map<String, dynamic>>()) {
      final w = (x['word'] ?? '') as String;
      if (w.isEmpty || w.startsWith('ـ') || x['excl'] != null) continue;
      out.add(w);
    }
    return out;
  }

  /// 단어 카드 묶음(json)의 낱말(tx).
  static Set<String> cardWordsOf(String raw) {
    final out = <String>{};
    final d = json.decode(raw);
    if (d is! Map) return out;
    for (final t in (d['themes'] as List? ?? const []).whereType<Map>()) {
      for (final s in (t['sections'] as List? ?? const []).whereType<Map>()) {
        for (final w in (s['words'] as List? ?? const []).whereType<Map>()) {
          final tx = '${w['tx'] ?? ''}';
          if (tx.isNotEmpty) out.add(tx);
        }
      }
    }
    return out;
  }

  /// 저장소들을 읽어 [AchInput] 으로 모은다. 못 읽는 곳은 0 으로 두고 넘어간다.
  static Future<AchInput> gather() async {
    final p = await Prefs.getInstance();
    final svc = AchievementService.instance;
    await _safe<void>(svc.load, null);

    // L0 — 「오늘 마침」 한 날
    final l0 = await _safe(L0Data.load, const <L0Item>[]);
    final l0Days = l0.isEmpty ? 0 : L0Data.days(l0.length);
    final l0Done = (await _safe(L0Data.doneDays, const <int>{})).where((d) => d >= 1 && d <= l0Days).length;

    // 언어감각 — 끝낸 회(참고 회차는 기록하지 않으므로 뺀다)
    final senseIds = await _safe(
        () async => {for (final x in SenseCourse.flat(await SenseCourse.load())) if (x.$2['kind'] != 'ref') '${x.$2['id']}'}, const <String>{});
    final senseDone = (await _safe(SenseCourse.done, const <String>{})).intersection(senseIds).length;

    // 문법 스텝 — 연 스텝
    final steps = await _safe(() async => {for (final l in await GrammarLesson.loadAll()) '${l.number}'}, const <String>{});
    final grammarDone = (await _safe(() => marks('grammar'), const <String>{})).intersection(steps).length;

    // 회화 — 끝까지 들은 편(단계별)
    final dlg = DialogueService.instance;
    await _safe<void>(dlg.ensureLoaded, null);
    final dialogues = [
      for (final r in dlg.regions.toList()..sort())
        if (dlg.list(region: r) case final list) (r, list.where((d) => svc.isDone(d.id)).length, list.length),
    ];

    // 이야기 문장(턴 DB) — 「익힘」 과 문장 말하기 통과
    final turnIds = await _safe(() async => {for (final t in await appDb.select(appDb.turns).get()) t.id}, const <int>{});
    final turnsLearned = await _safe(
        () async => (await appDb.select(appDb.userProgress).get()).where((x) => x.learned && turnIds.contains(x.turnId)).length, 0);
    var speakDone = 0;
    for (final k in p.getKeys()) {
      if (!k.startsWith('speak_best_') || (p.getInt(k) ?? 0) < 1) continue;
      if (turnIds.contains(int.tryParse(k.substring('speak_best_'.length)))) speakDone++;
    }

    // 절벽 단어 — 눌러 들은 낱말
    final cliff = await _safe(() async => cliffWordsOf(await ScriptSync.instance.load('cliff/words_ar.json')), const <String>{});
    final heard = await _safe(() => marks('cliff'), const <String>{});

    // 단어 카드 — 카드 묶음 낱말 중 「외웠어요」(단어 메뉴의 외운 단어 체크와 같은 기록)
    await _safe<void>(MemorizedStore.load, null);
    final cards = await _safe(() async => cardWordsOf(await rootBundle.loadString(assetPath('assets/data/vocab/travel_words.json'))), const <String>{});
    return AchInput(
      glyphDone: svc.glyphCount.clamp(0, totalGlyphForms),
      glyphTotal: totalGlyphForms,
      l0Done: l0Done,
      l0Days: l0Days,
      senseDone: senseDone,
      senseTotal: senseIds.length,
      grammarDone: grammarDone,
      grammarTotal: steps.length,
      dialogues: dialogues,
      turnsLearned: turnsLearned,
      turnsTotal: turnIds.length,
      speakDone: speakDone,
      cliffDone: heard.intersection(cliff).length,
      cliffTotal: cliff.length,
      memorized: MemorizedStore.count,
      wordsDone: cards.where(MemorizedStore.contains).length,
      wordsTotal: cards.length,
      // 공부한 날 = 여기 적은 날 + 예전부터 성과 기록에 남은 날(편 완주·그림 카드·글자 모양)
      days: {...?p.getStringList(_kDays), ...svc.activeDays},
    );
  }

  /// 기록 → 갈래별 달성률 · 배지 20개 · 연속 일수. 전체가 0 인 갈래(자료를 못 읽음)는 뺀다.
  static AchSnapshot build(AchInput i, DateTime now) {
    final streak = streakOf(i.days, now);
    final dlgDone = i.dialogues.fold<int>(0, (s, d) => s + d.$2);
    final dlgAll = i.dialogues.fold<int>(0, (s, d) => s + d.$3);
    final areas = [
      AchArea('glyph', '🔤', '글자 모양', i.glyphDone, i.glyphTotal, '{0} / {1}개'),
      AchArea('l0', '🗣️', 'L0 자주 쓰는 문장', i.l0Done, i.l0Days, '{0} / {1}일'),
      AchArea('sense', '🧠', '언어감각 익히기', i.senseDone, i.senseTotal, '{0} / {1}회'),
      AchArea('grammar', '📐', '문법 단계', i.grammarDone, i.grammarTotal, '{0} / {1}단계'),
      for (final (r, done, total) in i.dialogues)
        AchArea('dlg_$r', '💬', '{0} 회화', done, total, '{0} / {1}편', arg: DialogueService.levelKo[r] ?? r),
      AchArea('turns', '📖', '이야기 문장 익히기', i.turnsLearned, i.turnsTotal, '{0} / {1}문장'),
      AchArea('speak', '🎙️', '문장 말하기', i.speakDone, i.turnsTotal, '{0} / {1}문장'),
      AchArea('cliff', '⛰️', '절벽 단어', i.cliffDone, i.cliffTotal, '{0} / {1}낱말'),
      AchArea('words', '🃏', '단어 카드', i.wordsDone, i.wordsTotal, '{0} / {1}낱말'),
    ].where((a) => a.total > 0).map((a) => a.done > a.total ? AchArea(a.key, a.emoji, a.title, a.total, a.total, a.unit, arg: a.arg) : a).toList();
    bool has(String k) => areas.any((a) => a.key == k && a.complete);
    final badges = [
      AchBadge('glyph1', '🔡', '첫 글자 모양', '낱말을 눌러 글자 모양 하나 보기', i.glyphDone >= 1),
      AchBadge('glyph', '🔤', '글자 박사', '글자 모양을 모두 보기', has('glyph')),
      AchBadge('l0d1', '🌱', 'L0 첫날', 'L0 첫날 문장을 마치기', i.l0Done >= 1),
      AchBadge('l0half', '🌿', 'L0 절반', 'L0 를 절반 마치기', i.l0Days > 0 && i.l0Done * 2 >= i.l0Days),
      AchBadge('l0', '🌳', 'L0 완주', 'L0 문장을 끝까지 마치기', has('l0')),
      AchBadge('sense1', '🧠', '감각의 시작', '언어감각 한 회 끝내기', i.senseDone >= 1),
      AchBadge('sense', '🎓', '언어감각 완주', '언어감각을 모두 끝내기', has('sense')),
      AchBadge('grammar1', '📐', '첫 문법 단계', '문법 단계 하나 열어 보기', i.grammarDone >= 1),
      AchBadge('dlg1', '💬', '첫 회화', '회화 한 편 끝까지 듣기', dlgDone >= 1),
      AchBadge('dlg10', '🗨️', '회화 10편', '회화 10편 끝까지 듣기', dlgDone >= 10),
      AchBadge('dlg30', '📚', '회화 30편', '회화 30편 끝까지 듣기', dlgDone >= 30),
      AchBadge('dlgAll', '🏆', '회화 정복', '회화를 모두 듣기', dlgAll > 0 && dlgDone >= dlgAll),
      AchBadge('speak1', '🎉', '첫 말하기', '문장 말하기에서 한 문장 통과하기', i.speakDone >= 1),
      AchBadge('speak30', '🏅', '말하기 30문장', '문장 말하기에서 30문장 통과하기', i.speakDone >= 30),
      AchBadge('cliff20', '⛰️', '첫 낱말 묶음', '절벽 단어 20개 눌러 듣기', i.cliffDone >= 20),
      AchBadge('memo30', '🧺', '낱말 수집가', '단어 30개를 외웠다고 체크하기', i.memorized >= 30),
      AchBadge('streak3', '✨', '3일 연속', '3일 이어서 공부하기', streak >= 3),
      AchBadge('streak7', '🔥', '7일 연속', '7일 이어서 공부하기', streak >= 7),
      AchBadge('streak30', '🌟', '30일 연속', '30일 이어서 공부하기', streak >= 30),
      AchBadge('all', '👑', '아랍어 유니버스', '모든 갈래를 100% 채우기', areas.isNotEmpty && areas.every((a) => a.complete)),
    ];
    return AchSnapshot(areas, badges, streak, i.days.length);
  }

  static Future<AchSnapshot> snapshot({DateTime? now}) async => build(await gather(), now ?? DateTime.now());

  /// 달성률을 다시 읽게 하는 신호들 — 여기 기록 · 성과 기록(편 완주·글자 모양) · 회화 원고 갱신 · 외운 단어.
  static Listenable get signals =>
      Listenable.merge([tick, AchievementService.instance.changes, DialogueService.instance.revision, MemorizedStore.version]);

  static (String, Future<AchSnapshot>)? _cache;

  /// 같은 기록 상태에서는 한 번만 계산한다(요약 띠와 달성률 탭이 같은 것을 읽는다).
  static Future<AchSnapshot> cached() {
    final k =
        '${tick.value}:${AchievementService.instance.changes.value}:${DialogueService.instance.revision.value}:${MemorizedStore.version.value}:${dayKey(DateTime.now())}';
    if (_cache?.$1 == k) return _cache!.$2;
    final f = snapshot();
    _cache = (k, f);
    return f;
  }
}
