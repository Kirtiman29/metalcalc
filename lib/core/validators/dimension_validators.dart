/// Input validators for geometric dimensions, densities, quantities, and pricing.
abstract final class DimensionValidators {
  static bool _isPositive(double value) => value.isFinite && value > 0;

  static String? positiveNumber(String? value, {String label = 'Value'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null || !parsed.isFinite) {
      return '$label must be a valid number';
    }
    if (parsed <= 0) {
      return '$label must be greater than 0';
    }
    return null;
  }

  static String? nonNegativeNumber(String? value, {String label = 'Value'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null || !parsed.isFinite) {
      return '$label must be a valid number';
    }
    if (parsed < 0) {
      return '$label cannot be negative';
    }
    return null;
  }

  static String? positiveInteger(String? value, {String label = 'Quantity'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null) {
      return '$label must be a whole number';
    }
    if (parsed <= 0) {
      return '$label must be at least 1';
    }
    return null;
  }

  static String? tubeWallThickness({
    required double outerDimension,
    required double wallThickness,
    String outerLabel = 'outer dimension',
  }) {
    if (!_isPositive(outerDimension)) {
      return '$outerLabel must be greater than 0';
    }
    if (!_isPositive(wallThickness)) {
      return 'Wall thickness must be greater than 0';
    }
    if (wallThickness * 2 >= outerDimension) {
      return 'Wall thickness × 2 must be less than $outerLabel';
    }
    return null;
  }

  static String? pipeWallThickness({
    required double outerDiameter,
    required double wallThickness,
  }) =>
      tubeWallThickness(
        outerDimension: outerDiameter,
        wallThickness: wallThickness,
        outerLabel: 'outer diameter',
      );

  static String? validateRoundBar({required double diameterMm}) =>
      _isPositive(diameterMm) ? null : 'Diameter must be greater than 0';

  static String? validateRoundPipe({
    required double outerDiameterMm,
    required double wallThicknessMm,
  }) =>
      tubeWallThickness(
        outerDimension: outerDiameterMm,
        wallThickness: wallThicknessMm,
        outerLabel: 'outer diameter',
      );

  static String? validateSquareBar({required double widthMm}) =>
      _isPositive(widthMm) ? null : 'Width must be greater than 0';

  static String? validateSquareTube({
    required double widthMm,
    required double wallThicknessMm,
  }) =>
      tubeWallThickness(
        outerDimension: widthMm,
        wallThickness: wallThicknessMm,
        outerLabel: 'outer width',
      );

  static String? validateRectangularBar({
    required double widthMm,
    required double heightMm,
  }) {
    if (!_isPositive(widthMm)) return 'Width must be greater than 0';
    if (!_isPositive(heightMm)) return 'Height must be greater than 0';
    return null;
  }

  static String? validateRectangularTube({
    required double widthMm,
    required double heightMm,
    required double wallThicknessMm,
  }) {
    return tubeWallThickness(
          outerDimension: widthMm,
          wallThickness: wallThicknessMm,
          outerLabel: 'width',
        ) ??
        tubeWallThickness(
          outerDimension: heightMm,
          wallThickness: wallThicknessMm,
          outerLabel: 'height',
        );
  }

  static String? validateRectangularPlate({
    required double widthMm,
    required double thicknessMm,
  }) {
    if (!_isPositive(widthMm)) return 'Width must be greater than 0';
    if (!_isPositive(thicknessMm)) return 'Thickness must be greater than 0';
    return null;
  }

  static String? validateHexagonalBar({required double acrossFlatsMm}) =>
      _isPositive(acrossFlatsMm)
          ? null
          : 'Across flats must be greater than 0';

  static String? validateEqualAngle({
    required double legWidthMm,
    required double thicknessMm,
  }) {
    if (!_isPositive(legWidthMm)) return 'Leg width must be greater than 0';
    if (!_isPositive(thicknessMm)) return 'Thickness must be greater than 0';
    if (thicknessMm >= legWidthMm) {
      return 'Thickness must be less than leg width';
    }
    return null;
  }

  static String? validateUnequalAngle({
    required double legAMm,
    required double legBMm,
    required double thicknessMm,
  }) {
    if (!_isPositive(legAMm)) return 'Leg A must be greater than 0';
    if (!_isPositive(legBMm)) return 'Leg B must be greater than 0';
    if (!_isPositive(thicknessMm)) return 'Thickness must be greater than 0';
    if (thicknessMm >= legAMm || thicknessMm >= legBMm) {
      return 'Thickness must be less than both Leg A and Leg B';
    }
    return null;
  }

  static String? validateFlangedSection({
    required double depthMm,
    required double flangeWidthMm,
    required double webThicknessMm,
    required double flangeThicknessMm,
  }) {
    if (!_isPositive(depthMm)) return 'Depth (H) must be greater than 0';
    if (!_isPositive(flangeWidthMm)) {
      return 'Flange width (B) must be greater than 0';
    }
    if (!_isPositive(webThicknessMm)) {
      return 'Web thickness (tw) must be greater than 0';
    }
    if (!_isPositive(flangeThicknessMm)) {
      return 'Flange thickness (tf) must be greater than 0';
    }
    if (flangeThicknessMm * 2 >= depthMm) {
      return '2 × Flange thickness must be less than depth (H)';
    }
    if (webThicknessMm >= flangeWidthMm) {
      return 'Web thickness must be less than flange width (B)';
    }
    return null;
  }

  static String? validateTSection({
    required double flangeWidthMm,
    required double heightMm,
    required double thicknessMm,
  }) {
    if (!_isPositive(flangeWidthMm)) {
      return 'Flange width (B) must be greater than 0';
    }
    if (!_isPositive(heightMm)) return 'Height (H) must be greater than 0';
    if (!_isPositive(thicknessMm)) return 'Thickness (t) must be greater than 0';
    if (thicknessMm >= flangeWidthMm || thicknessMm >= heightMm) {
      return 'Thickness must be less than flange width and height';
    }
    return null;
  }

  static String? validateCommonInputs({
    required double lengthMeters,
    required double densityKgPerM3,
    required int quantity,
  }) {
    if (!_isPositive(lengthMeters)) {
      return 'Length must be greater than 0';
    }
    if (!_isPositive(densityKgPerM3)) {
      return 'Density must be greater than 0';
    }
    if (quantity <= 0) {
      return 'Quantity must be at least 1';
    }
    return null;
  }

  static String? validateCircularPlate({
    required double diameterMm,
    required double thicknessMm,
  }) {
    if (!_isPositive(diameterMm)) return 'Diameter must be greater than 0';
    if (!_isPositive(thicknessMm)) return 'Thickness must be greater than 0';
    return null;
  }

  static String? validateRebar({required double diameterMm}) =>
      _isPositive(diameterMm) ? null : 'Rebar diameter must be greater than 0';

  static String? validateRoundRing({
    required double outerDiameterMm,
    required double innerDiameterMm,
  }) {
    if (!_isPositive(outerDiameterMm)) {
      return 'Outer diameter must be greater than 0';
    }
    if (!_isPositive(innerDiameterMm)) {
      return 'Inner diameter must be greater than 0';
    }
    if (innerDiameterMm >= outerDiameterMm) {
      return 'Inner diameter (ID) must be less than Outer diameter (OD)';
    }
    return null;
  }

  static String? validateCustomSection({required double areaMm2}) =>
      _isPositive(areaMm2)
          ? null
          : 'Cross-sectional area must be greater than 0';
}
