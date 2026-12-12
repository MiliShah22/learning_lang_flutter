import 'package:material_ui/material_ui.dart';

import '../../services/app_controller.dart';

/// Rebuilds whenever the app state or the *current* profile's progress
/// changes. The inner listener is re-created when the active profile
/// changes, so a profile switch never leaves a stale subscription behind.
class AppListener extends StatelessWidget {
  const AppListener({super.key, required this.app, required this.builder});
  final AppController app;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app,
    builder: (context, _) => ListenableBuilder(
      listenable: app.progress,
      builder: (context, _) => builder(context),
    ),
  );
}
