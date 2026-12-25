import 'dart:convert';
import 'dart:io';

import 'package:arabic_universe/core/l10n.dart';
import 'package:arabic_universe/services/dialogue_service.dart';
import 'package:arabic_universe/services/word_lookup.dart';
import 'package:flutter_test/flutter_test.dart';

/// 화면에 나올 낱말 뜻 = 낱말 뜻 번역(uk 12-26 WORDCHECK2 가·나·라).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => UiLang.debugSet('ko', const {}));
  dynamic read(String p) => json.decode(File(p).readAsStringSync());

  final kos = <String>{
    for (final w in read('assets/data/cliff/words_ar.json')['words'] as List)
      if (w['excl'] == null) '${w['ko']}',
    for (final t in read('assets/data/vocab/travel_words.json')['themes'] as List)
      for (final s in t['sections'] as List)
        for (final w in s['words'] as List) '${w['ko']}',
    for (final w in read('data/i18n/content_src/chips.json') as List) '${w['ko']}',
  }..removeWhere((k) => !RegExp('[가-힣]').hasMatch(k));

  for (final (code, _, _) in UiLang.langs.where((l) => l.$1 != 'ko')) {
    test('$code: 낱말 뜻이 화면 문구 번역에 가리지 않고, 두 번 옮겨도 그대로', () {
      final ui = read('assets/data/i18n/$code.json') as Map<String, dynamic>;
      final uiKeys = (ui['s'] as Map).keys.toSet();
      final tr = <String, String>{
        for (final f in (Directory('data/i18n/content_tr/$code').listSync().whereType<File>().toList()..sort((a, b) => a.path.compareTo(b.path))))
          for (final e in (read(f.path) as Map<String, dynamic>).entries)
            if ('${e.value}'.isNotEmpty) e.key: '${e.value}',
      };
      // tools/i18n/pack_content.py 와 같은 갈래: 화면 문구와 겹치면 c, 아니면 s
      final content = json.encode({
        's': {for (final e in tr.entries) if (!uiKeys.contains(e.key)) e.key: e.value},
        'c': {for (final e in tr.entries) if (uiKeys.contains(e.key)) e.key: e.value},
        't': [],
      });
      UiLang.debugApply(code, json.encode(ui), [content]);
      final bad = <String>[];
      for (final k in kos) {
        final shown = UiLang.trWord(k);
        if (shown != tr[k]) bad.add('$k → $shown (뜻 ${tr[k]})');
        if (UiLang.show(shown) != shown || UiLang.trWord(shown) != shown) bad.add('두 번: $k → $shown');
      }
      expect(bad, isEmpty);
    });
  }

  test('맞춘 열쇠가 같은 다른 낱말은 철자대로 찾는다', () async {
    final r = await WordLookup.instance.byLemmas(const [Lemma('إله', 'إله', ''), Lemma('آلة', 'آلة', ''), Lemma('كره', 'كره', ''), Lemma('كرة', 'كرة', '')]);
    expect({for (final e in r.entries) e.key: e.value.ko}, {'إله': '신', 'آلة': '기계', 'كره': '싫어하다', 'كرة': '공'});
  });
}
