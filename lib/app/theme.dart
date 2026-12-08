import 'package:flutter/material.dart';

class EFBSTheme {
  static const Color background = Color(0xFF0B1424);
  static const Color surface = Color(0xFF142238);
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

  // The former Light option is intentionally repurposed as a dark-blue variant
  // so the app never switches to a mismatched white Material surface.
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0B1424),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFFF2C94C),
      secondary: Color(0xFFF2C94C),
      surface: Color(0xFF142238),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0B1424),
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF142238),
      indicatorColor: const Color(0x33F2C94C),
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
      ),
    ),
  );
}
