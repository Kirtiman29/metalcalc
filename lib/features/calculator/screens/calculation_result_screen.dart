import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../calculation_engine/unit_conversion/unit_converter.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrology_badge.dart';
import '../../../data/models/metal_shape_model.dart';
import '../../../shared/widgets/shape_schematic_icon.dart';
import '../../history/providers/history_provider.dart';
import '../../reports/providers/reports_provider.dart';
import '../../shapes/providers/shape_selection_provider.dart';
import '../models/calculator_state.dart';
import '../models/shape_calculation_spec.dart';
import '../providers/calculator_provider.dart';

/// Displays verified weight calculation output, parameter summary table,
/// optional pricing summary, and actions (Save, Breakdown, Share, Calculate Again).
class CalculationResultScreen extends ConsumerStatefulWidget {
  const CalculationResultScreen({super.key});

  @override
  ConsumerState<CalculationResultScreen> createState() =>
      _CalculationResultScreenState();
}

class _CalculationResultScreenState
    extends ConsumerState<CalculationResultScreen> {
  WeightUnit _displayUnit = WeightUnit.kg;
  bool _savedLocally = false;

  String _formatWeight(double kg) {
    final converted = UnitConverter.kgToWeight(kg, _displayUnit);
    final unitSuffix = _displayUnit == WeightUnit.kg ? 'kg' : 'lbs';
    return '${AppFormatters.formatNumber(converted)} $unitSuffix';
  }

  List<({String label, String value})> _dimensionRows(
    MetalShapeType shapeType,
    Map<String, double> dims,
  ) =>
      ShapeCalculationSpec.dimensionRows(shapeType, dims);

  Future<void> _shareResult(
    CalculatorState state,
    MetalShapeModel shape,
  ) async {
    final result = state.weightResult;
    final material = state.calculatedMaterial;
    if (result == null || material == null) return;

    final buffer = StringBuffer()
      ..writeln('MetalCalc Weight Estimate')
      ..writeln('Shape: ${shape.name}')
      ..writeln('Material: ${material.name} (${material.densityKgPerM3.toStringAsFixed(0)} kg/m³)')
      ..writeln(
        'Length: ${AppFormatters.formatNumber(result.lengthMeters)} m × ${result.quantity} pcs',
      )
      ..writeln('Cross-Section Area: ${AppFormatters.formatNumber(result.crossSectionAreaMm2)} mm²')
      ..writeln('Unit Weight: ${AppFormatters.formatNumber(result.unitWeightKgPerM)} kg/m')
      ..writeln('Weight per Piece: ${AppFormatters.formatWeightKg(result.pieceWeightKg)}')
      ..writeln('Total Weight: ${AppFormatters.formatWeightKg(result.totalWeightKg)}');

    if (state.priceResult != null) {
      buffer.writeln(
        'Estimated Total: ${AppFormatters.formatCurrency(state.priceResult!.grandTotal, symbol: '₹')}',
      );
    }

    try {
      await SharePlus.instance.share(ShareParams(text: buffer.toString()));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Share sheet is unavailable on this platform.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final calcState = ref.watch(calculatorProvider);
    final result = calcState.weightResult;
    final material = calcState.calculatedMaterial;
    final shapeType = calcState.calculatedShapeType ?? calcState.shapeType;
    final shape = ref.read(shapeRepositoryProvider).getByType(shapeType);

    if (result == null || material == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Calculation Result')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'No active calculation found.',
                  style: AppTextStyles.headlineSm(scheme.onSurface),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => context.go(AppRoutes.calculate),
                  child: const Text('Go to Calculator'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final convertedTotal = UnitConverter.kgToWeight(
      result.totalWeightKg,
      _displayUnit,
    );
    final unitText = _displayUnit == WeightUnit.kg ? 'kg' : 'lbs';
    final dimRows = _dimensionRows(
      shapeType,
      calcState.calculatedDimensionsMm,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculation Result'),
        actions: [
          IconButton(
            tooltip: 'Share Result',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _shareResult(calcState, shape),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Status Header
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: scheme.tertiary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'CALCULATION COMPLETE',
                      style: AppTextStyles.labelSm(scheme.secondary),
                    ),
                  ],
                ),
                MetrologyStatusPill(
                  label: calcState.calculatedStandardSection?.standardRef ??
                      shape.standardRef.split('•').first.trim(),
                  icon: Icons.verified_outlined,
                  backgroundColor: metrology.secondaryFixed,
                  foregroundColor: metrology.onSecondaryFixed,
                ),
              ],
            ),
          ),
          if (calcState.calculationName.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              calcState.calculationName.trim(),
              style: AppTextStyles.headlineMd(scheme.onSurface),
            ),
          ],
          const SizedBox(height: 10),

          // Hero Weight Display Card (Stitch Primary Blue Card)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.onPrimary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusSm,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.scale_outlined,
                              size: 14,
                              color: metrology.primaryFixed,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                'CALCULATED TOTAL WEIGHT',
                                style:
                                    AppTextStyles.labelSm(metrology.primaryFixed),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: scheme.onPrimary.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusDefault,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                          _UnitTogglePill(
                            label: 'KG',
                            active: _displayUnit == WeightUnit.kg,
                            onTap: () =>
                                setState(() => _displayUnit = WeightUnit.kg),
                          ),
                          _UnitTogglePill(
                            label: 'LBS',
                            active: _displayUnit == WeightUnit.lb,
                            onTap: () =>
                                setState(() => _displayUnit = WeightUnit.lb),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          AppFormatters.formatNumber(convertedTotal),
                          key: const ValueKey('hero-total-weight-number'),
                          style: AppTextStyles.numericDisplay(scheme.onPrimary)
                              .copyWith(fontSize: 38, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      unitText,
                      key: const ValueKey('hero-total-weight-unit'),
                      style: AppTextStyles.headlineSm(metrology.primaryFixed),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${result.quantity} ${result.quantity == 1 ? 'piece' : 'pieces'} @ '
                  '${AppFormatters.formatNumber(result.lengthMeters)} m each • '
                  'Total ${AppFormatters.formatNumber(result.lengthMeters * result.quantity)} m',
                  style: AppTextStyles.bodySm(
                    scheme.onPrimary.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Profile Strip
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: metrology.calibratedBorder),
            ),
            child: Row(
              children: [
                ShapeSchematicIcon(
                  shapeType: shape.type,
                  size: 52,
                  isSelected: true,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shape.name,
                        style: AppTextStyles.headlineSm(scheme.onSurface),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${material.name} (${AppFormatters.formatDensity(material.densityKgPerM3)})',
                        style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Parameter Summary Table
          Text(
            'PARAMETER SUMMARY',
            style: AppTextStyles.labelMd(scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: metrology.calibratedBorder),
            ),
            child: Column(
              children: [
                _SummaryRow(label: 'Shape', value: shape.name),
                _SummaryRow(label: 'Material', value: material.name),
                for (final row in dimRows)
                  _SummaryRow(label: row.label, value: row.value),
                _SummaryRow(
                  label: 'Length',
                  value: '${AppFormatters.formatNumber(result.lengthMeters)} m',
                ),
                _SummaryRow(label: 'Quantity', value: '${result.quantity}'),
                _SummaryRow(
                  label: 'Density',
                  value: AppFormatters.formatDensity(result.densityKgPerM3),
                  showDivider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Calculation Breakdown Summary
          Text(
            'CALCULATION BREAKDOWN',
            style: AppTextStyles.labelMd(scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: metrology.calibratedBorder),
            ),
            child: Column(
              children: [
                _SummaryRow(
                  label: 'Cross-sectional area',
                  value:
                      '${AppFormatters.formatNumber(result.crossSectionAreaMm2)} mm²',
                ),
                _SummaryRow(
                  label: 'Weight per meter',
                  value:
                      '${AppFormatters.formatNumber(result.unitWeightKgPerM)} kg/m',
                ),
                _SummaryRow(
                  label: 'Weight per piece',
                  value: _formatWeight(result.pieceWeightKg),
                ),
                _SummaryRow(
                  label: 'Total quantity',
                  value: '${result.quantity}',
                ),
                _SummaryRow(
                  label: 'Total weight',
                  value: _formatWeight(result.totalWeightKg),
                  highlightValue: true,
                  showDivider: false,
                ),
              ],
            ),
          ),

          if (calcState.priceResult != null) ...[
            const SizedBox(height: 14),
            Text(
              'COMMERCIAL ESTIMATE',
              style: AppTextStyles.labelMd(scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: metrology.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(color: metrology.calibratedBorder),
              ),
              child: Column(
                children: [
                  _SummaryRow(
                    label: 'Base Material Cost',
                    value: AppFormatters.formatCurrency(
                      calcState.priceResult!.subtotal,
                      symbol: '₹',
                    ),
                  ),
                  _SummaryRow(
                    label:
                        'GST (${calcState.taxPercent.toStringAsFixed(0)}%)',
                    value: AppFormatters.formatCurrency(
                      calcState.priceResult!.taxAmount,
                      symbol: '₹',
                    ),
                  ),
                  _SummaryRow(
                    label: 'Estimated Total',
                    value: AppFormatters.formatCurrency(
                      calcState.priceResult!.grandTotal,
                      symbol: '₹',
                    ),
                    highlightValue: true,
                    showDivider: false,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),

          // Action Buttons (Save, View Breakdown, Calculate Again, Share, Export PDF)
          ElevatedButton.icon(
            key: const ValueKey('btn-save-calculation'),
            onPressed: _savedLocally
                ? null
                : () async {
                    await ref
                        .read(historyActionsProvider)
                        .saveFromCalculatorState(calcState);
                    if (!context.mounted) return;
                    setState(() => _savedLocally = true);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Calculation saved to History.'),
                        action: SnackBarAction(
                          label: 'View',
                          onPressed: () => context.go(AppRoutes.history),
                        ),
                      ),
                    );
                  },
            icon: Icon(
              _savedLocally ? Icons.check_circle : Icons.bookmark_add_outlined,
            ),
            label: Text(
              _savedLocally ? 'Saved to History' : 'Save Calculation',
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const ValueKey('btn-view-breakdown'),
            onPressed: () => context.push(AppRoutes.calculatorBreakdown),
            icon: const Icon(Icons.functions, size: 18),
            label: const Text('View Breakdown'),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('btn-calculate-again'),
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(AppRoutes.calculate);
                    }
                  },
                  icon: const Icon(Icons.replay, size: 18),
                  label: const Text(
                    'Calculate Again',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('btn-share-result'),
                  onPressed: () => _shareResult(calcState, shape),
                  icon: const Icon(Icons.share_outlined, size: 18),
                  label: const Text(
                    'Share Result',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            key: const ValueKey('btn-export-pdf'),
            onPressed: () {
              ref
                  .read(reportDraftProvider.notifier)
                  .loadFromCalculatorState(calcState);
              context.push(AppRoutes.reportPreview);
            },
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
            label: const Text('Export PDF'),
          ),
        ],
      ),
    );
  }
}

class _UnitTogglePill extends StatelessWidget {
  const _UnitTogglePill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: active ? metrology.surfaceContainerLowest : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelSm(
            active ? scheme.primary : scheme.onPrimary.withValues(alpha: 0.8),
          ).copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.highlightValue = false,
    this.showDivider = true,
  });

  final String label;
  final String value;
  final bool highlightValue;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.bodyMd(scheme.onSurfaceVariant),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: AppTextStyles.numericTable(
                    highlightValue ? scheme.primary : scheme.onSurface,
                  ).copyWith(
                    fontWeight:
                        highlightValue ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }
}
