// 심사 준비 화면 캡처(uk 공지 12-08) — 화면마다 'SHOT:<이름>' 을 찍으면 tools/pane_shots.py 가 시뮬레이터 화면을 저장한다.
// 실행: python3 tools/pane_shots.py <아이폰 UDID> <출력폴더> integration_test/ready_shots_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arabic_universe/core/l10n.dart';
import 'package:arabic_universe/data/db/app_database.dart';
import 'package:arabic_universe/data/db/seed_loader.dart';
import 'package:arabic_universe/data/entitlement.dart';
import 'package:arabic_universe/data/purchase.dart';
import 'package:arabic_universe/main.dart';
import 'package:arabic_universe/screens/about_screen.dart';
import 'package:arabic_universe/screens/appendix_screen.dart';
import 'package:arabic_universe/screens/chunk_search_screen.dart';
import 'package:arabic_universe/screens/dialogue_screen.dart';
import 'package:arabic_universe/screens/grammar_lesson_screen.dart';
import 'package:arabic_universe/screens/l0_course_screen.dart';
import 'package:arabic_universe/screens/legacy/ar_alphabet_screen.dart';
import 'package:arabic_universe/screens/letter_chart_screen.dart';
import 'package:arabic_universe/screens/login_screen.dart';
import 'package:arabic_universe/screens/sense_course_screen.dart';
import 'package:arabic_universe/screens/speaking_practice_screen.dart';
import 'package:arabic_universe/screens/sync_screen.dart';
import 'package:arabic_universe/screens/topic_vocab_screen.dart';
import 'package:arabic_universe/screens/ui_lang_select_screen.dart';
import 'package:arabic_universe/screens/word_flashcard_screen.dart';
import 'package:arabic_universe/screens/word_freq_screen.dart';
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

  var lang = 'ko';
  Future<void> shot(WidgetTester t, String name) async {
    await wait(t, 2500);
    // ignore: avoid_print
    print('SHOT:${name}_$lang');
    await wait(t, 6000); // 화면 둘인 기기는 찍는 데 몇 초 걸린다 — 다음 화면으로 넘어가 버리지 않게
  }

  NavigatorState nav(WidgetTester t) => Navigator.of(t.element(find.byType(Scaffold).first));

  Future<void> open(WidgetTester t, String name, Widget w) async {
    nav(t).push(MaterialPageRoute(builder: (_) => w));
    await wait(t, 2000);
    await shot(t, name);
    nav(t).popUntil((r) => r.isFirst);
    await wait(t, 800);
  }

  Future<void> tab(WidgetTester t, IconData icon) async {
    await t.tap(find.byIcon(icon).first);
    await wait(t, 1200);
  }

  // 홈 아래쪽 메뉴(이름·밑 글이 화면 언어로만 나오는지)
  Future<void> homeMenu(WidgetTester t) async {
    final sc = find.byType(Scrollable);
    if (sc.evaluate().isEmpty) return;
    await t.drag(sc.first, const Offset(0, -520));
    await shot(t, '01b_home_menu');
    await t.drag(sc.first, const Offset(0, 900));
    await wait(t, 600);
  }

  // 이용권 — 잠긴 편에서 시트로 열어 위쪽·아래쪽 두 장
  Future<void> paywall(WidgetTester t, Dialogue locked) async {
    Purchase.reloadProducts().ignore(); // 앱은 시작할 때 부른다 — 테스트는 main() 을 거치지 않으므로 여기서
    Entitlement.gate(t.element(find.byType(Scaffold).first), Access.dialogueFree(locked));
    await wait(t, 22000); // 스토어 상품 불러오기(시뮬레이터에서는 20초 뒤 실패) 기다림
    await shot(t, '21_paywall_top');
    final sc = find.descendant(of: find.byType(BottomSheet), matching: find.byType(Scrollable));
    if (sc.evaluate().isNotEmpty) {
      await t.drag(sc.first, const Offset(0, -1500));
      await wait(t, 800);
    }
    await shot(t, '22_paywall_bottom');
    nav(t).popUntil((r) => r.isFirst);
    await wait(t, 800);
  }

  testWidgets('ready shots', timeout: const Timeout(Duration(minutes: 25)), (t) async {
    appDb = AppDatabase();
    await SeedLoader(appDb).seedIfNeeded();
    await KoReadingPrefs.load();
    await UiLang.set('ko');
    await LearnerPrefs.load();
    await AchievementService.instance.load();
    await DialogueService.instance.ensureLoaded();
    // ⓪ 첫 실행 3컷: 내려받기 → 화면 언어 → 홈 (한국어 기기에서 한국어를 골라도 넘어가는지)
    UiLang.chosen = false;
    SyncScreen.passed = false;
    await t.pumpWidget(const ArabicUniverseApp(syncFirst: true));
    await shot(t, '00a_first_run_download');
    final later = find.byType(OutlinedButton);
    if (later.evaluate().isNotEmpty) {
      await t.tap(later.first);
      await wait(t, 1500);
    }
    await shot(t, '00b_first_run_language');
    final ok = find.byType(FilledButton);
    if (ok.evaluate().isNotEmpty) {
      await t.tap(ok.first);
      await wait(t, 3000);
    }
    await shot(t, '00c_first_run_home');
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(const ArabicUniverseApp());
    await wait(t, 3000);
    final ds = DialogueService.instance;
    final old = ds.byId('r0_friends_a1')!, fresh = ds.byId('l1_01')!, locked = ds.byId('l3_40')!;

    // ① 첫 화면 ② 탭
    await shot(t, '01_home');
    await homeMenu(t);
    await tab(t, Icons.menu_book_outlined);
    await shot(t, '02_tab_dialogue');
    await tab(t, Icons.bar_chart_outlined);
    await shot(t, '03_tab_progress');
    await tab(t, Icons.person_outline);
    await shot(t, '04_tab_profile');
    await tab(t, Icons.home_outlined);
    // ③~⑩
    await open(t, '05_l0_sentences', const L0CourseScreen());
    await open(t, '06_dialogue_home', const DialogueHomeScreen());
    await open(t, '07_old_episode_r0_friends_a1', DialogueScreen(dialogue: old));
    await open(t, '08_new_episode_l1_01', DialogueScreen(dialogue: fresh));
    await open(t, '09_cliff_words', const WordFreqScreen());
    await open(t, '10_word_card', const WordFlashcardScreen());
    await open(t, '11_topic_words', const TopicVocabScreen());
    await open(t, '12_letters', const LetterChartScreen());
    await open(t, '13_sense', const SenseCourseScreen());
    await open(t, '14_grammar', const GrammarHubScreen());
    await open(t, '15_saaltumuniha', const ArAlphabetScreen());
    await open(t, '16_speaking', const SpeakingPracticeScreen());
    await open(t, '17_chunk_search', const ChunkSearchScreen());
    await open(t, '18_appendix_keyboard', const AppendixScreen());
    // ⑪
    await open(t, '19_ui_lang_select', const UiLangSelectScreen());
    await open(t, '20_about', const AboutScreen());
    // ⑫ 이용권 · 잠긴 편
    await paywall(t, locked);
    // ⑬
    await open(t, '23_login', const LoginScreen());

    // 영어 화면으로 ①④⑤⑥⑫
    lang = 'en';
    await UiLang.set('en');
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(const ArabicUniverseApp());
    await wait(t, 4000);
    await shot(t, '01_home');
    await homeMenu(t);
    await tab(t, Icons.bar_chart_outlined);
    await shot(t, '03_tab_progress');
    await tab(t, Icons.home_outlined);
    await open(t, '06_dialogue_home', const DialogueHomeScreen());
    await open(t, '07_old_episode_r0_friends_a1', DialogueScreen(dialogue: old));
    await open(t, '08_new_episode_l1_01', DialogueScreen(dialogue: fresh));
    await open(t, '09_cliff_words', const WordFreqScreen());
    await open(t, '10_word_card', const WordFlashcardScreen());
    // 요일 글자와 겹치는 낱말 뜻(「일」= work — Sun 이 아님): L1 구간 142위 شغل
    try {
      nav(t).push(MaterialPageRoute(builder: (_) => const WordFreqScreen()));
      await wait(t, 2500);
      await t.tap(find.textContaining('L1 ·').first);
      await wait(t, 1200);
      await t.scrollUntilVisible(find.text('شغل').first, 250, scrollable: find.byType(Scrollable).last, maxScrolls: 40);
      await shot(t, '09b_cliff_word_il');
    } catch (e) {
      // ignore: avoid_print
      print('09b 건너뜀: $e');
    }
    nav(t).popUntil((r) => r.isFirst);
    await wait(t, 800);
    await open(t, '11_topic_words', const TopicVocabScreen());
    await open(t, '13_sense', const SenseCourseScreen());
    await open(t, '14_grammar', const GrammarHubScreen());
    await open(t, '17_chunk_search', const ChunkSearchScreen());
    await paywall(t, locked);
    await open(t, '23_login', const LoginScreen());
    await UiLang.set('ko');
  });
}
