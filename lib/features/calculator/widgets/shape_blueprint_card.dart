import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/metrology_badge.dart';
import '../../../data/models/metal_shape_model.dart';
import '../../../shared/widgets/shape_schematic_icon.dart';

/// Engineering Schematic Visualizer Card showing the active profile geometry,
/// live validation status badge, and quick shape switcher.
class ShapeBlueprintCard extends StatelessWidget {
  const ShapeBlueprintCard({
    required this.shape,
    required this.isValid,
    required this.statusMessage,
    super.key,
  });

  final MetalShapeModel shape;
  final bool isValid;
  final String? statusMessage;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: metrology.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: metrology.calibratedBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      shape.name.toUpperCase(),
                      style: AppTextStyles.labelMd(scheme.onSurfaceVariant),
                    ),
                    MetrologyStatusPill(
                      label: shape.shortDimensionsTag,
                      backgroundColor: metrology.surfaceContainerHigh,
                      foregroundColor: scheme.onSurface,
                    ),
                  ],
                ),
                MetrologyStatusPill(
                  label: isValid ? 'Valid Geometry' : 'Check Inputs',
                  icon:
                      isValid ? Icons.check_circle : Icons.warning_amber_rounded,
                  backgroundColor: isValid
                      ? metrology.tertiaryFixed.withValues(alpha: 0.45)
                      : scheme.errorContainer,
                  foregroundColor: isValid ? scheme.tertiary : scheme.error,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ShapeSchematicIcon(
                shapeType: shape.type,
                size: 78,
                isSelected: true,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shape.formulaLabel,
                      style: AppTextStyles.numericTable(scheme.primary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      shape.standardRef,
                      style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                    ),
                    if (!isValid && statusMessage != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        statusMessage!,
                        style: AppTextStyles.bodySm(scheme.error),
                      ),
                    ],
                  ],
                ),
              ),
              TextButton(
                onPressed: () => context.push(AppRoutes.shapes),
                child: const Text('Change'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
