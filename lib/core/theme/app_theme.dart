import 'package:material_ui/material_ui.dart';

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

  // For read-only external content (e.g. an imported Google Calendar
  // event) that needs to visually read as "not one of ours" without
  // reaching for a generic Material blue/grey that clashes with the warm
  // palette above — a muted slate that still sits in the same family.
  static const Color externalEventAccent = Color(0xFF5C7A8A);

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

  // A deliberate 5-tier depth hierarchy — background, then four
  // progressively lighter container tiers matching Material 3's own
  // surfaceContainerLowest/Low/(mid)/High/Highest roles, each a distinct
  // step rather than two tiers collapsed onto the same color. Same idea as
  // a "layered elevation" system, expressed in our own warm
  // terracotta-on-paper/graphite language rather than a neutral ivory or
  // stock Material gray one — every screen reads these through
  // ColorScheme.surfaceContainer* (surfaceContainerLow is already consumed
  // by matrix/daily item rows; the rest are available for stock Material
  // widgets — NavigationBar, SearchBar, Menu — that rely on those tiers
  // being visually distinct), so tuning them here (see _base's
  // ColorScheme.copyWith) reaches the whole app without touching each
  // screen.
  static const List<Color> _lightLayers = [
    Color(0xFFF8F1E4), // 0 lowest container
    Color(0xFFF5EAD9), // 1 low container (card / list rows)
    Color(0xFFF0E2CB), // 2 container
    Color(0xFFEEDEC7), // 3 high container (nested surface, inputs)
    Color(0xFFFFFFFF), // 4 highest container (dialogs, drag feedback)
  ];
  static const List<Color> _darkLayers = [
    Color(0xFF262019), // 0 lowest container
    Color(0xFF2B2521), // 1 low container (card / list rows)
    Color(0xFF322B25), // 2 container
    Color(0xFF362E28), // 3 high container (nested surface, inputs)
    Color(0xFF433A32), // 4 highest container (dialogs, drag feedback)
  ];

  static Color layer(Brightness brightness, int index) =>
      (brightness == Brightness.dark ? _darkLayers : _lightLayers)[index];
}

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.terracotta,
      brightness: Brightness.light,
      surface: AppColors.paperCream,
    ).copyWith(
      surfaceContainerLowest: AppColors.layer(Brightness.light, 0),
      surfaceContainerLow: AppColors.layer(Brightness.light, 1),
      surfaceContainer: AppColors.layer(Brightness.light, 2),
      surfaceContainerHigh: AppColors.layer(Brightness.light, 3),
      surfaceContainerHighest: AppColors.layer(Brightness.light, 4),
    );
    return _base(scheme);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.terracotta,
      brightness: Brightness.dark,
      surface: AppColors.graphiteInk,
    ).copyWith(
      surfaceContainerLowest: AppColors.layer(Brightness.dark, 0),
      surfaceContainerLow: AppColors.layer(Brightness.dark, 1),
      surfaceContainer: AppColors.layer(Brightness.dark, 2),
      surfaceContainerHigh: AppColors.layer(Brightness.dark, 3),
      surfaceContainerHighest: AppColors.layer(Brightness.dark, 4),
    );
    return _base(scheme);
  }

  static ThemeData _base(ColorScheme scheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      cardTheme: CardThemeData(
        elevation: 1,
        color: scheme.surfaceContainerLow,
        shadowColor: AppColors.terracotta.withValues(alpha: 0.18),
        surfaceTintColor: Colors.transparent,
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
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
