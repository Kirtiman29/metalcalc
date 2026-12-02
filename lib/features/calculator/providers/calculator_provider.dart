import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../calculation_engine/calculators/weight_calculator.dart';
import '../../../calculation_engine/pricing/pricing_engine.dart';
import '../../../calculation_engine/unit_conversion/unit_converter.dart';
import '../../../core/validators/dimension_validators.dart';
import '../../../data/models/metal_material_model.dart';
import '../../../data/models/metal_shape_model.dart';
import '../../../data/models/standard_section_model.dart';
import '../../shapes/providers/shape_selection_provider.dart';
import '../models/calculator_state.dart';
import '../models/shape_calculation_spec.dart';

/// Orchestrates dynamic dimension inputs, validation, and weight calculation:
/// User Input -> CalculatorProvider -> DimensionValidators -> ShapeGeometry -> WeightCalculator.
class CalculatorNotifier extends Notifier<CalculatorState> {
  @override
  CalculatorState build() {
    final initialShape = ref.read(selectedShapeTypeProvider);

    ref.listen<MetalShapeType>(selectedShapeTypeProvider, (prev, next) {
      if (prev != next) {
        state = state.copyWith(
          shapeType: next,
          clearValidationError: true,
          clearStandardSection: true,
        );
      }
    });

    return CalculatorState(shapeType: initialShape);
  }

  void setDimensionUnit(LengthUnit unit) {
    state = state.copyWith(
      dimensionUnit: unit,
      clearValidationError: true,
    );
  }

  void setLengthUnit(LengthUnit unit) {
    state = state.copyWith(
      lengthUnit: unit,
      clearValidationError: true,
    );
  }

  void updateDimension(String key, String value) {
    final nextMap = Map<String, String>.from(state.dimensionsRaw)
      ..[key] = value;
    state = state.copyWith(
      dimensionsRaw: nextMap,
      clearValidationError: true,
      clearStandardSection: true,
    );
  }

  /// Auto-fills calculator dimensions from a published IS 808 [section].
  void applyStandardSection(StandardSectionModel section) {
    ref.read(selectedShapeTypeProvider.notifier).select(section.shapeType);
    final mergedDims = Map<String, String>.from(state.dimensionsRaw)
      ..addAll(section.toCalculatorRawDimensions());
    state = state.copyWith(
      shapeType: section.shapeType,
      dimensionUnit: LengthUnit.mm,
      dimensionsRaw: mergedDims,
      calculationName: section.designation,
      selectedStandardSection: section,
      clearValidationError: true,
    );
  }

  void clearStandardSection() {
    state = state.copyWith(clearStandardSection: true);
  }

  void updateLength(String value) {
    state = state.copyWith(
      lengthRaw: value,
      clearValidationError: true,
    );
  }

  void setQuantity(int quantity) {
    final safeQty = quantity < 1 ? 1 : quantity;
    state = state.copyWith(
      quantity: safeQty,
      clearValidationError: true,
    );
  }

  void updatePricePerKg(String value) {
    state = state.copyWith(
      pricePerKgRaw: value,
      clearValidationError: true,
    );
  }

  void setTaxPercent(double taxPercent) {
    state = state.copyWith(
      taxPercent: taxPercent,
      clearValidationError: true,
    );
  }

  void updateCalculationName(String name) {
    state = state.copyWith(calculationName: name);
  }

  void clearInputs() {
    state = CalculatorState(shapeType: state.shapeType).copyWith(
      dimensionsRaw: const {},
      lengthRaw: '',
      quantity: 1,
      pricePerKgRaw: '',
      calculationName: '',
      clearValidationError: true,
      clearResult: true,
    );
  }

  ({
    String? error,
    WeightCalculationResult? weight,
    PriceBreakdown? price,
    Map<String, double> dimensionsMm,
    double? lengthMeters,
  }) _evaluate(MetalMaterialModel material) {
    final usesThickness =
        ShapeCalculationSpec.usesThicknessInsteadOfLength(state.shapeType);
    double lengthMeters = 1.0;
    if (!usesThickness) {
      final lenInput = double.tryParse(state.lengthRaw.trim());
      if (lenInput == null || !lenInput.isFinite) {
        return (
          error: 'Length must be a valid number',
          weight: null,
          price: null,
          dimensionsMm: const {},
          lengthMeters: null,
        );
      }
      lengthMeters = UnitConverter.lengthToMeters(lenInput, state.lengthUnit);
    }
    final commonError = DimensionValidators.validateCommonInputs(
      lengthMeters: lengthMeters,
      densityKgPerM3: material.densityKgPerM3,
      quantity: state.quantity,
    );
    if (commonError != null) {
      return (
        error: commonError,
        weight: null,
        price: null,
        dimensionsMm: const {},
        lengthMeters: null,
      );
    }

    double? ratePerKg;
    if (state.pricePerKgRaw.trim().isNotEmpty) {
      final rateErr = DimensionValidators.nonNegativeNumber(
        state.pricePerKgRaw,
        label: 'Price per kg',
      );
      if (rateErr != null) {
        return (
          error: rateErr,
          weight: null,
          price: null,
          dimensionsMm: const {},
          lengthMeters: null,
        );
      }
      ratePerKg = double.parse(state.pricePerKgRaw.trim());
    }

    final shapeEval = ShapeCalculationSpec.validateAndCalculate(
      shapeType: state.shapeType,
      dimensionsRaw: state.dimensionsRaw,
      dimensionUnit: state.dimensionUnit,
      lengthMeters: lengthMeters,
      densityKgPerM3: material.densityKgPerM3,
      quantity: state.quantity,
    );

    if (shapeEval.error != null || shapeEval.weight == null) {
      return (
        error: shapeEval.error ?? 'Invalid dimensions',
        weight: null,
        price: null,
        dimensionsMm: const {},
        lengthMeters: null,
      );
    }

    // Use published IS 808 cross-sectional area when a Standard Section is active
    // so rolled root fillets and tapered flanges are accounted for accurately.
    final activeSection = state.selectedStandardSection;
    final resolvedWeight = (activeSection != null &&
            activeSection.shapeType == state.shapeType)
        ? WeightCalculator.fromCrossSectionArea(
            areaMm2: activeSection.areaMm2,
            lengthMeters: lengthMeters,
            densityKgPerM3: material.densityKgPerM3,
            quantity: state.quantity,
          )
        : shapeEval.weight!;

    final priceBreakdown = ratePerKg != null
        ? PricingEngine.calculate(
            totalWeightKg: resolvedWeight.totalWeightKg,
            ratePerKg: ratePerKg,
            taxPercent: state.taxPercent,
          )
        : null;

    return (
      error: null,
      weight: resolvedWeight,
      price: priceBreakdown,
      dimensionsMm: shapeEval.dimensionsMm,
      lengthMeters: resolvedWeight.lengthMeters,
    );
  }

  /// Non-mutating live preview calculation for the preview strip on the input screen.
  ({WeightCalculationResult? weight, PriceBreakdown? price, String? error})
      computeLivePreview(MetalMaterialModel material) {
    final eval = _evaluate(material);
    return (weight: eval.weight, price: eval.price, error: eval.error);
  }

  /// Validates all inputs and commits a calculation result into [state].
  /// Returns `true` when calculation succeeded.
  bool calculate(MetalMaterialModel material) {
    final eval = _evaluate(material);
    if (eval.error != null || eval.weight == null) {
      state = state.copyWith(
        validationError: eval.error ?? 'Invalid inputs',
        clearResult: true,
      );
      return false;
    }

    state = state.copyWith(
      clearValidationError: true,
      weightResult: eval.weight,
      priceResult: eval.price,
      calculatedDimensionsMm: eval.dimensionsMm,
      calculatedLengthMeters: eval.lengthMeters,
      calculatedMaterial: material,
      calculatedShapeType: state.shapeType,
      calculatedStandardSection: state.selectedStandardSection,
    );
    return true;
  }
}

final calculatorProvider =
    NotifierProvider<CalculatorNotifier, CalculatorState>(
  CalculatorNotifier.new,
);
