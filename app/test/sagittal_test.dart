import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:arabic_universe/screens/legacy/sagittal.dart';

void main() {
  test('입 단면 그림: 사알투무니하 10자와 미얀마 자음 소리에 그림 파일이 있다', () {
    const ipas = ['/s/', '/ʔ/', '/l/', '/t/', '/m/', '/w/', '/n/', '/j/', '/h/', '/aː/',
      '/k/', '/kʰ/', '/ɡ/', '/ŋ/', '/s/ or /sʰ/', '/z/', '/ɲ/', '/d/', '/p/', '/pʰ/', '/b/', '/θ/'];
    for (final ipa in ipas) {
      final info = sagittalFor(ipa);
      expect(info, isNotNull, reason: ipa);
      expect(File('assets/alphabet/sagittal/${info!.file}.png').existsSync(), isTrue, reason: ipa);
    }
  });
}
