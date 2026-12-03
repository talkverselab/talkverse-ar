/// 이집트 구어 절벽 값(레마 기준) — 화면·앱 소개가 모두 여기를 쓴다.
/// 2026-12-03 사용자가 정한 새 구간 표: 학습 범위 1~1,544위, 단계 L0(1~60) · L1(~278) · L2(~420) · L3(~692) · L4(~1,544).
/// 원본 = `data/freq/cliff_levels_ar.json`, 앱 자료 = `assets/data/cliff/levels_ar.json`(test/cliff_words_test.dart 가 견준다).
const List<int> kWordCliffs = [60, 278, 420, 692];

/// 각 단계 끝까지의 누적 %(전체 낱말 등장 횟수 기준). 마지막은 [kWordCapPct].
const List<double> kWordCliffPcts = [55.6, 76.0, 81.1, 86.1];
const int kWordCap = 1544;
const double kWordCapPct = 92.8;
const int kWordUnit = 20;

/// 화면 단계 이름 — 낱말 자료(`words_ar.json`)의 `level` 값과 같다.
const List<String> kCliffNames = ['L0', 'L1', 'L2', 'L3', 'L4'];

/// 순위 → 단계 이름(L0~L4). 범위 밖이면 빈 문자열.
String cliffLevelOf(int rank) {
  if (rank < 1 || rank > kWordCap) return '';
  for (var i = 0; i < kWordCliffs.length; i++) {
    if (rank <= kWordCliffs[i]) return kCliffNames[i];
  }
  return kCliffNames.last;
}
