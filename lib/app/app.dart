import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';

import 'theme.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/factory_db/factory_db_screen.dart';
import '../screens/map/map_screen.dart';
import '../screens/tracker/tracker_screen.dart';
import '../screens/account/account_screen.dart';
import '../services/auth_service.dart';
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
  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;

  bool _showSplash = true;
  bool _enteredApp = false;
  bool _authBusy = false;
  String? _authError;
  String? _token;

  @override
  void initState() {
    super.initState();
    _listenForAuthLinks();
    _restoreSession();
  }

  Future<void> _listenForAuthLinks() async {
    _linkSubscription = _appLinks.uriLinkStream.listen(
      _handleAuthUri,
      onError: (Object error) {
        if (mounted) setState(() => _authError = 'Could not read the Discord login link.');
      },
    );

    final initialUri = await _appLinks.getInitialLink();
    if (initialUri != null) await _handleAuthUri(initialUri);
  }

  Future<void> _restoreSession() async {
    final token = await AuthService.savedToken();
    if (!mounted || token == null || token.isEmpty) return;
    setState(() {
      _token = token;
      _enteredApp = true;
    });
  }

  Future<void> _handleAuthUri(Uri uri) async {
    if (uri.scheme != 'efbs' || uri.host != 'auth') return;
    final code = uri.queryParameters['code'];
    if (code == null || code.isEmpty || _authBusy) return;

    setState(() {
      _authBusy = true;
      _authError = null;
    });

    try {
      final result = await AuthService.exchangeCode(code);
      if (!mounted) return;
      setState(() {
        _token = result['token'] as String;
        _enteredApp = true;
        _authBusy = false;
        _authError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _authBusy = false;
        _authError = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _startDiscordLogin() async {
    setState(() {
      _authBusy = true;
      _authError = null;
    });
    try {
      final opened = await AuthService.openDiscordLogin();
      if (!opened) throw Exception('Could not open the Discord login page.');
      if (mounted) setState(() => _authBusy = false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _authBusy = false;
        _authError = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _continueAsGuest() => setState(() => _enteredApp = true);

  Future<void> _logout() async {
    await AuthService.logout(_token);
    if (!mounted) return;
    setState(() {
      _token = null;
      _enteredApp = false;
      _authError = null;
    });
  }

  void _finishSplash() => setState(() => _showSplash = false);

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) return SplashScreen(onFinished: _finishSplash);
    if (!_enteredApp) {
      return LoginScreen(
        onContinueAsGuest: _continueAsGuest,
        onDiscordLogin: _startDiscordLogin,
        isLoading: _authBusy,
        authError: _authError,
      );
    }
    return MainNavigation(
      onLogout: _logout,
      onThemeChanged: widget.onThemeChanged,
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({
    super.key,
    required this.onLogout,
    required this.onThemeChanged,
  });

  final VoidCallback onLogout;
  final ValueChanged<ThemeMode> onThemeChanged;

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;
  List<TrackerBlueprint> _likedBlueprints = [];
  List<TrackerBlueprint> _savedBlueprints = [];
  List<TrackerComment> _commentHistory = [];
  String? _trackerRegionFilter;
  String? _trackerAreaFilter;

  void _updateCollections(
    List<TrackerBlueprint> liked,
    List<TrackerBlueprint> saved,
    List<TrackerComment> comments,
  ) {
    setState(() {
      _likedBlueprints = liked;
      _savedBlueprints = saved;
      _commentHistory = comments;
    });
  }

  void _navigateTo(int index) => setState(() => _selectedIndex = index);

  void _openTrackerFilter(String region, String area) {
    setState(() {
      _trackerRegionFilter = region;
      _trackerAreaFilter = area;
      _selectedIndex = 3;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(onNavigate: _navigateTo),
      FactoryDBScreen(),
      MapScreen(onAreaSelected: _openTrackerFilter),
      TrackerScreen(
        onCollectionsChanged: _updateCollections,
        initialRegion: _trackerRegionFilter,
        initialArea: _trackerAreaFilter,
      ),
      AccountScreen(
        onLogout: widget.onLogout,
        onThemeChanged: widget.onThemeChanged,
        likedBlueprints: _likedBlueprints,
        savedBlueprints: _savedBlueprints,
        commentHistory: _commentHistory,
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
