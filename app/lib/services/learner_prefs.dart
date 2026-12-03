import 'package:flutter/foundation.dart';
import '../core/prefs.dart';
import '../core/ui_lang.dart';

/// 학습자 프로필(「나」) — 2026-11-02 사용자 지시 "성별이 정해지면 나가 나오는 거니까".
/// 회화의 화자 A = 학습자. 성별 → A 의 목소리(나중엔 장면 그림의 A 도), 이름 → `{name}` 자리.
class LearnerPrefs {
  LearnerPrefs._();
  static const _kName = 'learner_name';
  static const _kGender = 'learner_gender'; // male | female
  static const _kReading = 'reading_aid_show';

  static final ValueNotifier<String> name = ValueNotifier('');
  static final ValueNotifier<String> gender = ValueNotifier('male');

  /// 독음 표시 — 기본 미표시(사용자 지시 2026-11-07). 회화·그림 카드·절벽 단어가 함께 쓴다.
  static final ValueNotifier<bool> reading = ValueNotifier(false);

  static Future<void> load() async {
    final p = await Prefs.getInstance();
    name.value = p.getString(_kName) ?? '';
    gender.value = p.getString(_kGender) ?? 'male';
    reading.value = p.getBool(_kReading) ?? false;
  }

  static Future<void> setName(String v) async {
    name.value = v.trim();
    (await Prefs.getInstance()).setString(_kName, name.value);
  }

  static Future<void> setGender(String v) async {
    gender.value = v == 'female' ? 'female' : 'male';
    (await Prefs.getInstance()).setString(_kGender, gender.value);
  }

  static Future<void> setReading(bool v) async {
    reading.value = v;
    (await Prefs.getInstance()).setBool(_kReading, v);
  }

  static bool get isFemale => gender.value == 'female';

  /// 기본 학습자 이름 — 아랍어 본문에는 아랍 글자, 한국어 뜻에는 한글.
  static String defaultName({bool ko = false}) {
    // 뜻풀이가 번역돼 나오는 화면 언어에서는 한글 이름을 쓰지 않는다
    if (ko && UiLang.code != 'ko') return isFemale ? 'Stella' : 'Alex';
    return isFemale ? (ko ? '스텔라' : 'ستيلا') : (ko ? '알렉스' : 'أليكس');
  }

  /// 화자 코드 → 목소리 성별. A = 학습자(프로필), C = 남성 조연, 그 밖(B·D) = 여성.
  static String voiceGender(String speaker) => speaker == 'A' ? gender.value : (speaker == 'C' ? 'male' : 'female');

  /// 본문의 `{name}` 치환. 이름이 없으면 기본 학습자 이름 알렉스(남)·스텔라(여) — 전 언어 공통(사용자 12-02, 나라 언급 없음).
  static String fill(String text, {bool ko = false}) {
    if (!text.contains('{')) return text;
    final n = name.value.isNotEmpty ? name.value : defaultName(ko: ko);
    return text.replaceAll('{name}', n).replaceAll(RegExp(r'\{(country|city|lang)\}'), '○○');
  }
}
