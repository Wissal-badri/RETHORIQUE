import 'package:flutter/material.dart';

enum AppReadingTheme {
  parchemin,
  sepia,
  nuit,
  system;

  String get storageKey => name;

  String get label {
    switch (this) {
      case AppReadingTheme.parchemin:
        return 'Parchemin';
      case AppReadingTheme.sepia:
        return 'Sépia';
      case AppReadingTheme.nuit:
        return 'Nuit';
      case AppReadingTheme.system:
        return 'Système';
    }
  }

  static AppReadingTheme fromKey(String? key) {
    for (final v in AppReadingTheme.values) {
      if (v.name == key) return v;
    }
    return AppReadingTheme.parchemin;
  }
}

class RhetoriqueColors extends ThemeExtension<RhetoriqueColors> {
  final Color background;
  final Color card;
  final Color surfaceElevated;
  final Color border;
  final Color primaryText; // Titres (navy en clair, crème en nuit)
  final Color ink; // Corps de texte
  final Color gold;
  final Color goldLight;
  final Color appBarBg;
  final Color buttonBg;
  final Color success;
  final Color error;
  final Color warning;
  final bool isDark;

  /// Couleur d'accentuation sombre (boutons, badges, entêtes).
  Color get navy => buttonBg;

  const RhetoriqueColors({
    required this.background,
    required this.card,
    required this.surfaceElevated,
    required this.border,
    required this.primaryText,
    required this.ink,
    required this.gold,
    required this.goldLight,
    required this.appBarBg,
    required this.buttonBg,
    required this.success,
    required this.error,
    required this.warning,
    required this.isDark,
  });

  static const RhetoriqueColors parchemin = RhetoriqueColors(
    background: Color(0xFFFAF7F0),
    card: Color(0xFFF1E9DA),
    surfaceElevated: Color(0xFFFDFBF7),
    border: Color(0xFFD9CBB0),
    primaryText: Color(0xFF14284B),
    ink: Color(0xFF1B2437),
    gold: Color(0xFFA8873A),
    goldLight: Color(0xFFD4AF37),
    appBarBg: Color(0xFF14284B),
    buttonBg: Color(0xFF14284B),
    success: Color(0xFF5E7F5B),
    error: Color(0xFF8E3B3B),
    warning: Color(0xFFC88232),
    isDark: false,
  );

  static const RhetoriqueColors sepia = RhetoriqueColors(
    background: Color(0xFFF2E8D5),
    card: Color(0xFFE7D9BE),
    surfaceElevated: Color(0xFFF7EFE0),
    border: Color(0xFFC9B591),
    primaryText: Color(0xFF2B2118),
    ink: Color(0xFF36291D),
    gold: Color(0xFF8F6B28),
    goldLight: Color(0xFFC8A045),
    appBarBg: Color(0xFF2B2118),
    buttonBg: Color(0xFF2B2118),
    success: Color(0xFF537250),
    error: Color(0xFF8B3737),
    warning: Color(0xFFB87428),
    isDark: false,
  );

  static const RhetoriqueColors nuit = RhetoriqueColors(
    background: Color(0xFF0E1726),
    card: Color(0xFF172338),
    surfaceElevated: Color(0xFF1D2C45),
    border: Color(0xFF2D4060),
    primaryText: Color(0xFFEFE6D1),
    ink: Color(0xFFDCD3BE),
    gold: Color(0xFFC9A85C),
    goldLight: Color(0xFFDFC178),
    appBarBg: Color(0xFF0A111D),
    buttonBg: Color(0xFF1E355B),
    success: Color(0xFF7CA878),
    error: Color(0xFFD97777),
    warning: Color(0xFFE2A256),
    isDark: true,
  );

  @override
  RhetoriqueColors copyWith({
    Color? background,
    Color? card,
    Color? surfaceElevated,
    Color? border,
    Color? primaryText,
    Color? ink,
    Color? gold,
    Color? goldLight,
    Color? appBarBg,
    Color? buttonBg,
    Color? success,
    Color? error,
    Color? warning,
    bool? isDark,
  }) {
    return RhetoriqueColors(
      background: background ?? this.background,
      card: card ?? this.card,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      primaryText: primaryText ?? this.primaryText,
      ink: ink ?? this.ink,
      gold: gold ?? this.gold,
      goldLight: goldLight ?? this.goldLight,
      appBarBg: appBarBg ?? this.appBarBg,
      buttonBg: buttonBg ?? this.buttonBg,
      success: success ?? this.success,
      error: error ?? this.error,
      warning: warning ?? this.warning,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  RhetoriqueColors lerp(ThemeExtension<RhetoriqueColors>? other, double t) {
    if (other is! RhetoriqueColors) return this;
    return RhetoriqueColors(
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldLight: Color.lerp(goldLight, other.goldLight, t)!,
      appBarBg: Color.lerp(appBarBg, other.appBarBg, t)!,
      buttonBg: Color.lerp(buttonBg, other.buttonBg, t)!,
      success: Color.lerp(success, other.success, t)!,
      error: Color.lerp(error, other.error, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension RhetoriqueThemeContext on BuildContext {
  RhetoriqueColors get rc =>
      Theme.of(this).extension<RhetoriqueColors>() ?? RhetoriqueColors.parchemin;
}
