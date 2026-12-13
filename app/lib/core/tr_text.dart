import 'package:flutter/material.dart' as m;

import 'ui_lang.dart';

export 'ui_lang.dart';

/// 화면 언어를 따라가는 Text — material 의 Text 를 가리고 쓴다(`hide Text`).
/// 한국어 문장은 [UiLang.tr] 로 옮기고, 그 밖의 글자(아랍어 등)는 그대로 둔다.
class Text extends m.StatelessWidget {
  const Text(
    String this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  }) : textSpan = null;

  const Text.rich(
    m.InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  }) : data = null;

  final String? data;
  final m.InlineSpan? textSpan;
  final m.TextStyle? style;
  final m.StrutStyle? strutStyle;
  final m.TextAlign? textAlign;
  final m.TextDirection? textDirection;
  final m.Locale? locale;
  final bool? softWrap;
  final m.TextOverflow? overflow;
  final m.TextScaler? textScaler;
  final int? maxLines;
  final String? semanticsLabel;
  final m.TextWidthBasis? textWidthBasis;
  final m.TextHeightBehavior? textHeightBehavior;
  final m.Color? selectionColor;

  static m.InlineSpan _span(m.InlineSpan s) {
    if (s is! m.TextSpan) return s;
    final t = s.text, c = s.children;
    if ((t == null || UiLang.show(t) == t) && c == null) return s;
    return m.TextSpan(
      text: t == null ? null : UiLang.show(t),
      children: c?.map(_span).toList(),
      style: s.style,
      recognizer: s.recognizer,
      mouseCursor: s.mouseCursor,
      onEnter: s.onEnter,
      onExit: s.onExit,
      semanticsLabel: s.semanticsLabel,
      locale: s.locale,
      spellOut: s.spellOut,
    );
  }

  @override
  m.Widget build(m.BuildContext context) {
    final d = data;
    if (d != null) {
      final out = UiLang.show(d);
      // 아랍 글자로 시작하는 글은 방향을 지정하지 않았으면 오른쪽→왼쪽(마침표·숫자가 제자리에 — 외부 리뷰 12-13)
      final rtl = textDirection == null && startsRtl(out);
      return m.Text(out,
          style: rtl && (style?.height ?? 2) < 1.5 ? style!.copyWith(height: 1.5) : style, strutStyle: strutStyle, textAlign: textAlign ?? (rtl ? m.TextAlign.right : null), textDirection: rtl ? m.TextDirection.rtl : textDirection, locale: locale ?? (rtl ? const m.Locale('ar', 'EG') : null), softWrap: softWrap,
          overflow: overflow, textScaler: textScaler, maxLines: maxLines, semanticsLabel: semanticsLabel, textWidthBasis: textWidthBasis,
          textHeightBehavior: textHeightBehavior, selectionColor: selectionColor);
    }
    return m.Text.rich(UiLang.code == 'ko' ? textSpan! : _span(textSpan!),
        style: style, strutStyle: strutStyle, textAlign: textAlign, textDirection: textDirection, locale: locale, softWrap: softWrap,
        overflow: overflow, textScaler: textScaler, maxLines: maxLines, semanticsLabel: semanticsLabel, textWidthBasis: textWidthBasis,
        textHeightBehavior: textHeightBehavior, selectionColor: selectionColor);
  }
}

/// 첫 「방향이 있는 글자」가 아랍 글자인가(숫자·부호·공백은 건너뜀).
bool startsRtl(String s) {
  for (final r in s.runes) {
    if ((r >= 0x0600 && r <= 0x06FF) || (r >= 0x0750 && r <= 0x077F) || (r >= 0xFB50 && r <= 0xFDFF) || (r >= 0xFE70 && r <= 0xFEFF)) return true;
    if ((r >= 0x41 && r <= 0x5A) || (r >= 0x61 && r <= 0x7A) || r >= 0x00C0 && r < 0x0600 || r >= 0x0900) return false;
  }
  return false;
}
