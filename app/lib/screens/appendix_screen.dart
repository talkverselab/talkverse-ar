import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/pane.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import 'keyboard_practice_screen.dart';

/// 부록 — 정규과정 밖의 자료 모음(베트남어앱 `appendix_screen.dart` 꼴, 2026-12-03). 배우기 맨 아래에서 연다.
/// 지금은 「키보드 연습」 하나. 자료가 늘면 여기에 줄을 더한다(빈 자리 표시는 두지 않는다).
class AppendixScreen extends StatelessWidget {
  const AppendixScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.washi,
        appBar: AppBar(title: Text(tr('부록'))),
        body: ListView(padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)), children: [
          _tile(context, '⌨️', tr('키보드 연습'), tr('아랍어 자판 · 낱말·문장 따라 쓰기'), const ValueKey('appendix-keyboard'), (_) => const KeyboardPracticeScreen()),
        ]),
      );

  Widget _tile(BuildContext context, String emoji, String title, String sub, Key key, WidgetBuilder to) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: AppColors.washi,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: AppColors.line)),
          child: ListTile(
            key: key,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            leading: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: AppColors.washiDeep, borderRadius: BorderRadius.circular(12)),
              child: Text(emoji, style: const TextStyle(fontSize: 22)),
            ),
            title: Text(title, style: const TextStyle(color: AppColors.sumi, fontSize: 15.5, fontWeight: FontWeight.w800)),
            subtitle: Text(sub, style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
            trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
            onTap: () => openPane(context, to),
          ),
        ),
      );
}
