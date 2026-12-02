import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../providers/calculator_provider.dart';
import '../widgets/dimension_input_field.dart';

/// Dynamic dimension inputs for Hollow Round Pipe (OD and Wall Thickness).
class RoundPipeForm extends ConsumerWidget {
  const RoundPipeForm({required this.unitLabel, super.key});

  final String unitLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final odRaw = ref.watch(
      calculatorProvider.select((s) => s.dimensionValue('outerDiameter')),
    );
    final wtRaw = ref.watch(
      calculatorProvider.select((s) => s.dimensionValue('wallThickness')),
    );

    final od = double.tryParse(odRaw.trim());
    final wt = double.tryParse(wtRaw.trim());
    final idValue = (od != null && wt != null) ? od - (2 * wt) : null;
    final idValid = idValue != null && idValue > 0 && od! > 0 && wt! > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DimensionInputField(
          fieldKey: const ValueKey('input-od'),
          label: 'Outer Diameter (OD)',
          hintLabel: 'Std: DN / NB',
          value: odRaw,
          unitLabel: unitLabel,
          icon: Icons.radio_button_unchecked,
          onChanged: (v) => ref
              .read(calculatorProvider.notifier)
              .updateDimension('outerDiameter', v),
        ),
        const SizedBox(height: 12),
        DimensionInputField(
          fieldKey: const ValueKey('input-wall-thickness'),
          label: 'Wall Thickness (T)',
          hintLabel: '2T < OD required',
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
                idValid ? Icons.info_outline : Icons.warning_amber_rounded,
                size: 15,
                color: idValid ? scheme.tertiary : scheme.error,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  idValid
                      ? 'Inner Diameter (ID = OD − 2T): ${idValue.toStringAsFixed(2)} $unitLabel'
                      : 'Wall thickness × 2 must be less than Outer Diameter',
                  style: AppTextStyles.labelSm(
                    idValid ? scheme.onSurface : scheme.error,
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
