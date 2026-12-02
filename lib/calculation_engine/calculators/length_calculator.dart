/// Inverse metrology result solving required stock length from a target weight.
class LengthCalculationResult {
  const LengthCalculationResult({
    required this.crossSectionAreaMm2,
    required this.densityKgPerM3,
    required this.linearMassKgPerM,
    required this.targetWeightKg,
    required this.requiredLengthMeters,
    required this.standardStickLengthMeters,
    required this.fullSticksCount,
    required this.remainderOffcutMeters,
    required this.totalSticksNeeded,
  });

  final double crossSectionAreaMm2;
  final double densityKgPerM3;
  final double linearMassKgPerM;
  final double targetWeightKg;
  final double requiredLengthMeters;
  final double standardStickLengthMeters;
  final int fullSticksCount;
  final double remainderOffcutMeters;
  final int totalSticksNeeded;

  double get verifiedWeightKg => requiredLengthMeters * linearMassKgPerM;
}

/// Pure offline inverse length solver (`L = M / (A × ρ × 10⁻⁶)`).
abstract final class LengthCalculator {
  static const double _mm2MToM3 = 1e-6;
  static const double _eps = 1e-9;

  static double _requirePositive(double value, String name) {
    if (!value.isFinite || value <= 0) {
      throw ArgumentError.value(value, name, '$name must be > 0');
    }
    return value;
  }

  /// Solves required length in meters from cross-sectional [areaMm2] and [densityKgPerM3].
  static LengthCalculationResult fromCrossSectionArea({
    required double areaMm2,
    required double densityKgPerM3,
    required double targetWeightKg,
    double standardStickLengthMeters = 6.0,
  }) {
    final area = _requirePositive(areaMm2, 'areaMm2');
    final density = _requirePositive(densityKgPerM3, 'densityKgPerM3');
    final target = _requirePositive(targetWeightKg, 'targetWeightKg');
    final stickLen = _requirePositive(
      standardStickLengthMeters,
      'standardStickLengthMeters',
    );

    final linearMassKgPerM = area * density * _mm2MToM3;
    return fromLinearMass(
      linearMassKgPerM: linearMassKgPerM,
      targetWeightKg: target,
      standardStickLengthMeters: stickLen,
      crossSectionAreaMm2: area,
      densityKgPerM3: density,
    );
  }

  /// Solves required length directly from a known [linearMassKgPerM] (kg/m).
  static LengthCalculationResult fromLinearMass({
    required double linearMassKgPerM,
    required double targetWeightKg,
    double standardStickLengthMeters = 6.0,
    double crossSectionAreaMm2 = 0.0,
    double densityKgPerM3 = 0.0,
  }) {
    final linearMass = _requirePositive(linearMassKgPerM, 'linearMassKgPerM');
    final target = _requirePositive(targetWeightKg, 'targetWeightKg');
    final stickLen = _requirePositive(
      standardStickLengthMeters,
      'standardStickLengthMeters',
    );

    final requiredLengthMeters = target / linearMass;
    final ratio = requiredLengthMeters / stickLen;
    var fullSticksCount = ratio.floor();
    var remainder = requiredLengthMeters - (fullSticksCount * stickLen);

    // Snap floating-point near-boundary remainders cleanly.
    if ((stickLen - remainder).abs() <= _eps) {
      fullSticksCount += 1;
      remainder = 0.0;
    } else if (remainder.abs() <= _eps) {
      remainder = 0.0;
    }

    final totalSticksNeeded =
        remainder > 1e-6 ? fullSticksCount + 1 : fullSticksCount;

    return LengthCalculationResult(
      crossSectionAreaMm2: crossSectionAreaMm2,
      densityKgPerM3: densityKgPerM3,
      linearMassKgPerM: linearMass,
      targetWeightKg: target,
      requiredLengthMeters: requiredLengthMeters,
      standardStickLengthMeters: stickLen,
      fullSticksCount: fullSticksCount,
      remainderOffcutMeters: remainder,
      totalSticksNeeded: totalSticksNeeded,
    );
  }
}
