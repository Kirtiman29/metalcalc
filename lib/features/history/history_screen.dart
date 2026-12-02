import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/metrology_badge.dart';
import '../../data/models/metal_shape_model.dart';
import '../../data/models/saved_calculation_model.dart';
import '../../shared/widgets/shape_schematic_icon.dart';
import '../calculator/models/shape_calculation_spec.dart';
import '../calculator/providers/calculator_provider.dart';
import '../materials/providers/materials_provider.dart';
import '../reports/providers/reports_provider.dart';
import '../shapes/providers/shape_selection_provider.dart';
import 'providers/history_filter_provider.dart';
import 'providers/history_provider.dart';
import 'screens/history_filters_screen.dart';

enum HistoryViewMode { list, filters, detail }

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({
    this.mode = HistoryViewMode.list,
    this.calculationId,
    super.key,
  });

  final HistoryViewMode mode;
  final String? calculationId;

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  ShapeCategory? _categoryFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SavedCalculationModel> _filterItems(
    List<SavedCalculationModel> items,
    HistoryFilterState advancedFilter,
  ) {
    final q = _searchQuery.trim().toLowerCase();
    final shapeRepo = ref.read(shapeRepositoryProvider);

    return items.where((item) {
      if (!advancedFilter.matches(item)) return false;
      final shape = shapeRepo.getByType(item.shapeType);
      if (_categoryFilter != null && shape.category != _categoryFilter) {
        return false;
      }
      if (q.isEmpty) return true;
      return item.title.toLowerCase().contains(q) ||
          shape.name.toLowerCase().contains(q) ||
          item.materialName.toLowerCase().contains(q);
    }).toList();
  }

  String _formatDimensionsSummary(SavedCalculationModel item) =>
      ShapeCalculationSpec.compactSummary(item.shapeType, item.dimensionsMm);

  void _loadIntoCalculator(SavedCalculationModel item) {
    ref.read(selectedShapeTypeProvider.notifier).select(item.shapeType);
    ref.read(selectedMaterialIdProvider.notifier).select(item.materialId);
    final calcNotifier = ref.read(calculatorProvider.notifier);
    final d = item.dimensionsMm;
    for (final field in ShapeCalculationSpec.fieldsFor(item.shapeType)) {
      final val = d[field.resolvedMmKey];
      if (val != null) {
        calcNotifier.updateDimension(field.inputKey, val.toString());
      }
    }
    calcNotifier.updateLength(item.lengthMeters.toString());
    calcNotifier.setQuantity(item.quantity);
    context.go(AppRoutes.calculate);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.mode == HistoryViewMode.detail) {
      return _CalculationDetailView(
        calculationId: widget.calculationId ?? '',
        formatDimensions: _formatDimensionsSummary,
        onLoadInCalculator: _loadIntoCalculator,
      );
    }

    if (widget.mode == HistoryViewMode.filters) {
      return const HistoryFiltersScreen();
    }

    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final historyAsync = ref.watch(calculationHistoryProvider);
    final advancedFilter = ref.watch(historyFilterProvider);

    return historyAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Database error: $err')),
      data: (items) {
        final filtered = _filterItems(items, advancedFilter);
        final totalMassKg = items.fold<double>(
          0.0,
          (sum, item) => sum + item.totalWeightKg,
        );
        final totalValuation = items.fold<double>(
          0.0,
          (sum, item) => sum + (item.totalPrice ?? 0.0),
        );

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            // Search Bar & Filters Trigger
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Search calculations, shapes, alloys...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Badge(
                  isLabelVisible: advancedFilter.activeCount > 0,
                  label: Text('${advancedFilter.activeCount}'),
                  child: IconButton.filledTonal(
                    key: const Key('btn-open-history-filters'),
                    tooltip: 'Advanced Filters',
                    onPressed: () => context.push(AppRoutes.historyFilters),
                    icon: const Icon(Icons.tune),
                  ),
                ),
              ],
            ),
            if (advancedFilter.activeCount > 0) ...[
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: metrology.primaryFixed,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${advancedFilter.activeCount} advanced filter(s) active • ${filtered.length} shown',
                      style: AppTextStyles.labelSm(metrology.onPrimaryFixed),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () =>
                          ref.read(historyFilterProvider.notifier).resetAll(),
                      child: const Text('Clear'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),

            // Metrology Portfolio Register Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: metrology.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(color: metrology.calibratedBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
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
                            Flexible(
                              child: Text(
                                'METROLOGY PORTFOLIO REGISTER',
                                style: AppTextStyles.labelSm(scheme.secondary),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'SQLite Vault',
                        style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _PortfolioStat(
                          label: 'SAVED',
                          value: '${items.length}',
                          suffix: 'calcs',
                        ),
                      ),
                      Expanded(
                        child: _PortfolioStat(
                          label: 'TOTAL MASS',
                          value: AppFormatters.formatNumber(totalMassKg),
                          suffix: 'kg',
                          valueColor: scheme.primary,
                        ),
                      ),
                      Expanded(
                        child: _PortfolioStat(
                          label: 'EST. VALUE',
                          value: AppFormatters.formatCurrency(
                            totalValuation,
                            symbol: '₹',
                            decimals: 0,
                          ),
                          valueColor: scheme.tertiary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Category Filter Chips
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _categoryFilter == null,
                    selectedColor: scheme.primary,
                    labelStyle: AppTextStyles.labelMd(
                      _categoryFilter == null
                          ? scheme.onPrimary
                          : scheme.onSurfaceVariant,
                    ),
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _categoryFilter = null),
                  ),
                  const SizedBox(width: 8),
                  for (final cat in ShapeCategory.values) ...[
                    ChoiceChip(
                      label: Text(cat.label),
                      selected: _categoryFilter == cat,
                      selectedColor: scheme.primary,
                      labelStyle: AppTextStyles.labelMd(
                        _categoryFilter == cat
                            ? scheme.onPrimary
                            : scheme.onSurfaceVariant,
                      ),
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _categoryFilter = cat),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (filtered.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: metrology.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  border: Border.all(color: metrology.calibratedBorder),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.history_toggle_off,
                      size: 40,
                      color: scheme.outline,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      items.isEmpty
                          ? 'No saved calculations yet'
                          : 'No calculations match your filter',
                      style: AppTextStyles.headlineSm(scheme.onSurface),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      items.isEmpty
                          ? 'Calculate any shape weight and tap Save Calculation to store it offline.'
                          : 'Try clearing the search query or category filter.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                    ),
                    if (items.isEmpty) ...[
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: () => context.go(AppRoutes.calculate),
                        icon: const Icon(Icons.calculate_outlined, size: 18),
                        label: const Text('Start New Calculation'),
                      ),
                    ],
                  ],
                ),
              )
            else
              for (final item in filtered) ...[
                _HistoryCard(
                  item: item,
                  dimensionSummary: _formatDimensionsSummary(item),
                  onTap: () => context.push('/history/${item.id}'),
                  onClone: () => _loadIntoCalculator(item),
                  onExportPdf: () {
                    ref
                        .read(reportDraftProvider.notifier)
                        .loadFromSavedCalculation(item);
                    context.push(AppRoutes.reportPreview);
                  },
                  onDelete: () async {
                    await ref
                        .read(historyActionsProvider)
                        .deleteCalculation(item.id);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Calculation deleted.')),
                    );
                  },
                ),
                const SizedBox(height: 10),
              ],
          ],
        );
      },
    );
  }
}

class _PortfolioStat extends StatelessWidget {
  const _PortfolioStat({
    required this.label,
    required this.value,
    this.suffix,
    this.valueColor,
  });

  final String label;
  final String value;
  final String? suffix;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelSm(scheme.onSurfaceVariant)),
        const SizedBox(height: 2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                value,
                style: AppTextStyles.numericDisplay(
                  valueColor ?? scheme.onSurface,
                ).copyWith(fontSize: 18),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (suffix != null) ...[
              const SizedBox(width: 3),
              Text(
                suffix!,
                style: AppTextStyles.labelSm(
                  valueColor ?? scheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.item,
    required this.dimensionSummary,
    required this.onTap,
    required this.onClone,
    required this.onExportPdf,
    required this.onDelete,
  });

  final SavedCalculationModel item;
  final String dimensionSummary;
  final VoidCallback onTap;
  final VoidCallback onClone;
  final VoidCallback onExportPdf;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final timestamp = DateFormat('dd MMM, hh:mm a').format(item.createdAt);

    return Material(
      color: metrology.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        side: BorderSide(color: metrology.calibratedBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ShapeSchematicIcon(
                    shapeType: item.shapeType,
                    size: 42,
                    isSelected: true,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: AppTextStyles.bodyMd(scheme.onSurface).copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          timestamp,
                          style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: metrology.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppTheme.radiusDefault),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            dimensionSummary,
                            style: AppTextStyles.numericTable(scheme.onSurface),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${item.quantity} pcs @ ${AppFormatters.formatNumber(item.lengthMeters)}m',
                          style: AppTextStyles.labelMd(scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item.materialName,
                            style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          AppFormatters.formatDensity(item.densityKgPerM3),
                          style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'MASS',
                          style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                        ),
                        Text(
                          AppFormatters.formatWeightKg(item.totalWeightKg),
                          style: AppTextStyles.numericTable(scheme.primary)
                              .copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (item.totalPrice != null)
                          Text(
                            AppFormatters.formatCurrency(
                              item.totalPrice!,
                              symbol: '₹',
                            ),
                            style: AppTextStyles.numericTable(scheme.tertiary)
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Load in Calculator',
                        visualDensity: VisualDensity.compact,
                        onPressed: onClone,
                        icon: const Icon(Icons.content_copy, size: 18),
                      ),
                      IconButton(
                        key: ValueKey('pdf-calc-${item.id}'),
                        tooltip: 'Export PDF',
                        visualDensity: VisualDensity.compact,
                        onPressed: onExportPdf,
                        icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                      ),
                      IconButton(
                        key: ValueKey('delete-calc-${item.id}'),
                        tooltip: 'Delete calculation',
                        visualDensity: VisualDensity.compact,
                        onPressed: onDelete,
                        icon: Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: scheme.error,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalculationDetailView extends ConsumerWidget {
  const _CalculationDetailView({
    required this.calculationId,
    required this.formatDimensions,
    required this.onLoadInCalculator,
  });

  final String calculationId;
  final String Function(SavedCalculationModel) formatDimensions;
  final ValueChanged<SavedCalculationModel> onLoadInCalculator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final recordAsync = ref.watch(calculationByIdProvider(calculationId));

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Calculation Detail')),
      body: recordAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading detail: $err')),
        data: (item) {
          if (item == null) {
            return const Center(child: Text('Calculation not found.'));
          }

          final shape =
              ref.read(shapeRepositoryProvider).getByType(item.shapeType);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MetrologyStatusPill(
                      label: shape.name,
                      backgroundColor: metrology.primaryFixed,
                      foregroundColor: metrology.onPrimaryFixed,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.title,
                      style: AppTextStyles.headlineSm(scheme.onPrimary),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppFormatters.formatWeightKg(item.totalWeightKg),
                      style: AppTextStyles.numericDisplay(scheme.onPrimary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: metrology.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  border: Border.all(color: metrology.calibratedBorder),
                ),
                child: Column(
                  children: [
                    _DetailLine(label: 'Material', value: item.materialName),
                    _DetailLine(
                      label: 'Density',
                      value: AppFormatters.formatDensity(item.densityKgPerM3),
                    ),
                    _DetailLine(
                      label: 'Dimensions',
                      value: formatDimensions(item),
                    ),
                    _DetailLine(
                      label: 'Length × Quantity',
                      value:
                          '${AppFormatters.formatNumber(item.lengthMeters)} m × ${item.quantity}',
                    ),
                    _DetailLine(
                      label: 'Cross-Section Area',
                      value:
                          '${AppFormatters.formatNumber(item.crossSectionAreaMm2)} mm²',
                    ),
                    _DetailLine(
                      label: 'Unit Weight',
                      value:
                          '${AppFormatters.formatNumber(item.unitWeightKgPerM)} kg/m',
                    ),
                    _DetailLine(
                      label: 'Weight per Piece',
                      value: AppFormatters.formatWeightKg(item.pieceWeightKg),
                      showDivider: item.totalPrice != null,
                    ),
                    if (item.totalPrice != null)
                      _DetailLine(
                        label: 'Total Price',
                        value: AppFormatters.formatCurrency(
                          item.totalPrice!,
                          symbol: '₹',
                        ),
                        showDivider: false,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => onLoadInCalculator(item),
                icon: const Icon(Icons.replay),
                label: const Text('Load in Calculator'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('btn-duplicate-history-item'),
                      onPressed: () async {
                        await ref
                            .read(historyActionsProvider)
                            .duplicateCalculation(item);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Calculation duplicated in history.'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.copy_all_outlined, size: 18),
                      label: const Text('Duplicate'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('btn-rename-history-item'),
                      onPressed: () async {
                        final controller =
                            TextEditingController(text: item.title);
                        final updated = await showDialog<String>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Rename Calculation'),
                            content: TextField(
                              controller: controller,
                              decoration: const InputDecoration(
                                labelText: 'Calculation Name',
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(),
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                onPressed: () =>
                                    Navigator.of(ctx).pop(controller.text),
                                child: const Text('Save'),
                              ),
                            ],
                          ),
                        );
                        controller.dispose();
                        if (updated == null || updated.trim().isEmpty) return;
                        await ref
                            .read(historyActionsProvider)
                            .renameCalculation(item, updated);
                      },
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Rename'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () {
                  ref
                      .read(reportDraftProvider.notifier)
                      .loadFromSavedCalculation(item);
                  context.push(AppRoutes.reportPreview);
                },
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: const Text('Export PDF Report'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  await ref
                      .read(historyActionsProvider)
                      .deleteCalculation(item.id);
                  if (!context.mounted) return;
                  context.pop();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: scheme.error,
                  side: BorderSide(color: scheme.error),
                ),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete Record'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  final String label;
  final String value;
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
                  style: AppTextStyles.numericTable(scheme.onSurface),
                  overflow: TextOverflow.ellipsis,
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
