import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metalcalc/app.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Price & GST calculator updates valuation dynamically',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MetalCalcApp()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Price Calc'));
    await tester.pumpAndSettle();

    expect(find.text('Price & GST Calculator'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('price-mass-input')),
      '100',
    );
    final rateFinder = find.byKey(const ValueKey('price-rate-input'));
    await tester.scrollUntilVisible(
      rateFinder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(rateFinder, '80');

    final discountFinder = find.byKey(const ValueKey('price-discount-input'));
    await tester.scrollUntilVisible(
      discountFinder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(discountFinder, '5');
    await tester.pumpAndSettle();

    // Base 8000 - 5% (400) = 7600 taxable; + 18% GST (1368) = 8968.00
    final grandTotalFinder = find.byKey(const ValueKey('price-grand-total'));
    await tester.scrollUntilVisible(
      grandTotalFinder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('₹8,968.00'), findsOneWidget);
  });

  testWidgets('Length Calculator solves required length from target weight',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MetalCalcApp()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Length Calc'));
    await tester.pumpAndSettle();

    expect(find.text('Length Calculator'), findsOneWidget);
    final solvedFinder = find.byKey(const ValueKey('length-solved-meters'));
    await tester.scrollUntilVisible(
      solvedFinder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(solvedFinder, findsOneWidget);
    expect(find.text('Commercial Stick Allocation'), findsOneWidget);
  });

  testWidgets('Quantity Calculator and Unit Converter compute accurate results',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MetalCalcApp()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quantity Calc'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('qty-target-weight-input')),
      '500',
    );
    await tester.enterText(
      find.byKey(const ValueKey('qty-piece-weight-input')),
      '25',
    );
    await tester.pumpAndSettle();

    expect(find.text('20 full pcs'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Unit Converter'));
    await tester.pumpAndSettle();

    expect(find.text('Unit Converter'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('converter-value-input')),
      '254',
    );
    await tester.pumpAndSettle();

    // Default Length mode mm -> inch: 254 mm = 10.0000 in
    expect(find.text('10.0000'), findsWidgets);
  });
}
