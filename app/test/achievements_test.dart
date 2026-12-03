import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:arabic_universe/core/prefs.dart';
import 'package:arabic_universe/screens/sense_course_screen.dart';
import 'package:arabic_universe/services/achievements.dart';

/// 달성률·배지·연속 일수(베트남어앱에서 옮김, 2026-12-03).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 12, 3, 21);
  String day(int back) => Achieve.dayKey(DateTime(now.year, now.month, now.day - back));

  group('연속 일수', () {
    test('오늘까지 이어진 날, 오늘 안 했으면 어제까지', () {
      expect(Achieve.streakOf({}, now), 0);
      expect(Achieve.streakOf({day(0), day(1), day(2)}, now), 3);
      expect(Achieve.streakOf({day(1), day(2)}, now), 2); // 오늘은 아직
      expect(Achieve.streakOf({day(0), day(2), day(3)}, now), 1); // 어제 끊김
      expect(Achieve.streakOf({day(2), day(3)}, now), 0);
    });
    test('달·해를 넘어도 달력 날짜로 센다', () {
      final jan1 = DateTime(2027, 1, 1, 8);
      expect(Achieve.streakOf({'2027-01-01', '2026-12-31', '2026-12-30'}, jan1), 3);
      expect(Achieve.dayKey(DateTime(2026, 3, 9)), '2026-03-09');
    });
  });

  group('달성률', () {
    test('갈래마다 같은 무게, 전체가 0 인 갈래는 뺀다, 넘치는 수는 전체로 자른다', () {
      final s = Achieve.build(
        const AchInput(l0Done: 5, l0Days: 10, senseDone: 0, senseTotal: 0, grammarDone: 9, grammarTotal: 4, glyphDone: 0, glyphTotal: 40),
        now,
      );
      expect(s.areas.map((a) => a.key), ['glyph', 'l0', 'grammar']);
      expect(s.area('grammar')!.done, 4);
      expect(s.area('grammar')!.complete, isTrue);
      expect(s.area('l0')!.pct, 50);
      expect(s.overall, 50); // (0 + 0.5 + 1) / 3
    });
    test('회화는 단계마다 막대 하나', () {
      final s = Achieve.build(const AchInput(dialogues: [('L1', 3, 10), ('R1', 0, 5)]), now);
      expect(s.areas.map((a) => a.key), ['dlg_L1', 'dlg_R1']);
      expect(s.area('dlg_L1')!.pct, 30);
    });
    test('기록이 없으면 0%', () {
      final s = Achieve.build(const AchInput(l0Days: 10, turnsTotal: 100, cliffTotal: 1500), now);
      expect(s.overall, 0);
      expect(s.earned, 0);
      expect(s.streak, 0);
    });
  });

  group('배지 20개', () {
    bool got(AchSnapshot s, String id) => s.badges.firstWhere((b) => b.id == id).earned;
    test('20개, id 겹침 없음', () {
      final s = Achieve.build(const AchInput(), now);
      expect(s.badges.length, 20);
      expect({for (final b in s.badges) b.id}.length, 20);
    });
    test('조건', () {
      final s = Achieve.build(
        AchInput(
          glyphDone: 1,
          glyphTotal: 40,
          l0Done: 5,
          l0Days: 10,
          senseDone: 1,
          senseTotal: 30,
          grammarDone: 1,
          grammarTotal: 20,
          dialogues: const [('L1', 10, 40)],
          speakDone: 1,
          turnsTotal: 300,
          cliffDone: 19,
          cliffTotal: 1500,
          memorized: 30,
          days: {day(0), day(1), day(2)},
        ),
        now,
      );
      for (final id in ['glyph1', 'l0d1', 'l0half', 'sense1', 'grammar1', 'dlg1', 'dlg10', 'speak1', 'memo30', 'streak3']) {
        expect(got(s, id), isTrue, reason: id);
      }
      for (final id in ['glyph', 'l0', 'sense', 'dlg30', 'dlgAll', 'speak30', 'cliff20', 'streak7', 'streak30', 'all']) {
        expect(got(s, id), isFalse, reason: id);
      }
      expect(s.streak, 3);
      expect(s.studyDays, 3);
    });
    test('모든 갈래 100% → 아랍어 유니버스', () {
      final s = Achieve.build(const AchInput(l0Done: 10, l0Days: 10, dialogues: [('L1', 4, 4)], wordsDone: 2, wordsTotal: 2), now);
      expect(got(s, 'l0'), isTrue);
      expect(got(s, 'dlgAll'), isTrue);
      expect(got(s, 'all'), isTrue);
      expect(s.overall, 100);
    });
  });

  test('절벽 단어 표: 제외 낱말 · 접미 표제 뺌', () {
    const js = '{"words":[{"rank":1,"word":"في"},{"rank":2,"word":"ـها"},{"rank":3,"word":"من"},{"rank":4,"word":"صوت","excl":"음향 자막"}]}';
    expect(Achieve.cliffWordsOf(js), {'في', 'من'});
    final real = Achieve.cliffWordsOf(File('assets/data/cliff/words_ar.json').readAsStringSync());
    expect(real.length, greaterThan(1300));
    expect(real.length, lessThan(1544));
    expect(real.any((w) => w.startsWith('ـ')), isFalse);
  });

  test('단어 카드 묶음 낱말', () {
    final raw = File('assets/data/vocab/travel_words.json').readAsStringSync();
    expect(Achieve.cardWordsOf(raw), isNotEmpty);
    expect(Achieve.cardWordsOf('{"themes":[{"sections":[{"words":[{"tx":"a"},{"tx":""}]}]}]}'), {'a'});
  });

  group('기록', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('mark·touch 는 언어 접두 키에 오늘을 적고, clear 가 지운다', () async {
      await Achieve.mark('grammar', '3');
      await Achieve.mark('grammar', '3');
      expect(await Achieve.marks('grammar'), {'3'});
      final raw = await SharedPreferences.getInstance();
      expect(raw.getStringList('ar_ach_grammar'), ['3']);
      expect(raw.getStringList('ar_ach_days'), [Achieve.dayKey(DateTime.now())]);
      await Achieve.touch(now: DateTime(2026, 12, 1));
      expect((await Prefs.getInstance()).getStringList('ach_days')!.length, 2);
      await Achieve.clear();
      expect(await Achieve.marks('grammar'), isEmpty);
      expect(raw.getStringList('ar_ach_days'), isNull);
    });

    test('기존 사용자 기록(L0·언어감각·성과 기록)을 그대로 읽는다', () async {
      final sense = SenseCourse.flat(await SenseCourse.load()).firstWhere((x) => x.$2['kind'] != 'ref');
      SharedPreferences.setMockInitialValues({
        'ar__migrated_v1': true,
        'ar_l0_done_days': ['1', '2'],
        'ar_sense_course_done': ['${sense.$2['id']}'],
        'ar_achievements_v1': jsonEncode({
          'episodes': {},
          'cards': {},
          'daily': {
            '2026-11-30': {'glyphs': 2},
          },
          'glyphs': ['ب:init', 'ب:iso'],
        }),
      });
      final i = await Achieve.gather();
      expect(i.l0Done, 2);
      expect(i.l0Days, 10);
      expect(i.senseDone, 1);
      expect(i.glyphDone, 2);
      expect(i.days, contains('2026-11-30'));
      final s = Achieve.build(i, now);
      expect(s.overall, greaterThan(0));
      expect(s.badges.firstWhere((b) => b.id == 'l0d1').earned, isTrue);
    });
  });
}
