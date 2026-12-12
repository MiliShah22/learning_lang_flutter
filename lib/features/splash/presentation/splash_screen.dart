import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_info.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/widgets/widgets.dart';

/// Shown while the app loads saved data. If loading fails it turns into an
/// error state with a retry button instead of leaving a blank screen.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.failed = false, this.onRetry});
  final bool failed;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Scaffold(
      body: Backdrop(
        child: SafeArea(
          child: failed
              ? EmptyState(
                  emoji: '😕',
                  title: 'We couldn’t load your data',
                  message:
                      'Something went wrong reading saved progress. Your data '
                      'has not been changed. Please try again.',
                  actionLabel: 'Try again',
                  onAction: onRetry,
                )
              : Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: .5, end: 1),
                        duration: reduceMotion(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 900),
                        curve: Curves.elasticOut,
                        builder: (context, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                        child: const Pulse(
                          scale: 1.06,
                          child: GradientBadge(
                            gradient: Palette.brand,
                            icon: Icons.auto_awesome_rounded,
                            size: 84,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      EnterTransition(
                        offset: const Offset(0, 14),
                        child: Text(
                        AppInfo.name.toLowerCase(),
                        style: TextStyle(
                          color: p.ink,
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -.8,
                        ),
                      ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppInfo.tagline,
                        style: TextStyle(color: p.muted, fontSize: 13),
                      ),
                      const SizedBox(height: 28),
                      const SizedBox(
                        width: 26,
                        height: 26,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          semanticsLabel: 'Loading',
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
