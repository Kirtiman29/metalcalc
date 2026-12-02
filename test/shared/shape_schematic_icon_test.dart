import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metalcalc/core/theme/app_theme.dart';
import 'package:metalcalc/data/models/metal_shape_model.dart';
import 'package:metalcalc/features/calculator/calculator_screen.dart';
import 'package:metalcalc/shared/widgets/shape_schematic_icon.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('All 20 3D isometric shapes paint cleanly in light, dark, and compact modes',
      (tester) async {
    Future<void> pumpGrid(ThemeData theme) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final shape in MetalShapeType.values) ...[
                    ShapeSchematicIcon(shapeType: shape, size: 78, isSelected: true),
                    ShapeSchematicIcon(shapeType: shape, size: 22, compact: true),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pumpGrid(AppTheme.lightTheme);
    expect(find.byType(ShapeSchematicIcon), findsNWidgets(40));

    await pumpGrid(AppTheme.darkTheme);
    expect(find.byType(ShapeSchematicIcon), findsNWidgets(40));
  });

  testWidgets('CalculatorScreen top shape chips render compact 3D shape avatars',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: CalculatorScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final roundPipeChip = find.byKey(const ValueKey('shape-chip-roundPipe'));
    expect(roundPipeChip, findsOneWidget);
    expect(
      find.descendant(
        of: roundPipeChip,
        matching: find.byType(ShapeSchematicIcon),
      ),
      findsOneWidget,
    );
  });
}
