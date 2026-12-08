import 'package:flutter/material.dart';

class EFBSTheme {
  static bool _darkBlue = false;

  static bool get isDarkBlue => _darkBlue;

  static void applyMode(ThemeMode mode) {
    _darkBlue = mode == ThemeMode.light;
  }

  static Color get background => _darkBlue ? const Color(0xFF0B1424) : const Color(0xFF101214);
  static Color get surface => _darkBlue ? const Color(0xFF142238) : const Color(0xFF1B1F22);
  static Color get raised => _darkBlue ? const Color(0xFF1B2D45) : const Color(0xFF252B2F);
  static Color get border => _darkBlue ? const Color(0xFF24364D) : const Color(0xFF343B3D);
  static Color get surfaceAlt => _darkBlue ? const Color(0xFF172940) : const Color(0xFF202629);
  static Color get deepSurface => _darkBlue ? const Color(0xFF132238) : const Color(0xFF191E21);
  static const Color accent = Color(0xFFF2C94C);
  static const Color primaryText = Colors.white;
  static const Color secondaryText = Color(0xFF9CA3A8);

  static ThemeData get darkTheme => _buildTheme(false);
  static ThemeData get lightTheme => _buildTheme(true);

  static ThemeData _buildTheme(bool blue) {
    final bg = blue ? const Color(0xFF0B1424) : const Color(0xFF101214);
    final card = blue ? const Color(0xFF142238) : const Color(0xFF1B1F22);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      dialogTheme: DialogThemeData(backgroundColor: card),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: card,
      ),
      cardTheme: CardThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
      ),
      colorScheme: ColorScheme.dark(
        primary: accent,
        secondary: accent,
        surface: card,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        indicatorColor: accent.withValues(alpha: .18),
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: blue ? const Color(0xFF1B2D45) : const Color(0xFF252B2F),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: blue ? const Color(0xFF1B2D45) : const Color(0xFF252B2F),
          foregroundColor: Colors.white,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: const Color(0xFF101214),
        ),
      ),
    );
  }
}
