import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../calculation_engine/unit_conversion/unit_converter.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/metal_material_model.dart';
import '../../data/models/metal_shape_model.dart';
import '../../shared/widgets/shape_schematic_icon.dart';
import '../materials/providers/materials_provider.dart';
import '../shapes/providers/shape_selection_provider.dart';
import 'forms/generic_shape_form.dart';
import 'forms/rectangular_plate_form.dart';
import 'forms/round_bar_form.dart';
import 'forms/round_pipe_form.dart';
import 'forms/square_tube_form.dart';
import 'models/shape_calculation_spec.dart';
import 'providers/calculator_provider.dart';
import 'screens/length_calculator_screen.dart';
import 'screens/price_calculator_screen.dart';
import 'widgets/calculate_button.dart';
import 'widgets/length_input_field.dart';
import 'widgets/material_selector.dart';
import 'widgets/quantity_input_field.dart';
import 'widgets/shape_blueprint_card.dart';

enum CalculatorMode { dimension, length, price }

class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({
    this.mode = CalculatorMode.dimension,
    this.initialShapeName,
    super.key,
  });

  final CalculatorMode mode;
  final String? initialShapeName;

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _syncInitialShape();
  }

  @override
  void didUpdateWidget(covariant CalculatorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialShapeName != widget.initialShapeName) {
      _syncInitialShape();
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _syncInitialShape() {
    if (widget.initialShapeName == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(selectedShapeTypeProvider.notifier)
          .selectByName(widget.initialShapeName);
    });
  }

  void _onCalculate(MetalMaterialModel material) {
    final success = ref.read(calculatorProvider.notifier).calculate(material);
    if (success && mounted) {
      context.push(AppRoutes.calculatorResult);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.mode == CalculatorMode.length) {
      return const LengthCalculatorScreen();
    }
    if (widget.mode == CalculatorMode.price) {
      return const PriceCalculatorScreen();
    }

    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final calcState = ref.watch(calculatorProvider);
    final allShapes = ref.watch(allShapesProvider);
    final activeShape = ref.watch(selectedShapeProvider);
    final materialAsync = ref.watch(selectedMaterialProvider);

    final unitLabel = calcState.dimensionUnit.name;

    if (_nameController.text != calcState.calculationName) {
      _nameController.value = TextEditingValue(
        text: calcState.calculationName,
        selection: TextSelection.collapsed(
          offset: calcState.calculationName.length,
        ),
      );
    }

    return materialAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error loading material: $err')),
      data: (material) {
        final preview = ref
            .read(calculatorProvider.notifier)
            .computeLivePreview(material);

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            // Profile Geometry Quick Switcher Carousel
            SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'PROFILE GEOMETRY',
                    style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                  ),
                  Wrap(
                    spacing: 2,
                    children: [
                      TextButton(
                        onPressed: () =>
                            context.push(AppRoutes.standardSections),
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                        ),
                        child: const Text('IS 808 Tables'),
                      ),
                      TextButton(
                        onPressed: () => context.push(AppRoutes.shapes),
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                        ),
                        child: const Text('All 20'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: allShapes.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final shape = allShapes[index];
                  final isSelected = shape.type == calcState.shapeType;
                  return ChoiceChip(
                    key: ValueKey('shape-chip-${shape.type.name}'),
                    avatar: ShapeSchematicIcon(
                      shapeType: shape.type,
                      size: 22,
                      isSelected: isSelected,
                      compact: true,
                    ),
                    label: Text(
                      shape.name,
                      style: AppTextStyles.labelMd(
                        isSelected ? scheme.onPrimary : scheme.onSurface,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: scheme.primary,
                    backgroundColor: metrology.surfaceContainer,
                    showCheckmark: false,
                    onSelected: (_) => ref
                        .read(selectedShapeTypeProvider.notifier)
                        .select(shape.type),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Schematic Blueprint Card
            ShapeBlueprintCard(
              shape: activeShape,
              isValid: preview.error == null,
              statusMessage: preview.error,
            ),
            if (calcState.selectedStandardSection != null) ...[
              const SizedBox(height: 10),
              Container(
                key: const ValueKey('standard-section-banner'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: metrology.primaryFixed.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(AppTheme.radiusDefault),
                  border: Border.all(color: scheme.primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.verified, size: 18, color: scheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'IS 808 Section: ${calcState.selectedStandardSection!.designation} '
                        '(${calcState.selectedStandardSection!.areaCm2} cm² • '
                        '${calcState.selectedStandardSection!.unitWeightKgPerM} kg/m)',
                        style: AppTextStyles.labelMd(metrology.onPrimaryFixed),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Clear standard section override',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => ref
                          .read(calculatorProvider.notifier)
                          .clearStandardSection(),
                      icon: Icon(
                        Icons.close,
                        size: 16,
                        color: metrology.onPrimaryFixed,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),

            // Material Selector Card
            const MaterialSelector(),
            if (calcState.shapeType == MetalShapeType.customSection) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: metrology.surfaceContainer,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: metrology.calibratedBorder),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: scheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Custom Shape Tip: Enter the known cross-sectional area in mm² (for special extrusions or CAD profiles).',
                        style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),

            // Dynamic Dimension & Stock Input Card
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
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'INPUT PARAMETERS',
                          style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                        ),
                        SegmentedButton<LengthUnit>(
                          style: const ButtonStyle(
                            visualDensity: VisualDensity.compact,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: LengthUnit.mm,
                              label: Text('mm'),
                            ),
                            ButtonSegment(
                              value: LengthUnit.cm,
                              label: Text('cm'),
                            ),
                            ButtonSegment(
                              value: LengthUnit.inch,
                              label: Text('in'),
                            ),
                          ],
                          selected: {calcState.dimensionUnit},
                          onSelectionChanged: (sel) => ref
                              .read(calculatorProvider.notifier)
                              .setDimensionUnit(sel.first),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildDynamicShapeForm(calcState.shapeType, unitLabel),
                  if (!ShapeCalculationSpec.usesThicknessInsteadOfLength(
                    calcState.shapeType,
                  )) ...[
                    const SizedBox(height: 14),
                    LengthInputField(
                      value: calcState.lengthRaw,
                      unit: calcState.lengthUnit,
                      onValueChanged: (v) =>
                          ref.read(calculatorProvider.notifier).updateLength(v),
                      onUnitChanged: (u) => ref
                          .read(calculatorProvider.notifier)
                          .setLengthUnit(u),
                    ),
                  ],
                  const SizedBox(height: 14),
                  QuantityInputField(
                    quantity: calcState.quantity,
                    onChanged: (q) =>
                        ref.read(calculatorProvider.notifier).setQuantity(q),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Optional Pricing & Label Card
            Material(
              color: metrology.surfaceContainerLowest,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                side: BorderSide(color: metrology.calibratedBorder),
              ),
              child: Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                  childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                  leading: Icon(
                    Icons.payments_outlined,
                    color: scheme.primary,
                  ),
                  title: Text(
                    'Optional Pricing & Label',
                    style: AppTextStyles.bodyMd(scheme.onSurface).copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    calcState.pricePerKgRaw.trim().isEmpty
                        ? 'Add price per kg, GST, or calculation tag'
                        : 'Rate: ₹${calcState.pricePerKgRaw}/kg • GST ${calcState.taxPercent.toStringAsFixed(0)}%',
                    style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                  ),
                  children: [
                    TextField(
                      controller: _nameController,
                      onChanged: (v) => ref
                          .read(calculatorProvider.notifier)
                          .updateCalculationName(v),
                      decoration: const InputDecoration(
                        labelText: 'Calculation Name (Optional)',
                        hintText: 'e.g. Frame Pipe Batch A',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _priceController,
                      onChanged: (v) => ref
                          .read(calculatorProvider.notifier)
                          .updatePricePerKg(v),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Price per kg (Optional)',
                        hintText: '0.00',
                        prefixText: '₹ ',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [0.0, 5.0, 12.0, 18.0].map((tax) {
                        final selected = calcState.taxPercent == tax;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: ChoiceChip(
                              label: Text('${tax.toStringAsFixed(0)}%'),
                              selected: selected,
                              selectedColor: scheme.primary,
                              labelStyle: AppTextStyles.labelMd(
                                selected ? scheme.onPrimary : scheme.onSurface,
                              ),
                              showCheckmark: false,
                              onSelected: (_) => ref
                                  .read(calculatorProvider.notifier)
                                  .setTaxPercent(tax),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Live Estimated Weight Preview Strip
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: metrology.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ESTIMATED WEIGHT',
                        style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        preview.weight != null
                            ? AppFormatters.formatWeightKg(
                                preview.weight!.totalWeightKg,
                              )
                            : '-- kg',
                        key: const ValueKey('live-preview-weight'),
                        style: AppTextStyles.numericDisplay(scheme.onSurface)
                            .copyWith(fontSize: 22),
                      ),
                    ],
                  ),
                  if (preview.price != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'APPROX. TOTAL',
                          style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppFormatters.formatCurrency(
                            preview.price!.grandTotal,
                            symbol: '₹',
                          ),
                          style: AppTextStyles.numericDisplay(scheme.primary)
                              .copyWith(fontSize: 20),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            if (calcState.validationError != null) ...[
              const SizedBox(height: 10),
              Container(
                key: const ValueKey('validation-error-banner'),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(AppTheme.radiusDefault),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: scheme.error, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        calcState.validationError!,
                        style: AppTextStyles.bodySm(scheme.onErrorContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),

            // Clear & Calculate Action Bar
            CalculateButtonBar(
              onClear: () {
                _priceController.clear();
                _nameController.clear();
                ref.read(calculatorProvider.notifier).clearInputs();
              },
              onCalculate: () => _onCalculate(material),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDynamicShapeForm(MetalShapeType shapeType, String unitLabel) {
    return switch (shapeType) {
      MetalShapeType.roundBar => RoundBarForm(unitLabel: unitLabel),
      MetalShapeType.roundPipe => RoundPipeForm(unitLabel: unitLabel),
      MetalShapeType.squareTube => SquareTubeForm(unitLabel: unitLabel),
      MetalShapeType.metalPlate => RectangularPlateForm(unitLabel: unitLabel),
      _ => GenericShapeForm(shapeType: shapeType, unitLabel: unitLabel),
    };
  }
}
