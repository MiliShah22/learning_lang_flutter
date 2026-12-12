import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/widgets.dart';
import '../../../services/app_controller.dart';
import '../../home/presentation/home_tab.dart';
import '../../library/presentation/library_tab.dart';
import '../../progress/presentation/progress_tab.dart';
import '../../settings/presentation/settings_tab.dart';

/// Bottom-navigation shell: Home, Library, Progress, Settings.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.app});
  final AppController app;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell>
    with SingleTickerProviderStateMixin {
  int _tab = 0;

  // Plays a short fade + rise whenever the tab changes.
  late final AnimationController _tabAnimation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );
  late final Animation<double> _tabCurve = CurvedAnimation(
    parent: _tabAnimation,
    curve: Curves.easeOutCubic,
  );
  late final Animation<Offset> _tabSlide = Tween<Offset>(
    begin: const Offset(0, .025),
    end: Offset.zero,
  ).animate(_tabCurve);

  void _selectTab(int index) {
    if (index == _tab) return;
    setState(() => _tab = index);
    if (!reduceMotion(context)) _tabAnimation.forward(from: 0);
  }

  @override
  void initState() {
    super.initState();
    // Tell the learner when their device has no voice for the language.
    widget.app.speech.onNotice = (message) {
      if (mounted) showToast(context, message);
    };
  }

  @override
  void dispose() {
    widget.app.speech.onNotice = null;
    _tabAnimation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    // Back from another tab returns to Home first; only Home exits the app.
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _selectTab(0);
      },
      child: _buildScaffold(app),
    );
  }

  Widget _buildScaffold(AppController app) {
    return Scaffold(
      body: Backdrop(
        child: SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: FadeTransition(
                opacity: _tabCurve,
                child: SlideTransition(
                  position: _tabSlide,
                  child: IndexedStack(
                    index: _tab,
                    sizing: StackFit.expand,
                    children: [
                      HomeTab(app: app),
                      LibraryTab(app: app),
                      ProgressTab(app: app),
                      SettingsTab(app: app),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
