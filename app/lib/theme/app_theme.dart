import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const Color lightBg = Color(0xFFF7F5EF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF111C18);
  static const Color lightMuted = Color(0xFF41544D);
  static const Color lightPrimary = Color(0xFF125B44);
  static const Color lightWarning = Color(0xFF8A4B00);
  static const Color lightError = Color(0xFF9E1C1C);

  static const Color darkBg = Color(0xFF0F1714);
  static const Color darkSurface = Color(0xFF182420);
  static const Color darkText = Color(0xFFF3F5F2);
  static const Color darkMuted = Color(0xFFB8C7C0);
  static const Color darkPrimary = Color(0xFF34B38A);
  static const Color darkWarning = Color(0xFFF5B041);
  static const Color darkError = Color(0xFFF28B82);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: lightPrimary,
      brightness: Brightness.light,
      surface: lightSurface,
      primary: lightPrimary,
      error: lightError,
    );
    return _buildTheme(
      scheme: scheme,
      scaffoldBg: lightBg,
      textColor: lightText,
      mutedColor: lightMuted,
      primaryColor: lightPrimary,
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: darkPrimary,
      brightness: Brightness.dark,
      surface: darkSurface,
      primary: darkPrimary,
      onPrimary: const Color(0xFF06261B),
      error: darkError,
    );
    return _buildTheme(
      scheme: scheme,
      scaffoldBg: darkBg,
      textColor: darkText,
      mutedColor: darkMuted,
      primaryColor: darkPrimary,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required Color scaffoldBg,
    required Color textColor,
    required Color mutedColor,
    required Color primaryColor,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: textColor,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: textColor,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: mutedColor.withValues(alpha: 0.2)),
        ),
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: textColor),
        headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: textColor),
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: textColor),
        titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: textColor),
        bodyLarge: TextStyle(fontSize: 18, color: textColor, height: 1.35),
        bodyMedium: TextStyle(fontSize: 16, color: mutedColor, height: 1.35),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 56),
          backgroundColor: primaryColor,
          foregroundColor: scheme.onPrimary,
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 56),
          foregroundColor: primaryColor,
          side: BorderSide(color: primaryColor, width: 1.5),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}
