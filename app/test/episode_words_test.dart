import 'dart:convert';
import 'dart:io';

import 'package:arabic_universe/core/cliff.dart';
import 'package:arabic_universe/core/theme.dart';
import 'package:arabic_universe/screens/dialogue_screen.dart';
import 'package:arabic_universe/services/dialogue_service.dart';
import 'package:arabic_universe/services/episode_words.dart';
import 'package:arabic_universe/services/word_lookup.dart';
import 'package:arabic_universe/widgets/episode_intro.dart';
import 'package:arabic_universe/widgets/episode_play_pane.dart';
import 'package:arabic_universe/widgets/glyph_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _json(String p) => json.decode(File(p).readAsStringSync()) as Map<String, dynamic>;

/// 회화 앞 「새 단어」와 「누적 단어 포함」 줄 긋기(페르시아어앱에서 옮김, 12-27).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({'ar_word_intro_sound': false}));

  final files = {
    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>())
      if (RegExp(r'/R\d/[^/]+/[^/]+\.json$').hasMatch(f.path)) _json(f.path)['id'] as String: f.path,
  };
  final table = _json('assets/data/vocab/episode_words.json')['episodes'] as Map<String, dynamic>;
  Dialogue dlg(String id) => Dialogue.fromJson(_json(files[id]!));

  test('새 낱말 표: 모든 편이 있고, 낱말은 그 편에 나오며, 한 번만 소개하고, 가르치는 낱말이다', () async {
    expect(table.keys.toSet(), files.keys.toSet(), reason: 'tools/build_episode_words.py 를 다시 돌릴 것');
    final words = {for (final w in (_json('assets/data/cliff/words_ar.json')['words'] as List).reversed) if (w['excl'] == null) w['word']: w};
    final seen = <String>{};
    for (final e in table.entries) {
      final lemmas = [for (final t in dlg(e.key).turns) ...t.lemmas];
      final found = {for (final x in (await WordLookup.instance.byLemmas(lemmas)).values) x.word};
      for (final w in (e.value as List).cast<String>()) {
        expect(seen.add(w), isTrue, reason: '두 번 소개: $w');
        expect(found, contains(w), reason: '${e.key} 에 없는 낱말');
        expect(words[w], isNotNull, reason: '단어 표에 없음: $w');
        expect(words[w]['rank'], greaterThan(kWordCliffs.first), reason: 'L0 낱말: $w');
        expect('${words[w]['reading']}', isNot(contains('/')), reason: '소리가 둘: $w');
      }
    }
    expect(seen.length, greaterThan(600));
  });

  test('새 낱말의 읽기·뜻은 단어 표와 같다', () async {
    final id = table.keys.firstWhere((k) => (table[k] as List).length > 3);
    final got = await EpisodeWords.of(dlg(id));
    expect([for (final w in got) w.word], table[id]);
    final row = (_json('assets/data/cliff/words_ar.json')['words'] as List).firstWhere((w) => w['word'] == got.first.word && w['excl'] == null);
    expect((got.first.rd, got.first.ko), (row['reading'], row['ko']));
  });

  test('줄: 새 낱말은 늘 파란 줄, 앞에서 배운 낱말은 켰을 때만 노란 줄', () {
    const w = WordEntry('بيت', '집', '베트');
    expect(TappableArabicText.lineColor(null, {'بيت'}, cumulative: true), isNull);
    expect(TappableArabicText.lineColor(w, {'بيت'}, cumulative: false), AppColors.ai);
    expect(TappableArabicText.lineColor(w, const {}, cumulative: false), isNull);
    expect(TappableArabicText.lineColor(w, const {}, cumulative: true), AppColors.gualdaBright);
    expect(TappableArabicText.lineColor(w, null, cumulative: false), AppColors.ai, reason: '맞춤 회화는 지금까지처럼');
  });

  test('「누적 단어 포함」은 켜진 것이 기본이고 고른 값을 적어 둔다', () async {
    await EpisodeWords.init();
    expect(EpisodeWords.cumulative.value, isTrue);
    await EpisodeWords.toggle();
    expect(EpisodeWords.cumulative.value, isFalse);
    expect((await SharedPreferences.getInstance()).getBool('ar_dialogue_cum_words'), isFalse);
    await EpisodeWords.toggle();
  });

  Future<void> pump(WidgetTester t, Widget w) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: Scaffold(body: w)));
    for (var i = 0; i < 5; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('새 단어 화면: 한 칸씩 넘기고 끝나면 회화로, 건너뛸 수도 있다', (t) async {
    final id = table.keys.firstWhere((k) => (table[k] as List).length == 2);
    var done = 0;
    await pump(t, EpisodeWordIntro(dialogue: dlg(id), onDone: () => done++));
    expect(find.text('새 단어 1 / 2'), findsOneWidget);
    expect(find.text(table[id][0] as String), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('word-intro-next')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('새 단어 2 / 2'), findsOneWidget);
    expect(done, 0);
    await t.tap(find.byKey(const ValueKey('word-intro-next')));
    expect(done, 1);
    await t.tap(find.byKey(const ValueKey('word-intro-skip')));
    expect(done, 2);
  });

  testWidgets('새 낱말이 없는 편은 바로 회화로 넘어간다', (t) async {
    final id = table.keys.firstWhere((k) => (table[k] as List).isEmpty);
    var done = 0;
    await pump(t, EpisodeWordIntro(dialogue: dlg(id), onDone: () => done++));
    expect(done, 1);
  });

  testWidgets('회화 화면의 「누적 단어 포함」을 끄면 앞에서 배운 낱말의 줄이 사라진다', (t) async {
    final id = table.keys.firstWhere((k) => (table[k] as List).isEmpty && dlg(k).turns.first.lemmas.isNotEmpty);
    await pump(t, EpisodePlayPane(dialogue: dlg(id), autoPlay: false));
    int lines() => t.widgetList<RichText>(find.byType(RichText)).where((x) => x.text.style?.decorationColor == AppColors.gualdaBright).length;
    expect(lines(), greaterThan(0));
    final chip = find.text('누적 단어 포함');
    await t.ensureVisible(chip);
    await t.tap(chip);
    await t.pump();
    expect(lines(), 0);
    await t.runAsync(EpisodeWords.toggle);
    await t.pump();
    expect(lines(), greaterThan(0));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('편을 열면 새 단어가 먼저 나오고, 건너뛰면 회화가 나온다', (t) async {
    final id = table.keys.firstWhere((k) => k.startsWith('r0_') && (table[k] as List).isNotEmpty);
    await pump(t, DialogueScreen(dialogue: dlg(id)));
    expect(find.byType(EpisodeWordIntro), findsOneWidget);
    expect(find.text('모든 문장 듣기'), findsNothing);
    await t.tap(find.byKey(const ValueKey('word-intro-skip')));
    await t.pump();
    expect(find.byType(EpisodeWordIntro), findsNothing);
    expect(find.text('모든 문장 듣기'), findsOneWidget);
    expect(find.byType(TappableArabicText), findsWidgets);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 20));
  });
}
