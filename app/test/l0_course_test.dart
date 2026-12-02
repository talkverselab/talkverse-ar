import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:arabic_universe/screens/l0_course_screen.dart';

/// L0 자주 쓰는 문장 — 자료 모양과 날 나누기·누적 복습 범위.
void main() {
  final raw = File('assets/data/sentences/ar_l0_sentences.json').readAsStringSync();

  test('200문장 · 하루 20 · 10일, id 겹침 없음, 독음·뜻 있음', () {
    final all = L0Data.parse(raw);
    expect(all.length, 200);
    expect(L0Data.days(all.length), 10);
    expect({for (final x in all) x.id}.length, all.length);
    expect(all.every((x) => x.ar.isNotEmpty && x.rd.isNotEmpty && x.ko.isNotEmpty), isTrue);
    expect(L0Data.ofDay(all, 10).length, 20);
  });

  test('누적 복습 = 전날까지 배운 문장 전부(1일째는 없음)', () {
    final all = L0Data.parse(raw);
    expect(L0Data.reviewFor(all, 1), isEmpty);
    expect(L0Data.reviewFor(all, 2).length, 20);
    expect(L0Data.reviewFor(all, 10).length, 180);
    expect(L0Data.reviewFor(all, 3).last.id, L0Data.ofDay(all, 2).last.id);
  });

  test('여자판은 말하는 이가 여자일 때만 달라지는 문장만 바뀜', () {
    final m = L0Data.parse(raw), f = L0Data.parse(raw, female: true);
    final diff = [for (var i = 0; i < m.length; i++) if (m[i].ar != f[i].ar) i];
    expect(diff.length, 17);
    expect(f[diff.first].ko, m[diff.first].ko);
  });
}
