import 'package:arabic_universe/data/db/app_database.dart';
import 'package:arabic_universe/data/db/seed_loader.dart';
import 'package:arabic_universe/data/entitlement.dart';
import 'package:arabic_universe/data/purchase.dart';
import 'package:arabic_universe/embed.dart';
import 'package:arabic_universe/screens/dialogue_screen.dart';
import 'package:arabic_universe/screens/episode_screen.dart';
import 'package:arabic_universe/screens/sentence_flashcard_screen.dart';
import 'package:arabic_universe/screens/speaking_practice_screen.dart';
import 'package:arabic_universe/services/chunk_index_service.dart';
import 'package:arabic_universe/services/dialogue_audio.dart';
import 'package:arabic_universe/services/dialogue_service.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 잠긴 회화의 문장이 문장 카드·문장 말하기·청크 검색으로 새지 않는지, 그 화면들의 듣기가 녹음을 먼저 쓰는지(12-29).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <String>[];

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final c in ['flutter_tts', 'xyz.luan/audioplayers', 'xyz.luan/audioplayers.global']) {
      m.setMockMethodCallHandler(MethodChannel(c), (call) async {
        calls.add('$c ${call.method}');
        return c == 'flutter_tts' ? 1 : null;
      });
    }
    m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers.global/events'), (_) async => null);
    m.allMessagesHandler = (ch, h, msg) async => ch.startsWith('xyz.luan/audioplayers/events/') ? const StandardMethodCodec().encodeSuccessEnvelope(null) : h?.call(msg);
    appDb = AppDatabase.forTesting(NativeDatabase.memory());
    await SeedLoader(appDb).seedIfNeeded();
    await EpisodeCatalog.instance.ensureLoaded();
    await ChunkIndexService.instance.ensureLoaded();
  });
  tearDown(() => Purchase.owned.value = const {});
  tearDownAll(() => appDb.close());

  void premium(bool on) => Purchase.owned.value = on ? const {'lang_ar_life': 0} : const {};
  Dialogue locked() => DialogueService.instance.all.firstWhere((d) => !Access.dialogueFree(d));

  Future<void> show(WidgetTester t, Widget w) async {
    await t.runAsync(() async {
      await t.pumpWidget(MaterialApp(home: w));
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    await t.pump();
  }

  testWidgets('문장 카드 — 이용권이 없으면 열린 편의 문장만', (t) async {
    final turns = (await t.runAsync(() => appDb.select(appDb.turns).get()))!;
    int shown() => t.widgetList<RichText>(find.byType(RichText)).map((x) => RegExp(r'^\d+ / (\d+)$').firstMatch(x.text.toPlainText())).nonNulls.map((m) => int.parse(m[1]!)).first;
    premium(false);
    final open = turns.where((x) => Access.canTurn(x.level, x.episodeId)).length;
    expect(open, inExclusiveRange(0, turns.length));
    await show(t, SentenceFlashcardScreen(key: UniqueKey()));
    expect(shown(), open);
    premium(true);
    await show(t, SentenceFlashcardScreen(key: UniqueKey()));
    expect(shown(), turns.length);
  });

  test('줄 잠금 판정 — 옛 이야기는 열림, 편은 회화와 같은 판정, 목록에서 빠진 편은 닫힘', () {
    premium(false);
    expect(Access.canTurn('L1', 'ep1'), isTrue);
    for (final d in DialogueService.instance.all) {
      expect(Access.canTurn(d.id, d.id), Access.dialogueFree(d), reason: d.id);
    }
    expect(Access.canTurn('r9_gone', 'r9_gone'), isFalse);
    premium(true);
    expect(Access.canTurn('r9_gone', 'r9_gone'), isTrue);
  });

  test('청크 검색 — 잠긴 편의 문장은 이용권이 있을 때만(아랍어·뜻 검색 모두)', () {
    final s = ChunkIndexService.instance;
    final t = locked().turns.first;
    bool has(String q) => s.search(q).any((h) => h.sentences.any((x) => x.tl == t.tl && x.episodeId == locked().id));
    final word = RegExp(r'[\u0621-\u064A]{3,}').firstMatch(t.tl)![0]!;
    premium(true);
    expect(has(t.ko), isTrue);
    final all = s.openCount;
    premium(false);
    expect(has(t.ko), isFalse);
    expect(s.openCount, lessThan(all));
    for (final h in s.search(word)) {
      for (final x in h.sentences) {
        expect(x.episodeId == null || Access.canTurn(x.level!, x.episodeId), isTrue);
      }
    }
    for (final w in s.topWords(24)) {
      expect(s.search(w), isNotEmpty, reason: '추천 낱말을 눌렀는데 빈 화면 $w');
    }
  });

  testWidgets('문장 말하기 — 잠긴 편은 자물쇠, 누르면 시험이 열리지 않는다', (t) async {
    t.view.physicalSize = const Size(1000, 60000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    premium(false);
    await show(t, SpeakingPracticeScreen(key: UniqueKey()));
    final n = DialogueService.instance.all.where((d) => !Access.dialogueFree(d)).length;
    expect(find.byIcon(Icons.lock_outline), findsNWidgets(n));
    await t.tap(find.byIcon(Icons.lock_outline).first);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(SpeakingTestScreen), findsNothing);
    premium(true);
    await show(t, SpeakingPracticeScreen(key: UniqueKey()));
    expect(find.byIcon(Icons.lock_outline), findsNothing);
  });

  testWidgets('듣기 — 녹음이 있으면 녹음을 먼저, 없거나 글이 다르면 기기 음성', (t) async {
    final d = DialogueService.instance.all.firstWhere((d) => d.gendersF.isEmpty && !d.turns.first.tl.contains('{'));
    final x = d.turns.first;
    DialogueAudio.instance.debugLines(d.id, [for (final v in ['m', 'f']) {'episode': d.id, 'turn': x.num, 'voice': v, 'key': 'a.mp4', 'ms': 1, 'text': x.tl}]);
    Future<List<String>> run(String text) async {
      calls.clear();
      await t.runAsync(() async {
        speakSaved(d.id, x.num, text, gender: 'male').ignore();
        await Future<void>.delayed(const Duration(milliseconds: 600));
      });
      return [...calls];
    }

    final rec = await run(x.tl);
    expect(rec.any((c) => c.startsWith('xyz.luan/audioplayers ')), isTrue, reason: '$rec');
    expect(rec, isNot(contains('flutter_tts speak')));
    expect(await run('كلام تاني'), contains('flutter_tts speak'));
    await t.runAsync(() => DialogueAudio.instance.stop().timeout(const Duration(seconds: 1), onTimeout: () {}));
  });

  test('회화 첫 화면 카드 — 마지막으로 연 편이 잠겼으면 열린 첫 편', () {
    final all = DialogueService.instance.all;
    final shut = all.firstWhere((d) => !Access.dialogueFree(d)), free = all.lastWhere(Access.dialogueFree);
    premium(false);
    expect(Access.cardDialogue(all, free.id), free);
    expect(Access.dialogueFree(Access.cardDialogue(all, shut.id)!), isTrue);
    expect(Access.dialogueFree(Access.cardDialogue(all, null)!), isTrue);
    premium(true);
    expect(Access.cardDialogue(all, shut.id), shut);
  });

  testWidgets('잠긴 편은 눌러 봐도 「마지막으로 연 편」으로 남지 않는다', (t) async {
    final shut = DialogueService.instance.all.firstWhere((d) => !Access.dialogueFree(d));
    premium(false);
    await t.pumpWidget(MaterialApp(home: DialogueScreen(dialogue: shut)));
    await t.pump();
    expect(DialogueService.instance.lastOpenedId, isNot(shut.id));
  });

  test('청크 검색 — 잠긴 문법 스텝의 예문은 빠진다', () {
    ChunkIndexService.instance.debugLoad(const [
      IndexedSentence('أنا كويس.', '', '잘 지내', '문법', 'female', step: 2),
      IndexedSentence('إنت كويس.', '', '너 잘 지내', '문법', 'female', step: 3),
    ]);
    Set<String> found() => {for (final h in ChunkIndexService.instance.search('كويس')) for (final x in h.sentences) x.tl};
    premium(false);
    expect(found(), {'أنا كويس.'});
    premium(true);
    expect(found(), hasLength(2));
  });
}
