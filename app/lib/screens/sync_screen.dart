import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/content_sync.dart';
import '../widgets/spanish_decor.dart';

/// 시작 화면 — 그림(장면 컷·단어 그림) 내려받기. 용량을 먼저 보이고 「받기」를 눌렀을 때만 받는다(외부 리뷰 12-13 — 모바일 데이터 보호).
/// 「나중에」·「멈추기」 = 정말 멈추고 앱을 연다(그림은 화면에서 필요할 때 하나씩 받음). 다음 실행 때 다시 묻는다.
class SyncScreen extends StatefulWidget {
  final Widget next;
  const SyncScreen({super.key, required this.next});

  /// 이번 실행에서 이 화면을 지났는가 — 화면 언어를 골라 앱이 다시 그려져도 내려받기 화면으로 돌아가지 않게.
  static bool passed = false;

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  bool _left = false;
  bool _started = false;

  void _start() {
    setState(() => _started = true);
    ContentSync.instance.download().then((_) {
      if (mounted && !_left) _go();
    });
  }

  void _go() {
    if (_started) ContentSync.instance.cancel(); // 뒤에서 계속 받지 않는다
    _left = true;
    SyncScreen.passed = true;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, _, _) => widget.next,
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      transitionDuration: const Duration(milliseconds: 350),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final (n, mb) = ContentSync.instance.estimate;
    return Scaffold(
      backgroundColor: AppColors.washi,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: ValueListenableBuilder<SyncProgress>(
                valueListenable: ContentSync.instance.progress,
                builder: (context, p, _) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Center(child: GradText(tr('아랍어유니버스'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900))),
                  const SizedBox(height: 28),
                  Text(tr('그림 준비 중'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                  const SizedBox(height: 8),
                  Text(tr('처음 한 번만 그림을 내려받습니다. 다음부터는 바로 열립니다.'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.sumiLight, height: 1.5)),
                  if (!_started) ...[
                    const SizedBox(height: 18),
                    Text(trf('그림 {0}장 · 약 {1}MB', [n, mb]), textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                    const SizedBox(height: 6),
                    Text(tr('모바일 데이터라면 Wi-Fi 에서 받기를 권해요.'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, color: AppColors.sumiLight)),
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: _start,
                      style: FilledButton.styleFrom(backgroundColor: AppColors.beni, minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                      child: Text(tr('받기'), style: const TextStyle(fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: _go,
                      style: OutlinedButton.styleFrom(foregroundColor: AppColors.sumi, side: const BorderSide(color: AppColors.line), shape: const StadiumBorder()),
                      child: Text(tr('나중에 — 그림은 볼 때 받기'), style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ] else ...[
                  const SizedBox(height: 22),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(value: p.total == 0 ? null : p.ratio, minHeight: 10, backgroundColor: AppColors.washiDeep, color: AppColors.beni),
                  ),
                  const SizedBox(height: 10),
                  Text('${p.done} / ${p.total}   ·   ${trf('그림 {0}장 · 약 {1}MB', [n, mb])}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  const SizedBox(height: 28),
                  OutlinedButton(
                    onPressed: _go,
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.sumi, side: const BorderSide(color: AppColors.line), shape: const StadiumBorder()),
                    child: Text(tr('멈추고 앱 열기'), style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  ],
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
