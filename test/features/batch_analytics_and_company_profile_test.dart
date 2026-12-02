import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metalcalc/app.dart';
import 'package:metalcalc/data/database/app_database.dart';
import 'package:metalcalc/data/models/calculation_batch_model.dart';
import 'package:metalcalc/data/models/metal_shape_model.dart';
import 'package:metalcalc/data/models/saved_calculation_model.dart';
import 'package:metalcalc/data/repositories/batch_repository.dart';
import 'package:metalcalc/features/reports/models/reports_analytics.dart';
import 'package:metalcalc/features/reports/services/pdf_report_generator.dart';
import 'package:metalcalc/features/settings/providers/preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('DriftBatchRepository manages batches, mixed items, and breakdowns',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    final repo = DriftBatchRepository(db.batchDao);

    final now = DateTime(2026, 12, 1, 15, 0);
    await repo.saveBatch(
      CalculationBatchModel(
        id: 'batch-1',
        batchName: 'Shed Frame Lot #1',
        customerName: 'Apex Steel',
        totalWeightKg: 0.0,
        createdAt: now,
        updatedAt: now,
      ),
    );

    await repo.upsertBatchItem(
      BatchItemModel(
        id: 'item-1',
        batchId: 'batch-1',
        itemTitle: 'Round Bar 25mm',
        shapeType: MetalShapeType.roundBar,
        materialId: 'mild-steel-a36',
        materialName: 'Mild Steel (IS 2062 / A36)',
        densityKgPerM3: 7850,
        dimensionsMm: const {'diameterMm': 25},
        lengthMeters: 6,
        quantity: 10,
        crossSectionAreaMm2: 490.87,
        unitWeightKgPerM: 3.85,
        pieceWeightKg: 23.12,
        totalWeightKg: 231.2,
        totalPrice: 18500.0,
        createdAt: now,
      ),
    );

    await repo.upsertBatchItem(
      BatchItemModel(
        id: 'item-2',
        batchId: 'batch-1',
        itemTitle: 'SS Square Tube 50x3',
        shapeType: MetalShapeType.squareTube,
        materialId: 'ss-304',
        materialName: 'Stainless Steel 304',
        densityKgPerM3: 7930,
        dimensionsMm: const {'widthMm': 50, 'wallThicknessMm': 3},
        lengthMeters: 6,
        quantity: 20,
        crossSectionAreaMm2: 564,
        unitWeightKgPerM: 4.47,
        pieceWeightKg: 26.83,
        totalWeightKg: 536.7,
        totalPrice: 95000.0,
        createdAt: now,
      ),
    );

    final fetchedBatch = await repo.getBatchById('batch-1');
    final items = await repo.getItemsForBatch('batch-1');
    expect(fetchedBatch, isNotNull);
    expect(items.length, 2);
    expect(fetchedBatch!.totalWeightKg, closeTo(767.9, 0.01));
    expect(fetchedBatch.totalCost, closeTo(113500.0, 0.01));

    final summary = CalculationBatchModel.summarizeByMaterial(items);
    expect(summary.length, 2);
    expect(summary.first.materialName, 'Stainless Steel 304');
    expect(summary.first.totalWeightKg, closeTo(536.7, 0.01));

    await repo.deleteBatchItem('item-1', batchId: 'batch-1');
    final afterDelete = await repo.getBatchById('batch-1');
    expect(afterDelete!.totalWeightKg, closeTo(536.7, 0.01));

    await repo.deleteBatch('batch-1');
    expect(await repo.getAllBatches(), isEmpty);
    await db.close();
  });

  test('ReportsAnalyticsSummary aggregates timeframes, materials, and shapes',
      () {
    final now = DateTime(2026, 12, 1, 15, 0);
    final records = [
      SavedCalculationModel(
        id: '1',
        title: 'Today Bar',
        shapeType: MetalShapeType.roundBar,
        materialId: 'mild-steel-a36',
        materialName: 'Mild Steel',
        densityKgPerM3: 7850,
        dimensionsMm: const {'diameterMm': 20},
        lengthMeters: 6,
        quantity: 4,
        crossSectionAreaMm2: 314.16,
        unitWeightKgPerM: 2.47,
        pieceWeightKg: 14.8,
        totalWeightKg: 59.2,
        totalPrice: 4000,
        createdAt: DateTime(2026, 12, 1, 10, 0),
      ),
      SavedCalculationModel(
        id: '2',
        title: 'Last Week Pipe',
        shapeType: MetalShapeType.roundPipe,
        materialId: 'ss-304',
        materialName: 'SS 304',
        densityKgPerM3: 7930,
        dimensionsMm: const {'outerDiameterMm': 50, 'wallThicknessMm': 3},
        lengthMeters: 6,
        quantity: 6,
        crossSectionAreaMm2: 442.96,
        unitWeightKgPerM: 3.51,
        pieceWeightKg: 21.08,
        totalWeightKg: 126.48,
        totalPrice: 22000,
        createdAt: DateTime(2026, 11, 27, 9, 0),
      ),
      SavedCalculationModel(
        id: '3',
        title: 'Older Plate',
        shapeType: MetalShapeType.metalPlate,
        materialId: 'al-6061',
        materialName: 'Al 6061',
        densityKgPerM3: 2700,
        dimensionsMm: const {'widthMm': 500, 'thicknessMm': 5},
        lengthMeters: 2,
        quantity: 2,
        crossSectionAreaMm2: 2500,
        unitWeightKgPerM: 6.75,
        pieceWeightKg: 13.5,
        totalWeightKg: 27.0,
        createdAt: DateTime(2026, 10, 15, 12, 0),
      ),
    ];

    final daily = ReportsAnalyticsSummary.compute(
      records,
      AnalyticsTimeframe.daily,
      now: now,
    );
    expect(daily.totalCalculations, 1);
    expect(daily.totalQuantity, 4);
    expect(daily.totalWeightKg, closeTo(59.2, 0.01));

    final weekly = ReportsAnalyticsSummary.compute(
      records,
      AnalyticsTimeframe.weekly,
      now: now,
    );
    expect(weekly.totalCalculations, 2);
    expect(weekly.totalEstimatedCost, closeTo(26000, 0.01));

    final all = ReportsAnalyticsSummary.compute(
      records,
      AnalyticsTimeframe.allTime,
      shapeNames: const {
        MetalShapeType.roundBar: 'Round Bar',
        MetalShapeType.roundPipe: 'Round Pipe',
        MetalShapeType.metalPlate: 'Metal Plate',
      },
      now: now,
    );
    expect(all.totalCalculations, 3);
    expect(all.materialBreakdown.length, 3);
    expect(all.shapeBreakdown.first.label, 'Round Pipe');
  });

  test('PdfReportGenerator supports Company Profile and Report Config toggles',
      () async {
    final bytes = await PdfReportGenerator.generatePdfBytes(
      items: const [
        ReportLineItem(
          id: 'b-1',
          title: 'Truss Column Pipe',
          shapeName: 'Round Pipe',
          standardRef: 'IS 1161',
          dimensionsSummary: 'OD 60.3 x T 3.6 mm',
          materialName: 'Mild Steel',
          densityKgPerM3: 7850,
          lengthMeters: 6,
          quantity: 8,
          crossSectionAreaMm2: 641.2,
          unitWeightKgPerM: 5.03,
          pieceWeightKg: 30.2,
          totalWeightKg: 241.6,
          totalPrice: 21500.0,
        ),
      ],
      metadata: PdfReportMetadata(
        reportRef: '#MC-2026-99',
        title: 'Batch Quotation #99',
        generatedAt: DateTime(2026, 12, 1, 15, 0),
        companyProfile: const PdfCompanyProfile(
          companyName: 'Kashi Steel Works',
          gstin: '09AABCU9603R1ZM',
          phone: '+91 9811112222',
          address: 'Varanasi Industrial Estate',
        ),
        config: const PdfReportConfig(
          includeCompanyDetails: true,
          includeFormula: true,
          includeDimensions: true,
          includeMaterialDetails: true,
          includeGst: false,
          includeNotes: true,
          layout: ReportPdfLayout.quotation,
        ),
      ),
    );

    expect(bytes.length, greaterThan(500));
    expect(ascii.decode(bytes.take(5).toList()), '%PDF-');
  });

  testWidgets('Batch Calculator, Company Profile, Report Config & Analytics flow',
      (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const MetalCalcApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Navigate to Batch Calculator from Home
    await tester.tap(find.byKey(const ValueKey('btn-home-batch-calc')));
    await tester.pumpAndSettle();
    expect(find.text('Batch Calculator'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('btn-new-batch')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('input-batch-name')),
      'Shed Lot A',
    );
    await tester.tap(find.byKey(const ValueKey('btn-confirm-create-batch')));
    await tester.pumpAndSettle();

    expect(find.text('Shed Lot A'), findsOneWidget);

    // Add an item to batch
    await tester.tap(find.byKey(const ValueKey('btn-add-batch-item')));
    await tester.pumpAndSettle();
    final saveBatchItemBtn = find.byKey(const ValueKey('btn-save-batch-item'));
    await tester.ensureVisible(saveBatchItemBtn);
    await tester.pumpAndSettle();
    await tester.tap(saveBatchItemBtn);
    await tester.pumpAndSettle();

    expect(find.text('BATCH LINE ITEMS (1)'), findsOneWidget);
    expect(find.byKey(const ValueKey('batch-total-weight')), findsOneWidget);

    // Export Batch PDF -> verify Preview displays batch item
    await tester.tap(find.byKey(const ValueKey('btn-export-batch-pdf')));
    await tester.pumpAndSettle();
    expect(find.text('Pdf Report Preview'), findsOneWidget);
    expect(find.text('Shed Lot A'), findsOneWidget);

    // Open Report Config directly from Preview AppBar
    await tester.tap(find.byKey(const ValueKey('btn-preview-report-config')));
    await tester.pumpAndSettle();
    expect(find.text('Report Configuration'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('switch-include-formula')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit Company'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('input-company-name')),
      'Banaras Alloys Ltd',
    );
    final saveCompanyBtn = find.byKey(const ValueKey('btn-save-company-profile'));
    await tester.ensureVisible(saveCompanyBtn);
    await tester.pumpAndSettle();
    await tester.tap(saveCompanyBtn);
    await tester.pumpAndSettle();

    // Go back twice to Preview -> Company letterhead appears!
    Navigator.of(tester.element(find.text('Company Profile'))).pop();
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.text('Report Configuration'))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Banaras Alloys Ltd'), findsOneWidget);
  });
}
