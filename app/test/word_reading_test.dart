import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 절벽 단어 읽기 — 이집트 입말 소리이고, 뜻마다 소리가 다른 낱말은 뜻 차례대로 「/」 로 나눠 다 보인다(12-26).
void main() {
  final words = ((json.decode(File('assets/data/cliff/words_ar.json').readAsStringSync()) as Map)['words'] as List).cast<Map<String, dynamic>>();
  final rd = {for (final w in words) w['word'] as String: w['reading'] as String};

  test('글말 소리로 적혀 있던 읽기', () {
    const want = {'نجم': '니금', 'أثبت': '아스바트', 'دولة': '다울라', 'مولى': '마울라', 'مارس': '마리스', 'بارك': '바릭', 'راقب': '라이브', 'جاوب': '가위브', 'تنهد': '이트나히드', 'أكمل': '아크말'};
    want.forEach((w, r) => expect(rd[w], r, reason: w));
  });

  test('소리가 둘 이상인 낱말은 다 보인다', () {
    const want = {'قريب': '우라이브/아리브', 'قسم': '아삼/이슴', 'حر': '하르/호르', 'وصل': '위실/왓살', 'علم': '일름/알람/알림'};
    want.forEach((w, r) => expect(rd[w], r, reason: w));
  });
}
