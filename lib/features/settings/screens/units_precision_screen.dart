import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../calculation_engine/unit_conversion/unit_converter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrology_badge.dart';
import '../providers/preferences_provider.dart';

/// Units & Precision configuration screen matching Stitch UI layout.
class UnitsPrecisionScreen extends ConsumerWidget {
  const UnitsPrecisionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final prefs = ref.watch(appPreferencesProvider);
    final notifier = ref.read(appPreferencesProvider.notifier);

    final activePreset = prefs.activePreset;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Units & Precision'),
        actions: [
          IconButton(
            key: const Key('btn-reset-units'),
            tooltip: 'Reset to Metric SI Defaults',
            onPressed: () async {
              await notifier.resetUnitsToMetric();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Reset to Metric (SI) standard defaults.'),
                ),
              );
            },
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.straighten,
                    color: scheme.onPrimaryContainer,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'GLOBAL METROLOGY STANDARDS',
                        style: AppTextStyles.labelSm(scheme.tertiary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Configure default dimensional units, mass outputs, and display decimal rounding.',
                        style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 1. Preset System Profiles
          Text(
            '1. PRESET SYSTEM PROFILES',
            style: AppTextStyles.labelSm(scheme.secondary),
          ),
          const SizedBox(height: 8),
          ...UnitSystemPreset.values.map((preset) {
            final selected = activePreset == preset;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                key: Key('preset-${preset.name}'),
                borderRadius: BorderRadius.circular(12),
                onTap: () => notifier.applyPreset(preset),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: selected
                        ? metrology.surfaceContainerLowest
                        : metrology.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected
                          ? scheme.primary
                          : metrology.calibratedBorder,
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              preset.label,
                              style: AppTextStyles.headlineSm(scheme.onSurface),
                            ),
                            Text(
                              preset.summary,
                              style: AppTextStyles.labelSm(
                                scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        selected
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: selected ? scheme.primary : scheme.outline,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 14),

          // 2. Cross-Section & Dimensions Unit
          Text(
            '2. CROSS-SECTION & DIMENSIONS UNIT',
            style: AppTextStyles.labelSm(scheme.secondary),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<LengthUnit>(
              segments: const [
                ButtonSegment(value: LengthUnit.mm, label: Text('mm')),
                ButtonSegment(value: LengthUnit.cm, label: Text('cm')),
                ButtonSegment(value: LengthUnit.inch, label: Text('in')),
              ],
              selected: {
                [LengthUnit.mm, LengthUnit.cm, LengthUnit.inch]
                        .contains(prefs.defaultDimensionUnit)
                    ? prefs.defaultDimensionUnit
                    : LengthUnit.mm,
              },
              onSelectionChanged: (sel) => notifier.setDimensionUnit(sel.first),
            ),
          ),
          const SizedBox(height: 16),

          // 3. Stock & Cut Length Unit
          Text(
            '3. STOCK & CUT LENGTH UNIT',
            style: AppTextStyles.labelSm(scheme.secondary),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<LengthUnit>(
              segments: const [
                ButtonSegment(value: LengthUnit.m, label: Text('m')),
                ButtonSegment(value: LengthUnit.ft, label: Text('ft')),
                ButtonSegment(value: LengthUnit.mm, label: Text('mm')),
                ButtonSegment(value: LengthUnit.inch, label: Text('in')),
              ],
              selected: {
                [LengthUnit.m, LengthUnit.ft, LengthUnit.mm, LengthUnit.inch]
                        .contains(prefs.defaultLengthUnit)
                    ? prefs.defaultLengthUnit
                    : LengthUnit.m,
              },
              onSelectionChanged: (sel) => notifier.setLengthUnit(sel.first),
            ),
          ),
          const SizedBox(height: 16),

          // 4. Mass & Weight Unit
          Text(
            '4. MASS & WEIGHT UNIT',
            style: AppTextStyles.labelSm(scheme.secondary),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<WeightUnit>(
              segments: const [
                ButtonSegment(value: WeightUnit.kg, label: Text('kg')),
                ButtonSegment(value: WeightUnit.lb, label: Text('lbs')),
                ButtonSegment(value: WeightUnit.ton, label: Text('tonnes')),
              ],
              selected: {
                [WeightUnit.kg, WeightUnit.lb, WeightUnit.ton]
                        .contains(prefs.defaultWeightUnit)
                    ? prefs.defaultWeightUnit
                    : WeightUnit.kg,
              },
              onSelectionChanged: (sel) => notifier.setWeightUnit(sel.first),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: metrology.calibratedBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Show Dual Units on Output',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        'Displays parallel conversions (kg / lbs)',
                        style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: prefs.showDualUnits,
                  onChanged: (v) => notifier.setShowDualUnits(v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 5. Density Standard Unit
          Text(
            '5. DENSITY STANDARD UNIT',
            style: AppTextStyles.labelSm(scheme.secondary),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<DensityUnit>(
              segments: const [
                ButtonSegment(value: DensityUnit.kgPerM3, label: Text('kg/m³')),
                ButtonSegment(value: DensityUnit.gPerCm3, label: Text('g/cm³')),
                ButtonSegment(
                  value: DensityUnit.lbPerIn3,
                  label: Text('lb/in³'),
                ),
              ],
              selected: {prefs.defaultDensityUnit},
              onSelectionChanged: (sel) => notifier.setDensityUnit(sel.first),
            ),
          ),
          const SizedBox(height: 16),

          // 6. Numerical Decimal Precision
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '6. NUMERICAL DECIMAL PRECISION',
                  style: AppTextStyles.labelSm(scheme.secondary),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              MetrologyStatusPill(
                label: '${prefs.decimalPrecision} DECIMALS',
                foregroundColor: scheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [0, 1, 2, 3].map((decimals) {
                final selected = prefs.decimalPrecision == decimals;
                final sampleText =
                    '${AppFormatters.formatNumber(124.625, decimals: decimals)} kg';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: InkWell(
                    key: Key('precision-$decimals'),
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => notifier.setDecimalPrecision(decimals),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? scheme.primaryContainer
                            : metrology.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              decimals == 2
                                  ? '2 Decimals (Workshop Standard)'
                                  : '$decimals ${decimals == 1 ? 'Decimal' : 'Decimals'}',
                              style: AppTextStyles.bodyMd(
                                selected
                                    ? scheme.onPrimaryContainer
                                    : scheme.onSurface,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            sampleText,
                            style: AppTextStyles.numericTable(
                              selected
                                  ? scheme.onPrimaryContainer
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
