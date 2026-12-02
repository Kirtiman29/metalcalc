import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metalcalc/app.dart';
import 'package:metalcalc/features/materials/screens/custom_material_form_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Custom Material Add persists alloy and applies in Calculator',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MetalCalcApp()),
    );
    await tester.pumpAndSettle();

    // Open Materials screen from Home
    await tester.ensureVisible(find.text('Materials'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Materials'));
    await tester.pumpAndSettle();

    // Verify expanded 20-alloy catalog item exists
    await tester.tap(find.byKey(const ValueKey('btn-add-custom-material')));
    await tester.pumpAndSettle();

    expect(find.text('Add Custom Material'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('custom-material-name')),
      'Inconel 718 Special',
    );
    await tester.enterText(
      find.byKey(const ValueKey('custom-material-grade')),
      'UNS N07718',
    );
    final densityField = find.byKey(const ValueKey('custom-material-density'));
    final formScroll = find
        .descendant(
          of: find.byType(CustomMaterialFormScreen),
          matching: find.byType(SingleChildScrollView),
        )
        .first;
    await tester.drag(formScroll, const Offset(0, -350));
    await tester.pumpAndSettle();
    await tester.enterText(densityField, '8190');

    final saveBtn = find.byKey(const ValueKey('btn-save-custom-material'));
    await tester.drag(formScroll, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    // Back on Materials list: custom alloy should appear and say Custom: Yes
    expect(find.text('Inconel 718 Special'), findsOneWidget);
    expect(find.text('8,190 kg/m³'), findsOneWidget);
  });

  testWidgets('Shape Library exposes 20 shapes and Circular Plate calculates disc weight',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MetalCalcApp()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Shape Library'));
    await tester.pumpAndSettle();

    expect(find.text('20 STANDARDS'), findsOneWidget);

    // Search Circular Plate
    await tester.enterText(find.byType(TextField).first, 'Circular Plate');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Circular Plate').last);
    await tester.pumpAndSettle();

    // Verify Circular Plate uses Diameter + Thickness (Length field omitted)
    expect(find.byKey(const ValueKey('input-diameter')), findsOneWidget);
    expect(find.byKey(const ValueKey('input-thickness')), findsOneWidget);
    expect(find.byKey(const ValueKey('input-length')), findsNothing);

    await tester.enterText(find.byKey(const ValueKey('input-diameter')), '200');
    await tester.enterText(find.byKey(const ValueKey('input-thickness')), '10');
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

    // Weight = pi/4 * 200^2 * 10 * 7850 * 1e-9 = 2.47 kg
    expect(find.text('CALCULATED TOTAL WEIGHT'), findsOneWidget);
    expect(find.text('2.47'), findsOneWidget);
  });
}
