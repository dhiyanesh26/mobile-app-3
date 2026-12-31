import 'package:material_ui/material_ui.dart';

import 'models/safety_models.dart';
import 'providers/checksafe_controller.dart';
import 'screens/checklist_detail_screen.dart';
import 'screens/checks_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

class CheckSafeApp extends StatefulWidget {
  const CheckSafeApp({
    super.key,
    this.controller,
    this.showSplash = true,
    this.splashDuration = const Duration(milliseconds: 2400),
  });

  final CheckSafeController? controller;
  final bool showSplash;
  final Duration splashDuration;

  @override
  State<CheckSafeApp> createState() => _CheckSafeAppState();
}

class _CheckSafeAppState extends State<CheckSafeApp> {
  late final CheckSafeController _controller;
  late final bool _ownsController;
  late bool _showSplash;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? CheckSafeController();
    _showSplash = widget.showSplash;
    _controller.load();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _openChecklist(BuildContext context, SafetyChecklist checklist) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChecklistDetailScreen(
          controller: _controller,
          checklistId: checklist.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'CheckSafe',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _controller.themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: _showSplash
                ? SplashScreen(
                    key: const ValueKey('splash'),
                    duration: widget.splashDuration,
                    onFinished: () {
                      if (mounted) {
                        setState(() => _showSplash = false);
                      }
                    },
                  )
                : Builder(
                    key: const ValueKey('main-shell'),
                    builder: (navigatorContext) {
                      final destinations = <Widget>[
                        HomeScreen(
                          controller: _controller,
                          onOpenChecks: () => setState(() => _selectedIndex = 1),
                          onOpenHistory: () => setState(() => _selectedIndex = 2),
                          onOpenChecklist: (list) =>
                              _openChecklist(navigatorContext, list),
                        ),
                        ChecksScreen(
                          controller: _controller,
                          onOpenChecklist: (list) =>
                              _openChecklist(navigatorContext, list),
                        ),
                        HistoryScreen(controller: _controller),
                        SettingsScreen(controller: _controller),
                      ];

                      return Scaffold(
                        body: IndexedStack(
                          index: _selectedIndex,
                          children: destinations,
                        ),
                        bottomNavigationBar: NavigationBar(
                          selectedIndex: _selectedIndex,
                          onDestinationSelected: (index) =>
                              setState(() => _selectedIndex = index),
                          destinations: const [
                            NavigationDestination(
                              icon: Icon(Icons.home_outlined),
                              selectedIcon: Icon(Icons.home_rounded),
                              label: 'Home',
                            ),
                            NavigationDestination(
                              icon: Icon(Icons.checklist_outlined),
                              selectedIcon: Icon(Icons.checklist_rounded),
                              label: 'Checks',
                            ),
                            NavigationDestination(
                              icon: Icon(Icons.history_outlined),
                              selectedIcon: Icon(Icons.history_rounded),
                              label: 'History',
                            ),
                            NavigationDestination(
                              icon: Icon(Icons.tune_outlined),
                              selectedIcon: Icon(Icons.tune_rounded),
                              label: 'Settings',
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}
