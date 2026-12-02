import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metalcalc/app.dart';
import 'package:metalcalc/core/utils/formatters.dart';
import 'package:metalcalc/data/database/app_database.dart';
import 'package:metalcalc/data/models/metal_material_model.dart';
import 'package:metalcalc/data/models/metal_shape_model.dart';
import 'package:metalcalc/data/models/saved_calculation_model.dart';
import 'package:metalcalc/data/repositories/calculation_repository.dart';
import 'package:metalcalc/data/repositories/material_repository.dart';
import 'package:metalcalc/features/settings/services/data_backup_service.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  tearDown(() {
    AppFormatters.defaultDecimals = 2;
    AppFormatters.defaultCurrencySymbol = '₹';
  });

  test('DataBackupService exports and restores custom alloys and calculations',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    final materialRepo = DriftMaterialRepository(db.materialDao);
    final calcRepo = DriftCalculationRepository(db.calculationDao);

    const customAlloy = MetalMaterialModel(
      id: 'custom-backup-1',
      name: 'Backup Titanium Alloy',
      gradeCode: 'Ti-6Al-4V',
      category: 'Titanium Alloys',
      densityKgPerM3: 4430,
      isCustom: true,
    );
    final savedCalc = SavedCalculationModel(
      id: 'calc-backup-1',
      title: 'Backup Round Bar',
      shapeType: MetalShapeType.roundBar,
      materialId: 'mild-steel-a36',
      materialName: 'Mild Steel (IS 2062 / A36)',
      densityKgPerM3: 7850,
      dimensionsMm: {'diameterMm': 20},
      lengthMeters: 6.0,
      quantity: 2,
      crossSectionAreaMm2: 314.16,
      unitWeightKgPerM: 2.47,
      pieceWeightKg: 14.80,
      totalWeightKg: 29.60,
      createdAt: DateTime(2026, 12, 1, 10, 30),
    );

    final jsonStr = DataBackupService.encodeBackupJson(
      materials: [customAlloy],
      calculations: [savedCalc],
    );

    final result = await DataBackupService.importBackupJson(
      jsonStr,
      materialRepo: materialRepo,
      calcRepo: calcRepo,
    );

    expect(result.materialsRestored, 1);
    expect(result.calculationsRestored, 1);

    final allCalcs = await calcRepo.getAllCalculations();
    expect(allCalcs.any((c) => c.id == 'calc-backup-1'), isTrue);

    final allMats = await materialRepo.getAllMaterials();
    expect(allMats.any((m) => m.id == 'custom-backup-1'), isTrue);

    expect(
      () => DataBackupService.importBackupJson(
        '{"format":"wrong"}',
        materialRepo: materialRepo,
        calcRepo: calcRepo,
      ),
      throwsFormatException,
    );

    await db.close();
  });

  testWidgets('Settings Dashboard opens Units & Precision, Data, and Help',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MetalCalcApp()),
    );
    await tester.pumpAndSettle();

    // Open Settings tab
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('MetalCalc Core'), findsOneWidget);

    // Open Units & Precision
    await tester.tap(find.byKey(const ValueKey('tile-units-precision')));
    await tester.pumpAndSettle();

    expect(find.text('Units & Precision'), findsOneWidget);
    final prec3 = find.byKey(const ValueKey('precision-3'));
    await tester.scrollUntilVisible(
      prec3,
      200,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .last,
    );
    await tester.pumpAndSettle();
    await tester.tap(prec3);
    await tester.pumpAndSettle();
    expect(AppFormatters.defaultDecimals, 3);

    // Reset back to 2 decimals via appbar button
    await tester.tap(find.byKey(const ValueKey('btn-reset-units')));
    await tester.pumpAndSettle();
    expect(AppFormatters.defaultDecimals, 2);

    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Data Management
    final dataTile = find.byKey(const ValueKey('tile-data-management'));
    await tester.scrollUntilVisible(
      dataTile,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(dataTile);
    await tester.pumpAndSettle();

    expect(find.text('Data Management'), findsOneWidget);
    expect(find.text('Export JSON Backup'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Help & About
    final helpTile = find.byKey(const ValueKey('tile-help-about'));
    await tester.scrollUntilVisible(
      helpTile,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(helpTile);
    await tester.pumpAndSettle();

    expect(find.text('MetalCalc Precision'), findsOneWidget);

    final helpScrollable = find.byType(Scrollable).last;
    final formulasFinder = find.text('Governing Formulas & Math');
    await tester.scrollUntilVisible(
      formulasFinder,
      200,
      scrollable: helpScrollable,
    );
    expect(formulasFinder, findsOneWidget);

    final disclaimerFinder = find.text('Accuracy & Tolerance Disclaimer');
    await tester.scrollUntilVisible(
      disclaimerFinder,
      200,
      scrollable: helpScrollable,
    );
    expect(disclaimerFinder, findsOneWidget);
  });
}
