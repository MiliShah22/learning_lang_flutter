import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../../services/app_controller.dart';

class HomeHero extends StatelessWidget {
  const HomeHero({super.key, required this.app});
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
