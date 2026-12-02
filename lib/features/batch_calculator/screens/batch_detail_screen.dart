import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../calculation_engine/pricing/pricing_engine.dart';
import '../../../calculation_engine/unit_conversion/unit_converter.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/metrology_badge.dart';
import '../../../data/models/calculation_batch_model.dart';
import '../../../data/models/metal_material_model.dart';
import '../../../data/models/metal_shape_model.dart';
import '../../calculator/models/shape_calculation_spec.dart';
import '../../history/providers/history_provider.dart';
import '../../materials/providers/materials_provider.dart';
import '../../reports/providers/reports_provider.dart';
import '../../settings/providers/preferences_provider.dart';
import '../../shapes/providers/shape_selection_provider.dart';
import '../providers/batch_provider.dart';

/// Detailed BOQ management for a single [CalculationBatchModel].
class BatchDetailScreen extends ConsumerWidget {
  const BatchDetailScreen({required this.batchId, super.key});

  final String batchId;

  Future<void> _openItemEditor(
    BuildContext context,
    WidgetRef ref, {
    required CalculationBatchModel batch,
    required int nextSortOrder,
    BatchItemModel? editingItem,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => _BatchItemEditorSheet(
        batchId: batch.id,
        nextSortOrder: nextSortOrder,
        editingItem: editingItem,
      ),
    );
  }

  Future<void> _editBatchHeader(
    BuildContext context,
    WidgetRef ref,
    CalculationBatchModel batch,
  ) async {
    final result = await showDialog<
        ({String name, String customer, String notes})>(
      context: context,
      builder: (_) => _EditBatchHeaderDialog(batch: batch),
    );

    if (result != null && result.name.isNotEmpty) {
      await ref.read(batchControllerProvider).updateBatchMetadata(
            batch,
            batchName: result.name,
            customerName: result.customer,
            notes: result.notes,
          );
      ref.invalidate(batchByIdProvider(batch.id));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final batchAsync = ref.watch(batchByIdProvider(batchId));
    final itemsAsync = ref.watch(batchItemsStreamProvider(batchId));
    final shapeRepo = ref.watch(shapeRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(batchAsync.asData?.value?.batchName ?? 'Batch Details'),
        actions: [
          if (batchAsync.asData?.value != null)
            IconButton(
              tooltip: 'Edit Batch Details',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () =>
                  _editBatchHeader(context, ref, batchAsync.asData!.value!),
            ),
        ],
      ),
      body: batchAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading batch: $err')),
        data: (batch) {
          if (batch == null) {
            return const Center(child: Text('Batch not found.'));
          }

          final items = itemsAsync.asData?.value ?? const <BatchItemModel>[];
          final totalWeight = items.fold<double>(
            0.0,
            (s, e) => s + e.totalWeightKg,
          );
          final totalPieces = items.fold<int>(0, (s, e) => s + e.quantity);
          final hasPrice = items.any((e) => e.totalPrice != null);
          final totalCost = hasPrice
              ? items.fold<double>(0.0, (s, e) => s + (e.totalPrice ?? 0.0))
              : null;
          final materialSummaries =
              CalculationBatchModel.summarizeByMaterial(items);

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    // Hero Summary Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: metrology.surfaceContainerLow,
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
                                const MetrologyStatusPill(
                                  label: 'BATCH BOQ TOTAL',
                                  icon: Icons.scale_outlined,
                                ),
                                Text(
                                  '${items.length} items • $totalPieces pcs',
                                  style: AppTextStyles.labelMd(scheme.primary),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppFormatters.formatWeightKg(totalWeight),
                                      key: const ValueKey('batch-total-weight'),
                                      style: AppTextStyles.numericDisplay(
                                        scheme.primary,
                                      ).copyWith(fontSize: 26),
                                    ),
                                    Text(
                                      '≈ ${AppFormatters.formatNumber(totalWeight / 1000.0, decimals: 3)} Metric Tonnes',
                                      style: AppTextStyles.bodySm(
                                        scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (totalCost != null)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'EST. COST',
                                      style: AppTextStyles.labelSm(
                                        scheme.onSurfaceVariant,
                                      ),
                                    ),
                                    Text(
                                      AppFormatters.formatCurrency(totalCost),
                                      key: const ValueKey('batch-total-cost'),
                                      style: AppTextStyles.numericDisplay(
                                        scheme.tertiary,
                                      ).copyWith(fontSize: 20),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          if (batch.customerName.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Client: ${batch.customerName}',
                              style: AppTextStyles.bodySm(scheme.onSurface),
                            ),
                          ],
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              key: const ValueKey('btn-add-batch-item'),
                              onPressed: () => _openItemEditor(
                                context,
                                ref,
                                batch: batch,
                                nextSortOrder: items.length,
                              ),
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('Add Profile Item'),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (materialSummaries.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        'MATERIAL-WISE BREAKDOWN',
                        style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: metrology.surfaceContainerLowest,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMd),
                          border: Border.all(color: metrology.calibratedBorder),
                        ),
                        child: Column(
                          children: [
                            for (final mat in materialSummaries) ...[
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${mat.materialName} (${mat.itemCount})',
                                      style: AppTextStyles.bodySm(
                                        scheme.onSurface,
                                      ).copyWith(fontWeight: FontWeight.w600),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    AppFormatters.formatWeightKg(
                                      mat.totalWeightKg,
                                    ),
                                    style: AppTextStyles.numericTable(
                                      scheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              LinearProgressIndicator(
                                value: totalWeight > 0
                                    ? (mat.totalWeightKg / totalWeight)
                                        .clamp(0.0, 1.0)
                                    : 0.0,
                                backgroundColor: metrology.surfaceContainerHigh,
                              ),
                              if (mat != materialSummaries.last)
                                const SizedBox(height: 10),
                            ],
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),
                    Text(
                      'BATCH LINE ITEMS (${items.length})',
                      style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),

                    if (items.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: metrology.surfaceContainerLowest,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMd),
                          border: Border.all(color: metrology.calibratedBorder),
                        ),
                        child: Text(
                          'No items in this batch yet. Tap "Add Profile Item" above to add bars, pipes, plates, or import from History.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                        ),
                      )
                    else
                      for (var i = 0; i < items.length; i++) ...[
                        _BatchItemCard(
                          index: i + 1,
                          item: items[i],
                          shapeName:
                              shapeRepo.getByType(items[i].shapeType).name,
                          onEdit: () => _openItemEditor(
                            context,
                            ref,
                            batch: batch,
                            nextSortOrder: items[i].sortOrder,
                            editingItem: items[i],
                          ),
                          onDuplicate: () => ref
                              .read(batchControllerProvider)
                              .duplicateItem(
                                items[i],
                                sortOrder: items.length,
                              ),
                          onRemove: () => ref
                              .read(batchControllerProvider)
                              .removeItem(itemId: items[i].id, batchId: batch.id),
                        ),
                        const SizedBox(height: 10),
                      ],
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  decoration: BoxDecoration(
                    color: metrology.surfaceContainerLowest,
                    border: Border(
                      top: BorderSide(color: metrology.calibratedBorder),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          key: const ValueKey('btn-export-batch-pdf'),
                          onPressed: items.isEmpty
                              ? null
                              : () {
                                  ref
                                      .read(reportDraftProvider.notifier)
                                      .loadFromBatch(batch, items);
                                  context.push(AppRoutes.reportPreview);
                                },
                          icon: const Icon(Icons.picture_as_pdf_outlined),
                          label: const Text('Export Batch PDF Report'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BatchItemCard extends StatelessWidget {
  const _BatchItemCard({
    required this.index,
    required this.item,
    required this.shapeName,
    required this.onEdit,
    required this.onDuplicate,
    required this.onRemove,
  });

  final int index;
  final BatchItemModel item;
  final String shapeName;
  final VoidCallback onEdit;
  final VoidCallback onDuplicate;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final dims = ShapeCalculationSpec.compactSummary(
      item.shapeType,
      item.dimensionsMm,
    );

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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: MetrologyStatusPill(
                  label: '${index.toString().padLeft(2, '0')} • $shapeName',
                ),
              ),
              const SizedBox(width: 8),
              Text(
                AppFormatters.formatWeightKg(item.totalWeightKg),
                style: AppTextStyles.numericTable(scheme.primary).copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.itemTitle,
            style: AppTextStyles.bodyMd(scheme.onSurface).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$dims • ${item.quantity} pcs @ ${AppFormatters.formatNumber(item.lengthMeters)}m',
            style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${item.materialName} (${item.densityKgPerM3.toStringAsFixed(0)} kg/m³)',
                  style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (item.totalPrice != null)
                Text(
                  AppFormatters.formatCurrency(item.totalPrice!),
                  style: AppTextStyles.labelMd(scheme.tertiary),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 4,
              runSpacing: 4,
              children: [
                TextButton.icon(
                  key: ValueKey('btn-edit-batch-item-${item.id}'),
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit'),
                ),
                TextButton.icon(
                  key: ValueKey('btn-dup-batch-item-${item.id}'),
                  onPressed: onDuplicate,
                  icon: const Icon(Icons.copy_outlined, size: 16),
                  label: const Text('Duplicate'),
                ),
                TextButton.icon(
                  key: ValueKey('btn-del-batch-item-${item.id}'),
                  onPressed: onRemove,
                  style: TextButton.styleFrom(foregroundColor: scheme.error),
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Remove'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BatchItemEditorSheet extends ConsumerStatefulWidget {
  const _BatchItemEditorSheet({
    required this.batchId,
    required this.nextSortOrder,
    this.editingItem,
  });

  final String batchId;
  final int nextSortOrder;
  final BatchItemModel? editingItem;

  @override
  ConsumerState<_BatchItemEditorSheet> createState() =>
      _BatchItemEditorSheetState();
}

class _BatchItemEditorSheetState extends ConsumerState<_BatchItemEditorSheet> {
  static const Uuid _uuid = Uuid();

  late MetalShapeType _shapeType;
  String? _materialId;
  bool _importMode = false;
  String? _validationError;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _lengthController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();
  final Map<String, TextEditingController> _dimControllers = {};

  @override
  void initState() {
    super.initState();
    final editing = widget.editingItem;
    if (editing != null) {
      _shapeType = editing.shapeType;
      _materialId = editing.materialId;
      _titleController.text = editing.itemTitle;
      _lengthController.text = editing.lengthMeters.toString();
      _qtyController.text = editing.quantity.toString();
      if (editing.ratePerKg != null) {
        _rateController.text = editing.ratePerKg!.toStringAsFixed(2);
      }
      _rebuildFieldControllers(fromMm: editing.dimensionsMm);
    } else {
      _shapeType = MetalShapeType.roundBar;
      _lengthController.text = '6';
      _qtyController.text = '10';
      _rebuildFieldControllers();
    }
  }

  void _rebuildFieldControllers({Map<String, double>? fromMm}) {
    for (final c in _dimControllers.values) {
      c.dispose();
    }
    _dimControllers.clear();
    for (final field in ShapeCalculationSpec.fieldsFor(_shapeType)) {
      final value = fromMm?[field.resolvedMmKey];
      final initialText = value != null
          ? value.toString()
          : (ShapeCalculationSpec.defaultRawDimensions[field.inputKey] ?? '20');
      _dimControllers[field.inputKey] = TextEditingController(text: initialText);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _lengthController.dispose();
    _qtyController.dispose();
    _rateController.dispose();
    for (final c in _dimControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _saveConfiguredItem(List<MetalMaterialModel> materials) async {
    final prefs = ref.read(appPreferencesProvider);
    final material = materials.firstWhere(
      (m) => m.id == (_materialId ?? prefs.defaultMaterialId),
      orElse: () => materials.first,
    );

    final lengthM = double.tryParse(_lengthController.text.trim());
    if (lengthM == null || !lengthM.isFinite || lengthM <= 0) {
      setState(() => _validationError = 'Length must be greater than 0 meters');
      return;
    }

    final qty = int.tryParse(_qtyController.text.trim());
    if (qty == null || qty < 1) {
      setState(() => _validationError = 'Quantity must be at least 1 piece');
      return;
    }

    final dimRaw = {
      for (final e in _dimControllers.entries) e.key: e.value.text.trim(),
    };

    final res = ShapeCalculationSpec.validateAndCalculate(
      shapeType: _shapeType,
      dimensionsRaw: dimRaw,
      dimensionUnit: LengthUnit.mm,
      lengthMeters: lengthM,
      densityKgPerM3: material.densityKgPerM3,
      quantity: qty,
    );

    if (res.error != null || res.weight == null) {
      setState(() => _validationError = res.error ?? 'Invalid dimensions');
      return;
    }

    final rate = double.tryParse(_rateController.text.trim());
    double? totalPrice;
    double? gstPercent;
    if (rate != null && rate > 0) {
      gstPercent = prefs.defaultTaxPercent;
      totalPrice = PricingEngine.calculate(
        totalWeightKg: res.weight!.totalWeightKg,
        ratePerKg: rate,
        taxPercent: gstPercent,
      ).grandTotal;
    }

    final shapeRepo = ref.read(shapeRepositoryProvider);
    final shapeName = shapeRepo.getByType(_shapeType).name;
    final title = _titleController.text.trim().isNotEmpty
        ? _titleController.text.trim()
        : '${material.name} $shapeName';

    final existing = widget.editingItem;
    final item = BatchItemModel(
      id: existing?.id ?? _uuid.v4(),
      batchId: widget.batchId,
      calculationId: existing?.calculationId,
      itemTitle: title,
      shapeType: _shapeType,
      materialId: material.id,
      materialName: material.name,
      densityKgPerM3: material.densityKgPerM3,
      dimensionsMm: res.dimensionsMm,
      lengthMeters: lengthM,
      quantity: qty,
      crossSectionAreaMm2: res.weight!.crossSectionAreaMm2,
      unitWeightKgPerM: res.weight!.unitWeightKgPerM,
      pieceWeightKg: res.weight!.pieceWeightKg,
      totalWeightKg: res.weight!.totalWeightKg,
      ratePerKg: rate,
      gstPercent: gstPercent,
      totalPrice: totalPrice,
      sortOrder: widget.nextSortOrder,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    await ref.read(batchControllerProvider).upsertItem(item);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final allShapes = ref.watch(allShapesProvider);
    final materials =
        ref.watch(materialsListProvider).asData?.value ?? const [];
    final historyRecords =
        ref.watch(calculationHistoryProvider).asData?.value ?? const [];
    final prefs = ref.watch(appPreferencesProvider);

    final selectedMatId = materials.any(
      (m) => m.id == (_materialId ?? prefs.defaultMaterialId),
    )
        ? (_materialId ?? prefs.defaultMaterialId)
        : (materials.isNotEmpty ? materials.first.id : null);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.editingItem == null
                      ? 'Add Batch Item'
                      : 'Edit Batch Item',
                  style: AppTextStyles.headlineSm(scheme.onSurface),
                ),
                if (widget.editingItem == null && historyRecords.isNotEmpty)
                  TextButton(
                    onPressed: () =>
                        setState(() => _importMode = !_importMode),
                    child: Text(
                      _importMode ? 'Enter Custom' : 'Import History',
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (_importMode) ...[
              for (final calc in historyRecords.take(12))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(calc.title),
                  subtitle: Text(
                    '${calc.materialName} • ${calc.quantity} pcs @ ${AppFormatters.formatNumber(calc.lengthMeters)}m',
                  ),
                  trailing: FilledButton.tonal(
                    onPressed: () async {
                      await ref
                          .read(batchControllerProvider)
                          .addFromSavedCalculation(
                            batchId: widget.batchId,
                            calc: calc,
                            sortOrder: widget.nextSortOrder,
                          );
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    child: const Text('Add'),
                  ),
                ),
            ] else ...[
              DropdownButtonFormField<MetalShapeType>(
                key: const ValueKey('dropdown-batch-shape'),
                initialValue: _shapeType,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Profile Shape'),
                items: allShapes
                    .map(
                      (s) => DropdownMenuItem(
                        value: s.type,
                        child: Text(s.name, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val == null) return;
                  setState(() {
                    _shapeType = val;
                    _validationError = null;
                    _rebuildFieldControllers();
                  });
                },
              ),
              const SizedBox(height: 10),
              if (materials.isNotEmpty)
                DropdownButtonFormField<String>(
                  key: const ValueKey('dropdown-batch-material'),
                  initialValue: selectedMatId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Alloy / Grade'),
                  items: materials
                      .map(
                        (m) => DropdownMenuItem(
                          value: m.id,
                          child: Text(
                            '${m.name} (${m.densityKgPerM3.toStringAsFixed(0)} kg/m³)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _materialId = val),
                ),
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('input-batch-item-title'),
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Item Label (Optional)',
                  hintText: 'Auto-named if empty',
                ),
              ),
              const SizedBox(height: 10),
              for (final field in ShapeCalculationSpec.fieldsFor(_shapeType)) ...[
                TextField(
                  key: ValueKey('batch-${field.testKey}'),
                  controller: _dimControllers[field.inputKey],
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: InputDecoration(
                    labelText: field.isAreaMm2
                        ? '${field.label} (mm²)'
                        : '${field.label} (mm)',
                    hintText: field.hint,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('input-batch-item-length'),
                      controller: _lengthController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Length / Thk (m)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      key: const ValueKey('input-batch-item-qty'),
                      controller: _qtyController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(labelText: 'Quantity'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _rateController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                decoration: InputDecoration(
                  labelText:
                      'Rate per kg (${prefs.currencySymbol}) — Optional',
                  hintText: 'Applies ${prefs.defaultTaxPercent.toStringAsFixed(0)}% default GST',
                ),
              ),
              if (_validationError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _validationError!,
                  style: AppTextStyles.bodySm(scheme.error),
                ),
              ],
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const ValueKey('btn-save-batch-item'),
                  onPressed: materials.isEmpty
                      ? null
                      : () => _saveConfiguredItem(materials),
                  child: Text(
                    widget.editingItem == null
                        ? 'Add Item to Batch'
                        : 'Update Batch Item',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EditBatchHeaderDialog extends StatefulWidget {
  const _EditBatchHeaderDialog({required this.batch});

  final CalculationBatchModel batch;

  @override
  State<_EditBatchHeaderDialog> createState() => _EditBatchHeaderDialogState();
}

class _EditBatchHeaderDialogState extends State<_EditBatchHeaderDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _clientCtrl;
  late final TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.batch.batchName);
    _clientCtrl = TextEditingController(text: widget.batch.customerName);
    _notesCtrl = TextEditingController(text: widget.batch.notes);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _clientCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Batch Details'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Batch Name'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _clientCtrl,
            decoration: const InputDecoration(labelText: 'Client / Project'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _notesCtrl,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Notes'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop((
            name: _nameCtrl.text.trim(),
            customer: _clientCtrl.text.trim(),
            notes: _notesCtrl.text.trim(),
          )),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
