import 'package:drift/drift.dart';

/// SQLite table storing standard and user-defined metal alloys.
class MaterialsTable extends Table {
  @override
  String get tableName => 'materials';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get gradeCode => text().withDefault(const Constant(''))();
  RealColumn get density => real()();
  TextColumn get category => text()();
  RealColumn get defaultPricePerKg =>
      real().withDefault(const Constant(0.0))();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
