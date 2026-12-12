import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_route.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../data/models.dart';
import '../../../services/app_controller.dart';
import '../../library/presentation/category_sheet.dart';
import 'widgets/home_header.dart';
import 'widgets/home_hero.dart';
import 'widgets/option_tile.dart';
import 'widgets/practice_card.dart';
import 'widgets/word_of_the_day.dart';
import '../../flashcards/presentation/flashcard_screen.dart';
import '../../match/presentation/match_screen.dart';
import '../../mouse_game/presentation/mouse_game_screen.dart';
import '../../quiz/presentation/quiz_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key, required this.app});
  final AppController app;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  int? _open;
  int _quizCount = 5;

  AppController get app => widget.app;

  Future<void> _push(Widget page) => pushPage<void>(context, page);

  void _toggle(int index) => setState(() => _open = _open == index ? null : index);

  List<Word> _pick(List<Word> words, int count) =>
      ([...words]..shuffle()).take(count).toList();

  List<Word> _newDeck() {
    final language = app.language!;
    final fresh = _pick(app.progress.unlearnedWords(language), 10);
    if (fresh.length >= 10) return fresh;
    final extra = _pick(app.progress.learnedWords(language), 10 - fresh.length);
    return [...fresh, ...extra];
  }

  void _openDeck(String title, List<Word> deck, {String? emptyMessage}) {
    if (deck.isEmpty) {
      showToast(context, emptyMessage ?? 'Nothing here yet.');
      return;
    }
    _push(FlashcardScreen(app: app, deck: deck, title: title));
  }

  @override
  Widget build(BuildContext context) {
    return AppListener(
      app: app,
      builder: (context) {
        final language = app.language!;
        final progress = app.progress;
        final p = Palette.of(context);
        final learned = progress.learnedWords(language);
        final favorites = progress.favoriteWords(language);

        String? quizBest(QuizMode mode) {
          final v = progress.best('quiz_${mode.name}_$_quizCount');
          return v == 0 ? null : 'Best $v/$_quizCount';
        }

        String? matchBest(int pairs) {
          final v = progress.best('match_$pairs');
          return v == 0 ? null : 'Best $v%';
        }

        String? mouseBest(MouseSpeed speed) {
          final v = progress.best('mouse_${speed.key}');
          return v == 0 ? null : '🧀 $v';
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            HomeHeader(app: app),
            const SizedBox(height: 18),
            Reveal(child: HomeHero(app: app)),
            const SizedBox(height: 14),
            Reveal(
              index: 1,
              child: SizedBox(
                height: MediaQuery.textScalerOf(context).scale(178),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 11,
                      child: GlassCard(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ProgressRing(
                              value: progress.goalProgress,
                              size: 106,
                              stroke: 10,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${min(progress.todayMinutes, progress.goalMinutes)}',
                                    style: TextStyle(
                                      color: p.ink,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900,
                                      height: 1,
                                    ),
                                  ),
                                  Text(
                                    'of ${progress.goalMinutes} min',
                                    style: TextStyle(
                                      color: p.muted,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              progress.goalProgress >= 1
                                  ? 'Goal complete 🎉'
                                  : 'Daily goal',
                              style: TextStyle(
                                color: p.ink,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 10,
                      child: Column(
                        children: [
                          Expanded(
                            child: StatTile(
                              emoji: '⭐',
                              count: progress.totalXp,
                              label: 'Total XP',
                              tint: Palette.amber,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: StatTile(
                              emoji: '📚',
                              value:
                                  '${learned.length}/${language.words.length}',
                              label: 'Words learned',
                              tint: Palette.cyan,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Reveal(index: 2, child: WordOfTheDay(app: app)),
            const SizedBox(height: 26),
            const SectionTitle('Pick your practice', trailing: 'Tap a card for options'),
            const SizedBox(height: 12),
            PracticeCard(
              gradient: Palette.brand,
              emoji: '🃏',
              title: 'Word cards',
              subtitle: 'Flip, listen, remember',
              tag: 'LEARN',
              open: _open == 0,
              onToggle: () => _toggle(0),
              children: [
                OptionTile(
                  emoji: '🌱',
                  title: 'Learn new words',
                  subtitle: '10 words you haven’t mastered yet',
                  trailing: '${progress.unlearnedWords(language).length} left',
                  onTap: () => _openDeck('New words', _newDeck()),
                ),
                OptionTile(
                  emoji: '🔁',
                  title: 'Review learned',
                  subtitle: 'Refresh words you already know',
                  trailing: '${learned.length} words',
                  onTap: () => _openDeck(
                    'Review',
                    _pick(learned, 10),
                    emptyMessage: 'Mark a few words as learned first.',
                  ),
                ),
                OptionTile(
                  emoji: '⭐',
                  title: 'My favourites',
                  subtitle: 'Words you starred',
                  trailing: '${favorites.length} saved',
                  onTap: () => _openDeck(
                    'Favourites',
                    ([...favorites]..shuffle()),
                    emptyMessage: 'Star a word in the Library to save it.',
                  ),
                ),
                OptionTile(
                  emoji: '🎲',
                  title: 'Surprise me',
                  subtitle: 'A random mix of 10 words',
                  onTap: () => _openDeck('Surprise', _pick(language.words, 10)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            PracticeCard(
              gradient: Palette.berry,
              emoji: '🧠',
              title: 'Mini quiz',
              subtitle: 'Check what sticks',
              tag: 'TEST',
              open: _open == 1,
              onToggle: () => _toggle(1),
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: 5, label: Text('5 questions')),
                      ButtonSegment(value: 10, label: Text('10 questions')),
                    ],
                    selected: {_quizCount},
                    style: appSegmentedStyle(p),
                    onSelectionChanged: (s) =>
                        setState(() => _quizCount = s.first),
                  ),
                ),
                OptionTile(
                  emoji: '🔤',
                  title: 'Meaning',
                  subtitle: 'See the word, pick the English',
                  trailing: quizBest(QuizMode.meaning),
                  onTap: () => _push(
                    QuizScreen(app: app, mode: QuizMode.meaning, count: _quizCount),
                  ),
                ),
                OptionTile(
                  emoji: '🔄',
                  title: 'Reverse',
                  subtitle: 'See the English, pick the word',
                  trailing: quizBest(QuizMode.reverse),
                  onTap: () => _push(
                    QuizScreen(app: app, mode: QuizMode.reverse, count: _quizCount),
                  ),
                ),
                OptionTile(
                  emoji: '🎧',
                  title: 'Listening',
                  subtitle: 'Hear the word, pick the meaning',
                  trailing: quizBest(QuizMode.listening),
                  onTap: () => _push(
                    QuizScreen(
                      app: app,
                      mode: QuizMode.listening,
                      count: _quizCount,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            PracticeCard(
              gradient: Palette.mint,
              emoji: '🧩',
              title: 'Match pairs',
              subtitle: 'Connect words & meanings',
              tag: 'PUZZLE',
              open: _open == 2,
              onToggle: () => _toggle(2),
              children: [
                for (final level in const [
                  (4, '🌿', 'Easy', '4 pairs · relaxed'),
                  (6, '🔥', 'Medium', '6 pairs · classic'),
                  (8, '🚀', 'Hard', '8 pairs · brain burner'),
                ])
                  OptionTile(
                    emoji: level.$2,
                    title: level.$3,
                    subtitle: level.$4,
                    trailing: matchBest(level.$1),
                    onTap: () => _push(MatchScreen(app: app, pairs: level.$1)),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            PracticeCard(
              gradient: Palette.sunset,
              emoji: '🐭',
              title: 'Mouse & cheese',
              subtitle: 'Play and hear new words',
              tag: 'ARCADE',
              open: _open == 3,
              onToggle: () => _toggle(3),
              children: [
                for (final speed in MouseSpeed.values)
                  OptionTile(
                    emoji: speed.emoji,
                    title: speed.label,
                    subtitle: speed.description,
                    trailing: mouseBest(speed),
                    onTap: () => _push(MouseGameScreen(app: app, speed: speed)),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            const SectionTitle('Topics', trailing: 'Practice by theme'),
            const SizedBox(height: 12),
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(122),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: wordCategories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final category = wordCategories[index];
                  final words = language.inCategory(category);
                  final keys = progress.learnedKeys;
                  final done = words
                      .where((w) => keys.contains(language.keyOf(w)))
                      .length;
                  return SizedBox(
                    width: 150,
                    child: GlassCard(
                      padding: const EdgeInsets.all(14),
                      radius: 22,
                      onTap: () => showCategorySheet(context, app, category),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category.emoji,
                            style: const TextStyle(fontSize: 26),
                          ),
                          const Spacer(),
                          Text(
                            category.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.ink,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$done / ${words.length} learned',
                            style: TextStyle(color: p.muted, fontSize: 10),
                          ),
                          const SizedBox(height: 7),
                          GradientBar(
                            value: words.isEmpty ? 0 : done / words.length,
                            height: 5,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 28),
            SectionTitle(
              'This week',
              trailing:
                  '${progress.lastDays(7).fold<int>(0, (s, d) => s + d.minutes)} min total',
            ),
            const SizedBox(height: 12),
            GlassCard(child: WeeklyChart(progress: progress)),
            const SizedBox(height: 22),
            Center(
              child: Text(
                'A little practice, a lot of progress ✨',
                style: TextStyle(color: p.muted, fontSize: 11),
              ),
            ),
          ],
        );
      },
    );
  }
}
