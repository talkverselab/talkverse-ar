import 'package:arabic_universe/screens/appendix_screen.dart';
import 'package:arabic_universe/screens/keyboard_practice_screen.dart';
import 'package:arabic_universe/screens/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 배우기 메뉴 차례 — 정규과정 = 언어감각 → L0 문장 → 절벽 단어, 맨 아래 묶음 = 부록(2026-12-03, 베트남어앱과 같게).
void main() {
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (_) async => 1);
    SharedPreferences.setMockInitialValues({});
    rootBundle.clear();
  });

  Future<void> showMenu(WidgetTester t, Size size) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: Padding(padding: const EdgeInsets.all(16), child: homeMenuForTest())))));
    await t.pump();
  }

  /// 화면에서 읽는 차례(위에서 아래, 같은 줄은 왼쪽에서 오른쪽).
  /// 항목은 글자가 든 타일의 자리로 견준다(글자는 타일 안에서 가운데 놓여 줄 수에 따라 높이가 다르다).
  int order(WidgetTester t, Finder a, Finder b) {
    Offset at(Finder f) {
      final tile = find.ancestor(of: f, matching: find.byType(InkWell));
      return t.getTopLeft(tile.evaluate().isEmpty ? f : tile.first);
    }

    final pa = at(a), pb = at(b);
    return (pa.dy - pb.dy).abs() > 1 ? pa.dy.compareTo(pb.dy) : pa.dx.compareTo(pb.dx);
  }

  for (final size in const [Size(360, 3000), Size(440, 3000)]) {
    testWidgets('정규과정 차례 · 폭 ${size.width}', (t) async {
      await showMenu(t, size);
      final head = find.text('정규과정'), sense = find.text('언어감각 익히기'), l0 = find.text('L0 자주 쓰는 문장');
      final cliff = find.textContaining('절벽 단어');
      final next = find.text('기초');
      for (final f in [head, sense, l0, cliff, next]) {
        expect(f, findsOneWidget);
      }
      expect(order(t, head, sense), lessThan(0));
      expect(order(t, sense, l0), lessThan(0));
      expect(order(t, l0, cliff), lessThan(0));
      // 절벽 단어는 정규과정 묶음의 끝 — 다음 묶음 제목(기초)보다 위, 단어 묶음에는 없다
      expect(order(t, cliff, next), lessThan(0));
      expect(order(t, cliff, find.text('자주 나오는 단어')), lessThan(0));
      expect(order(t, find.text('문법').first, find.text('주제별 회화')), lessThan(0)); // 나머지 묶음은 그대로
      expect(t.takeException(), isNull);
    });

    testWidgets('부록은 맨 아래 묶음 · 폭 ${size.width}', (t) async {
      await showMenu(t, size);
      expect(find.text('부록'), findsNWidgets(2)); // 묶음 제목 + 항목
      expect(find.text('키보드 연습'), findsOneWidget);
      final bottom = t.getTopLeft(find.text('부록').first).dy;
      for (final other in ['정규과정', '기초', '회화', '단어', '참고', '청크 검색']) {
        expect(t.getTopLeft(find.text(other).first).dy, lessThan(bottom), reason: other);
      }
      expect(find.textContaining('OPI'), findsNothing);
      expect(find.textContaining('준비 중'), findsNothing);
    });
  }

  testWidgets('부록 → 키보드 연습으로 들어간다. 부록에는 항목 하나뿐', (t) async {
    await showMenu(t, const Size(390, 3000));
    await t.tap(find.text('키보드 연습'));
    await t.pumpAndSettle();
    expect(find.byType(AppendixScreen), findsOneWidget);
    expect(find.byType(ListTile), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('appendix-keyboard')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(KeyboardPracticeScreen), findsOneWidget);
  });
}
