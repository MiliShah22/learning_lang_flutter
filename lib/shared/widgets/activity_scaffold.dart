import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import 'backdrop.dart';

/// Shared scaffold for every activity screen.
class ActivityScaffold extends StatelessWidget {
  const ActivityScaffold({
    super.key,
    required this.title,
    required this.language,
    required this.child,
    this.maxWidth = 620,
  });
  final String title;
  final LearnLanguage language;
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 18),
          child: Center(
            child: Text(language.flag, style: const TextStyle(fontSize: 24)),
          ),
        ),
      ],
    ),
    body: Backdrop(
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}
