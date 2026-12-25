// 토크버스 필수 회화(uk 12-14): 편 파일의 series 가 있으면 필수 줄에, 서버 원고에서 빼면 내려간다(편 id 를 코드에 박지 않음).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:arabic_universe/services/dialogue_service.dart';

void main() {
  test('series 가 있으면 필수, 빼면 일반 편', () {
    final raw = jsonDecode(File('assets/data/dialogues/R1/life/tv_01.json').readAsStringSync()) as Map<String, dynamic>;
    expect(Dialogue.fromJson(raw).essential, isTrue);
    expect(Dialogue.fromJson(raw).series, '토크버스 필수 회화');
    final without = Map<String, dynamic>.from(raw)..remove('series');
    expect(Dialogue.fromJson(without).essential, isFalse);
  });

  test('필수 회화 원고(tv_)가 모두 series 를 갖는다', () {
    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>().where((f) => f.path.contains('/tv_'))) {
      final d = Dialogue.fromJson(jsonDecode(f.readAsStringSync()) as Map<String, dynamic>);
      expect(d.essential, isTrue, reason: f.path);
      expect(d.turns.length, greaterThanOrEqualTo(9));
    }
  });
}
