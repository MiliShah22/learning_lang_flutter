import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../data/models.dart';
import '../../../services/app_controller.dart';

/// Stats, weekly activity, topic mastery and achievements.
class ProgressTab extends StatelessWidget {
  const ProgressTab({super.key, required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    return AppListener(
      app: app,
      builder: (context) {
        final p = Palette.of(context);
        final language = app.language!;
        final progress = app.progress;
        final learnedKeys = progress.learnedKeys;
        final learned = progress.learnedCount(language);
        final badges = _badges(app);
        final unlocked = badges.where((b) => b.unlocked).length;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            Text(
              'Your progress',
              style: TextStyle(
                color: p.ink,
                fontSize: 27,
                fontWeight: FontWeight.w900,
                letterSpacing: -.8,
              ),
            ),
            const SizedBox(height: 14),
            Reveal(
              child: GlassCard(
                radius: 28,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Palette.violet.withValues(alpha: .40),
                    Palette.pink.withValues(alpha: .20),
                  ],
                ),
                child: Row(
                  children: [
                    ProgressRing(
                      value: progress.levelProgress,
                      size: 96,
                      stroke: 9,
                      colors: const [Colors.white, Color(0xFFFFC2E0)],
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${progress.level}',
                            style: TextStyle(
                              color: p.ink,
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              height: 1,
                            ),
                          ),
                          Text(
                            'LEVEL',
                            style: TextStyle(
                              color: p.muted,
                              fontSize: 9,
                              letterSpacing: 1,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            progress.levelTitle,
                            style: TextStyle(
                              color: p.ink,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${100 - progress.xpIntoLevel} XP to level ${progress.level + 1}',
                            style: TextStyle(color: p.muted, fontSize: 12),
                          ),
                          const SizedBox(height: 10),
                          Pill(
                            text: '${progress.totalXp} TOTAL XP',
                            color: Palette.amber,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Reveal(
              index: 1,
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.15,
                children: [
                  StatTile(
                    emoji: '🔥',
                    count: progress.streak,
                    label: 'Day streak',
                    tint: Palette.coral,
                  ),
                  StatTile(
                    emoji: '📚',
                    count: learned,
                    label: '${language.name} words',
                    tint: Palette.cyan,
                  ),
                  StatTile(
                    emoji: '⏱️',
                    count: progress.totalMinutes,
                    label: 'Minutes practised',
                    tint: Palette.violet,
                  ),
                  StatTile(
                    emoji: '🎯',
                    count: progress.totalSessions,
                    label: 'Activities done',
                    tint: Palette.success,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            SectionTitle(
              'This week',
              trailing: 'Goal ${progress.goalMinutes} min / day',
            ),
            const SizedBox(height: 12),
            GlassCard(child: WeeklyChart(progress: progress, height: 150)),
            const SizedBox(height: 26),
            SectionTitle('${language.name} mastery', trailing: '$learned / ${language.words.length}'),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                children: [
                  for (final category in wordCategories)
                    Builder(
                      builder: (context) {
                        final words = language.inCategory(category);
                        final done = words
                            .where((w) => learnedKeys.contains(language.keyOf(w)))
                            .length;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Text(
                                category.emoji,
                                style: const TextStyle(fontSize: 18),
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                width: 104,
                                child: Text(
                                  category.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.ink,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: GradientBar(
                                  value: words.isEmpty ? 0 : done / words.length,
                                  height: 7,
                                  gradient: done == words.length && words.isNotEmpty
                                      ? Palette.mint
                                      : Palette.brand,
                                ),
                              ),
                              SizedBox(
                                width: 44,
                                child: Text(
                                  '$done/${words.length}',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(color: p.muted, fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            SectionTitle('Achievements', trailing: '$unlocked / ${badges.length} unlocked'),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: badges.length,
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisExtent: MediaQuery.textScalerOf(context).scale(132),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemBuilder: (context, i) => _BadgeCard(badge: badges[i]),
            ),
          ],
        );
      },
    );
  }

  List<_Badge> _badges(AppController app) {
    final progress = app.progress;
    return [
      _Badge('🚀', 'First steps', 'Finish your first activity',
          progress.totalSessions >= 1),
      _Badge('🔥', 'On a roll', 'Reach a 3-day streak', progress.streak >= 3),
      _Badge('🗓️', 'Week warrior', 'Reach a 7-day streak', progress.streak >= 7),
      _Badge('📚', 'Word collector', 'Learn 25 words in total',
          progress.learnedKeys.length >= 25),
      _Badge('🌍', 'Globetrotter', 'Learn words in 3 languages',
          progress.languagesStarted >= 3),
      _Badge('⭐', 'XP hunter', 'Earn 500 XP', progress.totalXp >= 500),
      _Badge('🎯', 'Goal getter', 'Hit today’s daily goal',
          progress.todayMinutes >= progress.goalMinutes),
      _Badge('🧀', 'Cheese master', 'Score 15 in Mouse & Cheese',
          progress.bestWithPrefix('mouse_') >= 15),
    ];
  }
}

class _Badge {
  const _Badge(this.emoji, this.title, this.description, this.unlocked);
  final String emoji;
  final String title;
  final String description;
  final bool unlocked;
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({required this.badge});
  final _Badge badge;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Opacity(
      opacity: badge.unlocked ? 1 : .5,
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        radius: 22,
        borderColor: badge.unlocked ? Palette.amber.withValues(alpha: .6) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  badge.unlocked ? badge.emoji : '🔒',
                  style: const TextStyle(fontSize: 26),
                ),
                const Spacer(),
                if (badge.unlocked)
                  const Icon(
                    Icons.verified_rounded,
                    color: Palette.amber,
                    size: 18,
                  ),
              ],
            ),
            const Spacer(),
            Text(
              badge.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: p.ink,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              badge.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.muted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
