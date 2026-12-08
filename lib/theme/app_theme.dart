import 'package:flutter/material.dart';
import 'theme_palette.dart';

export 'theme_palette.dart';

class AppColors {
  // Palette classique Parchemin par défaut (conservée pour rétrocompatibilité & PDF)
  static const Color background = Color(0xFFFAF7F0);
  static const Color card = Color(0xFFF1E9DA);
  static const Color border = Color(0xFFD9CBB0);
  static const Color navy = Color(0xFF14284B);
  static const Color ink = Color(0xFF1B2437);
  static const Color gold = Color(0xFFA8873A);
  static const Color goldLight = Color(0xFFD4AF37);

  // Correction
  static const Color success = Color(0xFF5E7F5B);
  static const Color error = Color(0xFF8E3B3B);
  static const Color warning = Color(0xFFC88232);

  static const Color surfaceElevated = Color(0xFFFDFBF7);
}

class AppTheme {
  static const String fontTinos = 'Tinos';
  static const String fontPinyon = 'PinyonScript';

  static ThemeData get lightTheme => buildTheme(RhetoriqueColors.parchemin);
  static ThemeData get sepiaTheme => buildTheme(RhetoriqueColors.sepia);
  static ThemeData get darkTheme => buildTheme(RhetoriqueColors.nuit);

  static ThemeData themeFor(AppReadingTheme mode, {Brightness? platformBrightness}) {
    switch (mode) {
      case AppReadingTheme.parchemin:
        return lightTheme;
      case AppReadingTheme.sepia:
        return sepiaTheme;
      case AppReadingTheme.nuit:
        return darkTheme;
      case AppReadingTheme.system:
        return platformBrightness == Brightness.dark ? darkTheme : lightTheme;
    }
  }

  static ThemeData buildTheme(RhetoriqueColors c) {
    final brightness = c.isDark ? Brightness.dark : Brightness.light;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: c.background,
      extensions: [c],
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.buttonBg,
        onPrimary: Colors.white,
        secondary: c.gold,
        onSecondary: Colors.white,
        surface: c.card,
        onSurface: c.ink,
        error: c.error,
        onError: Colors.white,
      ),
      fontFamily: fontTinos,
      fontFamilyFallback: const ['Times New Roman', 'serif'],
      appBarTheme: AppBarTheme(
        backgroundColor: c.appBarBg,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontFamily: fontPinyon,
          fontSize: 28,
          color: Colors.white,
          letterSpacing: 1.0,
        ),
      ),
      cardTheme: CardThemeData(
        color: c.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: c.border, width: 1.2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.card,
        selectedColor: c.buttonBg,
        secondarySelectedColor: c.buttonBg,
        labelStyle: TextStyle(
          fontFamily: fontTinos,
          color: c.ink,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: const TextStyle(
          fontFamily: fontTinos,
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide(color: c.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.buttonBg,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(
            fontFamily: fontTinos,
            fontWeight: FontWeight.bold,
            fontSize: 16,
            letterSpacing: 0.5,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: c.gold, width: 1),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.primaryText,
          side: BorderSide(color: c.primaryText, width: 1.2),
          textStyle: const TextStyle(
            fontFamily: fontTinos,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontFamily: fontPinyon,
          fontSize: 42,
          fontWeight: FontWeight.bold,
          color: c.primaryText,
        ),
        displayMedium: TextStyle(
          fontFamily: fontPinyon,
          fontSize: 34,
          fontWeight: FontWeight.bold,
          color: c.primaryText,
        ),
        titleLarge: TextStyle(
          fontFamily: fontTinos,
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: c.primaryText,
          letterSpacing: 0.5,
        ),
        titleMedium: TextStyle(
          fontFamily: fontTinos,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: c.ink,
        ),
        bodyLarge: TextStyle(
          fontFamily: fontTinos,
          fontSize: 17,
          color: c.ink,
          height: 1.6,
        ),
        bodyMedium: TextStyle(
          fontFamily: fontTinos,
          fontSize: 15,
          color: c.ink,
          height: 1.5,
        ),
      ),
    );
  }
}
