import 'package:flutter/material.dart';
import '../services/auth_service.dart';

import 'theme.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/factory_db/factory_db_screen.dart';
import '../screens/map/map_screen.dart';
import '../screens/tracker/tracker_screen.dart';
import '../screens/account/account_screen.dart';
import '../widgets/app_bottom_nav.dart';

class EFBSApp extends StatefulWidget {
  const EFBSApp({super.key});

  @override
  State<EFBSApp> createState() => _EFBSAppState();
}

class _EFBSAppState extends State<EFBSApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _setThemeMode(ThemeMode mode) {
    EFBSTheme.applyMode(mode);
    setState(() => _themeMode = mode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Endfield Blueprint System',
      debugShowCheckedModeBanner: false,
      theme: EFBSTheme.lightTheme,
      darkTheme: EFBSTheme.darkTheme,
      themeMode: _themeMode,
      home: AppFlow(onThemeChanged: _setThemeMode),
    );
  }
}

class AppFlow extends StatefulWidget {
  const AppFlow({super.key, required this.onThemeChanged});
  final ValueChanged<ThemeMode> onThemeChanged;

  @override
  State<AppFlow> createState() => _AppFlowState();
}

class _AppFlowState extends State<AppFlow> {
  bool _showSplash = true;
  bool _enteredApp = false;
  EfbsUser? _user;

  void _finishSplash() async {
    final user = await EfbsAuthService.instance.restoreSession();
    if (!mounted) return;
    setState(() { _user = user; _enteredApp = user != null; _showSplash = false; });
  }
  void _continueAsGuest() => setState(() { _enteredApp = true; _user = null; });

  Future<void> _loginWithDiscord() async {
    try {
      final user = await EfbsAuthService.instance.signInWithDiscord();
      if (!mounted) return;
      setState(() { _user = user; _enteredApp = true; });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Discord login gagal: $error')),
      );
    }
  }

  Future<void> _logout() async {
    await EfbsAuthService.instance.signOut();
    if (mounted) setState(() { _enteredApp = true; _user = null; });
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return SplashScreen(onFinished: _finishSplash);
    }
    if (!_enteredApp) {
      return LoginScreen(
        onContinueAsGuest: _continueAsGuest,
        onDiscordLogin: _loginWithDiscord,
      );
    }
    return MainNavigation(
      onLogout: _logout,
      onThemeChanged: widget.onThemeChanged,
      user: _user,
      onLoginWithDiscord: _loginWithDiscord,
      onUserChanged: (user) => setState(() => _user = user),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({
    super.key,
    required this.onLogout,
    required this.onThemeChanged,
    this.user,
    required this.onUserChanged,
    required this.onLoginWithDiscord,
  });

  final VoidCallback onLogout;
  final ValueChanged<ThemeMode> onThemeChanged;
  final EfbsUser? user;
  final ValueChanged<EfbsUser> onUserChanged;
  final VoidCallback onLoginWithDiscord;

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;
  bool _openCommandCenter = false;
  String? _trackerArea;
  String? _trackerRegion;
  List<TrackerBlueprint> _likedBlueprints = [];
  List<TrackerBlueprint> _savedBlueprints = [];
  List<TrackerComment> _commentHistory = [];

  void _updateCollections(List<TrackerBlueprint> liked, List<TrackerBlueprint> saved, List<TrackerComment> comments) {
    setState(() {
      _likedBlueprints = liked;
      _savedBlueprints = saved;
      _commentHistory = comments;
    });
  }

  void _navigateTo(int index) => setState(() { _selectedIndex = index; if (index == 4) _openCommandCenter = false; });

  void _openProfile() => setState(() { _selectedIndex = 4; _openCommandCenter = true; });

  Future<void> _logoutAndReturnHome() async {
    widget.onLogout();
    if (mounted) setState(() => _selectedIndex = 0);
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(onNavigate: _navigateTo, isLoggedIn: widget.user != null, user: widget.user, onProfileTap: _openProfile, onLoginTap: widget.user == null ? widget.onLoginWithDiscord : null),
      FactoryDBScreen(),
      MapScreen(onAreaSelected: (region, area) => setState(() {
        _trackerRegion = region;
        _trackerArea = area;
        _selectedIndex = 3;
      })),
      TrackerScreen(
        key: ValueKey(_trackerArea),
        initialArea: _trackerArea,
        initialRegion: _trackerRegion,
        onAreaFilterApplied: (_) {},
        onCollectionsChanged: _updateCollections,
      ),
      AccountScreen(
        onLogout: _logoutAndReturnHome,
        onThemeChanged: widget.onThemeChanged,
        likedBlueprints: _likedBlueprints,
        savedBlueprints: _savedBlueprints,
        commentHistory: _commentHistory,
        user: widget.user,
        initialPage: _openCommandCenter ? 'operator' : 'overview',
        onUserChanged: widget.onUserChanged,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: screens),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _selectedIndex,
        onTap: _navigateTo,
      ),
    );
  }
}
