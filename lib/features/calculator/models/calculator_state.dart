import '../../../calculation_engine/calculators/weight_calculator.dart';
import '../../../calculation_engine/pricing/pricing_engine.dart';
import '../../../calculation_engine/unit_conversion/unit_converter.dart';
import '../../../data/models/metal_material_model.dart';
import '../../../data/models/metal_shape_model.dart';
import '../../../data/models/standard_section_model.dart';
import 'shape_calculation_spec.dart';

/// Immutable UI and calculation state for the dynamic calculator screen.
class CalculatorState {
  const CalculatorState({
    required this.shapeType,
    this.dimensionUnit = LengthUnit.mm,
    this.lengthUnit = LengthUnit.m,
    this.dimensionsRaw = ShapeCalculationSpec.defaultRawDimensions,
    this.lengthRaw = '6.0',
    this.quantity = 1,
    this.pricePerKgRaw = '',
    this.taxPercent = 18.0,
    this.calculationName = '',
    this.validationError,
    this.weightResult,
    this.priceResult,
    this.calculatedDimensionsMm = const {},
    this.calculatedLengthMeters,
    this.calculatedMaterial,
    this.calculatedShapeType,
    this.selectedStandardSection,
    this.calculatedStandardSection,
  });

  final MetalShapeType shapeType;
  final LengthUnit dimensionUnit;
  final LengthUnit lengthUnit;
  final Map<String, String> dimensionsRaw;
  final String lengthRaw;
  final int quantity;
  final String pricePerKgRaw;
  final double taxPercent;
  final String calculationName;
  final String? validationError;

  final WeightCalculationResult? weightResult;
  final PriceBreakdown? priceResult;
  final Map<String, double> calculatedDimensionsMm;
  final double? calculatedLengthMeters;
  final MetalMaterialModel? calculatedMaterial;
  final MetalShapeType? calculatedShapeType;
  final StandardSectionModel? selectedStandardSection;
  final StandardSectionModel? calculatedStandardSection;

  String dimensionValue(String key) => dimensionsRaw[key] ?? '';

  CalculatorState copyWith({
    MetalShapeType? shapeType,
    LengthUnit? dimensionUnit,
    LengthUnit? lengthUnit,
    Map<String, String>? dimensionsRaw,
    String? lengthRaw,
    int? quantity,
    String? pricePerKgRaw,
    double? taxPercent,
    String? calculationName,
    String? validationError,
    bool clearValidationError = false,
    WeightCalculationResult? weightResult,
    PriceBreakdown? priceResult,
    bool clearResult = false,
    Map<String, double>? calculatedDimensionsMm,
    double? calculatedLengthMeters,
    MetalMaterialModel? calculatedMaterial,
    MetalShapeType? calculatedShapeType,
    StandardSectionModel? selectedStandardSection,
    bool clearStandardSection = false,
    StandardSectionModel? calculatedStandardSection,
  }) {
    return CalculatorState(
      shapeType: shapeType ?? this.shapeType,
      dimensionUnit: dimensionUnit ?? this.dimensionUnit,
      lengthUnit: lengthUnit ?? this.lengthUnit,
      dimensionsRaw: dimensionsRaw ?? this.dimensionsRaw,
      lengthRaw: lengthRaw ?? this.lengthRaw,
      quantity: quantity ?? this.quantity,
      pricePerKgRaw: pricePerKgRaw ?? this.pricePerKgRaw,
      taxPercent: taxPercent ?? this.taxPercent,
      calculationName: calculationName ?? this.calculationName,
      validationError: clearValidationError
          ? null
          : (validationError ?? this.validationError),
      weightResult: clearResult ? null : (weightResult ?? this.weightResult),
      priceResult: clearResult ? null : (priceResult ?? this.priceResult),
      calculatedDimensionsMm: clearResult
          ? const {}
          : (calculatedDimensionsMm ?? this.calculatedDimensionsMm),
      calculatedLengthMeters: clearResult
          ? null
          : (calculatedLengthMeters ?? this.calculatedLengthMeters),
      calculatedMaterial: clearResult
          ? null
          : (calculatedMaterial ?? this.calculatedMaterial),
      calculatedShapeType: clearResult
          ? null
          : (calculatedShapeType ?? this.calculatedShapeType),
      selectedStandardSection: clearStandardSection
          ? null
          : (selectedStandardSection ?? this.selectedStandardSection),
      calculatedStandardSection: clearResult
          ? null
          : (calculatedStandardSection ?? this.calculatedStandardSection),
    );
  }
}
