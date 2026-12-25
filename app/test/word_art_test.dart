import 'dart:convert';
import 'dart:io';

import 'package:arabic_universe/services/art_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('낱말 그림 — 낱말이 맞을 때만, 순위가 같은 남의 그림은 붙이지 않는다', () async {
    final art = ArtService.instance
      ..setForTest(json.encode({
        'base': 'https://x/art/',
        'items': [
          {'word': 'هدى', 'rank': 327, 'key_512': 'huda.webp'},
          {'word': 'ٱستمتع', 'rank': 5, 'key_512': 'enjoy.webp'},
          {'word': 'نادى', 'rank': 6, 'key_512': 'club.webp'},
          {'word': 'أمام', 'rank': 7, 'key_512': 'front.webp'},
        ],
      }));
    expect(await art.urlFor('هدى'), 'https://x/art/huda.webp');
    expect(await art.urlFor('اعتقد'), isNull); // 단어표 327위
    // 표기만 다른 같은 낱말
    expect(await art.urlFor('استمتع'), 'https://x/art/enjoy.webp');
    expect(await art.urlFor('نادي'), 'https://x/art/club.webp');
    // 비슷하게 적지만 다른 낱말
    expect(await art.urlFor('إمام'), isNull);
  });

  test('단어표 — 사람 이름으로만 쓰는 낱말은 가르치지 않는 낱말(excl)로 표시돼 있다', () {
    final words = ((json.decode(File('assets/data/cliff/words_ar.json').readAsStringSync()) as Map)['words'] as List).cast<Map<String, dynamic>>();
    final names = [for (final w in words) if (w['excl'] == null && '${w['ko']}'.endsWith('(이름)') && !'${w['ko']}'.contains(';')) w['word']];
    expect(names, isEmpty);
  });
}
