import 'package:material_ui/material_ui.dart';

/// Semantic colors. The raw brand constants are brightness-agnostic;
/// anything drawn as text or an icon MUST go through [AppColors.correct],
/// [AppColors.wrong] or [AppColors.warning], which return a shade that
/// meets WCAG AA (>= 4.5:1) against the current theme's surfaces.
class AppColors {
  // Road identity: asphalt surfaces, road-sign yellow, white text.
  static const Color seed = Color(0xFFFFC400); // road-sign yellow
  static const Color asphalt = Color(0xFF1C1C1E);
  static const Color asphaltDeep = Color(0xFF0B0B0C);
  static const Color roadLine = Color(0xFFFFFFFF);
  static const Color roadPaint = Color(0xFFC9C9D1);

  // The app is asphalt-first in both brightnesses, so "light" shades are
  // AA on asphalt (#1C1C1E) and the dark ones on #0B0B0C.
  static const Color _correctLight = Color(0xFF7BD89B); // 8.6:1
  static const Color _wrongLight = Color(0xFFFF8A80); //   red, 7.4:1
  static const Color _warningLight = Color(0xFFFFC400); // road yellow

  static const Color _correctDark = Color(0xFF7BD89B); // 11.4:1
  static const Color _wrongDark = Color(0xFFFF8A80); //    9.7:1
  static const Color _warningDark = Color(0xFFFFC400); // 12.8:1

  static bool _isLight(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light;

  static Color correct(BuildContext context) =>
      _isLight(context) ? _correctLight : _correctDark;
  static Color wrong(BuildContext context) =>
      _isLight(context) ? _wrongLight : _wrongDark;
  static Color warning(BuildContext context) =>
      _isLight(context) ? _warningLight : _warningDark;

  /// Translucent fill behind a correct/wrong choice tile. Alpha only,
  /// drawn under regular onSurface text, so it carries no contrast duty.
  static Color correctFill(BuildContext context) =>
      correct(context).withValues(alpha: 0.12);
  static Color wrongFill(BuildContext context) =>
      wrong(context).withValues(alpha: 0.12);
}

class AppTheme {
  static ThemeData build(Brightness brightness) {
    // Asphalt-first: both brightnesses sit on a dark road surface, the
    // light one a shade lighter than the dark one.
    final surface = brightness == Brightness.light
        ? AppColors.asphalt
        : AppColors.asphaltDeep;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.seed,
          brightness: Brightness.dark,
        ).copyWith(
          surface: surface,
          onSurface: AppColors.roadLine,
          onSurfaceVariant: AppColors.roadPaint,
          primary: AppColors.seed,
          onPrimary: AppColors.asphaltDeep,
        );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final textTheme = base.textTheme.apply(
      fontFamily: 'Barlow',
      fontFamilyFallback: const ['Almarai'],
    );
    TextStyle? condensed(TextStyle? s) => s?.copyWith(
      fontFamily: 'BarlowCondensed',
      fontFamilyFallback: const ['Barlow', 'Almarai'],
      fontWeight: FontWeight.w600,
    );
    final headings = textTheme.copyWith(
      displayLarge: condensed(textTheme.displayLarge),
      displayMedium: condensed(textTheme.displayMedium),
      displaySmall: condensed(textTheme.displaySmall),
      headlineLarge: condensed(textTheme.headlineLarge),
      headlineMedium: condensed(textTheme.headlineMedium),
      headlineSmall: condensed(textTheme.headlineSmall),
      titleLarge: condensed(textTheme.titleLarge),
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Barlow',
      textTheme: headings,
      primaryTextTheme: headings,
      scaffoldBackgroundColor: surface,
      colorScheme: scheme,
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      appBarTheme: const AppBarTheme(centerTitle: false),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
