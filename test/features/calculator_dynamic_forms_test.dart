import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metalcalc/app.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
      'Dynamic forms switch by shape, block invalid inputs, and calculate weight',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MetalCalcApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Navigate to Calculate tab (defaults to Round Pipe)
    await tester.tap(find.text('Calculate'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('input-od')), findsOneWidget);
    expect(find.byKey(const ValueKey('input-wall-thickness')), findsOneWidget);

    // Switch to Square Tube and verify fields update dynamically
    await tester.tap(find.byKey(const ValueKey('shape-chip-squareTube')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('input-width')), findsOneWidget);
    expect(find.byKey(const ValueKey('input-wall-thickness')), findsOneWidget);

    // Switch to Rectangular Plate and verify fields
    final plateChip = find.byKey(const ValueKey('shape-chip-metalPlate'));
    await tester.ensureVisible(plateChip);
    await tester.tap(plateChip);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('input-width')), findsOneWidget);
    expect(find.byKey(const ValueKey('input-thickness')), findsOneWidget);

    // Switch back to Round Pipe
    final pipeChip = find.byKey(const ValueKey('shape-chip-roundPipe'));
    await tester.scrollUntilVisible(
      pipeChip,
      -200,
      scrollable: find.byType(Scrollable).at(1),
    );
    await tester.pumpAndSettle();
    await tester.tap(pipeChip);
    await tester.pumpAndSettle();

    // Enter invalid pipe dimensions (2T >= OD)
    await tester.enterText(find.byKey(const ValueKey('input-od')), '20');
    await tester.enterText(
      find.byKey(const ValueKey('input-wall-thickness')),
      '10',
    );
    await tester.pumpAndSettle();

    final verticalScrollable = find.byType(Scrollable).first;
    final calcBtn = find.byKey(const ValueKey('btn-calculate'));
    await tester.scrollUntilVisible(
      calcBtn,
      250,
      scrollable: verticalScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(calcBtn);
    await tester.pumpAndSettle();

    // Should show validation error and stay on CalculatorScreen
    expect(find.byKey(const ValueKey('validation-error-banner')), findsOneWidget);
    expect(find.text('Calculation Result'), findsNothing);

    // Enter valid Round Pipe dimensions: OD 50mm, WT 3mm, Length 10m (Mild Steel 7850)
    final odField = find.byKey(const ValueKey('input-od'));
    await tester.scrollUntilVisible(
      odField,
      -250,
      scrollable: verticalScrollable,
    );
    await tester.pumpAndSettle();
    await tester.enterText(odField, '50');
    await tester.enterText(
      find.byKey(const ValueKey('input-wall-thickness')),
      '3',
    );
    await tester.enterText(find.byKey(const ValueKey('input-length')), '10');
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      calcBtn,
      250,
      scrollable: verticalScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(calcBtn);
    await tester.pumpAndSettle();

    // Navigates to Calculation Result screen with verified output (34.77 kg)
    expect(find.text('Calculation Result'), findsOneWidget);
    expect(find.byKey(const ValueKey('hero-total-weight-number')), findsOneWidget);
    expect(find.text('34.77'), findsOneWidget);
  });
}
