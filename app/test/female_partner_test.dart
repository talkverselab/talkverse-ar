import 'dart:convert';
import 'dart:io';

import 'package:arabic_universe/services/dialogue_service.dart';
import 'package:arabic_universe/services/learner_prefs.dart';
import 'package:flutter_test/flutter_test.dart';

/// 여성 학습자판에서 상대가 남자로 바뀌는 편(l2_04·l2_20, 사용자 결정 12-08) — 배역·제목·장면·대사가 함께 바뀐다.
void main() {
  Dialogue load(String p) => Dialogue.fromJson(json.decode(File(p).readAsStringSync()) as Map<String, dynamic>);
  tearDown(() => LearnerPrefs.gender.value = 'male');

  test('l2_04: 여성판 상대는 유수프(남자), 남성판은 마리암 그대로', () {
    final d = load('assets/data/dialogues/R2/love/l2_04.json');
    LearnerPrefs.gender.value = 'male';
    expect(d.speakers['B'], 'مريم');
    expect(d.voiceGender('B'), 'female');
    expect(d.scene.contains('마리암'), isTrue);
    LearnerPrefs.gender.value = 'female';
    expect(d.speakers['B'], 'يوسف');
    expect(d.voiceGender('B'), 'male');
    expect(d.scene.contains('마리암'), isFalse);
    expect(d.turns[8].tl, contains('شايف حد')); // 남자 화자의 분사
    expect(d.turns[9].tl, contains('تفهم من')); // 남자에게 하는 말
  });

  test('l2_20: 여성판에서 좋아하는 사람은 유수프', () {
    final d = load('assets/data/dialogues/R2/friends/l2_20.json');
    LearnerPrefs.gender.value = 'female';
    expect(d.title.contains('유수프'), isTrue);
    final all = d.turns.map((t) => '${t.tl} ${t.ko}').join(' ');
    expect(all.contains('مريم') || all.contains('마리암'), isFalse);
    LearnerPrefs.gender.value = 'male';
    expect(d.title.contains('마리암'), isTrue);
  });
}
