import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrology_badge.dart';
import '../../../data/models/metal_shape_model.dart';
import '../../../shared/widgets/shape_schematic_icon.dart';
import '../../shapes/providers/shape_selection_provider.dart';
import '../models/shape_calculation_spec.dart';
import '../providers/calculator_provider.dart';

/// Step-by-step arithmetic derivation screen showing the exact formulas,
/// substituted inputs, and intermediate outputs.
class CalculationBreakdownScreen extends ConsumerWidget {
  const CalculationBreakdownScreen({super.key});

  ({String equation, String substitution, String validationNote})
      _areaDerivation(
    MetalShapeType shapeType,
    Map<String, double> dims,
    double areaMm2,
  ) =>
      ShapeCalculationSpec.areaDerivation(shapeType, dims, areaMm2);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final state = ref.watch(calculatorProvider);
    final result = state.weightResult;
    final material = state.calculatedMaterial;
    final shapeType = state.calculatedShapeType ?? state.shapeType;
    final shape = ref.read(shapeRepositoryProvider).getByType(shapeType);

    if (result == null || material == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Calculation Breakdown')),
        body: Center(
          child: ElevatedButton(
            onPressed: () => context.go(AppRoutes.calculate),
            child: const Text('Go to Calculator'),
          ),
        ),
      );
    }

    final derivation = _areaDerivation(
      shapeType,
      state.calculatedDimensionsMm,
      result.crossSectionAreaMm2,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculation Breakdown'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Specimen Summary Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: metrology.surfaceContainer,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: metrology.calibratedBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MetrologyStatusPill(
                        label: 'Calibrated Specimen',
                        backgroundColor: metrology.secondaryFixed,
                        foregroundColor: metrology.onSecondaryFixed,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        shape.name,
                        style: AppTextStyles.headlineSm(scheme.onSurface),
                      ),
                      Text(
                        '${material.name} • ρ = ${AppFormatters.formatDensity(material.densityKgPerM3)}',
                        style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ShapeSchematicIcon(
                  shapeType: shape.type,
                  size: 60,
                  isSelected: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Governing Equations Reference Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: metrology.calibratedBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.functions, size: 18, color: scheme.primary),
                    const SizedBox(width: 6),
                    Text(
                      'GOVERNING FORMULAS',
                      style: AppTextStyles.labelMd(scheme.onSurface),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: metrology.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(AppTheme.radiusDefault),
                  ),
                  child: Column(
                    children: [
                      _FormulaLine(
                        label: 'Section Area',
                        formula: derivation.equation,
                      ),
                      const SizedBox(height: 6),
                      const _FormulaLine(
                        label: 'Weight / Meter',
                        formula: 'W/m = A × ρ × 10⁻⁶',
                      ),
                      const SizedBox(height: 6),
                      const _FormulaLine(
                        label: 'Total Weight',
                        formula: 'W = W/m × L × Q',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          Text(
            'STEP-BY-STEP DERIVATION',
            style: AppTextStyles.labelMd(scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 10),

          _StepCard(
            stepNumber: '01',
            title: 'Geometry Validation',
            badge: 'Valid',
            equationLabel: shape.shortDimensionsTag,
            substitution: derivation.validationNote,
            resultLabel: 'Status',
            resultValue: 'Passed',
          ),
          const SizedBox(height: 10),

          _StepCard(
            stepNumber: '02',
            title: 'Cross-Sectional Area (A)',
            badge: 'mm²',
            equationLabel: derivation.equation,
            substitution: derivation.substitution,
            resultLabel: 'Net Section Area',
            resultValue:
                '${AppFormatters.formatNumber(result.crossSectionAreaMm2)} mm²',
          ),
          const SizedBox(height: 10),

          _StepCard(
            stepNumber: '03',
            title: 'Weight per Meter (W/m)',
            badge: 'ρ = ${result.densityKgPerM3.toStringAsFixed(0)}',
            equationLabel: 'W/m = Area (mm²) × Density (kg/m³) × 10⁻⁶',
            substitution:
                '${AppFormatters.formatNumber(result.crossSectionAreaMm2)} × '
                '${result.densityKgPerM3.toStringAsFixed(0)} × 10⁻⁶',
            resultLabel: 'Linear Mass',
            resultValue:
                '${AppFormatters.formatNumber(result.unitWeightKgPerM)} kg/m',
          ),
          const SizedBox(height: 10),

          _StepCard(
            stepNumber: '04',
            title: 'Piece & Batch Weight',
            badge: 'Q = ${result.quantity}',
            equationLabel: 'Piece = W/m × L  |  Total = Piece × Q',
            substitution:
                '${AppFormatters.formatNumber(result.unitWeightKgPerM)} × '
                '${AppFormatters.formatNumber(result.lengthMeters)} m = '
                '${AppFormatters.formatWeightKg(result.pieceWeightKg)} / pc',
            resultLabel: 'Total Weight (${result.quantity} pcs)',
            resultValue: AppFormatters.formatWeightKg(result.totalWeightKg),
            highlightResult: true,
          ),

          if (state.priceResult != null) ...[
            const SizedBox(height: 10),
            _StepCard(
              stepNumber: '05',
              title: 'Pricing & Tax Valuation',
              badge: 'GST ${state.taxPercent.toStringAsFixed(0)}%',
              equationLabel: 'Total = (Weight × Rate) + GST',
              substitution:
                  'Subtotal ${AppFormatters.formatCurrency(state.priceResult!.subtotal, symbol: '₹')} + '
                  'Tax ${AppFormatters.formatCurrency(state.priceResult!.taxAmount, symbol: '₹')}',
              resultLabel: 'Grand Total',
              resultValue: AppFormatters.formatCurrency(
                state.priceResult!.grandTotal,
                symbol: '₹',
              ),
              highlightResult: true,
            ),
          ],
          const SizedBox(height: 18),

          ElevatedButton.icon(
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.calculatorResult);
              }
            },
            icon: const Icon(Icons.arrow_back, size: 18),
            label: const Text('Back to Result'),
          ),
        ],
      ),
    );
  }
}

class _FormulaLine extends StatelessWidget {
  const _FormulaLine({required this.label, required this.formula});

  final String label;
  final String formula;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodySm(scheme.onSurfaceVariant)),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            formula,
            textAlign: TextAlign.end,
            style: AppTextStyles.numericTable(scheme.primary).copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.stepNumber,
    required this.title,
    required this.badge,
    required this.equationLabel,
    required this.substitution,
    required this.resultLabel,
    required this.resultValue,
    this.highlightResult = false,
  });

  final String stepNumber;
  final String title;
  final String badge;
  final String equationLabel;
  final String substitution;
  final String resultLabel;
  final String resultValue;
  final bool highlightResult;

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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: highlightResult ? scheme.tertiary : scheme.primary,
              shape: BoxShape.circle,
            ),
            child: Text(
              stepNumber,
              style: AppTextStyles.labelMd(scheme.onPrimary).copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AppTextStyles.bodyMd(scheme.onSurface).copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    MetrologyStatusPill(label: badge),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: metrology.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppTheme.radiusDefault),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        equationLabel,
                        style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        substitution,
                        style: AppTextStyles.numericTable(scheme.onSurface),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        resultLabel,
                        style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      resultValue,
                      style: AppTextStyles.numericTable(
                        highlightResult ? scheme.primary : scheme.onSurface,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
