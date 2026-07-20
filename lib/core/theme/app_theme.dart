import 'package:flutter/material.dart';

/// TimePlanner's visual identity: a warm "study journal" material language —
/// terracotta ink accents over paper-cream / graphite surfaces, rather than
/// generic Material blue or a copied dark-glass look. Soft 20px rounded
/// cards with low-elevation warm-tinted shadows stand in for a heavier
/// neumorphic or glass treatment.
class AppColors {
  AppColors._();

  // Brand seed: terracotta ink (primary) + deep teal (secondary).
  static const Color terracotta = Color(0xFFC96342);
  static const Color deepTeal = Color(0xFF1F3A3D);
  static const Color paperCream = Color(0xFFFBF4EC);
  static const Color graphiteInk = Color(0xFF211D1A);

  // Eisenhower quadrant palette — distinct hues, equal saturation/lightness
  // so no quadrant visually dominates.
  static const Color quadrantDoNow = Color(0xFFC96342); // urgent+important
  static const Color quadrantSchedule = Color(0xFF3E7C6B); // important, not urgent
  static const Color quadrantDelegate = Color(0xFFC9A24A); // urgent, not important
  static const Color quadrantEliminate = Color(0xFF8A8378); // neither

  static const List<Color> subjectPalette = [
    Color(0xFFC96342), // terracotta
    Color(0xFF3E7C6B), // teal
    Color(0xFFC9A24A), // ochre
    Color(0xFF6E5B9E), // plum
    Color(0xFF3F6FA8), // steel blue
    Color(0xFFB3564F), // brick
    Color(0xFF5A8B4C), // moss
    Color(0xFF9C6B9E), // orchid
  ];
}

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.terracotta,
      brightness: Brightness.light,
      surface: AppColors.paperCream,
    );
    return _base(scheme);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.terracotta,
      brightness: Brightness.dark,
      surface: AppColors.graphiteInk,
    );
    return _base(scheme);
  }

  static ThemeData _base(ColorScheme scheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shadowColor: AppColors.terracotta.withValues(alpha: 0.18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: EdgeInsets.zero,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      textTheme: const TextTheme().apply(
        fontFamily: 'Roboto',
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide.none,
        labelStyle: TextStyle(color: scheme.onSurface, fontSize: 13),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    );
  }
}
