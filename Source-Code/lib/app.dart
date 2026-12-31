import 'package:material_ui/material_ui.dart';

import 'providers/civora_controller.dart';
import 'screens/calendar_screen.dart';
import 'screens/documents_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/plans_screen.dart';
import 'screens/register_screen.dart';
import 'screens/services_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

class CivoraApp extends StatefulWidget {
  const CivoraApp({
    super.key,
    this.controller,
    this.showSplash = true,
    this.showOnboarding = true,
    this.showLogin = true,
  });

  final CivoraController? controller;
  final bool showSplash;
  final bool showOnboarding;
  final bool showLogin;

  @override
  State<CivoraApp> createState() => _CivoraAppState();
}

class _CivoraAppState extends State<CivoraApp> {
  late final CivoraController _controller;
  late final bool _ownsController;
  late bool _splashDone;
  bool _showRegister = false;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? CivoraController();
    _splashDone = !widget.showSplash;
    if (!_controller.isLoaded) {
      _controller.init();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final destinations = <Widget>[
          HomeScreen(
            controller: _controller,
            onNavigateTab: (index) => setState(() => _selectedIndex = index),
          ),
          ServicesScreen(
            controller: _controller,
            onOpenPlansTab: () => setState(() => _selectedIndex = 2),
          ),
          PlansScreen(controller: _controller),
          CalendarScreen(
            controller: _controller,
            onOpenPlansTab: () => setState(() => _selectedIndex = 2),
          ),
          DocumentsScreen(controller: _controller),
        ];

        return MaterialApp(
          title: 'Civora',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _controller.themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 420),
            child: (!_splashDone || !_controller.isLoaded)
                ? SplashScreen(
                    key: const ValueKey('splash'),
                    onCompleted: () {
                      if (mounted) {
                        setState(() => _splashDone = true);
                      }
                    },
                  )
                : (widget.showOnboarding && !_controller.hasCompletedOnboarding)
                    ? OnboardingScreen(
                        key: const ValueKey('onboarding'),
                        onFinished: _controller.completeOnboarding,
                      )
                    : (widget.showLogin && !_controller.isLoggedIn)
                        ? (_showRegister
                            ? RegisterScreen(
                                key: const ValueKey('register'),
                                onRegisterSuccess: ({
                                  required name,
                                  required mobileNumber,
                                  required email,
                                }) {
                                  _showRegister = false;
                                  _controller.registerUser(
                                    name: name,
                                    mobileNumber: mobileNumber,
                                    email: email,
                                  );
                                },
                                onNavigateToLogin: () =>
                                    setState(() => _showRegister = false),
                              )
                            : LoginScreen(
                                key: const ValueKey('login'),
                                onLoginSuccess: _controller.signIn,
                                onNavigateToRegister: () =>
                                    setState(() => _showRegister = true),
                              ))
                        : Scaffold(
                            key: const ValueKey('shell'),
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
                          selectedIcon: Icon(Icons.home),
                          label: 'Home',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.account_balance_outlined),
                          selectedIcon: Icon(Icons.account_balance),
                          label: 'Services',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.checklist_outlined),
                          selectedIcon: Icon(Icons.checklist),
                          label: 'My Plans',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.calendar_month_outlined),
                          selectedIcon: Icon(Icons.calendar_month),
                          label: 'Calendar',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.folder_outlined),
                          selectedIcon: Icon(Icons.folder),
                          label: 'Documents',
                        ),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }
}
