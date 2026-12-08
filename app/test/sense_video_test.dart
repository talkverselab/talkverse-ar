// ignore_for_file: depend_on_referenced_packages — 영상 틀을 가짜로 바꿔 끼우려고 플랫폼 인터페이스를 직접 쓴다
import 'dart:convert';
import 'dart:io';

import 'package:arabic_universe/screens/sense_course_screen.dart';
import 'package:arabic_universe/services/script_sync.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// 가짜 영상 틀 — 어떤 주소로 열었는지 적고, 곧바로 「준비됨(1280×720, 10초)」을 알린다.
class _FakeVideo extends VideoPlayerPlatform {
  final opened = <String>[];
  var playing = false, disposed = 0;

  @override
  Future<void> init() async {}
  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    opened.add(options.dataSource.uri ?? '');
    return 7;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) =>
      Stream.value(VideoEvent(eventType: VideoEventType.initialized, duration: const Duration(seconds: 10), size: const Size(1280, 720)));
  @override
  Future<void> dispose(int playerId) async => disposed++;
  @override
  Future<void> setLooping(int playerId, bool looping) async {}
  @override
  Future<void> play(int playerId) async => playing = true;
  @override
  Future<void> pause(int playerId) async => playing = false;
  @override
  Future<void> setVolume(int playerId, double volume) async {}
  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}
  @override
  Future<void> seekTo(int playerId, Duration position) async {}
  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;
  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}
  @override
  Future<void> setPreventsDisplaySleepDuringVideoPlayback(int playerId, bool preventsDisplaySleepDuringVideoPlayback) async {}
  @override
  Widget buildView(int playerId) => const SizedBox.expand();
  @override
  Widget buildViewWithOptions(VideoViewOptions options) => const SizedBox.expand();
}

/// 언어감각 — 회차 영상 칸(서버에 없으면 칸이 없다)과 급 이름(원고 차례를 따른다).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final realProbe = SenseLessonVideo.probe;
  final realSync = ScriptSync.instance;
  late Directory dir;

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (_) async => 1);
    SharedPreferences.setMockInitialValues({});
    rootBundle.clear();
    dir = Directory.systemTemp.createTempSync('sense_video');
  });
  tearDown(() {
    SenseLessonVideo.probe = realProbe;
    ScriptSync.instance = realSync;
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  Future<void> show(WidgetTester t, Widget home, {Finder? ready}) async {
    t.view.physicalSize = const Size(390, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: home));
    for (var i = 0; i < 40; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
      await t.pump();
      if (i >= 8 && (ready == null || ready.evaluate().isNotEmpty)) break;
    }
  }

  test('영상 자리 — 외울 대화 회차는 id 의 번호에서, 원고의 video 가 있으면 그것이 먼저', () {
    expect(SenseLessonVideo.urlFor('L3-talk'), 'https://auth.talkverse.uk/art/video/ar/sense_L3.mp4');
    expect(SenseLessonVideo.urlFor('L10-talk'), 'https://auth.talkverse.uk/art/video/ar/sense_L10.mp4');
    expect(SenseLessonVideo.urlFor('L3-ref'), isNull);
    expect(SenseLessonVideo.urlFor(''), isNull);
    expect(SenseLessonVideo.urlFor('L3-talk', 'sense_new'), 'https://auth.talkverse.uk/art/video/ar/sense_new.mp4');
    expect(SenseLessonVideo.urlFor('L3-ref', 'sense_new.mp4'), 'https://auth.talkverse.uk/art/video/ar/sense_new.mp4');
    expect(SenseLessonVideo.urlFor('L3-talk', 'https://example.com/a.mp4'), 'https://example.com/a.mp4');
  });

  test('틀 주소 — 파일 지문(etag, 없으면 크기)을 붙인다. 영상을 바꿔 올리면 주소가 달라진다', () {
    const u = 'https://auth.talkverse.uk/art/video/ar/sense_L1.mp4';
    expect(SenseLessonVideo.playUrl(u, {'etag': '"c61cdfe1487abedda918e97572f8ce2c"'}), '$u?v=c61cdfe1487a');
    expect(SenseLessonVideo.playUrl(u, {'etag': 'W/"0a1b-9"'}), '$u?v=W0a1b9');
    expect(SenseLessonVideo.playUrl(u, {'content-length': '5571884'}), '$u?v=5571884');
    expect(SenseLessonVideo.playUrl(u, const {}), u);
    expect(SenseLessonVideo.playUrl(u, {'etag': '"aaaaaaaaaaaa1"'}), isNot(SenseLessonVideo.playUrl(u, {'etag': '"bbbbbbbbbbbb1"'})));
  });

  /// 영상 칸이 없다 = 영상 위젯이 자리를 차지하지 않고, 칸·돌아가는 표시·영상 안내 글자가 없다.
  void expectNoVideoBox(WidgetTester t) {
    expect(find.byType(SenseLessonVideo), findsOneWidget);
    expect(t.getSize(find.byType(SenseLessonVideo)).height, 0);
    expect(find.byKey(const ValueKey('memorize-video')), findsNothing);
    expect(find.descendant(of: find.byType(SenseLessonVideo), matching: find.byType(CircularProgressIndicator)), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.textContaining('영상'), findsNothing);
    expect(find.textContaining('🎬'), findsNothing);
    // 본문은 그대로 맨 위부터 — 안내 한 줄이 목록 첫 줄
    expect(find.textContaining('💡'), findsOneWidget);
    expect(t.getTopLeft(find.textContaining('💡')).dy, lessThan(120));
    expect(t.takeException(), isNull);
  }

  testWidgets('서버에 영상이 없으면(404) 칸이 없다', (t) async {
    final asked = <String>[];
    SenseLessonVideo.probe = (u) async {
      asked.add(u);
      return null;
    };
    await show(t, const SenseLessonScreen(index: 0), ready: find.textContaining('💡'));
    expect(asked, ['https://auth.talkverse.uk/art/video/ar/sense_L1.mp4']);
    expectNoVideoBox(t);
  });

  testWidgets('서버에 묻지 못해도(오프라인·시간 초과) 칸이 없다', (t) async {
    SenseLessonVideo.probe = (u) async => throw const SocketException('offline');
    await show(t, const SenseLessonScreen(index: 0), ready: find.textContaining('💡'));
    expectNoVideoBox(t);
  });

  testWidgets('답을 기다리는 동안에도 칸·돌아가는 표시가 없다', (t) async {
    SenseLessonVideo.probe = (u) => Future.delayed(const Duration(days: 1), () => null);
    await show(t, const SenseLessonScreen(index: 0), ready: find.textContaining('💡'));
    expectNoVideoBox(t);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(days: 2)); // 걸어 둔 기다림을 끝낸다
  });

  testWidgets('영상은 있는데 틀지 못해도(이 시험 환경에는 영상 틀이 없다) 오류 글자 없이 칸이 없다', (t) async {
    SenseLessonVideo.probe = (u) async => {'etag': '"abc"'};
    await show(t, const SenseLessonScreen(index: 0), ready: find.textContaining('💡'));
    expectNoVideoBox(t);
  });

  testWidgets('서버에 영상이 있으면 지문 붙인 주소로 열어 외울 대화 위에 보인다. 누르면 틀고 다시 누르면 멈춘다', (t) async {
    final real = VideoPlayerPlatform.instance;
    final fake = _FakeVideo();
    VideoPlayerPlatform.instance = fake;
    addTearDown(() => VideoPlayerPlatform.instance = real);
    SenseLessonVideo.probe = (u) async => {'etag': '"c61cdfe1487abedda918e97572f8ce2c"', 'content-length': '5571884'};
    await show(t, const SenseLessonScreen(index: 0), ready: find.byKey(const ValueKey('memorize-video')));
    expect(fake.opened, ['https://auth.talkverse.uk/art/video/ar/sense_L1.mp4?v=c61cdfe1487a']);
    final box = find.byKey(const ValueKey('memorize-video'));
    expect(box, findsOneWidget);
    expect(t.getSize(box).width / t.getSize(box).height, closeTo(16 / 9, 0.01));
    expect(t.getBottomLeft(box).dy, lessThan(t.getTopLeft(find.textContaining('💡')).dy)); // 안내·문장보다 위
    expect(find.byIcon(Icons.play_circle_fill), findsOneWidget);
    await t.tap(box);
    await t.pump();
    await t.pump();
    expect(fake.playing, isTrue);
    expect(find.byIcon(Icons.play_circle_fill), findsNothing);
    await t.tap(box);
    await t.pump();
    await t.pump();
    expect(fake.playing, isFalse);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox()); // 화면을 닫으면 틀도 닫는다
    for (var i = 0; i < 10 && fake.disposed == 0; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await t.pump();
    }
    expect(fake.disposed, 1);
  });

  testWidgets('참고 회차는 서버에 묻지도 않는다', (t) async {
    final asked = <String>[];
    SenseLessonVideo.probe = (u) async {
      asked.add(u);
      return null;
    };
    await show(t, const SenseLessonScreen(index: 1), ready: find.text('닫기'));
    expect(find.text('닫기'), findsOneWidget);
    expect(asked, isEmpty);
  });

  group('급 이름은 원고 차례', () {
    Map<String, dynamic> lesson(String id, String title) => {
          'id': '$id-talk',
          'kind': 'memorize',
          'title': '$title 대화',
          'note': '통째로 외워요',
          'sentences': [
            {'ar': 'أيوه.', 'rd': '아이와.', 'ko': '응.'},
          ],
        };
    Map<String, dynamic> level(String id, String title) => {
          'id': id,
          'title': title,
          'lessons': [lesson(id, title)],
        };

    test('차례 번호 — id 가 아니라 놓인 자리', () {
      final d = {
        'levels': [level('L3', '셋째였던 것'), level('LX', '새로 낀 것'), level('L1', '첫째였던 것')],
      };
      final all = SenseCourse.flat({...d, 'levels': SenseCourse.visibleLevels(d)});
      expect([for (final e in all) SenseCourse.label(SenseCourse.pos(all, e.$1))], ['S1', 'S2', 'S3']);
      expect([for (final e in all) e.$2['id']], ['L3-talk', 'LX-talk', 'L1-talk']); // 열람 기록·영상 주소에 쓰는 id 는 그대로
    });

    /// 서버에서 받은 원고(차례를 바꾸고 새 세션을 끼운 것)를 쓰는 앱.
    void useServerScript() {
      const rel = 'grammar/sense_course.json';
      File('${dir.path}/files/$rel')
        ..createSync(recursive: true)
        ..writeAsStringSync(json.encode({
          'levels': [level('L3', '셋째였던 것'), level('LX', '새로 낀 것'), level('L1', '첫째였던 것')],
        }));
      File('${dir.path}/state.json').writeAsStringSync(json.encode({
        'rev': 99,
        'files': {rel: 'x'},
        'removed': <String>[],
      }));
      ScriptSync.instance = ScriptSync.forTest(dir: dir, fetch: (_) async => null, baseline: {'rev': 1, 'files': <String, String>{}});
    }

    testWidgets('목록 — 서버 원고에서 차례가 바뀌고 세션이 늘어도 S1, S2, S3 으로 따라간다', (t) async {
      useServerScript();
      SenseLessonVideo.probe = (u) async => null;
      await show(t, const SenseCourseScreen(), ready: find.textContaining('셋째였던 것'));
      expect(find.text('1단계  셋째였던 것'), findsOneWidget);
      expect(find.text('2단계  새로 낀 것'), findsOneWidget);
      expect(find.text('3단계  첫째였던 것'), findsOneWidget);
      expect(find.byKey(const ValueKey('sense-L3-talk')), findsOneWidget);
      expect(find.byKey(const ValueKey('sense-LX-talk')), findsOneWidget);
    });

    testWidgets('회차 화면 — 제목은 차례 번호, 영상 자리는 회차 id 그대로', (t) async {
      useServerScript();
      final asked = <String>[];
      SenseLessonVideo.probe = (u) async {
        asked.add(u);
        return null;
      };
      await show(t, const SenseLessonScreen(index: 0), ready: find.textContaining('💡'));
      expect(find.textContaining('1단계 · 1회'), findsOneWidget);
      expect(asked, ['https://auth.talkverse.uk/art/video/ar/sense_L3.mp4']);
      await show(t, const SenseLessonScreen(key: ValueKey('second'), index: 1), ready: find.textContaining('2단계'));
      expect(find.textContaining('2단계 · 1회'), findsOneWidget);
      expect(asked.length, 1); // LX-talk 는 번호가 없어 정해진 자리가 없다(원고에 video 를 적으면 그 자리)
    });
  });
}
