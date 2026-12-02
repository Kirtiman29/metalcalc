import 'package:drift/drift.dart';

/// SQLite table storing named multi-item calculation batches.
class CalculationBatchesTable extends Table {
  @override
  String get tableName => 'calculation_batches';

  TextColumn get id => text()();
  TextColumn get batchName => text()();
  TextColumn get customerName => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  RealColumn get totalWeight => real().withDefault(const Constant(0.0))();
  RealColumn get totalCost => real().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// SQLite table storing individual profile/material line items inside a batch.
class BatchItemsTable extends Table {
  @override
  String get tableName => 'batch_items';

  TextColumn get id => text()();
  TextColumn get batchId => text()();
  TextColumn get calculationId => text().nullable()();
  TextColumn get itemTitle => text()();
  TextColumn get shapeType => text()();
  TextColumn get materialId => text()();
  TextColumn get materialName => text()();
  RealColumn get density => real()();
  TextColumn get dimensionsJson => text()();
  RealColumn get length => real()();
  IntColumn get quantity => integer()();
  RealColumn get crossSectionArea => real()();
  RealColumn get unitWeight => real()();
  RealColumn get pieceWeight => real()();
  RealColumn get totalWeight => real()();
  RealColumn get ratePerKg => real().nullable()();
  RealColumn get gstPercent => real().nullable()();
  RealColumn get totalPrice => real().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
