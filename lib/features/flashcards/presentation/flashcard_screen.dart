import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../data/models.dart';
import '../../../services/app_controller.dart';
import '../../../services/progress_store.dart';

/// Flip-card practice over any deck of words.
class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({
    super.key,
    required this.app,
    required this.deck,
    required this.title,
  });
  final AppController app;
  final List<Word> deck;
  final String title;

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  final DateTime _startedAt = DateTime.now();
  final List<String> _learnedWords = [];
  int _index = 0;
  bool _revealed = false;
  bool _finished = false;
  bool _saved = false;
  bool _busy = false;

  AppController get app => widget.app;
  LearnLanguage get language => app.language!;
  Word get _word => widget.deck[_index];
  int get _total => widget.deck.length;

  @override
  void dispose() {
    // Leaving early still counts the time spent and the words already learned.
    if (!_saved && _learnedWords.isNotEmpty) {
      _saved = true;
      app.progress.record(
        minutes: ProgressStore.minutesSince(_startedAt),
        session: true,
      );
    }
    _flip.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    setState(() => _revealed = !_revealed);
    if (_revealed) {
      _flip.forward();
    } else {
      _flip.reverse();
    }
  }

  Future<void> _know() async {
    if (_busy) return; // ignore rapid double taps
    _busy = true;
    final word = _word.target;
    _learnedWords.add(word);
    await app.progress.record(xp: 5, words: [word], languageId: language.id);
    _busy = false;
    if (mounted) _next();
  }

  void _next() {
    if (_index >= _total - 1) {
      _complete();
      return;
    }
    _flip.value = 0;
    setState(() {
      _index++;
      _revealed = false;
    });
  }

  Future<void> _complete() async {
    if (mounted) setState(() => _finished = true);
    if (_saved) return;
    _saved = true;
    await app.progress.record(
      minutes: ProgressStore.minutesSince(_startedAt),
      session: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return ActivityScaffold(
      title: widget.title,
      language: language,
      child: _finished
          ? DonePanel(
              title: 'Lovely work!',
              subtitle:
                  'You marked ${_learnedWords.length} of $_total words as learned.',
              emoji: '🃏',
              chips: ['+${_learnedWords.length * 5} XP'],
              onDone: () => Navigator.pop(context),
            )
          : ListenableBuilder(
              listenable: app.progress,
              builder: (context, _) {
                final favorite = app.progress.isFavorite(language, _word);
                return Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Card ${_index + 1} of $_total',
                          style: TextStyle(color: p.muted, fontSize: 12),
                        ),
                        Text(
                          '${_learnedWords.length} learned ✓',
                          style: const TextStyle(
                            color: Palette.success,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    GradientBar(value: (_index + 1) / _total),
                    const Spacer(),
                    EnterTransition(
                      key: ValueKey('card-$_index'),
                      child: GestureDetector(
                      onTap: _toggleFlip,
                      child: AnimatedBuilder(
                        animation: _flip,
                        builder: (context, _) {
                          final t = Curves.easeInOut.transform(_flip.value);
                          final back = t > .5;
                          return Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, .0012)
                              ..rotateY(t * pi),
                            child: back
                                ? Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.identity()..rotateY(pi),
                                    child: _face(context, back: true),
                                  )
                                : _face(context, back: false),
                          );
                        },
                      ),
                    ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => app.speech.speak(_word, language),
                            icon: const Icon(Icons.volume_up_rounded),
                            label: const Text('Listen'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => app.progress.toggleFavorite(
                              language,
                              _word,
                            ),
                            icon: Icon(
                              favorite
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: Palette.amber,
                            ),
                            label: Text(favorite ? 'Saved' : 'Favourite'),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _next,
                            child: const Text('Skip'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: FilledButton.icon(
                            onPressed: _know,
                            icon: const Icon(Icons.check_rounded),
                            label: const Text('I learned it'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: _complete,
                      child: const Text('Finish session'),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _face(BuildContext context, {required bool back}) {
    final accent = accentFor(language.id);
    final category = categoryOf(_word);
    return Container(
      width: double.infinity,
      height: 300,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: back
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Palette.violet, accent],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(const Color(0xFF2A1F6B), accent, .45)!,
                  const Color(0xFF3B1F6B),
                ],
              ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: .35),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              back
                  ? 'ENGLISH MEANING'
                  : '${category.emoji}  ${language.name.toUpperCase()}',
              style: const TextStyle(
                color: Colors.white,
                letterSpacing: 1.2,
                fontSize: 10,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 22),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              back ? _word.english : _word.target,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                letterSpacing: -1,
                fontSize: 44,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            back ? 'Say it: ${_word.guide}' : _word.guide,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: back ? 1 : .7),
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            back ? 'Tap to flip back' : 'Tap the card to reveal the meaning',
            style: TextStyle(
              color: Colors.white.withValues(alpha: .6),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
