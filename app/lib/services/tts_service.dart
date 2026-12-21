import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../core/l10n.dart';
import '../core/platform.dart';

/// 화면 밖에서 띄우는 알림(embed.dart 의 MaterialApp 에 붙음 — 통합 앱이면 비어 있어 조용히 넘어간다).
final appMessenger = GlobalKey<ScaffoldMessengerState>();

/// flutter_tts 기반 — 시스템 de-DE voice 사용.
///
/// 화자별 음성: 기기에 남/여 de 보이스가 있으면 voice 전환,
/// 없으면 피치(남 0.72 / 여 1.12)로 구분한다.
class TtsService {
  TtsService._();
  static final TtsService instance = TtsService._();

  static const String locale = 'ar-EG';

  /// 실제로 쓰는 말 — ar-EG 목소리가 없으면 다른 아랍어 목소리(ar-SA 등)로 대신한다(외부 리뷰 12-13).
  String _lang = locale;
  bool? _hasAr;
  bool _warned = false;

  /// 아랍어 목소리를 고른다. 하나도 없으면 false.
  Future<bool> _checkAr() async {
    if (_hasAr != null) return _hasAr!;
    var ok = true;
    try {
      final r = await _tts.isLanguageAvailable(locale);
      if (r is bool && !r) ok = false;
    } catch (_) {}
    try {
      final v = await _tts.getVoices;
      if (v is List && v.isNotEmpty) {
        final ar = [for (final e in v) if (e is Map && (e['locale'] ?? '').toString().toLowerCase().startsWith('ar')) (e['locale'] ?? '').toString()];
        if (ar.isEmpty) {
          ok = false;
        } else if (!ok || !ar.any((l) => l.toLowerCase().replaceAll('_', '-') == 'ar-eg')) {
          _lang = ar.first.replaceAll('_', '-'); // 이집트 목소리가 없으면 있는 아랍어 목소리로
          ok = true;
        }
      }
    } catch (_) {}
    return _hasAr = ok;
  }

  void _warnNoVoice() {
    if (_warned) return;
    _warned = true;
    appMessenger.currentState?.showSnackBar(SnackBar(
      duration: const Duration(seconds: 8),
      content: Text(tr('이 기기에 아랍어 음성이 없어 소리가 나지 않아요. 휴대폰 설정 → 텍스트 음성 변환(TTS)에서 아랍어 음성을 내려받아 주세요.')),
    ));
  }

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  String? _speaking;

  Map<String, String>? _maleVoice;
  Map<String, String>? _femaleVoice;
  bool _voicesScanned = false;

  Future<void> _ensureInit() async {
    if (_initialized) return;
    if (isIOS) {
      // 무음 스위치가 켜져 있어도 재생되게, 다른 앱 소리는 잠시 줄이게
      await _tts.setSharedInstance(true);
      await _tts.setIosAudioCategory(
        IosTextToSpeechAudioCategory.playback,
        [
          IosTextToSpeechAudioCategoryOptions.duckOthers,
          IosTextToSpeechAudioCategoryOptions.defaultToSpeaker,
        ],
        IosTextToSpeechAudioMode.spokenAudio,
      );
    }
    await _tts.setLanguage(locale);
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
    _tts.setCompletionHandler(() => _speaking = null);
    _tts.setCancelHandler(() => _speaking = null);
    _tts.setErrorHandler((msg) => _speaking = null);
    _initialized = true;
  }

  /// de 보이스 중 이름에 male/female 힌트가 있는 것을 1회 스캔.
  Future<void> _scanVoices() async {
    if (_voicesScanned) return;
    _voicesScanned = true;
    try {
      final voices = await _tts.getVoices;
      if (voices is! List) return;
      for (final v in voices) {
        if (v is! Map) continue;
        final name = (v['name'] ?? '').toString();
        final vLocale = (v['locale'] ?? '').toString();
        if (!vLocale.toLowerCase().startsWith('ar')) continue; // 2026-11-22: 템플릿(de) 잔재 — 아랍어 남/여 음성을 찾게
        final lower = name.toLowerCase();
        final voice = {'name': name, 'locale': vLocale};
        // 안드로이드는 이름에 male/female 이 들어 있고, iOS 는 gender 필드로 준다.
        final gender = (v['gender'] ?? '').toString().toLowerCase();
        final isFemale = gender == 'female' || lower.contains('female');
        final isMale = gender == 'male' ||
            (lower.contains('male') && !lower.contains('female'));
        if (_maleVoice == null && isMale) _maleVoice = voice;
        if (_femaleVoice == null && isFemale) _femaleVoice = voice;
      }
    } catch (_) {
      // 보이스 목록 실패 시 피치 폴백만 사용
    }
  }

  bool isSpeaking(String text) => _speaking == text;

  Future<void> speak(String text) => _speakWith(text, null, 1.0);

  /// 화자 성별에 맞춰 읽기. gender: 'male' | 'female'
  /// rate: 말 속도(기본 0.45) — 회화 재생 패널의 속도 칩이 바꾼다.
  Future<void> speakAs(String text, {required String gender, double? rate}) async {
    await _scanVoices();
    final male = gender == 'male';
    final voice = male ? _maleVoice : _femaleVoice;
    final pitch = voice != null ? 1.0 : (male ? 0.72 : 1.12);
    await _speakWith(text, voice, pitch, rate: rate);
  }

  Future<void> _speakWith(
      String text, Map<String, String>? voice, double pitch, {double? rate}) async {
    await _ensureInit();
    await _tts.stop();
    if (!await _checkAr()) _warnNoVoice();
    if (voice != null) {
      await _tts.setVoice(voice);
    } else {
      await _tts.setLanguage(_lang);
    }
    await _tts.setPitch(pitch);
    await _tts.setSpeechRate(rate ?? 0.45);
    _speaking = text;
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
    _speaking = null;
  }
}
