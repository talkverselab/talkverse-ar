import 'dart:async';
import 'dart:io';

import 'package:arabic_universe/core/ui_lang.dart';
import 'package:arabic_universe/embed.dart';
import 'package:arabic_universe/main.dart' show StartingScreen;
import 'package:arabic_universe/screens/dialogue_screen.dart';
import 'package:arabic_universe/screens/ui_lang_select_screen.dart';
import 'package:arabic_universe/services/dialogue_service.dart';
import 'package:arabic_universe/services/script_sync.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 대답이 오지 않는 인터넷.
class _Hang extends HttpOverrides {
  static int asked = 0;
  @override
  HttpClient createHttpClient(SecurityContext? context) => _HangClient();
}

class _HangClient implements HttpClient {
  @override
  Future<HttpClientRequest> getUrl(Uri url) {
    _Hang.asked++;
    return Completer<HttpClientRequest>().future;
  }

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) => getUrl(url);
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

/// 켤 때 할 일(기본 자료·서버 원고·그림 목록)이 끝나지 않아도 첫 화면은 바로 그려지고, 끝나면 다음 화면으로 넘어간다(uk 12-25).
void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final dir = Directory.systemTemp.createTempSync('startup_gate');
  setUpAll(() => binding.defaultBinaryMessenger
      .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path));
  tearDownAll(() => dir.deleteSync(recursive: true));

  testWidgets('아무 준비 없이도 시작 화면이 그려진다', (t) async {
    await t.pumpWidget(const StartingScreen());
    expect(find.text('العربية'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('시작 일이 끝나기 전에는 시작 화면, 끝나면 다음 화면', (t) async {
    UiLang.chosen = false; // 첫 실행
    final st = ValueNotifier<bool?>(null);
    await t.pumpWidget(ArabicUniverseApp(startup: st));
    expect(find.byType(StartingScreen), findsOneWidget);
    expect(find.byType(UiLangSelectScreen), findsNothing);
    st.value = false;
    await t.pump();
    expect(find.byType(StartingScreen), findsNothing);
    expect(find.byType(UiLangSelectScreen), findsOneWidget);
  });

  testWidgets('회화 목록은 원고가 뒤늦게 오면 다시 그려진다', (t) async {
    UiLang.debugSet('en', {'회화': 'Dialogues'});
    addTearDown(() => UiLang.debugSet('ko', const {}));
    await t.pumpWidget(const MaterialApp(home: DialogueListScreen(region: 'R1', island: 'life')));
    expect(find.textContaining('Daily'), findsNothing);
    final ko = DialogueService.islandKo['life']!;
    UiLang.debugSet('en', {ko: 'Daily'});
    DialogueService.instance.revision.value++;
    await t.pump();
    expect(find.textContaining('Daily'), findsOneWidget);
  });

  test('서버 원고는 3초까지만 기다린다', () => expect(ScriptSync.startupWait, const Duration(seconds: 3)));

  testWidgets('통합 앱(embedded) — 인터넷이 대답하지 않아도 embedInit 은 바로 끝나고, 기다림이 끝나면 앱이 열린다', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.runAsync(() async {
      HttpOverrides.global = _Hang();
      final sw = Stopwatch()..start();
      await embedInit(); // 통합 앱이 부르는 꼴
      expect(sw.elapsed, lessThan(const Duration(seconds: 5))); // 시작 일을 기다리면 그림 목록까지 6초가 넘는다. 바쁜 맥에서 2초는 모자랐다
    });
    expect(embedded, isTrue);
    await t.pumpWidget(embedApp());
    expect(find.byType(StartingScreen), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.runAsync(() => Future<void>.delayed(const Duration(seconds: 7))); // 원고 3초·그림 목록 6초
    await t.pump();
    expect(_Hang.asked, greaterThan(0));
    expect(find.byType(StartingScreen), findsNothing);
    expect(startupError, isNull);
    expect(find.byType(UiLangSelectScreen), findsOneWidget); // 첫 실행이라 화면 언어 고르기
    HttpOverrides.global = null;
  });
}
