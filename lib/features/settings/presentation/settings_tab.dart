import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_info.dart';
import '../../../core/navigation/app_route.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../data/languages.dart';
import '../../../services/app_controller.dart';
import '../../language/presentation/language_picker_screen.dart';
import '../../profile/presentation/profile_picker_screen.dart';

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
    final confirmed = await showConfirmDialog(
      context,
      title: 'Reset all progress?',
      message:
          'This clears your XP, streak, learned words, favourites and best '
          'scores on this device. Your settings are kept.',
      confirmLabel: 'Reset',
      destructive: true,
    );
    if (confirmed) {
      await app.progress.resetProgress();
      if (mounted) showToast(context, 'Progress reset. Fresh start! 🌱');
    }
  }

  void _showInfo(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(body)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return AppListener(
      app: app,
      builder: (context) {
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
                    onPressed: () => pushPage<void>(
                      context,
                      ProfilePickerScreen(app: app, canPop: true),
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
                    onPressed: () => pushPage<void>(context, LanguagePickerScreen(app: app)),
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
                  style: appSegmentedStyle(p),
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
                    AppChoiceChip(
                      label: '$minutes min',
                      selected: progress.goalMinutes == minutes,
                      onSelected: () => progress.setSetting('goal', minutes),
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
            const SizedBox(height: 14),
            _Group(
              title: 'About',
              child: Column(
                children: [
                  _InfoRow(
                    label: 'Version',
                    value: '${AppInfo.version} (${AppInfo.build})',
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    label: 'Languages',
                    value: '${learningLanguages.length}',
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _showInfo(
                        'Privacy & terms',
                        AppInfo.privacySummary,
                      ),
                      icon: const Icon(Icons.privacy_tip_outlined),
                      label: const Text('Privacy & terms'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Center(
              child: Text(
                '${AppInfo.name} ${AppInfo.version}',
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      children: [
        Text(label, style: TextStyle(color: p.muted)),
        const Spacer(),
        Text(
          value,
          style: TextStyle(color: p.ink, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
