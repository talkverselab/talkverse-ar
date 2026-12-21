// 토크버스 필수 회화(12-14) — 회화 목록 맨 위 「★ 필수」 줄(한국어·영어 화면).
// 실행: flutter test integration_test/essential_test.dart -d <UDID> (SHOT: 줄마다 simctl 로 찍음)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arabic_universe/core/l10n.dart';
import 'package:arabic_universe/data/db/app_database.dart';
import 'package:arabic_universe/data/db/seed_loader.dart';
import 'package:arabic_universe/main.dart';
import 'package:arabic_universe/screens/dialogue_screen.dart';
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

  testWidgets('essential row', timeout: const Timeout(Duration(minutes: 15)), (t) async {
    appDb = AppDatabase();
    await SeedLoader(appDb).seedIfNeeded();
    await KoReadingPrefs.load();
    await LearnerPrefs.load();
    await AchievementService.instance.load();
    await DialogueService.instance.ensureLoaded();
    await UiLang.set('en');
    await t.pumpWidget(const ArabicUniverseApp());
    await wait(t, 5000);

    await push(t, const DialogueHomeScreen());
    await shot(t, '01_essential_en');
    await back(t);
    await UiLang.set('ko');
    await wait(t, 1500);
    await push(t, const DialogueHomeScreen());
    await shot(t, '02_essential_ko');
  });
}
