import 'package:arabic_universe/core/ui_lang.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 첫 실행에서 기기 언어와 같은 말(한국어 폰에서 한국어)을 골라도 앱이 다시 그려져 홈으로 넘어가야 한다(공통 지적 12-08 19:10).
/// 앱 뿌리(embed.dart)는 UiLang.epoch 가 바뀔 때 다시 그린다 — 같은 언어를 골라도 값이 올라가는지 본다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('같은 언어를 골라도 다시 그리는 신호가 간다', () async {
    SharedPreferences.setMockInitialValues({});
    UiLang.code = 'ko';
    UiLang.chosen = false;
    final before = UiLang.epoch.value;
    await UiLang.set('ko');
    expect(UiLang.chosen, isTrue);
    expect(UiLang.epoch.value, greaterThan(before));
  });
}
