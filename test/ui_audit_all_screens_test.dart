import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metalcalc/app.dart';
import 'package:metalcalc/core/routing/app_router.dart';
import 'package:metalcalc/data/models/metal_shape_model.dart';
import 'package:metalcalc/data/models/saved_calculation_model.dart';
import 'package:metalcalc/features/batch_calculator/providers/batch_provider.dart';
import 'package:metalcalc/features/calculator/providers/calculator_provider.dart';
import 'package:metalcalc/features/history/providers/history_provider.dart';
import 'package:metalcalc/features/materials/providers/materials_provider.dart';
import 'package:metalcalc/features/reports/providers/reports_provider.dart';
import 'package:metalcalc/features/settings/providers/preferences_provider.dart';
import 'package:metalcalc/features/settings/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> runAuditPass(
    WidgetTester tester, {
    required String profileName,
    required Size surfaceSize,
    required double textScale,
    required ThemeMode themeMode,
    required FakeViewPadding viewPadding,
  }) async {
    tester.view.physicalSize = surfaceSize;
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewPadding = viewPadding;
    tester.view.padding = viewPadding;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetViewPadding();
      tester.view.resetPadding();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    SharedPreferences.setMockInitialValues({'onboarding_completed': true});
    final prefs = await SharedPreferences.getInstance();

    final failures = <String>[];
    final previousOnError = FlutterError.onError;
    final capturedRouteErrors = <String>[];
    FlutterError.onError = (details) {
      capturedRouteErrors.add(
        details.exceptionAsString().split('\n').first,
      );
      final lines = details.toString().split('\n').take(12).join(' | ');
      capturedRouteErrors.add('  [$lines]');
    };

    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MetalCalcApp(),
        ),
      );
      await tester.pumpAndSettle();

      final element = tester.element(find.byType(MaterialApp));
      final ref = ProviderScope.containerOf(element);

      ref.read(themeModeProvider.notifier).setThemeMode(themeMode);

      final sampleCalc = SavedCalculationModel(
        id: 'audit-calc-1',
        title: 'SS 304 Round Pipe Lot',
        shapeType: MetalShapeType.roundPipe,
        materialId: 'ss-304',
        materialName: 'Stainless Steel 304',
        densityKgPerM3: 7930,
        dimensionsMm: const {'outerDiameterMm': 60.3, 'wallThicknessMm': 3.5},
        lengthMeters: 6.0,
        quantity: 10,
        crossSectionAreaMm2: 624.55,
        unitWeightKgPerM: 4.95,
        pieceWeightKg: 29.72,
        totalWeightKg: 297.16,
        totalPrice: 68500.0,
        createdAt: DateTime(2026, 12, 1, 12, 0),
      );
      await ref.read(calculationRepositoryProvider).saveCalculation(sampleCalc);

      final materials =
          await ref.read(materialRepositoryProvider).getAllMaterials();
      final calcNotifier = ref.read(calculatorProvider.notifier);
      calcNotifier.updateDimension('od', '50');
      calcNotifier.updateDimension('wallThickness', '3');
      calcNotifier.updateLength('10');
      calcNotifier.calculate(materials.first);
      ref
          .read(reportDraftProvider.notifier)
          .loadFromSavedCalculation(sampleCalc);

      final sampleBatch = await ref.read(batchControllerProvider).createBatch(
            batchName: 'Audit Shed Lot #1',
            customerName: 'Metro Fabrication Pvt Ltd',
          );
      await ref.read(batchControllerProvider).addFromSavedCalculation(
            batchId: sampleBatch.id,
            calc: sampleCalc,
            sortOrder: 0,
          );
      await tester.pumpAndSettle();
      if (capturedRouteErrors.isNotEmpty) {
        failures.add('[$profileName] initial-boot -> ${capturedRouteErrors.join(' ')}');
      }
      tester.takeException();

      final router = ref.read(goRouterProvider);

      final routesToAudit = <String>[
        AppRoutes.home,
        AppRoutes.calculate,
        AppRoutes.history,
        AppRoutes.reports,
        AppRoutes.settings,
        AppRoutes.onboarding,
        AppRoutes.search,
        AppRoutes.categories,
        AppRoutes.shapes,
        AppRoutes.calculatorLength,
        AppRoutes.calculatorPrice,
        AppRoutes.calculatorQuantity,
        AppRoutes.unitConverter,
        AppRoutes.calculatorResult,
        AppRoutes.calculatorBreakdown,
        AppRoutes.materials,
        AppRoutes.materialSelector,
        AppRoutes.materialAdd,
        '/materials/ss-304',
        AppRoutes.standardSections,
        AppRoutes.batchCalculator,
        AppRoutes.batchDetailPath(sampleBatch.id),
        AppRoutes.historyFilters,
        '/history/${sampleCalc.id}',
        AppRoutes.reportPreview,
        AppRoutes.companyProfile,
        AppRoutes.reportConfig,
        AppRoutes.settingsUnits,
        AppRoutes.settingsAppearance,
        AppRoutes.settingsData,
        AppRoutes.help,
      ];

      for (final route in routesToAudit) {
        capturedRouteErrors.clear();
        router.go(route);
        await tester.pumpAndSettle();

        final exceptionAfterNav = tester.takeException();
        if (exceptionAfterNav != null || capturedRouteErrors.isNotEmpty) {
          failures.add(
            '[$profileName] $route (build) -> ${capturedRouteErrors.isNotEmpty ? capturedRouteErrors.join(' ') : exceptionAfterNav}',
          );
        }

        // Scroll down multiple steps on any primary scrollable to catch bottom card overflows
        final scrollables = find.byType(Scrollable);
        if (scrollables.evaluate().isNotEmpty) {
          for (var step = 0; step < 3; step++) {
            capturedRouteErrors.clear();
            try {
              await tester.drag(scrollables.first, const Offset(0, -400));
              await tester.pumpAndSettle();
            } catch (_) {
              // Ignore non-draggable or end-of-scroll lists
            }
            final exceptionAfterScroll = tester.takeException();
            if (exceptionAfterScroll != null ||
                capturedRouteErrors.isNotEmpty) {
              failures.add(
                '[$profileName] $route (scroll#$step) -> ${capturedRouteErrors.isNotEmpty ? capturedRouteErrors.join(' ') : exceptionAfterScroll}',
              );
            }
          }
        }
      }
    } finally {
      FlutterError.onError = previousOnError;
    }

    expect(failures, isEmpty, reason: failures.join('\n\n'));
  }

  testWidgets('UI audit: Small Phone (320x568) Light Mode across all 31 routes',
      (tester) async {
    await runAuditPass(
      tester,
      profileName: 'SmallPhone-320x568-Light',
      surfaceSize: const Size(320, 568),
      textScale: 1.0,
      themeMode: ThemeMode.light,
      viewPadding: const FakeViewPadding(top: 24),
    );
  });

  testWidgets(
      'UI audit: iOS SafeArea (390x844 + 1.2x text) Dark Mode across all 31 routes',
      (tester) async {
    await runAuditPass(
      tester,
      profileName: 'iOS-390x844-1.2x-Dark',
      surfaceSize: const Size(390, 844),
      textScale: 1.2,
      themeMode: ThemeMode.dark,
      viewPadding: const FakeViewPadding(top: 59, bottom: 34),
    );
  });

  testWidgets(
      'UI audit: Landscape Phone & iOS Notch Insets (667x375) across all 31 routes',
      (tester) async {
    await runAuditPass(
      tester,
      profileName: 'Landscape-667x375-SafeArea',
      surfaceSize: const Size(667, 375),
      textScale: 1.0,
      themeMode: ThemeMode.light,
      viewPadding: const FakeViewPadding(left: 44, right: 44, bottom: 21),
    );
  });

  testWidgets(
      'UI audit: Standard Android (360x780 + 1.35x large text) across all 31 routes',
      (tester) async {
    await runAuditPass(
      tester,
      profileName: 'Android-360x780-1.35x-Light',
      surfaceSize: const Size(360, 780),
      textScale: 1.35,
      themeMode: ThemeMode.light,
      viewPadding: const FakeViewPadding(top: 32, bottom: 16),
    );
  });
}
