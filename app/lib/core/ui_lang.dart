import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../services/script_sync.dart';
import 'embed_env.dart';
import 'prefs.dart';

/// 화면 언어(설명 언어) — 출시 43개국에서 쓰는 말 가운데 고른다(사용자 지시 2026-12-03).
/// + 12-13 추가 7개(간체 중국어·러시아어·튀르키예어·폴란드어·헝가리어·그리스어·페르시아어) = 29개.
/// 이 앱이 가르치는 아랍어(ar)는 화면 언어 목록에 넣지 않는다(다른 언어앱과 같은 규칙).
/// 처음 로그인할 때 고르고 프로필에서 바꾼다. 원문은 한국어이고, 번역 묶음 `i18n/<코드>.json` 이
/// 「한국어 문장 → 그 언어 문장」 표다. 묶음은 서버 원고(ScriptSync)로도 받아 빌드 없이 고칠 수 있다.
/// 묶음에 없는 문장은 한국어 그대로 나온다.
class UiLang {
  UiLang._();

  /// (코드, 그 언어로 쓴 이름, 한국어 이름)
  static const langs = <(String, String, String)>[
    ('ko', '한국어', '한국어'),
    ('en', 'English', '영어'),
    ('ja', '日本語', '일본어'),
    ('zh-Hant', '繁體中文', '중국어 번체'),
    ('th', 'ไทย', '태국어'),
    ('id', 'Bahasa Indonesia', '인도네시아어'),
    ('ms', 'Bahasa Melayu', '말레이어'),
    ('fil', 'Filipino', '필리핀어'),
    ('my', 'မြန်မာ', '미얀마어'),
    ('km', 'ខ្មែរ', '크메르어'),
    ('lo', 'ລາວ', '라오어'),
    ('hi', 'हिन्दी', '힌디어'),
    ('uz', 'Oʻzbekcha', '우즈베크어'),
    ('kk', 'Қазақша', '카자흐어'),
    ('mn', 'Монгол', '몽골어'),
    ('es', 'Español', '스페인어'),
    ('pt', 'Português', '포르투갈어'),
    ('de', 'Deutsch', '독일어'),
    ('fr', 'Français', '프랑스어'),
    ('it', 'Italiano', '이탈리아어'),
    ('nl', 'Nederlands', '네덜란드어'),
    ('vi', 'Tiếng Việt', '베트남어'),
    ('zh-Hans', '简体中文', '중국어 간체'),
    ('ru', 'Русский', '러시아어'),
    ('tr', 'Türkçe', '튀르키예어'),
    ('pl', 'Polski', '폴란드어'),
    ('hu', 'Magyar', '헝가리어'),
    ('el', 'Ελληνικά', '그리스어'),
    ('fa', 'فارسی', '페르시아어'),
  ];

  /// 오른쪽에서 왼쪽으로 쓰는 화면 언어(페르시아어) — 앱 뿌리(embed.dart)가 화면 전체를 RTL 로 그린다.
  static bool isRtl(String c) => c == 'ar' || c == 'fa';
  static bool get rtl => isRtl(code);

  static String code = 'ko';
  static bool chosen = false;

  /// 바뀌면 앱 전체를 다시 그린다(embed.dart 가 듣는다). 고를 때마다 1씩 오른다 — 처음 고를 때 한국어를 골라도 다음 화면으로 넘어가게.
  static final ValueNotifier<int> epoch = ValueNotifier<int>(0);

  /// 뜻풀이 묶음을 새로 받아 표가 바뀌면 오른다 — 이미 그려진 홈이 다시 그리게.
  static final ValueNotifier<int> contentRev = ValueNotifier<int>(0);

  static const _key = 'ui_lang';
  static const _oldKey = 'app_lang'; // 옛 설정(한국어·English·日本語·中文 돌려 고르기)
  static Map<String, String> _s = const {};
  static List<(RegExp, String)> _t = const [];
  static final Map<String, String> _memo = {};
  static final _hangul = RegExp('[가-힣]');
  static final _lead = RegExp(r'^([^\p{L}\p{N}]+)(\p{L}[\s\S]*)$', unicode: true);
  static Map<String, String> _c = const {}; // 화면 문구와 한국어가 겹치는 낱말 뜻(「나」= Me / I, 「금」= Fri / gold)

  static String nameOf(String c) => langs.firstWhere((l) => l.$1 == c, orElse: () => langs.first).$2;

  static Future<void> init() async {
    final p = await Prefs.getInstance();
    var c = p.getString(_key);
    if (c == null) {
      // 옛 설정에서 한국어 아닌 말을 골라 둔 사람은 그대로 잇는다(옛 中文 사전은 간체 → 简体中文, 12-13)
      final old = p.getString(_oldKey);
      if (old == 'en' || old == 'ja') c = old;
      if (old == 'zh') c = 'zh-Hans';
      if (c != null) await p.setString(_key, c);
    }
    chosen = c != null;
    code = 'ko';
    if (c != null && langs.any((l) => l.$1 == c)) {
      code = c;
      await _load();
    }
  }

  /// 기기 언어에서 짐작한 첫 제안.
  static String guess() {
    final l = PlatformDispatcher.instance.locale;
    // 중국어: 간체(글자 표시 Hans, 또는 표시 없이 본토·싱가포르·말레이시아) / 그 밖은 번체(대만·홍콩·마카오)
    if (l.languageCode == 'zh') {
      return (l.scriptCode == 'Hans' || (l.scriptCode == null && const {'CN', 'SG', 'MY'}.contains(l.countryCode))) ? 'zh-Hans' : 'zh-Hant';
    }
    if (l.languageCode == 'tl') return 'fil';
    return langs.any((x) => x.$1 == l.languageCode) ? l.languageCode : 'en';
  }

  static Future<void> set(String c) async {
    code = c;
    chosen = true;
    final p = await Prefs.getInstance();
    await p.setString(_key, c);
    await _load();
    epoch.value++;
  }

  static Future<void> _load() => _load0();

  static Future<void> _load0({bool fetch = true}) async {
    _memo.clear();
    _s = const {};
    _t = const [];
    _c = const {};
    if (code == 'ko') return;
    final c = <String, String>{};
    final s = <String, String>{};
    final t = <(RegExp, String)>[];
    // 화면 문구 묶음(앱 안 + 서버 원고) → 학습 자료 뜻풀이 묶음(기기에 받아 둔 것, 고른 언어 것만)
    final texts = <String>[];
    try {
      texts.add(await ScriptSync.instance.load('i18n/$code.json'));
    } catch (_) {}
    // 고른 언어의 뜻풀이가 아직 없으면 영어 뜻풀이라도 — 그 위에 고른 언어 것을 얹는다
    var content = false;
    for (final c in {'en', code}) {
      try {
        final f = await _contentFile(c);
        if (f.existsSync()) {
          texts.add(await f.readAsString());
          content = true;
        }
      } catch (_) {}
    }
    _content = content;
    for (final text in texts) {
      try {
        final j = json.decode(text) as Map<String, dynamic>;
        (j['s'] as Map<String, dynamic>? ?? const {}).forEach((k, v) {
          if (v is String && v.isNotEmpty) s[k] = v;
        });
        (j['c'] as Map<String, dynamic>? ?? const {}).forEach((k, v) {
          if (v is String && v.isNotEmpty) c[k] = v;
        });
        for (final e in (j['t'] as List? ?? const [])) {
          final ko = e[0] as String, tr = e[1] as String;
          if (tr.isEmpty) continue;
          // 「{0}편 남음」 → ^(.+?)편 남음$
          final parts = ko.split(RegExp(r'\{\d+\}'));
          final order = RegExp(r'\{(\d+)\}').allMatches(ko).map((m) => m[1]!).toList();
          final re = RegExp('^${parts.map(RegExp.escape).join('(.+?)')}\$', dotAll: true);
          var out = tr;
          for (var i = 0; i < order.length; i++) {
            out = out.replaceAll('{${order[i]}}', '\u0001$i\u0002');
          }
          t.add((re, out));
        }
      } catch (_) {/* 묶음이 없으면 한국어 그대로 */}
    }
    _s = s;
    _t = t;
    _c = c;
    if (fetch) {
      if (code != 'en') _fetchContent('en').ignore();
      _fetchContent(code).ignore();
    }
  }

  /// 학습 자료 뜻풀이 묶음 — 언어마다 크므로(수만 문장) 고른 언어 것만, 서버 자리
  /// `script/<앱>/i18n_content/<코드>.json` 에서 받는다. 서버 파일이 바뀌면(ETag) 다시 받아 다음 화면부터 쓴다.
  static Future<File> _contentFile(String c) async =>
      File('${(await getApplicationSupportDirectory()).path}/${storePrefix}i18n_content_$c.json');

  static Future<void> _fetchContent(String c) async {
    try {
      final p = await Prefs.getInstance();
      final tagKey = 'i18n_content_etag_$c';
      final f = await _contentFile(c);
      final r = await http.get(
        Uri.parse('${ScriptSync.root}/i18n_content/$c.json'),
        headers: {if (f.existsSync() && p.getString(tagKey) != null) 'If-None-Match': p.getString(tagKey)!},
      ).timeout(const Duration(seconds: 40));
      if (r.statusCode != 200) return;
      json.decode(utf8.decode(r.bodyBytes)); // 깨진 것은 쓰지 않는다
      await f.writeAsBytes(r.bodyBytes, flush: true);
      final tag = r.headers['etag'];
      if (tag != null) await p.setString(tagKey, tag);
      if (c == code || (c == 'en' && code != 'ko')) {
        await _load0(fetch: false);
        contentRev.value++;
      }
    } catch (_) {/* 없거나 끊기면 다음에 */}
  }

  static bool _content = false;
  static final _readingOnly = RegExp(r'''^[가-힣ㄱ-ㅎㅏ-ㅣ\s\d.,!?~…"'“”‘’()\-·/:]+$''');

  /// 화면에 그릴 글 — 번역하고, 번역 언어에서 한글만으로 된 글(한글 독음 등 번역이 없는 것)은 그리지 않는다.
  /// 뜻풀이 묶음을 받기 전에는 숨기지 않는다(빈 화면이 되지 않게).
  static String show(String ko) {
    final out = tr(ko);
    if (code != 'ko' && _content && out == ko && _hangul.hasMatch(ko) && _readingOnly.hasMatch(ko)) return '';
    return out;
  }

  /// 표에 글자 그대로 있는 문장만(없으면 null) — `trf` 의 `{0}` 틀을 찾을 때 쓴다.
  static String? exact(String ko) => code == 'ko' ? null : _s[ko];

  /// 시험용 — 번역 표를 직접 넣는다.
  @visibleForTesting
  static void debugSet(String c, Map<String, String> s) {
    code = c;
    _s = s;
    _t = const [];
    _memo.clear();
  }

  /// 낱말 뜻(학습 자료)을 고른 화면 언어로 — 같은 한국어가 화면 문구에도 있으면 학습 자료 쪽 번역을 쓴다.
  static String trWord(String ko) => code == 'ko' ? ko : (_c[ko] ?? tr(ko));

  /// 한국어 문장을 고른 화면 언어로. 표에 없으면 그대로.
  static String tr(String ko) {
    if (code == 'ko' || ko.isEmpty || !_hangul.hasMatch(ko)) return ko;
    final hit = _s[ko];
    if (hit != null) return hit;
    final m = _memo[ko];
    if (m != null) return m;
    var out = ko;
    final trimmed = ko.trim();
    final h2 = trimmed.length != ko.length ? _s[trimmed] : null;
    if (h2 != null) {
      out = ko.replaceFirst(trimmed, h2);
    } else {
      for (final (re, tpl) in _t) {
        final mm = re.firstMatch(ko);
        if (mm == null) continue;
        out = tpl.replaceAllMapped(RegExp('\u0001(\\d+)\u0002'), (x) => tr(mm.group(int.parse(x[1]!) + 1) ?? ''));
        break;
      }
      // 「💡 낱말 = 뜻」「☕ 수업 끝나고」처럼 앞에 그림 글자·기호가 붙은 글 — 앞을 떼고 뒤만 옮긴다
      if (identical(out, ko)) {
        final pm = _lead.firstMatch(trimmed);
        if (pm != null) {
          final rest = tr(pm[2]!);
          if (rest != pm[2]) out = ko.replaceFirst(trimmed, '${pm[1]}$rest');
        }
      }
    }
    if (_memo.length > 4000) _memo.clear();
    return _memo[ko] = out;
  }
}

extension UiLangString on String {
  /// 화면 언어로 옮긴 문장.
  String get tr => UiLang.tr(this);
}
