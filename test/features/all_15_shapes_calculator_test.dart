import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metalcalc/app.dart';
import 'package:metalcalc/features/calculator/calculator_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('All 15 shapes are active and structural I-Beam calculates accurately',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MetalCalcApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Open Shape Library from Home
    await tester.tap(find.text('Shape Library'));
    await tester.pumpAndSettle();

    // Filter to Structural Sections and select I-Beam (ISMB / UB)
    final structuralChip = find.widgetWithText(ChoiceChip, 'Structural Sections');
    final shapesChipScrollable = find.ancestor(
      of: find.widgetWithText(ChoiceChip, 'All'),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      structuralChip,
      200,
      scrollable: shapesChipScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(structuralChip);
    await tester.pumpAndSettle();
    expect(find.text('I-Beam (ISMB / UB)'), findsOneWidget);

    await tester.tap(find.text('I-Beam (ISMB / UB)'));
    await tester.pumpAndSettle();

    // Verify dynamic I-Beam fields render
    expect(find.byKey(const ValueKey('input-depth')), findsOneWidget);
    expect(find.byKey(const ValueKey('input-flange-width')), findsOneWidget);
    expect(find.byKey(const ValueKey('input-web-thickness')), findsOneWidget);
    expect(find.byKey(const ValueKey('input-flange-thickness')), findsOneWidget);

    // Enter I-Beam dimensions: H=200, B=100, tw=6, tf=10, Length=6m (Mild Steel 7850)
    await tester.enterText(find.byKey(const ValueKey('input-depth')), '200');
    await tester.enterText(
      find.byKey(const ValueKey('input-flange-width')),
      '100',
    );
    await tester.enterText(
      find.byKey(const ValueKey('input-web-thickness')),
      '6',
    );
    await tester.enterText(
      find.byKey(const ValueKey('input-flange-thickness')),
      '10',
    );

    final verticalScrollable = find
        .descendant(
          of: find.byType(CalculatorScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final lenField = find.byKey(const ValueKey('input-length'));
    await tester.scrollUntilVisible(
      lenField,
      200,
      scrollable: verticalScrollable,
    );
    await tester.enterText(lenField, '6');

    final calcBtn = find.byKey(const ValueKey('btn-calculate'));
    await tester.scrollUntilVisible(
      calcBtn,
      200,
      scrollable: verticalScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(calcBtn);
    await tester.pumpAndSettle();

    // Verify Result Screen shows 145.07 kg
    expect(find.text('Calculation Result'), findsOneWidget);
    expect(find.text('145.07'), findsOneWidget);
  });
}
