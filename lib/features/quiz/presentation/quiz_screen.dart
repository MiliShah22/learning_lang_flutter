import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_route.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../data/models.dart';
import '../../../services/app_controller.dart';
import '../../../services/progress_store.dart';

enum QuizMode { meaning, reverse, listening }

/// Multiple-choice quiz in three flavours (see [QuizMode]).
class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.app,
    required this.mode,
    required this.count,
  });
  final AppController app;
  final QuizMode mode;
  final int count;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final List<Word> _questions;
  late final List<List<String>> _options;
  final List<String> _correctWords = [];
  final DateTime _startedAt = DateTime.now();
  int _index = 0;
  int _score = 0;
  String? _selected;
  bool _finished = false;
  bool _newBest = false;

  AppController get app => widget.app;
  LearnLanguage get language => app.language!;
  QuizMode get mode => widget.mode;

  String _answerOf(Word w) => mode == QuizMode.reverse ? w.target : w.english;

  @override
  void initState() {
    super.initState();
    final pool = [...language.words]..shuffle();
    _questions = pool.take(min(widget.count, pool.length)).toList();
    // Options are built once per question so they never reshuffle on rebuild.
    _options = [
      for (final question in _questions)
        () {
          final right = _answerOf(question);
          final others =
              language.words
                  .map(_answerOf)
                  .where((answer) => answer != right)
                  .toSet()
                  .toList()
                ..shuffle();
          return [right, ...others.take(3)]..shuffle();
        }(),
    ];
    if (mode == QuizMode.listening) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _speakCurrent());
    }
  }

  void _speakCurrent() {
    if (!mounted || _finished) return;
    app.speech.speak(_questions[_index], language);
  }

  Future<void> _answer(String answer) async {
    if (_selected != null) return;
    final word = _questions[_index];
    final correct = answer == _answerOf(word);
    setState(() {
      _selected = answer;
      if (correct) {
        _score++;
        _correctWords.add(word.target);
      }
    });
    app.speech.speak(word, language);
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    if (_index == _questions.length - 1) {
      await _finish();
    } else {
      setState(() {
        _index++;
        _selected = null;
      });
      if (mode == QuizMode.listening) _speakCurrent();
    }
  }

  Future<void> _finish() async {
    final xp = 5 + _score * 5;
    await app.progress.record(
      minutes: ProgressStore.minutesSince(_startedAt),
      xp: xp,
      words: _correctWords,
      languageId: language.id,
      session: true,
    );
    final improved = await app.progress.recordBest(
      'quiz_${mode.name}_${widget.count}',
      _score,
    );
    if (mounted) {
      setState(() {
        _finished = true;
        _newBest = improved;
      });
    }
  }

  String get _title {
    switch (mode) {
      case QuizMode.meaning:
        return 'Meaning quiz';
      case QuizMode.reverse:
        return 'Reverse quiz';
      case QuizMode.listening:
        return 'Listening quiz';
    }
  }

  String get _prompt {
    switch (mode) {
      case QuizMode.meaning:
        return 'What does this word mean?';
      case QuizMode.reverse:
        return 'How do you say this in ${language.name}?';
      case QuizMode.listening:
        return 'Listen and pick the meaning';
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    if (_finished) {
      final total = _questions.length;
      return ActivityScaffold(
        title: _title,
        language: language,
        child: DonePanel(
          title: _score == total ? 'Flawless!' : 'Quiz complete!',
          subtitle: 'You got $_score out of $total correct.',
          emoji: _score == total ? '🏆' : (_score >= total / 2 ? '🎉' : '💪'),
          chips: ['+${5 + _score * 5} XP', if (_newBest) 'New best!'],
          onDone: () => Navigator.pop(context),
          secondaryLabel: 'Play again',
          onSecondary: () => Navigator.of(context).pushReplacement(
            appRoute<void>(
              QuizScreen(app: app, mode: mode, count: widget.count),
            ),
          ),
        ),
      );
    }

    final word = _questions[_index];
    final answered = _selected != null;
    return ActivityScaffold(
      title: _title,
      language: language,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'QUESTION ${_index + 1} / ${_questions.length}',
                style: TextStyle(
                  color: p.muted,
                  fontWeight: FontWeight.w900,
                  fontSize: 10,
                  letterSpacing: 1,
                ),
              ),
              Text(
                '$_score correct',
                style: const TextStyle(
                  color: Palette.success,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GradientBar(value: (_index + 1) / _questions.length),
          const SizedBox(height: 18),
          Expanded(
            child: ListView(
              children: [
                EnterTransition(
                  key: ValueKey('question-$_index'),
                  child: GlassCard(
                  radius: 28,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 26,
                  ),
                  child: Column(
                    children: [
                      Text(_prompt, style: TextStyle(color: p.muted)),
                      const SizedBox(height: 14),
                      if (mode == QuizMode.listening)
                        IconButton.filled(
                          onPressed: _speakCurrent,
                          iconSize: 40,
                          style: IconButton.styleFrom(
                            backgroundColor: Palette.violet,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(88, 88),
                          ),
                          icon: const Icon(Icons.volume_up_rounded),
                        )
                      else
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                mode == QuizMode.reverse
                                    ? word.english
                                    : word.target,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 38,
                                  color: p.ink,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -.8,
                                ),
                              ),
                            ),
                            if (mode == QuizMode.meaning)
                              IconButton(
                                onPressed: _speakCurrent,
                                icon: const Icon(
                                  Icons.volume_up_rounded,
                                  color: Palette.violet,
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
                ),
                const SizedBox(height: 16),
                for (var i = 0; i < _options[_index].length; i++)
                  Reveal(
                    key: ValueKey('option-$_index-$i'),
                    index: i,
                    child: _optionButton(_options[_index][i], p),
                  ),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    !answered
                        ? 'Pick the best answer.'
                        : (_selected == _answerOf(word)
                              ? 'Correct — well done! ✨'
                              : 'The answer is ${_answerOf(word)}.'),
                    style: TextStyle(color: p.muted, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _optionButton(String option, Palette p) {
    final word = _questions[_index];
    final isCorrect = option == _answerOf(word);
    final chosen = option == _selected;
    var background = p.dark ? p.card : Colors.white;
    var border = p.border;
    if (_selected != null && isCorrect) {
      background = Palette.success.withValues(alpha: .20);
      border = Palette.success;
    } else if (chosen) {
      background = Palette.danger.withValues(alpha: .20);
      border = Palette.danger;
    }
    final wrongPick = chosen && !isCorrect;
    final rightReveal = _selected != null && isCorrect;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Shake(
        trigger: wrongPick ? 1 : 0,
        child: Pop(
          trigger: rightReveal ? 1 : 0,
          child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: _selected == null ? () => _answer(option) : null,
          style: OutlinedButton.styleFrom(
            backgroundColor: background,
            disabledBackgroundColor: background,
            side: BorderSide(color: border, width: chosen || (_selected != null && isCorrect) ? 1.6 : 1),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: Text(
            option,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: p.ink,
              fontWeight: FontWeight.w800,
              fontSize: mode == QuizMode.reverse ? 19 : 15,
            ),
          ),
        ),
          ),
        ),
      ),
    );
  }
}
