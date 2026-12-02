import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:integration_test/integration_test.dart';
import 'package:metalcalc/app.dart';
import 'package:metalcalc/data/database/app_database.dart';
import 'package:metalcalc/data/database/database_provider.dart';
import 'package:metalcalc/features/calculator/calculator_screen.dart';
import 'package:metalcalc/features/materials/screens/custom_material_form_screen.dart';
import 'package:metalcalc/features/settings/providers/preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> unfocusAndSettle(WidgetTester tester) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
  }

  Future<void> launchCleanApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      PreferenceKeys.onboardingCompleted: true,
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: const MetalCalcApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> calculateAndProceed(WidgetTester tester) async {
    await unfocusAndSettle(tester);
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
  }

  testWidgets(
      'Journey 1: Home -> Shape Selection -> Round Bar -> Dimensions -> Material -> Result -> Save -> History',
      (tester) async {
    await launchCleanApp(tester);

    await tester.tap(find.text('Shape Library'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Bars'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Round Bar'));
    await tester.pumpAndSettle();

    expect(find.text('ROUND BAR'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('input-diameter')), '25');
    await tester.enterText(find.byKey(const ValueKey('input-length')), '6');
    await unfocusAndSettle(tester);

    // Pick Stainless Steel 304 from Alloy Selector
    final changeButtons = find.text('Change');
    await tester.ensureVisible(changeButtons.last);
    await tester.pumpAndSettle();
    await tester.tap(changeButtons.last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Stainless Steel 304');
    await unfocusAndSettle(tester);
    await tester.tap(find.text('Select Material').first);
    await tester.pumpAndSettle();

    await calculateAndProceed(tester);
    expect(find.text('CALCULATED TOTAL WEIGHT'), findsOneWidget);

    final saveBtn = find.byKey(const ValueKey('btn-save-calculation'));
    await tester.scrollUntilVisible(
      saveBtn,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();
    expect(find.text('Saved to History'), findsOneWidget);

    await tester.tap(find.text('View'));
    await tester.pumpAndSettle();
    expect(find.text('METROLOGY PORTFOLIO REGISTER'), findsOneWidget);
    expect(find.textContaining('Stainless Steel 304'), findsWidgets);
  });

  testWidgets(
      'Journey 2: Home -> Round Pipe -> Enter OD & Thickness -> Calculate -> Breakdown',
      (tester) async {
    await launchCleanApp(tester);

    await tester.tap(find.text('Calculate'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('input-od')), '50');
    await tester.enterText(
      find.byKey(const ValueKey('input-wall-thickness')),
      '3',
    );
    await tester.enterText(find.byKey(const ValueKey('input-length')), '10');
    await unfocusAndSettle(tester);

    await calculateAndProceed(tester);
    expect(find.text('34.77'), findsOneWidget);

    final breakdownBtn = find.byKey(const ValueKey('btn-view-breakdown'));
    await tester.scrollUntilVisible(
      breakdownBtn,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(breakdownBtn);
    await tester.pumpAndSettle();

    expect(find.text('Calculation Breakdown'), findsOneWidget);
    expect(find.text('GOVERNING FORMULAS'), findsOneWidget);
  });

  testWidgets(
      'Journey 3: Materials -> Add Custom Material -> Calculator -> Select Custom Material -> Calculate',
      (tester) async {
    await launchCleanApp(tester);

    await tester.ensureVisible(find.text('Materials'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Materials'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('btn-add-custom-material')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('custom-material-name')),
      'Kashi Titanium Alpha',
    );
    await tester.enterText(
      find.byKey(const ValueKey('custom-material-grade')),
      'Ti-Custom',
    );
    await unfocusAndSettle(tester);

    final formScrollable = find
        .descendant(
          of: find.byType(CustomMaterialFormScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final densityField = find.byKey(const ValueKey('custom-material-density'));
    await tester.scrollUntilVisible(
      densityField,
      200,
      scrollable: formScrollable,
    );
    await tester.ensureVisible(densityField);
    await tester.pumpAndSettle();
    await tester.enterText(densityField, '4500');
    await unfocusAndSettle(tester);

    final saveMatBtn = find.byKey(const ValueKey('btn-save-custom-material'));
    await tester.scrollUntilVisible(
      saveMatBtn,
      200,
      scrollable: formScrollable,
    );
    await tester.ensureVisible(saveMatBtn);
    await tester.pumpAndSettle();
    await tester.tap(saveMatBtn);
    await tester.pumpAndSettle();

    expect(find.text('Kashi Titanium Alpha'), findsOneWidget);

    // Return to Home -> open Calculate tab -> switch material to Kashi Titanium Alpha
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calculate'));
    await tester.pumpAndSettle();

    final changeButtons = find.text('Change');
    await tester.ensureVisible(changeButtons.last);
    await tester.pumpAndSettle();
    await tester.tap(changeButtons.last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).first,
      'Kashi Titanium Alpha',
    );
    await unfocusAndSettle(tester);
    await tester.tap(find.text('Select Material').first);
    await tester.pumpAndSettle();

    expect(find.textContaining('Kashi Titanium Alpha'), findsWidgets);

    await tester.enterText(find.byKey(const ValueKey('input-od')), '50');
    await tester.enterText(
      find.byKey(const ValueKey('input-wall-thickness')),
      '3',
    );
    await tester.enterText(find.byKey(const ValueKey('input-length')), '10');
    await unfocusAndSettle(tester);

    await calculateAndProceed(tester);
    expect(find.text('CALCULATED TOTAL WEIGHT'), findsOneWidget);
    expect(find.textContaining('Kashi Titanium Alpha'), findsWidgets);
  });

  testWidgets(
      'Journey 4: History -> Select Calculation -> View Details -> Export PDF',
      (tester) async {
    await launchCleanApp(tester);

    await tester.tap(find.text('Calculate'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('input-od')), '50');
    await tester.enterText(
      find.byKey(const ValueKey('input-wall-thickness')),
      '3',
    );
    await tester.enterText(find.byKey(const ValueKey('input-length')), '10');
    await unfocusAndSettle(tester);

    await calculateAndProceed(tester);

    final saveBtn = find.byKey(const ValueKey('btn-save-calculation'));
    await tester.scrollUntilVisible(
      saveBtn,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.text('View'));
    await tester.pumpAndSettle();

    // Open saved detail from History
    await tester.tap(find.text('34.77 kg').first);
    await tester.pumpAndSettle();

    final exportDetailPdfBtn = find.text('Export PDF Report');
    await tester.scrollUntilVisible(
      exportDetailPdfBtn,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(exportDetailPdfBtn);
    await tester.pumpAndSettle();

    expect(find.text('Pdf Report Preview'), findsOneWidget);
    expect(find.text('METALCALC METROLOGY REPORT'), findsOneWidget);
  });

  testWidgets(
      'Journey 5: Batch Calculator -> Add Multiple Items -> Calculate Total -> Generate Report',
      (tester) async {
    await launchCleanApp(tester);

    await tester.tap(find.byKey(const ValueKey('btn-home-batch-calc')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('btn-new-batch')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('input-batch-name')),
      'Metro Truss Batch',
    );
    await unfocusAndSettle(tester);
    await tester.tap(find.byKey(const ValueKey('btn-confirm-create-batch')));
    await tester.pumpAndSettle();

    // Add first batch line item
    await tester.tap(find.byKey(const ValueKey('btn-add-batch-item')));
    await tester.pumpAndSettle();
    final saveItem1 = find.byKey(const ValueKey('btn-save-batch-item'));
    await tester.ensureVisible(saveItem1);
    await tester.pumpAndSettle();
    await tester.tap(saveItem1);
    await tester.pumpAndSettle();

    // Add second batch line item
    await tester.tap(find.byKey(const ValueKey('btn-add-batch-item')));
    await tester.pumpAndSettle();
    final saveItem2 = find.byKey(const ValueKey('btn-save-batch-item'));
    await tester.ensureVisible(saveItem2);
    await tester.pumpAndSettle();
    await tester.tap(saveItem2);
    await tester.pumpAndSettle();

    expect(find.text('BATCH LINE ITEMS (2)'), findsOneWidget);
    expect(find.byKey(const ValueKey('batch-total-weight')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('btn-export-batch-pdf')));
    await tester.pumpAndSettle();

    expect(find.text('Pdf Report Preview'), findsOneWidget);
    expect(find.text('Metro Truss Batch'), findsOneWidget);
  });
}
