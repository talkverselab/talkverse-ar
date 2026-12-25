import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 한국어 뜻 글자로 번역을 찾으므로, 글자가 같은 다른 말끼리는 뜻을 갈라 적는다(uk 12-26 HOMOGRAPH).
void main() {
  final cliff = ((json.decode(File('assets/data/cliff/words_ar.json').readAsStringSync()) as Map)['words'] as List).cast<Map<String, dynamic>>();
  final topic = [
    for (final t in (json.decode(File('assets/data/vocab/travel_words.json').readAsStringSync()) as Map)['themes'] as List)
      for (final s in t['sections'] as List) ...(s['words'] as List).cast<Map<String, dynamic>>(),
  ];

  test('섞였던 뜻이 갈라져 있고 21개 언어 번역이 있다', () {
    String ko(List<Map<String, dynamic>> l, String k, String w) => l.firstWhere((x) => x[k] == w)['ko'] as String;
    final split = {
      for (final w in ['هو', 'جرى', 'تليفون', 'كم', 'موظف']) ko(cliff, 'word', w),
      for (final w in ['يقول', 'يحدث', 'قام', 'حصل', 'رؤية', 'تلك', 'ظهر', 'ترى']) ko(topic, 'tx', w),
    };
    expect(split.intersection({'그', '전화', '직원', '얼마나', '말하다', '일어나다', '보다', '봄, 시각', '나타났다, 등'}), isEmpty);
    final dirs = Directory('data/i18n/content_tr').listSync().whereType<Directory>().toList();
    expect(dirs.length, 21);
    for (final d in dirs) {
      final tr = {
        for (final a in ['cliff', 'vocab']) ...(json.decode(File('${d.path}/$a.json').readAsStringSync()) as Map<String, dynamic>),
      };
      expect(split.where((k) => '${tr[k] ?? ''}'.isEmpty), isEmpty, reason: d.path);
    }
  });

  test('주제 낱말 카드는 아랍어 낱말만 있다', () {
    expect([for (final w in topic) if (!RegExp(r'[\u0600-\u06FF]').hasMatch('${w['tx']}')) w['tx']], isEmpty);
  });
}
