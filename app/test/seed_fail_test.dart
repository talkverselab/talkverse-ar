import 'package:arabic_universe/data/db/app_database.dart';
import 'package:arabic_universe/data/db/seed_loader.dart';
import 'package:arabic_universe/embed.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class _Fail extends SeedLoader {
  final int left;
  _Fail(super.db, this.left);
  @override
  Future<void> seedIfNeeded() async => throw 'disk full';
  @override
  Future<int> turnCount() async => left;
  @override
  Future<int> wordCount() async => left;
}

void main() {
  test('자료 넣기 실패: 앞서 넣은 자료가 있으면 열고, 하나도 없으면 안내한다', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    addTearDown(() => startupError = null);
    await seedOrExplain(_Fail(db, 0));
    expect(startupError, 'disk full');
    await seedOrExplain(_Fail(db, 10));
    expect(startupError, isNull);
  });
}
