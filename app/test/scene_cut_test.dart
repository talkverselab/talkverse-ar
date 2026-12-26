import 'package:arabic_universe/services/art_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// 회화 그림은 대사 줄을 컷 수로 고르게 나눠 넘긴다 — 대사보다 앞서가지 않게(12-26).
void main() {
  List<int> cuts(int total, int c) => [for (var i = 1; i <= total; i++) ArtService.cutNo(i, total, c)];

  test('줄 수와 컷 수에 맞게 고르게 나눈다', () {
    expect(cuts(8, 4), [1, 1, 2, 2, 3, 3, 4, 4]);
    expect(cuts(10, 4), [1, 1, 1, 2, 2, 3, 3, 3, 4, 4]);
    expect(cuts(12, 4), [1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4]);
    expect(cuts(14, 4), [1, 1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4]);
    expect(cuts(5, 4), [1, 1, 2, 3, 4]);
    expect(cuts(14, 7), [for (var i = 1; i <= 14; i++) (i + 1) ~/ 2]);
    expect(cuts(12, 1).toSet(), {1});
  });

  test('컷 수는 가장 큰 번호로 세고, 빠진 컷은 가까운 컷을 보인다', () {
    expect(ArtService.pickCut({1: 'a', 2: 'b', 4: 'd'}, 5, 8), 'b');
    expect(ArtService.pickCut({1: 'a', 2: 'b', 4: 'd'}, 8, 8), 'd');
    expect(ArtService.pickCut({1: 'a'}, 9, 12), 'a');
    expect(ArtService.pickCut({}, 1, 8), isNull);
  });
}
