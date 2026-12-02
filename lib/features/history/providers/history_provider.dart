import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../data/database/database_provider.dart';
import '../../../data/models/saved_calculation_model.dart';
import '../../../data/repositories/calculation_repository.dart';
import '../../calculator/models/calculator_state.dart';
import '../../shapes/providers/shape_selection_provider.dart';

/// Provides the Drift-backed calculation repository.
final calculationRepositoryProvider = Provider<CalculationRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DriftCalculationRepository(db.calculationDao);
});

/// Streams all saved calculations sorted newest-first.
final calculationHistoryProvider =
    StreamProvider<List<SavedCalculationModel>>((ref) {
  return ref.watch(calculationRepositoryProvider).watchAllCalculations();
});

/// Fetches a single saved calculation by ID.
final calculationByIdProvider =
    FutureProvider.family<SavedCalculationModel?, String>((ref, id) {
  return ref.watch(calculationRepositoryProvider).getCalculationById(id);
});

/// Actions controller for saving and deleting calculations in SQLite.
class HistoryActionsController {
  HistoryActionsController(this._ref);

  final Ref _ref;
  static const Uuid _uuid = Uuid();

  Future<SavedCalculationModel> saveFromCalculatorState(
    CalculatorState state,
  ) async {
    final result = state.weightResult;
    final material = state.calculatedMaterial;
    final shapeType = state.calculatedShapeType ?? state.shapeType;

    if (result == null || material == null) {
      throw StateError('Cannot save an incomplete calculation');
    }

    final shape = _ref.read(shapeRepositoryProvider).getByType(shapeType);
    final customName = state.calculationName.trim();
    final title =
        customName.isNotEmpty ? customName : '${material.name} ${shape.name}';

    final model = SavedCalculationModel(
      id: _uuid.v4(),
      title: title,
      shapeType: shapeType,
      materialId: material.id,
      materialName: material.name,
      densityKgPerM3: result.densityKgPerM3,
      dimensionsMm: state.calculatedDimensionsMm,
      lengthMeters: result.lengthMeters,
      quantity: result.quantity,
      crossSectionAreaMm2: result.crossSectionAreaMm2,
      unitWeightKgPerM: result.unitWeightKgPerM,
      pieceWeightKg: result.pieceWeightKg,
      totalWeightKg: result.totalWeightKg,
      totalPrice: state.priceResult?.grandTotal,
      createdAt: DateTime.now(),
    );

    await _ref.read(calculationRepositoryProvider).saveCalculation(model);
    return model;
  }

  Future<SavedCalculationModel> duplicateCalculation(
    SavedCalculationModel source,
  ) async {
    final copy = SavedCalculationModel(
      id: _uuid.v4(),
      title: '${source.title} (Copy)',
      shapeType: source.shapeType,
      materialId: source.materialId,
      materialName: source.materialName,
      densityKgPerM3: source.densityKgPerM3,
      dimensionsMm: Map<String, double>.from(source.dimensionsMm),
      lengthMeters: source.lengthMeters,
      quantity: source.quantity,
      crossSectionAreaMm2: source.crossSectionAreaMm2,
      unitWeightKgPerM: source.unitWeightKgPerM,
      pieceWeightKg: source.pieceWeightKg,
      totalWeightKg: source.totalWeightKg,
      totalPrice: source.totalPrice,
      createdAt: DateTime.now(),
    );
    await _ref.read(calculationRepositoryProvider).saveCalculation(copy);
    return copy;
  }

  Future<SavedCalculationModel> renameCalculation(
    SavedCalculationModel source,
    String newTitle,
  ) async {
    final trimmed = newTitle.trim();
    final updated = SavedCalculationModel(
      id: source.id,
      title: trimmed.isEmpty ? source.title : trimmed,
      shapeType: source.shapeType,
      materialId: source.materialId,
      materialName: source.materialName,
      densityKgPerM3: source.densityKgPerM3,
      dimensionsMm: Map<String, double>.from(source.dimensionsMm),
      lengthMeters: source.lengthMeters,
      quantity: source.quantity,
      crossSectionAreaMm2: source.crossSectionAreaMm2,
      unitWeightKgPerM: source.unitWeightKgPerM,
      pieceWeightKg: source.pieceWeightKg,
      totalWeightKg: source.totalWeightKg,
      totalPrice: source.totalPrice,
      createdAt: source.createdAt,
    );
    await _ref.read(calculationRepositoryProvider).saveCalculation(updated);
    _ref.invalidate(calculationByIdProvider(source.id));
    return updated;
  }

  Future<void> deleteCalculation(String id) async {
    await _ref.read(calculationRepositoryProvider).deleteCalculation(id);
    _ref.invalidate(calculationByIdProvider(id));
  }
}

final historyActionsProvider = Provider<HistoryActionsController>((ref) {
  return HistoryActionsController(ref);
});
