import "package:material_ui/material_ui.dart";
import "../../theme/theme_controller.dart";
import "../board/board_screen.dart";
import "../guides/guides_screen.dart";
import "../activity/activity_screen.dart";
import "../progress/progress_screen.dart";

class AppShell extends StatefulWidget {
  final ThemeController themeController;
  const AppShell({super.key, required this.themeController});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  final ValueNotifier<int> _tabRefresh = ValueNotifier<int>(0);

  static const _titles = ["Board", "Guides", "Activity", "Progress"];

  @override
  void dispose() {
    _tabRefresh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      BoardScreen(refreshListenable: _tabRefresh),
      GuidesScreen(refreshListenable: _tabRefresh),
      ActivityScreen(refreshListenable: _tabRefresh),
      ProgressScreen(refreshListenable: _tabRefresh),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            tooltip: "Theme mode (${widget.themeController.mode.name})",
            icon: Icon(_themeIcon(widget.themeController.mode)),
            onPressed: _cycleTheme,
          ),
          IconButton(
            tooltip: "About",
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: "Needora",
              applicationVersion: "1.0.0",
              applicationLegalese: "Offline-first relief prioritization companion.",
            ),
          ),
        ],
      ),
      body: SafeArea(child: IndexedStack(index: _index, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) {
          setState(() => _index = i);
          _tabRefresh.value++;
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.view_kanban_outlined), selectedIcon: Icon(Icons.view_kanban), label: "Board"),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: "Guides"),
          NavigationDestination(icon: Icon(Icons.psychology_outlined), selectedIcon: Icon(Icons.psychology), label: "Activity"),
          NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: "Progress"),
        ],
      ),
    );
  }

  void _cycleTheme() {
    final next = switch (widget.themeController.mode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    widget.themeController.setMode(next);
  }

  IconData _themeIcon(ThemeMode mode) => switch (mode) {
        ThemeMode.system => Icons.brightness_auto_rounded,
        ThemeMode.light => Icons.light_mode_rounded,
        ThemeMode.dark => Icons.dark_mode_rounded,
      };
}
