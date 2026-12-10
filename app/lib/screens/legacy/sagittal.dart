import 'package:flutter/material.dart' hide Text;
import '../../core/tr_text.dart';
import '../../core/embed_env.dart';

import 'legacy_shim.dart';

/// 소리 나는 곳 — IPA 기호별 입 단면 그림(위키미디어 공용 CC0, Richard Wright · Dan McCloy).
/// 베트남어용으로 모아 둔 공용 그림 묶음(grammar-anim/phon sagittal_cc0)에서 가져왔다(사용자 2026-12-02).
/// 그림이 없는 소리는 가장 가까운 그림에 차이를 한 줄로 적는다.
class SagittalInfo {
  final String file;
  final String place;
  final String? note;
  const SagittalInfo(this.file, this.place, [this.note]);
}

const _map = <String, SagittalInfo>{
  'k': SagittalInfo('k', '혀뿌리 쪽이 여린입천장에 닿음'),
  'ɡ': SagittalInfo('g', '혀뿌리 쪽이 여린입천장에 닿음(목청 울림)'),
  'g': SagittalInfo('g', '혀뿌리 쪽이 여린입천장에 닿음(목청 울림)'),
  'ŋ': SagittalInfo('ng', '여린입천장을 막고 코로 냄'),
  's': SagittalInfo('s', '혀끝을 윗잇몸에 가까이 대고 바람을 냄'),
  'z': SagittalInfo('z', '혀끝을 윗잇몸에 가까이(목청 울림)'),
  'ɲ': SagittalInfo('ny', '혓바닥이 센입천장에 닿고 코로 냄'),
  't': SagittalInfo('t', '혀끝이 윗잇몸에 닿음'),
  'd': SagittalInfo('d', '혀끝이 윗잇몸에 닿음(목청 울림)'),
  'n': SagittalInfo('n', '혀끝이 윗잇몸에 닿고 코로 냄'),
  'p': SagittalInfo('p', '두 입술을 닫음'),
  'b': SagittalInfo('b', '두 입술을 닫음(목청 울림)'),
  'm': SagittalInfo('m', '두 입술을 닫고 코로 냄'),
  'θ': SagittalInfo('th', '혀끝을 윗니에 댐'),
  'a': SagittalInfo('a', '입을 크게 열고 혀를 낮춤'),
  'i': SagittalInfo('i', '혓바닥을 센입천장 가까이 올림'),
  'u': SagittalInfo('u', '입술을 둥글게, 혀 뒤쪽을 올림'),
  'j': SagittalInfo('i', '혓바닥을 센입천장 가까이 올림', '그림은 모음 「이」 — 「야·여」의 첫머리는 이 자리에서 짧게 스쳐 지나갑니다.'),
  'w': SagittalInfo('u', '입술을 둥글게, 혀 뒤쪽을 올림', '그림은 모음 「우」 — 「와·워」의 첫머리는 이 자리에서 짧게 스쳐 지나갑니다.'),
  'l': SagittalInfo('d', '혀끝이 윗잇몸에 닿음', '그림은 「ㄷ」 자리 — ㄹ 소리는 같은 자리에 혀끝을 대고 공기를 혀 옆으로 흘립니다.'),
  'h': SagittalInfo('neutral', '목청(성문)', '입안은 쉬는 모양 그대로 — 소리는 목청에서 바람이 스치며 납니다.'),
  'ʔ': SagittalInfo('neutral', '목청(성문)', '입안은 쉬는 모양 그대로 — 목청을 잠깐 닫았다 엽니다.'),
};

/// '/kʰ/', '/s/ or /sʰ/' 같은 표기에서 첫 소리의 바탕 기호를 뽑아 그림을 고른다.
SagittalInfo? sagittalFor(String ipa) {
  final m = RegExp(r'/([^/]+)/').firstMatch(ipa);
  final s = (m?.group(1) ?? ipa).trim();
  if (s.isEmpty) return null;
  return _map[String.fromCharCode(s.runes.first)];
}

class SagittalCard extends StatelessWidget {
  final String ipa;
  final Color accent;
  const SagittalCard({super.key, required this.ipa, required this.accent});

  @override
  Widget build(BuildContext context) {
    final info = sagittalFor(ipa);
    if (info == null) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.25), width: 1.2),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // 그림 파일은 머리 전체 단면에서 입·목 부분만 잘라 둔 것(왼쪽 = 목, 오른쪽 = 입술).
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(assetPath('assets/alphabet/sagittal/${info.file}.png'), width: 140, height: 140, fit: BoxFit.cover),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.place_outlined, size: 16, color: accent),
              const SizedBox(width: 6),
              Flexible(child: Text('소리 나는 곳', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: accent))),
            ]),
            const SizedBox(height: 6),
            Text(ipa, style: const TextStyle(fontSize: 15, fontFamily: 'monospace', color: LegacyColors.textPrimary)),
            const SizedBox(height: 6),
            Text(info.place, style: const TextStyle(fontSize: 13.5, height: 1.45, color: LegacyColors.textPrimary)),
            if (info.note != null) ...[
              const SizedBox(height: 6),
              Text(info.note!, style: const TextStyle(fontSize: 11.5, height: 1.4, color: LegacyColors.textSecondary)),
            ],
          ]),
        ),
      ]),
    );
  }
}
