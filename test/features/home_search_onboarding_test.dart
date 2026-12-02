import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metalcalc/app.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Home Dashboard renders shortcuts, profiles, and navigates cleanly',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MetalCalcApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Precision Metal & Price Estimation'), findsOneWidget);
    expect(find.text('OFFLINE READY'), findsNothing);
    expect(find.text('READY (OFFLINE)'), findsNothing);
    expect(find.byKey(const Key('btn-home-batch-calc')), findsOneWidget);
    expect(find.text('Length from weight'), findsOneWidget);
    expect(find.text('Pieces from weight'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Structural Profiles'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Structural Profiles'), findsOneWidget);

    // Tap Structural Profile Round Bar on Home Dashboard
    final roundBarCard = find.byKey(const ValueKey('home-shape-roundBar'));
    await tester.scrollUntilVisible(
      roundBarCard,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(roundBarCard);
    await tester.pumpAndSettle();

    expect(find.text('ROUND BAR'), findsOneWidget);
  });

  testWidgets('Global Search finds IS 808 section and alloys across repositories',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MetalCalcApp()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('home-search-bar')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('global-search-input')), findsOneWidget);

    // Search ISMB 200 and verify section match
    await tester.enterText(
      find.byKey(const ValueKey('global-search-input')),
      'ISMB 200',
    );
    await tester.pumpAndSettle();

    expect(find.text('ISMB 200'), findsAtLeastNWidgets(2));
    await tester.tap(find.text('Load'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('standard-section-banner')), findsOneWidget);
    expect(find.textContaining('IS 808 Section: ISMB 200'), findsOneWidget);
  });

  testWidgets('Onboarding walks through 3 slides and configures preferences',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MetalCalcApp()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('btn-home-setup-guide')));
    await tester.pumpAndSettle();

    expect(find.text('20 Precision Metal Profiles'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('btn-onboarding-primary')));
    await tester.pumpAndSettle();
    expect(find.text('IS 808 Tables, GST & A4 PDFs'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('btn-onboarding-primary')));
    await tester.pumpAndSettle();
    expect(find.text('Configure Shop Defaults'), findsOneWidget);

    // Complete setup and return to Home Dashboard
    await tester.tap(find.byKey(const ValueKey('btn-onboarding-primary')));
    await tester.pumpAndSettle();

    expect(find.text('Precision Metal & Price Estimation'), findsOneWidget);
  });
}
