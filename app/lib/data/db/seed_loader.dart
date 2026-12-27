import '../../core/embed_env.dart';
import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../../core/prefs.dart';

import 'app_database.dart';

class SeedLoader {
  final AppDatabase db;
  SeedLoader(this.db);

  /// 번들 `assets/data/version.json` 의 번호와 저장된 번호를 비교해 바뀐 것만 다시 채운다(사용자 지시 2026-11-04, 일본어앱과 같은 규칙).
  /// - `db` = 단어·동사 표 번호: 다르면 단어·동사만 다시(순위가 기본키라 덮어쓰기, 학습 기록은 그대로).
  /// - `turns` = 회화 턴 표 번호: 다르면 턴을 다시 넣는다. 학습 기록은 같은 턴(단계·편·턴 번호)에 되붙인다(사용자 결정 2026-12-26).
  static const _kDbVersion = 'db_version';
  static const _kTurnsVersion = 'turns_version';
  static const _kLegacySeeded = 'db_seeded_v2'; // 옛 키 — 이미 설치된 기기는 번호 1 로 본다(진행 기록 보존)

  Future<void> seedIfNeeded() async {
    final prefs = await Prefs.getInstance();
    final v = await bundledVersions();
    final legacy = prefs.getBool(_kLegacySeeded) == true;
    final storedDb = prefs.getInt(_kDbVersion) ?? (legacy ? 1 : null);
    final storedTurns = prefs.getInt(_kTurnsVersion) ?? (legacy ? 1 : null);
    if (storedDb != v.db) {
      await _seedWords();
      await _seedVerbs();
    }
    await _moveSpeakKeys(prefs); // 턴을 다시 넣기 전에 — 옛 키의 턴 번호는 지금 표에서만 찾을 수 있다
    if (storedTurns != v.turns) await _seedTurns();
    await prefs.setInt(_kDbVersion, v.db);
    await prefs.setInt(_kTurnsVersion, v.turns);
  }

  static Future<({int db, int turns})> bundledVersions() async {
    try {
      final j = json.decode(await rootBundle.loadString(assetPath('assets/data/version.json'))) as Map<String, dynamic>;
      return (db: (j['db'] as num).toInt(), turns: (j['turns'] as num? ?? 1).toInt());
    } catch (_) {
      return (db: 0, turns: 0);
    }
  }

  static String? _s(dynamic v) {
    final t = '$v'.trim();
    return t.isEmpty ? null : t;
  }

  Future<void> _seedWords() async {
    final String raw;
    try {
      raw = await rootBundle.loadString(assetPath('assets/data/freq/lang_es_top.csv'));
    } catch (_) {
      return;
    }
    final rows = const CsvToListConverter(eol: '\n').convert(raw);
    final batch = <Insertable<WordRow>>[];
    // header: rank,word,pos,gender,ko,freq,cum_pct,region,cefr
    for (var i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.length < 9) continue;
      batch.add(WordsCompanion.insert(
        rank: Value(int.tryParse('${row[0]}') ?? 0),
        word: '${row[1]}',
        pos: Value(_s(row[2])),
        gender: Value(_s(row[3])),
        meaningKo: Value(_s(row[4])),
        freq: Value(double.tryParse('${row[5]}')),
        cumPct: Value(double.tryParse('${row[6]}')),
        region: Value(_s(row[7])),
        cefr: Value(_s(row[8])),
      ));
    }
    await db.batch((b) => b.insertAllOnConflictUpdate(db.words, batch));
  }

  Future<void> _seedVerbs() async {
    final Map<String, dynamic> data;
    try {
      final raw = await rootBundle.loadString(assetPath('assets/data/grammar/verbs_core.json'));
      data = json.decode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    final verbs = (data['verbs'] as List?) ?? [];
    final batch = <Insertable<VerbRow>>[];
    for (final v in verbs.whereType<Map>()) {
      batch.add(VerbsCompanion.insert(
        infinitive: v['inf'] as String,
        group: v['group'] as String,
        meaningKo: Value(v['ko'] as String?),
        rank: Value(v['rank'] as int?),
        presentJson: Value(v['present'] != null ? json.encode(v['present']) : null),
        preteriteJson: Value(v['preterite'] != null ? json.encode(v['preterite']) : null),
      ));
    }
    await db.batch((b) => b.insertAllOnConflictUpdate(db.verbs, batch));
  }

  /// L1~L3 전체 턴 시딩. 'episodes' 또는 'dialogues' 키 사용.
  Future<void> _seedTurns() async {
    final batch = <Insertable<TurnRow>>[];
    for (final level in ['L1', 'L2', 'L3']) {
      final Map<String, dynamic> data;
      try {
        final raw = await rootBundle.loadString(assetPath('assets/data/dialogues/$level.json'));
        data = json.decode(raw) as Map<String, dynamic>;
      } catch (_) {
        continue;
      }
      final variety = (data['variety'] as String?) ?? 'es_ES';
      final units = (data['episodes'] as List?) ?? (data['dialogues'] as List?) ?? [];
      for (final ep in units) {
        final epMap = ep as Map<String, dynamic>;
        final epId = epMap['id'] as String?;
        final turns = (epMap['turns'] as List?) ?? [];
        for (final t in turns) {
          final m = t as Map<String, dynamic>;
          batch.add(TurnsCompanion.insert(
            level: level,
            variety: Value(variety),
            episodeId: Value(epId),
            num: m['num'] as int,
            speaker: m['speaker'] as String,
            es: m['es'] as String,
            rd: Value(m['rd'] as String?),
            ko: Value(m['ko'] as String?),
            note: Value(m['note'] as String?),
            tagsJson: Value(m['tags'] != null ? json.encode(m['tags']) : null),
          ));
        }
      }
    }
    if (batch.isNotEmpty) {
      // 재시딩: turnId 가 새로 발급되므로 학습 기록을 (단계·편·턴 번호)로 빼 두었다가 새 turnId 에 되붙인다.
      // 한 트랜잭션이라 중간에 앱이 꺼지면 옛 턴·옛 기록이 그대로 남고 다음에 켤 때 다시 한다.
      // 문장 말하기 기록은 (단계·편·턴 번호)로 적으므로([speakKey]) 손댈 것이 없다.
      await db.transaction(() async {
        final old = await db.select(db.turns).get();
        final progress = {for (final p in await db.select(db.userProgress).get()) p.turnId: p};
        final oldByKey = {for (final t in old) _turnKey(t): t.id};

        await db.delete(db.userProgress).go();
        await db.delete(db.turns).go();
        await db.batch((b) => b.insertAll(db.turns, batch));

        final restored = <UserProgressCompanion>[];
        for (final t in await db.select(db.turns).get()) {
          final p = progress[oldByKey[_turnKey(t)]];
          if (p != null) restored.add(p.toCompanion(false).copyWith(turnId: Value(t.id)));
        }
        await db.batch((b) => b.insertAll(db.userProgress, restored));
      });
    }
  }

  static const speakBestPrefix = 'speak_best_';

  static String _turnKey(TurnRow t) => '${t.level}/${t.episodeId}/${t.num}';

  /// 문장 말하기에서 통과한 최고 단계의 키 — 턴 id 는 자료를 다시 넣으면 바뀌므로 (단계/편/턴 번호)로 적는다.
  static String speakKey(TurnRow t) => '$speakBestPrefix${_turnKey(t)}';

  /// 옛 키 `speak_best_<턴 id>` 를 [speakKey] 로 한 번 옮긴다. 새 키를 적은 뒤에 옛 키를 지우므로 중간에 꺼져도 다음에 이어진다.
  /// 지금 표에 없는 턴의 옛 키는 그대로 둔다(세지 않음).
  Future<void> _moveSpeakKeys(Prefs prefs) async {
    const moved = 'speak_keys_v2';
    if (prefs.getBool(moved) == true) return;
    final old = {
      for (final k in prefs.getKeys())
        if (k.startsWith(speakBestPrefix))
          if (int.tryParse(k.substring(speakBestPrefix.length)) case final id?) id: k,
    };
    if (old.isNotEmpty) {
      for (final t in await db.select(db.turns).get()) {
        final k = old[t.id];
        if (k == null) continue;
        final best = prefs.getInt(k) ?? 0;
        if (best > (prefs.getInt(speakKey(t)) ?? 0)) await prefs.setInt(speakKey(t), best);
        await prefs.remove(k);
      }
    }
    await prefs.setBool(moved, true);
  }

  Future<int> turnCount() => db.turns.count().getSingle();
  Future<int> verbCount() => db.verbs.count().getSingle();
  Future<int> wordCount() => db.words.count().getSingle();
}
