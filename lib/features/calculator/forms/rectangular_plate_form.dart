import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/calculator_provider.dart';
import '../widgets/dimension_input_field.dart';

/// Dynamic dimension inputs for Rectangular Plate / Sheet (Width W & Thickness T).
class RectangularPlateForm extends ConsumerWidget {
  const RectangularPlateForm({required this.unitLabel, super.key});

  final String unitLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final widthRaw = ref.watch(
      calculatorProvider.select((s) => s.dimensionValue('width')),
    );
    final thicknessRaw = ref.watch(
      calculatorProvider.select((s) => s.dimensionValue('thickness')),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DimensionInputField(
          fieldKey: const ValueKey('input-width'),
          label: 'Plate Width (W)',
          hintLabel: 'Sheet / plate width',
          value: widthRaw,
          unitLabel: unitLabel,
          icon: Icons.view_column_outlined,
          onChanged: (v) =>
              ref.read(calculatorProvider.notifier).updateDimension('width', v),
        ),
        const SizedBox(height: 12),
        DimensionInputField(
          fieldKey: const ValueKey('input-thickness'),
          label: 'Plate Thickness (T)',
          hintLabel: 'Gauge / plate thickness',
          value: thicknessRaw,
          unitLabel: unitLabel,
          icon: Icons.layers_outlined,
          onChanged: (v) => ref
              .read(calculatorProvider.notifier)
              .updateDimension('thickness', v),
        ),
      ],
    );
  }
}
