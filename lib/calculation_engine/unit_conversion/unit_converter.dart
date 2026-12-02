/// Unit conversion helpers for lengths, dimensions, weights, and densities.
enum LengthUnit { mm, cm, m, inch, ft }

enum WeightUnit { kg, g, lb, ton }

enum DensityUnit { kgPerM3, gPerCm3, lbPerIn3 }

abstract final class UnitConverter {
  static const double _mmPerInch = 25.4;
  static const double _mmPerFoot = 304.8;
  static const double _lbPerKg = 2.20462262185;
  static const double _kgPerM3PerLbPerIn3 = 27679.90471;

  static double _requireFinite(double value, String name) {
    if (!value.isFinite) {
      throw ArgumentError.value(value, name, '$name must be finite');
    }
    return value;
  }

  /// Converts a length or dimension in [unit] to **millimeters (mm)**.
  static double lengthToMm(double value, LengthUnit unit) {
    final v = _requireFinite(value, 'value');
    return switch (unit) {
      LengthUnit.mm => v,
      LengthUnit.cm => v * 10.0,
      LengthUnit.m => v * 1000.0,
      LengthUnit.inch => v * _mmPerInch,
      LengthUnit.ft => v * _mmPerFoot,
    };
  }

  /// Converts **millimeters (mm)** to [unit].
  static double mmToLength(double mm, LengthUnit unit) {
    final v = _requireFinite(mm, 'mm');
    return switch (unit) {
      LengthUnit.mm => v,
      LengthUnit.cm => v / 10.0,
      LengthUnit.m => v / 1000.0,
      LengthUnit.inch => v / _mmPerInch,
      LengthUnit.ft => v / _mmPerFoot,
    };
  }

  /// Converts a length in [unit] to **meters (m)**.
  static double lengthToMeters(double value, LengthUnit unit) =>
      lengthToMm(value, unit) / 1000.0;

  /// Converts **meters (m)** to [unit].
  static double metersToLength(double meters, LengthUnit unit) =>
      mmToLength(_requireFinite(meters, 'meters') * 1000.0, unit);

  /// Converts **kilograms (kg)** to [unit].
  static double kgToWeight(double kg, WeightUnit unit) {
    final v = _requireFinite(kg, 'kg');
    return switch (unit) {
      WeightUnit.kg => v,
      WeightUnit.g => v * 1000.0,
      WeightUnit.lb => v * _lbPerKg,
      WeightUnit.ton => v / 1000.0,
    };
  }

  /// Converts a weight in [unit] to **kilograms (kg)**.
  static double weightToKg(double value, WeightUnit unit) {
    final v = _requireFinite(value, 'value');
    return switch (unit) {
      WeightUnit.kg => v,
      WeightUnit.g => v / 1000.0,
      WeightUnit.lb => v / _lbPerKg,
      WeightUnit.ton => v * 1000.0,
    };
  }

  /// Converts density in [unit] to **kg/m³**.
  static double densityToKgPerM3(double value, DensityUnit unit) {
    final v = _requireFinite(value, 'value');
    return switch (unit) {
      DensityUnit.kgPerM3 => v,
      DensityUnit.gPerCm3 => v * 1000.0,
      DensityUnit.lbPerIn3 => v * _kgPerM3PerLbPerIn3,
    };
  }

  /// Converts density in **kg/m³** to [unit].
  static double kgPerM3ToDensity(double kgPerM3, DensityUnit unit) {
    final v = _requireFinite(kgPerM3, 'kgPerM3');
    return switch (unit) {
      DensityUnit.kgPerM3 => v,
      DensityUnit.gPerCm3 => v / 1000.0,
      DensityUnit.lbPerIn3 => v / _kgPerM3PerLbPerIn3,
    };
  }
}
