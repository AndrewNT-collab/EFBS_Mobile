
import 'package:flutter/material.dart';

import 'theme.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/factory_db/factory_db_screen.dart';
import '../screens/map/map_screen.dart';
import '../screens/tracker/tracker_screen.dart';
import '../screens/account/account_screen.dart';
import '../widgets/app_bottom_nav.dart';

class EFBSApp extends StatelessWidget {
  const EFBSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Endfield Blueprint System',
      debugShowCheckedModeBanner: false,
      theme: EFBSTheme.darkTheme,
      home: const AppFlow(),
    );
  }
}

class AppFlow extends StatefulWidget {
  const AppFlow({super.key});

  @override
  State<AppFlow> createState() => _AppFlowState();
}

class _AppFlowState extends State<AppFlow> {
  bool _showSplash = true;
  bool _enteredApp = false;

  void _finishSplash() {
    setState(() {
      _showSplash = false;
    });
  }

  void _continueAsGuest() {
    setState(() {
      _enteredApp = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return SplashScreen(
        onFinished: _finishSplash,
      );
    }

    if (!_enteredApp) {
      return LoginScreen(
        onContinueAsGuest: _continueAsGuest,
      );
    }

    return const MainNavigation();
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  void _navigateTo(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _logout() {
    setState(() {
      _selectedIndex = 0;
    });
    // The current app flow is guest-only until Discord OAuth is connected.
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(
        onNavigate: _navigateTo,
      ),
      const FactoryDBScreen(),
      const MapScreen(),
      const TrackerScreen(),
      AccountScreen(onLogout: _logout),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _selectedIndex,
        onTap: _navigateTo,
      ),
    );
  }
}
