import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metalcalc/data/database/app_database.dart';
import 'package:metalcalc/data/models/metal_material_model.dart';
import 'package:metalcalc/data/models/metal_shape_model.dart';
import 'package:metalcalc/data/models/saved_calculation_model.dart';
import 'package:metalcalc/data/repositories/calculation_repository.dart';
import 'package:metalcalc/data/repositories/material_repository.dart';

void main() {
  late AppDatabase db;
  late DriftMaterialRepository materialRepo;
  late DriftCalculationRepository calcRepo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    materialRepo = DriftMaterialRepository(db.materialDao);
    calcRepo = DriftCalculationRepository(db.calculationDao);
  });

  tearDown(() async {
    await db.close();
  });

  test('seeds 20 default alloys on database creation and supports custom CRUD',
      () async {
    final materials = await materialRepo.getAllMaterials();
    expect(materials.length, 20);
    expect(materials.any((m) => m.id == 'ss-304' && m.densityKgPerM3 == 7930), isTrue);
    expect(materials.any((m) => m.id == 'mild-steel-a36' && m.densityKgPerM3 == 7850), isTrue);
    expect(materials.any((m) => m.id == 'titanium-gr5' && m.densityKgPerM3 == 4430), isTrue);

    await materialRepo.saveMaterial(
      const MetalMaterialModel(
        id: 'custom-test-1',
        name: 'Custom Inconel Test',
        gradeCode: 'IN718',
        category: 'Custom',
        densityKgPerM3: 8190,
        isCustom: true,
      ),
    );
    var updated = await materialRepo.getAllMaterials();
    expect(updated.length, 21);

    await materialRepo.deleteCustomMaterial('custom-test-1');
    updated = await materialRepo.getAllMaterials();
    expect(updated.length, 20);
  });

  test('saves, queries, and deletes calculations with JSON dimensions', () async {
    final model = SavedCalculationModel(
      id: 'calc-1',
      title: 'Test Round Pipe',
      shapeType: MetalShapeType.roundPipe,
      materialId: 'mild-steel-a36',
      materialName: 'Mild Steel (IS 2062 / A36)',
      densityKgPerM3: 7850,
      dimensionsMm: {'outerDiameterMm': 50, 'wallThicknessMm': 3},
      lengthMeters: 10,
      quantity: 1,
      crossSectionAreaMm2: 442.96,
      unitWeightKgPerM: 3.48,
      pieceWeightKg: 34.77,
      totalWeightKg: 34.77,
      totalPrice: 3500.0,
      createdAt: DateTime(2026, 12, 1, 12, 0),
    );

    await calcRepo.saveCalculation(model);

    final all = await calcRepo.getAllCalculations();
    expect(all.length, 1);
    expect(all.first.title, 'Test Round Pipe');
    expect(all.first.dimensionsMm['outerDiameterMm'], 50.0);
    expect(all.first.dimensionsMm['wallThicknessMm'], 3.0);
    expect(all.first.totalWeightKg, closeTo(34.77, 0.001));

    final fetched = await calcRepo.getCalculationById('calc-1');
    expect(fetched, isNotNull);
    expect(fetched!.totalPrice, 3500.0);

    await calcRepo.deleteCalculation('calc-1');
    expect(await calcRepo.getAllCalculations(), isEmpty);
  });
}
