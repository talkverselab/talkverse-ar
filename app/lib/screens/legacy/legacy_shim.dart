import 'package:flutter/material.dart';

import '../../services/tts_service.dart';

/// 옛 앱(2026-09 이전) 글자 화면을 그대로 되살리기 위한 받침 — 옛 색·글꼴·소리 호출을 지금 앱에 맞춘다.
class LegacyColors {
  static const Color background = Color(0xFFF6F9FC);
  static const Color brandAr = Color(0xFF0E7C66);
  static const Color dangerDark = Color(0xFFB3261E);
  static const Color textPrimary = Color(0xFF0A2540);
  static const Color textSecondary = Color(0xFF6B7C93);
}

class GoogleFonts {
  static TextStyle _s(double? fontSize, FontWeight? fontWeight, Color? color, double? height, double? letterSpacing, FontStyle? fontStyle, [String? family]) =>
      TextStyle(fontSize: fontSize, fontWeight: fontWeight, color: color, height: height, letterSpacing: letterSpacing, fontStyle: fontStyle, fontFamily: family);
  static TextStyle notoSans({double? fontSize, FontWeight? fontWeight, Color? color, double? height, double? letterSpacing, FontStyle? fontStyle}) =>
      _s(fontSize, fontWeight, color, height, letterSpacing, fontStyle);
  static TextStyle notoSansArabic({double? fontSize, FontWeight? fontWeight, Color? color, double? height, double? letterSpacing, FontStyle? fontStyle}) =>
      _s(fontSize, fontWeight, color, height, letterSpacing, fontStyle);
  static TextStyle robotoMono({double? fontSize, FontWeight? fontWeight, Color? color, double? height, double? letterSpacing, FontStyle? fontStyle}) =>
      _s(fontSize, fontWeight, color, height, letterSpacing, fontStyle, 'monospace');
}

void legacySpeak(String text) => TtsService.instance.speak(text);
