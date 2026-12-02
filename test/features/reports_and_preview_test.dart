import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metalcalc/app.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Export PDF from Result opens A4 Pdf Report Preview with zoom controls',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MetalCalcApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Open Calculate tab and calculate Round Pipe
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

    // Tap Export PDF on Result Screen
    final exportBtn = find.byKey(const ValueKey('btn-export-pdf'));
    await tester.scrollUntilVisible(
      exportBtn,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(exportBtn);
    await tester.pumpAndSettle();

    // Verify A4 PDF Preview Screen
    expect(find.text('Pdf Report Preview'), findsOneWidget);
    expect(find.text('METALCALC METROLOGY REPORT'), findsOneWidget);
    expect(find.byKey(const ValueKey('preview-total-mass')), findsOneWidget);
    expect(find.text('34.77 kg'), findsWidgets);

    // Verify zoom controls
    expect(find.text('100%'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('btn-zoom-in')));
    await tester.pumpAndSettle();
    expect(find.text('125%'), findsOneWidget);
  });

  testWidgets('Reports tab renders Bill of Materials builder and metadata inputs',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MetalCalcApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();

    expect(find.text('Engineering Bill of Materials'), findsOneWidget);
    expect(find.text('REPORT METADATA'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('btn-reports-add-shop-hint')),
      findsOneWidget,
    );
  });
}
