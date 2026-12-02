import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../calculation_engine/calculators/length_calculator.dart';
import '../../../calculation_engine/unit_conversion/unit_converter.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrology_badge.dart';
import '../../../data/models/metal_material_model.dart';
import '../../../data/models/metal_shape_model.dart';
import '../../../shared/widgets/shape_schematic_icon.dart';
import '../../materials/providers/materials_provider.dart';
import '../../reports/providers/reports_provider.dart';
import '../../reports/services/pdf_report_generator.dart';
import '../../shapes/providers/shape_selection_provider.dart';
import '../models/calculator_state.dart';
import '../models/shape_calculation_spec.dart';
import '../providers/calculator_provider.dart';
import '../widgets/dimension_input_field.dart';

/// Inverse metrology screen solving required stock length from target weight,
/// shape cross-section, and alloy density (`L = M / (A × ρ × 10⁻⁶)`).
class LengthCalculatorScreen extends ConsumerStatefulWidget {
  const LengthCalculatorScreen({super.key});

  @override
  ConsumerState<LengthCalculatorScreen> createState() =>
      _LengthCalculatorScreenState();
}

class _LengthCalculatorScreenState
    extends ConsumerState<LengthCalculatorScreen> {
  final TextEditingController _massController = TextEditingController(
    text: '500.00',
  );
  final TextEditingController _customStickController = TextEditingController(
    text: '6.0',
  );

  WeightUnit _targetWeightUnit = WeightUnit.kg;
  double _selectedStickOption = 6.0;
  bool _isCustomStick = false;

  @override
  void dispose() {
    _massController.dispose();
    _customStickController.dispose();
    super.dispose();
  }

  double get _targetWeightKg {
    final parsed = double.tryParse(_massController.text.trim()) ?? 0.0;
    if (!parsed.isFinite || parsed <= 0) return 0.0;
    return UnitConverter.weightToKg(parsed, _targetWeightUnit);
  }

  double get _stickLengthMeters {
    if (!_isCustomStick) return _selectedStickOption;
    final parsed = double.tryParse(_customStickController.text.trim()) ?? 6.0;
    if (!parsed.isFinite || parsed <= 0) return 6.0;
    return parsed;
  }

  void _setPresetKg(double kg) {
    final converted = UnitConverter.kgToWeight(kg, _targetWeightUnit);
    setState(() {
      _massController.text = converted.toStringAsFixed(2);
    });
  }

  Future<void> _pickShape() async {
    final shapes = ref.read(allShapesProvider);
    final selected = await showModalBottomSheet<MetalShapeModel>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        itemCount: shapes.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (_, index) {
          final shape = shapes[index];
          return ListTile(
            leading: ShapeSchematicIcon(shapeType: shape.type, size: 32),
            title: Text(shape.name),
            subtitle: Text(shape.shortDimensionsTag),
            onTap: () => Navigator.of(ctx).pop(shape),
          );
        },
      ),
    );
    if (selected != null) {
      ref.read(selectedShapeTypeProvider.notifier).select(selected.type);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final calcState = ref.watch(calculatorProvider);
    final calcNotifier = ref.read(calculatorProvider.notifier);
    final activeShape = ref.watch(selectedShapeProvider);
    final materialAsync = ref.watch(selectedMaterialProvider);
    final fields = ShapeCalculationSpec.fieldsFor(activeShape.type);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Length Calculator'),
        actions: [
          IconButton(
            tooltip: 'Reset Mass',
            onPressed: () {
              setState(() {
                _targetWeightUnit = WeightUnit.kg;
                _massController.text = '500.00';
                _selectedStickOption = 6.0;
                _isCustomStick = false;
              });
            },
            icon: const Icon(Icons.restart_alt),
          ),
          if (MediaQuery.sizeOf(context).width >= 360)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: MetrologyStatusPill(
                  label: 'LENGTH SOLVER',
                  foregroundColor: scheme.tertiary,
                ),
              ),
            ),
        ],
      ),
      body: materialAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading alloy: $err')),
        data: (material) => _buildBody(
          context: context,
          scheme: scheme,
          calcState: calcState,
          calcNotifier: calcNotifier,
          activeShape: activeShape,
          material: material,
          fields: fields,
        ),
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required ColorScheme scheme,
    required CalculatorState calcState,
    required CalculatorNotifier calcNotifier,
    required MetalShapeModel activeShape,
    required MetalMaterialModel material,
    required List<ShapeFieldDescriptor> fields,
  }) {
    final metrology = context.metrologyColors;
    // Evaluate cross-sectional area via existing shape geometry + validator.
    final shapeEval = ShapeCalculationSpec.validateAndCalculate(
      shapeType: activeShape.type,
      dimensionsRaw: calcState.dimensionsRaw,
      dimensionUnit: calcState.dimensionUnit,
      lengthMeters: 1.0,
      densityKgPerM3: material.densityKgPerM3,
      quantity: 1,
    );

    final activeSection = calcState.selectedStandardSection;
    final double? areaMm2 = (activeSection != null &&
            activeSection.shapeType == activeShape.type)
        ? activeSection.areaMm2
        : shapeEval.weight?.crossSectionAreaMm2;

    LengthCalculationResult? solved;
    String? errorMsg = shapeEval.error;
    if (errorMsg == null && areaMm2 != null && areaMm2 > 0) {
      if (_targetWeightKg <= 0) {
        errorMsg = 'Target weight must be greater than 0';
      } else {
        solved = LengthCalculator.fromCrossSectionArea(
          areaMm2: areaMm2,
          densityKgPerM3: material.densityKgPerM3,
          targetWeightKg: _targetWeightKg,
          standardStickLengthMeters: _stickLengthMeters,
        );
      }
    }

    final unitLabel = calcState.dimensionUnit.name;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // Operational Banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: metrology.surfaceContainerLow,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.swap_horizontal_circle,
                    size: 16,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'TARGET MASS -> STOCK LENGTH',
                      style: AppTextStyles.labelSm(scheme.primary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                'Inverse metrology solver for bar, pipe & structural stock planning.',
                style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 1. Profile Cross-Section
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
                  Icon(Icons.architecture, size: 20, color: scheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Profile Cross-Section',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  FilledButton.tonalIcon(
                    key: const Key('btn-length-change-shape'),
                    onPressed: _pickShape,
                    icon: const Icon(Icons.tune, size: 16),
                    label: const Text('Change'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: metrology.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: metrology.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: ShapeSchematicIcon(
                          shapeType: activeShape.type,
                          size: 40,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activeSection != null
                                ? '${activeShape.name} (${activeSection.designation})'
                                : activeShape.name,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            activeShape.standardRef,
                            style: AppTextStyles.bodySm(
                              scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: metrology.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Section Area (A):',
                                    style: AppTextStyles.labelSm(
                                      scheme.onSurfaceVariant,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  areaMm2 != null
                                      ? '${AppFormatters.formatNumber(areaMm2)} mm²'
                                      : '-- mm²',
                                  style: AppTextStyles.numericTable(
                                    scheme.primary,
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
              ),
              const SizedBox(height: 12),
              for (final field in fields) ...[
                DimensionInputField(
                  fieldKey: Key('length-${field.testKey}'),
                  label: field.label,
                  value: calcState.dimensionValue(field.inputKey),
                  unitLabel: field.isAreaMm2 ? 'mm²' : unitLabel,
                  hintLabel: field.hint,
                  icon: field.icon,
                  onChanged: (v) =>
                      calcNotifier.updateDimension(field.inputKey, v),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. Material & Density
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
                  Icon(Icons.science_outlined, size: 20, color: scheme.secondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Material & Density',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => context.push(AppRoutes.materialSelector),
                    icon: const Icon(Icons.chevron_right, size: 18),
                    label: const Text('Catalog'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      material.name,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Density: ${AppFormatters.formatDensity(material.densityKgPerM3)}  •  Linear Mass: ${solved != null ? '${AppFormatters.formatNumber(solved.linearMassKgPerM, decimals: 4)} kg/m' : '-- kg/m'}',
                      style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 3. Target Weight Budget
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
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.scale, size: 20, color: scheme.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Target Weight Budget',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SegmentedButton<WeightUnit>(
                        style: const ButtonStyle(
                          visualDensity: VisualDensity.compact,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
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
                            label: Text('t'),
                          ),
                        ],
                        selected: {_targetWeightUnit},
                        onSelectionChanged: (sel) {
                          final nextUnit = sel.first;
                          final currentKg = _targetWeightKg;
                          final converted = currentKg > 0
                              ? UnitConverter.kgToWeight(currentKg, nextUnit)
                              : 0.0;
                          setState(() {
                            _targetWeightUnit = nextUnit;
                            _massController.text = converted.toStringAsFixed(2);
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: metrology.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Text(
                      'M =',
                      style: AppTextStyles.numericDisplay(scheme.primary),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        key: const Key('length-target-mass-input'),
                        controller: _massController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                        style: AppTextStyles.numericDisplay(scheme.onSurface),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          suffixText: _targetWeightUnit.name,
                        ),
                        onChanged: (_) => setState(() {}),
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
                  for (final preset in [100.0, 250.0, 500.0, 1000.0])
                    ActionChip(
                      label: Text('${preset.toStringAsFixed(0)} kg'),
                      onPressed: () => _setPresetKg(preset),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 4. Standard Mill Stick Length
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
                'Standard Mill Stick Length',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: '6', label: Text('6.00 m')),
                    ButtonSegment(value: '12', label: Text('12.00 m')),
                    ButtonSegment(value: 'custom', label: Text('Custom')),
                  ],
                  selected: {
                    _isCustomStick
                        ? 'custom'
                        : (_selectedStickOption == 12.0 ? '12' : '6'),
                  },
                  onSelectionChanged: (sel) {
                    setState(() {
                      switch (sel.first) {
                        case '6':
                          _isCustomStick = false;
                          _selectedStickOption = 6.0;
                        case '12':
                          _isCustomStick = false;
                          _selectedStickOption = 12.0;
                        case 'custom':
                          _isCustomStick = true;
                      }
                    });
                  },
                ),
              ),
              if (_isCustomStick) ...[
                const SizedBox(height: 10),
                TextField(
                  key: const Key('length-custom-stick-input'),
                  controller: _customStickController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Custom Mill Stick Length (m)',
                    suffixText: 'm',
                    isDense: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 5. Dynamic Hero Result or Validation Error
        if (errorMsg != null)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.errorContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              errorMsg,
              style: AppTextStyles.bodyMd(scheme.onErrorContainer),
            ),
          )
        else if (solved != null) ...[
          _LengthHeroCard(solved: solved),
          const SizedBox(height: 14),
          _LengthFormulaCard(solved: solved, shapeRef: activeShape.standardRef),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            key: const Key('btn-transfer-length-calc'),
            onPressed: () {
              calcNotifier.setLengthUnit(LengthUnit.m);
              calcNotifier.updateLength(
                solved!.requiredLengthMeters.toStringAsFixed(3),
              );
              calcNotifier.setQuantity(1);
              context.go(AppRoutes.calculate);
            },
            icon: const Icon(Icons.assignment_turned_in_outlined),
            label: const Text('Transfer Length to Weight Calculator'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              final item = ReportLineItem(
                id: 'length-solver-${DateTime.now().millisecondsSinceEpoch}',
                title: '${activeShape.name} Stock Length Plan',
                shapeName: activeShape.name,
                standardRef: activeShape.standardRef,
                dimensionsSummary: ShapeCalculationSpec.compactSummary(
                  activeShape.type,
                  shapeEval.dimensionsMm,
                ),
                materialName: material.name,
                densityKgPerM3: material.densityKgPerM3,
                lengthMeters: solved!.requiredLengthMeters,
                quantity: 1,
                crossSectionAreaMm2: solved.crossSectionAreaMm2,
                unitWeightKgPerM: solved.linearMassKgPerM,
                pieceWeightKg: solved.targetWeightKg,
                totalWeightKg: solved.targetWeightKg,
              );
              ref.read(reportDraftProvider.notifier).loadCustomReportItem(
                    item,
                    title: '${activeShape.name} — Length Sheet',
                  );
              context.push(AppRoutes.reportPreview);
            },
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: const Text('Export Length Sheet (PDF)'),
          ),
        ],
      ],
    );
  }
}

class _LengthHeroCard extends StatelessWidget {
  const _LengthHeroCard({required this.solved});

  final LengthCalculationResult solved;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final feet = UnitConverter.metersToLength(
      solved.requiredLengthMeters,
      LengthUnit.ft,
    );
    final inches = UnitConverter.metersToLength(
      solved.requiredLengthMeters,
      LengthUnit.inch,
    );
    final stickFraction = solved.totalSticksNeeded > 0
        ? (solved.fullSticksCount / solved.totalSticksNeeded).clamp(0.0, 1.0)
        : 1.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SOLVED REQUIRED LENGTH',
            style: AppTextStyles.labelSm(scheme.onPrimaryContainer),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                AppFormatters.formatNumber(solved.requiredLengthMeters),
                key: const Key('length-solved-meters'),
                style: AppTextStyles.numericDisplay(scheme.onPrimary),
              ),
              Text(
                'metres (m)',
                style: AppTextStyles.bodyLg(
                  scheme.onPrimary.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '≈ ${AppFormatters.formatNumber(feet)} ft  (${AppFormatters.formatNumber(inches)} in)',
            style: AppTextStyles.labelMd(scheme.onPrimaryContainer),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.onPrimary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Commercial Stick Allocation',
                        style: AppTextStyles.labelMd(scheme.onPrimary),
                      ),
                      Text(
                        '${solved.totalSticksNeeded} Pieces Total',
                        style: AppTextStyles.numericTable(scheme.onPrimary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${solved.fullSticksCount} full sticks @ ${solved.standardStickLengthMeters.toStringAsFixed(2)} m  •  +${AppFormatters.formatNumber(solved.remainderOffcutMeters)} m offcut',
                  style: AppTextStyles.bodySm(
                    scheme.onPrimary.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: stickFraction,
                    minHeight: 6,
                    backgroundColor: scheme.onPrimary.withValues(alpha: 0.2),
                    valueColor: AlwaysStoppedAnimation(scheme.tertiaryContainer),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Mass Verification: ${AppFormatters.formatNumber(solved.requiredLengthMeters)} m × ${AppFormatters.formatNumber(solved.linearMassKgPerM, decimals: 4)} kg/m = ${AppFormatters.formatWeightKg(solved.verifiedWeightKg)}',
            style: AppTextStyles.labelSm(scheme.onPrimaryContainer),
          ),
        ],
      ),
    );
  }
}

class _LengthFormulaCard extends StatelessWidget {
  const _LengthFormulaCard({
    required this.solved,
    required this.shapeRef,
  });

  final LengthCalculationResult solved;
  final String shapeRef;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final areaM2 = solved.crossSectionAreaMm2 * 1e-6;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: metrology.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'GOVERNING FORMULATION',
                  style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                ),
                Text(
                  shapeRef,
                  style: AppTextStyles.labelSm(scheme.secondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'L = M / (A × ρ)',
                  style: AppTextStyles.numericTable(scheme.primary),
                ),
                const SizedBox(height: 4),
                Text(
                  '= ${AppFormatters.formatWeightKg(solved.targetWeightKg)} / (${areaM2.toStringAsFixed(6)} m² × ${AppFormatters.formatNumber(solved.densityKgPerM3, decimals: 0)} kg/m³)',
                  style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 2),
                Text(
                  '= ${AppFormatters.formatWeightKg(solved.targetWeightKg)} / ${AppFormatters.formatNumber(solved.linearMassKgPerM, decimals: 4)} kg/m = ${AppFormatters.formatNumber(solved.requiredLengthMeters, decimals: 4)} m',
                  style: AppTextStyles.labelMd(scheme.onSurface),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
