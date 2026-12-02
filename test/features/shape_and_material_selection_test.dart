import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metalcalc/app.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Shape and Material selections pass to CalculatorScreen',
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
    expect(find.text('Select Metal Profile'), findsOneWidget);

    // Filter to Bars and pick Round Bar
    await tester.tap(find.widgetWithText(ChoiceChip, 'Bars'));
    await tester.pumpAndSettle();
    expect(find.text('Round Bar'), findsOneWidget);

    await tester.tap(find.text('Round Bar'));
    await tester.pumpAndSettle();

    // Verify CalculatorScreen received Round Bar
    expect(find.text('ROUND BAR'), findsOneWidget);
    expect(find.text('A = (π/4) × D²'), findsOneWidget);

    // Open Alloy Selector from CalculatorScreen
    final changeButtons = find.text('Change');
    await tester.ensureVisible(changeButtons.last);
    await tester.pumpAndSettle();
    await tester.tap(changeButtons.last);
    await tester.pumpAndSettle();
    expect(find.text('Alloy Selector'), findsOneWidget);

    // Verify fields (Material, Density, Category, Custom)
    expect(find.text('Stainless Steel 304'), findsOneWidget);
    expect(find.text('7,930 kg/m³'), findsOneWidget);
    expect(find.text('No'), findsWidgets);

    // Select Stainless Steel 304
    final ss304Button = find.byKey(const ValueKey('select-material-ss-304'));
    await tester.ensureVisible(ss304Button);
    await tester.pumpAndSettle();
    await tester.tap(ss304Button);
    await tester.pumpAndSettle();

    // Verify CalculatorScreen reflects Stainless Steel 304 and its density
    expect(find.text('Stainless Steel 304'), findsOneWidget);
    expect(find.textContaining('7,930 kg/m³'), findsOneWidget);
  });
}
