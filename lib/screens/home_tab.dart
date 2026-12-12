import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/models.dart';
import '../services/app_controller.dart';
import 'category_sheet.dart';
import 'flashcards.dart';
import 'language_picker.dart';
import 'match_game.dart';
import 'mouse_game.dart';
import 'quiz.dart';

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

  Future<void> _push(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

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
    return ListenableBuilder(
      listenable: Listenable.merge([app, app.progress]),
      builder: (context, _) {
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
            _Header(app: app),
            const SizedBox(height: 18),
            Reveal(child: _Hero(app: app)),
            const SizedBox(height: 14),
            Reveal(
              index: 1,
              child: SizedBox(
                height: 178,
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
                              value: '${progress.totalXp}',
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
            Reveal(index: 2, child: _WordOfTheDay(app: app)),
            const SizedBox(height: 26),
            const SectionTitle('Pick your practice', trailing: 'Tap a card for options'),
            const SizedBox(height: 12),
            _PracticeCard(
              gradient: Palette.brand,
              emoji: '🃏',
              title: 'Word cards',
              subtitle: 'Flip, listen, remember',
              tag: 'LEARN',
              open: _open == 0,
              onToggle: () => _toggle(0),
              children: [
                _OptionTile(
                  emoji: '🌱',
                  title: 'Learn new words',
                  subtitle: '10 words you haven’t mastered yet',
                  trailing: '${progress.unlearnedWords(language).length} left',
                  onTap: () => _openDeck('New words', _newDeck()),
                ),
                _OptionTile(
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
                _OptionTile(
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
                _OptionTile(
                  emoji: '🎲',
                  title: 'Surprise me',
                  subtitle: 'A random mix of 10 words',
                  onTap: () => _openDeck('Surprise', _pick(language.words, 10)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _PracticeCard(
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
                    style: _segmentStyle(p),
                    onSelectionChanged: (s) =>
                        setState(() => _quizCount = s.first),
                  ),
                ),
                _OptionTile(
                  emoji: '🔤',
                  title: 'Meaning',
                  subtitle: 'See the word, pick the English',
                  trailing: quizBest(QuizMode.meaning),
                  onTap: () => _push(
                    QuizScreen(app: app, mode: QuizMode.meaning, count: _quizCount),
                  ),
                ),
                _OptionTile(
                  emoji: '🔄',
                  title: 'Reverse',
                  subtitle: 'See the English, pick the word',
                  trailing: quizBest(QuizMode.reverse),
                  onTap: () => _push(
                    QuizScreen(app: app, mode: QuizMode.reverse, count: _quizCount),
                  ),
                ),
                _OptionTile(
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
            _PracticeCard(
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
                  _OptionTile(
                    emoji: level.$2,
                    title: level.$3,
                    subtitle: level.$4,
                    trailing: matchBest(level.$1),
                    onTap: () => _push(MatchScreen(app: app, pairs: level.$1)),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _PracticeCard(
              gradient: Palette.sunset,
              emoji: '🐭',
              title: 'Mouse & cheese',
              subtitle: 'Play and hear new words',
              tag: 'ARCADE',
              open: _open == 3,
              onToggle: () => _toggle(3),
              children: [
                for (final speed in MouseSpeed.values)
                  _OptionTile(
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
              height: 122,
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

ButtonStyle _segmentStyle(Palette p) => SegmentedButton.styleFrom(
  foregroundColor: p.muted,
  selectedForegroundColor: Colors.white,
  selectedBackgroundColor: Palette.violet,
  side: BorderSide(color: p.border),
  textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
);

// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final language = app.language!;
    final streak = app.progress.streak;
    return Row(
      children: [
        const GradientBadge(
          gradient: Palette.brand,
          icon: Icons.auto_awesome_rounded,
          size: 42,
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'bonjour club',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 19,
                  color: p.ink,
                  letterSpacing: -.4,
                ),
              ),
              Text(
                '${app.activeProfile?.emoji ?? ''} ${app.activeProfile?.name ?? ''} · ${language.name}',
                style: TextStyle(color: p.muted, fontSize: 11),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            color: Palette.amber.withValues(alpha: .16),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Palette.amber.withValues(alpha: .4)),
          ),
          child: Text(
            '🔥 $streak',
            style: TextStyle(
              color: p.ink,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Tooltip(
          message: 'Change learning language',
          child: GlassCard(
            padding: const EdgeInsets.all(8),
            radius: 16,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => LanguagePickerScreen(app: app),
              ),
            ),
            child: Text(language.flag, style: const TextStyle(fontSize: 22)),
          ),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    final language = app.language!;
    final progress = app.progress;
    final accent = accentFor(language.id);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Palette.violet, Color.lerp(Palette.violet, accent, .75)!],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Palette.violet.withValues(alpha: .35),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -50,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .09),
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 6,
            child: Text(
              language.flag,
              style: TextStyle(
                fontSize: 68,
                color: Colors.white.withValues(alpha: .95),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'LEVEL ${progress.level} · ${progress.levelTitle.toUpperCase()}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      letterSpacing: .8,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  language.greeting,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 31,
                    fontWeight: FontWeight.w900,
                    height: 1.05,
                    letterSpacing: -.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ready for some ${language.name}?',
                  style: const TextStyle(
                    color: Color(0xFFEDE9FF),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 18),
                FractionallySizedBox(
                  widthFactor: .62,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GradientBar(
                        value: progress.levelProgress,
                        height: 7,
                        gradient: const LinearGradient(
                          colors: [Colors.white, Color(0xFFFFE4F1)],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${progress.xpIntoLevel}/100 XP to level ${progress.level + 1}',
                        style: const TextStyle(
                          color: Color(0xFFEDE9FF),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WordOfTheDay extends StatelessWidget {
  const _WordOfTheDay({required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final language = app.language!;
    final now = DateTime.now();
    final dayNumber = DateTime(now.year, now.month, now.day)
        .difference(DateTime(2024))
        .inDays;
    final word = language.words[dayNumber % language.words.length];
    final favorite = app.progress.isFavorite(language, word);
    return GlassCard(
      radius: 26,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Pill(text: 'WORD OF THE DAY', color: Palette.pink),
                const SizedBox(height: 10),
                Text(
                  word.target,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.ink,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -.8,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${word.guide}  ·  ${word.english}',
                  style: TextStyle(
                    color: accentFor(language.id),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            children: [
              IconButton.filled(
                tooltip: 'Listen',
                onPressed: () => app.speech.speak(word, language),
                icon: const Icon(Icons.volume_up_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: Palette.violet,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(48, 48),
                ),
              ),
              const SizedBox(height: 6),
              IconButton(
                tooltip: favorite ? 'Remove from favourites' : 'Add to favourites',
                onPressed: () => app.progress.toggleFavorite(language, word),
                icon: Icon(
                  favorite ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: Palette.amber,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PracticeCard extends StatelessWidget {
  const _PracticeCard({
    required this.gradient,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.open,
    required this.onToggle,
    required this.children,
  });
  final Gradient gradient;
  final String emoji;
  final String title;
  final String subtitle;
  final String tag;
  final bool open;
  final VoidCallback onToggle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GlassCard(
      padding: EdgeInsets.zero,
      radius: 26,
      borderColor: open ? Palette.violet.withValues(alpha: .65) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(26),
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    GradientBadge(gradient: gradient, emoji: emoji, size: 50),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              color: p.ink,
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                              letterSpacing: -.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: TextStyle(color: p.muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Pill(text: tag),
                    const SizedBox(width: 4),
                    AnimatedRotation(
                      turns: open ? .5 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: p.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: open
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
                    ),
                  )
                : const SizedBox(width: double.infinity, height: 0),
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });
  final String emoji;
  final String title;
  final String subtitle;
  final String? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final radius = BorderRadius.circular(18);
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: Palette.violet.withValues(alpha: p.dark ? .10 : .07),
        borderRadius: radius,
        border: Border.all(color: Palette.violet.withValues(alpha: .18)),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            child: Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: p.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(color: p.muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 6),
                  Pill(text: trailing!, color: Palette.cyan),
                ],
                Icon(Icons.chevron_right_rounded, color: p.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
