import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../services/curriculum_service.dart';
import '../services/usage.dart';
import '../core/l10n.dart';
import '../core/platform.dart';
import '../core/embed_env.dart' show embedded;
import '../data/account.dart';
import '../data/purchase.dart';
import '../core/theme.dart';
import '../widgets/legal_links.dart';
import 'custom_script_screen.dart' show kCustomScriptLive;
import 'login_screen.dart';
import 'grammar_lesson_screen.dart' show GrammarLesson;
import 'sense_course_screen.dart' show SenseCourse;

const _line = Color(0xFFD5DBE3);

/// 이용권 시트 — 상품 고르기 + 인앱 결제(가격표 ~/talkverse/PRICING.md, 2026-11-09 확정; 일본어앱 paywall 구조).
/// 스토어 규정: 가격·기간·자동 갱신·해지 방법을 구매 버튼 가까이, 평생은 「서비스 운영 기간 동안」, 구매 복원, 미리 선택된 상품 없음,
/// 약관·개인정보처리방침 링크. 앱 안에서 사이트 가격을 안내·유도하지 않는다.
/// 2026-11-23 PAYWALL_SPEC §3: 가격은 스토어 값만(코드 원화·할인 표시 없음), 혜택 줄 = 유료 범위, 상품을 못 받으면 「잠시 뒤 다시 시도」+닫기.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  static Future<void> show(BuildContext context) {
    Purchase.status.value = null;
    if (Purchase.load.value != 'loading' && Purchase.load.value != 'ok') Purchase.reloadProducts(); // 창을 열 때마다 다시 받아 본다
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.cal,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => const PaywallScreen(),
    );
  }

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  String? _sel; // 미리 고르지 않는다
  int? _sense; // 언어감각 급 수(S1~S…)
  int? _grammar; // 지금 열 수 있는 문법 단계 수 — 무료 한도보다 많을 때만 혜택 줄에 적는다

  @override
  void initState() {
    super.initState();
    GrammarLesson.loadAll()
        .then((l) {
          if (mounted) setState(() => _grammar = l.length);
        })
        .catchError((_) {});
    SenseCourse.load()
        .then((d) {
          if (mounted) setState(() => _sense = (d['levels'] as List).length);
        })
        .catchError((_) {});
  }

  /// 무료로 남는 범위 한 줄
  String _freeLine() {
    final plan = CurriculumService.instance.plan;
    final fs = plan?.freeSteps ?? 2;
    final head = tr('무료 범위');
    final senseName = tr('언어감각 익히기');
    return '$head: ' +
        [
          tr('커리큘럼 1단계'),
          tr('회화 1단계까지'),
          (_grammar ?? 0) > fs ? trf('문법 {0}단계까지', [fs]) : tr('문법 전부'),
          '$senseName S1~S${plan?.freeSenseLevels ?? 5}',
        ].join(' · ');
  }

  String _title(Plan p) => switch ((p.bundle, p.months)) {
    (false, 1) => tr('1개월'),
    (false, 3) => tr('3개월'),
    (false, 12) => tr('1년'),
    (false, _) => tr('평생 이용권(서비스 운영 기간 동안)'),
    (true, 12) => tr('종합 패키지 1년 — 모든 언어'),
    (true, _) => tr('종합 패키지 평생 — 모든 언어(서비스 운영 기간 동안)'),
  };

  /// 결제 안내 — 번역 추출기가 찾도록 문자열 끼워 넣기 밖에 둔다
  String _payNote() {
    final ios = tr('결제는 App Store 에서 처리됩니다. 표시 가격은 스토어 가격을 따르며 세금이 포함될 수 있습니다. 숨은 요금은 없습니다.');
    final play = tr('결제는 Google Play 에서 처리됩니다. 표시 가격은 스토어 가격을 따르며 세금이 포함될 수 있습니다. 숨은 요금은 없습니다.');
    return isIOS ? ios : play;
  }

  /// 해지 안내 — 아이폰·아이패드 모두 「설정」, 구독 목록에 보이는 이름(단독 앱 = 앱 이름, 통합 앱 = Talkverse). 외부 리뷰 12-13.
  String _cancelNote() {
    final name = embedded ? 'Talkverse' : tr('아랍어유니버스');
    return isIOS ? trf('구독 해지: 설정 → 내 이름(Apple ID) → 구독 → {0} → 구독 취소', [name]) : trf('구독 해지: Google Play → 프로필 → 결제 및 정기 결제 → 정기 결제 → {0} → 해지', [name]);
  }

  /// 구매 단추 글 — 번역 추출기가 찾도록 문자열 끼워 넣기 밖에 둔다
  String _buyLabel(String price) => trf('구매 · {0}', [price]);

  /// 가르치는 말 — 표준 아랍어가 아니라 이집트 구어(외부 리뷰 12-13)
  String _dialectLine() => tr('배우는 말: 이집트 아랍어(카이로 말) — 표준 아랍어(푸스하)가 아니에요');

  Iterable<Plan> _shown(bool bundle) => Purchase.plans.where((x) => x.bundle == bundle && Purchase.price(x.id) != null);

  String _terms(Plan p) => p.lifetime
      ? tr('한 번 결제 · 자동 갱신 없음')
      : trf('{0}마다 자동 갱신 · 언제든 해지', [
          p.months == 12 ? tr('1년') : trf('{0}개월', [p.months]),
        ]);

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String?>(
    valueListenable: Purchase.status,
    builder: (c, st, _) {
      if (st == 'done' || st == 'restored') {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (Navigator.canPop(c)) Navigator.pop(c);
        });
      }
      final busy = st == 'pending';
      return ValueListenableBuilder(
        valueListenable: Purchase.load,
        builder: (c, ld, _) {
          final sel = _sel == null ? null : Purchase.plan(_sel!);
          final selPrice = sel == null ? null : Purchase.price(sel.id);
          return SafeArea(
            top: false,
            child: Stack(
              children: [
                SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + bottomInset(context)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Talkverse',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.rojo),
                      ),
                      Text(
                        tr('이용권 선택'),
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.tinta),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _dialectLine(),
                        style: const TextStyle(fontSize: 12.5, color: AppColors.tintaLight, fontWeight: FontWeight.w700, height: 1.35),
                      ),
                      const SizedBox(height: 10),
                      _row(Icons.check_circle, tr('토크버스 커리큘럼 2단계부터 전부')),
                      _row(Icons.check_circle, tr('회화 2단계 이상 편 전부')),
                      if ((_grammar ?? 0) > (CurriculumService.instance.plan?.freeSteps ?? 2)) _row(Icons.check_circle, trf('문법 {0}단계부터', [(CurriculumService.instance.plan?.freeSteps ?? 2) + 1])),
                      if (_sense == null || _sense! > (CurriculumService.instance.plan?.freeSenseLevels ?? 5))
                        _row(Icons.check_circle, '${tr('언어감각 익히기')} S${(CurriculumService.instance.plan?.freeSenseLevels ?? 5) + 1}~${_sense == null ? '' : 'S$_sense'}'),
                      if (kCustomScriptLive) _row(Icons.check_circle, tr('맞춤 회화 만들기')),
                      _row(Icons.check_circle, tr('로그인하면 다른 기기에서도 그대로')),
                      const SizedBox(height: 6),
                      Text(
                        _freeLine(),
                        style: const TextStyle(fontSize: 12, color: AppColors.tintaLight, height: 1.4, fontWeight: FontWeight.w600),
                      ),
                      if (ld != 'ok' || (_shown(false).isEmpty && _shown(true).isEmpty)) ...[
                        const SizedBox(height: 14),
                        if (ld == 'loading' || ld == 'ok')
                          const Center(
                            child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()),
                          )
                        else ...[
                          Text(
                            tr('스토어에 연결하지 못했어요. 잠시 뒤 다시 시도해 주세요.'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.tinta),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(onPressed: () => Navigator.pop(context), child: Text(tr('닫기'))),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: FilledButton(onPressed: Purchase.reloadProducts, child: Text(tr('다시 시도'))),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 10),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            shape: const StadiumBorder(),
                            side: const BorderSide(color: _line),
                            minimumSize: const Size.fromHeight(44),
                          ),
                          onPressed: busy ? null : () => Purchase.restore(),
                          child: Text(
                            tr('이전 구매 복원'),
                            style: const TextStyle(color: AppColors.tinta, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // 상품을 못 불러와도 기간·자동 갱신·해지 경로·결제 안내는 보인다(스토어 규정)
                        for (final p in Purchase.plans.where((x) => !x.bundle))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: Text(
                              '${_title(p)} — ${_terms(p)}',
                              style: const TextStyle(fontSize: 12.5, color: AppColors.tinta, height: 1.4, fontWeight: FontWeight.w600),
                            ),
                          ),
                        const SizedBox(height: 6),
                        Text(_cancelNote(), style: const TextStyle(fontSize: 11.5, color: AppColors.tintaLight, height: 1.4)),
                        const SizedBox(height: 6),
                        Text('${_payNote()} ${Usage.storeRefundLine}', style: const TextStyle(fontSize: 11, color: AppColors.tintaLight, height: 1.4)),
                        const LegalLinks(),
                      ] else ...[
                        const SizedBox(height: 10),
                        Text(
                          'Talkverse',
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.tintaLight),
                        ),
                        const SizedBox(height: 6),
                        for (final p in _shown(false)) _planTile(p, busy),
                        // 상품이 없는 묶음은 제목도 그리지 않는다
                        if (_shown(true).isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            tr('종합 패키지 — Talkverse 모든 언어 앱'),
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.tintaLight),
                          ),
                          const SizedBox(height: 6),
                          for (final p in _shown(true)) _planTile(p, busy),
                        ],
                        const SizedBox(height: 10),
                        if (st == 'error')
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              tr('결제를 마치지 못했습니다. 다시 시도해 주세요.'),
                              style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w700),
                            ),
                          ),
                        if (st == 'nothing')
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              tr('복원할 구매가 없습니다.'),
                              style: const TextStyle(color: AppColors.tintaLight, fontWeight: FontWeight.w700),
                            ),
                          ),
                        if (sel != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              sel.lifetime
                                  ? trf('{0} · {1} · 한 번 결제, 자동 갱신 없음', [_title(sel), selPrice ?? '—'])
                                  : trf('{0} · {1} · 기간이 끝나면 같은 가격으로 자동 갱신됩니다. 갱신 24시간 전까지 해지하면 다음 결제가 되지 않습니다.', [_title(sel), selPrice ?? '—']),
                              style: const TextStyle(fontSize: 12, color: AppColors.tinta, height: 1.45, fontWeight: FontWeight.w600),
                            ),
                          ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.rojo,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(54),
                            textStyle: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900),
                            shape: const StadiumBorder(),
                          ),
                          onPressed: busy || sel == null || selPrice == null ? null : () => Purchase.buy(sel.id),
                          child: busy
                              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                              : Text(
                                  sel == null
                                      ? tr('이용권을 골라 주세요')
                                      : selPrice == null
                                      ? tr('스토어에 연결하는 중…')
                                      : _buyLabel(selPrice),
                                ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _cancelNote(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 11.5, color: AppColors.tintaLight, height: 1.4),
                        ),
                        const SizedBox(height: 6),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            shape: const StadiumBorder(),
                            side: const BorderSide(color: _line),
                            minimumSize: const Size.fromHeight(44),
                          ),
                          onPressed: busy ? null : () => Purchase.restore(),
                          child: Text(
                            tr('이전 구매 복원'),
                            style: const TextStyle(color: AppColors.tinta, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 6),
                        ValueListenableBuilder(
                          valueListenable: Account.user,
                          builder: (c, u, _) => u == null
                              ? TextButton(
                                  onPressed: () => LoginScreen.open(context),
                                  child: Text(tr('로그인하면 다른 기기에서도 이용권이 열립니다 (선택)'), style: const TextStyle(fontSize: 12.5, color: AppColors.rojo)),
                                )
                              : Text(
                                  tr('로그인됨 — 구매는 Talkverse 계정에 기록되어 다른 기기에서도 열립니다.'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 12.5, color: AppColors.tintaLight),
                                ),
                        ),
                        Text(
                          '${_payNote()} ${Usage.storeRefundLine}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 11, color: AppColors.tintaLight, height: 1.4),
                        ),
                        const LegalLinks(),
                      ],
                    ],
                  ),
                ),
                // 닫기 단추 — 끌어내리지 않아도 닫히게(외부 리뷰 12-13)
                Positioned(
                  top: -6,
                  right: 6,
                  child: IconButton(
                    tooltip: tr('닫기'),
                    icon: const Icon(Icons.close, color: AppColors.tinta),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );

  Widget _planTile(Plan p, bool busy) {
    final on = _sel == p.id;
    final price = Purchase.price(p.id) ?? '—';
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Semantics(
        selected: on,
        button: true,
        label: '${_title(p)} $price ${_terms(p)}',
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: busy ? null : () => setState(() => _sel = p.id),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: on ? AppColors.rojo.withValues(alpha: 0.08) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: on ? AppColors.rojo : _line, width: on ? 2 : 1),
            ),
            child: Row(
              children: [
                Icon(on ? Icons.radio_button_checked : Icons.radio_button_off, size: 20, color: on ? AppColors.rojo : AppColors.tintaLight),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _title(p),
                        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.tinta),
                      ),
                      Text(_terms(p), style: const TextStyle(fontSize: 11.5, color: AppColors.tintaLight)),
                    ],
                  ),
                ),
                Text(
                  price,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.tinta),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.rojo),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13.5, height: 1.35, color: AppColors.tinta, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}
