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
    final v = args[i];
    s = s.replaceAll('{$i}', v is String ? UiLang.tr(v) : '$v'); // 끼우는 제목·뜻도 옮긴다(이미 옮긴 글은 한글이 없어 그대로)
  }
  return UiLang.code == 'en' ? enSingular(s) : s;
}

/// 영어 「1 episodes」「1 days」 → 단수(uk 12-10 영어 화면 확인). 숫자 1 바로 뒤 복수 낱말만.
String enSingular(String s) => s.replaceAllMapped(
    RegExp(r'(?<![\d.,/])\b1 (episode|day|session|sentence|lesson|turn|item|stage|step|word|card|letter|example|pattern|chapter|minute|second|time|question|pass)(e?s)\b'),
    (m) => '1 ${m[1]}');
