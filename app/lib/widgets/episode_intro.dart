import 'package:flutter/material.dart' hide Text;

import '../core/l10n.dart';
import '../core/platform.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../core/tr_text.dart';
import '../services/dialogue_service.dart';
import '../services/episode_words.dart';
import '../services/ko_reading.dart';
import '../services/tts_service.dart';
import '../services/word_lookup.dart';
import 'word_art_thumb.dart';

/// 회화 앞의 「새 단어」 — 이 편에 처음 나오는 낱말을 한 칸씩 보여 주고 소리를 자동으로 들려준다(끄기·건너뛰기 가능).
/// 페르시아어앱 `episode_intro.dart` 를 옮김(2026-12-27). 새 낱말이 없으면 바로 [onDone].
class EpisodeWordIntro extends StatefulWidget {
  final Dialogue dialogue;
  final VoidCallback onDone;
  const EpisodeWordIntro({super.key, required this.dialogue, required this.onDone});

  @override
  State<EpisodeWordIntro> createState() => _EpisodeWordIntroState();
}

class _EpisodeWordIntroState extends State<EpisodeWordIntro> {
  static const _soundKey = 'word_intro_sound';
  List<WordEntry>? _words;
  final _page = PageController();
  int _i = 0;
  bool _sound = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final words = await EpisodeWords.of(widget.dialogue);
    final sound = (await Prefs.getInstance()).getBool(_soundKey) ?? true;
    if (!mounted) return;
    if (words.isEmpty) {
      widget.onDone();
      return;
    }
    setState(() {
      _sound = sound;
      _words = words;
    });
    _say(0);
  }

  void _say(int i) {
    if (_sound) TtsService.instance.speak(_words![i].word);
  }

  Future<void> _toggleSound() async {
    setState(() => _sound = !_sound);
    _sound ? _say(_i) : TtsService.instance.stop();
    await (await Prefs.getInstance()).setBool(_soundKey, _sound);
  }

  void _finish() {
    TtsService.instance.stop();
    widget.onDone();
  }

  @override
  void dispose() {
    if (_words != null) TtsService.instance.stop();
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = _words;
    if (words == null) return const Center(child: CircularProgressIndicator(color: AppColors.beni));
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 10, 0),
        child: Row(children: [
          Expanded(
            child: Text(trf('새 단어 {0} / {1}', [_i + 1, words.length]),
                key: const ValueKey('word-intro-count'), style: const TextStyle(color: AppColors.sumi, fontSize: 14, fontWeight: FontWeight.w800)),
          ),
          IconButton(
            key: const ValueKey('word-intro-sound'),
            tooltip: tr('발음 듣기'),
            isSelected: _sound,
            onPressed: _toggleSound,
            icon: Icon(_sound ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: _sound ? AppColors.beni : AppColors.muted),
          ),
          TextButton(
            key: const ValueKey('word-intro-skip'),
            onPressed: _finish,
            child: Text(tr('건너뛰기'), style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700)),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 2, 18, 0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(value: (_i + 1) / words.length, minHeight: 5, backgroundColor: AppColors.line, color: AppColors.ai),
        ),
      ),
      Expanded(
        child: PageView.builder(
          controller: _page,
          itemCount: words.length,
          onPageChanged: (i) {
            setState(() => _i = i);
            _say(i);
          },
          itemBuilder: (context, i) => _WordCard(words[i]),
        ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(18, 0, 18, 16 + bottomInset(context)),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: FilledButton(
            key: const ValueKey('word-intro-next'),
            onPressed: () => _i >= words.length - 1 ? _finish() : _page.nextPage(duration: const Duration(milliseconds: 220), curve: Curves.easeOut),
            style: FilledButton.styleFrom(backgroundColor: AppColors.sumi, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: Text(tr('다음'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          ),
        ),
      ),
    ]);
  }
}

class _WordCard extends StatelessWidget {
  final WordEntry w;
  const _WordCard(this.w);

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: GestureDetector(
            onTap: () => TtsService.instance.speak(w.word),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
              decoration: BoxDecoration(color: AppColors.washi, border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(16), boxShadow: kCardShadow),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                WordArtThumb(word: w.word, size: 150),
                const SizedBox(height: 12),
                Text(w.word, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: const TextStyle(color: AppColors.sumi, fontSize: 34, fontWeight: FontWeight.w800, height: 1.3)),
                if (w.rd.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  KoReadingText(w.rd, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.beniDeep, fontSize: 16, fontWeight: FontWeight.w700)),
                ],
                const SizedBox(height: 12),
                Text(UiLang.trWord(w.ko), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.sumiLight, fontSize: 18, fontWeight: FontWeight.w700, height: 1.35)),
                const SizedBox(height: 14),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.touch_app_rounded, size: 14, color: AppColors.muted),
                  const SizedBox(width: 4),
                  Text(tr('다시 듣기'), style: const TextStyle(color: AppColors.muted, fontSize: 11.5)),
                ]),
              ]),
            ),
          ),
        ),
      );
}
