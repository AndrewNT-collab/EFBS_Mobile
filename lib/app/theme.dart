import 'package:flutter/material.dart';

class EFBSTheme {
  static bool _isLight = false;

  static void applyMode(ThemeMode mode) {
    _isLight = mode == ThemeMode.light;
  }

  static Color get background => _isLight ? const Color(0xFFF4F6F8) : const Color(0xFF101214);
  static Color get surface => _isLight ? const Color(0xFFFFFFFF) : const Color(0xFF1B1F22);
  static Color get raised => _isLight ? const Color(0xFFE9EEF3) : const Color(0xFF252B2F);
  static Color get border => _isLight ? const Color(0xFFD8E0E8) : const Color(0xFF343B3D);
  static Color get surfaceAlt => _isLight ? const Color(0xFFEFF3F7) : const Color(0xFF202629);
  static Color get deepSurface => _isLight ? const Color(0xFFF7F9FB) : const Color(0xFF191E21);
  static const Color accent = Color(0xFFF2C94C);
  static Color get primaryText => _isLight ? const Color(0xFF17212B) : Colors.white;
  static Color get secondaryText => _isLight ? const Color(0xFF667482) : const Color(0xFF9CA3A8);

  static ThemeData get darkTheme => _buildTheme(false);
  static ThemeData get lightTheme => _buildTheme(true);

  static ThemeData _buildTheme(bool light) {
    final bg = light ? const Color(0xFFF4F6F8) : const Color(0xFF101214);
    final card = light ? const Color(0xFFFFFFFF) : const Color(0xFF1B1F22);
    final foreground = light ? const Color(0xFF17212B) : Colors.white;
    final raised = light ? const Color(0xFFE9EEF3) : const Color(0xFF252B2F);
    return ThemeData(
      useMaterial3: true,
      brightness: light ? Brightness.light : Brightness.dark,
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
      colorScheme: light
          ? ColorScheme.light(primary: accent, secondary: accent, surface: card, onSurface: foreground)
          : ColorScheme.dark(primary: accent, secondary: accent, surface: card),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: foreground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        indicatorColor: accent.withValues(alpha: .18),
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: foreground),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: raised,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: raised,
          foregroundColor: foreground,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: light ? const Color(0xFF17212B) : const Color(0xFF101214),
        ),
      ),
    );
  }
}
