import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../core/widgets.dart';
import '../services/app_controller.dart';

const _avatars = ['🙂', '😎', '🦊', '🐼', '🦁', '🐸', '🦄', '🐙', '🌸', '🚀', '⭐', '🍕'];

/// "Who's learning?" — pick, add or delete learner profiles.
/// Shown at launch when nobody is signed in, or pushed from Settings.
class ProfilePickerScreen extends StatelessWidget {
  const ProfilePickerScreen({super.key, required this.app, this.canPop = false});
  final AppController app;
  final bool canPop;

  Future<void> _add(BuildContext context) async {
    final created = await showCreateProfileDialog(context, app);
    if (created && canPop && context.mounted) Navigator.of(context).pop();
  }

  Future<void> _delete(BuildContext context, Profile profile) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${profile.name}?'),
        content: const Text(
          'This permanently removes this profile’s XP, streak, learned words, '
          'favourites and settings from this device.',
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final wasActive = app.activeProfile?.id == profile.id;
    await app.deleteProfile(profile);
    if (wasActive && canPop && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Scaffold(
      body: Backdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListenableBuilder(
                listenable: app,
                builder: (context, _) {
                  final profiles = app.profiles;
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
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
                      const SizedBox(height: 24),
                      Text(
                        profiles.isEmpty ? 'Welcome!\nWho’s learning?' : 'Who’s learning?',
                        style: TextStyle(
                          fontSize: 34,
                          height: 1.08,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.2,
                          color: p.ink,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Each learner has their own progress, streak, favourites and language.',
                        style: TextStyle(color: p.muted, height: 1.4),
                      ),
                      const SizedBox(height: 20),
                      for (final profile in profiles)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GlassCard(
                            radius: 22,
                            borderColor: app.activeProfile?.id == profile.id
                                ? Palette.violet
                                : null,
                            onTap: () async {
                              await app.selectProfile(profile);
                              if (canPop && context.mounted) {
                                Navigator.of(context).pop();
                              }
                            },
                            child: Row(
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: Palette.violet.withValues(alpha: .18),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    profile.emoji,
                                    style: const TextStyle(fontSize: 26),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        profile.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: p.ink,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      if (app.activeProfile?.id == profile.id)
                                        const Text(
                                          'Current profile',
                                          style: TextStyle(
                                            color: Palette.success,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Delete profile',
                                  onPressed: () => _delete(context, profile),
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: p.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      GlassCard(
                        radius: 22,
                        color: Palette.violet.withValues(alpha: .14),
                        borderColor: Palette.violet.withValues(alpha: .5),
                        onTap: () => _add(context),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_rounded, color: Palette.violet),
                            const SizedBox(width: 8),
                            Text(
                              'Add a new learner',
                              style: TextStyle(
                                color: p.ink,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks for a name + avatar, creates and activates the profile.
/// Returns true when a profile was created.
Future<bool> showCreateProfileDialog(
  BuildContext context,
  AppController app,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => _CreateProfileDialog(app: app),
  );
  return result == true;
}

class _CreateProfileDialog extends StatefulWidget {
  const _CreateProfileDialog({required this.app});
  final AppController app;

  @override
  State<_CreateProfileDialog> createState() => _CreateProfileDialogState();
}

class _CreateProfileDialogState extends State<_CreateProfileDialog> {
  final _name = TextEditingController();
  String _emoji = _avatars.first;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    await widget.app.createProfile(_name.text, _emoji);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return AlertDialog(
      title: const Text('New learner'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              maxLength: 20,
              textCapitalization: TextCapitalization.words,
              style: TextStyle(color: p.ink),
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _create(),
            ),
            const SizedBox(height: 10),
            Text('Pick an avatar', style: TextStyle(color: p.muted, fontSize: 12)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in _avatars)
                  GestureDetector(
                    onTap: () => setState(() => _emoji = e),
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _emoji == e
                            ? Palette.violet.withValues(alpha: .25)
                            : p.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _emoji == e ? Palette.violet : p.border,
                          width: _emoji == e ? 2 : 1,
                        ),
                      ),
                      child: Text(e, style: const TextStyle(fontSize: 22)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _create,
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          child: const Text('Create'),
        ),
      ],
    );
  }
}
