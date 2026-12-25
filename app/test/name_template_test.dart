import 'dart:convert';
import 'dart:io';

import 'package:arabic_universe/core/l10n.dart';
import 'package:flutter_test/flutter_test.dart';

/// 이름 자리({name})가 든 회화 문장이 고른 화면 언어로 나오는지 — 영어 뜻풀이의 틀이 먼저 걸려 영어로 나오던 것(12-26).
void main() {
  tearDown(() => UiLang.debugSet('ko', const {}));

  Map<String, String> names(String code) => {
        for (final f in (Directory('data/i18n/content_tr/$code').listSync().whereType<File>().toList()..sort((a, b) => a.path.compareTo(b.path))))
          for (final e in (json.decode(f.readAsStringSync()) as Map<String, dynamic>).entries)
            if (e.key.contains('{name}') && '${e.value}'.contains('{name}')) e.key: '${e.value}',
      };
  String bundle(Map<String, String> m) =>
      json.encode({'s': {}, 'c': {}, 't': [for (final e in m.entries) [e.key.replaceAll('{name}', '{0}'), e.value.replaceAll('{name}', '{0}')]]});
  String fill(String x) => x.replaceAll('{name}', 'Stella');

  final en = bundle(names('en'));
  for (final (code, _, _) in UiLang.langs.where((l) => l.$1 != 'ko')) {
    test('$code: 이름 든 문장이 고른 언어로', () {
      final want = names(code);
      expect(want.length, greaterThan(200));
      final ui = File('assets/data/i18n/$code.json').readAsStringSync();
      final uiOnly = json.encode({...json.decode(ui) as Map<String, dynamic>, 't': []});
      // ① 새 앱: 화면 문구에 이름 틀이 없어도 고른 언어 뜻풀이가 영어보다 먼저 ② 올린 묶음 그대로
      for (final u in [uiOnly, ui]) {
        UiLang.debugApply(code, u, [en, if (code != 'en') bundle(want)]);
        final bad = [for (final e in want.entries) if (UiLang.tr(fill(e.key)) != fill(e.value)) '${e.key} → ${UiLang.tr(fill(e.key))}'];
        expect(bad, isEmpty);
      }
      // ③ 깔린 앱(영어 틀이 먼저): 화면 문구 묶음의 이름 틀만으로 고른 언어가 나온다
      UiLang.debugApply(code, ui, [en]);
      expect([for (final e in want.entries) if (UiLang.tr(fill(e.key)) != fill(e.value)) e.key], isEmpty);
    });
  }
}
