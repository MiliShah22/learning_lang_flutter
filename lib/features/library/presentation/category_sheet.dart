import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_route.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../data/models.dart';
import '../../../services/app_controller.dart';
import '../../flashcards/presentation/flashcard_screen.dart';
import 'library_tab.dart';

/// Bottom sheet listing the words of one topic, with a practice shortcut.
Future<void> showCategorySheet(
  BuildContext context,
  AppController app,
  WordCategory category,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _CategorySheet(app: app, category: category),
  );
}

class _CategorySheet extends StatelessWidget {
  const _CategorySheet({required this.app, required this.category});
  final AppController app;
  final WordCategory category;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final language = app.language!;
    final words = language.inCategory(category);
    final maxHeight = MediaQuery.of(context).size.height * .82;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: ListenableBuilder(
        listenable: app.progress,
        builder: (context, _) {
          final done = words.where((w) => app.progress.isLearned(language, w));
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
                child: Row(
                  children: [
                    GradientBadge(
                      gradient: Palette.brand,
                      emoji: category.emoji,
                      size: 50,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category.name,
                            style: TextStyle(
                              color: p.ink,
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -.4,
                            ),
                          ),
                          Text(
                            '${done.length} of ${words.length} learned in ${language.name}',
                            style: TextStyle(color: p.muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  itemCount: words.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) =>
                      WordRow(app: app, word: words[i]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: words.isEmpty
                        ? null
                        : () {
                            final navigator = Navigator.of(context);
                            navigator.pop();
                            navigator.push(
                              appRoute<void>(
                                FlashcardScreen(
                                  app: app,
                                  deck: ([...words]..shuffle()),
                                  title: category.name,
                                ),
                              ),
                            );
                          },
                    icon: const Icon(Icons.style_rounded),
                    label: Text('Practice ${category.name.toLowerCase()}'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
