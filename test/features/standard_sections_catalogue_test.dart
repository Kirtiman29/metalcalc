import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metalcalc/app.dart';
import 'package:metalcalc/data/models/standard_section_model.dart';
import 'package:metalcalc/data/repositories/standard_section_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('StandardSectionRepository', () {
    test('provides ISMB, ISHB, ISMC, and ISA standard sections', () {
      const repo = DefaultStandardSectionRepository();
      for (final family in StandardSectionFamily.values) {
        final items = repo.getByFamily(family);
        expect(items, isNotEmpty);
        for (final item in items) {
          expect(item.unitWeightKgPerM, greaterThan(0));
          expect(item.areaCm2, greaterThan(0));
          expect(item.depthOrLegMm, greaterThan(0));
        }
      }
    });
  });

  testWidgets(
      'Standard Section Catalogue filters IS 808 families and auto-fills calculator',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MetalCalcApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Open Standard Sections from Home
    await tester.ensureVisible(find.text('Standard Sections'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Standard Sections'));
    await tester.pumpAndSettle();
    expect(find.text('Standard Section Catalogue'), findsOneWidget);

    // Verify ISMB family loads
    expect(find.text('ISMB 100'), findsOneWidget);

    // Switch to Channels (ISMC)
    final ismcChip = find.byKey(const ValueKey('family-chip-ismc'));
    await tester.scrollUntilVisible(
      ismcChip,
      150,
      scrollable: find.ancestor(
        of: find.byKey(const ValueKey('family-chip-ismb')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(ismcChip);
    await tester.pumpAndSettle();
    expect(find.text('ISMC 75'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('ISMC 150'),
      200,
      scrollable: find.ancestor(
        of: find.text('ISMC 75'),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('ISMC 150'), findsOneWidget);

    // Switch back to Beams (ISMB) and search ISMB 300
    final ismbChip = find.byKey(const ValueKey('family-chip-ismb'));
    await tester.scrollUntilVisible(
      ismbChip,
      -200,
      scrollable: find.ancestor(
        of: find.byKey(const ValueKey('family-chip-ismc')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.ensureVisible(ismbChip);
    await tester.pumpAndSettle();
    await tester.tap(ismbChip);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ISMB 300');
    await tester.pumpAndSettle();
    final ismb300CardTitle = find.descendant(
      of: find.byType(ExpansionTile),
      matching: find.text('ISMB 300'),
    );
    expect(ismb300CardTitle, findsOneWidget);

    // Expand ISMB 300 card and tap Use in Calculator
    await tester.tap(ismb300CardTitle);
    await tester.pumpAndSettle();

    final useBtn = find.byKey(const ValueKey('use-section-ismb-300'));
    await tester.scrollUntilVisible(
      useBtn,
      150,
      scrollable: find.ancestor(
        of: ismb300CardTitle,
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(useBtn);
    await tester.pumpAndSettle();

    // CalculatorScreen opens with ISMB 300 IS 808 override banner and published area
    expect(find.byKey(const ValueKey('standard-section-banner')), findsOneWidget);
    expect(find.textContaining('ISMB 300'), findsWidgets);

    // Calculate at default 6.0m with Mild Steel (7850 kg/m³):
    // 56.26 cm² = 5626 mm² -> 5626 * 6 * 7850 * 1e-6 = 264.9846 kg
    final calcBtn = find.byKey(const ValueKey('btn-calculate'));
    await tester.scrollUntilVisible(
      calcBtn,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(calcBtn);
    await tester.pumpAndSettle();

    expect(find.text('Calculation Result'), findsOneWidget);
    expect(find.text('264.98'), findsOneWidget);
    expect(find.text('IS 808:1989'), findsOneWidget);
  });
}
