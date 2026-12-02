import 'package:flutter/material.dart';

/// Precision Industrial Engineering color palette derived from the Stitch UI
/// design system (`precision_industrial_engineering/DESIGN.md`).
abstract final class AppColors {
  // Primary & Brand
  static const Color primary = Color(0xFF004BA4);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF2463C5);
  static const Color onPrimaryContainer = Color(0xFFDCE5FF);
  static const Color inversePrimary = Color(0xFFAEC6FF);
  static const Color primaryFixed = Color(0xFFD8E2FF);
  static const Color primaryFixedDim = Color(0xFFAEC6FF);
  static const Color onPrimaryFixed = Color(0xFF001A42);
  static const Color onPrimaryFixedVariant = Color(0xFF004395);

  // Secondary
  static const Color secondary = Color(0xFF435F8A);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFB1CDFE);
  static const Color onSecondaryContainer = Color(0xFF3B5781);
  static const Color secondaryFixed = Color(0xFFD5E3FF);
  static const Color secondaryFixedDim = Color(0xFFACC8F8);
  static const Color onSecondaryFixed = Color(0xFF001B3B);
  static const Color onSecondaryFixedVariant = Color(0xFF2B4770);

  // Tertiary / Tolerance Success
  static const Color tertiary = Color(0xFF005A3D);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFF007551);
  static const Color onTertiaryContainer = Color(0xFF8BFBC7);
  static const Color tertiaryFixed = Color(0xFF88F8C4);
  static const Color tertiaryFixedDim = Color(0xFF6BDBA9);
  static const Color onTertiaryFixed = Color(0xFF002114);
  static const Color onTertiaryFixedVariant = Color(0xFF005137);

  // Surfaces (Light)
  static const Color background = Color(0xFFF6F9FF);
  static const Color onBackground = Color(0xFF161C22);
  static const Color surface = Color(0xFFF6F9FF);
  static const Color surfaceBright = Color(0xFFF6F9FF);
  static const Color surfaceDim = Color(0xFFD4DBE2);
  static const Color surfaceVariant = Color(0xFFDDE3EB);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFEEF4FC);
  static const Color surfaceContainer = Color(0xFFE8EEF6);
  static const Color surfaceContainerHigh = Color(0xFFE3E9F1);
  static const Color surfaceContainerHighest = Color(0xFFDDE3EB);
  static const Color onSurface = Color(0xFF161C22);
  static const Color onSurfaceVariant = Color(0xFF424752);
  static const Color inverseSurface = Color(0xFF2B3137);
  static const Color inverseOnSurface = Color(0xFFEBF1F9);
  static const Color surfaceTint = Color(0xFF165BBC);

  // Borders & Outlines
  static const Color outline = Color(0xFF737784);
  static const Color outlineVariant = Color(0xFFC2C6D5);

  // Errors
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  // Semantic & Blueprint Tokens (DESIGN.md)
  static const Color engineeringBlue = Color(0xFF2463C5);
  static const Color deepNavalSlate = Color(0xFF17365E);
  static const Color toleranceGreen = Color(0xFF15966A);
  static const Color calibratedSteelBorder = Color(0xFFE2E8F0);
  static const Color containerLightGrey = Color(0xFFF3F6FA);
  static const Color warningOrange = Color(0xFFE6A23C);
  static const Color errorRed = Color(0xFFD9534F);

  // High-Contrast Technical (Dark Mode)
  static const Color darkBackground = Color(0xFF0F1419);
  static const Color darkSurface = Color(0xFF0F1419);
  static const Color darkSurfaceContainerLowest = Color(0xFF161C22);
  static const Color darkSurfaceContainerLow = Color(0xFF1C232B);
  static const Color darkSurfaceContainer = Color(0xFF222A33);
  static const Color darkSurfaceContainerHigh = Color(0xFF2B3440);
  static const Color darkSurfaceContainerHighest = Color(0xFF343E4D);
  static const Color darkOnSurface = Color(0xFFEBF1F9);
  static const Color darkOnSurfaceVariant = Color(0xFFC2C6D5);
  static const Color darkOutline = Color(0xFF8B92A0);
  static const Color darkOutlineVariant = Color(0xFF424752);
  static const Color darkPrimary = Color(0xFFAEC6FF);
  static const Color darkOnPrimary = Color(0xFF002C66);
  static const Color darkPrimaryContainer = Color(0xFF2463C5);
  static const Color darkOnPrimaryContainer = Color(0xFFD8E2FF);
  static const Color darkSecondary = Color(0xFFACC8F8);
  static const Color darkTertiary = Color(0xFF6BDBA9);
  static const Color darkOnTertiary = Color(0xFF003824);
  static const Color darkError = Color(0xFFFFB4AB);
  static const Color darkOnError = Color(0xFF690005);
}
