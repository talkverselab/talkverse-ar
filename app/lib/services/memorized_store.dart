import 'package:flutter/foundation.dart';
import '../core/prefs.dart';
import 'achievements.dart';

/// 외우기 모드: 전체 보기 / 아랍어·독음 가림 / 뜻 가림.
enum StudyMode { all, hideTx, hideKo }

/// 외운 단어·문장 저장소 (원문 키, SharedPreferences 영구 저장).
class MemorizedStore {
  MemorizedStore._();
  static const _key = 'memorized_words';
  static final Set<String> _set = {};
  static final ValueNotifier<int> version = ValueNotifier(0);
  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    final p = await Prefs.getInstance();
    _set.addAll(p.getStringList(_key) ?? const []);
    _loaded = true;
    version.value++;
  }

  /// 프로필 「학습 기록 초기화」.
  static Future<void> clear() async {
    _set.clear();
    version.value++;
    (await Prefs.getInstance()).remove(_key);
  }

  static bool contains(String key) => _set.contains(key);
  static int get count => _set.length;

  static Future<void> toggle(String key) async {
    if (!_set.remove(key)) _set.add(key);
    version.value++;
    final p = await Prefs.getInstance();
    await p.setStringList(_key, _set.toList());
    Achieve.touch(); // 달성률 — 오늘 공부한 날
  }
}
