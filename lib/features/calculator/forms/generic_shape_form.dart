import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/metal_shape_model.dart';
import '../models/shape_calculation_spec.dart';
import '../providers/calculator_provider.dart';
import '../widgets/dimension_input_field.dart';

/// Data-driven dimension input form for any [MetalShapeType] defined in
/// [ShapeCalculationSpec].
class GenericShapeForm extends ConsumerWidget {
  const GenericShapeForm({
    required this.shapeType,
    required this.unitLabel,
    super.key,
  });

  final MetalShapeType shapeType;
  final String unitLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fields = ShapeCalculationSpec.fieldsFor(shapeType);
    final dimensionsRaw = ref.watch(
      calculatorProvider.select((s) => s.dimensionsRaw),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < fields.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          DimensionInputField(
            fieldKey: ValueKey(fields[i].testKey),
            label: fields[i].label,
            hintLabel: fields[i].hint,
            value: dimensionsRaw[fields[i].inputKey] ?? '',
            unitLabel: fields[i].isAreaMm2 ? 'mm²' : unitLabel,
            icon: fields[i].icon,
            onChanged: (v) => ref
                .read(calculatorProvider.notifier)
                .updateDimension(fields[i].inputKey, v),
          ),
        ],
      ],
    );
  }
}
