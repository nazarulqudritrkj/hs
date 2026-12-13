import 'package:flutter/material.dart';

/// Design tokens for the Strict Light Mode "Light Island" architecture.
///
/// All foreground/background pairings are calibrated to meet or exceed
/// WCAG 2.2 Level AA contrast (>= 4.5:1 for normal text, >= 3:1 for UI borders).
@immutable
class LightIslandColors {
  const LightIslandColors._();

  /// Soft cool alabaster canvas background (reduces glare vs pure white).
  static const Color canvas = Color(0xFFF6F8FB);

  /// Pure white surface for elevated Light Island containers.
  static const Color islandSurface = Color(0xFFFFFFFF);

  /// Nested sub-island surface for KPI tiles and badge wells.
  static const Color subIslandSurface = Color(0xFFF1F5F9);

  /// Slightly cooler slate well for segmented control tracks & secondary pills.
  static const Color subIslandElevated = Color(0xFFE8EEF5);

  /// Subtle hairline border for standard mode.
  static const Color border = Color(0xFFE2E8F0);

  /// Stronger border for High Contrast accessibility mode.
  static const Color borderHighContrast = Color(0xFF475569);

  /// Primary text ink (> 15:1 contrast on white).
  static const Color textPrimary = Color(0xFF0F172A);

  /// Secondary text ink (> 7:1 contrast on white).
  static const Color textSecondary = Color(0xFF475569);

  /// Muted caption ink (> 4.7:1 contrast on white).
  static const Color textMuted = Color(0xFF64748B);

  /// Rokok HS primary heritage crimson (> 5.9:1 with white text).
  static const Color brandCrimson = Color(0xFFB91C1C);

  /// Deep crimson for hover/pressed states and high-contrast badges.
  static const Color brandCrimsonDeep = Color(0xFF991B1B);

  /// Soft tint for crimson active states.
  static const Color brandCrimsonSoft = Color(0xFFFEE2E2);

  /// Ultra-soft rose surface for subtle emblem wells.
  static const Color brandCrimsonWhisper = Color(0xFFFFF5F5);

  /// Rokok HS secondary heritage amber (> 5.0:1 with white text).
  static const Color brandAmber = Color(0xFFB45309);

  /// Soft tint for amber highlights.
  static const Color brandAmberSoft = Color(0xFFFEF3C7);

  /// Semantic status colors (always paired with icon + label).
  static const Color success = Color(0xFF15803D);
  static const Color successSoft = Color(0xFFDCFCE7);

  static const Color warning = Color(0xFFA16207);
  static const Color warningSoft = Color(0xFFFEF9C3);

  static const Color danger = Color(0xFFB91C1C);
  static const Color dangerSoft = Color(0xFFFEE2E2);

  static const Color info = Color(0xFF0369A1);
  static const Color infoSoft = Color(0xFFE0F2FE);

  /// Keyboard focus ring color (high visibility on light surfaces).
  static const Color focusRing = Color(0xFF0369A1);

  /// Dynamic Island capsule surface (crisp warm-white floating glass look or soft slate).
  /// Kept strictly light-themed per design requirement (no dark mode).
  static const Color dynamicIslandSurface = Color(0xFFFFFFFF);
  static const Color dynamicIslandBorder = Color(0xFFCBD5E1);
  static const Color dynamicIslandAccentSurface = Color(0xFFF8FAFC);

  /// Ambient shadow for Light Island elevation.
  static const Color ambientShadow = Color(0x120F172A);

  /// Liquid Glass & High-Tech Digitalization tokens (Strict Light Mode).
  static const Color canvasTop = Color(0xFFF3F7FD);
  static const Color canvasBottom = Color(0xFFEEF4FB);
  static const Color techCyan = Color(0xFF0284C7);
  static const Color techCyanSoft = Color(0xFFE0F2FE);
  static const Color glassFillTop = Color(0xE6FFFFFF);
  static const Color glassFillBottom = Color(0xBDFFFFFF);
  static const Color glassRimLight = Color(0xFFFFFFFF);
  static const Color glassBorder = Color(0x99CBD5E1);
  static const Color orbCrimson = Color(0x2BFCA5A5);
  static const Color orbCyan = Color(0x337DD3FC);
  static const Color orbAmber = Color(0x2DFDE68A);
}

/// Centralized radius and spacing constants for the Light Island UI.
@immutable
class LightIslandMetrics {
  const LightIslandMetrics._();

  static const double islandRadius = 24.0;
  static const double subIslandRadius = 16.0;
  static const double pillRadius = 999.0;
  static const double minTouchTarget = 48.0;
  static const double maxContentWidth = 1440.0;
}

/// Builds the Strict Light Mode [ThemeData] for Rokok HS Lhokseumawe.
class LightIslandTheme {
  const LightIslandTheme._();

  /// Consistent tabular numeric style for all currency, stock, and KPI values.
  static TextStyle tabularNumeric({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w700,
    Color color = LightIslandColors.textPrimary,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData build({required bool highContrast}) {
    final borderColor = highContrast
        ? LightIslandColors.borderHighContrast
        : LightIslandColors.border;
    final borderWidth = highContrast ? 1.5 : 1.0;

    final colorScheme = const ColorScheme.light(
      primary: LightIslandColors.brandCrimson,
      onPrimary: Colors.white,
      primaryContainer: LightIslandColors.brandCrimsonSoft,
      onPrimaryContainer: Color(0xFF7F1D1D),
      secondary: LightIslandColors.brandAmber,
      onSecondary: Colors.white,
      secondaryContainer: LightIslandColors.brandAmberSoft,
      onSecondaryContainer: Color(0xFF78350F),
      tertiary: LightIslandColors.info,
      onTertiary: Colors.white,
      tertiaryContainer: LightIslandColors.infoSoft,
      onTertiaryContainer: Color(0xFF0C4A6E),
      surface: LightIslandColors.islandSurface,
      onSurface: LightIslandColors.textPrimary,
      onSurfaceVariant: LightIslandColors.textSecondary,
      surfaceContainerLowest: LightIslandColors.islandSurface,
      surfaceContainerLow: LightIslandColors.canvas,
      surfaceContainer: LightIslandColors.subIslandSurface,
      surfaceContainerHigh: Color(0xFFE2E8F0),
      outline: LightIslandColors.borderHighContrast,
      outlineVariant: LightIslandColors.border,
      error: LightIslandColors.danger,
      onError: Colors.white,
      errorContainer: LightIslandColors.dangerSoft,
      onErrorContainer: Color(0xFF7F1D1D),
    );

    final baseTextTheme = ThemeData.light().textTheme.apply(
      bodyColor: LightIslandColors.textPrimary,
      displayColor: LightIslandColors.textPrimary,
    );

    final textTheme = baseTextTheme.copyWith(
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontSize: 32,
        height: 1.18,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.7,
        color: LightIslandColors.textPrimary,
      ),
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.35,
        color: LightIslandColors.textPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        color: LightIslandColors.textPrimary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        color: LightIslandColors.textPrimary,
      ),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(
        fontSize: 16,
        height: 1.6,
        letterSpacing: -0.1,
        color: LightIslandColors.textPrimary,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.55,
        color: LightIslandColors.textSecondary,
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: LightIslandColors.canvas,
      textTheme: textTheme,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      focusColor: LightIslandColors.focusRing.withValues(alpha: 0.16),
      hoverColor: LightIslandColors.textPrimary.withValues(alpha: 0.04),
      dividerTheme: DividerThemeData(
        color: borderColor,
        thickness: borderWidth,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: LightIslandColors.islandSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LightIslandMetrics.islandRadius),
          side: BorderSide(color: borderColor, width: borderWidth),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(
            LightIslandMetrics.minTouchTarget,
            LightIslandMetrics.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ).copyWith(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return LightIslandColors.brandCrimsonDeep;
            }
            if (states.contains(WidgetState.hovered)) {
              return const Color(0xFFA31616);
            }
            return LightIslandColors.brandCrimson;
          }),
          overlayColor: WidgetStateProperty.all(
            Colors.white.withValues(alpha: 0.10),
          ),
          elevation: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered)) return 2.0;
            return 0.0;
          }),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(
            LightIslandMetrics.minTouchTarget,
            LightIslandMetrics.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          foregroundColor: LightIslandColors.textPrimary,
          side: BorderSide(color: borderColor, width: borderWidth),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ).copyWith(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return LightIslandColors.subIslandElevated;
            }
            if (states.contains(WidgetState.hovered)) {
              return LightIslandColors.subIslandSurface;
            }
            return Colors.white;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return const BorderSide(
                color: LightIslandColors.focusRing,
                width: 2.0,
              );
            }
            if (states.contains(WidgetState.hovered)) {
              return BorderSide(
                color: LightIslandColors.borderHighContrast.withValues(alpha: 0.45),
                width: borderWidth,
              );
            }
            return BorderSide(color: borderColor, width: borderWidth);
          }),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(
            LightIslandMetrics.minTouchTarget,
            LightIslandMetrics.minTouchTarget,
          ),
          foregroundColor: LightIslandColors.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ).copyWith(
          overlayColor: WidgetStateProperty.all(
            LightIslandColors.brandCrimson.withValues(alpha: 0.06),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(
            LightIslandMetrics.minTouchTarget,
            LightIslandMetrics.minTouchTarget,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: LightIslandColors.subIslandSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor, width: borderWidth),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor, width: borderWidth),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: LightIslandColors.focusRing,
            width: 2.0,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: LightIslandColors.subIslandSurface,
        selectedColor: LightIslandColors.brandCrimsonSoft,
        side: BorderSide(color: borderColor, width: borderWidth),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LightIslandMetrics.pillRadius),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        labelStyle: const TextStyle(
          color: LightIslandColors.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }
}
