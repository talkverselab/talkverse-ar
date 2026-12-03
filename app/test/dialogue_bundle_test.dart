import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('회화 편이 든 폴더는 모두 pubspec 에 등록돼 앱 묶음에 들어간다', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final dirs = {
      for (final f in Directory('assets/data/dialogues').listSync(recursive: true))
        if (f is File && f.path.endsWith('.json') && RegExp(r'dialogues/R\d/').hasMatch(f.path)) '${f.parent.path}/',
    };
    expect([for (final d in dirs) if (!pubspec.contains('- $d')) d], isEmpty);
  });
}
