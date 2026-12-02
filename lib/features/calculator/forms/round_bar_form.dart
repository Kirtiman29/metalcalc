import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/calculator_provider.dart';
import '../widgets/dimension_input_field.dart';

/// Dynamic dimension inputs for Solid Round Bar (Diameter D).
class RoundBarForm extends ConsumerWidget {
  const RoundBarForm({required this.unitLabel, super.key});

  final String unitLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final diameter = ref.watch(
      calculatorProvider.select((s) => s.dimensionValue('diameter')),
    );

    return DimensionInputField(
      fieldKey: const ValueKey('input-diameter'),
      label: 'Diameter (Ø D)',
      hintLabel: 'Solid shaft / rod',
      value: diameter,
      unitLabel: unitLabel,
      icon: Icons.trip_origin,
      onChanged: (v) =>
          ref.read(calculatorProvider.notifier).updateDimension('diameter', v),
    );
  }
}
