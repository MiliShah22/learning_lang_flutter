import 'package:material_ui/material_ui.dart';

import '../core/widgets.dart';
import '../services/app_controller.dart';
import 'home_tab.dart';
import 'library_tab.dart';
import 'progress_tab.dart';
import 'settings_tab.dart';

/// Bottom-navigation shell: Home, Library, Progress, Settings.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.app});
  final AppController app;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    return Scaffold(
      body: Backdrop(
        child: SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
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
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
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
