// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'batch_dao.dart';

// ignore_for_file: type=lint
mixin _$BatchDaoMixin on DatabaseAccessor<AppDatabase> {
  $CalculationBatchesTableTable get calculationBatchesTable =>
      attachedDatabase.calculationBatchesTable;
  $BatchItemsTableTable get batchItemsTable => attachedDatabase.batchItemsTable;
  BatchDaoManager get managers => BatchDaoManager(this);
}

class BatchDaoManager {
  final _$BatchDaoMixin _db;
  BatchDaoManager(this._db);
  $$CalculationBatchesTableTableTableManager get calculationBatchesTable =>
      $$CalculationBatchesTableTableTableManager(
        _db.attachedDatabase,
        _db.calculationBatchesTable,
      );
  $$BatchItemsTableTableTableManager get batchItemsTable =>
      $$BatchItemsTableTableTableManager(
        _db.attachedDatabase,
        _db.batchItemsTable,
      );
}
