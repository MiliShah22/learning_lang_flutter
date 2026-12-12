import 'package:material_ui/material_ui.dart';

import 'core/constants/app_info.dart';
import 'core/navigation/app_route.dart';
import 'core/navigation/not_found_screen.dart';
import 'core/theme/theme.dart';
import 'features/language/presentation/language_picker_screen.dart';
import 'features/profile/presentation/profile_picker_screen.dart';
import 'features/shell/presentation/home_shell.dart';
import 'features/splash/presentation/splash_screen.dart';
import 'services/app_controller.dart';
import 'shared/widgets/widgets.dart';

enum _BootStatus { loading, ready, failed }

/// Root widget: boots the app (splash → error/retry), then routes between
/// profile picker, language picker and the main shell based on app state.
class BonjourClubApp extends StatefulWidget {
  const BonjourClubApp({super.key, required this.app});
  final AppController app;

  @override
  State<BonjourClubApp> createState() => _BonjourClubAppState();
}

class _BonjourClubAppState extends State<BonjourClubApp> {
  _BootStatus _status = _BootStatus.loading;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    if (_status != _BootStatus.loading) {
      setState(() => _status = _BootStatus.loading);
    }
    try {
      await widget.app.init();
      if (mounted) setState(() => _status = _BootStatus.ready);
    } catch (error) {
      debugPrint('Start-up failed: $error');
      if (mounted) setState(() => _status = _BootStatus.failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    if (_status != _BootStatus.ready) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: AppInfo.name,
        themeMode: ThemeMode.dark,
        theme: lightTheme,
        darkTheme: darkTheme,
        home: SplashScreen(
          failed: _status == _BootStatus.failed,
          onRetry: _boot,
        ),
      );
    }
    // Outer builder follows profile/language changes; the inner one follows
    // the (possibly new) active profile's progress, e.g. theme changes.
    return AppListener(
      app: app,
      builder: (context) {
        final profile = app.activeProfile;
        final Widget home;
        if (profile == null) {
          home = ProfilePickerScreen(app: app);
        } else if (app.language == null) {
          home = LanguagePickerScreen(app: app);
        } else {
          // Keyed by profile so all tab state resets when switching users.
          home = HomeShell(key: ValueKey(profile.id), app: app);
        }
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: AppInfo.name,
          themeMode: app.progress.themeModeValue,
          theme: lightTheme,
          darkTheme: darkTheme,
          home: home,
          onUnknownRoute: (settings) =>
              appRoute<void>(const NotFoundScreen()),
        );
      },
    );
  }
}
