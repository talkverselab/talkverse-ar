import '../core/embed_env.dart';
import '../core/blocked_words.dart';
import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'dialogue_service.dart' show Lemma;
import 'script_sync.dart';

/// 앱 단어장(절벽 단어 표 cliff/words_ar.json · 옛 절벽 CSV, 그다음 옛 빈도 단어 CSV) 찾기 — 문장 레마 칩용(2026-11-04, 일본어앱 `WordService.byLemmas` 의 아랍어판).
/// 철자는 모음 부호·타트윌을 지우고 أإآ→ا · ى→ي · ة→ه 로 맞춰 비교한다(레마와 단어장의 철자 차이 흡수).
class WordEntry {
  final String word, ko, rd;
  const WordEntry(this.word, this.ko, this.rd);
}

class WordLookup {
  WordLookup._();
  static final WordLookup instance = WordLookup._();
  final Map<String, WordEntry> _byKey = {};
  final Map<String, WordEntry> _exact = {}; // 철자 그대로 — 맞춘 열쇠가 같은 다른 낱말(إله 신 / آلة 기계, كره 싫어하다 / كرة 공)을 가른다
  Future<void>? _loading;

  static final _diac = RegExp(r'[ً-ْٰـ]');
  static String key(String w) =>
      w.replaceAll(_diac, '').replaceAll(RegExp('[أإآ]'), 'ا').replaceAll('ى', 'ي').replaceAll('ة', 'ه').trim();

  void _add(WordEntry e, {bool exact = false}) {
    if (exact) _exact.putIfAbsent(e.word, () => e);
    _byKey.putIfAbsent(key(e.word), () => e);
  }

  Future<void> _load() async {
    try {
      // 이집트 구어 절벽 단어가 먼저(뜻·독음이 구어 기준). 접미 표제(ـها 등)는 낱말이 아니라 찾기에서 뺀다.
      // 새 표(cliff/words_ar.json, 1~1,544위)가 먼저, 그 밖은 옛 표(2,000위)로 채운다.
      try {
        final j = json.decode(await ScriptSync.instance.load('cliff/words_ar.json')) as Map<String, dynamic>;
        for (final r in (j['words'] as List).cast<Map<String, dynamic>>()) {
          final w = '${r['word'] ?? ''}'.trim();
          final ko = '${r['ko'] ?? ''}'.trim();
          if (w.isEmpty || w.startsWith('ـ') || ko.isEmpty || r['excl'] != null) continue;
          _add(WordEntry(w, ko, '${r['reading'] ?? ''}'.trim()), exact: true); // 옛 표는 표준어 뜻이 섞여 철자 우선을 쓰지 않는다
        }
      } catch (_) {}
      final cliff = const CsvToListConverter(eol: '\n', shouldParseNumbers: false).convert(await rootBundle.loadString(assetPath('assets/data/freq/lang_ar_cliff.csv')));
      for (final r in cliff.skip(1)) {
        if (r.length < 4) continue;
        final w = '${r[1]}'.trim();
        if (w.isEmpty || w.startsWith('ـ') || kBlockedWords.contains(w)) continue;
        _add(WordEntry(w, '${r[3]}'.trim(), '${r[2]}'.trim()));
      }
      final rows = const CsvToListConverter(eol: '\n').convert(await rootBundle.loadString(assetPath('assets/data/freq/lang_es_top.csv')));
      for (final r in rows.skip(1)) {
        if (r.length < 5) continue;
        final w = '${r[1]}'.trim();
        if (w.isEmpty || kBlockedWords.contains(w)) continue;
        _add(WordEntry(w, '${r[4]}'.trim(), ''));
      }
    } catch (_) {}
  }

  /// 절벽 단어 표에 적힌 철자 그대로 찾는다(「새 단어」용 — 읽기·뜻이 표와 늘 같다). 없으면 null.
  Future<WordEntry?> exact(String word) async {
    await (_loading ??= _load());
    return _exact[word];
  }

  /// 레마들 → 단어장 항목(기본형으로 찾고, 없으면 문장 속 꼴로; 없는 것은 빠짐).
  Future<Map<String, WordEntry>> byLemmas(Iterable<Lemma> lemmas) async {
    await (_loading ??= _load());
    final out = <String, WordEntry>{};
    for (final l in lemmas) {
      final e = _exact[l.base] ?? _byKey[key(l.base)] ?? _byKey[key(l.surface)];
      if (e != null) out[l.base] = e;
    }
    return out;
  }
}
