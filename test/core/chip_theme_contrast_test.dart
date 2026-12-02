import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:metalcalc/core/theme/app_colors.dart';
import 'package:metalcalc/core/theme/app_theme.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
      'ChipTheme enforces high contrast for ActionChip, ChoiceChip, and FilterChip',
      (tester) async {
    Future<void> verifyTheme(ThemeData theme, {
      required Color expectedUnselected,
      required Color expectedSelected,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Wrap(
              children: [
                ActionChip(
                  label: const Text('ActionLabel'),
                  onPressed: () {},
                ),
                ChoiceChip(
                  label: const Text('ChoiceUnselected'),
                  selected: false,
                  onSelected: (_) {},
                ),
                ChoiceChip(
                  label: const Text('ChoiceSelected'),
                  selected: true,
                  onSelected: (_) {},
                ),
                FilterChip(
                  label: const Text('FilterUnselected'),
                  selected: false,
                  onSelected: (_) {},
                ),
                FilterChip(
                  label: const Text('FilterSelected'),
                  selected: true,
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Color textColorOf(String label) {
        final ctx = tester.element(find.text(label));
        return DefaultTextStyle.of(ctx).style.color!;
      }

      expect(textColorOf('ActionLabel'), expectedUnselected);
      expect(textColorOf('ChoiceUnselected'), expectedUnselected);
      expect(textColorOf('ChoiceSelected'), expectedSelected);
      expect(textColorOf('FilterUnselected'), expectedUnselected);
      expect(textColorOf('FilterSelected'), expectedSelected);
    }

    await verifyTheme(
      AppTheme.lightTheme,
      expectedUnselected: AppColors.onSurfaceVariant,
      expectedSelected: AppColors.onPrimary,
    );
    await verifyTheme(
      AppTheme.darkTheme,
      expectedUnselected: AppColors.darkOnSurfaceVariant,
      expectedSelected: AppColors.darkOnPrimary,
    );
  });
}
