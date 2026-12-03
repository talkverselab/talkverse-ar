import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import '../services/achievements.dart';
import '../widgets/achievement_desk.dart';
import '../widgets/spanish_decor.dart';
import 'achievement_screen.dart';

/// 「달성률」 탭(옛 「진행」) — 전체 %·갈래별 막대·배지 20개·연속 일수(베트남어앱에서 옮김, 2026-12-03)
/// 아래에 성과 데스크(이번 주 한 줄·되돌아보기·주제 섬)를 그대로 둔다.
/// 옛 숫자 카드(회화 턴·핵심 동사·빈도 단어 DB)는 뺐다 — 회화 턴은 「이야기 문장 익히기」 막대로 옮겼고,
/// 핵심 동사는 메뉴에서 열 길이 없으며, 빈도 단어 DB 는 늘 「전체 / 전체」 였다.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cal,
      appBar: AppBar(
        title: Text(tr('달성률 · تقدم')),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: () => Achieve.tick.value++),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)),
        children: [
          const AchievementPane(),
          const SizedBox(height: 18),
          // 성과 데스크(일본어앱 시안 02 §5) — 이번 주 한 줄·되돌아보기·주제 섬. 큰 숫자 대신 문장.
          const AchievementDesk(),
          const SizedBox(height: 24),
          const BandDivider(),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'خطوة خطوة',
              style: TextStyle(color: AppColors.tintaLight, fontSize: 12, letterSpacing: 2),
            ),
          ),
        ],
      ),
    );
  }
}
