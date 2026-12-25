import 'package:arabic_universe/core/prefs.dart';
import 'package:arabic_universe/data/db/app_database.dart';
import 'package:arabic_universe/data/db/seed_loader.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 회화 턴 번호(version.json 의 turns)가 바뀌어 다시 채워도 학습 기록은 같은 턴에 남아야 한다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(AppDatabase, SeedLoader, Prefs)> seeded() async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final seed = SeedLoader(db);
    await seed.seedIfNeeded();
    return (db, seed, await Prefs.getInstance());
  }

  test('다시 채워도 배움·즐겨찾기·복습과 말하기 기록이 같은 턴에 남는다', () async {
    final (db, seed, prefs) = await seeded();
    final turns = await db.select(db.turns).get();
    expect(turns, isNotEmpty);
    final t = turns[3];
    final when = DateTime(2026, 11, 1);
    await db.into(db.userProgress).insert(UserProgressCompanion.insert(
          turnId: Value(t.id),
          learned: const Value(true),
          favorite: const Value(true),
          lastReviewed: Value(when),
          reviewCount: const Value(5),
        ));
    await prefs.setInt('speak_best_${t.id}', 3);

    await prefs.setInt('turns_version', -1);
    await seed.seedIfNeeded();

    final after = await db.select(db.turns).get();
    expect(after.length, turns.length);
    final same = after.singleWhere((r) => r.level == t.level && r.episodeId == t.episodeId && r.num == t.num);
    expect(same.id, isNot(t.id), reason: '턴 번호가 새로 매겨지는 상황이어야 뜻이 있는 시험');
    final p = (await db.select(db.userProgress).get()).single;
    expect(p.turnId, same.id);
    expect(p.learned, isTrue);
    expect(p.favorite, isTrue);
    expect(p.reviewCount, 5);
    expect(p.lastReviewed, when);
    expect(prefs.getInt('speak_best_${same.id}'), 3);
    expect(prefs.getInt('speak_best_${t.id}'), isNull);
  });

  test('없어진 턴의 기록만 버린다', () async {
    final (db, seed, prefs) = await seeded();
    final kept = (await db.select(db.turns).get()).first;
    final gone = await db.into(db.turns).insert(TurnsCompanion.insert(level: 'L1', episodeId: const Value('없는 편'), num: 1, speaker: 'A', es: '-'));
    for (final id in [kept.id, gone]) {
      await db.into(db.userProgress).insert(UserProgressCompanion.insert(turnId: Value(id), learned: const Value(true)));
      await prefs.setInt('speak_best_$id', 2);
    }

    await prefs.setInt('turns_version', -1);
    await seed.seedIfNeeded();

    final p = (await db.select(db.userProgress).get()).single;
    final turn = (await db.select(db.turns).get()).singleWhere((r) => r.id == p.turnId);
    expect((turn.episodeId, turn.num), (kept.episodeId, kept.num));
    expect(prefs.getKeys().where((k) => k.startsWith('speak_best_')), ['speak_best_${p.turnId}']);
  });

  test('중간에 실패하면 옛 턴과 기록이 그대로 남고, 다시 하면 되붙는다', () async {
    final (db, seed, prefs) = await seeded();
    final t = (await db.select(db.turns).get()).first;
    await db.into(db.userProgress).insert(UserProgressCompanion.insert(turnId: Value(t.id), learned: const Value(true)));
    await prefs.setInt('speak_best_${t.id}', 1);
    await prefs.setInt('turns_version', -1);

    await db.customStatement("CREATE TRIGGER stop BEFORE INSERT ON user_progress BEGIN SELECT RAISE(ABORT, 'stop'); END");
    await expectLater(seed.seedIfNeeded(), throwsA(anything));
    expect((await db.select(db.turns).get()).first.id, t.id);
    expect((await db.select(db.userProgress).get()).single.turnId, t.id);
    expect(prefs.getInt('speak_best_${t.id}'), 1);

    await db.customStatement('DROP TRIGGER stop');
    await seed.seedIfNeeded();
    final p = (await db.select(db.userProgress).get()).single;
    expect(p.learned, isTrue);
    expect(prefs.getInt('speak_best_${p.turnId}'), 1);
  });
}
