import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../data/languages.dart';
import '../../../services/app_controller.dart';

/// First-launch picker, also reused (pushed) to switch language later.
class LanguagePickerScreen extends StatelessWidget {
  const LanguagePickerScreen({super.key, required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final current = app.language;
    final canPop = current != null;
    return Scaffold(
      body: Backdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (canPop)
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.arrow_back_rounded),
                          )
                        else ...[
                          const GradientBadge(
                            gradient: Palette.brand,
                            icon: Icons.auto_awesome_rounded,
                            size: 44,
                          ),
                          const SizedBox(width: 11),
                          Text(
                            'bonjour club',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                              color: p.ink,
                              letterSpacing: -.4,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 22),
                    const Pill(text: 'YOUR NEXT ADVENTURE'),
                    const SizedBox(height: 12),
                    Text(
                      'Which language\nshall we learn?',
                      style: TextStyle(
                        fontSize: 36,
                        height: 1.06,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.3,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${learningLanguages.length} languages · words, games and pronunciation tuned to your pick. '
                      'Switch any time — your progress is kept.',
                      style: TextStyle(color: p.muted, height: 1.45),
                    ),
                    const SizedBox(height: 18),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.only(bottom: 14),
                        itemCount: learningLanguages.length,
                        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 240,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: MediaQuery.textScalerOf(
                          context,
                        ).scale(124),
                      ),
                        itemBuilder: (context, index) {
                          final language = learningLanguages[index];
                          final selected = current?.id == language.id;
                          final accent = accentFor(language.id);
                          return Reveal(
                            index: index ~/ 2,
                            child: GlassCard(
                              padding: const EdgeInsets.all(14),
                              radius: 22,
                              borderColor: selected ? accent : null,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  accent.withValues(alpha: selected ? .30 : .16),
                                  accent.withValues(alpha: .04),
                                ],
                              ),
                              onTap: () async {
                                await app.setLanguage(language);
                                if (canPop && context.mounted) {
                                  Navigator.of(context).pop();
                                }
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        language.flag,
                                        style: const TextStyle(fontSize: 28),
                                      ),
                                      const Spacer(),
                                      if (selected)
                                        Icon(
                                          Icons.check_circle_rounded,
                                          color: accent,
                                          size: 20,
                                        ),
                                    ],
                                  ),
                                  const Spacer(),
                                  Text(
                                    language.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: p.ink,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    '${language.nativeName} · ${language.greeting}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: p.muted,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
