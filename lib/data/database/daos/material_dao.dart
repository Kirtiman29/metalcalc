import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/materials_table.dart';

part 'material_dao.g.dart';

@DriftAccessor(tables: [MaterialsTable])
class MaterialDao extends DatabaseAccessor<AppDatabase>
    with _$MaterialDaoMixin {
  MaterialDao(super.db);

  Stream<List<MaterialsTableData>> watchAllMaterials() {
    return (select(materialsTable)
          ..orderBy([
            (t) => OrderingTerm.desc(t.isFavorite),
            (t) => OrderingTerm.asc(t.name),
          ]))
        .watch();
  }

  Future<List<MaterialsTableData>> getAllMaterials() {
    return (select(materialsTable)
          ..orderBy([
            (t) => OrderingTerm.desc(t.isFavorite),
            (t) => OrderingTerm.asc(t.name),
          ]))
        .get();
  }

  Future<void> upsertMaterial(MaterialsTableCompanion entry) {
    return into(materialsTable).insertOnConflictUpdate(entry);
  }

  Future<int> deleteCustomMaterial(String id) {
    return (delete(materialsTable)
          ..where((t) => t.id.equals(id) & t.isCustom.equals(true)))
        .go();
  }
}
