import 'package:flutter_test/flutter_test.dart';
import 'package:metalcalc/calculation_engine/calculators/length_calculator.dart';
import 'package:metalcalc/calculation_engine/calculators/quantity_calculator.dart';
import 'package:metalcalc/calculation_engine/geometry/shape_geometry.dart';

void main() {
  group('LengthCalculator', () {
    test('solves required length and stick offcut allocation from area', () {
      // 50mm x 3mm Round Pipe, Mild Steel 7850 kg/m3 => area = 442.9646 mm2 => linearMass = 3.47727 kg/m
      final area = ShapeGeometry.roundPipeArea(
        outerDiameterMm: 50,
        wallThicknessMm: 3,
      );
      final res = LengthCalculator.fromCrossSectionArea(
        areaMm2: area,
        densityKgPerM3: 7850,
        targetWeightKg: 100,
        standardStickLengthMeters: 6.0,
      );

      expect(res.linearMassKgPerM, closeTo(3.47727, 0.001));
      expect(res.requiredLengthMeters, closeTo(28.7582, 0.01));
      expect(res.fullSticksCount, 4);
      expect(res.remainderOffcutMeters, closeTo(4.7582, 0.01));
      expect(res.totalSticksNeeded, 5);
      expect(res.verifiedWeightKg, closeTo(100.0, 0.0001));
    });

    test('snaps exact multiple stick lengths with zero offcut', () {
      final res = LengthCalculator.fromLinearMass(
        linearMassKgPerM: 10.0,
        targetWeightKg: 120.0,
        standardStickLengthMeters: 6.0,
      );

      expect(res.requiredLengthMeters, closeTo(12.0, 0.0001));
      expect(res.fullSticksCount, 2);
      expect(res.remainderOffcutMeters, 0.0);
      expect(res.totalSticksNeeded, 2);
    });

    test('rejects non-positive inputs', () {
      expect(
        () => LengthCalculator.fromLinearMass(
          linearMassKgPerM: 0,
          targetWeightKg: 100,
        ),
        throwsArgumentError,
      );
      expect(
        () => LengthCalculator.fromCrossSectionArea(
          areaMm2: 100,
          densityKgPerM3: 7850,
          targetWeightKg: -5,
        ),
        throwsArgumentError,
      );
    });
  });

  group('QuantityCalculator', () {
    test('solves full pieces, minimum cover count, and remainder deficit', () {
      final res = QuantityCalculator.calculate(
        targetWeightKg: 1000.0,
        pieceWeightKg: 35.0,
      );

      // 1000 / 35 = 28.5714 -> 28 full (980 kg), deficit = 20 kg, minCover = 29 (1015 kg, excess 15 kg)
      expect(res.fullPiecesCount, 28);
      expect(res.minimumPiecesToCoverTarget, 29);
      expect(res.actualWeightForFullPiecesKg, closeTo(980.0, 0.0001));
      expect(res.remainingWeightDeficitKg, closeTo(20.0, 0.0001));
      expect(res.excessWeightForMinimumCoverKg, closeTo(15.0, 0.0001));
    });

    test('handles exact integer piece division cleanly', () {
      final res = QuantityCalculator.calculate(
        targetWeightKg: 500.0,
        pieceWeightKg: 25.0,
      );

      expect(res.fullPiecesCount, 20);
      expect(res.minimumPiecesToCoverTarget, 20);
      expect(res.remainingWeightDeficitKg, 0.0);
      expect(res.excessWeightForMinimumCoverKg, 0.0);
    });

    test('rejects non-positive inputs', () {
      expect(
        () => QuantityCalculator.calculate(
          targetWeightKg: 0,
          pieceWeightKg: 10,
        ),
        throwsArgumentError,
      );
      expect(
        () => QuantityCalculator.calculate(
          targetWeightKg: 100,
          pieceWeightKg: -2,
        ),
        throwsArgumentError,
      );
    });
  });
}
