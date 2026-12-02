import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_logo_mark.dart';
import '../../data/models/metal_shape_model.dart';
import '../../shared/widgets/shape_schematic_icon.dart';
import '../calculator/models/shape_calculation_spec.dart';
import '../history/providers/history_provider.dart';
import '../materials/providers/materials_provider.dart';
import '../shapes/providers/shape_selection_provider.dart';

/// Industrial Home Dashboard matching the Stitch UI layout.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const List<MetalShapeType> _featuredTypes = [
    MetalShapeType.roundPipe,
    MetalShapeType.roundBar,
    MetalShapeType.squareTube,
    MetalShapeType.metalPlate,
    MetalShapeType.iBeam,
    MetalShapeType.cChannel,
    MetalShapeType.rebar,
    MetalShapeType.equalAngle,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final allShapes = ref.watch(allShapesProvider);
    final materialsAsync = ref.watch(materialsListProvider);
    final historyAsync = ref.watch(calculationHistoryProvider);

    final featuredShapes = _featuredTypes
        .map(
          (t) => allShapes.firstWhere(
            (s) => s.type == t,
            orElse: () => allShapes.first,
          ),
        )
        .toList();

    final shortcuts = [
      (
        label: 'Weight Calc',
        subtitle: 'Weight from size',
        icon: Icons.scale_outlined,
        bg: metrology.primaryFixed,
        fg: scheme.primary,
        onTap: () => context.go(AppRoutes.calculate),
      ),
      (
        label: 'Price Calc',
        subtitle: 'Rate, GST & bill',
        icon: Icons.payments_outlined,
        bg: metrology.secondaryFixed,
        fg: scheme.secondary,
        onTap: () => context.push(AppRoutes.calculatorPrice),
      ),
      (
        label: 'Length Calc',
        subtitle: 'Length from weight',
        icon: Icons.straighten,
        bg: metrology.surfaceContainerHigh,
        fg: scheme.primary,
        onTap: () => context.push(AppRoutes.calculatorLength),
      ),
      (
        label: 'Quantity Calc',
        subtitle: 'Pieces from weight',
        icon: Icons.format_list_numbered,
        bg: metrology.tertiaryFixed,
        fg: scheme.tertiary,
        onTap: () => context.push(AppRoutes.calculatorQuantity),
      ),
      (
        label: 'Unit Converter',
        subtitle: 'mm, ft, kg & lbs',
        icon: Icons.swap_horiz,
        bg: metrology.surfaceContainerHigh,
        fg: scheme.secondary,
        onTap: () => context.push(AppRoutes.unitConverter),
      ),
      (
        label: 'Shape Library',
        subtitle: 'All 20 shapes',
        icon: Icons.category_outlined,
        bg: metrology.primaryFixed,
        fg: scheme.primary,
        onTap: () => context.push(AppRoutes.shapes),
      ),
      (
        label: 'Materials',
        subtitle: 'Alloys & density',
        icon: Icons.science_outlined,
        bg: metrology.tertiaryFixed,
        fg: scheme.tertiary,
        onTap: () => context.push(AppRoutes.materials),
      ),
      (
        label: 'Standard Sections',
        subtitle: 'IS 808 & tubes',
        icon: Icons.view_quilt_outlined,
        bg: metrology.secondaryFixed,
        fg: scheme.secondary,
        onTap: () => context.push(AppRoutes.standardSections),
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        // 1. Offline Ready Hero Banner
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: metrology.surfaceContainerLow,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: metrology.calibratedBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    InkWell(
                      key: const Key('btn-home-batch-calc'),
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => context.push(AppRoutes.batchCalculator),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.layers_outlined,
                              size: 14,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Batch Calc',
                              style: AppTextStyles.labelSm(scheme.primary),
                            ),
                          ],
                        ),
                      ),
                    ),
                    InkWell(
                      key: const Key('btn-home-setup-guide'),
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => context.push(AppRoutes.onboarding),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.tune_outlined,
                              size: 14,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Setup Guide',
                              style: AppTextStyles.labelSm(scheme.primary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Precision Metal & Price Estimation',
                          style: AppTextStyles.headlineSm(scheme.onSurface),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '20 profiles • 20+ alloys • IS 808 tables • GST & PDF',
                          style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  const AppLogoMark(size: 46, borderRadius: 11),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // 2. Global Search Bar Trigger
        InkWell(
          key: const Key('home-search-bar'),
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.push(AppRoutes.search),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: metrology.calibratedBorder),
            ),
            child: Row(
              children: [
                Icon(Icons.search, size: 20, color: scheme.secondary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Search shapes, alloys (SS 304, ISMB 200)...',
                    style: AppTextStyles.bodySm(scheme.outline),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(Icons.arrow_forward_ios, size: 14, color: scheme.outline),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 3. Fast Calculators & Modules Grid
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'FAST CALCULATORS & TOOLS',
                style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${shortcuts.length} Modules',
              style: AppTextStyles.labelSm(scheme.primary),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Builder(
          builder: (context) {
            final scale =
                (MediaQuery.textScalerOf(context).scale(12) / 12.0).clamp(1.0, 1.5);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: shortcuts.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: 56 * scale,
              ),
              itemBuilder: (context, index) {
                final item = shortcuts[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: item.onTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: metrology.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: metrology.calibratedBorder),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: item.bg,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(item.icon, size: 19, color: item.fg),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.labelMd(scheme.onSurface)
                                    .copyWith(fontSize: 12),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySm(
                                  scheme.onSurfaceVariant,
                                ).copyWith(fontSize: 10.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
        const SizedBox(height: 20),

        // 4. Structural Profiles Quick Grid
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Structural Profiles',
                style: AppTextStyles.headlineSm(scheme.onSurface),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton(
              onPressed: () => context.push(AppRoutes.shapes),
              child: const Text('All 20 Shapes'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Builder(
          builder: (context) {
            final scale =
                (MediaQuery.textScalerOf(context).scale(12) / 12.0).clamp(1.0, 1.5);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: featuredShapes.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: 102 * scale,
              ),
          itemBuilder: (context, index) {
            final shape = featuredShapes[index];
            return InkWell(
              key: Key('home-shape-${shape.type.name}'),
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                ref.read(selectedShapeTypeProvider.notifier).select(shape.type);
                context.go('${AppRoutes.calculate}?shape=${shape.type.name}');
              },
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: metrology.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: metrology.calibratedBorder),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ShapeSchematicIcon(shapeType: shape.type, size: 38),
                    const SizedBox(height: 6),
                    Text(
                      shape.name.split('(').first.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.labelSm(scheme.onSurface).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      shape.shortDimensionsTag,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelSm(scheme.onSurfaceVariant)
                          .copyWith(fontSize: 9),
                    ),
                  ],
                ),
              ),
            );
          },
        );
          },
        ),
        const SizedBox(height: 20),

        // 5. Quick Density Standards
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'QUICK DENSITY STANDARDS',
                style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'ρ (kg/m³)',
              style: AppTextStyles.labelSm(scheme.secondary),
            ),
          ],
        ),
        const SizedBox(height: 8),
        materialsAsync.when(
          loading: () => const SizedBox(
            height: 54,
            child: Center(child: LinearProgressIndicator()),
          ),
          error: (_, _) => const SizedBox.shrink(),
          data: (materials) {
            final preview = materials.take(6).toList();
            final scale =
                (MediaQuery.textScalerOf(context).scale(12) / 12.0)
                    .clamp(1.0, 1.5);
            return SizedBox(
              height: 58 * scale,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: preview.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final mat = preview[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      ref
                          .read(selectedMaterialIdProvider.notifier)
                          .select(mat.id);
                      context.go(AppRoutes.calculate);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: metrology.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: metrology.calibratedBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: mat.isCustom
                                  ? scheme.tertiary
                                  : scheme.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                mat.name.split('(').first.trim(),
                                style: AppTextStyles.labelMd(scheme.onSurface),
                              ),
                              Text(
                                AppFormatters.formatDensity(mat.densityKgPerM3),
                                style: AppTextStyles.labelSm(scheme.primary),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
        const SizedBox(height: 20),

        // 6. Live Recent Calculations (from SQLite)
        historyAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
          data: (records) {
            final recent = records.take(3).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.history,
                            size: 18,
                            color: scheme.secondary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Recent Logs',
                              style: AppTextStyles.headlineSm(scheme.onSurface),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go(AppRoutes.history),
                      child: Text('View All (${records.length})'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (recent.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: metrology.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: metrology.calibratedBorder),
                    ),
                    child: Text(
                      'No saved calculations yet. Run a weight calculation and tap Save to build your engineering log.',
                      style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                    ),
                  )
                else
                  Column(
                    children: recent.map((item) {
                      final dims = ShapeCalculationSpec.compactSummary(
                        item.shapeType,
                        item.dimensionsMm,
                      );
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => context.push('/history/${item.id}'),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: metrology.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: metrology.calibratedBorder,
                              ),
                            ),
                            child: Row(
                              children: [
                                ShapeSchematicIcon(
                                  shapeType: item.shapeType,
                                  size: 38,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.bodyMd(
                                          scheme.onSurface,
                                        ).copyWith(fontWeight: FontWeight.w600),
                                      ),
                                      Text(
                                        '$dims • ${item.materialName}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.labelSm(
                                          scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      AppFormatters.formatWeightKg(
                                        item.totalWeightKg,
                                      ),
                                      style: AppTextStyles.numericTable(
                                        scheme.primary,
                                      ),
                                    ),
                                    if (item.totalPrice != null)
                                      Text(
                                        AppFormatters.formatCurrency(
                                          item.totalPrice!,
                                          symbol: '₹',
                                        ),
                                        style: AppTextStyles.labelSm(
                                          scheme.tertiary,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 14),

        // 7. Primary Start Calculation CTA
        ElevatedButton.icon(
          key: const Key('btn-home-start-calc'),
          onPressed: () => context.go(AppRoutes.calculate),
          icon: const Icon(Icons.add_circle_outline),
          label: const Text('Start New Calculation'),
        ),
      ],
    );
  }
}
