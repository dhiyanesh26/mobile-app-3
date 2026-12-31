import 'package:material_ui/material_ui.dart';

import 'models/safety_models.dart';
import 'providers/checksafe_controller.dart';
import 'screens/checklist_detail_screen.dart';
import 'screens/checks_screen.dart';
import 'screens/emergency_guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/safety_inspection_screen.dart';
import 'screens/safety_report_screen.dart';
import 'screens/safety_tips_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

class CheckSafeApp extends StatefulWidget {
  const CheckSafeApp({
    super.key,
    this.controller,
    this.showSplash = true,
    this.showWelcome,
    this.showLogin,
    this.showRegister = false,
    this.splashDuration = const Duration(milliseconds: 2400),
  });

  final CheckSafeController? controller;
  final bool showSplash;
  final bool? showWelcome;
  final bool? showLogin;
  final bool showRegister;
  final Duration splashDuration;

  @override
  State<CheckSafeApp> createState() => _CheckSafeAppState();
}

class _CheckSafeAppState extends State<CheckSafeApp> {
  late final CheckSafeController _controller;
  late final bool _ownsController;
  late bool _showSplash;
  late bool _showWelcome;
  late bool _showLogin;
  late bool _showRegister;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? CheckSafeController();
    _showSplash = widget.showSplash;
    _showWelcome = widget.showWelcome ?? !_controller.hasSeenWelcome;
    _showLogin = widget.showLogin ?? !_controller.isLoggedIn;
    _showRegister = widget.showRegister;
    _controller.load();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _handleSplashFinished() {
    if (!mounted) return;
    setState(() {
      _showSplash = false;
      _showWelcome = widget.showWelcome ?? !_controller.hasSeenWelcome;
      _showLogin = widget.showLogin ?? !_controller.isLoggedIn;
      _showRegister = widget.showRegister;
    });
  }

  void _handleGetStarted() {
    if (!mounted) return;
    _controller.completeWelcome();
    setState(() {
      _showWelcome = false;
      _showLogin = widget.showLogin ?? !_controller.isLoggedIn;
      _showRegister = false;
    });
  }

  void _handleLoginSuccess(String email) {
    if (!mounted) return;
    _controller.login(email);
    setState(() {
      _showWelcome = false;
      _showLogin = false;
      _showRegister = false;
      _selectedIndex = 0;
    });
  }

  void _handleRegisterSuccess(RegistrationData data) {
    if (!mounted) return;
    _controller.register(
      name: data.name,
      email: data.email,
      phone: data.phone,
    );
    setState(() {
      _showWelcome = false;
      _showLogin = false;
      _showRegister = false;
      _selectedIndex = 0;
    });
  }

  Future<void> _handleSignOut() async {
    await _controller.logout();
    if (!mounted) return;
    setState(() {
      _showLogin = true;
      _showRegister = false;
      _selectedIndex = 0;
    });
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

  void _openEmergencyGuide(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const EmergencyGuideScreen(),
      ),
    );
  }

  void _openSafetyTips(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SafetyTipsScreen(),
      ),
    );
  }

  void _openHistory(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HistoryScreen(controller: _controller),
      ),
    );
  }

  void _openSafetyReport(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => SafetyReportScreen(
          controller: _controller,
          onOpenChecklist: (list) => _openChecklist(routeContext, list),
        ),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          controller: _controller,
          onSignOut: _handleSignOut,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final Widget activeScreen;
        if (_showSplash) {
          activeScreen = SplashScreen(
            key: const ValueKey('splash'),
            duration: widget.splashDuration,
            onFinished: _handleSplashFinished,
          );
        } else if (_showWelcome) {
          activeScreen = WelcomeScreen(
            key: const ValueKey('welcome'),
            onGetStarted: _handleGetStarted,
          );
        } else if (_showRegister) {
          activeScreen = RegisterScreen(
            key: const ValueKey('register'),
            onRegisterSuccess: _handleRegisterSuccess,
            onNavigateToLogin: () => setState(() {
              _showRegister = false;
              _showLogin = true;
            }),
          );
        } else if (_showLogin) {
          activeScreen = LoginScreen(
            key: const ValueKey('login'),
            onLoginSuccess: _handleLoginSuccess,
            onNavigateToRegister: () => setState(() => _showRegister = true),
          );
        } else {
          activeScreen = Builder(
            key: const ValueKey('main-shell'),
            builder: (navigatorContext) {
              final destinations = <Widget>[
                HomeScreen(
                  controller: _controller,
                  onOpenInspection: () => setState(() => _selectedIndex = 1),
                  onOpenEmergencyGuide: () => _openEmergencyGuide(navigatorContext),
                  onOpenChecks: () => setState(() => _selectedIndex = 2),
                  onOpenSafetyTips: () => _openSafetyTips(navigatorContext),
                  onOpenProfile: () => setState(() => _selectedIndex = 3),
                  onOpenHistory: () => _openHistory(navigatorContext),
                  onOpenChecklist: (list) =>
                      _openChecklist(navigatorContext, list),
                ),
                SafetyInspectionScreen(
                  controller: _controller,
                  onOpenChecklist: (list) =>
                      _openChecklist(navigatorContext, list),
                ),
                ChecksScreen(
                  controller: _controller,
                  onOpenChecklist: (list) =>
                      _openChecklist(navigatorContext, list),
                ),
                ProfileScreen(
                  controller: _controller,
                  isTab: true,
                  onOpenHistory: () => _openHistory(navigatorContext),
                  onOpenReport: () => _openSafetyReport(navigatorContext),
                  onOpenSettings: () => _openSettings(navigatorContext),
                  onSignOut: _handleSignOut,
                ),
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
                      icon: Icon(Icons.health_and_safety_outlined),
                      selectedIcon: Icon(Icons.health_and_safety_rounded),
                      label: 'Inspections',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.checklist_outlined),
                      selectedIcon: Icon(Icons.checklist_rounded),
                      label: 'Checklist',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: 'Profile',
                    ),
                  ],
                ),
              );
            },
          );
        }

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
            child: activeScreen,
          ),
        );
      },
    );
  }
}
