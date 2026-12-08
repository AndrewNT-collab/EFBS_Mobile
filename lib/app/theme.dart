import 'package:flutter/material.dart';

class EFBSTheme {
  static const Color background = Color(0xFF101214);
  static const Color surface = Color(0xFF1B1F22);
  static const Color accent = Color(0xFFF2C94C);
  static const Color secondaryText = Color(0xFF9CA3A8);

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.dark(primary: accent, secondary: accent, surface: surface),
    appBarTheme: const AppBarTheme(backgroundColor: background, foregroundColor: Colors.white, elevation: 0, centerTitle: false),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      indicatorColor: accent.withValues(alpha: 0.18),
      labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
    ),
  );

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF3F4F2),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF9B7710),
      secondary: Color(0xFF9B7710),
      surface: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFF3F4F2),
      foregroundColor: Color(0xFF171A1C),
      elevation: 0,
      centerTitle: false,
    ),
  );
}
