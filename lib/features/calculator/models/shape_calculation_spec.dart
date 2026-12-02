import 'package:flutter/material.dart';

import '../../../calculation_engine/calculators/weight_calculator.dart';
import '../../../calculation_engine/unit_conversion/unit_converter.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/validators/dimension_validators.dart';
import '../../../data/models/metal_shape_model.dart';

/// Descriptor for a single numeric dimension field on a shape form.
class ShapeFieldDescriptor {
  const ShapeFieldDescriptor({
    required this.inputKey,
    required this.resolvedMmKey,
    required this.label,
    required this.hint,
    required this.icon,
    required this.testKey,
    this.isAreaMm2 = false,
  });

  final String inputKey;
  final String resolvedMmKey;
  final String label;
  final String hint;
  final IconData icon;
  final String testKey;
  final bool isAreaMm2;
}

/// Unified schema and calculation dispatcher for all 20 [MetalShapeType]s.
abstract final class ShapeCalculationSpec {
  static const Map<String, String> defaultRawDimensions = {
    'diameter': '25',
    'outerDiameter': '60.3',
    'innerDiameter': '30',
    'wallThickness': '3.5',
    'width': '50',
    'height': '80',
    'thickness': '6',
    'acrossFlats': '24',
    'legA': '50',
    'legB': '30',
    'depth': '150',
    'flangeWidth': '75',
    'webThickness': '5',
    'flangeThickness': '8',
    'customArea': '250',
  };

  /// Returns `true` when plate/disc thickness replaces the linear extrusion length.
  static bool usesThicknessInsteadOfLength(MetalShapeType type) =>
      type == MetalShapeType.circularPlate;

  static List<ShapeFieldDescriptor> fieldsFor(MetalShapeType type) {
    return switch (type) {
      MetalShapeType.roundBar => const [
          ShapeFieldDescriptor(
            inputKey: 'diameter',
            resolvedMmKey: 'diameterMm',
            label: 'Diameter (Ø D)',
            hint: 'Solid shaft / rod',
            icon: Icons.trip_origin,
            testKey: 'input-diameter',
          ),
        ],
      MetalShapeType.roundPipe => const [
          ShapeFieldDescriptor(
            inputKey: 'outerDiameter',
            resolvedMmKey: 'outerDiameterMm',
            label: 'Outer Diameter (OD)',
            hint: 'Std: DN / NB',
            icon: Icons.radio_button_unchecked,
            testKey: 'input-od',
          ),
          ShapeFieldDescriptor(
            inputKey: 'wallThickness',
            resolvedMmKey: 'wallThicknessMm',
            label: 'Wall Thickness (T)',
            hint: '2T < OD required',
            icon: Icons.line_weight,
            testKey: 'input-wall-thickness',
          ),
        ],
      MetalShapeType.squareBar => const [
          ShapeFieldDescriptor(
            inputKey: 'width',
            resolvedMmKey: 'widthMm',
            label: 'Width (W)',
            hint: 'Square billet / stock',
            icon: Icons.square_outlined,
            testKey: 'input-width',
          ),
        ],
      MetalShapeType.squareTube => const [
          ShapeFieldDescriptor(
            inputKey: 'width',
            resolvedMmKey: 'widthMm',
            label: 'Outer Width (B)',
            hint: 'Square Hollow Section',
            icon: Icons.crop_square,
            testKey: 'input-width',
          ),
          ShapeFieldDescriptor(
            inputKey: 'wallThickness',
            resolvedMmKey: 'wallThicknessMm',
            label: 'Wall Thickness (T)',
            hint: '2T < B required',
            icon: Icons.line_weight,
            testKey: 'input-wall-thickness',
          ),
        ],
      MetalShapeType.rectangularBar => const [
          ShapeFieldDescriptor(
            inputKey: 'width',
            resolvedMmKey: 'widthMm',
            label: 'Width (W)',
            hint: 'Section width',
            icon: Icons.view_column_outlined,
            testKey: 'input-width',
          ),
          ShapeFieldDescriptor(
            inputKey: 'height',
            resolvedMmKey: 'heightMm',
            label: 'Height (H)',
            hint: 'Section height',
            icon: Icons.height,
            testKey: 'input-height',
          ),
        ],
      MetalShapeType.rectangularTube => const [
          ShapeFieldDescriptor(
            inputKey: 'width',
            resolvedMmKey: 'widthMm',
            label: 'Width (W)',
            hint: 'Outer width',
            icon: Icons.view_column_outlined,
            testKey: 'input-width',
          ),
          ShapeFieldDescriptor(
            inputKey: 'height',
            resolvedMmKey: 'heightMm',
            label: 'Height (H)',
            hint: 'Outer height',
            icon: Icons.height,
            testKey: 'input-height',
          ),
          ShapeFieldDescriptor(
            inputKey: 'wallThickness',
            resolvedMmKey: 'wallThicknessMm',
            label: 'Wall Thickness (T)',
            hint: '2T < min(W, H)',
            icon: Icons.line_weight,
            testKey: 'input-wall-thickness',
          ),
        ],
      MetalShapeType.flatBar => const [
          ShapeFieldDescriptor(
            inputKey: 'width',
            resolvedMmKey: 'widthMm',
            label: 'Width (W)',
            hint: 'Flat bar width',
            icon: Icons.view_column_outlined,
            testKey: 'input-width',
          ),
          ShapeFieldDescriptor(
            inputKey: 'thickness',
            resolvedMmKey: 'thicknessMm',
            label: 'Thickness (T)',
            hint: 'Bar thickness',
            icon: Icons.layers_outlined,
            testKey: 'input-thickness',
          ),
        ],
      MetalShapeType.metalPlate => const [
          ShapeFieldDescriptor(
            inputKey: 'width',
            resolvedMmKey: 'widthMm',
            label: 'Plate Width (W)',
            hint: 'Sheet / plate width',
            icon: Icons.view_column_outlined,
            testKey: 'input-width',
          ),
          ShapeFieldDescriptor(
            inputKey: 'thickness',
            resolvedMmKey: 'thicknessMm',
            label: 'Plate Thickness (T)',
            hint: 'Gauge / plate thickness',
            icon: Icons.layers_outlined,
            testKey: 'input-thickness',
          ),
        ],
      MetalShapeType.hexagonalBar => const [
          ShapeFieldDescriptor(
            inputKey: 'acrossFlats',
            resolvedMmKey: 'acrossFlatsMm',
            label: 'Across Flats (s)',
            hint: 'Wrench flat-to-flat',
            icon: Icons.hexagon_outlined,
            testKey: 'input-across-flats',
          ),
        ],
      MetalShapeType.equalAngle => const [
          ShapeFieldDescriptor(
            inputKey: 'legA',
            resolvedMmKey: 'legAMm',
            label: 'Leg Width (A)',
            hint: 'Equal leg length',
            icon: Icons.turn_sharp_right,
            testKey: 'input-leg-a',
          ),
          ShapeFieldDescriptor(
            inputKey: 'thickness',
            resolvedMmKey: 'thicknessMm',
            label: 'Thickness (T)',
            hint: 'T < A required',
            icon: Icons.line_weight,
            testKey: 'input-thickness',
          ),
        ],
      MetalShapeType.unequalAngle => const [
          ShapeFieldDescriptor(
            inputKey: 'legA',
            resolvedMmKey: 'legAMm',
            label: 'Leg A',
            hint: 'Longer leg',
            icon: Icons.turn_sharp_right,
            testKey: 'input-leg-a',
          ),
          ShapeFieldDescriptor(
            inputKey: 'legB',
            resolvedMmKey: 'legBMm',
            label: 'Leg B',
            hint: 'Shorter leg',
            icon: Icons.turn_sharp_left,
            testKey: 'input-leg-b',
          ),
          ShapeFieldDescriptor(
            inputKey: 'thickness',
            resolvedMmKey: 'thicknessMm',
            label: 'Thickness (T)',
            hint: 'T < min(A, B)',
            icon: Icons.line_weight,
            testKey: 'input-thickness',
          ),
        ],
      MetalShapeType.iBeam ||
      MetalShapeType.hBeam ||
      MetalShapeType.cChannel =>
        const [
          ShapeFieldDescriptor(
            inputKey: 'depth',
            resolvedMmKey: 'depthMm',
            label: 'Depth (H)',
            hint: 'Overall section depth',
            icon: Icons.height,
            testKey: 'input-depth',
          ),
          ShapeFieldDescriptor(
            inputKey: 'flangeWidth',
            resolvedMmKey: 'flangeWidthMm',
            label: 'Flange Width (B)',
            hint: 'Overall flange width',
            icon: Icons.view_column_outlined,
            testKey: 'input-flange-width',
          ),
          ShapeFieldDescriptor(
            inputKey: 'webThickness',
            resolvedMmKey: 'webThicknessMm',
            label: 'Web Thickness (tw)',
            hint: 'tw < B required',
            icon: Icons.line_weight,
            testKey: 'input-web-thickness',
          ),
          ShapeFieldDescriptor(
            inputKey: 'flangeThickness',
            resolvedMmKey: 'flangeThicknessMm',
            label: 'Flange Thickness (tf)',
            hint: '2tf < H required',
            icon: Icons.layers_outlined,
            testKey: 'input-flange-thickness',
          ),
        ],
      MetalShapeType.tSection => const [
          ShapeFieldDescriptor(
            inputKey: 'flangeWidth',
            resolvedMmKey: 'flangeWidthMm',
            label: 'Flange Width (B)',
            hint: 'Top flange width',
            icon: Icons.view_column_outlined,
            testKey: 'input-flange-width',
          ),
          ShapeFieldDescriptor(
            inputKey: 'height',
            resolvedMmKey: 'heightMm',
            label: 'Height (H)',
            hint: 'Overall T height',
            icon: Icons.height,
            testKey: 'input-height',
          ),
          ShapeFieldDescriptor(
            inputKey: 'thickness',
            resolvedMmKey: 'thicknessMm',
            label: 'Thickness (t)',
            hint: 't < min(B, H)',
            icon: Icons.line_weight,
            testKey: 'input-thickness',
          ),
        ],
      MetalShapeType.metalSheet => const [
          ShapeFieldDescriptor(
            inputKey: 'width',
            resolvedMmKey: 'widthMm',
            label: 'Sheet Width (W)',
            hint: 'Cold / hot rolled sheet width',
            icon: Icons.view_column_outlined,
            testKey: 'input-width',
          ),
          ShapeFieldDescriptor(
            inputKey: 'thickness',
            resolvedMmKey: 'thicknessMm',
            label: 'Sheet Thickness (T)',
            hint: 'Gauge / sheet thickness',
            icon: Icons.layers_outlined,
            testKey: 'input-thickness',
          ),
        ],
      MetalShapeType.circularPlate => const [
          ShapeFieldDescriptor(
            inputKey: 'diameter',
            resolvedMmKey: 'diameterMm',
            label: 'Disc Diameter (Ø D)',
            hint: 'Outer plate / flange blank diameter',
            icon: Icons.trip_origin,
            testKey: 'input-diameter',
          ),
          ShapeFieldDescriptor(
            inputKey: 'thickness',
            resolvedMmKey: 'thicknessMm',
            label: 'Plate Thickness (T)',
            hint: 'Axial disc thickness',
            icon: Icons.layers_outlined,
            testKey: 'input-thickness',
          ),
        ],
      MetalShapeType.rebar => const [
          ShapeFieldDescriptor(
            inputKey: 'diameter',
            resolvedMmKey: 'diameterMm',
            label: 'Bar Diameter (Ø D)',
            hint: 'Nominal TMT / rebar size',
            icon: Icons.line_axis,
            testKey: 'input-diameter',
          ),
        ],
      MetalShapeType.roundRing => const [
          ShapeFieldDescriptor(
            inputKey: 'outerDiameter',
            resolvedMmKey: 'outerDiameterMm',
            label: 'Outer Diameter (OD)',
            hint: 'Outer ring / collar diameter',
            icon: Icons.radio_button_unchecked,
            testKey: 'input-od',
          ),
          ShapeFieldDescriptor(
            inputKey: 'innerDiameter',
            resolvedMmKey: 'innerDiameterMm',
            label: 'Inner Diameter (ID)',
            hint: 'ID < OD required',
            icon: Icons.adjust,
            testKey: 'input-id',
          ),
        ],
      MetalShapeType.customSection => const [
          ShapeFieldDescriptor(
            inputKey: 'customArea',
            resolvedMmKey: 'customAreaMm2',
            label: 'Cross-Sectional Area',
            hint: 'User-defined geometry area',
            icon: Icons.pentagon_outlined,
            testKey: 'input-custom-area',
            isAreaMm2: true,
          ),
        ],
    };
  }

  /// Parses, validates, and calculates weight for any of the 20 shapes.
  static ({
    String? error,
    WeightCalculationResult? weight,
    Map<String, double> dimensionsMm,
  }) validateAndCalculate({
    required MetalShapeType shapeType,
    required Map<String, String> dimensionsRaw,
    required LengthUnit dimensionUnit,
    required double lengthMeters,
    required double densityKgPerM3,
    required int quantity,
  }) {
    final fields = fieldsFor(shapeType);
    final resolved = <String, double>{};

    for (final field in fields) {
      final raw = (dimensionsRaw[field.inputKey] ?? '').trim();
      final parsed = double.tryParse(raw);
      if (parsed == null || !parsed.isFinite) {
        return (
          error: '${field.label} must be a valid number',
          weight: null,
          dimensionsMm: const {},
        );
      }
      resolved[field.resolvedMmKey] = field.isAreaMm2
          ? parsed
          : UnitConverter.lengthToMm(parsed, dimensionUnit);
    }

    final validationError = switch (shapeType) {
      MetalShapeType.roundBar => DimensionValidators.validateRoundBar(
          diameterMm: resolved['diameterMm']!,
        ),
      MetalShapeType.roundPipe => DimensionValidators.validateRoundPipe(
          outerDiameterMm: resolved['outerDiameterMm']!,
          wallThicknessMm: resolved['wallThicknessMm']!,
        ),
      MetalShapeType.squareBar => DimensionValidators.validateSquareBar(
          widthMm: resolved['widthMm']!,
        ),
      MetalShapeType.squareTube => DimensionValidators.validateSquareTube(
          widthMm: resolved['widthMm']!,
          wallThicknessMm: resolved['wallThicknessMm']!,
        ),
      MetalShapeType.rectangularBar =>
        DimensionValidators.validateRectangularBar(
          widthMm: resolved['widthMm']!,
          heightMm: resolved['heightMm']!,
        ),
      MetalShapeType.rectangularTube =>
        DimensionValidators.validateRectangularTube(
          widthMm: resolved['widthMm']!,
          heightMm: resolved['heightMm']!,
          wallThicknessMm: resolved['wallThicknessMm']!,
        ),
      MetalShapeType.flatBar ||
      MetalShapeType.metalPlate =>
        DimensionValidators.validateRectangularPlate(
          widthMm: resolved['widthMm']!,
          thicknessMm: resolved['thicknessMm']!,
        ),
      MetalShapeType.hexagonalBar => DimensionValidators.validateHexagonalBar(
          acrossFlatsMm: resolved['acrossFlatsMm']!,
        ),
      MetalShapeType.equalAngle => DimensionValidators.validateEqualAngle(
          legWidthMm: resolved['legAMm']!,
          thicknessMm: resolved['thicknessMm']!,
        ),
      MetalShapeType.unequalAngle => DimensionValidators.validateUnequalAngle(
          legAMm: resolved['legAMm']!,
          legBMm: resolved['legBMm']!,
          thicknessMm: resolved['thicknessMm']!,
        ),
      MetalShapeType.iBeam ||
      MetalShapeType.hBeam ||
      MetalShapeType.cChannel =>
        DimensionValidators.validateFlangedSection(
          depthMm: resolved['depthMm']!,
          flangeWidthMm: resolved['flangeWidthMm']!,
          webThicknessMm: resolved['webThicknessMm']!,
          flangeThicknessMm: resolved['flangeThicknessMm']!,
        ),
      MetalShapeType.tSection => DimensionValidators.validateTSection(
          flangeWidthMm: resolved['flangeWidthMm']!,
          heightMm: resolved['heightMm']!,
          thicknessMm: resolved['thicknessMm']!,
        ),
      MetalShapeType.metalSheet => DimensionValidators.validateRectangularPlate(
          widthMm: resolved['widthMm']!,
          thicknessMm: resolved['thicknessMm']!,
        ),
      MetalShapeType.circularPlate => DimensionValidators.validateCircularPlate(
          diameterMm: resolved['diameterMm']!,
          thicknessMm: resolved['thicknessMm']!,
        ),
      MetalShapeType.rebar => DimensionValidators.validateRebar(
          diameterMm: resolved['diameterMm']!,
        ),
      MetalShapeType.roundRing => DimensionValidators.validateRoundRing(
          outerDiameterMm: resolved['outerDiameterMm']!,
          innerDiameterMm: resolved['innerDiameterMm']!,
        ),
      MetalShapeType.customSection => DimensionValidators.validateCustomSection(
          areaMm2: resolved['customAreaMm2']!,
        ),
    };

    if (validationError != null) {
      return (error: validationError, weight: null, dimensionsMm: const {});
    }

    final weight = switch (shapeType) {
      MetalShapeType.roundBar => WeightCalculator.roundBar(
          diameterMm: resolved['diameterMm']!,
          lengthMeters: lengthMeters,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
      MetalShapeType.roundPipe => WeightCalculator.roundPipe(
          outerDiameterMm: resolved['outerDiameterMm']!,
          wallThicknessMm: resolved['wallThicknessMm']!,
          lengthMeters: lengthMeters,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
      MetalShapeType.squareBar => WeightCalculator.squareBar(
          widthMm: resolved['widthMm']!,
          lengthMeters: lengthMeters,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
      MetalShapeType.squareTube => WeightCalculator.squareTube(
          widthMm: resolved['widthMm']!,
          wallThicknessMm: resolved['wallThicknessMm']!,
          lengthMeters: lengthMeters,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
      MetalShapeType.rectangularBar => WeightCalculator.rectangularBar(
          widthMm: resolved['widthMm']!,
          heightMm: resolved['heightMm']!,
          lengthMeters: lengthMeters,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
      MetalShapeType.rectangularTube => WeightCalculator.rectangularTube(
          widthMm: resolved['widthMm']!,
          heightMm: resolved['heightMm']!,
          wallThicknessMm: resolved['wallThicknessMm']!,
          lengthMeters: lengthMeters,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
      MetalShapeType.flatBar => WeightCalculator.flatBar(
          widthMm: resolved['widthMm']!,
          thicknessMm: resolved['thicknessMm']!,
          lengthMeters: lengthMeters,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
      MetalShapeType.metalPlate => WeightCalculator.rectangularPlate(
          widthMm: resolved['widthMm']!,
          thicknessMm: resolved['thicknessMm']!,
          lengthMeters: lengthMeters,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
      MetalShapeType.hexagonalBar => WeightCalculator.hexagonalBar(
          acrossFlatsMm: resolved['acrossFlatsMm']!,
          lengthMeters: lengthMeters,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
      MetalShapeType.equalAngle => WeightCalculator.equalAngle(
          legWidthMm: resolved['legAMm']!,
          thicknessMm: resolved['thicknessMm']!,
          lengthMeters: lengthMeters,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
      MetalShapeType.unequalAngle => WeightCalculator.unequalAngle(
          legAMm: resolved['legAMm']!,
          legBMm: resolved['legBMm']!,
          thicknessMm: resolved['thicknessMm']!,
          lengthMeters: lengthMeters,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
      MetalShapeType.iBeam => WeightCalculator.iBeam(
          depthMm: resolved['depthMm']!,
          flangeWidthMm: resolved['flangeWidthMm']!,
          webThicknessMm: resolved['webThicknessMm']!,
          flangeThicknessMm: resolved['flangeThicknessMm']!,
          lengthMeters: lengthMeters,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
      MetalShapeType.hBeam => WeightCalculator.hBeam(
          depthMm: resolved['depthMm']!,
          flangeWidthMm: resolved['flangeWidthMm']!,
          webThicknessMm: resolved['webThicknessMm']!,
          flangeThicknessMm: resolved['flangeThicknessMm']!,
          lengthMeters: lengthMeters,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
      MetalShapeType.cChannel => WeightCalculator.cChannel(
          depthMm: resolved['depthMm']!,
          flangeWidthMm: resolved['flangeWidthMm']!,
          webThicknessMm: resolved['webThicknessMm']!,
          flangeThicknessMm: resolved['flangeThicknessMm']!,
          lengthMeters: lengthMeters,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
      MetalShapeType.tSection => WeightCalculator.tSection(
          flangeWidthMm: resolved['flangeWidthMm']!,
          heightMm: resolved['heightMm']!,
          thicknessMm: resolved['thicknessMm']!,
          lengthMeters: lengthMeters,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
      MetalShapeType.metalSheet => WeightCalculator.metalSheet(
          widthMm: resolved['widthMm']!,
          thicknessMm: resolved['thicknessMm']!,
          lengthMeters: lengthMeters,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
      MetalShapeType.circularPlate => WeightCalculator.circularPlate(
          diameterMm: resolved['diameterMm']!,
          thicknessMm: resolved['thicknessMm']!,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
      MetalShapeType.rebar => WeightCalculator.rebar(
          diameterMm: resolved['diameterMm']!,
          lengthMeters: lengthMeters,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
      MetalShapeType.roundRing => WeightCalculator.roundRing(
          outerDiameterMm: resolved['outerDiameterMm']!,
          innerDiameterMm: resolved['innerDiameterMm']!,
          lengthMeters: lengthMeters,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
      MetalShapeType.customSection => WeightCalculator.customSection(
          areaMm2: resolved['customAreaMm2']!,
          lengthMeters: lengthMeters,
          densityKgPerM3: densityKgPerM3,
          quantity: quantity,
        ),
    };

    return (error: null, weight: weight, dimensionsMm: resolved);
  }

  /// Parameter label/value pairs for Result and Saved Detail screens.
  static List<({String label, String value})> dimensionRows(
    MetalShapeType shapeType,
    Map<String, double> dimsMm,
  ) {
    return fieldsFor(shapeType).map((field) {
      final val = dimsMm[field.resolvedMmKey] ?? 0;
      return (
        label: field.label,
        value:
            '${AppFormatters.formatNumber(val)} ${field.isAreaMm2 ? 'mm²' : 'mm'}',
      );
    }).toList();
  }

  /// Compact one-line dimension summary for History cards.
  static String compactSummary(
    MetalShapeType shapeType,
    Map<String, double> dimsMm,
  ) {
    final fields = fieldsFor(shapeType);
    if (fields.isEmpty) return '';
    final values = fields
        .map((f) => AppFormatters.formatNumber(dimsMm[f.resolvedMmKey] ?? 0))
        .join(' × ');
    return '$values mm';
  }

  /// Formula equation, substituted values, and validation summary for Breakdown.
  static ({String equation, String substitution, String validationNote})
      areaDerivation(
    MetalShapeType shapeType,
    Map<String, double> d,
    double areaMm2,
  ) {
    final areaStr = AppFormatters.formatNumber(areaMm2);
    return switch (shapeType) {
      MetalShapeType.roundBar => (
          equation: 'A = (π / 4) × D²',
          substitution:
              '(π / 4) × ${AppFormatters.formatNumber(d['diameterMm'] ?? 0)}² = $areaStr mm²',
          validationNote:
              'Diameter D = ${AppFormatters.formatNumber(d['diameterMm'] ?? 0)} mm > 0',
        ),
      MetalShapeType.roundPipe => () {
          final od = d['outerDiameterMm'] ?? 0;
          final t = d['wallThicknessMm'] ?? 0;
          final id = od - (2 * t);
          return (
            equation: 'A = (π / 4) × (OD² − ID²),  ID = OD − 2T',
            substitution:
                'ID = ${AppFormatters.formatNumber(id)} mm  →  A = $areaStr mm²',
            validationNote:
                'Internal bore clearance passed: ${AppFormatters.formatNumber(id)} mm > 0',
          );
        }(),
      MetalShapeType.squareBar => (
          equation: 'A = W²',
          substitution:
              '${AppFormatters.formatNumber(d['widthMm'] ?? 0)}² = $areaStr mm²',
          validationNote: 'Width W > 0 validated',
        ),
      MetalShapeType.squareTube => () {
          final b = d['widthMm'] ?? 0;
          final t = d['wallThicknessMm'] ?? 0;
          final inner = b - (2 * t);
          return (
            equation: 'A = B² − (B − 2T)²',
            substitution:
                '${AppFormatters.formatNumber(b)}² − ${AppFormatters.formatNumber(inner)}² = $areaStr mm²',
            validationNote:
                'Inner cavity passed: ${AppFormatters.formatNumber(inner)} mm > 0',
          );
        }(),
      MetalShapeType.rectangularBar => (
          equation: 'A = W × H',
          substitution:
              '${AppFormatters.formatNumber(d['widthMm'] ?? 0)} × ${AppFormatters.formatNumber(d['heightMm'] ?? 0)} = $areaStr mm²',
          validationNote: 'Width and Height > 0 validated',
        ),
      MetalShapeType.rectangularTube => () {
          final w = d['widthMm'] ?? 0;
          final h = d['heightMm'] ?? 0;
          final t = d['wallThicknessMm'] ?? 0;
          return (
            equation: 'A = WH − (W − 2T)(H − 2T)',
            substitution:
                '(${AppFormatters.formatNumber(w)} × ${AppFormatters.formatNumber(h)}) − (${AppFormatters.formatNumber(w - 2 * t)} × ${AppFormatters.formatNumber(h - 2 * t)}) = $areaStr mm²',
            validationNote: 'Wall clearance 2T < min(W, H) passed',
          );
        }(),
      MetalShapeType.flatBar || MetalShapeType.metalPlate => (
          equation: 'A = Width × Thickness',
          substitution:
              '${AppFormatters.formatNumber(d['widthMm'] ?? 0)} × ${AppFormatters.formatNumber(d['thicknessMm'] ?? 0)} = $areaStr mm²',
          validationNote: 'Width and Thickness > 0 validated',
        ),
      MetalShapeType.hexagonalBar => (
          equation: 'A = (√3 / 2) × s²',
          substitution:
              '0.866025 × ${AppFormatters.formatNumber(d['acrossFlatsMm'] ?? 0)}² = $areaStr mm²',
          validationNote: 'Across flats s > 0 validated',
        ),
      MetalShapeType.equalAngle => (
          equation: 'A = (2A − T) × T',
          substitution:
              '(2×${AppFormatters.formatNumber(d['legAMm'] ?? 0)} − ${AppFormatters.formatNumber(d['thicknessMm'] ?? 0)}) × ${AppFormatters.formatNumber(d['thicknessMm'] ?? 0)} = $areaStr mm²',
          validationNote: 'Thickness T < Leg A passed',
        ),
      MetalShapeType.unequalAngle => (
          equation: 'A = (A + B − T) × T',
          substitution:
              '(${AppFormatters.formatNumber(d['legAMm'] ?? 0)} + ${AppFormatters.formatNumber(d['legBMm'] ?? 0)} − ${AppFormatters.formatNumber(d['thicknessMm'] ?? 0)}) × ${AppFormatters.formatNumber(d['thicknessMm'] ?? 0)} = $areaStr mm²',
          validationNote: 'Thickness T < min(A, B) passed',
        ),
      MetalShapeType.iBeam ||
      MetalShapeType.hBeam ||
      MetalShapeType.cChannel =>
        (
          equation: 'A = 2(B × tf) + (H − 2tf) × tw',
          substitution:
              'Flanges + Web = $areaStr mm² (nominal geometric)',
          validationNote: '2×tf < H and tw < B passed',
        ),
      MetalShapeType.tSection => (
          equation: 'A = (B + H − t) × t',
          substitution:
              '(${AppFormatters.formatNumber(d['flangeWidthMm'] ?? 0)} + ${AppFormatters.formatNumber(d['heightMm'] ?? 0)} − ${AppFormatters.formatNumber(d['thicknessMm'] ?? 0)}) × ${AppFormatters.formatNumber(d['thicknessMm'] ?? 0)} = $areaStr mm²',
          validationNote: 'Thickness t < min(B, H) passed',
        ),
      MetalShapeType.metalSheet => (
          equation: 'A = Width × Thickness',
          substitution:
              '${AppFormatters.formatNumber(d['widthMm'] ?? 0)} × ${AppFormatters.formatNumber(d['thicknessMm'] ?? 0)} = $areaStr mm²',
          validationNote: 'Sheet Width and Thickness > 0 validated',
        ),
      MetalShapeType.circularPlate => (
          equation: 'A = (π / 4) × D²,  W = A × T × ρ × 10⁻⁹',
          substitution:
              '(π / 4) × ${AppFormatters.formatNumber(d['diameterMm'] ?? 0)}² = $areaStr mm² (T = ${AppFormatters.formatNumber(d['thicknessMm'] ?? 0)} mm)',
          validationNote: 'Disc Diameter D > 0 and Thickness T > 0 validated',
        ),
      MetalShapeType.rebar => () {
          final dia = d['diameterMm'] ?? 0;
          final d2By162 = (dia * dia) / 162.0;
          return (
            equation: 'A = (π / 4) × D²  (nominal steel ≈ D²/162 kg/m)',
            substitution:
                'D = ${AppFormatters.formatNumber(dia)} mm → A = $areaStr mm² (nominal ≈ ${AppFormatters.formatNumber(d2By162, decimals: 3)} kg/m)',
            validationNote: 'Bar Diameter D > 0 validated',
          );
        }(),
      MetalShapeType.roundRing => (
          equation: 'A = (π / 4) × (OD² − ID²)',
          substitution:
              '(π / 4) × (${AppFormatters.formatNumber(d['outerDiameterMm'] ?? 0)}² − ${AppFormatters.formatNumber(d['innerDiameterMm'] ?? 0)}²) = $areaStr mm²',
          validationNote: 'Annular bore clearance 0 < ID < OD validated',
        ),
      MetalShapeType.customSection => (
          equation: 'User-Defined Cross-Sectional Area (A)',
          substitution: 'Direct input A = $areaStr mm² (custom geometry)',
          validationNote:
              'Result uses user-defined geometry area and selected alloy density',
        ),
    };
  }
}
