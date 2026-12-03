import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/cliff.dart';
import '../core/l10n.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import '../widgets/spanish_decor.dart';

/// 앱 소개 — 이 앱의 뼈대인 **절벽구간**을 설명한다(사용자 지시 2026-11-07, 일본어앱 about_screen 의 아랍어판).
/// 1. 단어 기준  2. 산출 방식  3. 앱에서 쓰는 곳. 문자 기준 절벽은 일본어·중국어만이라 없다. 숫자는 core/cliff.dart.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(tr('앱 소개'), style: const TextStyle(color: AppColors.sumi, fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(tr('절벽구간 — 이 앱이 단어를 나누는 기준'),
                style: const TextStyle(color: AppColors.sumiLight, fontSize: 10, letterSpacing: 2)),
          ],
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)),
        children: [
          _Lead(text: tr('이집트 영화·드라마 대사에서 자주 나오는 말은 아주 적습니다. 처음 60개 단어가 대사의 56%를 차지하고, 420개면 81%입니다. 그 뒤로는 단어를 아무리 더 외워도 들리는 비율이 조금씩만 오릅니다 — 이 급한 경사를 「절벽」이라 부르고, 절벽이 꺾이는 자리마다 단계(L0~L4)를 나눕니다.')),
          const SizedBox(height: 18),
          _H(tr('1. 단어 기준')),
          _CliffTable(
            cliffs: kWordCliffs,
            cap: kWordCap,
            pcts: [...kWordCliffPcts, kWordCapPct],
            unit: tr('어'),
            note: tr('사전 표제어 1개 = 단어 1개. 관사·접속사·전치사·대명 접미·부정 ـش 도 각각 1개로 셉니다. L4 는 1,544위에서 끊습니다(누적 92.8%).'),
          ),
          const SizedBox(height: 18),
          _H(tr('2. 산출 방식')),
          _Para(tr('말뭉치 — 이집트 구어 영화·드라마의 대사 자막 108편(작품당 1판, 44만 어절). 어절을 관사·접미로 나누면 58만 토큰입니다.')),
          _Para(tr('빈도 — 각 단어의 등장 횟수 ÷ 전체 등장 횟수. 가중치 없음.')),
          _Para(tr('단계 — 빈도순 누적 곡선이 꺾이는 자리(60·278·420·692위)가 L0~L3 의 끝이고, 그 뒤 1,544위까지가 L4 입니다(2026-12-03).')),
          const SizedBox(height: 18),
          _H(tr('3. 앱에서 쓰는 곳')),
          _Para(tr('절벽 단어 — L0→L4 순서로 20어씩 한 단원. 욕설·사람 이름·표준아랍어 꼴처럼 가르치지 않는 낱말은 흐리게 「제외」로 남깁니다. 「회화 단어 포함」을 누르면 이 앱의 회화에 나오는 단어가 「회화」 구간으로 뒤에 붙습니다.')),
          _Para(tr('회화 — 문장의 낱말을 누르면 단어창이 열립니다. 길게 누르면 글자 돋보기입니다.')),
          const SizedBox(height: 24),
          const BrushDivider(),
          const SizedBox(height: 10),
          Center(
            child: Text(tr('절벽 v3 · 단어 2026-12-03'),
                style: const TextStyle(color: AppColors.sumiLight, fontSize: 11, letterSpacing: 2)),
          ),
        ],
      ),
    );
  }
}

class _Lead extends StatelessWidget {
  final String text;
  const _Lead({required this.text});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.washiDeep,
          border: Border.all(color: AppColors.line),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(text, style: const TextStyle(color: AppColors.sumi, fontSize: 14, height: 1.6)),
      );
}

class _H extends StatelessWidget {
  final String text;
  const _H(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(color: AppColors.sumi, fontSize: 16, fontWeight: FontWeight.w800)),
      );
}

class _Para extends StatelessWidget {
  final String text;
  const _Para(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(color: AppColors.sumiLight, fontSize: 13, height: 1.55)),
      );
}

/// 단계표 — 5줄(L0~L4): 순위 범위 · 개수 · 누적 %. 막대는 단계 5칸 등폭.
class _CliffTable extends StatelessWidget {
  final List<int> cliffs; // L0~L3 끝 순위
  final int cap; // L4 끝
  final List<double> pcts; // L0~L4 끝의 누적 %
  final String unit;
  final String note;
  const _CliffTable({required this.cliffs, required this.cap, required this.pcts, required this.unit, required this.note});

  static const _colors = [AppColors.beni, AppColors.beniLight, AppColors.kinDeep, AppColors.matcha, AppColors.muted];

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String, String, String)>[];
    var prev = 0;
    for (var i = 0; i < 4; i++) {
      final end = cliffs[i];
      rows.add((kCliffNames[i], '${prev + 1}-$end', '${end - prev}$unit', '${pcts[i]}%'));
      prev = end;
    }
    rows.add((kCliffNames[4], '${prev + 1}-$cap', '${cap - prev}$unit', '${pcts[4]}%'));
    return Container(
      decoration: BoxDecoration(border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(8)),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: Row(
              children: [
                for (var i = 0; i < 5; i++)
                  Expanded(
                    child: Container(
                      height: 10,
                      margin: EdgeInsets.only(right: i < 4 ? 2 : 0),
                      decoration: BoxDecoration(color: _colors[i], borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
              ],
            ),
          ),
          for (var i = 0; i < rows.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: AppColors.line, width: i == 0 ? 0 : 0.6))),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: _colors[i], borderRadius: BorderRadius.circular(2)),
                    child: Text(rows[i].$1, style: const TextStyle(color: AppColors.washi, fontSize: 10, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(rows[i].$2, style: const TextStyle(color: AppColors.sumi, fontSize: 13, fontWeight: FontWeight.w700))),
                  SizedBox(width: 64, child: Text(rows[i].$3, textAlign: TextAlign.right, style: const TextStyle(color: AppColors.sumiLight, fontSize: 12))),
                  SizedBox(
                    width: 72,
                    child: Text(trf('누적 {0}', [rows[i].$4]), textAlign: TextAlign.right,
                        style: const TextStyle(color: AppColors.sumi, fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
            child: Text(note, style: const TextStyle(color: AppColors.sumiLight, fontSize: 11, height: 1.5)),
          ),
        ],
      ),
    );
  }
}
