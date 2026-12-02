// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'material_dao.dart';

// ignore_for_file: type=lint
mixin _$MaterialDaoMixin on DatabaseAccessor<AppDatabase> {
  $MaterialsTableTable get materialsTable => attachedDatabase.materialsTable;
  MaterialDaoManager get managers => MaterialDaoManager(this);
}

class MaterialDaoManager {
  final _$MaterialDaoMixin _db;
  MaterialDaoManager(this._db);
  $$MaterialsTableTableTableManager get materialsTable =>
      $$MaterialsTableTableTableManager(
        _db.attachedDatabase,
        _db.materialsTable,
      );
}
