import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metalcalc/app.dart';
import 'package:metalcalc/data/models/metal_shape_model.dart';
import 'package:metalcalc/data/models/saved_calculation_model.dart';
import 'package:metalcalc/data/models/standard_section_model.dart';
import 'package:metalcalc/data/repositories/standard_section_repository.dart';
import 'package:metalcalc/features/calculator/calculator_screen.dart';
import 'package:metalcalc/features/history/providers/history_filter_provider.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('HistoryFilterState matches shape, material, weight, date, and valuation',
      () {
    final now = DateTime(2026, 12, 1, 14, 0);
    final recentPipe = SavedCalculationModel(
      id: 'h-1',
      title: 'Pipe Schedule 40',
      shapeType: MetalShapeType.roundPipe,
      materialId: 'ss-304',
      materialName: 'Stainless Steel 304',
      densityKgPerM3: 7930,
      dimensionsMm: {'outerDiameterMm': 60.3, 'wallThicknessMm': 3.5},
      lengthMeters: 6,
      quantity: 2,
      crossSectionAreaMm2: 624.5,
      unitWeightKgPerM: 4.95,
      pieceWeightKg: 29.7,
      totalWeightKg: 59.4,
      totalPrice: 14500,
      createdAt: DateTime(2026, 12, 1, 10, 0),
    );
    final oldBar = SavedCalculationModel(
      id: 'h-2',
      title: 'Old Mild Bar',
      shapeType: MetalShapeType.roundBar,
      materialId: 'mild-steel-a36',
      materialName: 'Mild Steel (IS 2062 / A36)',
      densityKgPerM3: 7850,
      dimensionsMm: {'diameterMm': 20},
      lengthMeters: 6,
      quantity: 1,
      crossSectionAreaMm2: 314.16,
      unitWeightKgPerM: 2.47,
      pieceWeightKg: 14.8,
      totalWeightKg: 14.8,
      createdAt: DateTime(2026, 10, 15, 9, 0),
    );

    const filter = HistoryFilterState(
      datePreset: HistoryDatePreset.today,
      selectedShapeTypes: {MetalShapeType.roundPipe},
      minWeightKg: 50,
      onlyWithValuation: true,
    );

    expect(filter.activeCount, 4);
    expect(filter.matches(recentPipe, referenceNow: now), isTrue);
    expect(filter.matches(oldBar, referenceNow: now), isFalse);
  });

  test('StandardSectionRepository provides RHS, SHS, CHS, and Standard Plates',
      () {
    const repo = DefaultStandardSectionRepository();

    final rhs = repo.getByFamily(StandardSectionFamily.rhs);
    final shs = repo.getByFamily(StandardSectionFamily.shs);
    final chs = repo.getByFamily(StandardSectionFamily.chs);
    final plates = repo.getByFamily(StandardSectionFamily.plate);

    expect(rhs.length, greaterThanOrEqualTo(4));
    expect(shs.length, greaterThanOrEqualTo(4));
    expect(chs.length, greaterThanOrEqualTo(5));
    expect(plates.length, greaterThanOrEqualTo(5));

    final sampleRhs = rhs.first;
    final dims = sampleRhs.toCalculatorRawDimensions();
    expect(dims['width'], '40.0');
    expect(dims['height'], '80.0');
    expect(dims['wallThickness'], '3.2');
  });

  testWidgets('History supports Duplicate and Advanced Filters UI',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MetalCalcApp()),
    );
    await tester.pumpAndSettle();

    // Calculate and save Round Pipe
    await tester.tap(find.text('Calculate'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('input-od')), '50');
    await tester.enterText(
      find.byKey(const ValueKey('input-wall-thickness')),
      '3',
    );
    await tester.enterText(find.byKey(const ValueKey('input-length')), '10');
    await tester.pumpAndSettle();

    final calcScrollable = find
        .descendant(
          of: find.byType(CalculatorScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final calcBtn = find.byKey(const ValueKey('btn-calculate'));
    await tester.scrollUntilVisible(
      calcBtn,
      250,
      scrollable: calcScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(calcBtn);
    await tester.pumpAndSettle();

    final saveBtn = find.byKey(const ValueKey('btn-save-calculation'));
    await tester.scrollUntilVisible(
      saveBtn,
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.text('View'));
    await tester.pumpAndSettle();

    // Open saved detail and duplicate record
    await tester.tap(find.text('34.77 kg').first);
    await tester.pumpAndSettle();

    final dupBtn = find.byKey(const ValueKey('btn-duplicate-history-item'));
    await tester.scrollUntilVisible(
      dupBtn,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(dupBtn);
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();

    // Both original and copy should appear (2 calculations)
    expect(find.text('34.77 kg'), findsNWidgets(2));

    // Open Advanced History Filters and filter by Square Tube (0 matches)
    await tester.tap(find.byKey(const ValueKey('btn-open-history-filters')));
    await tester.pumpAndSettle();
    expect(find.text('History Filters'), findsOneWidget);

    final sqTubeFilter =
        find.byKey(const ValueKey('filter-shape-squareTube'));
    await tester.scrollUntilVisible(
      sqTubeFilter,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(sqTubeFilter);
    await tester.pumpAndSettle();

    final applyBtn = find.byKey(const ValueKey('btn-apply-history-filters'));
    await tester.scrollUntilVisible(
      applyBtn,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(applyBtn);
    await tester.pumpAndSettle();
    await tester.tap(applyBtn);
    await tester.pumpAndSettle();

    expect(find.text('No calculations match your filter'), findsOneWidget);

    // Clear active filter banner
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('34.77 kg'), findsNWidgets(2));
  });
}
