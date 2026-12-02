import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Custom ThemeExtension exposing Stitch UI surface hierarchy, blueprint
/// accents, and semantic metrology tokens across light and dark modes.
@immutable
class AppMetrologyColors extends ThemeExtension<AppMetrologyColors> {
  const AppMetrologyColors({
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.primaryFixed,
    required this.onPrimaryFixed,
    required this.secondaryFixed,
    required this.onSecondaryFixed,
    required this.tertiaryFixed,
    required this.onTertiaryFixed,
    required this.calibratedBorder,
    required this.blueprintStroke,
    required this.blueprintGrid,
    required this.toleranceGreen,
    required this.warningOrange,
    required this.errorRed,
  });

  final Color surfaceContainerLowest;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color primaryFixed;
  final Color onPrimaryFixed;
  final Color secondaryFixed;
  final Color onSecondaryFixed;
  final Color tertiaryFixed;
  final Color onTertiaryFixed;
  final Color calibratedBorder;
  final Color blueprintStroke;
  final Color blueprintGrid;
  final Color toleranceGreen;
  final Color warningOrange;
  final Color errorRed;

  static const AppMetrologyColors light = AppMetrologyColors(
    surfaceContainerLowest: AppColors.surfaceContainerLowest,
    surfaceContainerLow: AppColors.surfaceContainerLow,
    surfaceContainer: AppColors.surfaceContainer,
    surfaceContainerHigh: AppColors.surfaceContainerHigh,
    surfaceContainerHighest: AppColors.surfaceContainerHighest,
    primaryFixed: AppColors.primaryFixed,
    onPrimaryFixed: AppColors.onPrimaryFixed,
    secondaryFixed: AppColors.secondaryFixed,
    onSecondaryFixed: AppColors.onSecondaryFixed,
    tertiaryFixed: AppColors.tertiaryFixed,
    onTertiaryFixed: AppColors.onTertiaryFixed,
    calibratedBorder: AppColors.calibratedSteelBorder,
    blueprintStroke: AppColors.deepNavalSlate,
    blueprintGrid: AppColors.calibratedSteelBorder,
    toleranceGreen: AppColors.toleranceGreen,
    warningOrange: AppColors.warningOrange,
    errorRed: AppColors.errorRed,
  );

  static const AppMetrologyColors dark = AppMetrologyColors(
    surfaceContainerLowest: AppColors.darkSurfaceContainerLowest,
    surfaceContainerLow: AppColors.darkSurfaceContainerLow,
    surfaceContainer: AppColors.darkSurfaceContainer,
    surfaceContainerHigh: AppColors.darkSurfaceContainerHigh,
    surfaceContainerHighest: AppColors.darkSurfaceContainerHighest,
    primaryFixed: Color(0xFF1D3A6E),
    onPrimaryFixed: AppColors.primaryFixed,
    secondaryFixed: Color(0xFF243B5E),
    onSecondaryFixed: AppColors.secondaryFixed,
    tertiaryFixed: Color(0xFF0A4732),
    onTertiaryFixed: AppColors.tertiaryFixed,
    calibratedBorder: AppColors.darkOutlineVariant,
    blueprintStroke: AppColors.darkPrimary,
    blueprintGrid: AppColors.darkSurfaceContainerHigh,
    toleranceGreen: AppColors.darkTertiary,
    warningOrange: AppColors.warningOrange,
    errorRed: AppColors.darkError,
  );

  @override
  AppMetrologyColors copyWith({
    Color? surfaceContainerLowest,
    Color? surfaceContainerLow,
    Color? surfaceContainer,
    Color? surfaceContainerHigh,
    Color? surfaceContainerHighest,
    Color? primaryFixed,
    Color? onPrimaryFixed,
    Color? secondaryFixed,
    Color? onSecondaryFixed,
    Color? tertiaryFixed,
    Color? onTertiaryFixed,
    Color? calibratedBorder,
    Color? blueprintStroke,
    Color? blueprintGrid,
    Color? toleranceGreen,
    Color? warningOrange,
    Color? errorRed,
  }) {
    return AppMetrologyColors(
      surfaceContainerLowest:
          surfaceContainerLowest ?? this.surfaceContainerLowest,
      surfaceContainerLow: surfaceContainerLow ?? this.surfaceContainerLow,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
      surfaceContainerHighest:
          surfaceContainerHighest ?? this.surfaceContainerHighest,
      primaryFixed: primaryFixed ?? this.primaryFixed,
      onPrimaryFixed: onPrimaryFixed ?? this.onPrimaryFixed,
      secondaryFixed: secondaryFixed ?? this.secondaryFixed,
      onSecondaryFixed: onSecondaryFixed ?? this.onSecondaryFixed,
      tertiaryFixed: tertiaryFixed ?? this.tertiaryFixed,
      onTertiaryFixed: onTertiaryFixed ?? this.onTertiaryFixed,
      calibratedBorder: calibratedBorder ?? this.calibratedBorder,
      blueprintStroke: blueprintStroke ?? this.blueprintStroke,
      blueprintGrid: blueprintGrid ?? this.blueprintGrid,
      toleranceGreen: toleranceGreen ?? this.toleranceGreen,
      warningOrange: warningOrange ?? this.warningOrange,
      errorRed: errorRed ?? this.errorRed,
    );
  }

  @override
  AppMetrologyColors lerp(ThemeExtension<AppMetrologyColors>? other, double t) {
    if (other is! AppMetrologyColors) return this;
    return AppMetrologyColors(
      surfaceContainerLowest:
          Color.lerp(surfaceContainerLowest, other.surfaceContainerLowest, t)!,
      surfaceContainerLow:
          Color.lerp(surfaceContainerLow, other.surfaceContainerLow, t)!,
      surfaceContainer:
          Color.lerp(surfaceContainer, other.surfaceContainer, t)!,
      surfaceContainerHigh:
          Color.lerp(surfaceContainerHigh, other.surfaceContainerHigh, t)!,
      surfaceContainerHighest: Color.lerp(
          surfaceContainerHighest, other.surfaceContainerHighest, t)!,
      primaryFixed: Color.lerp(primaryFixed, other.primaryFixed, t)!,
      onPrimaryFixed: Color.lerp(onPrimaryFixed, other.onPrimaryFixed, t)!,
      secondaryFixed: Color.lerp(secondaryFixed, other.secondaryFixed, t)!,
      onSecondaryFixed:
          Color.lerp(onSecondaryFixed, other.onSecondaryFixed, t)!,
      tertiaryFixed: Color.lerp(tertiaryFixed, other.tertiaryFixed, t)!,
      onTertiaryFixed: Color.lerp(onTertiaryFixed, other.onTertiaryFixed, t)!,
      calibratedBorder:
          Color.lerp(calibratedBorder, other.calibratedBorder, t)!,
      blueprintStroke: Color.lerp(blueprintStroke, other.blueprintStroke, t)!,
      blueprintGrid: Color.lerp(blueprintGrid, other.blueprintGrid, t)!,
      toleranceGreen: Color.lerp(toleranceGreen, other.toleranceGreen, t)!,
      warningOrange: Color.lerp(warningOrange, other.warningOrange, t)!,
      errorRed: Color.lerp(errorRed, other.errorRed, t)!,
    );
  }
}

/// Metrology typography tokens matching `DESIGN.md`:
/// - `Inter` for headlines & body text
/// - `JetBrains Mono` with tabular figures (`tnum`) for labels, badges & numeric readouts.
abstract final class AppTextStyles {
  static const List<FontFeature> _tabular = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static TextStyle headlineLg(Color color) => GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 40 / 32,
        letterSpacing: -0.64,
        color: color,
      );

  static TextStyle headlineLgMobile(Color color) => GoogleFonts.inter(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        height: 32 / 26,
        letterSpacing: -0.26,
        color: color,
      );

  static TextStyle headlineMd(Color color) => GoogleFonts.inter(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 28 / 22,
        letterSpacing: -0.22,
        color: color,
      );

  static TextStyle headlineSm(Color color) => GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 24 / 18,
        color: color,
      );

  static TextStyle bodyLg(Color color) => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 24 / 16,
        color: color,
      );

  static TextStyle bodyMd(Color color) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
        color: color,
      );

  static TextStyle bodySm(Color color) => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 16 / 12,
        color: color,
      );

  static TextStyle labelLg(Color color) => GoogleFonts.jetBrainsMono(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 20 / 14,
        letterSpacing: 0.28,
        fontFeatures: _tabular,
        color: color,
      );

  static TextStyle labelMd(Color color) => GoogleFonts.jetBrainsMono(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 16 / 12,
        letterSpacing: 0.48,
        fontFeatures: _tabular,
        color: color,
      );

  static TextStyle labelSm(Color color) => GoogleFonts.jetBrainsMono(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        height: 14 / 10,
        letterSpacing: 0.60,
        fontFeatures: _tabular,
        color: color,
      );

  static TextStyle numericDisplay(Color color) => GoogleFonts.jetBrainsMono(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 36 / 28,
        letterSpacing: -0.56,
        fontFeatures: _tabular,
        color: color,
      );

  static TextStyle numericTable(Color color) => GoogleFonts.jetBrainsMono(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 18 / 13,
        letterSpacing: 0,
        fontFeatures: _tabular,
        color: color,
      );
}

/// Builds the MetalCalc Light ("Engineering Light") and Dark ("High-Contrast
/// Technical") Material 3 themes.
abstract final class AppTheme {
  static const double radiusSm = 4;
  static const double radiusDefault = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;

  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.primaryContainer,
    onPrimaryContainer: AppColors.onPrimaryContainer,
    secondary: AppColors.secondary,
    onSecondary: AppColors.onSecondary,
    secondaryContainer: AppColors.secondaryContainer,
    onSecondaryContainer: AppColors.onSecondaryContainer,
    tertiary: AppColors.tertiary,
    onTertiary: AppColors.onTertiary,
    tertiaryContainer: AppColors.tertiaryContainer,
    onTertiaryContainer: AppColors.onTertiaryContainer,
    error: AppColors.error,
    onError: AppColors.onError,
    errorContainer: AppColors.errorContainer,
    onErrorContainer: AppColors.onErrorContainer,
    surface: AppColors.surface,
    onSurface: AppColors.onSurface,
    surfaceContainerLowest: AppColors.surfaceContainerLowest,
    surfaceContainerLow: AppColors.surfaceContainerLow,
    surfaceContainer: AppColors.surfaceContainer,
    surfaceContainerHigh: AppColors.surfaceContainerHigh,
    surfaceContainerHighest: AppColors.surfaceContainerHighest,
    onSurfaceVariant: AppColors.onSurfaceVariant,
    outline: AppColors.outline,
    outlineVariant: AppColors.outlineVariant,
    inverseSurface: AppColors.inverseSurface,
    onInverseSurface: AppColors.inverseOnSurface,
    inversePrimary: AppColors.inversePrimary,
    surfaceTint: AppColors.surfaceTint,
  );

  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.darkPrimary,
    onPrimary: AppColors.darkOnPrimary,
    primaryContainer: AppColors.darkPrimaryContainer,
    onPrimaryContainer: AppColors.darkOnPrimaryContainer,
    secondary: AppColors.darkSecondary,
    onSecondary: AppColors.onSecondaryFixed,
    secondaryContainer: Color(0xFF243B5E),
    onSecondaryContainer: AppColors.secondaryFixed,
    tertiary: AppColors.darkTertiary,
    onTertiary: AppColors.darkOnTertiary,
    tertiaryContainer: AppColors.tertiaryContainer,
    onTertiaryContainer: AppColors.onTertiaryContainer,
    error: AppColors.darkError,
    onError: AppColors.darkOnError,
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: AppColors.darkSurface,
    onSurface: AppColors.darkOnSurface,
    surfaceContainerLowest: AppColors.darkSurfaceContainerLowest,
    surfaceContainerLow: AppColors.darkSurfaceContainerLow,
    surfaceContainer: AppColors.darkSurfaceContainer,
    surfaceContainerHigh: AppColors.darkSurfaceContainerHigh,
    surfaceContainerHighest: AppColors.darkSurfaceContainerHighest,
    onSurfaceVariant: AppColors.darkOnSurfaceVariant,
    outline: AppColors.darkOutline,
    outlineVariant: AppColors.darkOutlineVariant,
    inverseSurface: AppColors.surfaceContainerLow,
    onInverseSurface: AppColors.onSurface,
    inversePrimary: AppColors.primary,
    surfaceTint: AppColors.darkPrimary,
  );

  static ThemeData get lightTheme => _buildTheme(
        colorScheme: _lightColorScheme,
        metrologyColors: AppMetrologyColors.light,
      );

  static ThemeData get darkTheme => _buildTheme(
        colorScheme: _darkColorScheme,
        metrologyColors: AppMetrologyColors.dark,
      );

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required AppMetrologyColors metrologyColors,
  }) {
    final baseTextTheme = colorScheme.brightness == Brightness.dark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;

    final textTheme = baseTextTheme.copyWith(
      displayLarge: AppTextStyles.numericDisplay(colorScheme.onSurface),
      displayMedium: AppTextStyles.headlineLg(colorScheme.onSurface),
      displaySmall: AppTextStyles.headlineLgMobile(colorScheme.onSurface),
      headlineLarge: AppTextStyles.headlineLg(colorScheme.onSurface),
      headlineMedium: AppTextStyles.headlineMd(colorScheme.onSurface),
      headlineSmall: AppTextStyles.headlineSm(colorScheme.onSurface),
      titleLarge: AppTextStyles.headlineSm(colorScheme.onSurface),
      titleMedium: AppTextStyles.bodyLg(colorScheme.onSurface).copyWith(
        fontWeight: FontWeight.w600,
      ),
      titleSmall: AppTextStyles.bodyMd(colorScheme.onSurface).copyWith(
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: AppTextStyles.bodyLg(colorScheme.onSurface),
      bodyMedium: AppTextStyles.bodyMd(colorScheme.onSurface),
      bodySmall: AppTextStyles.bodySm(colorScheme.onSurfaceVariant),
      labelLarge: AppTextStyles.labelLg(colorScheme.onSurface),
      labelMedium: AppTextStyles.labelMd(colorScheme.onSurfaceVariant),
      labelSmall: AppTextStyles.labelSm(colorScheme.onSurfaceVariant),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[metrologyColors],
      appBarTheme: AppBarTheme(
        backgroundColor: metrologyColors.surfaceContainerLowest,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: AppTextStyles.headlineSm(colorScheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: metrologyColors.surfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          side: BorderSide(color: metrologyColors.calibratedBorder, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: metrologyColors.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        hintStyle: AppTextStyles.bodyMd(colorScheme.outline),
        labelStyle: AppTextStyles.labelMd(colorScheme.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusDefault),
          borderSide: BorderSide(color: metrologyColors.calibratedBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusDefault),
          borderSide: BorderSide(color: metrologyColors.calibratedBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusDefault),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusDefault),
          borderSide: BorderSide(color: colorScheme.error),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primaryContainer,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size.fromHeight(48),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusDefault),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          minimumSize: const Size.fromHeight(48),
          side: BorderSide(color: metrologyColors.blueprintStroke, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusDefault),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: metrologyColors.surfaceContainerHigh,
        selectedColor: colorScheme.primary,
        secondarySelectedColor: colorScheme.primary,
        checkmarkColor: colorScheme.onPrimary,
        labelStyle: AppTextStyles.labelMd(
          WidgetStateColor.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return colorScheme.onSurface.withValues(alpha: 0.38);
            }
            if (states.contains(WidgetState.selected)) {
              return colorScheme.onPrimary;
            }
            return colorScheme.onSurfaceVariant;
          }),
        ),
        secondaryLabelStyle: AppTextStyles.labelMd(colorScheme.onPrimary),
        shape: const StadiumBorder(),
        side: BorderSide.none,
      ),
      dividerTheme: DividerThemeData(
        color: metrologyColors.calibratedBorder,
        thickness: 1,
        space: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: metrologyColors.surfaceContainerLowest,
        indicatorColor: metrologyColors.primaryFixed,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
          final isSelected = states.contains(WidgetState.selected);
          return AppTextStyles.labelSm(
            isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          ).copyWith(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color:
                isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          );
        }),
      ),
    );
  }
}

extension MetrologyThemeContext on BuildContext {
  AppMetrologyColors get metrologyColors =>
      Theme.of(this).extension<AppMetrologyColors>() ??
      AppMetrologyColors.light;
}
