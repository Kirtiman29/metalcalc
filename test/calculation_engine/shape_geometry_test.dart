import 'package:flutter_test/flutter_test.dart';
import 'package:metalcalc/calculation_engine/geometry/shape_geometry.dart';

void main() {
  group('ShapeGeometry', () {
    test('roundBarArea computes area in mm^2', () {
      final area = ShapeGeometry.roundBarArea(10);
      expect(area, closeTo(78.5398, 0.0001));
    });

    test('roundBarArea throws on non-positive or non-finite diameter', () {
      expect(() => ShapeGeometry.roundBarArea(0), throwsArgumentError);
      expect(() => ShapeGeometry.roundBarArea(-5), throwsArgumentError);
      expect(() => ShapeGeometry.roundBarArea(double.nan), throwsArgumentError);
      expect(
        () => ShapeGeometry.roundBarArea(double.infinity),
        throwsArgumentError,
      );
    });

    test('roundPipeArea computes hollow annulus area in mm^2', () {
      final area = ShapeGeometry.roundPipeArea(
        outerDiameterMm: 50,
        wallThicknessMm: 3,
      );
      expect(area, closeTo(442.9646, 0.0001));
    });

    test('roundPipeArea rejects invalid OD or thickness (2T >= OD)', () {
      expect(
        () => ShapeGeometry.roundPipeArea(
          outerDiameterMm: 0,
          wallThicknessMm: 2,
        ),
        throwsArgumentError,
      );
      expect(
        () => ShapeGeometry.roundPipeArea(
          outerDiameterMm: 20,
          wallThicknessMm: 0,
        ),
        throwsArgumentError,
      );
      expect(
        () => ShapeGeometry.roundPipeArea(
          outerDiameterMm: 20,
          wallThicknessMm: 10,
        ),
        throwsArgumentError,
      );
      expect(
        () => ShapeGeometry.roundPipeArea(
          outerDiameterMm: 20,
          wallThicknessMm: 12,
        ),
        throwsArgumentError,
      );
    });

    test('squareTubeArea computes hollow square section area in mm^2', () {
      final area = ShapeGeometry.squareTubeArea(
        widthMm: 40,
        wallThicknessMm: 2,
      );
      expect(area, closeTo(304.0, 0.0001));
    });

    test('squareTubeArea rejects invalid width or thickness (2T >= width)', () {
      expect(
        () => ShapeGeometry.squareTubeArea(widthMm: 0, wallThicknessMm: 2),
        throwsArgumentError,
      );
      expect(
        () => ShapeGeometry.squareTubeArea(widthMm: 20, wallThicknessMm: 0),
        throwsArgumentError,
      );
      expect(
        () => ShapeGeometry.squareTubeArea(widthMm: 20, wallThicknessMm: 10),
        throwsArgumentError,
      );
    });

    test('rectangularPlateArea computes width * thickness in mm^2', () {
      final area = ShapeGeometry.rectangularPlateArea(
        widthMm: 1200,
        thicknessMm: 6,
      );
      expect(area, closeTo(7200.0, 0.0001));
    });

    test('rectangularPlateArea rejects non-positive dimensions', () {
      expect(
        () => ShapeGeometry.rectangularPlateArea(widthMm: 0, thicknessMm: 5),
        throwsArgumentError,
      );
      expect(
        () => ShapeGeometry.rectangularPlateArea(widthMm: 100, thicknessMm: -1),
        throwsArgumentError,
      );
    });

    test('squareBar, rectangularBar, flatBar, hexagonalBar compute areas', () {
      expect(ShapeGeometry.squareBarArea(20), closeTo(400.0, 0.0001));
      expect(
        ShapeGeometry.rectangularBarArea(widthMm: 30, heightMm: 20),
        closeTo(600.0, 0.0001),
      );
      expect(
        ShapeGeometry.flatBarArea(widthMm: 50, thicknessMm: 6),
        closeTo(300.0, 0.0001),
      );
      expect(ShapeGeometry.hexagonalBarArea(10), closeTo(86.6025, 0.0001));
    });

    test('rectangularTubeArea computes area and rejects invalid thickness', () {
      expect(
        ShapeGeometry.rectangularTubeArea(
          widthMm: 60,
          heightMm: 40,
          wallThicknessMm: 3,
        ),
        closeTo(564.0, 0.0001),
      );
      expect(
        () => ShapeGeometry.rectangularTubeArea(
          widthMm: 60,
          heightMm: 20,
          wallThicknessMm: 10,
        ),
        throwsArgumentError,
      );
    });

    test('equalAngle and unequalAngle compute areas and validate thickness', () {
      expect(
        ShapeGeometry.equalAngleArea(legWidthMm: 50, thicknessMm: 5),
        closeTo(475.0, 0.0001),
      );
      expect(
        ShapeGeometry.unequalAngleArea(
          legAMm: 60,
          legBMm: 40,
          thicknessMm: 5,
        ),
        closeTo(475.0, 0.0001),
      );
      expect(
        () => ShapeGeometry.equalAngleArea(legWidthMm: 20, thicknessMm: 20),
        throwsArgumentError,
      );
      expect(
        () => ShapeGeometry.unequalAngleArea(
          legAMm: 50,
          legBMm: 20,
          thicknessMm: 20,
        ),
        throwsArgumentError,
      );
    });

    test('iBeam, hBeam, cChannel, and tSection compute nominal areas', () {
      expect(
        ShapeGeometry.iBeamArea(
          depthMm: 200,
          flangeWidthMm: 100,
          webThicknessMm: 6,
          flangeThicknessMm: 10,
        ),
        closeTo(3080.0, 0.0001),
      );
      expect(
        ShapeGeometry.hBeamArea(
          depthMm: 200,
          flangeWidthMm: 200,
          webThicknessMm: 8,
          flangeThicknessMm: 12,
        ),
        closeTo(6208.0, 0.0001),
      );
      expect(
        ShapeGeometry.cChannelArea(
          depthMm: 150,
          flangeWidthMm: 75,
          webThicknessMm: 5,
          flangeThicknessMm: 8,
        ),
        closeTo(1870.0, 0.0001),
      );
      expect(
        ShapeGeometry.tSectionArea(
          flangeWidthMm: 80,
          heightMm: 80,
          thicknessMm: 8,
        ),
        closeTo(1216.0, 0.0001),
      );
      expect(
        () => ShapeGeometry.iBeamArea(
          depthMm: 100,
          flangeWidthMm: 50,
          webThicknessMm: 5,
          flangeThicknessMm: 50,
        ),
        throwsArgumentError,
      );
      expect(
        () => ShapeGeometry.tSectionArea(
          flangeWidthMm: 40,
          heightMm: 40,
          thicknessMm: 40,
        ),
        throwsArgumentError,
      );
    });

    test('metalSheet, circularPlate, rebar, roundRing, and customSection areas',
        () {
      expect(
        ShapeGeometry.metalSheetArea(widthMm: 1000, thicknessMm: 2),
        closeTo(2000.0, 0.0001),
      );
      expect(
        ShapeGeometry.circularPlateArea(200),
        closeTo(31415.9265, 0.001),
      );
      expect(ShapeGeometry.rebarArea(16), closeTo(201.0619, 0.001));
      expect(
        ShapeGeometry.roundRingArea(outerDiameterMm: 100, innerDiameterMm: 60),
        closeTo(5026.5482, 0.001),
      );
      expect(
        () => ShapeGeometry.roundRingArea(
          outerDiameterMm: 50,
          innerDiameterMm: 50,
        ),
        throwsArgumentError,
      );
      expect(ShapeGeometry.customSectionArea(350), closeTo(350.0, 0.0001));
    });
  });
}
