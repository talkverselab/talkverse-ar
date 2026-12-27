import 'package:arabic_universe/core/prefs.dart';
import 'package:arabic_universe/embed.dart';
import 'package:arabic_universe/services/achievements.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('학습 기록 초기화는 문장 말하기 기록도 지우고 설정은 남긴다', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await Prefs.getInstance();
    await p.setInt('speak_best_12', 3);
    await p.setInt('speak_best_L1/ep01/7', 1); // 새 키(단계/편/줄)
    await p.setString('ui_lang', 'en');
    await Achieve.mark('grammar', 's1');
    await Achieve.clear();
    expect(p.getKeys().where((k) => k.startsWith('speak_best_')), isEmpty);
    expect(await Achieve.marks('grammar'), isEmpty);
    expect(p.getString('ui_lang'), 'en');
  });

  test('앱이 뒤로 갈 때만 소리·마이크를 멈춘다', () {
    var n = 0;
    final o = PauseMedia(stopAll: () => n++);
    o.didChangeAppLifecycleState(AppLifecycleState.inactive); // 알림 창·권한 창
    o.didChangeAppLifecycleState(AppLifecycleState.resumed);
    expect(n, 0);
    o.didChangeAppLifecycleState(AppLifecycleState.paused);
    expect(n, 1);
  });
}
