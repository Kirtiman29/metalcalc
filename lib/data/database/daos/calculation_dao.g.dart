// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calculation_dao.dart';

// ignore_for_file: type=lint
mixin _$CalculationDaoMixin on DatabaseAccessor<AppDatabase> {
  $CalculationsTableTable get calculationsTable =>
      attachedDatabase.calculationsTable;
  CalculationDaoManager get managers => CalculationDaoManager(this);
}

class CalculationDaoManager {
  final _$CalculationDaoMixin _db;
  CalculationDaoManager(this._db);
  $$CalculationsTableTableTableManager get calculationsTable =>
      $$CalculationsTableTableTableManager(
        _db.attachedDatabase,
        _db.calculationsTable,
      );
}
