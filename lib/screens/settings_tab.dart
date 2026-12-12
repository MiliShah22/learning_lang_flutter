import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/languages.dart';
import '../services/app_controller.dart';
import 'language_picker.dart';
import 'profile_picker.dart';

/// Theme, daily goal, voice speed, language and data controls.
class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key, required this.app});
  final AppController app;

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  late double _rate = widget.app.progress.speechRate;

  AppController get app => widget.app;

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset all progress?'),
        content: const Text(
          'This clears your XP, streak, learned words, favourites and best '
          'scores on this device. Your settings are kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Palette.danger,
              minimumSize: const Size(0, 44),
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await app.progress.resetProgress();
      if (mounted) showToast(context, 'Progress reset. Fresh start! 🌱');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([app, app.progress]),
      builder: (context, _) {
        final language = app.language!;
        final progress = app.progress;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            Text(
              'Settings',
              style: TextStyle(
                color: p.ink,
                fontSize: 27,
                fontWeight: FontWeight.w900,
                letterSpacing: -.8,
              ),
            ),
            const SizedBox(height: 16),
            _Group(
              title: 'Learner profile',
              child: Row(
                children: [
                  Text(
                    app.activeProfile?.emoji ?? '🙂',
                    style: const TextStyle(fontSize: 34),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          app.activeProfile?.name ?? 'Learner',
                          style: TextStyle(
                            color: p.ink,
                            fontWeight: FontWeight.w900,
                            fontSize: 17,
                          ),
                        ),
                        Text(
                          '${app.profiles.length} on this device · progress saved per learner',
                          style: TextStyle(color: p.muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ProfilePickerScreen(app: app, canPop: true),
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                    ),
                    child: const Text('Switch'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _Group(
              title: 'Learning language',
              child: Row(
                children: [
                  Text(language.flag, style: const TextStyle(fontSize: 34)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          language.name,
                          style: TextStyle(
                            color: p.ink,
                            fontWeight: FontWeight.w900,
                            fontSize: 17,
                          ),
                        ),
                        Text(
                          '${language.nativeName} · ${learningLanguages.length} available',
                          style: TextStyle(color: p.muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => LanguagePickerScreen(app: app),
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                    ),
                    child: const Text('Change'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _Group(
              title: 'Appearance',
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: 'system',
                      icon: Icon(Icons.brightness_auto_rounded),
                      label: Text('Auto'),
                    ),
                    ButtonSegment(
                      value: 'light',
                      icon: Icon(Icons.light_mode_rounded),
                      label: Text('Light'),
                    ),
                    ButtonSegment(
                      value: 'dark',
                      icon: Icon(Icons.dark_mode_rounded),
                      label: Text('Dark'),
                    ),
                  ],
                  selected: {progress.themeMode},
                  style: SegmentedButton.styleFrom(
                    foregroundColor: p.muted,
                    selectedForegroundColor: Colors.white,
                    selectedBackgroundColor: Palette.violet,
                    side: BorderSide(color: p.border),
                  ),
                  onSelectionChanged: (s) =>
                      progress.setSetting('theme', s.first),
                ),
              ),
            ),
            const SizedBox(height: 14),
            _Group(
              title: 'Daily goal',
              subtitle: 'Minutes of practice you’d like to do each day.',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final minutes in const [5, 10, 15, 20, 30])
                    ChoiceChip(
                      label: Text('$minutes min'),
                      selected: progress.goalMinutes == minutes,
                      showCheckmark: false,
                      onSelected: (_) => progress.setSetting('goal', minutes),
                      backgroundColor: p.card,
                      selectedColor: Palette.violet.withValues(alpha: .30),
                      side: BorderSide(
                        color: progress.goalMinutes == minutes
                            ? Palette.violet
                            : p.border,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      labelStyle: TextStyle(
                        color: p.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _Group(
              title: 'Voice speed',
              subtitle: 'How fast the pronunciation is spoken.',
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.hearing_rounded, color: p.muted, size: 20),
                      Expanded(
                        child: Slider(
                          min: .2,
                          max: .7,
                          divisions: 10,
                          value: _rate.clamp(.2, .7).toDouble(),
                          onChanged: (v) {
                            setState(() => _rate = v);
                            app.speech.rate = v;
                          },
                          onChangeEnd: (v) => progress.setSetting('rate', v),
                        ),
                      ),
                      Icon(Icons.bolt_rounded, color: p.muted, size: 20),
                    ],
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          app.speech.speak(language.words.first, language),
                      icon: const Icon(Icons.volume_up_rounded),
                      label: Text('Test “${language.words.first.target}”'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _Group(
              title: 'Your data',
              subtitle:
                  'Progress is stored on this device only. Clearing app data also clears it.',
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _confirmReset,
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Reset all progress'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Palette.danger,
                    side: BorderSide(color: Palette.danger.withValues(alpha: .5)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Center(
              child: Text(
                'Bonjour Club 2.1 · ${learningLanguages.length} languages',
                style: TextStyle(color: p.muted, fontSize: 11),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.child, this.subtitle});
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return GlassCard(
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              color: p.muted,
              fontSize: 10,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, style: TextStyle(color: p.muted, fontSize: 12)),
          ],
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
