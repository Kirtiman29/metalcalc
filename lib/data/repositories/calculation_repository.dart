import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/daos/calculation_dao.dart';
import '../models/saved_calculation_model.dart';

/// Contract for persisting and querying calculation history.
abstract interface class CalculationRepository {
  Stream<List<SavedCalculationModel>> watchAllCalculations();
  Future<List<SavedCalculationModel>> getAllCalculations();
  Future<SavedCalculationModel?> getCalculationById(String id);
  Future<void> saveCalculation(SavedCalculationModel model);
  Future<void> deleteCalculation(String id);
  Future<void> clearAll();
}

/// Drift-backed implementation of [CalculationRepository].
class DriftCalculationRepository implements CalculationRepository {
  DriftCalculationRepository(this._dao);

  final CalculationDao _dao;

  SavedCalculationModel _toModel(CalculationsTableData row) {
    return SavedCalculationModel(
      id: row.id,
      title: row.title,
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
      totalPrice: row.totalPrice,
      createdAt: row.createdAt,
    );
  }

  @override
  Stream<List<SavedCalculationModel>> watchAllCalculations() {
    return _dao.watchAllCalculations().map(
          (rows) => rows.map(_toModel).toList(),
        );
  }

  @override
  Future<List<SavedCalculationModel>> getAllCalculations() async {
    final rows = await _dao.getAllCalculations();
    return rows.map(_toModel).toList();
  }

  @override
  Future<SavedCalculationModel?> getCalculationById(String id) async {
    final row = await _dao.getCalculationById(id);
    return row == null ? null : _toModel(row);
  }

  @override
  Future<void> saveCalculation(SavedCalculationModel model) {
    return _dao.insertCalculation(
      CalculationsTableCompanion.insert(
        id: model.id,
        title: model.title,
        shapeType: model.shapeType.name,
        materialId: model.materialId,
        materialName: model.materialName,
        density: model.densityKgPerM3,
        dimensionsJson: model.dimensionsJson,
        length: model.lengthMeters,
        quantity: model.quantity,
        crossSectionArea: model.crossSectionAreaMm2,
        unitWeight: model.unitWeightKgPerM,
        pieceWeight: model.pieceWeightKg,
        totalWeight: model.totalWeightKg,
        totalPrice: Value(model.totalPrice),
        createdAt: model.createdAt,
      ),
    );
  }

  @override
  Future<void> deleteCalculation(String id) => _dao.deleteCalculation(id);

  @override
  Future<void> clearAll() => _dao.clearAllCalculations();
}
