import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:arabic_universe/core/embed_env.dart' as env;
import 'package:arabic_universe/screens/sync_screen.dart';
import 'package:arabic_universe/services/content_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 앱의 서버 주소를 이 시험의 로컬 서버로 돌린다.
class _ToLocal extends HttpOverrides {
  final int port;
  _ToLocal(this.port);
  @override
  HttpClient createHttpClient(SecurityContext? context) => _Client(super.createHttpClient(context), port);
}

class _Client implements HttpClient {
  final HttpClient real;
  final int port;
  _Client(this.real, this.port);
  @override
  Future<HttpClientRequest> getUrl(Uri url) => real.getUrl(Uri(scheme: 'http', host: '127.0.0.1', port: port, path: url.path, query: url.hasQuery ? url.query : null));
  @override
  void close({bool force = false}) => real.close(force: force);
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

/// 그림은 「지금 받기」를 누르기 전에는 받지 않고, 「나중에」는 정말 멈추며, 설정에서 이어 받는다(사용자 지시 2026-12-25). 통합 앱 방식(embedded)으로 돈다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('묻기 전에는 안 받음 → 나중에 = 멈춤·다시 안 물음 → 설정에서 받다 멈추고 이어 받기', (t) async {
    env.embedded = true;
    addTearDown(() => env.embedded = false);
    final dir = Directory.systemTemp.createTempSync('ar_consent');
    addTearDown(() => dir.deleteSync(recursive: true));
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);

    const total = 40;
    var images = 0;
    var gate = Completer<void>();
    final server = (await t.runAsync(() => HttpServer.bind('127.0.0.1', 0)))!;
    await t.runAsync(() async => server.listen((r) async {
      if (r.uri.path.endsWith('/scene/manifest')) {
        r.response.write('{"items":[]}');
      } else if (r.uri.path.endsWith('/manifest')) {
        r.response.write(json.encode({'items': [for (var i = 0; i < total; i++) {'key_512': 'words/$i.jpg?v=a'}]}));
      } else {
        images++;
        await gate.future;
        r.response.write('x');
      }
      await r.response.close();
    }));
    addTearDown(() => t.runAsync(() => server.close(force: true)));
    final old = HttpOverrides.current;
    HttpOverrides.global = _ToLocal(server.port);
    addTearDown(() => HttpOverrides.global = old);
    Future<void> settle([int ms = 300]) async {
      await t.runAsync(() => Future<void>.delayed(Duration(milliseconds: ms)));
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
    }

    /// 될 때까지 기다린다(맥이 바쁘면 정해진 시간으로는 모자란다). 안 되면 아래 expect 가 잡는다.
    Future<void> until(bool Function() ok) async {
      for (var i = 0; i < 150 && !ok(); i++) {
        await settle(200);
      }
      await settle();
    }

    final sync = ContentSync.instance;
    expect(await t.runAsync(sync.init), isTrue); // 처음 = 물어야 한다
    await t.pumpWidget(const MaterialApp(home: SyncScreen(next: Text('HOME'))));
    await until(() => find.text('그림 40장 · 약 1MB').evaluate().isNotEmpty);
    expect(find.text('그림 40장 · 약 1MB'), findsOneWidget);
    expect(images, 0, reason: '누르기 전에는 받지 않는다');

    await t.runAsync(() => t.tap(find.textContaining('나중에 —')));
    await until(() => find.text('HOME').evaluate().isNotEmpty);
    expect(find.text('HOME'), findsOneWidget);
    expect(images, 0);
    expect(await t.runAsync(sync.init), isFalse, reason: '같은 그림이면 다시 묻지 않는다');

    // 설정에서 열어 받다가 그만두면 멈춘다
    final nav = GlobalKey<NavigatorState>();
    await t.pumpWidget(MaterialApp(key: UniqueKey(), navigatorKey: nav, home: const Text('SET')));
    unawaited(nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const SyncScreen())));
    await until(() => find.text('받기').evaluate().isNotEmpty);
    await t.runAsync(() => t.tap(find.text('받기')));
    await until(() => images >= 6);
    expect(images, 6); // 한 번에 여섯 장
    await t.runAsync(() => t.tap(find.text('멈추기')));
    // 서버가 아직 답하지 않았어도 받던 연결을 끊고 바로 멈춘다
    await until(() => !sync.progress.value.running && find.byType(SyncScreen).evaluate().isEmpty);
    expect(find.text('SET'), findsOneWidget);
    expect(images, 6, reason: '그만두면 더 받지 않는다');
    expect(sync.missing, total, reason: '끊긴 여섯 장은 받은 것으로 치지 않는다');
    gate.complete();

    // 다시 받으면 모자란 것을 받고 저절로 닫힌다
    gate = Completer<void>()..complete();
    unawaited(nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const SyncScreen())));
    await until(() => find.textContaining('그림 40장').evaluate().isNotEmpty);
    expect(find.textContaining('그림 40장'), findsOneWidget);
    await t.runAsync(() => t.tap(find.text('받기')));
    await until(() => sync.missing == 0 && find.byType(SyncScreen).evaluate().isEmpty);
    expect(sync.missing, 0);
    expect(images, total + 6);
    expect(find.text('SET'), findsOneWidget);
    expect(find.byType(SyncScreen), findsNothing);
  });

  test('멈춘 직후 다시 받으면 새로 받고, 그사이 또 멈추면 받지 않는다', () async {
    final dir = Directory.systemTemp.createTempSync('ar_restart');
    addTearDown(() => dir.deleteSync(recursive: true));
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
    var images = 0;
    var gate = Completer<void>();
    final server = await HttpServer.bind('127.0.0.1', 0);
    addTearDown(() => server.close(force: true));
    server.listen((r) async {
      if (r.uri.path.endsWith('/scene/manifest')) {
        r.response.write('{"items":[]}');
      } else if (r.uri.path.endsWith('/manifest')) {
        r.response.write(json.encode({'items': [for (var i = 0; i < 30; i++) {'key_512': 'again/$i.jpg?v=b'}]}));
      } else {
        images++;
        await gate.future;
        r.response.write('x');
      }
      await r.response.close();
    });
    final old = HttpOverrides.current;
    HttpOverrides.global = _ToLocal(server.port);
    addTearDown(() => HttpOverrides.global = old);
    final sync = ContentSync.instance;
    expect(await sync.init(), isTrue, reason: '그림 판이 바뀌면 다시 묻는다');
    Future<void> until(bool Function() ok) async {
      for (var i = 0; i < 1500 && !ok(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    }

    final a = sync.download();
    await until(() => images == 6);
    sync.cancel();
    final b = sync.download(); // 멈추는 중에 다시 누름
    sync.cancel(); // 그사이 또 멈춤
    await Future.wait([a, b]); // 서버가 답하지 않은 채로도 끝난다
    expect(images, 6);
    gate.complete();

    gate = Completer<void>();
    final c = sync.download();
    await until(() => images == 12);
    sync.cancel();
    final d = sync.download();
    gate.complete();
    await Future.wait([c, d]);
    expect(images, 12 + 30);
    expect(sync.missing, 0);
  });

  testWidgets('작은 화면(320×568)에서도 넘치지 않는다', (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(home: SyncScreen(next: Text('HOME'))));
    await t.pump();
    expect(t.takeException(), isNull);
  });

  test('새 문구는 화면 언어 21개에 모두 있다', () {
    final src = File('lib/screens/sync_screen.dart').readAsStringSync();
    final keys = {'모두 받았어요', for (final m in RegExp(r"trf?\('([^']+)'").allMatches(src)) m[1]!};
    expect(keys.length, greaterThan(12));
    final files = Directory('assets/data/i18n').listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList();
    expect(files.length, 21);
    for (final f in files) {
      final s = (json.decode(f.readAsStringSync()) as Map)['s'] as Map;
      expect([for (final k in keys) if (s[k] == null) k], isEmpty, reason: f.path);
    }
  });
}
