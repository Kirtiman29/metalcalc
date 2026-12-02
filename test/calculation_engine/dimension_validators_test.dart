import 'package:flutter_test/flutter_test.dart';
import 'package:metalcalc/core/validators/dimension_validators.dart';

void main() {
  group('DimensionValidators', () {
    test('validates positive and non-negative numeric strings', () {
      expect(DimensionValidators.positiveNumber('12.5'), isNull);
      expect(DimensionValidators.positiveNumber('0'), isNotNull);
      expect(DimensionValidators.positiveNumber('-1'), isNotNull);
      expect(DimensionValidators.positiveNumber('abc'), isNotNull);
      expect(DimensionValidators.positiveNumber(''), isNotNull);

      expect(DimensionValidators.nonNegativeNumber('0'), isNull);
      expect(DimensionValidators.nonNegativeNumber('-0.1'), isNotNull);

      expect(DimensionValidators.positiveInteger('3'), isNull);
      expect(DimensionValidators.positiveInteger('0'), isNotNull);
      expect(DimensionValidators.positiveInteger('1.5'), isNotNull);
    });

    test('validates shape-specific rules', () {
      expect(DimensionValidators.validateRoundBar(diameterMm: 16), isNull);
      expect(DimensionValidators.validateRoundBar(diameterMm: 0), isNotNull);

      expect(
        DimensionValidators.validateRoundPipe(
          outerDiameterMm: 50,
          wallThicknessMm: 3,
        ),
        isNull,
      );
      expect(
        DimensionValidators.validateRoundPipe(
          outerDiameterMm: 50,
          wallThicknessMm: 25,
        ),
        isNotNull,
      );

      expect(
        DimensionValidators.validateSquareTube(
          widthMm: 40,
          wallThicknessMm: 2,
        ),
        isNull,
      );
      expect(
        DimensionValidators.validateSquareTube(
          widthMm: 40,
          wallThicknessMm: 20,
        ),
        isNotNull,
      );

      expect(
        DimensionValidators.validateRectangularPlate(
          widthMm: 100,
          thicknessMm: 5,
        ),
        isNull,
      );
      expect(
        DimensionValidators.validateRectangularPlate(
          widthMm: 100,
          thicknessMm: 0,
        ),
        isNotNull,
      );
    });
  });
}
