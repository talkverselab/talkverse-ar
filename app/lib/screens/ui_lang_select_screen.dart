import 'package:flutter/material.dart' hide Text;

import '../core/tr_text.dart';

/// 화면 언어 고르기 — 앱을 처음 열 때 한 번, 그 뒤에는 프로필 설정에서(사용자 지시 2026-12-03).
/// [onDone] 이 있으면 고른 뒤 그것을 부르고(첫 실행), 없으면 고르는 즉시 앱 전체가 새 언어로 다시 뜬다.
class UiLangSelectScreen extends StatefulWidget {
  final VoidCallback? onDone;
  const UiLangSelectScreen({super.key, this.onDone});

  @override
  State<UiLangSelectScreen> createState() => _UiLangSelectScreenState();
}

class _UiLangSelectScreenState extends State<UiLangSelectScreen> {
  late String _pick = UiLang.chosen ? UiLang.code : UiLang.guess();
  bool _busy = false;

  Future<void> _confirm() async {
    setState(() => _busy = true);
    final first = widget.onDone != null;
    if (!first) Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
    await UiLang.set(_pick); // 앱 뿌리(embed.dart)가 듣고 처음부터 다시 그린다
    if (first) widget.onDone!();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
            appBar: widget.onDone == null ? AppBar(title: const Text('화면 언어')) : null,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // 첫 줄은 기기 언어로 짐작한 말, 둘째 줄은 영어(짐작이 틀렸을 때를 위해)
            Text('언어를 골라 주세요', style: TextStyle(color: cs.onSurface, fontSize: 22, fontWeight: FontWeight.w900)),
            if (UiLang.code != 'en') ...[
              const SizedBox(height: 4),
              const Text('Choose your language', style: TextStyle(color: Colors.black54, fontSize: 15)),
            ],
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                children: [
                  for (final (code, name, _) in UiLang.langs)
                    Card(
                      elevation: 0,
                      color: code == _pick ? cs.primary.withValues(alpha: 0.08) : cs.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: code == _pick ? cs.primary : Colors.black12, width: code == _pick ? 2 : 1),
                      ),
                      child: ListTile(
                        title: Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                        trailing: code == _pick ? Icon(Icons.check_circle_rounded, color: cs.primary) : null,
                        onTap: () => setState(() => _pick = code),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _busy ? null : _confirm,
                  child: Text(_busy ? '…' : 'OK · ${UiLang.nameOf(_pick)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
