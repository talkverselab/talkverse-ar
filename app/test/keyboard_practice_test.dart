import 'dart:io';

import 'package:arabic_universe/screens/keyboard_practice_screen.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:arabic_universe/core/tr_text.dart' show Text;
import 'package:flutter/services.dart' show MethodChannel, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 키보드 연습(부록) — 견주기, 다음 글쇠, 자판 그림, 자료, 따라 쓰기 화면.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (_) async => 1);
    SharedPreferences.setMockInitialValues({});
    rootBundle.clear();
  });

  test('견주기 — 모음 부호·늘임표·문장부호·띄어쓰기 개수는 보지 않고, 글자가 다르면 다른 글', () {
    expect(arTypeSame('ازيك', 'إزيك؟'), isFalse); // 함자 꼴은 따로 친다
    expect(arTypeSame('إزيك', 'إزيك؟'), isTrue);
    expect(arTypeSame('  آه   ماشي ', 'آه، ماشي.'), isTrue);
    expect(arTypeSame('شُكْرًا', 'شكرا'), isTrue);
    expect(arTypeSame('شكرا', 'شُكْرًا'), isTrue);
    expect(arTypeSame('شكـــرا', 'شكرا'), isTrue);
    expect(arTypeSame('شكر', 'شكرا'), isFalse);
    expect(arTypeSame('حاجه', 'حاجة'), isFalse);
    expect(arTypeSame('علي', 'على'), isFalse);
    expect(arTypeSame('آهماشي', 'آه ماشي'), isFalse);
    expect(arTypeSame('', '؟'), isFalse); // 글자가 없는 글은 맞을 수 없다
    expect(arTypeSame('', ''), isFalse);
  });

  test('다음 글쇠 — 차례대로, 띄어쓰기, Shift 글자, 잘못 치면 지우기, 다 치면 없음', () {
    expect(nextKey('', 'لا.'), const KeyHint('ل'));
    expect(nextKey('ل', 'لا.'), const KeyHint('ا'));
    expect(nextKey('لا', 'لا.'), isNull);
    expect(nextKey('لا ', 'لا.'), isNull);
    expect(nextKey('آه', 'آه، ماشي.'), const KeyHint(kKeySpace));
    expect(nextKey('آه ', 'آه، ماشي.'), const KeyHint('م'));
    expect(nextKey('', 'أنا'), const KeyHint('ا', shift: true));
    expect(nextKey('', 'إزيك؟'), const KeyHint('غ', shift: true));
    expect(nextKey('', 'آه'), const KeyHint('ى', shift: true));
    expect(nextKey('لب', 'لا.'), const KeyHint(kKeyBackspace));
    expect(nextKey('لا ا', 'لا.'), const KeyHint(kKeyBackspace));
    expect(nextKey('لَ', 'لا'), const KeyHint('ا')); // 부호를 쳐도 틀린 것이 아니다
  });

  test('자판 — 표준 101 배열: 줄마다 글쇠 수·자리, 글자가 겹치지 않고 아랍어 28자가 모두 있다', () {
    expect([for (final r in kArKeyRows) r.length], [13, 12, 11, 10]);
    expect(kArKeyRows[1].map((k) => k.$1).join(), 'ضصثقفغعهخحجد');
    expect(kArKeyRows[1].map((k) => k.$2).join(), 'qwertyuiop[]');
    expect(kArKeyRows[2].map((k) => k.$1).join(), 'شسيبلاتنمكط');
    expect(kArKeyRows[2].map((k) => k.$2).join(), "asdfghjkl;'");
    expect(kArKeyRows[3].map((k) => k.$1).join(' '), 'ئ ء ؤ ر لا ى ة و ز ظ');
    expect(kArKeyRows[3].map((k) => k.$2).join(), 'zxcvbnm,./');
    expect(kArKeyRows[0].first, ('ذ', '`'));
    final all = [for (final r in kArKeyRows) for (final k in r) k.$1];
    expect(all.toSet().length, all.length);
    for (final ch in 'ابتثجحخدذرزسشصضطظعغفقكلمنهوي'.split('')) {
      expect(all, contains(ch), reason: ch);
    }
    for (final e in kShiftKeys.entries) {
      expect(all, contains(e.value), reason: e.key);
    }
  });

  group('자료', () {
    final csv = File(KeyboardData.wordAsset).readAsStringSync();
    final sentences = File(KeyboardData.sentenceAsset).readAsStringSync();

    test('낱말 20개씩 두 묶음(쉬운 낱말), 문장 20개씩 — 모두 자판의 글쇠만으로 칠 수 있다', () {
      final sets = KeyboardData.parse(csv, sentences);
      final words = sets.where((s) => s.words).toList(), sents = sets.where((s) => !s.words).toList();
      expect(words.map((s) => s.id), ['w1', 'w2']);
      expect(words.every((s) => s.items.length == 20), isTrue);
      expect(sents.length, 10);
      expect(sents.expand((s) => s.items).length, 200);
      expect({for (final s in sets) s.id}.length, sets.length);
      final keys = {for (final r in kArKeyRows) for (final k in r) ...k.$1.split(''), ...kShiftKeys.keys, ' '};
      for (final it in sets.expand((s) => s.items)) {
        expect(it.ko, isNotEmpty, reason: it.ar);
        final n = arTypeNorm(it.ar);
        expect(n, isNotEmpty, reason: it.ar);
        expect(n.split('').every(keys.contains), isTrue, reason: '${it.ar} → $n');
        expect(arTypeSame(n, it.ar), isTrue, reason: it.ar);
        // 다음 글쇠를 따라 치면 끝까지 간다
        var typed = '';
        for (var i = 0; i < 80; i++) {
          final k = nextKey(typed, it.ar);
          if (k == null) break;
          expect(k.key, isNot(kKeyBackspace), reason: it.ar);
          typed += k.key == kKeySpace ? ' ' : (k.shift ? kShiftKeys.entries.firstWhere((e) => e.value == k.key).key : k.key);
        }
        expect(arTypeSame(typed, it.ar), isTrue, reason: it.ar);
      }
      for (final it in words.expand((s) => s.items)) {
        expect(KeyboardData.easyWord.hasMatch(it.ar), isTrue, reason: it.ar);
      }
    });

    test('낱말 표의 열이 늘거나 차례가 바뀌어도 이름으로 찾고, 열이 없으면 낱말 묶음 없이 문장만', () {
      const moved = 'ko,extra,word,reading\n나,x,انا,아나\n"그냥, 하지만",x,بس,바스\n접미,x,ـه,우\n';
      final w = KeyboardData.parseWords(moved);
      expect([for (final x in w) (x.ar, x.rd, x.ko)], [('انا', '아나', '나'), ('بس', '바스', '그냥, 하지만')]);
      expect(KeyboardData.parseWords('a,b\n1,2\n'), isEmpty);
      expect(KeyboardData.parseWords(''), isEmpty);
      final only = KeyboardData.parse('a,b\n1,2\n', sentences);
      expect(only.any((s) => s.words), isFalse);
      expect(only.length, 10);
      expect(KeyboardData.parse(null, null), isEmpty);
    });
  });

  Future<void> show(WidgetTester t, Size size, Widget home, {Finder? ready}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: home));
    for (var i = 0; i < 40; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
      await t.pump();
      if (ready != null && ready.evaluate().isNotEmpty) break;
    }
  }

  Color keyColor(WidgetTester t, String name) =>
      ((t.widget<Container>(find.byKey(ValueKey('kbd-key-$name')).first).decoration as BoxDecoration).color)!;

  for (final w in [320.0, 390.0, 700.0]) {
    testWidgets('첫 화면 — 자판 그림과 묶음 목록, 폭 $w 에서 넘침 없음', (t) async {
      await show(t, Size(w, 900), const KeyboardPracticeScreen(), ready: find.byKey(const ValueKey('kbd-w1')));
      expect(find.byKey(const ValueKey('kbd-layout')), findsOneWidget);
      expect(find.text('낱말 따라 쓰기'), findsOneWidget);
      expect(find.byKey(const ValueKey('kbd-w1')), findsOneWidget);
      // 자판은 놓인 자리 그대로: ض 이 ص 의 왼쪽, 첫 글쇠 줄이 화면 안
      expect(t.getTopLeft(find.byKey(const ValueKey('kbd-key-ض'))).dx, lessThan(t.getTopLeft(find.byKey(const ValueKey('kbd-key-ص'))).dx));
      expect(t.getTopRight(find.byKey(const ValueKey('kbd-key-$kKeyBackspace'))).dx, lessThanOrEqualTo(w));
      await t.dragUntilVisible(find.text('문장 따라 쓰기'), find.byType(ListView), const Offset(0, -200));
      expect(find.text('문장 따라 쓰기'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('따라 쓰기 — 맞으면 초록·「다음」, 다음 글쇠가 켜지고, 끝까지 치면 묶음이 끝난 것으로 남는다', (t) async {
    const set = TypeSet('t1', true, 1, [TypeItem('أنا', '아나', '나'), TypeItem('آه، ماشي.', '아, 마시.', '응, 알았어.')]);
    await show(t, const Size(390, 900), const TypingScreen(set: set));
    expect(find.text('낱말 1 · 1/2'), findsOneWidget);
    expect(find.text('건너뛰기'), findsOneWidget);
    // 오른쪽에서 왼쪽 입력 칸
    final field = t.widget<TextField>(find.byKey(const ValueKey('kbd-input')));
    expect(field.textDirection, TextDirection.rtl);
    expect(field.textAlign, TextAlign.right);
    // 첫 글자 أ = Shift + ا
    expect(keyColor(t, 'ا'), keyColor(t, kKeyShift));
    expect(keyColor(t, 'ا'), isNot(keyColor(t, 'ب')));

    await t.enterText(find.byKey(const ValueKey('kbd-input')), 'أ');
    await t.pump();
    expect(find.text('건너뛰기'), findsOneWidget);
    expect(keyColor(t, 'ن'), isNot(keyColor(t, 'ب')));
    expect(keyColor(t, kKeyShift), keyColor(t, 'ب'));

    await t.enterText(find.byKey(const ValueKey('kbd-input')), 'أب');
    await t.pump();
    expect(keyColor(t, kKeyBackspace), isNot(keyColor(t, 'ب'))); // 잘못 친 글자 → 지우기

    await t.enterText(find.byKey(const ValueKey('kbd-input')), 'أنا');
    await t.pump();
    expect(find.text('다음'), findsOneWidget);
    expect(find.text('건너뛰기'), findsNothing);
    expect(t.widget<Text>(find.byKey(const ValueKey('kbd-word-0'))).style!.color, isNot(Colors.black));

    await t.tap(find.byKey(const ValueKey('kbd-next')));
    await t.pump();
    expect(find.text('낱말 1 · 2/2'), findsOneWidget);
    expect(find.text('건너뛰기'), findsOneWidget);
    // 둘째 글: 낱말마다 색이 따로 — 첫 낱말만 치면 첫 낱말만 초록
    await t.enterText(find.byKey(const ValueKey('kbd-input')), 'آه');
    await t.pump();
    final c0 = t.widget<Text>(find.byKey(const ValueKey('kbd-word-0'))).style!.color, c1 = t.widget<Text>(find.byKey(const ValueKey('kbd-word-1'))).style!.color;
    expect(c0, isNot(c1));
    expect(find.text('آه،'), findsOneWidget); // 보여 주는 글에는 문장부호가 그대로
    expect(find.text('건너뛰기'), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('kbd-input')), 'آه ماشي');
    await t.pump();
    expect(find.text('다음'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('kbd-next')));
    for (var i = 0; i < 10; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await t.pump();
    }
    expect(find.text('2개를 다 쳐 봤어요'), findsOneWidget);
    expect(await t.runAsync(KeyboardProgress.done), {'t1'});
    expect(t.takeException(), isNull);
  });

  testWidgets('자판 숨기기 — 그림을 접을 수 있다. 폭 320 에서도 넘침 없음', (t) async {
    const set = TypeSet('t2', false, 3, [TypeItem('إزيك؟ عامل إيه؟', '이자이약? 아밀 에?', '안녕? 어떻게 지내?')]);
    await show(t, const Size(320, 700), const TypingScreen(set: set));
    expect(find.text('문장 3 · 1/1'), findsOneWidget);
    expect(find.byKey(const ValueKey('kbd-board')), findsOneWidget);
    await t.ensureVisible(find.byKey(const ValueKey('kbd-board-toggle')));
    await t.tap(find.byKey(const ValueKey('kbd-board-toggle')));
    await t.pump();
    expect(find.byKey(const ValueKey('kbd-board')), findsNothing);
    expect(find.text('자판 보기'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
