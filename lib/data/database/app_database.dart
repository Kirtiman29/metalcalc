import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../repositories/material_repository.dart';
import 'daos/batch_dao.dart';
import 'daos/calculation_dao.dart';
import 'daos/material_dao.dart';
import 'database_config.dart';
import 'tables/batches_table.dart';
import 'tables/calculations_table.dart';
import 'tables/materials_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    MaterialsTable,
    CalculationsTable,
    CalculationBatchesTable,
    BatchItemsTable,
  ],
  daos: [MaterialDao, CalculationDao, BatchDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(
          DatabaseConnection(
            executor ?? _openConnection(),
            closeStreamsSynchronously:
                Platform.environment.containsKey('FLUTTER_TEST'),
          ),
        );

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _seedDefaultMaterials();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await _seedDefaultMaterials();
          }
          if (from < 3) {
            await m.createTable(calculationBatchesTable);
            await m.createTable(batchItemsTable);
          }
        },
      );

  Future<void> _seedDefaultMaterials() async {
    await batch((batch) {
      batch.insertAll(
        materialsTable,
        DefaultMaterialRepository.seedMaterials.map(
          (m) => MaterialsTableCompanion.insert(
            id: m.id,
            name: m.name,
            gradeCode: Value(m.gradeCode),
            density: m.densityKgPerM3,
            category: m.category,
            defaultPricePerKg: Value(m.defaultPricePerKg),
            isCustom: Value(m.isCustom),
            isFavorite: Value(m.isFavorite),
          ),
        ),
        mode: InsertMode.insertOrIgnore,
      );
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    if (Platform.environment.containsKey('FLUTTER_TEST')) {
      return NativeDatabase.memory();
    }
    final file = await DatabaseConfig.resolveDatabaseFile();
    return NativeDatabase.createInBackground(file);
  });
}
