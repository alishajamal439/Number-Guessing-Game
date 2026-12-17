import 'package:flutter/material.dart';

/// App ke saare custom colors yahan hain (Light + Dark).
/// Screens mein colors hamesha `context.palette` se lein,
/// kabhi `Colors.white` / `Color(0xFF...)` direct na likhein.
class AppPalette {
  const AppPalette._({
    required this.gradient,
    required this.card,
    required this.cardAlt,
    required this.border,
    required this.outline,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.primary,
    required this.onPrimary,
    required this.success,
    required this.successBg,
    required this.high,
    required this.low,
    required this.error,
    required this.inputFill,
    required this.inputText,
    required this.inputHint,
  });

  final List<Color> gradient;
  final Color card;
  final Color cardAlt;
  final Color border;
  final Color outline;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color primary;
  final Color onPrimary;
  final Color success;
  final Color successBg;
  final Color high;
  final Color low;
  final Color error;
  final Color inputFill;
  final Color inputText;
  final Color inputHint;

  static const dark = AppPalette._(
    gradient: [Color(0xFF100044), Color(0xFF240078), Color(0xFF100044)],
    card: Color(0xFF211064),
    cardAlt: Color(0xFF32158A),
    border: Color(0xFF7025F5),
    outline: Color(0xFFB66AFF),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xB3FFFFFF),
    accent: Color(0xFFFFC857),
    primary: Color(0xFF8B27F5),
    onPrimary: Color(0xFFFFFFFF),
    success: Color(0xFF4ADE80),
    successBg: Color(0xFF174B55),
    high: Color(0xFFFFB074),
    low: Color(0xFF7DD3FC),
    error: Color(0xFFFF6B6B),
    inputFill: Color(0xFF2D1A80),
    inputText: Color(0xFFFFFFFF),
    inputHint: Color(0x99FFFFFF),
  );

  static const light = AppPalette._(
    gradient: [Color(0xFFF8F4FF), Color(0xFFEADCFF), Color(0xFFF8F4FF)],
    card: Color(0xFFFFFFFF),
    cardAlt: Color(0xFFF0E7FF),
    border: Color(0xFFC9B2F5),
    outline: Color(0xFF8B5CF6),
    textPrimary: Color(0xFF1E1147),
    textSecondary: Color(0xFF5B4F86),
    accent: Color(0xFFB45309),
    primary: Color(0xFF6D28D9),
    onPrimary: Color(0xFFFFFFFF),
    success: Color(0xFF15803D),
    successBg: Color(0xFFDCFCE7),
    high: Color(0xFFC2410C),
    low: Color(0xFF0369A1),
    error: Color(0xFFDC2626),
    inputFill: Color(0xFFFFFFFF),
    inputText: Color(0xFF1E1147),
    inputHint: Color(0xFF8A7FB0),
  );

  static AppPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

extension AppPaletteX on BuildContext {
  AppPalette get palette => AppPalette.of(this);
}

class AppTheme {
  static ThemeData get dark => _build(AppPalette.dark, Brightness.dark);
  static ThemeData get light => _build(AppPalette.light, Brightness.light);

  static ThemeData _build(AppPalette p, Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: p.primary,
      brightness: brightness,
    ).copyWith(
      primary: p.primary,
      onPrimary: p.onPrimary,
      surface: p.card,
      onSurface: p.textPrimary,
      error: p.error,
    );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(30),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Roboto',
      scaffoldBackgroundColor: p.gradient.first,
      iconTheme: IconThemeData(color: p.textPrimary),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
          disabledBackgroundColor: p.primary.withValues(alpha: .35),
          disabledForegroundColor: p.onPrimary.withValues(alpha: .6),
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.textPrimary,
          side: BorderSide(color: p.outline, width: 2),
          shape: buttonShape,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.cardAlt,
        contentTextStyle: TextStyle(color: p.textPrimary),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent),
    );
  }
}
