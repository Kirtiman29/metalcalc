import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../calculation_engine/pricing/pricing_engine.dart';
import '../../../calculation_engine/unit_conversion/unit_converter.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrology_badge.dart';
import '../../materials/providers/materials_provider.dart';
import '../../reports/providers/reports_provider.dart';
import '../../reports/services/pdf_report_generator.dart';
import '../../shapes/providers/shape_selection_provider.dart';
import '../providers/calculator_provider.dart';

/// Commercial metal valuation calculator supporting INR rates, per-kg/per-m/per-pc
/// billing, discounts, fabrication/loading charges, scrap buffer, and GST split.
class PriceCalculatorScreen extends ConsumerStatefulWidget {
  const PriceCalculatorScreen({super.key});

  @override
  ConsumerState<PriceCalculatorScreen> createState() =>
      _PriceCalculatorScreenState();
}

class _PriceCalculatorScreenState extends ConsumerState<PriceCalculatorScreen> {
  final TextEditingController _massController = TextEditingController();
  final TextEditingController _lengthController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _chargesController = TextEditingController();
  final TextEditingController _scrapController = TextEditingController();

  WeightUnit _massUnit = WeightUnit.kg;
  PriceRateBasis _rateBasis = PriceRateBasis.perKg;
  GstMode _gstMode = GstMode.cgstSgst;
  double _gstPercent = 18.0;
  bool _initializedFromState = false;

  @override
  void initState() {
    super.initState();
    _massController.text = '125.00';
    _lengthController.text = '6.0';
    _qtyController.text = '1';
    _rateController.text = '80.00';
    _discountController.text = '0';
    _chargesController.text = '0';
    _scrapController.text = '0';
  }

  @override
  void dispose() {
    _massController.dispose();
    _lengthController.dispose();
    _qtyController.dispose();
    _rateController.dispose();
    _discountController.dispose();
    _chargesController.dispose();
    _scrapController.dispose();
    super.dispose();
  }

  double _parseNonNegative(TextEditingController c, {double fallback = 0.0}) {
    final val = double.tryParse(c.text.trim());
    if (val == null || !val.isFinite || val < 0) return fallback;
    return val;
  }

  int _parseQty() {
    final val = int.tryParse(_qtyController.text.trim());
    if (val == null || val < 1) return 1;
    return val;
  }

  double get _massKg {
    final raw = _parseNonNegative(_massController);
    return UnitConverter.weightToKg(raw, _massUnit);
  }

  void _syncInitialFromCalc() {
    if (_initializedFromState) return;
    _initializedFromState = true;

    final calc = ref.read(calculatorProvider);
    if (calc.weightResult != null) {
      _massController.text =
          calc.weightResult!.totalWeightKg.toStringAsFixed(2);
      _lengthController.text =
          (calc.weightResult!.lengthMeters * calc.weightResult!.quantity)
              .toStringAsFixed(2);
      _qtyController.text = calc.weightResult!.quantity.toString();
      _gstPercent = calc.taxPercent;
    }
    if (calc.pricePerKgRaw.trim().isNotEmpty) {
      final parsed = double.tryParse(calc.pricePerKgRaw.trim());
      if (parsed != null && parsed >= 0) {
        _rateController.text = parsed.toStringAsFixed(2);
      }
    }
  }

  void _addMassPreset(double deltaInCurrentUnit) {
    final current = _parseNonNegative(_massController);
    setState(() {
      _massController.text = (current + deltaInCurrentUnit).toStringAsFixed(2);
    });
  }

  void _resetForm() {
    setState(() {
      _massUnit = WeightUnit.kg;
      _rateBasis = PriceRateBasis.perKg;
      _gstMode = GstMode.cgstSgst;
      _gstPercent = 18.0;
      _massController.text = '100.00';
      _lengthController.text = '6.0';
      _qtyController.text = '1';
      _rateController.text = '80.00';
      _discountController.text = '5';
      _chargesController.text = '0';
      _scrapController.text = '0';
    });
  }

  PriceBreakdown _computeBreakdown() {
    final discountPct = _parseNonNegative(_discountController).clamp(0.0, 100.0);
    final scrapPct = _parseNonNegative(_scrapController);
    final extraCharges = _parseNonNegative(_chargesController);
    final rate = _parseNonNegative(_rateController);
    final totalLengthM = _parseNonNegative(_lengthController);
    final qty = _parseQty();

    return PricingEngine.calculate(
      totalWeightKg: _massKg,
      ratePerKg: rate,
      taxPercent: _gstMode == GstMode.none ? 0.0 : _gstPercent,
      rateBasis: _rateBasis,
      totalLengthMeters: totalLengthM,
      quantity: qty,
      discountPercent: discountPct,
      scrapBufferPercent: scrapPct,
      additionalCharges: extraCharges,
      gstMode: _gstMode,
    );
  }

  Future<void> _shareEstimate(PriceBreakdown price) async {
    final summary = StringBuffer()
      ..writeln('MetalCalc Commercial Valuation (INR)')
      ..writeln('Net Mass: ${AppFormatters.formatWeightKg(_massKg)}')
      ..writeln(
        'Base Material Cost: ${AppFormatters.formatCurrency(price.baseMaterialCost, symbol: '₹')}',
      );
    if (price.discountAmount > 0) {
      summary.writeln(
        'Discount: -${AppFormatters.formatCurrency(price.discountAmount, symbol: '₹')}',
      );
    }
    if (price.fabricationAndScrapTotal > 0) {
      summary.writeln(
        'Fabrication & Loading: ${AppFormatters.formatCurrency(price.fabricationAndScrapTotal, symbol: '₹')}',
      );
    }
    summary
      ..writeln(
        'Taxable Subtotal: ${AppFormatters.formatCurrency(price.taxableAmount, symbol: '₹')}',
      )
      ..writeln(
        'GST (${price.taxPercent.toStringAsFixed(0)}% ${price.gstMode.label}): ${AppFormatters.formatCurrency(price.taxAmount, symbol: '₹')}',
      )
      ..writeln(
        'Grand Total Payable: ${AppFormatters.formatCurrency(price.grandTotal, symbol: '₹')}',
      );

    try {
      await SharePlus.instance.share(
        ShareParams(
          text: summary.toString(),
          subject: 'MetalCalc Price & GST Valuation',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Valuation summary ready on screen for sharing.'),
        ),
      );
    }
  }

  void _exportToQuotationReport(PriceBreakdown price) {
    final activeCalc = ref.read(calculatorProvider);
    final material = ref.read(selectedMaterialProvider).asData?.value;
    final shape = ref.read(selectedShapeProvider);
    final qty = _parseQty();
    final totalLen = _parseNonNegative(_lengthController, fallback: 1.0);
    final weightKg = _massKg;

    final item = ReportLineItem(
      id: 'price-valuation-${DateTime.now().millisecondsSinceEpoch}',
      title: activeCalc.calculationName.trim().isNotEmpty
          ? activeCalc.calculationName.trim()
          : 'Commercial Metal Valuation',
      shapeName: activeCalc.weightResult != null ? shape.name : 'Batch Mass',
      standardRef: material?.gradeCode ?? 'Commercial Estimate',
      dimensionsSummary:
          '${_rateBasis.suffix} | GST ${price.taxPercent.toStringAsFixed(0)}% (${price.gstMode.label})',
      materialName: material?.name ?? 'Mild Steel (IS 2062)',
      densityKgPerM3: material?.densityKgPerM3 ?? 7850,
      lengthMeters: qty > 0 ? totalLen / qty : totalLen,
      quantity: qty,
      crossSectionAreaMm2: activeCalc.weightResult?.crossSectionAreaMm2 ?? 0,
      unitWeightKgPerM: activeCalc.weightResult?.unitWeightKgPerM ??
          (totalLen > 0 ? weightKg / totalLen : weightKg),
      pieceWeightKg: qty > 0 ? weightKg / qty : weightKg,
      totalWeightKg: weightKg,
      totalPrice: price.grandTotal,
    );

    ref.read(reportDraftProvider.notifier).loadCustomReportItem(
          item,
          title: 'Commercial Price & GST Quotation',
        );
    context.push(AppRoutes.reportPreview);
  }

  @override
  Widget build(BuildContext context) {
    _syncInitialFromCalc();

    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final materialAsync = ref.watch(selectedMaterialProvider);
    final calcState = ref.watch(calculatorProvider);
    final breakdown = _computeBreakdown();

    final unitShort = switch (_massUnit) {
      WeightUnit.kg => 'KG',
      WeightUnit.lb => 'LBS',
      WeightUnit.ton => 'TON',
      WeightUnit.g => 'G',
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Price & GST Calculator'),
        actions: [
          IconButton(
            tooltip: 'Reset Form',
            onPressed: _resetForm,
            icon: const Icon(Icons.restart_alt),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: MetrologyStatusPill(
                label: 'INR (₹)',
                foregroundColor: scheme.tertiary,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Operational Header Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.verified_outlined, size: 18, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'COMMERCIAL VALUATION • DISCOUNT, LOADING & GST BREAKDOWN',
                    style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
          if (calcState.weightResult != null) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _massUnit = WeightUnit.kg;
                  _massController.text =
                      calcState.weightResult!.totalWeightKg.toStringAsFixed(2);
                  _lengthController.text =
                      (calcState.weightResult!.lengthMeters *
                              calcState.weightResult!.quantity)
                          .toStringAsFixed(2);
                  _qtyController.text =
                      calcState.weightResult!.quantity.toString();
                });
              },
              icon: const Icon(Icons.sync_alt, size: 18),
              label: Text(
                'Load Active Result (${AppFormatters.formatWeightKg(calcState.weightResult!.totalWeightKg)})',
              ),
            ),
          ],
          const SizedBox(height: 14),

          // Section 1: Calibrated Mass / Quantity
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
                        'Calibrated Mass',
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
                              label: Text('lbs'),
                            ),
                            ButtonSegment(
                              value: WeightUnit.ton,
                              label: Text('ton'),
                            ),
                          ],
                          selected: {_massUnit},
                          onSelectionChanged: (sel) {
                            final nextUnit = sel.first;
                            final currentKg = _massKg;
                            final converted =
                                UnitConverter.kgToWeight(currentKg, nextUnit);
                            setState(() {
                              _massUnit = nextUnit;
                              _massController.text =
                                  converted.toStringAsFixed(2);
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: metrology.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.scale, color: scheme.secondary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          key: const Key('price-mass-input'),
                          controller: _massController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                          ],
                          style: AppTextStyles.numericDisplay(scheme.onSurface),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            hintText: '0.00',
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: metrology.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          unitShort,
                          style: AppTextStyles.labelMd(scheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final add in [10.0, 50.0, 100.0, 500.0])
                      ActionChip(
                        label: Text('+${add.toStringAsFixed(0)} $unitShort'),
                        onPressed: () => _addMassPreset(add),
                      ),
                  ],
                ),
                if (_rateBasis != PriceRateBasis.perKg) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const Key('price-length-input'),
                          controller: _lengthController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Total Length (m)',
                            isDense: true,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          key: const Key('price-qty-input'),
                          controller: _qtyController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Quantity (pcs)',
                            isDense: true,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Section 2: Unit Rate & Billing Basis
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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Unit Rate & Basis',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    MetrologyStatusPill(
                      label: 'RATE BASIS',
                      foregroundColor: scheme.tertiary,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<PriceRateBasis>(
                    segments: const [
                      ButtonSegment(
                        value: PriceRateBasis.perKg,
                        label: Text('Per kg'),
                      ),
                      ButtonSegment(
                        value: PriceRateBasis.perMeter,
                        label: Text('Per m'),
                      ),
                      ButtonSegment(
                        value: PriceRateBasis.perPiece,
                        label: Text('Per pc'),
                      ),
                    ],
                    selected: {_rateBasis},
                    onSelectionChanged: (sel) {
                      setState(() => _rateBasis = sel.first);
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: metrology.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '₹',
                        style: AppTextStyles.numericDisplay(scheme.primary),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          key: const Key('price-rate-input'),
                          controller: _rateController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                          ],
                          style: AppTextStyles.numericDisplay(scheme.onSurface),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            hintText: '0.00',
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: metrology.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _rateBasis.suffix,
                          style: AppTextStyles.labelMd(scheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ),
                materialAsync.maybeWhen(
                  data: (mat) => Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => context.push(AppRoutes.materialSelector),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: metrology.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.science_outlined,
                              size: 16,
                              color: scheme.tertiary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${mat.name} (${AppFormatters.formatDensity(mat.densityKgPerM3)})',
                                style: AppTextStyles.bodySm(
                                  scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            Text(
                              'Change',
                              style: AppTextStyles.labelMd(scheme.primary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  orElse: () => const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Section 3: Discount, Fabrication & Loading Charges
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
                Text(
                  'Discount, Loading & Wastage',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('price-discount-input'),
                        controller: _discountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Discount (%)',
                          suffixText: '%',
                          isDense: true,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        key: const Key('price-scrap-input'),
                        controller: _scrapController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Scrap Buffer (%)',
                          suffixText: '%',
                          isDense: true,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('price-charges-input'),
                  controller: _chargesController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Cutting / Loading & Transport Charges (₹)',
                    prefixText: '₹ ',
                    isDense: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Section 4: Tax / GST Schedule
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
                Text(
                  'Tax / GST Schedule',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<GstMode>(
                    segments: const [
                      ButtonSegment(
                        value: GstMode.cgstSgst,
                        label: Text('CGST+SGST'),
                      ),
                      ButtonSegment(
                        value: GstMode.igst,
                        label: Text('IGST'),
                      ),
                      ButtonSegment(
                        value: GstMode.none,
                        label: Text('Exempt'),
                      ),
                    ],
                    selected: {_gstMode},
                    onSelectionChanged: (sel) {
                      setState(() {
                        _gstMode = sel.first;
                        if (_gstMode != GstMode.none && _gstPercent == 0) {
                          _gstPercent = 18.0;
                        }
                      });
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [0.0, 5.0, 12.0, 18.0, 28.0].map((rate) {
                    final selected = _gstMode != GstMode.none &&
                        (_gstPercent - rate).abs() < 0.01;
                    return ChoiceChip(
                      label: Text('${rate.toStringAsFixed(0)}% GST'),
                      selected: selected,
                      onSelected: (_) {
                        setState(() {
                          _gstPercent = rate;
                          if (rate == 0.0) {
                            _gstMode = GstMode.none;
                          } else if (_gstMode == GstMode.none) {
                            _gstMode = GstMode.cgstSgst;
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Live Commercial Summary Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Valuation Summary',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    MetrologyStatusPill(
                      label: 'ESTIMATED COMMERCIAL',
                      foregroundColor: scheme.secondary,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _SummaryRow(
                  label: 'Base Material Cost',
                  value: AppFormatters.formatCurrency(
                    breakdown.baseMaterialCost,
                    symbol: '₹',
                  ),
                ),
                if (breakdown.discountAmount > 0) ...[
                  const SizedBox(height: 6),
                  _SummaryRow(
                    label: 'Discount',
                    value:
                        '-${AppFormatters.formatCurrency(breakdown.discountAmount, symbol: '₹')}',
                    valueColor: scheme.tertiary,
                  ),
                ],
                if (breakdown.fabricationAndScrapTotal > 0) ...[
                  const SizedBox(height: 6),
                  _SummaryRow(
                    label: 'Scrap & Loading Charges',
                    value: AppFormatters.formatCurrency(
                      breakdown.fabricationAndScrapTotal,
                      symbol: '₹',
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                _SummaryRow(
                  label: 'Taxable Amount',
                  value: AppFormatters.formatCurrency(
                    breakdown.taxableAmount,
                    symbol: '₹',
                  ),
                ),
                const SizedBox(height: 6),
                if (breakdown.gstMode == GstMode.cgstSgst &&
                    breakdown.taxAmount > 0) ...[
                  _SummaryRow(
                    label:
                        'CGST (${(breakdown.taxPercent / 2).toStringAsFixed(1)}%)',
                    value: AppFormatters.formatCurrency(
                      breakdown.cgstAmount,
                      symbol: '₹',
                    ),
                  ),
                  const SizedBox(height: 4),
                  _SummaryRow(
                    label:
                        'SGST (${(breakdown.taxPercent / 2).toStringAsFixed(1)}%)',
                    value: AppFormatters.formatCurrency(
                      breakdown.sgstAmount,
                      symbol: '₹',
                    ),
                  ),
                ] else ...[
                  _SummaryRow(
                    label:
                        '${breakdown.gstMode == GstMode.igst ? 'IGST' : 'GST'} (${breakdown.taxPercent.toStringAsFixed(0)}%)',
                    value: AppFormatters.formatCurrency(
                      breakdown.taxAmount,
                      symbol: '₹',
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'NET PAYABLE ESTIMATE',
                            style: AppTextStyles.labelSm(
                              scheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppFormatters.formatCurrency(
                              breakdown.grandTotal,
                              symbol: '₹',
                            ),
                            key: const Key('price-grand-total'),
                            style: AppTextStyles.numericDisplay(
                              scheme.onPrimary,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'INR',
                        style: AppTextStyles.labelLg(scheme.onPrimary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Actions
          ElevatedButton.icon(
            key: const Key('btn-price-export-pdf'),
            onPressed: () => _exportToQuotationReport(breakdown),
            icon: const Icon(Icons.post_add),
            label: const Text('Add to Quotation Report'),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _shareEstimate(breakdown),
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('Share Valuation'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _resetForm,
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Reset Form'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMd(scheme.onSurfaceVariant),
        ),
        Text(
          value,
          style: AppTextStyles.numericTable(valueColor ?? scheme.onSurface),
        ),
      ],
    );
  }
}
