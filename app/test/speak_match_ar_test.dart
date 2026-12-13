import 'package:flutter_test/flutter_test.dart';
import 'package:arabic_universe/services/speak_match.dart';

void main() {
  test('아랍 글자 변형을 같게 본다', () {
    expect(SpeakMatch.pass('إزيك؟', 'ازيك'), isTrue);
    expect(SpeakMatch.pass('٥٠ جنيه.', '50 جنيه'), isTrue);
    expect(SpeakMatch.pass('مدرسة كبيرة', 'مدرسه كبيره'), isTrue);
    expect(SpeakMatch.pass('على طول', 'علي طول'), isTrue);
    expect(SpeakMatch.pass('شُكْرًا', 'شكرا'), isTrue);
    expect(SpeakMatch.pass('شكرا', 'لا'), isFalse);
  });
}
