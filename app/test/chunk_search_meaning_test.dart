import 'dart:convert';
import 'dart:io';

import 'package:arabic_universe/core/l10n.dart';
import 'package:arabic_universe/services/chunk_index_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// uk 12-26 WORDCHECK2 바·사·아·자.
void main() {
  tearDown(() => UiLang.debugSet('ko', const {}));
  final svc = ChunkIndexService.instance;
  List<String> found(String q) => {for (final h in svc.search(q)) for (final s in h.sentences) s.tl}.toList();

  test('자: 화면에 보이는 뜻으로 찾는다', () {
    svc.debugLoad(const [
      IndexedSentence('فين الحمام؟', '페인 엘함맘?', '화장실 어디요?', '회화', 'female'),
      IndexedSentence('أنا كويس.', '아나 쿠와이스.', '난 잘 지내.', '회화', 'female'),
    ]);
    expect(found('화장실'), ['فين الحمام؟']);
    expect(found('쿠와이스'), ['أنا كويس.']);
    expect(found('حمام'), ['فين الحمام؟']);
    UiLang.debugSet('fr', {'화장실 어디요?': 'Où sont les toilettes ?', '난 잘 지내.': 'Je vais bien.'});
    expect(found('TOILETTES'), ['فين الحمام؟']);
    expect(found('ou sont'), ['فين الحمام؟']);
    expect(found('كويس'), ['أنا كويس.']);
    expect(found('maison'), isEmpty);
    UiLang.debugSet('th', {'화장실 어디요?': 'ห้องน้ำอยู่ที่ไหน', '난 잘 지내.': 'ฉันสบายดี'});
    expect(found('ห้องน้ำ'), ['فين الحمام؟']); // 화면 언어를 바꾸면 그 말로
    expect(found('toilettes'), isEmpty);
  });

  test('아: 짧은 뜻은 옮긴 뒤 괄호 밖에서만 자른다', () {
    expect(UiLang.shortWord('마리암 (마리아, 여자 이름)'), '마리암 (마리아, 여자 이름)');
    expect(UiLang.shortWord('더위, 더운; 자유로운'), '더위');
    UiLang.debugSet('ja', {'더위, 더운; 자유로운': '暑さ、暑い；自由な'});
    expect(UiLang.shortWord('더위, 더운; 자유로운'), '暑さ');
  });

  test('바·사: 회화의 표현과 메모가 그 문장에 있다', () {
    String n(String s) => s
        .replaceAll(RegExp('[\u064B-\u0652\u0670\u0640]'), '')
        .replaceAll(RegExp('[أإآٱ]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll(RegExp(r'[^\p{L}\p{N} ]', unicode: true), ' ')
        .replaceAll(RegExp(' +'), ' ')
        .trim();
    final bad = <String>[];
    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>()) {
      if (!RegExp(r'/R\d/.*\.json$').hasMatch(f.path)) continue;
      final d = json.decode(f.readAsStringSync()) as Map<String, dynamic>;
      final turns = (d['turns'] as List).cast<Map<String, dynamic>>();
      final all = n([for (final t in turns) '${t['ar']} ${t['ar_f'] ?? ''}'].join(' '));
      for (final e in (d['expressions'] as List? ?? const [])) {
        // 「وانت/وانتي」·「فتحته، بفتحه، هفتحه」처럼 여럿이면 하나씩, 낱말은 모두 있어야 한다
        for (final w in n('$e').split(' ')) {
          if (!all.contains(w)) bad.add('${d['id']} 표현 $e');
        }
      }
      if ('${d['id']}'.startsWith('tv_')) continue; // 필수 회화 메모는 설명 글이라 꼴이 다르다
      for (final t in turns) {
        final note = '${t['note'] ?? ''}';
        if (!note.contains('=')) continue;
        final line = n('${t['ar']}');
        for (final w in n(note.split('=').first).split(' ')) {
          if (!line.contains(w)) bad.add('${d['id']} ${t['num']} 메모 $note');
        }
      }
    }
    expect(bad, isEmpty);
  });

  // 차: 그림 글자를 앞에 붙인 메모·제목, 틀에 끼운 제목·뜻도 옮겨진다
  for (final (code, _, _) in UiLang.langs.where((l) => l.$1 != 'ko')) {
    test('차 $code: 이어 붙인 메모·제목이 한국어로 남지 않는다', () {
      final ui = json.decode(File('assets/data/i18n/$code.json').readAsStringSync()) as Map<String, dynamic>;
      final keys = (ui['s'] as Map).keys.toSet();
      final tr0 = <String, dynamic>{
        for (final f in Directory('data/i18n/content_tr/$code').listSync().whereType<File>()) ...json.decode(f.readAsStringSync()) as Map<String, dynamic>,
      };
      UiLang.debugApply(code, json.encode(ui), [
        json.encode({'s': {for (final e in tr0.entries) if (!keys.contains(e.key)) e.key: e.value}, 'c': {}, 't': []}),
      ]);
      final notes = <String>{}, titles = <String>{}, kos = <String>{};
      void walk(Object? o) {
        if (o is List) o.forEach(walk);
        if (o is! Map) return;
        for (final (k, set) in [('note', notes), ('title', titles), ('title_f', titles), ('ko', kos)]) {
          if (o[k] is String && RegExp('[가-힣]').hasMatch(o[k] as String)) set.add(o[k] as String);
        }
        o.values.forEach(walk);
      }
      for (final dir in ['dialogues', 'grammar']) {
        for (final f in Directory('assets/data/$dir').listSync(recursive: true).whereType<File>()) {
          if (f.path.endsWith('.json') && !f.path.endsWith('_meta.json')) walk(json.decode(f.readAsStringSync()));
        }
      }
      final bad = <String>[];
      void same(String shown, String want) {
        if (shown != want) bad.add('$shown ≠ $want');
      }
      for (final n in notes) {
        if (UiLang.tr(n) == n) bad.add('번역 없음 $n');
        for (final i in ['💡', '✎']) same(UiLang.show('$i $n'), '$i ${UiLang.tr(n)}');
      }
      for (final t in titles) {
        same(UiLang.show('☕ $t'), '☕ ${UiLang.tr(t)}');
        same(UiLang.show(trf('{0} · 테스트', [t])), trf('{0} · 테스트', [UiLang.tr(t)]));
      }
      expect(bad, isEmpty, reason: '${bad.length}건');
    });
  }
}
