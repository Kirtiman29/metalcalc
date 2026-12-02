import 'package:flutter_test/flutter_test.dart';
import 'package:metalcalc/calculation_engine/unit_conversion/unit_converter.dart';

void main() {
  group('UnitConverter', () {
    test('converts lengths to and from mm accurately', () {
      expect(UnitConverter.lengthToMm(1, LengthUnit.inch), closeTo(25.4, 1e-6));
      expect(UnitConverter.lengthToMm(1, LengthUnit.ft), closeTo(304.8, 1e-6));
      expect(UnitConverter.lengthToMm(2.5, LengthUnit.m), closeTo(2500.0, 1e-6));
      expect(UnitConverter.mmToLength(25.4, LengthUnit.inch), closeTo(1.0, 1e-6));
      expect(UnitConverter.mmToLength(1500, LengthUnit.m), closeTo(1.5, 1e-6));
    });

    test('converts lengths to and from meters accurately', () {
      expect(
        UnitConverter.lengthToMeters(500, LengthUnit.mm),
        closeTo(0.5, 1e-6),
      );
      expect(
        UnitConverter.metersToLength(1, LengthUnit.ft),
        closeTo(3.28084, 1e-5),
      );
    });

    test('converts weights between kg, g, lb, and ton', () {
      expect(UnitConverter.kgToWeight(1, WeightUnit.g), closeTo(1000.0, 1e-6));
      expect(
        UnitConverter.kgToWeight(1, WeightUnit.lb),
        closeTo(2.204623, 1e-6),
      );
      expect(UnitConverter.kgToWeight(500, WeightUnit.ton), closeTo(0.5, 1e-6));
      expect(
        UnitConverter.weightToKg(2.20462262185, WeightUnit.lb),
        closeTo(1.0, 1e-6),
      );
    });

    test('converts densities between kg/m^3, g/cm^3, and lb/in^3', () {
      expect(
        UnitConverter.densityToKgPerM3(7.85, DensityUnit.gPerCm3),
        closeTo(7850.0, 1e-6),
      );
      expect(
        UnitConverter.kgPerM3ToDensity(7850, DensityUnit.lbPerIn3),
        closeTo(0.2836, 0.0001),
      );
    });

    test('rejects non-finite values', () {
      expect(
        () => UnitConverter.lengthToMm(double.nan, LengthUnit.mm),
        throwsArgumentError,
      );
      expect(
        () => UnitConverter.kgToWeight(double.infinity, WeightUnit.kg),
        throwsArgumentError,
      );
    });
  });
}
