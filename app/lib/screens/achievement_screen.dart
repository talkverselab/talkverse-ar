import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/achievements.dart';

const _gold = Color(0xFFF5B800);

/// 기록이 바뀌면 다시 읽어 그리는 틀 — 베트남어앱 `achievement_screen.dart` 를 옮김(2026-12-03).
class AchBuilder extends StatelessWidget {
  final Widget Function(BuildContext, AchSnapshot?) builder;
  const AchBuilder({super.key, required this.builder});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Achieve.signals,
    builder: (context, _) {
      final f = Achieve.cached();
      return FutureBuilder<AchSnapshot>(key: ObjectKey(f), future: f, builder: (context, s) => builder(context, s.data));
    },
  );
}

/// 배우기 맨 위의 요약 띠 — 전체 달성률 · 배지 수 · 연속 일수. 누르면 달성률 탭으로.
class AchSummaryCard extends StatelessWidget {
  final VoidCallback? onTap;
  const AchSummaryCard({super.key, this.onTap});
  @override
  Widget build(BuildContext context) => AchBuilder(
    builder: (context, s) {
      if (s == null) return const SizedBox(height: 70);
      final got = [
        for (final b in s.badges)
          if (b.earned) b.emoji,
      ].take(12).join(' ');
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          key: const ValueKey('ach-summary'),
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.washi,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.line),
              boxShadow: kCardShadow,
            ),
            child: Row(
              children: [
                _Ring(rate: s.overall / 100, size: 46, stroke: 4.5, text: '${s.overall}%', fontSize: 12.5),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trf('배지 {0} / {1}', [s.earned, s.badges.length]) + (s.streak > 1 ? ' · ${trf('🔥 {0}일 연속', [s.streak])}' : ''),
                        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.sumi),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        got.isEmpty ? tr('첫 배지를 받아 보세요') : got,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _Ring extends StatelessWidget {
  final double rate, size, stroke, fontSize;
  final String text;
  const _Ring({required this.rate, required this.size, required this.stroke, required this.text, required this.fontSize});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(value: rate, strokeWidth: stroke, backgroundColor: AppColors.line, color: AppColors.beni),
        ),
        Text(
          text,
          style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w900, color: AppColors.sumi),
        ),
      ],
    ),
  );
}

/// 달성률 본문 — 전체 요약 · 갈래별 막대 · 배지 20개. 「진행」 탭(ProgressScreen)이 맨 위에 둔다.
class AchievementPane extends StatelessWidget {
  const AchievementPane({super.key});

  @override
  Widget build(BuildContext context) => AchBuilder(
    builder: (context, s) {
      if (s == null) {
        return const Padding(
          padding: EdgeInsets.all(40),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      return Column(
        key: const ValueKey('ach-pane'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.washi,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.line),
              boxShadow: kCardShadow,
            ),
            child: Row(
              children: [
                _Ring(rate: s.overall / 100, size: 84, stroke: 8, text: '${s.overall}%', fontSize: 21),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('전체 달성률'),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.muted),
                      ),
                      const SizedBox(height: 6),
                      _stat('🏅', tr('배지'), '${s.earned} / ${s.badges.length}'),
                      _stat('🔥', tr('연속'), _days(s.streak)),
                      _stat('📅', tr('공부한 날'), _days(s.studyDays)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _head(tr('갈래별 달성률')),
          for (final a in s.areas) _bar(a),
          const SizedBox(height: 18),
          _head(trf('배지 {0} / {1}', [s.earned, s.badges.length])),
          LayoutBuilder(
            builder: (context, c) => GridView.count(
              crossAxisCount: c.maxWidth > 560 ? 5 : 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 0.82,
              children: [for (final b in s.badges) _badge(context, b)],
            ),
          ),
        ],
      );
    },
  );

  Widget _head(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      t,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.muted),
    ),
  );

  Widget _stat(String e, String k, String v) => Padding(
    padding: const EdgeInsets.only(bottom: 3),
    child: Row(
      children: [
        Text(e, style: const TextStyle(fontSize: 14)),
        const SizedBox(width: 6),
        Text(k, style: const TextStyle(fontSize: 13, color: AppColors.sumiLight)),
        const Spacer(),
        Text(
          v,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.sumi),
        ),
      ],
    ),
  );

  Widget _bar(AchArea a) => Container(
    key: ValueKey('ach-area-${a.key}'),
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
    decoration: BoxDecoration(
      color: AppColors.washi,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.line),
    ),
    child: Column(
      children: [
        Row(
          children: [
            Text(a.emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                a.label,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.sumi),
              ),
            ),
            Text(a.count, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            const SizedBox(width: 8),
            SizedBox(
              width: 44,
              child: Text(
                a.complete ? '🏅' : '${a.pct}%',
                textAlign: TextAlign.right,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: a.done == 0 ? AppColors.muted : AppColors.beniDeep),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(value: a.rate, minHeight: 7, backgroundColor: AppColors.line, color: a.complete ? _gold : AppColors.beni),
        ),
      ],
    ),
  );

  Widget _badge(BuildContext context, AchBadge b) => InkWell(
    key: ValueKey('ach-badge-${b.id}'),
    borderRadius: BorderRadius.circular(12),
    onTap: () => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(duration: const Duration(seconds: 2), content: Text('${b.emoji} ${tr(b.title)} — ${tr(b.how)}${b.earned ? ' (${tr('받음')})' : ''}')),
      ),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: b.earned ? const Color(0xFFFFF6D6) : AppColors.washiDeep,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: b.earned ? _gold : AppColors.line),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Opacity(
            opacity: b.earned ? 1 : 0.25,
            child: Text(b.emoji, style: const TextStyle(fontSize: 26)),
          ),
          const SizedBox(height: 4),
          Text(
            tr(b.title),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10.5, height: 1.2, fontWeight: FontWeight.w700, color: b.earned ? AppColors.sumi : AppColors.muted),
          ),
        ],
      ),
    ),
  );
}

/// 날 수 — 하루는 따로(영어 1 day)
String _days(int n) => n == 1 ? tr('1일') : trf('{0}일', [n]);
