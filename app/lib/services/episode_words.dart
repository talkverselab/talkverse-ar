import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/prefs.dart';
import 'dialogue_service.dart';
import 'script_sync.dart';
import 'word_lookup.dart';

/// 회화 편마다의 새 낱말 — `assets/data/vocab/episode_words.json`(만들기 `tools/build_episode_words.py`, 서버 원고로도 바뀐다).
/// 표에는 낱말 철자만 있고 읽기·뜻은 절벽 단어 표([WordLookup])에서 찾는다. 페르시아어앱의 「새 단어」·「누적 단어 포함」을 옮김(2026-12-27).
class EpisodeWords {
  EpisodeWords._();
  static const _pref = 'dialogue_cum_words';
  static Map<String, List<String>> _table = const {};
  static int? _rev; // 읽은 원고 번호 — 서버 원고가 바뀌면 다시 읽는다
  static Future<void>? _loading;
  static final ValueNotifier<int> _tick = ValueNotifier(0);

  /// 「누적 단어 포함」 — 앞에서 배운 낱말에도 줄을 긋는다. 켜진 것이 기본(지금까지 단어장 낱말 모두에 줄이 있었다).
  static final ValueNotifier<bool> cumulative = ValueNotifier(true);

  /// 표를 읽었거나 단추를 눌렀을 때 — 회화 화면이 듣는다.
  static final Listenable changes = Listenable.merge([cumulative, _tick]);

  /// 표를 읽는다. 이미 지금 원고로 읽었으면 그대로.
  static Future<void> init() => _loading ??= _load().whenComplete(() => _loading = null);

  static Future<void> _load() async {
    try {
      await ScriptSync.instance.init();
      final rev = ScriptSync.instance.shownRev;
      if (_rev == rev) return;
      if (_rev == null) cumulative.value = (await Prefs.getInstance()).getBool(_pref) ?? true;
      final j = json.decode(await ScriptSync.instance.load('vocab/episode_words.json')) as Map<String, dynamic>;
      _table = {for (final e in (j['episodes'] as Map<String, dynamic>).entries) e.key: (e.value as List).cast<String>()};
      _rev = rev;
      _tick.value++;
    } catch (_) {/* 표가 없으면 「새 단어」 없이, 줄은 지금까지처럼 */}
  }

  static Future<void> toggle() async {
    cumulative.value = !cumulative.value;
    await (await Prefs.getInstance()).setBool(_pref, cumulative.value);
  }

  /// 이 편의 새 낱말(단어장 철자). 표에 없는 편(맞춤 회화 등)은 null.
  static Set<String>? freshOf(String id) => _table[id]?.toSet();

  /// 이 편의 새 낱말(나오는 차례) — 읽기·뜻과 함께. 단어 표에 없는 것은 건너뛴다.
  static Future<List<WordEntry>> of(Dialogue d) async {
    await init();
    return [for (final w in _table[d.id] ?? const <String>[]) ?await WordLookup.instance.exact(w)];
  }
}
