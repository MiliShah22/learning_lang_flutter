import 'package:material_ui/material_ui.dart';
import '../../../../core/navigation/app_route.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../../services/app_controller.dart';
import '../../../language/presentation/language_picker_screen.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.app});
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
        Pulse(
          enabled: streak > 0,
          scale: 1.07,
          child: Container(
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
        ),
        const SizedBox(width: 8),
        Tooltip(
          message: 'Change learning language',
          child: GlassCard(
            padding: const EdgeInsets.all(8),
            radius: 16,
            onTap: () => pushPage<void>(context, LanguagePickerScreen(app: app)),
            child: Text(language.flag, style: const TextStyle(fontSize: 22)),
          ),
        ),
      ],
    );
  }
}
