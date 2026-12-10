// 영어 화면 네 곳 확인(uk 12-10 EN_SCREEN_CHECK) — 언어감각·접사(사알투무니하)·커리큘럼·글자 시트.
// 실행: python3 tools/pane_shots.py <UDID> ~/talkverse/READY/shots/ar/en_check integration_test/en_check_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arabic_universe/core/l10n.dart';
import 'package:arabic_universe/data/db/app_database.dart';
import 'package:arabic_universe/data/db/seed_loader.dart';
import 'package:arabic_universe/main.dart';
import 'package:arabic_universe/screens/curriculum_screen.dart';
import 'package:arabic_universe/screens/legacy/ar_alphabet_screen.dart';
import 'package:arabic_universe/screens/letter_chart_screen.dart';
import 'package:arabic_universe/screens/sense_course_screen.dart';
import 'package:arabic_universe/services/achievement_service.dart';
import 'package:arabic_universe/services/dialogue_service.dart';
import 'package:arabic_universe/services/ko_reading.dart';
import 'package:arabic_universe/services/learner_prefs.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> wait(WidgetTester t, int ms) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    while (DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester t, String name) async {
    await wait(t, 2500);
    // ignore: avoid_print
    print('SHOT:$name');
    await wait(t, 6000);
  }

  NavigatorState nav(WidgetTester t) => Navigator.of(t.element(find.byType(Scaffold).first));
  Future<void> push(WidgetTester t, Widget w) async {
    nav(t).push(MaterialPageRoute(builder: (_) => w));
    await wait(t, 2500);
  }

  Future<void> back(WidgetTester t) async {
    nav(t).popUntil((r) => r.isFirst);
    await wait(t, 800);
  }

  Future<void> down(WidgetTester t, double dy) async {
    final sc = find.byType(Scrollable);
    if (sc.evaluate().isEmpty) return;
    await t.drag(sc.last, Offset(0, -dy));
    await wait(t, 800);
  }

  testWidgets('en check', timeout: const Timeout(Duration(minutes: 15)), (t) async {
    appDb = AppDatabase();
    await SeedLoader(appDb).seedIfNeeded();
    await KoReadingPrefs.load();
    await LearnerPrefs.load();
    await AchievementService.instance.load();
    await DialogueService.instance.ensureLoaded();
    await UiLang.set('en');
    await t.pumpWidget(const ArabicUniverseApp());
    await wait(t, 5000);

    // ① 언어감각 목록 · 한 회차 본문
    await push(t, const SenseCourseScreen());
    await shot(t, '01_sense_list_en');
    await back(t);
    await push(t, const SenseLessonScreen(index: 0));
    await shot(t, '02_sense_lesson_en');
    await down(t, 700);
    await shot(t, '03_sense_lesson_more_en');
    await back(t);
    await push(t, const SenseLessonScreen(index: 1));
    await shot(t, '04_sense_reference_en');
    await back(t);
    // ② 접사(사알투무니하 — 이 앱의 어근·접사 메뉴)
    await push(t, const ArAlphabetScreen());
    await shot(t, '05_affix_letters_en');
    await back(t);
    // ③ 커리큘럼
    await push(t, const CurriculumScreen());
    await shot(t, '06_curriculum_en');
    await back(t);
    // ④ 글자 시트
    await push(t, const LetterChartScreen());
    await shot(t, '07_letters_en');
    final b = find.text('ب');
    if (b.evaluate().isNotEmpty) {
      await t.tap(b.first);
      await wait(t, 2000);
      await shot(t, '08_letter_sheet_en');
      await down(t, 600);
      await shot(t, '09_letter_sheet_more_en');
    }
    await back(t);
    await UiLang.set('ko');
  });
}
