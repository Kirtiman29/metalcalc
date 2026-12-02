import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/batches_table.dart';

part 'batch_dao.g.dart';

@DriftAccessor(tables: [CalculationBatchesTable, BatchItemsTable])
class BatchDao extends DatabaseAccessor<AppDatabase> with _$BatchDaoMixin {
  BatchDao(super.db);

  Stream<List<CalculationBatchesTableData>> watchAllBatches() {
    return (select(calculationBatchesTable)
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Future<List<CalculationBatchesTableData>> getAllBatches() {
    return (select(calculationBatchesTable)
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
  }

  Future<CalculationBatchesTableData?> getBatchById(String id) {
    return (select(calculationBatchesTable)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Stream<List<BatchItemsTableData>> watchItemsForBatch(String batchId) {
    return (select(batchItemsTable)
          ..where((t) => t.batchId.equals(batchId))
          ..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .watch();
  }

  Future<List<BatchItemsTableData>> getItemsForBatch(String batchId) {
    return (select(batchItemsTable)
          ..where((t) => t.batchId.equals(batchId))
          ..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .get();
  }

  Future<void> upsertBatch(CalculationBatchesTableCompanion entry) {
    return into(calculationBatchesTable).insertOnConflictUpdate(entry);
  }

  Future<void> upsertBatchItem(BatchItemsTableCompanion entry) {
    return into(batchItemsTable).insertOnConflictUpdate(entry);
  }

  Future<int> deleteBatchItem(String itemId) {
    return (delete(batchItemsTable)..where((t) => t.id.equals(itemId))).go();
  }

  Future<void> deleteBatchAndItems(String batchId) {
    return transaction(() async {
      await (delete(batchItemsTable)..where((t) => t.batchId.equals(batchId)))
          .go();
      await (delete(calculationBatchesTable)..where((t) => t.id.equals(batchId)))
          .go();
    });
  }
}
