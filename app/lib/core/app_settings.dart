import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'platform.dart';

/// 이 앱의 시스템 설정 화면 열기(마이크 권한을 거절한 뒤 — 외부 리뷰 12-13).
Future<void> openAppSettings() async {
  try {
    if (isIOS) {
      await launchUrl(Uri.parse('app-settings:'));
    } else if (isAndroid) {
      await const MethodChannel('talkverse/settings').invokeMethod('open');
    }
  } catch (_) {}
}
