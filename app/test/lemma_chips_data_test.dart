import 'dart:convert';
import 'dart:io';

import 'package:arabic_universe/services/word_lookup.dart';
import 'package:flutter_test/flutter_test.dart';

/// 낱말 칩은 그 문장에 있는 낱말만 — 문장을 고치고 칩을 안 고치면 엉뚱한 낱말·뜻이 나온다(12-26 전수 검토에서 22개).
void main() {
  test('칩의 「문장 속 꼴」이 모두 그 문장에 있다', () {
    final bad = <String>[];
    var n = 0;
    void walk(dynamic o, String file) {
      if (o is Map) {
        for (final f in ['', '_f']) {
          final l = o['lemmas$f'];
          if (l is! List || l.isEmpty) continue;
          final s = [for (final k in ['es$f', 'tl$f', 'ar$f', 'es', 'tl', 'ar']) o[k]].whereType<String>().firstOrNull;
          if (s == null) continue;
          for (final x in l.whereType<List>()) {
            n++;
            if (!WordLookup.key(s).contains(WordLookup.key('${x[0]}'))) bad.add('$file ${x[0]} ← $s');
          }
        }
        o.values.forEach((v) => walk(v, file));
      } else if (o is List) {
        for (final v in o) {
          walk(v, file);
        }
      }
    }

    for (final d in ['dialogues', 'sentences', 'grammar']) {
      for (final f in Directory('assets/data/$d').listSync(recursive: true).whereType<File>()) {
        if (!f.path.endsWith('.json') || f.path.endsWith('dialogues/L1.json')) continue;
        walk(json.decode(f.readAsStringSync()), f.path);
      }
    }
    expect(n, greaterThan(3000));
    expect(bad, isEmpty);
  });
}
