import 'services/curriculum_service.dart';
import 'services/episode_words.dart';
import 'services/script_sync.dart';
import 'services/usage.dart';
import 'services/tts_service.dart' show TtsService, appMessenger;
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import 'core/embed_env.dart';
import 'core/l10n.dart';
import 'core/theme.dart';
import 'core/platform.dart' show avoidDisplayFeatures;
import 'data/account.dart';
import 'data/db/app_database.dart';
import 'data/db/seed_loader.dart';
import 'data/entitlement.dart';
import 'data/purchase.dart';
import 'screens/main_screen.dart';
import 'screens/ui_lang_select_screen.dart';
import 'screens/sync_screen.dart';
import 'services/achievement_service.dart';
import 'services/audio_service.dart';
import 'services/content_sync.dart';
import 'services/dialogue_audio.dart';
import 'services/ko_reading.dart';
import 'services/learner_prefs.dart';
import 'services/speech_service.dart';

export 'core/embed_env.dart' show embedded;

/// 통합 앱(Talkverse) 연결점 — 2026-11-09 EMBED_GUIDE(이탈리아어앱 embed.dart 와 같은 구조).
/// 단독 앱 `main()` 도 이 두 함수를 쓴다: `await embedInit(standalone: true)` → `runApp(embedApp())`.
/// 통합 앱: `await embedInit()` → 이 언어 화면을 열 때 `embedApp(onSwitchLanguage: …)`.

late final AppDatabase appDb;
bool _inited = false;

/// 켤 때 오래 걸리는 일(기본 자료·서버 원고·그림 목록)의 결과 — null 이면 하는 중(시작 화면), 끝나면 내려받기 화면을 띄울지.
final ValueNotifier<bool?> _startup = ValueNotifier(null);

/// 시작 때 기본 자료 넣기가 실패했으면 그 내용(첫 화면에서 안내·다시 시도).
String? startupError;

/// 「다른 언어 배우기」 — 통합 앱이 넘긴 콜백(없으면 메뉴를 안 보인다).
VoidCallback? switchLanguage;

/// 초기화 전부(화면 방향·runApp 제외). 여러 번 불러도 한 번만 한다.
Future<void> embedInit({bool standalone = false}) async {
  if (_inited) return;
  _inited = true;
  embedded = !standalone;
  WidgetsFlutterBinding.ensureInitialized();
  appDb = AppDatabase();
  WidgetsBinding.instance.addObserver(PauseMedia()); // 앱이 뒤로 가면 소리·마이크 멈춤
  for (final f in [KoReadingPrefs.load, LearnerPrefs.load, AchievementService.instance.load]) {
    try {
      await f();
    } catch (_) {}
  }
  Usage.init().ignore(); // 화면 열람 기록(환불 규정의 열람률) — 실패해도 앱에는 영향 없음
  Account.load(); // 저장된 로그인 표시 + 뒤에서 토큰 갱신(기다리지 않음)
  // 통합 앱이면 결제 스트림은 공용 결제가 넘겨준다(Purchase.onPurchaseUpdates).
  Purchase.ownStream = standalone;
  // 이용권 가격표(lang_ar_1m·3m·1y·life·all_1y·all_life, 2026-11-09 확정) = data/entitlement.dart(기다리지 않음)
  Entitlement.configure();
  // 무료/유료 경계(커리큘럼 JSON 의 free·freeSteps·freeSenseLevels)를 앱 시작 때부터 쓰므로 미리 읽음(기다리지 않음)
  CurriculumService.instance.loadPlan();
  EpisodeWords.init(); // 편마다의 새 낱말(기다리지 않음)
  await UiLang.init(); // 화면 언어(설명 언어) — 기기에 있는 번역 묶음으로 먼저. 서버 원고가 바뀌면 아래에서 다시 읽는다
  _startupWork().then((v) => _startup.value = v); // 기다리지 않는다 — 첫 화면을 먼저 그린다(uk 12-25, ko 8c71c99 와 같은 구조)
}

/// 기본 자료 넣기. 실패하면 안내 화면에서 다시 시도한다([startupError], 외부 리뷰 12-13).
/// 앞서 넣은 자료가 남아 있으면 그대로 열고 다음 실행 때 다시 넣는다 — 업데이트 때 실패한 사람이 안내대로 앱을 지워 기록을 잃지 않게(12-27).
Future<void> seedOrExplain(SeedLoader s) async {
  try {
    await s.seedIfNeeded();
    startupError = null;
  } catch (e) {
    debugPrint('기본 자료 넣기 실패 $e');
    var usable = false;
    try {
      usable = await s.turnCount() > 0 && await s.wordCount() > 0;
    } catch (_) {}
    startupError = usable ? null : '$e';
  }
}

/// 시간이 걸리는 시작 일 — 시작 화면을 띄운 채 셋을 함께 한다. 하나가 실패해도 앱은 열린다.
Future<bool> _startupWork() async {
  // 회화 원고는 켤 때마다 무조건 서버 판을 확인해 받는다 — 그림·음성 내려받기와 따로(일본어앱 빌드 113·114 와 같음).
  // 앱에 든 원고로 바로 열 수 있으니 startupWait 까지만 기다린다. 못 끝내면 뒤에서 마저 받고 번역 묶음·회화 목록을 다시 읽는다.
  Future<void> script() async {
    try {
      await ScriptSync.instance.refresh().then((changed) async {
        if (changed) await UiLang.reload();
      }).timeout(ScriptSync.startupWait);
    } catch (_) {}
  }

  // 그림(장면 컷·단어 그림) 기기 내려받기: 버전이 다르면 로딩 화면에서 받고 시작(사용자 지시 2026-11-04)
  Future<bool> art() async {
    final v = WidgetsBinding.instance.platformDispatcher.views.first;
    final wide = v.physicalSize.shortestSide / v.devicePixelRatio >= 600;
    try {
      return await ContentSync.instance.init(large: wide).timeout(const Duration(seconds: 6));
    } catch (_) {
      return false; // 그림 목록을 못 받으면 묻지 않고 연다(그림은 볼 때 받음)
    }
  }

  final (_, _, syncFirst) = await (seedOrExplain(SeedLoader(appDb)), script(), art()).wait;
  return syncFirst;
}

/// runApp 에 넘기는 위젯(통합 앱은 이 언어 화면으로). [onSwitchLanguage] 가 있으면 프로필 · 설정에 「다른 언어 배우기」.
/// [onOrientation] = 단독 앱이 화면 방향을 다시 계산할 때(통합 앱은 넘기지 않는다).
Widget embedApp({VoidCallback? onSwitchLanguage, void Function(double shortest)? onOrientation}) {
  switchLanguage = onSwitchLanguage;
  return ArabicUniverseApp(startup: _startup, onOrientation: onOrientation);
}

class ArabicUniverseApp extends StatelessWidget {
  final bool syncFirst;

  /// 켤 때 할 일의 결과(null = 하는 중 → 시작 화면). 없으면 [syncFirst] 를 그대로 쓴다.
  final ValueListenable<bool?>? startup;
  final void Function(double shortest)? onOrientation;
  const ArabicUniverseApp({super.key, this.syncFirst = false, this.startup, this.onOrientation});

  // 첫 실행 = 내려받기 → 화면 언어 → 홈(공통 기준 12-08). 언어를 고르면 아래 key 가 바뀌어 홈으로 넘어간다.
  Widget _first(bool sync) => startupError != null
      ? const _StartupErrorScreen()
      : sync && !SyncScreen.passed
          ? SyncScreen(next: UiLang.chosen ? const MainScreen() : UiLangSelectScreen(onDone: () {}))
          : !UiLang.chosen
              ? UiLangSelectScreen(onDone: () {})
              : const MainScreen();

  @override
  Widget build(BuildContext context) {
    // 화면 언어를 고르면 key 가 바뀌어 앱 전체가 새로 그려진다 (홈으로 돌아감).
    return ValueListenableBuilder<int>(
      valueListenable: UiLang.epoch,
      builder: (context, epoch, _) => MaterialApp(
        scaffoldMessengerKey: appMessenger, // 화면 밖에서 알림(목소리 없음 등)
        key: ValueKey('app-$epoch'),
        title: tr('아랍어유니버스'),
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.light,
        // 아이폰 Dynamic Type·갤럭시 글자 크기 설정이 커도 타일이 깨지지 않게 1.2배까지만
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          if (onOrientation != null) WidgetsBinding.instance.addPostFrameCallback((_) => onOrientation!(mq.size.shortestSide));
          return MediaQuery(
            data: mq.copyWith(textScaler: mq.textScaler.clamp(maxScaleFactor: 1.2)),
            child: Builder(builder: (c) => avoidDisplayFeatures(c, child ?? const SizedBox.shrink())), // 두 화면 기기·좌우 시스템 여백(core/platform.dart, ko 4525dd6)
          );
        },
        home: startup == null
            ? _first(syncFirst)
            : ValueListenableBuilder<bool?>(valueListenable: startup!, builder: (_, sync, _) => sync == null ? const StartingScreen() : _first(sync)),
      ),
    );
  }
}

/// 앱이 뒤로 갈 때(전화·홈 단추) 재생 중인 소리와 듣고 있는 마이크를 멈춘다(페르시아어앱에서 옮김, 12-27).
class PauseMedia with WidgetsBindingObserver {
  PauseMedia({this.stopAll = _stopAll});
  final void Function() stopAll;

  static void _stopAll() {
    TtsService.instance.stop().ignore();
    AudioService.instance.stop().ignore();
    DialogueAudio.instance.stop().ignore();
    SpeechService.instance.cancel().ignore();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) stopAll();
  }
}

/// 켤 때 할 일을 하는 동안 바로 보이는 화면. 화면 언어를 읽기 전에도 뜨므로 글자는 언어 이름(아랍어)만.
class StartingScreen extends StatelessWidget {
  const StartingScreen({super.key});
  @override
  Widget build(BuildContext context) => const Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: AppColors.washi,
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('العربية',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: AppColors.sumi, decoration: TextDecoration.none)),
              SizedBox(height: 24),
              SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.rojo)),
            ]),
          ),
        ),
      );
}

/// 기본 자료를 넣지 못했을 때 — 멈춘 첫 화면 대신 안내와 다시 시도(외부 리뷰 12-13).
class _StartupErrorScreen extends StatefulWidget {
  const _StartupErrorScreen();
  @override
  State<_StartupErrorScreen> createState() => _StartupErrorScreenState();
}

class _StartupErrorScreenState extends State<_StartupErrorScreen> {
  bool _busy = false;

  Future<void> _retry() async {
    setState(() => _busy = true);
    await seedOrExplain(SeedLoader(appDb));
    if (startupError == null) UiLang.epoch.value++; // 앱을 다시 그려 홈으로
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(tr('학습 자료를 준비하지 못했어요'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(tr('저장 공간이 부족하지 않은지 확인한 뒤 다시 시도해 주세요. 계속 안 되면 앱을 지웠다가 다시 설치해 주세요.'), textAlign: TextAlign.center, style: const TextStyle(height: 1.5)),
                const SizedBox(height: 18),
                FilledButton(onPressed: _busy ? null : _retry, child: Text(tr('다시 시도'))),
              ]),
            ),
          ),
        ),
      );
}
