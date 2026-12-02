import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/daos/batch_dao.dart';
import '../models/calculation_batch_model.dart';
import '../models/saved_calculation_model.dart';

/// Persistence contract for multi-item calculation batches and their items.
abstract interface class BatchRepository {
  Stream<List<CalculationBatchModel>> watchAllBatches();
  Future<List<CalculationBatchModel>> getAllBatches();
  Future<CalculationBatchModel?> getBatchById(String id);
  Stream<List<BatchItemModel>> watchItemsForBatch(String batchId);
  Future<List<BatchItemModel>> getItemsForBatch(String batchId);
  Future<void> saveBatch(CalculationBatchModel batch);
  Future<void> upsertBatchItem(BatchItemModel item);
  Future<void> deleteBatchItem(String itemId, {required String batchId});
  Future<void> deleteBatch(String batchId);
}

/// Drift-backed implementation of [BatchRepository].
class DriftBatchRepository implements BatchRepository {
  DriftBatchRepository(this._dao);

  final BatchDao _dao;

  CalculationBatchModel _toBatchModel(CalculationBatchesTableData row) {
    return CalculationBatchModel(
      id: row.id,
      batchName: row.batchName,
      customerName: row.customerName,
      notes: row.notes,
      totalWeightKg: row.totalWeight,
      totalCost: row.totalCost,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  BatchItemModel _toItemModel(BatchItemsTableData row) {
    return BatchItemModel(
      id: row.id,
      batchId: row.batchId,
      calculationId: row.calculationId,
      itemTitle: row.itemTitle,
      shapeType: SavedCalculationModel.parseShapeType(row.shapeType),
      materialId: row.materialId,
      materialName: row.materialName,
      densityKgPerM3: row.density,
      dimensionsMm: SavedCalculationModel.decodeDimensions(row.dimensionsJson),
      lengthMeters: row.length,
      quantity: row.quantity,
      crossSectionAreaMm2: row.crossSectionArea,
      unitWeightKgPerM: row.unitWeight,
      pieceWeightKg: row.pieceWeight,
      totalWeightKg: row.totalWeight,
      ratePerKg: row.ratePerKg,
      gstPercent: row.gstPercent,
      totalPrice: row.totalPrice,
      sortOrder: row.sortOrder,
      createdAt: row.createdAt,
    );
  }

  @override
  Stream<List<CalculationBatchModel>> watchAllBatches() {
    return _dao.watchAllBatches().map(
          (rows) => rows.map(_toBatchModel).toList(),
        );
  }

  @override
  Future<List<CalculationBatchModel>> getAllBatches() async {
    final rows = await _dao.getAllBatches();
    return rows.map(_toBatchModel).toList();
  }

  @override
  Future<CalculationBatchModel?> getBatchById(String id) async {
    final row = await _dao.getBatchById(id);
    return row == null ? null : _toBatchModel(row);
  }

  @override
  Stream<List<BatchItemModel>> watchItemsForBatch(String batchId) {
    return _dao.watchItemsForBatch(batchId).map(
          (rows) => rows.map(_toItemModel).toList(),
        );
  }

  @override
  Future<List<BatchItemModel>> getItemsForBatch(String batchId) async {
    final rows = await _dao.getItemsForBatch(batchId);
    return rows.map(_toItemModel).toList();
  }

  @override
  Future<void> saveBatch(CalculationBatchModel batch) {
    return _dao.upsertBatch(
      CalculationBatchesTableCompanion.insert(
        id: batch.id,
        batchName: batch.batchName,
        customerName: Value(batch.customerName),
        notes: Value(batch.notes),
        totalWeight: Value(batch.totalWeightKg),
        totalCost: Value(batch.totalCost),
        createdAt: batch.createdAt,
        updatedAt: batch.updatedAt,
      ),
    );
  }

  Future<void> _recomputeBatchTotals(String batchId) async {
    final batch = await getBatchById(batchId);
    if (batch == null) return;
    final items = await getItemsForBatch(batchId);
    final totalWeight =
        items.fold<double>(0.0, (sum, item) => sum + item.totalWeightKg);
    final hasAnyPrice = items.any((item) => item.totalPrice != null);
    final totalCost = hasAnyPrice
        ? items.fold<double>(0.0, (sum, item) => sum + (item.totalPrice ?? 0.0))
        : null;

    await saveBatch(
      CalculationBatchModel(
        id: batch.id,
        batchName: batch.batchName,
        customerName: batch.customerName,
        notes: batch.notes,
        totalWeightKg: totalWeight,
        totalCost: totalCost,
        createdAt: batch.createdAt,
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> upsertBatchItem(BatchItemModel item) async {
    await _dao.upsertBatchItem(
      BatchItemsTableCompanion.insert(
        id: item.id,
        batchId: item.batchId,
        calculationId: Value(item.calculationId),
        itemTitle: item.itemTitle,
        shapeType: item.shapeType.name,
        materialId: item.materialId,
        materialName: item.materialName,
        density: item.densityKgPerM3,
        dimensionsJson: item.dimensionsJson,
        length: item.lengthMeters,
        quantity: item.quantity,
        crossSectionArea: item.crossSectionAreaMm2,
        unitWeight: item.unitWeightKgPerM,
        pieceWeight: item.pieceWeightKg,
        totalWeight: item.totalWeightKg,
        ratePerKg: Value(item.ratePerKg),
        gstPercent: Value(item.gstPercent),
        totalPrice: Value(item.totalPrice),
        sortOrder: Value(item.sortOrder),
        createdAt: item.createdAt,
      ),
    );
    await _recomputeBatchTotals(item.batchId);
  }

  @override
  Future<void> deleteBatchItem(String itemId, {required String batchId}) async {
    await _dao.deleteBatchItem(itemId);
    await _recomputeBatchTotals(batchId);
  }

  @override
  Future<void> deleteBatch(String batchId) => _dao.deleteBatchAndItems(batchId);
}
