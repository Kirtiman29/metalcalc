import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metalcalc/app.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Save Calculation persists to SQLite and appears in History tab',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MetalCalcApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Open Calculate tab and enter Round Pipe dimensions
    await tester.tap(find.text('Calculate'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('input-od')), '50');
    await tester.enterText(
      find.byKey(const ValueKey('input-wall-thickness')),
      '3',
    );
    await tester.enterText(find.byKey(const ValueKey('input-length')), '10');
    await tester.pumpAndSettle();

    final calcBtn = find.byKey(const ValueKey('btn-calculate'));
    await tester.scrollUntilVisible(
      calcBtn,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(calcBtn);
    await tester.pumpAndSettle();

    // Scroll to and tap Save Calculation
    final saveBtn = find.byKey(const ValueKey('btn-save-calculation'));
    await tester.scrollUntilVisible(
      saveBtn,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    expect(find.text('Saved to History'), findsOneWidget);

    // Tap View in SnackBar (or navigate via History tab)
    await tester.tap(find.text('View'));
    await tester.pumpAndSettle();

    expect(find.text('METROLOGY PORTFOLIO REGISTER'), findsOneWidget);
    expect(find.text('34.77 kg'), findsOneWidget);
    expect(find.textContaining('50.00 × 3.00 mm'), findsOneWidget);

    // Delete the saved item
    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    expect(find.text('No saved calculations yet'), findsOneWidget);
  });
}
