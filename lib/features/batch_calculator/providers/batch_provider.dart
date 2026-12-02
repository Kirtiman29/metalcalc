import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../data/database/database_provider.dart';
import '../../../data/models/calculation_batch_model.dart';
import '../../../data/models/saved_calculation_model.dart';
import '../../../data/repositories/batch_repository.dart';

final batchRepositoryProvider = Provider<BatchRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DriftBatchRepository(db.batchDao);
});

final batchesListProvider = StreamProvider<List<CalculationBatchModel>>((ref) {
  return ref.watch(batchRepositoryProvider).watchAllBatches();
});

final batchItemsStreamProvider =
    StreamProvider.family<List<BatchItemModel>, String>((ref, batchId) {
  return ref.watch(batchRepositoryProvider).watchItemsForBatch(batchId);
});

final batchByIdProvider =
    Provider.family<AsyncValue<CalculationBatchModel?>, String>((ref, batchId) {
  return ref.watch(batchesListProvider).whenData(
        (list) => list.cast<CalculationBatchModel?>().firstWhere(
              (b) => b?.id == batchId,
              orElse: () => null,
            ),
      );
});

class BatchController {
  BatchController(this._repo);

  final BatchRepository _repo;
  static const Uuid _uuid = Uuid();

  Future<CalculationBatchModel> createBatch({
    required String batchName,
    String customerName = '',
    String notes = '',
  }) async {
    final now = DateTime.now();
    final batch = CalculationBatchModel(
      id: _uuid.v4(),
      batchName: batchName.trim(),
      customerName: customerName.trim(),
      notes: notes.trim(),
      totalWeightKg: 0.0,
      totalCost: null,
      createdAt: now,
      updatedAt: now,
    );
    await _repo.saveBatch(batch);
    return batch;
  }

  Future<void> updateBatchMetadata(
    CalculationBatchModel existing, {
    String? batchName,
    String? customerName,
    String? notes,
  }) {
    return _repo.saveBatch(
      CalculationBatchModel(
        id: existing.id,
        batchName: (batchName ?? existing.batchName).trim(),
        customerName: (customerName ?? existing.customerName).trim(),
        notes: (notes ?? existing.notes).trim(),
        totalWeightKg: existing.totalWeightKg,
        totalCost: existing.totalCost,
        createdAt: existing.createdAt,
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> upsertItem(BatchItemModel item) => _repo.upsertBatchItem(item);

  Future<void> addFromSavedCalculation({
    required String batchId,
    required SavedCalculationModel calc,
    required int sortOrder,
  }) {
    final item = BatchItemModel(
      id: _uuid.v4(),
      batchId: batchId,
      calculationId: calc.id,
      itemTitle: calc.title,
      shapeType: calc.shapeType,
      materialId: calc.materialId,
      materialName: calc.materialName,
      densityKgPerM3: calc.densityKgPerM3,
      dimensionsMm: calc.dimensionsMm,
      lengthMeters: calc.lengthMeters,
      quantity: calc.quantity,
      crossSectionAreaMm2: calc.crossSectionAreaMm2,
      unitWeightKgPerM: calc.unitWeightKgPerM,
      pieceWeightKg: calc.pieceWeightKg,
      totalWeightKg: calc.totalWeightKg,
      totalPrice: calc.totalPrice,
      sortOrder: sortOrder,
      createdAt: DateTime.now(),
    );
    return _repo.upsertBatchItem(item);
  }

  Future<void> duplicateItem(BatchItemModel source, {required int sortOrder}) {
    return _repo.upsertBatchItem(
      source.copyWith(
        id: _uuid.v4(),
        itemTitle: '${source.itemTitle} (Copy)',
        sortOrder: sortOrder,
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> removeItem({required String itemId, required String batchId}) =>
      _repo.deleteBatchItem(itemId, batchId: batchId);

  Future<void> deleteBatch(String batchId) => _repo.deleteBatch(batchId);
}

final batchControllerProvider = Provider<BatchController>((ref) {
  return BatchController(ref.watch(batchRepositoryProvider));
});
