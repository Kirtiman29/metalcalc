import '../geometry/shape_geometry.dart';

/// Core weight calculation result returned by [WeightCalculator].
class WeightCalculationResult {
  const WeightCalculationResult({
    required this.crossSectionAreaMm2,
    required this.lengthMeters,
    required this.densityKgPerM3,
    required this.quantity,
    required this.unitWeightKgPerM,
    required this.pieceWeightKg,
    required this.totalWeightKg,
  });

  final double crossSectionAreaMm2;
  final double lengthMeters;
  final double densityKgPerM3;
  final int quantity;
  final double unitWeightKgPerM;
  final double pieceWeightKg;
  final double totalWeightKg;

  /// Total material volume in cubic centimeters (cm³).
  double get totalVolumeCm3 => crossSectionAreaMm2 * lengthMeters * quantity;
}

/// Pure offline metrology weight calculator supporting all 15 profile shapes.
///
/// Internal standard units:
/// - Cross-sectional area: `mm²`
/// - Length: `m`
/// - Density: `kg/m³`
/// - Weight: `kg`
///
/// Formula: `Weight (kg) = Area (mm²) × Length (m) × Density (kg/m³) × 10⁻⁶`.
abstract final class WeightCalculator {
  static const double _mm2MToM3 = 1e-6;

  static void _validateCommon({
    required double lengthMeters,
    required double densityKgPerM3,
    required int quantity,
  }) {
    if (!lengthMeters.isFinite || lengthMeters <= 0) {
      throw ArgumentError.value(
        lengthMeters,
        'lengthMeters',
        'Length must be > 0',
      );
    }
    if (!densityKgPerM3.isFinite || densityKgPerM3 <= 0) {
      throw ArgumentError.value(
        densityKgPerM3,
        'densityKgPerM3',
        'Density must be > 0',
      );
    }
    if (quantity <= 0) {
      throw ArgumentError.value(quantity, 'quantity', 'Quantity must be >= 1');
    }
  }

  /// Calculates weights from a cross-sectional [areaMm2] in `mm²`.
  static WeightCalculationResult fromCrossSectionArea({
    required double areaMm2,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) {
    if (!areaMm2.isFinite || areaMm2 <= 0) {
      throw ArgumentError.value(areaMm2, 'areaMm2', 'Area must be > 0');
    }
    _validateCommon(
      lengthMeters: lengthMeters,
      densityKgPerM3: densityKgPerM3,
      quantity: quantity,
    );

    final unitWeightKgPerM = areaMm2 * densityKgPerM3 * _mm2MToM3;
    final pieceWeightKg = unitWeightKgPerM * lengthMeters;
    final totalWeightKg = pieceWeightKg * quantity;

    return WeightCalculationResult(
      crossSectionAreaMm2: areaMm2,
      lengthMeters: lengthMeters,
      densityKgPerM3: densityKgPerM3,
      quantity: quantity,
      unitWeightKgPerM: unitWeightKgPerM,
      pieceWeightKg: pieceWeightKg,
      totalWeightKg: totalWeightKg,
    );
  }

  static WeightCalculationResult roundBar({
    required double diameterMm,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.roundBarArea(diameterMm),
        lengthMeters: lengthMeters,
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );

  static WeightCalculationResult roundPipe({
    required double outerDiameterMm,
    required double wallThicknessMm,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.roundPipeArea(
          outerDiameterMm: outerDiameterMm,
          wallThicknessMm: wallThicknessMm,
        ),
        lengthMeters: lengthMeters,
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );

  static WeightCalculationResult squareBar({
    required double widthMm,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.squareBarArea(widthMm),
        lengthMeters: lengthMeters,
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );

  static WeightCalculationResult squareTube({
    required double widthMm,
    required double wallThicknessMm,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.squareTubeArea(
          widthMm: widthMm,
          wallThicknessMm: wallThicknessMm,
        ),
        lengthMeters: lengthMeters,
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );

  static WeightCalculationResult rectangularBar({
    required double widthMm,
    required double heightMm,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.rectangularBarArea(
          widthMm: widthMm,
          heightMm: heightMm,
        ),
        lengthMeters: lengthMeters,
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );

  static WeightCalculationResult rectangularTube({
    required double widthMm,
    required double heightMm,
    required double wallThicknessMm,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.rectangularTubeArea(
          widthMm: widthMm,
          heightMm: heightMm,
          wallThicknessMm: wallThicknessMm,
        ),
        lengthMeters: lengthMeters,
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );

  static WeightCalculationResult flatBar({
    required double widthMm,
    required double thicknessMm,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.flatBarArea(
          widthMm: widthMm,
          thicknessMm: thicknessMm,
        ),
        lengthMeters: lengthMeters,
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );

  static WeightCalculationResult rectangularPlate({
    required double widthMm,
    required double thicknessMm,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.rectangularPlateArea(
          widthMm: widthMm,
          thicknessMm: thicknessMm,
        ),
        lengthMeters: lengthMeters,
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );

  static WeightCalculationResult hexagonalBar({
    required double acrossFlatsMm,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.hexagonalBarArea(acrossFlatsMm),
        lengthMeters: lengthMeters,
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );

  static WeightCalculationResult equalAngle({
    required double legWidthMm,
    required double thicknessMm,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.equalAngleArea(
          legWidthMm: legWidthMm,
          thicknessMm: thicknessMm,
        ),
        lengthMeters: lengthMeters,
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );

  static WeightCalculationResult unequalAngle({
    required double legAMm,
    required double legBMm,
    required double thicknessMm,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.unequalAngleArea(
          legAMm: legAMm,
          legBMm: legBMm,
          thicknessMm: thicknessMm,
        ),
        lengthMeters: lengthMeters,
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );

  static WeightCalculationResult iBeam({
    required double depthMm,
    required double flangeWidthMm,
    required double webThicknessMm,
    required double flangeThicknessMm,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.iBeamArea(
          depthMm: depthMm,
          flangeWidthMm: flangeWidthMm,
          webThicknessMm: webThicknessMm,
          flangeThicknessMm: flangeThicknessMm,
        ),
        lengthMeters: lengthMeters,
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );

  static WeightCalculationResult hBeam({
    required double depthMm,
    required double flangeWidthMm,
    required double webThicknessMm,
    required double flangeThicknessMm,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.hBeamArea(
          depthMm: depthMm,
          flangeWidthMm: flangeWidthMm,
          webThicknessMm: webThicknessMm,
          flangeThicknessMm: flangeThicknessMm,
        ),
        lengthMeters: lengthMeters,
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );

  static WeightCalculationResult cChannel({
    required double depthMm,
    required double flangeWidthMm,
    required double webThicknessMm,
    required double flangeThicknessMm,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.cChannelArea(
          depthMm: depthMm,
          flangeWidthMm: flangeWidthMm,
          webThicknessMm: webThicknessMm,
          flangeThicknessMm: flangeThicknessMm,
        ),
        lengthMeters: lengthMeters,
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );

  static WeightCalculationResult tSection({
    required double flangeWidthMm,
    required double heightMm,
    required double thicknessMm,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.tSectionArea(
          flangeWidthMm: flangeWidthMm,
          heightMm: heightMm,
          thicknessMm: thicknessMm,
        ),
        lengthMeters: lengthMeters,
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );

  static WeightCalculationResult metalSheet({
    required double widthMm,
    required double thicknessMm,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.metalSheetArea(
          widthMm: widthMm,
          thicknessMm: thicknessMm,
        ),
        lengthMeters: lengthMeters,
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );

  /// Calculates circular disc/plate weight (`Weight = Area * Thickness * Density * 10^-9`).
  static WeightCalculationResult circularPlate({
    required double diameterMm,
    required double thicknessMm,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.circularPlateArea(diameterMm),
        lengthMeters: _requirePositiveThicknessM(thicknessMm),
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );

  static double _requirePositiveThicknessM(double thicknessMm) {
    if (!thicknessMm.isFinite || thicknessMm <= 0) {
      throw ArgumentError.value(
        thicknessMm,
        'thicknessMm',
        'thicknessMm must be > 0',
      );
    }
    return thicknessMm / 1000.0;
  }

  static WeightCalculationResult rebar({
    required double diameterMm,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.rebarArea(diameterMm),
        lengthMeters: lengthMeters,
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );

  static WeightCalculationResult roundRing({
    required double outerDiameterMm,
    required double innerDiameterMm,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.roundRingArea(
          outerDiameterMm: outerDiameterMm,
          innerDiameterMm: innerDiameterMm,
        ),
        lengthMeters: lengthMeters,
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );

  static WeightCalculationResult customSection({
    required double areaMm2,
    required double lengthMeters,
    required double densityKgPerM3,
    int quantity = 1,
  }) =>
      fromCrossSectionArea(
        areaMm2: ShapeGeometry.customSectionArea(areaMm2),
        lengthMeters: lengthMeters,
        densityKgPerM3: densityKgPerM3,
        quantity: quantity,
      );
}
