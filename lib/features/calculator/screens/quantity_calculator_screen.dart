import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../calculation_engine/calculators/quantity_calculator.dart';
import '../../../calculation_engine/unit_conversion/unit_converter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrology_badge.dart';
import '../providers/calculator_provider.dart';

/// Solves required number of pieces from target total weight and per-piece weight.
class QuantityCalculatorScreen extends ConsumerStatefulWidget {
  const QuantityCalculatorScreen({super.key});

  @override
  ConsumerState<QuantityCalculatorScreen> createState() =>
      _QuantityCalculatorScreenState();
}

class _QuantityCalculatorScreenState
    extends ConsumerState<QuantityCalculatorScreen> {
  final TextEditingController _targetController = TextEditingController(
    text: '1000.0',
  );
  final TextEditingController _pieceController = TextEditingController(
    text: '24.67',
  );
  WeightUnit _targetUnit = WeightUnit.kg;

  @override
  void dispose() {
    _targetController.dispose();
    _pieceController.dispose();
    super.dispose();
  }

  double get _targetKg {
    final val = double.tryParse(_targetController.text.trim()) ?? 0.0;
    if (!val.isFinite || val <= 0) return 0.0;
    return UnitConverter.weightToKg(val, _targetUnit);
  }

  double get _pieceKg {
    final val = double.tryParse(_pieceController.text.trim()) ?? 0.0;
    if (!val.isFinite || val <= 0) return 0.0;
    return val;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final activeCalc = ref.watch(calculatorProvider);

    QuantityCalculationResult? result;
    if (_targetKg > 0 && _pieceKg > 0) {
      result = QuantityCalculator.calculate(
        targetWeightKg: _targetKg,
        pieceWeightKg: _pieceKg,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quantity Calculator'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: MetrologyStatusPill(
                label: 'COUNT SOLVER',
                foregroundColor: scheme.tertiary,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          if (activeCalc.weightResult != null) ...[
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _pieceController.text =
                      activeCalc.weightResult!.pieceWeightKg.toStringAsFixed(3);
                });
              },
              icon: const Icon(Icons.sync_alt, size: 18),
              label: Text(
                'Use Active Piece Weight (${AppFormatters.formatWeightKg(activeCalc.weightResult!.pieceWeightKg)})',
              ),
            ),
            const SizedBox(height: 12),
          ],
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.4),
              ),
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
                      Text(
                        'Required Total Weight',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SegmentedButton<WeightUnit>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: WeightUnit.kg,
                              label: Text('kg'),
                            ),
                            ButtonSegment(
                              value: WeightUnit.lb,
                              label: Text('lb'),
                            ),
                            ButtonSegment(
                              value: WeightUnit.ton,
                              label: Text('ton'),
                            ),
                          ],
                          selected: {_targetUnit},
                          onSelectionChanged: (sel) {
                            final next = sel.first;
                            final curKg = _targetKg;
                            setState(() {
                              _targetUnit = next;
                              if (curKg > 0) {
                                _targetController.text =
                                    UnitConverter.kgToWeight(
                                  curKg,
                                  next,
                                ).toStringAsFixed(2);
                              }
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('qty-target-weight-input'),
                  controller: _targetController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Target Budget (${_targetUnit.name})',
                    isDense: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('qty-piece-weight-input'),
                  controller: _pieceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Weight per Piece (kg)',
                    suffixText: 'kg',
                    isDense: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (result == null)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Enter positive values for target weight and piece weight.',
                style: AppTextStyles.bodyMd(scheme.onErrorContainer),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'REQUIRED NUMBER OF PIECES',
                    style: AppTextStyles.labelSm(scheme.onPrimaryContainer),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${result.fullPiecesCount} full pcs',
                    key: const Key('qty-full-pieces'),
                    style: AppTextStyles.numericDisplay(scheme.onPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Exact ratio: ${AppFormatters.formatNumber(result.exactPieces, decimals: 3)} pcs  •  Minimum to cover target: ${result.minimumPiecesToCoverTarget} pcs',
                    style: AppTextStyles.bodySm(
                      scheme.onPrimary.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.onPrimary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        _QtyRow(
                          label: 'Actual Weight (${result.fullPiecesCount} pcs)',
                          value: AppFormatters.formatWeightKg(
                            result.actualWeightForFullPiecesKg,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _QtyRow(
                          label: 'Remaining Deficit',
                          value: AppFormatters.formatWeightKg(
                            result.remainingWeightDeficitKg,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _QtyRow(
                          label:
                              'Excess if ${result.minimumPiecesToCoverTarget} pcs',
                          value: AppFormatters.formatWeightKg(
                            result.excessWeightForMinimumCoverKg,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _QtyRow extends StatelessWidget {
  const _QtyRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.bodySm(scheme.onPrimary.withValues(alpha: 0.9)),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Text(value, style: AppTextStyles.numericTable(scheme.onPrimary)),
      ],
    );
  }
}
