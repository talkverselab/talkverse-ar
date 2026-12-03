import 'package:arabic_universe/core/l10n.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => UiLang.debugSet('ko', const {}));

  test('한국어일 때는 그대로', () {
    expect(UiLang.tr('저장'), '저장');
    expect(trf('{0}회', [3]), '3회');
  });
  test('한글이 없으면 그대로', () {
    UiLang.debugSet('en', const {'저장': 'Save'});
    expect('مرحبا'.tr, 'مرحبا');
  });
  test('번역 묶음에 있으면 옮기고 없으면 한국어', () {
    UiLang.debugSet('en', const {'저장': 'Save', '{0}회': 'Round {0}'});
    expect(tr('저장'), 'Save');
    expect(tr('없는 문장'), '없는 문장');
    expect(trf('{0}회', [3]), 'Round 3');
  });
  test('목록은 22개이고 아랍어는 없다', () {
    expect(UiLang.langs.length, 22);
    expect(UiLang.langs.any((l) => l.$1 == 'ar'), false);
    expect(UiLang.langs.any((l) => l.$1 == 'vi'), true);
  });
}
