import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../providers/calculator_provider.dart';
import '../widgets/dimension_input_field.dart';

/// Dynamic dimension inputs for Square Tube / SHS (Outer Width B & Wall T).
class SquareTubeForm extends ConsumerWidget {
  const SquareTubeForm({required this.unitLabel, super.key});

  final String unitLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final widthRaw = ref.watch(
      calculatorProvider.select((s) => s.dimensionValue('width')),
    );
    final wtRaw = ref.watch(
      calculatorProvider.select((s) => s.dimensionValue('wallThickness')),
    );

    final width = double.tryParse(widthRaw.trim());
    final wt = double.tryParse(wtRaw.trim());
    final inner = (width != null && wt != null) ? width - (2 * wt) : null;
    final isValid = inner != null && inner > 0 && width! > 0 && wt! > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DimensionInputField(
          fieldKey: const ValueKey('input-width'),
          label: 'Outer Width (B)',
          hintLabel: 'Square Hollow Section',
          value: widthRaw,
          unitLabel: unitLabel,
          icon: Icons.crop_square,
          onChanged: (v) =>
              ref.read(calculatorProvider.notifier).updateDimension('width', v),
        ),
        const SizedBox(height: 12),
        DimensionInputField(
          fieldKey: const ValueKey('input-wall-thickness'),
          label: 'Wall Thickness (T)',
          hintLabel: '2T < B required',
          value: wtRaw,
          unitLabel: unitLabel,
          icon: Icons.line_weight,
          onChanged: (v) => ref
              .read(calculatorProvider.notifier)
              .updateDimension('wallThickness', v),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: metrology.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          ),
          child: Row(
            children: [
              Icon(
                isValid ? Icons.info_outline : Icons.warning_amber_rounded,
                size: 15,
                color: isValid ? scheme.tertiary : scheme.error,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isValid
                      ? 'Inner Cavity (B − 2T): ${inner.toStringAsFixed(2)} $unitLabel'
                      : 'Wall thickness × 2 must be less than Outer Width',
                  style: AppTextStyles.labelSm(
                    isValid ? scheme.onSurface : scheme.error,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
