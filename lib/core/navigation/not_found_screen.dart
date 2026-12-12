import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/widgets.dart';

/// Fallback for routes the app does not know (e.g. a bad deep link).
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Page not found')),
    body: Backdrop(
      child: SafeArea(
        child: EmptyState(
          emoji: '🧭',
          title: 'We couldn’t find that page',
          message: 'The link may be out of date.',
          actionLabel: 'Back to start',
          onAction: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ),
    ),
  );
}
