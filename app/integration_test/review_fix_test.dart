// 외부 리뷰 수정 확인(12-13) — L0 동네 지도 · 결제 창(닫기 X·카이로 말 한 줄).
// 실행: python3 tools/pane_shots.py <UDID> ~/talkverse/READY/shots/ar/review_fix integration_test/review_fix_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arabic_universe/core/l10n.dart';
import 'package:arabic_universe/data/db/app_database.dart';
import 'package:arabic_universe/data/db/seed_loader.dart';
import 'package:arabic_universe/main.dart';
import 'package:arabic_universe/screens/l0_course_screen.dart';
import 'package:arabic_universe/screens/paywall_screen.dart';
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

  testWidgets('review fix', timeout: const Timeout(Duration(minutes: 15)), (t) async {
    appDb = AppDatabase();
    await SeedLoader(appDb).seedIfNeeded();
    await KoReadingPrefs.load();
    await LearnerPrefs.load();
    await AchievementService.instance.load();
    await DialogueService.instance.ensureLoaded();
    await UiLang.set('en');
    await t.pumpWidget(const ArabicUniverseApp());
    await wait(t, 5000);

    await push(t, const L0CourseScreen());
    await shot(t, '01_l0_map_en');
    await back(t);
    PaywallScreen.show(t.element(find.byType(Scaffold).first));
    await wait(t, 3000);
    await shot(t, '02_paywall_en');
  });
}
