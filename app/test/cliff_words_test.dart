import 'dart:convert';
import 'dart:io';

import 'package:arabic_universe/core/cliff.dart';
import 'package:flutter_test/flutter_test.dart';

/// 절벽 단어 표(assets/data/cliff/*.json, tools/freq/build_cliff_app_ar.py)와 core/cliff.dart 의 숫자가 같은지.
void main() {
  final levels = json.decode(File('assets/data/cliff/levels_ar.json').readAsStringSync()) as Map<String, dynamic>;
  final words = ((json.decode(File('assets/data/cliff/words_ar.json').readAsStringSync()) as Map<String, dynamic>)['words'] as List)
      .cast<Map<String, dynamic>>();

  test('단계 이름·끝 순위·누적 % 가 cliff.dart 와 같다', () {
    final lv = (levels['levels'] as List).cast<Map<String, dynamic>>();
    expect(levels['cap'], kWordCap);
    expect(lv.map((l) => l['key']).toList(), kCliffNames);
    expect(lv.take(4).map((l) => l['to']).toList(), kWordCliffs);
    expect(lv.last['to'], kWordCap);
    expect(lv.take(4).map((l) => (l['cum'] as num).toDouble()).toList(), kWordCliffPcts);
    expect((lv.last['cum'] as num).toDouble(), kWordCapPct);
  });

  test('낱말 1~1,544위가 빠짐없이, 단계가 순위와 맞고, 가르치는 낱말은 뜻·독음이 있다', () {
    expect(words.map((w) => w['rank']).toList(), List.generate(kWordCap, (i) => i + 1));
    for (final w in words) {
      expect(w['level'], cliffLevelOf(w['rank'] as int), reason: '${w['rank']}');
      if (w['excl'] == null) {
        expect((w['ko'] as String).isNotEmpty && (w['reading'] as String).isNotEmpty, isTrue, reason: '${w['rank']} ${w['lemma']}');
      }
    }
    expect(jsonEncode(levels).contains('L0A') || jsonEncode(words).contains('"L0A"'), isFalse);
  });
}
