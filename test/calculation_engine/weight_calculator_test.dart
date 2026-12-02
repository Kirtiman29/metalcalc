import 'package:flutter_test/flutter_test.dart';
import 'package:metalcalc/calculation_engine/calculators/weight_calculator.dart';

void main() {
  group('WeightCalculator', () {
    test('roundBar calculates unit, piece, and total weight in kg', () {
      final result = WeightCalculator.roundBar(
        diameterMm: 20,
        lengthMeters: 6,
        densityKgPerM3: 7850,
        quantity: 2,
      );

      expect(result.crossSectionAreaMm2, closeTo(314.1593, 0.0001));
      expect(result.unitWeightKgPerM, closeTo(2.4662, 0.0001));
      expect(result.pieceWeightKg, closeTo(14.7969, 0.0001));
      expect(result.totalWeightKg, closeTo(29.5938, 0.0001));
      expect(result.totalVolumeCm3, closeTo(3769.9112, 0.001));
    });

    test('roundPipe calculates weight accurately', () {
      final result = WeightCalculator.roundPipe(
        outerDiameterMm: 50,
        wallThicknessMm: 3,
        lengthMeters: 10,
        densityKgPerM3: 7850,
      );

      expect(result.crossSectionAreaMm2, closeTo(442.9646, 0.0001));
      expect(result.unitWeightKgPerM, closeTo(3.4773, 0.0001));
      expect(result.pieceWeightKg, closeTo(34.7727, 0.0001));
      expect(result.totalWeightKg, closeTo(34.7727, 0.0001));
    });

    test('squareTube calculates weight accurately', () {
      final result = WeightCalculator.squareTube(
        widthMm: 40,
        wallThicknessMm: 2,
        lengthMeters: 6,
        densityKgPerM3: 7850,
        quantity: 2,
      );

      expect(result.crossSectionAreaMm2, closeTo(304.0, 0.0001));
      expect(result.unitWeightKgPerM, closeTo(2.3864, 0.0001));
      expect(result.pieceWeightKg, closeTo(14.3184, 0.0001));
      expect(result.totalWeightKg, closeTo(28.6368, 0.0001));
    });

    test('rectangularPlate calculates Aluminium 6061 plate weight accurately', () {
      final result = WeightCalculator.rectangularPlate(
        widthMm: 1200,
        thicknessMm: 6,
        lengthMeters: 2.4,
        densityKgPerM3: 2700,
      );

      expect(result.crossSectionAreaMm2, closeTo(7200.0, 0.0001));
      expect(result.unitWeightKgPerM, closeTo(19.44, 0.0001));
      expect(result.pieceWeightKg, closeTo(46.656, 0.0001));
      expect(result.totalWeightKg, closeTo(46.656, 0.0001));
    });

    test('all remaining 11 shapes calculate accurate weights', () {
      expect(
        WeightCalculator.squareBar(
          widthMm: 20,
          lengthMeters: 1,
          densityKgPerM3: 7850,
        ).totalWeightKg,
        closeTo(3.14, 0.001),
      );
      expect(
        WeightCalculator.rectangularBar(
          widthMm: 30,
          heightMm: 20,
          lengthMeters: 1,
          densityKgPerM3: 7850,
        ).totalWeightKg,
        closeTo(4.71, 0.001),
      );
      expect(
        WeightCalculator.flatBar(
          widthMm: 50,
          thicknessMm: 6,
          lengthMeters: 2,
          densityKgPerM3: 7850,
        ).totalWeightKg,
        closeTo(4.71, 0.001),
      );
      expect(
        WeightCalculator.hexagonalBar(
          acrossFlatsMm: 10,
          lengthMeters: 1,
          densityKgPerM3: 7850,
        ).totalWeightKg,
        closeTo(0.6798, 0.0001),
      );
      expect(
        WeightCalculator.rectangularTube(
          widthMm: 60,
          heightMm: 40,
          wallThicknessMm: 3,
          lengthMeters: 1,
          densityKgPerM3: 7850,
        ).totalWeightKg,
        closeTo(4.4274, 0.0001),
      );
      expect(
        WeightCalculator.equalAngle(
          legWidthMm: 50,
          thicknessMm: 5,
          lengthMeters: 1,
          densityKgPerM3: 7850,
        ).totalWeightKg,
        closeTo(3.7288, 0.0001),
      );
      expect(
        WeightCalculator.unequalAngle(
          legAMm: 60,
          legBMm: 40,
          thicknessMm: 5,
          lengthMeters: 1,
          densityKgPerM3: 7850,
        ).totalWeightKg,
        closeTo(3.7288, 0.0001),
      );
      expect(
        WeightCalculator.iBeam(
          depthMm: 200,
          flangeWidthMm: 100,
          webThicknessMm: 6,
          flangeThicknessMm: 10,
          lengthMeters: 6,
          densityKgPerM3: 7850,
        ).totalWeightKg,
        closeTo(145.068, 0.001),
      );
      expect(
        WeightCalculator.hBeam(
          depthMm: 200,
          flangeWidthMm: 200,
          webThicknessMm: 8,
          flangeThicknessMm: 12,
          lengthMeters: 1,
          densityKgPerM3: 7850,
        ).totalWeightKg,
        closeTo(48.7328, 0.0001),
      );
      expect(
        WeightCalculator.cChannel(
          depthMm: 150,
          flangeWidthMm: 75,
          webThicknessMm: 5,
          flangeThicknessMm: 8,
          lengthMeters: 1,
          densityKgPerM3: 7850,
        ).totalWeightKg,
        closeTo(14.6795, 0.0001),
      );
      expect(
        WeightCalculator.tSection(
          flangeWidthMm: 80,
          heightMm: 80,
          thicknessMm: 8,
          lengthMeters: 1,
          densityKgPerM3: 7850,
        ).totalWeightKg,
        closeTo(9.5456, 0.0001),
      );
      expect(
        WeightCalculator.metalSheet(
          widthMm: 1000,
          thicknessMm: 2,
          lengthMeters: 2,
          densityKgPerM3: 7850,
        ).totalWeightKg,
        closeTo(31.4, 0.001),
      );
      // Circular disc: dia 200mm, thick 10mm, mild steel 7850 -> 31415.9265 * 0.01 * 7850 * 1e-6 = 2.46615 kg
      expect(
        WeightCalculator.circularPlate(
          diameterMm: 200,
          thicknessMm: 10,
          densityKgPerM3: 7850,
        ).totalWeightKg,
        closeTo(2.4662, 0.001),
      );
      expect(
        WeightCalculator.rebar(
          diameterMm: 16,
          lengthMeters: 12,
          densityKgPerM3: 7850,
        ).totalWeightKg,
        closeTo(18.9400, 0.001),
      );
      expect(
        WeightCalculator.roundRing(
          outerDiameterMm: 100,
          innerDiameterMm: 60,
          lengthMeters: 0.05,
          densityKgPerM3: 7850,
        ).totalWeightKg,
        closeTo(1.9729, 0.001),
      );
      expect(
        WeightCalculator.customSection(
          areaMm2: 500,
          lengthMeters: 4,
          densityKgPerM3: 7850,
        ).totalWeightKg,
        closeTo(15.7, 0.001),
      );
    });

    test('rejects invalid common inputs and invalid geometry', () {
      expect(
        () => WeightCalculator.roundBar(
          diameterMm: 10,
          lengthMeters: 0,
          densityKgPerM3: 7850,
        ),
        throwsArgumentError,
      );
      expect(
        () => WeightCalculator.roundBar(
          diameterMm: 10,
          lengthMeters: 1,
          densityKgPerM3: -100,
        ),
        throwsArgumentError,
      );
      expect(
        () => WeightCalculator.roundBar(
          diameterMm: 10,
          lengthMeters: 1,
          densityKgPerM3: 7850,
          quantity: 0,
        ),
        throwsArgumentError,
      );
      expect(
        () => WeightCalculator.roundPipe(
          outerDiameterMm: 20,
          wallThicknessMm: 10,
          lengthMeters: 1,
          densityKgPerM3: 7850,
        ),
        throwsArgumentError,
      );
    });
  });
}
