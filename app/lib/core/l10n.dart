import 'ui_lang.dart';

export 'ui_lang.dart';

/// 화면 문구 — 고른 화면 언어([UiLang], 22개)로 옮긴다. 번역 묶음에 없으면 한국어 그대로.
/// 옛 사전(l10n_dict.dart: 영어·일본어·중국어)은 2026-12-03 번역 묶음 `assets/data/i18n/<코드>.json` 으로 옮겼다.
String tr(String ko) => UiLang.tr(ko);

/// 보간 문구 — 틀의 `{0}`, `{1}`… 자리에 값을 채운다.
/// 예) trf('{0}단계 · 문장당 {1}초', [stage, sec])
String trf(String template, List<Object?> args) {
  var s = UiLang.exact(template) ?? template;
  for (var i = 0; i < args.length; i++) {
    s = s.replaceAll('{$i}', '${args[i]}');
  }
  return s;
}
