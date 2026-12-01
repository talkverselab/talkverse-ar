/// 이집트 구어 절벽 값(레마 기준, 2026-11-03 산출) — 화면·앱 소개가 모두 여기를 쓴다.
/// 누적 55/60/70/80% 에 처음 닿는 순위가 R1~R4 의 끝, 그 뒤는 R5. R5 는 2,000위에서 끊음(누적 91.7%).
const List<int> kWordCliffs = [68, 101, 216, 512];
const int kWordCap = 2000;
const double kWordCapPct = 91.7;
const int kWordUnit = 20;

/// 화면 이름: 절벽 구간 R1~R5 → L0A·L0B·L1·L2·L3(사용자 12-01, VI_STANDARD §1 — 베트남어앱 579c4b4 와 같음). 내부 키는 R1~R5 그대로.
const List<String> kCliffNames = ['L0A', 'L0B', 'L1', 'L2', 'L3'];
String cliffLabel(String region) {
  final i = RegExp(r'^R[1-5]$').hasMatch(region) ? int.parse(region.substring(1)) - 1 : -1;
  return i < 0 ? region : kCliffNames[i];
}
