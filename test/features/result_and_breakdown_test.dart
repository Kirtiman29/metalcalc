import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metalcalc/app.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Result screen displays breakdown, toggles units, and opens step-by-step view',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MetalCalcApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Open Calculate tab (Round Pipe)
    await tester.tap(find.text('Calculate'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('input-od')), '50');
    await tester.enterText(
      find.byKey(const ValueKey('input-wall-thickness')),
      '3',
    );
    await tester.enterText(find.byKey(const ValueKey('input-length')), '10');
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

    // Verify Result Screen hero & tables
    expect(find.text('CALCULATED TOTAL WEIGHT'), findsOneWidget);
    expect(find.text('34.77'), findsOneWidget);
    expect(find.text('50.00 mm'), findsOneWidget);
    expect(find.text('3.00 mm'), findsOneWidget);

    final resultScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('442.96 mm²'),
      200,
      scrollable: resultScrollable,
    );
    await tester.pumpAndSettle();
    expect(find.text('442.96 mm²'), findsOneWidget);
    expect(find.text('3.48 kg/m'), findsOneWidget);

    // Scroll back up to toggle KG -> LBS
    await tester.scrollUntilVisible(
      find.text('LBS'),
      -200,
      scrollable: resultScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('LBS'));
    await tester.pumpAndSettle();
    expect(find.text('76.66'), findsOneWidget);
    expect(find.text('lbs'), findsOneWidget);

    // Switch back to KG
    await tester.tap(find.text('KG'));
    await tester.pumpAndSettle();
    expect(find.text('34.77'), findsOneWidget);

    // Scroll to and open View Breakdown
    final breakdownBtn = find.byKey(const ValueKey('btn-view-breakdown'));
    await tester.scrollUntilVisible(
      breakdownBtn,
      250,
      scrollable: resultScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(breakdownBtn);
    await tester.pumpAndSettle();

    // Verify Breakdown stages
    expect(find.text('Calculation Breakdown'), findsOneWidget);
    expect(find.text('GOVERNING FORMULAS'), findsOneWidget);
    expect(find.text('Geometry Validation'), findsOneWidget);

    final breakdownScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Cross-Sectional Area (A)'),
      200,
      scrollable: breakdownScrollable,
    );
    expect(find.text('Cross-Sectional Area (A)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Weight per Meter (W/m)'),
      200,
      scrollable: breakdownScrollable,
    );
    expect(find.text('Weight per Meter (W/m)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Piece & Batch Weight'),
      250,
      scrollable: breakdownScrollable,
    );
    await tester.pumpAndSettle();
    expect(find.text('Piece & Batch Weight'), findsOneWidget);

    // Back to Result, then Calculate Again
    await tester.scrollUntilVisible(
      find.text('Back to Result'),
      250,
      scrollable: breakdownScrollable,
    );
    await tester.tap(find.text('Back to Result'));
    await tester.pumpAndSettle();

    final calcAgainBtn = find.byKey(const ValueKey('btn-calculate-again'));
    await tester.scrollUntilVisible(
      calcAgainBtn,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(calcAgainBtn);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('btn-calculate')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('PROFILE GEOMETRY'),
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('PROFILE GEOMETRY'), findsOneWidget);
  });
}
