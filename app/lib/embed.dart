import 'services/curriculum_service.dart';
import 'services/script_sync.dart';
import 'services/usage.dart';
import 'services/tts_service.dart' show appMessenger;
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
import 'services/content_sync.dart';
import 'services/ko_reading.dart';
import 'services/learner_prefs.dart';

export 'core/embed_env.dart' show embedded;

/// 통합 앱(Talkverse) 연결점 — 2026-11-09 EMBED_GUIDE(이탈리아어앱 embed.dart 와 같은 구조).
/// 단독 앱 `main()` 도 이 두 함수를 쓴다: `await embedInit(standalone: true)` → `runApp(embedApp())`.
/// 통합 앱: `await embedInit()` → 이 언어 화면을 열 때 `embedApp(onSwitchLanguage: …)`.

late final AppDatabase appDb;
bool _inited = false;
bool _syncFirst = false;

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
  // 기본 자료 넣기가 실패해도 첫 화면에서 멈추지 않게 — 안내 화면에서 다시 시도(외부 리뷰 12-13)
  try {
    await SeedLoader(appDb).seedIfNeeded();
  } catch (e) {
    startupError = '$e';
  }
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
  // 회화 원고는 켤 때마다 무조건 서버 판을 확인해 받는다 — 그림·음성 내려받기와 따로(일본어앱 빌드 113·114 와 같음).
  // 느린 망에서는 startupWait 까지만 기다리고 앱을 연다(받기는 뒤에서 이어지고, 끝나면 회화 목록을 다시 읽는다).
  try {
    // 앱에 든 원고로 바로 열 수 있으니 오래 기다리지 않는다(외부 리뷰 12-13) — 못 끝내면 뒤에서 마저 받는다
    await ScriptSync.instance.refresh().timeout(const Duration(seconds: 4));
  } catch (_) {}
  await UiLang.init(); // 화면 언어(설명 언어) — 번역 묶음은 서버 원고로도 받으므로 원고 확인 뒤에 읽는다
  // 그림(장면 컷·단어 그림) 기기 내려받기: 버전이 다르면 로딩 화면에서 받고 시작(사용자 지시 2026-11-04)
  final v = WidgetsBinding.instance.platformDispatcher.views.first;
  final wide = v.physicalSize.shortestSide / v.devicePixelRatio >= 600;
  try {
    _syncFirst = await ContentSync.instance.init(large: wide).timeout(const Duration(seconds: 6));
  } catch (_) {
    _syncFirst = false; // 그림 목록을 못 받으면 묻지 않고 연다(그림은 볼 때 받음)
  }
}

/// runApp 에 넘기는 위젯(통합 앱은 이 언어 화면으로). [onSwitchLanguage] 가 있으면 프로필 · 설정에 「다른 언어 배우기」.
/// [onOrientation] = 단독 앱이 화면 방향을 다시 계산할 때(통합 앱은 넘기지 않는다).
Widget embedApp({VoidCallback? onSwitchLanguage, void Function(double shortest)? onOrientation}) {
  switchLanguage = onSwitchLanguage;
  return ArabicUniverseApp(syncFirst: _syncFirst, onOrientation: onOrientation);
}

class ArabicUniverseApp extends StatelessWidget {
  final bool syncFirst;
  final void Function(double shortest)? onOrientation;
  const ArabicUniverseApp({super.key, this.syncFirst = false, this.onOrientation});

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
            // 페르시아어 화면은 오른쪽에서 왼쪽으로(12-13) — 대화상자·메뉴도 이 아래라 함께 바뀐다
            child: Directionality(
              textDirection: UiLang.rtl ? TextDirection.rtl : TextDirection.ltr,
              child: Builder(builder: (c) => avoidDisplayFeatures(c, child ?? const SizedBox.shrink())), // 두 화면 기기·좌우 시스템 여백(core/platform.dart, ko 4525dd6)
            ),
          );
        },
        // 첫 실행 = 내려받기 → 화면 언어 → 홈(공통 기준 12-08). 언어를 고르면 위 key 가 바뀌어 홈으로 넘어간다.
        home: startupError != null
            ? const _StartupErrorScreen()
            : syncFirst && !SyncScreen.passed
            ? SyncScreen(next: UiLang.chosen ? const MainScreen() : UiLangSelectScreen(onDone: () {}))
            : !UiLang.chosen
                ? UiLangSelectScreen(onDone: () {})
                : const MainScreen(),
      ),
    );
  }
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
    try {
      await SeedLoader(appDb).seedIfNeeded();
      startupError = null;
      UiLang.epoch.value++; // 앱을 다시 그려 홈으로
    } catch (e) {
      startupError = '$e';
    }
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
