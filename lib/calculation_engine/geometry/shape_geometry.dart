import 'dart:math' as math;

/// Pure geometric cross-sectional area formulas for all 15 metal shapes.
///
/// All linear input dimensions are in **millimeters (mm)** and returned
/// cross-sectional areas are in **square millimeters (mm²)**.
abstract final class ShapeGeometry {
  static double _requirePositive(double value, String name) {
    if (!value.isFinite || value <= 0) {
      throw ArgumentError.value(value, name, '$name must be > 0');
    }
    return value;
  }

  static void _requireWallThickness({
    required double outerMm,
    required double wallThicknessMm,
    required String outerName,
  }) {
    _requirePositive(outerMm, outerName);
    _requirePositive(wallThicknessMm, 'wallThicknessMm');
    if (2 * wallThicknessMm >= outerMm) {
      throw ArgumentError.value(
        wallThicknessMm,
        'wallThicknessMm',
        '2 × wallThicknessMm must be less than $outerName ($outerMm mm)',
      );
    }
  }

  static double _flangedSectionArea({
    required double depthMm,
    required double flangeWidthMm,
    required double webThicknessMm,
    required double flangeThicknessMm,
  }) {
    _requirePositive(depthMm, 'depthMm');
    _requirePositive(flangeWidthMm, 'flangeWidthMm');
    _requirePositive(webThicknessMm, 'webThicknessMm');
    _requirePositive(flangeThicknessMm, 'flangeThicknessMm');

    if (2 * flangeThicknessMm >= depthMm) {
      throw ArgumentError.value(
        flangeThicknessMm,
        'flangeThicknessMm',
        '2 × flangeThicknessMm must be less than depthMm ($depthMm mm)',
      );
    }
    if (webThicknessMm >= flangeWidthMm) {
      throw ArgumentError.value(
        webThicknessMm,
        'webThicknessMm',
        'webThicknessMm must be less than flangeWidthMm ($flangeWidthMm mm)',
      );
    }

    final flangesArea = 2.0 * flangeWidthMm * flangeThicknessMm;
    final webArea = (depthMm - (2.0 * flangeThicknessMm)) * webThicknessMm;
    return flangesArea + webArea;
  }

  /// Cross-sectional area of a solid round bar: `A = π × D² / 4` (mm²).
  static double roundBarArea(double diameterMm) {
    final d = _requirePositive(diameterMm, 'diameterMm');
    return (math.pi * d * d) / 4.0;
  }

  /// Cross-sectional area of a hollow round pipe:
  /// `A = (π / 4) × (OD² - ID²)` where `ID = OD - 2 × T` (mm²).
  static double roundPipeArea({
    required double outerDiameterMm,
    required double wallThicknessMm,
  }) {
    _requireWallThickness(
      outerMm: outerDiameterMm,
      wallThicknessMm: wallThicknessMm,
      outerName: 'outerDiameterMm',
    );
    final innerDiameterMm = outerDiameterMm - (2.0 * wallThicknessMm);
    return (math.pi / 4.0) *
        ((outerDiameterMm * outerDiameterMm) -
            (innerDiameterMm * innerDiameterMm));
  }

  /// Cross-sectional area of a solid square bar: `A = W²` (mm²).
  static double squareBarArea(double widthMm) {
    final w = _requirePositive(widthMm, 'widthMm');
    return w * w;
  }

  /// Cross-sectional area of a square hollow tube:
  /// `A = B² - (B - 2T)²` (mm²).
  static double squareTubeArea({
    required double widthMm,
    required double wallThicknessMm,
  }) {
    _requireWallThickness(
      outerMm: widthMm,
      wallThicknessMm: wallThicknessMm,
      outerName: 'widthMm',
    );
    final innerWidthMm = widthMm - (2.0 * wallThicknessMm);
    return (widthMm * widthMm) - (innerWidthMm * innerWidthMm);
  }

  /// Cross-sectional area of a solid rectangular bar: `A = W × H` (mm²).
  static double rectangularBarArea({
    required double widthMm,
    required double heightMm,
  }) {
    final w = _requirePositive(widthMm, 'widthMm');
    final h = _requirePositive(heightMm, 'heightMm');
    return w * h;
  }

  /// Cross-sectional area of a rectangular hollow tube:
  /// `A = (W × H) - ((W - 2T) × (H - 2T))` (mm²).
  static double rectangularTubeArea({
    required double widthMm,
    required double heightMm,
    required double wallThicknessMm,
  }) {
    _requireWallThickness(
      outerMm: widthMm,
      wallThicknessMm: wallThicknessMm,
      outerName: 'widthMm',
    );
    _requireWallThickness(
      outerMm: heightMm,
      wallThicknessMm: wallThicknessMm,
      outerName: 'heightMm',
    );
    final innerW = widthMm - (2.0 * wallThicknessMm);
    final innerH = heightMm - (2.0 * wallThicknessMm);
    return (widthMm * heightMm) - (innerW * innerH);
  }

  /// Cross-sectional area of a flat bar: `A = W × T` (mm²).
  static double flatBarArea({
    required double widthMm,
    required double thicknessMm,
  }) {
    final w = _requirePositive(widthMm, 'widthMm');
    final t = _requirePositive(thicknessMm, 'thicknessMm');
    return w * t;
  }

  /// Cross-sectional area of a rectangular plate/sheet: `A = W × T` (mm²).
  static double rectangularPlateArea({
    required double widthMm,
    required double thicknessMm,
  }) {
    final w = _requirePositive(widthMm, 'widthMm');
    final t = _requirePositive(thicknessMm, 'thicknessMm');
    return w * t;
  }

  /// Cross-sectional area of a regular hexagonal bar measured across flats `s`:
  /// `A = (√3 / 2) × s²` (mm²).
  static double hexagonalBarArea(double acrossFlatsMm) {
    final s = _requirePositive(acrossFlatsMm, 'acrossFlatsMm');
    return (math.sqrt(3.0) / 2.0) * s * s;
  }

  /// Cross-sectional area of an equal leg angle: `A = (2A - T) × T` (mm²).
  static double equalAngleArea({
    required double legWidthMm,
    required double thicknessMm,
  }) {
    final a = _requirePositive(legWidthMm, 'legWidthMm');
    final t = _requirePositive(thicknessMm, 'thicknessMm');
    if (t >= a) {
      throw ArgumentError.value(
        thicknessMm,
        'thicknessMm',
        'thicknessMm must be less than legWidthMm ($a mm)',
      );
    }
    return ((2.0 * a) - t) * t;
  }

  /// Cross-sectional area of an unequal leg angle: `A = (A + B - T) × T` (mm²).
  static double unequalAngleArea({
    required double legAMm,
    required double legBMm,
    required double thicknessMm,
  }) {
    final a = _requirePositive(legAMm, 'legAMm');
    final b = _requirePositive(legBMm, 'legBMm');
    final t = _requirePositive(thicknessMm, 'thicknessMm');
    if (t >= a || t >= b) {
      throw ArgumentError.value(
        thicknessMm,
        'thicknessMm',
        'thicknessMm must be less than both legs ($a mm, $b mm)',
      );
    }
    return (a + b - t) * t;
  }

  /// Nominal geometric area of an I-Beam: `A = 2(B × tf) + (H - 2tf) × tw` (mm²).
  static double iBeamArea({
    required double depthMm,
    required double flangeWidthMm,
    required double webThicknessMm,
    required double flangeThicknessMm,
  }) =>
      _flangedSectionArea(
        depthMm: depthMm,
        flangeWidthMm: flangeWidthMm,
        webThicknessMm: webThicknessMm,
        flangeThicknessMm: flangeThicknessMm,
      );

  /// Nominal geometric area of an H-Beam: `A = 2(B × tf) + (H - 2tf) × tw` (mm²).
  static double hBeamArea({
    required double depthMm,
    required double flangeWidthMm,
    required double webThicknessMm,
    required double flangeThicknessMm,
  }) =>
      _flangedSectionArea(
        depthMm: depthMm,
        flangeWidthMm: flangeWidthMm,
        webThicknessMm: webThicknessMm,
        flangeThicknessMm: flangeThicknessMm,
      );

  /// Nominal geometric area of a C-Channel: `A = 2(B × tf) + (H - 2tf) × tw` (mm²).
  static double cChannelArea({
    required double depthMm,
    required double flangeWidthMm,
    required double webThicknessMm,
    required double flangeThicknessMm,
  }) =>
      _flangedSectionArea(
        depthMm: depthMm,
        flangeWidthMm: flangeWidthMm,
        webThicknessMm: webThicknessMm,
        flangeThicknessMm: flangeThicknessMm,
      );

  /// Nominal geometric area of a T-Section: `A = (B + H - t) × t` (mm²).
  static double tSectionArea({
    required double flangeWidthMm,
    required double heightMm,
    required double thicknessMm,
  }) {
    final b = _requirePositive(flangeWidthMm, 'flangeWidthMm');
    final h = _requirePositive(heightMm, 'heightMm');
    final t = _requirePositive(thicknessMm, 'thicknessMm');
    if (t >= b || t >= h) {
      throw ArgumentError.value(
        thicknessMm,
        'thicknessMm',
        'thicknessMm must be less than flangeWidthMm ($b mm) and heightMm ($h mm)',
      );
    }
    return (b + h - t) * t;
  }

  /// Cross-sectional area of a metal sheet: `A = W × T` (mm²).
  static double metalSheetArea({
    required double widthMm,
    required double thicknessMm,
  }) =>
      rectangularPlateArea(widthMm: widthMm, thicknessMm: thicknessMm);

  /// Face area of a circular disc/plate: `A = π × D² / 4` (mm²).
  static double circularPlateArea(double diameterMm) => roundBarArea(diameterMm);

  /// Nominal cross-sectional area of deformed rebar: `A = π × D² / 4` (mm²).
  static double rebarArea(double diameterMm) => roundBarArea(diameterMm);

  /// Annular cross-sectional area of a round ring / collar:
  /// `A = (π / 4) × (OD² − ID²)` (mm²).
  static double roundRingArea({
    required double outerDiameterMm,
    required double innerDiameterMm,
  }) {
    final od = _requirePositive(outerDiameterMm, 'outerDiameterMm');
    final id = _requirePositive(innerDiameterMm, 'innerDiameterMm');
    if (id >= od) {
      throw ArgumentError.value(
        innerDiameterMm,
        'innerDiameterMm',
        'innerDiameterMm must be less than outerDiameterMm ($od mm)',
      );
    }
    return (math.pi / 4.0) * ((od * od) - (id * id));
  }

  /// User-defined custom cross-sectional area (`mm²`).
  static double customSectionArea(double areaMm2) =>
      _requirePositive(areaMm2, 'areaMm2');
}
