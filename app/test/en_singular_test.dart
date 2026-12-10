import 'package:flutter_test/flutter_test.dart';
import 'package:arabic_universe/core/l10n.dart';

void main() {
  test('영어 단수', () {
    expect(enSingular('1 episodes · 0 passed'), '1 episode · 0 passed');
    expect(enSingular('11 episodes'), '11 episodes');
    expect(enSingular('0 / 1 stages'), '0 / 1 stages'.replaceFirst('1 stages', '1 stage'));
    expect(enSingular('Pattern 1 · Examples 13'), 'Pattern 1 · Examples 13');
    expect(enSingular('1 days'), '1 day');
    expect(enSingular('2.1 days'), '2.1 days');
  });
}
