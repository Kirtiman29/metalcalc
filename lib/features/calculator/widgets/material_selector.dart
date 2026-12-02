import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrology_badge.dart';
import '../../materials/providers/materials_provider.dart';

/// Material & Alloy selector card displayed inside the calculator input flow.
class MaterialSelector extends ConsumerWidget {
  const MaterialSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final materialAsync = ref.watch(selectedMaterialProvider);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: metrology.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: metrology.calibratedBorder),
      ),
      child: materialAsync.when(
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(8),
            child: CircularProgressIndicator(),
          ),
        ),
        error: (err, _) => Text('Unable to load material: $err'),
        data: (material) => Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: metrology.surfaceContainer,
                borderRadius: BorderRadius.circular(AppTheme.radiusDefault),
              ),
              child: Icon(
                Icons.science_outlined,
                color: scheme.secondary,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        material.name,
                        style: AppTextStyles.headlineSm(scheme.onSurface),
                      ),
                      MetrologyStatusPill(
                        label: material.category,
                        backgroundColor: metrology.secondaryFixed,
                        foregroundColor: metrology.onSecondaryFixed,
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'ρ ${AppFormatters.formatDensity(material.densityKgPerM3)} • ${material.gradeCode}',
                    style: AppTextStyles.labelMd(scheme.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => context.push(AppRoutes.materialSelector),
              style: TextButton.styleFrom(
                backgroundColor: metrology.surfaceContainer,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              child: const Text('Change'),
            ),
          ],
        ),
      ),
    );
  }
}
