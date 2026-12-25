import 'dart:convert';

import '../core/blocked_words.dart';
import 'package:csv/csv.dart';
import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../core/embed_env.dart';
import '../core/l10n.dart';
import '../core/pane.dart';
import '../core/platform.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../services/ko_reading.dart';
import '../services/script_sync.dart';
import '../services/tts_service.dart';

/// 키보드 연습 — 부록(베트남어앱 `keyboard_practice_screen.dart` 꼴을 아랍어로, 2026-12-03).
/// 첫 화면 = 아랍어 자판(표준 101 배열) 그림 한 장 + 「낱말 따라 쓰기」「문장 따라 쓰기」 줄.
/// 따라 쓰기 = 보이는 낱말·문장을 그대로 친다. 낱말마다 맞으면 초록, 다 맞으면 다음으로. 틀렸다는 표시는 하지 않는다.
/// 자판 그림에는 다음에 칠 글쇠가 켜진다 — 글자 자리를 눈으로 익히게.
/// 자료: 낱말 = 절벽 단어 표의 앞쪽 쉬운 낱말, 문장 = L0 자주 쓰는 문장(서버 원고가 새것이면 그것).
class TypeItem {
  final String ar, rd, ko;
  const TypeItem(this.ar, this.rd, this.ko);
}

class TypeSet {
  final String id; // 'w1' · 'l0_01'
  final bool words;
  final int no; // 묶음 번호(1부터)
  final List<TypeItem> items;
  const TypeSet(this.id, this.words, this.no, this.items);

  String get title => trf(words ? '낱말 {0}' : '문장 {0}', [no]);
}

class KeyboardData {
  static const wordAsset = 'assets/data/freq/lang_ar_cliff.csv';
  static const sentenceAsset = 'assets/data/sentences/ar_l0_sentences.json';
  static const perSet = 20;
  static const wordSets = 2;

  /// 쉬운 낱말 = 접사·묶음 표기(ـ · /)가 없고 글자 2~4자인 것. 빈도 높은 차례 그대로.
  static final easyWord = RegExp(r'^[\u0621-\u063A\u0641-\u064A]{2,4}$'); // U+0640 늘임표는 글자 범위 한가운데 있어 뺀다

  /// 절벽 단어 표에서 쉬운 낱말을 고른다. 열은 이름(word·reading·ko)으로 찾는다 — 표의 열이 늘거나 차례가 바뀌어도 되게.
  /// 그 열이 없으면 빈 목록(낱말 묶음 없이 문장만 나온다).
  static List<TypeItem> parseWords(String csv, {int max = perSet * wordSets}) {
    final rows = const CsvToListConverter(eol: '\n', shouldParseNumbers: false).convert(csv.replaceAll('\r\n', '\n'));
    if (rows.isEmpty) return const [];
    final head = [for (final h in rows.first) '$h'.trim()];
    final w = head.indexOf('word'), r = head.indexOf('reading'), k = head.indexOf('ko');
    if (w < 0 || k < 0) return const [];
    final out = <TypeItem>[];
    final seen = <String>{};
    for (final row in rows.skip(1)) {
      if (row.length <= w || row.length <= k) continue;
      final word = '${row[w]}'.trim(), ko = '${row[k]}'.trim();
      if (!easyWord.hasMatch(word) || ko.isEmpty || kBlockedWords.contains(word) || !seen.add(word)) continue;
      out.add(TypeItem(word, r >= 0 && row.length > r ? '${row[r]}'.trim() : '', ko));
      if (out.length >= max) break;
    }
    return out;
  }

  static List<TypeSet> parse(String? wordsCsv, String? sentences) {
    final out = <TypeSet>[];
    if (wordsCsv != null) {
      final all = parseWords(wordsCsv);
      for (var i = 0; i < all.length; i += perSet) {
        out.add(TypeSet('w${i ~/ perSet + 1}', true, i ~/ perSet + 1, all.sublist(i, i + perSet > all.length ? all.length : i + perSet)));
      }
    }
    if (sentences != null) {
      final all = [
        for (final s in ((json.decode(sentences) as Map<String, dynamic>)['sets'] as List? ?? const []).whereType<Map>())
          for (final x in (s['sentences'] as List? ?? const []).whereType<Map>())
            if (arTypeNorm('${x['ar'] ?? ''}').isNotEmpty) TypeItem('${x['ar']}', '${x['rd'] ?? ''}', '${x['ko'] ?? ''}'),
      ];
      for (var i = 0; i < all.length; i += perSet) {
        final no = i ~/ perSet + 1;
        out.add(TypeSet('l0_${no.toString().padLeft(2, '0')}', false, no, all.sublist(i, i + perSet > all.length ? all.length : i + perSet)));
      }
    }
    return out;
  }

  static Future<List<TypeSet>> load() async {
    String? words, sentences;
    try {
      // loadString 은 큰 파일을 다른 isolate 에서 풀어 위젯 테스트가 멈춘다 — 바이트로 읽어 여기서 푼다.
      words = utf8.decode((await rootBundle.load(assetPath(wordAsset))).buffer.asUint8List());
    } catch (_) {}
    try {
      sentences = await ScriptSync.instance.tryLoad(sentenceAsset.substring('assets/data/'.length));
    } catch (_) {}
    try {
      return parse(words, sentences);
    } catch (_) {
      return const [];
    }
  }
}

/// 다 쳐 본 묶음(묶음 id).
class KeyboardProgress {
  static const _key = 'keyboard_done_v1';
  static Future<Set<String>> done() async => ((await Prefs.getInstance()).getStringList(_key) ?? const []).toSet();
  static Future<void> mark(String id) async {
    final p = await Prefs.getInstance();
    await p.setStringList(_key, ({...?p.getStringList(_key), id}).toList());
  }
}

// ── 견주기 ──────────────────────────────────────────────────────────────

/// 견줄 때 보지 않는 것: 모음 부호(َ ً ُ ٌ ِ ٍ ْ ّ ٰ)·늘임표(ـ)·방향 표시·문장부호.
final _kDrop = RegExp('[\u064B-\u0652\u0670\u0640\u200C-\u200F\u061C.,!?\u061F\u060C\u061B:;"\u00AB\u00BB()\\-]');
final _kSpaces = RegExp(r'\s+');

/// 견주기용 꼴 — 부호·문장부호를 빼고 띄어쓰기를 하나로. 글자(함자 꼴 أ إ آ ؤ ئ, ة, ى)는 그대로 — 자리를 익히는 연습이므로.
String arTypeNorm(String s) => s.replaceAll(_kDrop, '').replaceAll(_kSpaces, ' ').trim();

/// 친 글이 보여 준 글과 같은가.
bool arTypeSame(String typed, String target) {
  final t = arTypeNorm(target);
  return t.isNotEmpty && arTypeNorm(typed) == t;
}

/// 자판 그림의 글쇠 이름.
const kKeyBackspace = '⌫', kKeySpace = '␣', kKeyShift = '⇧';

/// 다음에 칠 글쇠. [shift] = Shift 와 함께.
class KeyHint {
  final String key;
  final bool shift;
  const KeyHint(this.key, {this.shift = false});

  @override
  bool operator ==(Object other) => other is KeyHint && other.key == key && other.shift == shift;
  @override
  int get hashCode => Object.hash(key, shift);
  @override
  String toString() => shift ? '$kKeyShift+$key' : key;
}

/// Shift 와 함께 치는 글자 → 그 글쇠의 바탕 글자(표준 101 배열).
const kShiftKeys = {'أ': 'ا', 'إ': 'غ', 'آ': 'ى'};

/// 지금까지 친 글 다음에 칠 글쇠. 다 쳤으면 null, 잘못 친 글자가 있으면 지우기.
KeyHint? nextKey(String typed, String target) {
  final t = arTypeNorm(target);
  final w = typed.replaceAll(_kDrop, '').replaceAll(_kSpaces, ' ').trimLeft();
  if (t.isEmpty || w.trimRight() == t) return null;
  if (!t.startsWith(w)) return const KeyHint(kKeyBackspace);
  final ch = t[w.length];
  if (ch == ' ') return const KeyHint(kKeySpace);
  final base = kShiftKeys[ch];
  return base != null ? KeyHint(base, shift: true) : KeyHint(ch);
}

// ── 자판 그림 ────────────────────────────────────────────────────────────

/// 표준 아랍어 101 배열 — 줄마다 (찍히는 글자, 영문 자판의 같은 자리). 왼쪽에서 오른쪽으로 놓인 그대로.
const kArKeyRows = <List<(String, String)>>[
  [('ذ', '`'), ('1', ''), ('2', ''), ('3', ''), ('4', ''), ('5', ''), ('6', ''), ('7', ''), ('8', ''), ('9', ''), ('0', ''), ('-', ''), ('=', '')],
  [('ض', 'q'), ('ص', 'w'), ('ث', 'e'), ('ق', 'r'), ('ف', 't'), ('غ', 'y'), ('ع', 'u'), ('ه', 'i'), ('خ', 'o'), ('ح', 'p'), ('ج', '['), ('د', ']')],
  [('ش', 'a'), ('س', 's'), ('ي', 'd'), ('ب', 'f'), ('ل', 'g'), ('ا', 'h'), ('ت', 'j'), ('ن', 'k'), ('م', 'l'), ('ك', ';'), ('ط', "'")],
  [('ئ', 'z'), ('ء', 'x'), ('ؤ', 'c'), ('ر', 'v'), ('لا', 'b'), ('ى', 'n'), ('ة', 'm'), ('و', ','), ('ز', '.'), ('ظ', '/')],
];

/// 자판 그림. [hint] 의 글쇠(와 Shift)가 켜진다. 자판은 놓인 자리 그대로라 화면 글 방향과 상관없이 왼쪽부터 그린다.
class ArKeyboard extends StatelessWidget {
  final KeyHint? hint;
  const ArKeyboard({super.key, this.hint});

  static const _indent = [0.0, 0.5, 0.8, 0.0]; // 줄마다 왼쪽으로 밀린 만큼(글쇠 너비 기준). 넷째 줄은 Shift 가 앞에 있다
  static const _cols = 14.5; // 첫 줄: 13글쇠 + 지우기 1.5

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.ltr,
        child: LayoutBuilder(builder: (context, box) {
          final u = (box.maxWidth / _cols).clamp(8.0, 46.0);
          Widget cap(String label, {double w = 1, String latin = '', String? id}) {
            final name = id ?? label;
            final on = hint != null && (hint!.key == name || (name == kKeyShift && hint!.shift));
            return Container(
              key: ValueKey('kbd-key-$name'),
              width: u * w - 2,
              height: u * 1.12,
              margin: const EdgeInsets.all(1),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? AppColors.ai : AppColors.washi,
                borderRadius: BorderRadius.circular(u * 0.16),
                border: Border.all(color: on ? AppColors.ai : AppColors.line),
              ),
              child: Stack(alignment: Alignment.center, children: [
                Text(label, style: TextStyle(fontSize: u * 0.5, height: 1.0, fontWeight: FontWeight.w700, color: on ? Colors.white : AppColors.sumi)),
                if (latin.isNotEmpty && u >= 30)
                  Positioned(left: 3, top: 2, child: Text(latin, style: TextStyle(fontSize: u * 0.24, height: 1.0, color: on ? Colors.white70 : AppColors.muted))),
              ]),
            );
          }

          return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final (i, row) in kArKeyRows.indexed)
              Row(mainAxisSize: MainAxisSize.min, children: [
                if (_indent[i] > 0) SizedBox(width: u * _indent[i]),
                if (i == 3) cap(kKeyShift, w: 1.3),
                for (final k in row) cap(k.$1, latin: k.$2),
                if (i == 0) cap(kKeyBackspace, w: 1.5),
              ]),
            Row(mainAxisSize: MainAxisSize.min, children: [SizedBox(width: u * 3.8), cap('', w: 6, id: kKeySpace)]),
          ]);
        }),
      );
}

// ── 첫 화면 ──────────────────────────────────────────────────────────────

class KeyboardPracticeScreen extends StatefulWidget {
  const KeyboardPracticeScreen({super.key});

  @override
  State<KeyboardPracticeScreen> createState() => _KeyboardPracticeScreenState();
}

class _KeyboardPracticeScreenState extends State<KeyboardPracticeScreen> {
  List<TypeSet>? _sets;
  Set<String> _done = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await KeyboardData.load();
    final d = await KeyboardProgress.done();
    if (mounted) {
      setState(() {
        _sets = s;
        _done = d;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final sets = _sets;
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(tr('키보드 연습'))),
      body: sets == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottomInset(context)), children: [
              const _LayoutCard(),
              if (sets.any((s) => s.words)) ...[
                _head(tr('낱말 따라 쓰기')),
                for (final s in sets.where((s) => s.words)) _tile(s),
              ],
              if (sets.any((s) => !s.words)) ...[
                _head(tr('문장 따라 쓰기')),
                for (final s in sets.where((s) => !s.words)) _tile(s),
              ],
            ]),
    );
  }

  Widget _head(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 18, 2, 6),
        child: Text(t, style: const TextStyle(color: AppColors.sumi, fontSize: 14, fontWeight: FontWeight.w800)),
      );

  Widget _tile(TypeSet s) {
    final done = _done.contains(s.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.washi,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.line)),
        child: ListTile(
          key: ValueKey('kbd-${s.id}'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          onTap: () async {
            await openFull(context, (_) => TypingScreen(set: s));
            _load();
          },
          title: Text(trf('{0} · {1}개', [s.title, s.items.length]), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.sumi)),
          subtitle: Text(
            s.words ? s.items.take(6).map((e) => e.ar).join(' · ') : s.items.first.ar,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.left,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          trailing: Icon(done ? Icons.check_circle : Icons.chevron_right, color: done ? AppColors.matcha : AppColors.muted),
        ),
      ),
    );
  }
}

/// 자판 그림 한 장 + 쓰는 법 두 줄. 설명은 이것뿐.
class _LayoutCard extends StatelessWidget {
  const _LayoutCard();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.washiDeep, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr('아랍어 자판 (표준 101 배열)'), style: const TextStyle(color: AppColors.sumi, fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          const ArKeyboard(key: ValueKey('kbd-layout')),
          const SizedBox(height: 10),
          Text(tr('오른쪽에서 왼쪽으로 써요. 휴대폰은 키보드 설정에서 「아랍어」를 추가하면 글자 자리가 거의 같아요.'),
              style: const TextStyle(color: AppColors.sumiLight, fontSize: 12.5, height: 1.5)),
          const SizedBox(height: 4),
          Text(tr('أ · إ · آ 는 Shift 와 함께 쳐요(휴대폰은 ا 를 길게 눌러요). 모음 부호는 치지 않아도 돼요.'),
              style: const TextStyle(color: AppColors.sumiLight, fontSize: 12.5, height: 1.5)),
        ]),
      );
}

// ── 따라 쓰기 ────────────────────────────────────────────────────────────

/// 따라 쓰기 — 보이는 글을 그대로 친다. 낱말마다 맞으면 초록. 다 맞으면 다음 글로.
class TypingScreen extends StatefulWidget {
  final TypeSet set;
  const TypingScreen({super.key, required this.set});

  @override
  State<TypingScreen> createState() => _TypingScreenState();
}

class _TypingScreenState extends State<TypingScreen> {
  final _c = TextEditingController();
  final _focus = FocusNode();
  int _i = 0;
  bool _board = true;
  bool _ok = false;
  bool _finished = false;

  TypeItem get _it => widget.set.items[_i];

  @override
  void initState() {
    super.initState();
    _c.addListener(_check);
    // 글이 나오면 바로 들려준다 — 첫 글은 화면이 뜬 뒤에.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _say();
    });
  }

  void _say() => TtsService.instance.speak(arTypeNorm(_it.ar)).catchError((Object _) {});

  @override
  void dispose() {
    _c.dispose();
    _focus.dispose();
    TtsService.instance.stop().catchError((Object _) {});
    super.dispose();
  }

  void _check() {
    final ok = arTypeSame(_c.text, _it.ar);
    if (ok && !_ok) _say();
    setState(() => _ok = ok);
  }

  Future<void> _next() async {
    if (_i + 1 >= widget.set.items.length) {
      await KeyboardProgress.mark(widget.set.id);
      if (mounted) setState(() => _finished = true);
      return;
    }
    setState(() {
      _i++;
      _ok = false;
    });
    _c.clear();
    _focus.requestFocus();
    _say();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.set.items.length;
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(
        title: Text('${widget.set.title} · ${_finished ? n : _i + 1}/$n', overflow: TextOverflow.ellipsis),
        actions: const [KoReadingToggleAction()],
      ),
      body: SafeArea(top: false, child: _finished ? _doneView() : _typeView()),
    );
  }

  Widget _doneView() => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.check_circle, size: 46, color: AppColors.matcha),
            const SizedBox(height: 12),
            Text(trf('{0}개를 다 쳐 봤어요', [widget.set.items.length]), style: const TextStyle(color: AppColors.sumi, fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            FilledButton(
              key: const ValueKey('kbd-back'),
              style: FilledButton.styleFrom(backgroundColor: AppColors.ai),
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text(tr('목록으로')),
            ),
          ]),
        ),
      );

  Widget _typeView() {
    final it = _it;
    final target = arTypeNorm(it.ar).split(' ');
    final shown = it.ar.trim().split(_kSpaces);
    final words = shown.length == target.length ? shown : target; // 문장부호가 따로 떨어진 글이면 부호 없는 꼴로
    final typed = arTypeNorm(_c.text).split(' ');
    final hint = nextKey(_c.text, it.ar);
    return ListView(padding: const EdgeInsets.all(16), children: [
      LinearProgressIndicator(value: _i / widget.set.items.length, backgroundColor: AppColors.washiDeep, color: AppColors.matcha, minHeight: 4),
      const SizedBox(height: 18),
      Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: Wrap(alignment: WrapAlignment.center, spacing: 10, runSpacing: 4, children: [
            for (var k = 0; k < words.length; k++)
              Text(words[k],
                  key: ValueKey('kbd-word-$k'),
                  style: TextStyle(
                    fontSize: words.length <= 2 ? 40 : 28,
                    height: 1.5,
                    fontWeight: FontWeight.w800,
                    color: k < typed.length && typed[k] == target[k] ? AppColors.matcha : AppColors.sumi,
                  )),
          ]),
        ),
      ),
      if (it.rd.isNotEmpty) Center(child: KoReadingText(it.rd, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ai))),
      Center(child: Text(widget.set.words ? UiLang.trWord(it.ko) : it.ko, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13.5, color: AppColors.sumiLight))),
      const SizedBox(height: 14),
      TextField(
        key: const ValueKey('kbd-input'),
        controller: _c,
        focusNode: _focus,
        autofocus: true,
        autocorrect: false,
        enableSuggestions: false,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.right,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) {
          if (_ok) {
            _next();
          } else {
            _focus.requestFocus();
          }
        },
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.sumi),
        decoration: InputDecoration(
          hintText: tr('여기에 따라 쓰세요'),
          hintTextDirection: TextDirection.ltr,
          filled: true,
          fillColor: AppColors.washiDeep,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.line)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: _ok ? AppColors.matcha : AppColors.line, width: _ok ? 2 : 1)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: _ok ? AppColors.matcha : AppColors.ai, width: 2)),
          prefixIcon: _ok ? const Icon(Icons.check_circle, color: AppColors.matcha) : null,
        ),
      ),
      const SizedBox(height: 12),
      Row(children: [
        IconButton(tooltip: tr('듣기'), onPressed: _say, icon: const Icon(Icons.volume_up, color: AppColors.beni)),
        Flexible(
          child: TextButton(
            key: const ValueKey('kbd-board-toggle'),
            onPressed: () => setState(() => _board = !_board),
            child: Text(_board ? tr('자판 숨기기') : tr('자판 보기'), overflow: TextOverflow.ellipsis),
          ),
        ),
        const Spacer(),
        FilledButton(
          key: const ValueKey('kbd-next'),
          style: FilledButton.styleFrom(backgroundColor: _ok ? AppColors.matcha : AppColors.ai),
          onPressed: _next,
          child: Text(_ok ? tr('다음') : tr('건너뛰기')),
        ),
      ]),
      if (_board) ...[
        const SizedBox(height: 10),
        ArKeyboard(key: const ValueKey('kbd-board'), hint: hint),
      ],
      SizedBox(height: bottomInset(context)),
    ]);
  }
}
