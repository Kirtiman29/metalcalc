import 'package:drift/drift.dart';

/// SQLite table storing saved metal weight and pricing calculations.
///
/// Dimensions are stored as JSON ([dimensionsJson]) so new shapes can be
/// added without requiring database schema migrations.
class CalculationsTable extends Table {
  @override
  String get tableName => 'calculations';

  TextColumn get id => text()();
  TextColumn get title => text()();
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
  RealColumn get totalPrice => real().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
