import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/calculations_table.dart';

part 'calculation_dao.g.dart';

@DriftAccessor(tables: [CalculationsTable])
class CalculationDao extends DatabaseAccessor<AppDatabase>
    with _$CalculationDaoMixin {
  CalculationDao(super.db);

  Stream<List<CalculationsTableData>> watchAllCalculations() {
    return (select(calculationsTable)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<List<CalculationsTableData>> getAllCalculations() {
    return (select(calculationsTable)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Future<CalculationsTableData?> getCalculationById(String id) {
    return (select(calculationsTable)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertCalculation(CalculationsTableCompanion entry) {
    return into(calculationsTable).insertOnConflictUpdate(entry);
  }

  Future<int> deleteCalculation(String id) {
    return (delete(calculationsTable)..where((t) => t.id.equals(id))).go();
  }

  Future<int> clearAllCalculations() {
    return delete(calculationsTable).go();
  }
}
