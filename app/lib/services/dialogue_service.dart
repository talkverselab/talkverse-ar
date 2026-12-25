import '../core/embed_env.dart';
import 'dart:convert';

import 'package:flutter/foundation.dart' show Listenable, ValueNotifier;
import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'script_sync.dart';
import '../core/prefs.dart';

import '../core/ui_lang.dart';
import 'learner_prefs.dart';

/// 회화 리더(일본어앱 시안 02 「만화책 읽기형」)용 회화 모델 — 2026-11-02, 일본어앱 `dialogue_service.dart` 를 옮김.
///
/// 데이터(2026-11-09~): 편 파일 `assets/data/dialogues/R<레벨 0~5>/<주제>/<id>.json`(칸 `ar`, 여성 학습자판 `ar_f`·`rd_f`·`ko_f`,
/// `tools/sync_dialogues.py` 가 통과한 편만 옮김). 편 파일이 하나도 없을 때만 옛 `L1.json`(칸 `es`)을 읽는다.
/// 칸: tl = 아랍어(옛 파일의 칸 이름은 템플릿 그대로 `es`), gloss = 표준어 대조 줄(`tl_col`, 아직 없음), rd = 한글 독음, ko = 한국어, note = 「표현 = 뜻」.
/// 문장 내용어 한 개: 표면형(문장 속 꼴)·기본형(사전 표제어)·읽기(한글 독음, 없으면 빈 값) — 단어장 연결(2026-11-04, 일본어앱과 같은 구조).
class Lemma {
  final String surface, base, reading;
  const Lemma(this.surface, this.base, this.reading);
}

class DialogueTurn {
  final int num;
  final String speaker; // A·B…
  final String _tl, _rd, _ko;
  final String? tlF, rdF, koF; // 학습자가 여성일 때 바뀌는 말(없으면 남성판 그대로)
  final String gloss;
  bool get _f => LearnerPrefs.isFemale && (tlF ?? '').isNotEmpty;
  String get tl => _f ? tlF! : _tl;
  String get rd => _f && (rdF ?? '').isNotEmpty ? rdF! : _rd;
  String get ko => _f && (koF ?? '').isNotEmpty ? koF! : _ko;
  final String note;
  final List<String> tags;
  final String? art; // 장면 그림 URL(나중에 채움)
  final List<Lemma> lemmas; // 문장 내용어 — `tools/add_lemmas.py`(이집트 구어 형태 분석기)가 채움
  const DialogueTurn({
    required this.num,
    required this.speaker,
    required String tl,
    required this.gloss,
    required String rd,
    required String ko,
    this.tlF,
    this.rdF,
    this.koF,
    required this.note,
    required this.tags,
    this.art,
    this.lemmas = const [],
  })  : _tl = tl,
        _rd = rd,
        _ko = ko;

  static List<Lemma> _lemmas(Map<String, dynamic> j) =>
      [for (final l in (j['lemmas'] as List? ?? const [])) if (l is List && l.length >= 2) Lemma('${l[0]}', '${l[1]}', l.length > 2 ? '${l[2]}' : '')];

  /// 새 편 파일의 턴(칸 `ar`).
  factory DialogueTurn.fromJson(Map<String, dynamic> j) => DialogueTurn(
        num: j['num'] as int? ?? 0,
        speaker: j['speaker'] as String? ?? 'A',
        tl: j['ar'] as String? ?? '',
        gloss: j['tl_col'] as String? ?? '',
        rd: j['rd'] as String? ?? '',
        ko: j['ko'] as String? ?? '',
        tlF: j['ar_f'] as String?,
        rdF: j['rd_f'] as String?,
        koF: j['ko_f'] as String?,
        note: j['note'] as String? ?? '',
        tags: (j['tags'] as List?)?.cast<String>() ?? const [],
        art: j['art'] as String?,
        lemmas: _lemmas(j),
      );

  factory DialogueTurn.fromL1(Map<String, dynamic> j) => DialogueTurn(
        num: j['num'] as int? ?? 0,
        speaker: j['speaker'] as String? ?? 'A',
        tl: j['es'] as String? ?? '',
        gloss: j['tl_col'] as String? ?? '', // 표준어 대조 한 줄(UX 시안 AR-01 ②) — 데이터는 회화 작업 뒤, 없으면 칩을 숨긴다
        rd: j['rd'] as String? ?? '',
        ko: j['ko'] as String? ?? '',
        note: j['note'] as String? ?? '',
        tags: (j['tags'] as List?)?.cast<String>() ?? const [],
        art: j['art'] as String?,
        lemmas: _lemmas(j),
      );

  /// 그림 조회용 핵심 단어 후보: note 「표현 = 뜻」의 왼쪽 아랍어 낱말.
  List<String> get pictureWords {
    final i = note.indexOf('=');
    if (i < 0) return const [];
    return note.substring(0, i).split(RegExp(r'[^\u0621-\u0652\u0670-\u06D3\u200C]+')).where((w) => w.length >= 2).toList();
  }
}

class Dialogue {
  final String id;
  final String region; // 지금은 옛 레벨 이름(L1) 그대로 — R 재태그는 회화 작업 때
  final String island; // 주제
  final String _title, _scene;
  final String? titleF, sceneF; // 학습자가 여성일 때 바뀌는 제목·장면·배역(상대가 남자로 바뀌는 편 — l2_04·l2_20)
  final Map<String, String> _speakers, _genders;
  final Map<String, String> speakersF, gendersF;
  String get title => LearnerPrefs.isFemale && (titleF ?? '').isNotEmpty ? titleF! : _title;
  String get scene => LearnerPrefs.isFemale && (sceneF ?? '').isNotEmpty ? sceneF! : _scene;
  Map<String, String> get speakers => LearnerPrefs.isFemale && speakersF.isNotEmpty ? {..._speakers, ...speakersF} : _speakers;
  Map<String, String> get genders => LearnerPrefs.isFemale && gendersF.isNotEmpty ? {..._genders, ...gendersF} : _genders;
  final String emoji;
  final List<String> expressions;
  final List<DialogueTurn> turns;
  final String? art;
  /// 묶음 이름(편 파일의 `series`, 서버 원고로 바뀜) — 값이 있는 편(「토크버스 필수 회화」)은 회화 목록 맨 위 줄에 「★ 필수」로 보인다.
  /// 편 id 를 코드에 박지 않는다 — 서버 원고에서 series 를 넣고 빼면 빌드 없이 올라가고 내려간다(uk 12-14, 본보기 ko 68c3d3e).
  final String series;
  bool get essential => series.isNotEmpty;
  const Dialogue({
    required this.id,
    required this.region,
    required this.island,
    required String title,
    required this.emoji,
    required String scene,
    required Map<String, String> speakers,
    required Map<String, String> genders,
    required this.expressions,
    required this.turns,
    this.art,
    this.series = '',
    this.titleF,
    this.sceneF,
    this.speakersF = const {},
    this.gendersF = const {},
  })  : _title = title,
        _scene = scene,
        _speakers = speakers,
        _genders = genders;

  /// 편 파일 한 개(칸 `ar`) — 앱 안 편·서버 편·맞춤 회화(2026-11-22) 공용.
  factory Dialogue.fromJson(Map<String, dynamic> m) => Dialogue(
        id: m['id'] as String,
        region: m['region'] as String? ?? 'R${m['level'] ?? 1}',
        island: m['island'] as String? ?? 'life',
        title: m['title'] as String? ?? m['id'] as String,
        emoji: m['emoji'] as String? ?? '💬',
        scene: m['scene'] as String? ?? '',
        speakers: (m['speakers'] as Map? ?? const {}).map((k, v) => MapEntry('$k', '$v')),
        genders: (m['gender'] as Map? ?? const {}).map((k, v) => MapEntry('$k', '$v')),
        titleF: m['title_f'] as String?,
        sceneF: m['scene_f'] as String?,
        speakersF: (m['speakers_f'] as Map? ?? const {}).map((k, v) => MapEntry('$k', '$v')),
        gendersF: (m['gender_f'] as Map? ?? const {}).map((k, v) => MapEntry('$k', '$v')),
        expressions: ((m['expressions'] as List?) ?? const []).map((e) => '$e').toList(),
        turns: ((m['turns'] as List?) ?? const []).map((t) => DialogueTurn.fromJson(t as Map<String, dynamic>)).toList(),
        series: (m['series'] as String? ?? '').trim(),
      );

  /// 화면에 보일 장면 설명 — 원고의 「A」(학습자)와 `{name}` 을 이름(없으면 「나」)으로(일본어앱 빌드 111).
  /// 한국어 밖 화면에서는 이름이 없을 때 「나」(→ Me)가 문장 속에 들어가 어색하므로 기본 학습자 이름(Alex·Stella)을 쓴다(리뷰 12-08).
  String get sceneShown {
    final n = LearnerPrefs.name.value.isNotEmpty ? LearnerPrefs.name.value : (UiLang.code == 'ko' ? '나' : LearnerPrefs.defaultName(ko: true));
    return scene.replaceAll('{name}', n).replaceAllMapped(RegExp(r'(?<![A-Za-z])A(?![A-Za-z]) ?(?=[가-힣])'), (_) => n);
  }
  /// 화자 표시 이름. `{name}` 자리는 학습자 이름(없으면 「나」).
  String speakerName(String sp) {
    final raw = speakers[sp] ?? sp;
    if (raw.contains('{name}')) return LearnerPrefs.name.value.isNotEmpty ? LearnerPrefs.name.value : '나';
    return raw.replaceAll(RegExp(r'[{}]'), '');
  }

  /// 목소리 성별 — A(학습자)는 프로필 성별, 그 밖은 편 데이터의 성별(m/f 또는 male/female).
  String voiceGender(String sp) {
    if (sp == 'A' && (speakers['A'] ?? '').contains('{name}')) return LearnerPrefs.gender.value;
    final g = genders[sp];
    if (g == null) return LearnerPrefs.voiceGender(sp);
    return (g == 'f' || g == 'female') ? 'female' : 'male';
  }
}

class DialogueService {
  DialogueService._();
  static final DialogueService instance = DialogueService._();

  static const islands = ['survival', 'friends', 'love', 'life', 'travel', 'culture', 'work', 'study'];
  static const islandKo = {
    'survival': '서바이벌',
    'friends': '친구',
    'love': '사랑',
    'life': '생활',
    'travel': '여행',
    'culture': '문화',
    'work': '일',
    'study': '학업',
  };
  static const islandEmoji = {
    'survival': '🆘',
    'friends': '🤝',
    'love': '💘',
    'life': '🏠',
    'travel': '✈️',
    'culture': '🎬',
    'work': '💼',
    'study': '🎓',
  };
  /// 회화 레벨 = 문법 단계(`app/docs/DIALOGUE_RULES_ar.md` A1) — 단어 메뉴의 절벽 R1~R5 와 번호가 다르다.
  static const levelKo = {'L1': '이야기', 'R0': '글자·소리', 'R1': '활용 골격', 'R2': '챗 실전', 'R3': '그래머2', 'R4': '어려운 문법', 'R5': '어휘 완주'};
  static const _prefLast = 'dialogue_last';

  final List<Dialogue> _all = [];
  Future<void>? _loading;
  String? _lastOpened;
  String? get lastOpenedId => _lastOpened;
  Future<void> setLastOpened(String id) async {
    _lastOpened = id;
    (await Prefs.getInstance()).setString(_prefLast, id);
  }

  /// 여러 화면이 동시에 불러도 한 번만 읽는다(넓은 화면에서 탭이 함께 떠 목록이 두 번 차는 문제).
  Future<void> ensureLoaded() => _loading ??= _load();

  /// 원고가 서버 판으로 바뀌어 다시 읽힐 때마다 오른다.
  final ValueNotifier<int> revision = ValueNotifier(0);

  /// 편을 늘어놓는 화면이 듣는 신호 — 원고나 번역 묶음이 앱을 연 뒤에 와도 열려 있는 목록이 다시 그려지게(uk 12-25).
  late final Listenable updates = Listenable.merge([revision, UiLang.contentRev]);

  Future<void> _load() async {
    _lastOpened = (await Prefs.getInstance()).getString(_prefLast);
    await ScriptSync.instance.init();
    final before = ScriptSync.instance.rev;
    await _readAll();
    // 서버에 더 새 원고가 있으면 뒤에서 받아 다시 읽는다(없거나 실패하면 그대로) — ~/talkverse/ja/docs/CONTENT_SYNC.md §6
    ScriptSync.instance.refresh().then((changed) async {
      if (!changed && ScriptSync.instance.rev == before) return; // 읽는 사이에 받기가 끝났을 수도 있다
      await _readAll();
      revision.value++;
    });
  }

  /// 앱 안 편 + 서버에서 받은 새 편. 각 파일은 덮어쓴 판이 있으면 그것([ScriptSync]). 서버 목록에서 빠진 편은 숨긴다.
  Future<void> _readAll() async {
    final next = <Dialogue>[];
    try {
      final sync = ScriptSync.instance;
      await sync.init();
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final pat = RegExp(r'^assets/data/dialogues/R[0-9]/[^/]+/[^/]+\.json$');
      // 통합 앱이면 매니페스트 키에 packages/arabic_universe/ 가 붙어 있다 — 접두를 떼고 견준다
      final rels = <String>{
        for (final p in manifest.listAssets().map(stripAssetPrefix).where(pat.hasMatch)) p.substring('assets/data/'.length),
        ...sync.added.where((p) => pat.hasMatch('assets/data/$p')),
      }..removeAll(sync.removed);
      for (final rel in rels.toList()..sort()) {
        try {
          final d = Dialogue.fromJson(json.decode(await sync.load(rel)) as Map<String, dynamic>);
          if (d.turns.isEmpty) continue;
          next.add(d);
        } catch (_) {}
      }
    } catch (_) {}
    _all
      ..clear()
      ..addAll(next);
    if (_all.isNotEmpty) return;
    try {
      final j = json.decode(await rootBundle.loadString(assetPath('assets/data/dialogues/L1.json'))) as Map<String, dynamic>;
      final chars = (j['characters'] as Map<String, dynamic>? ?? const {});
      final names = chars.map((k, v) => MapEntry(k, ((v as Map)['name'] ?? k).toString()));
      final genders = chars.map((k, v) => MapEntry(k, ((v as Map)['gender'] ?? 'female').toString()));
      final level = j['level'] as String? ?? 'L1';
      for (final e in (j['episodes'] as List? ?? const [])) {
        final m = e as Map<String, dynamic>;
        final turns = ((m['turns'] as List?) ?? const []).map((t) => DialogueTurn.fromL1(t as Map<String, dynamic>)).toList();
        if (turns.isEmpty) continue;
        _all.add(Dialogue(
          id: '${level}_${m['id']}',
          region: level,
          island: 'life', // 옛 L1 = 카이로 일상 장면(시장·집·카페·전화) — 주제 「생활」
          title: m['title'] as String? ?? m['id'] as String,
          emoji: m['emoji'] as String? ?? '💬',
          scene: m['scenario'] as String? ?? '',
          speakers: names,
          genders: genders,
          expressions: const [],
          turns: turns,
        ));
      }
    } catch (_) {}
  }

  Dialogue? byId(String id) => _all.where((d) => d.id == id).firstOrNull;
  List<Dialogue> get all => List.unmodifiable(_all);
  List<String> get regions => _all.map((d) => d.region).toSet().toList();

  List<Dialogue> list({String? region, String? island}) =>
      _all.where((d) => (region == null || d.region == region) && (island == null || d.island == island)).toList();

  /// 「토크버스 필수 회화」 편 — 편 id 순.
  List<Dialogue> get essentials => _all.where((d) => d.essential).toList()..sort((a, b) => a.id.compareTo(b.id));

  List<String> islandsOf(String region) {
    final has = _all.where((d) => d.region == region).map((d) => d.island).toSet();
    return islands.where(has.contains).toList();
  }

  int count(String region) => _all.where((d) => d.region == region).length;
}
