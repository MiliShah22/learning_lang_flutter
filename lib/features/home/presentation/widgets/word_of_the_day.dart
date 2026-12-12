import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../../services/app_controller.dart';

class WordOfTheDay extends StatelessWidget {
  const WordOfTheDay({super.key, required this.app});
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
