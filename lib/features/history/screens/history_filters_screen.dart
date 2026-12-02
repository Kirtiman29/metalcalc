import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/metrology_badge.dart';
import '../../../shared/widgets/shape_schematic_icon.dart';
import '../../materials/providers/materials_provider.dart';
import '../../shapes/providers/shape_selection_provider.dart';
import '../providers/history_filter_provider.dart';
import '../providers/history_provider.dart';

/// Advanced History Filters screen matching Stitch UI `history_filters`.
class HistoryFiltersScreen extends ConsumerStatefulWidget {
  const HistoryFiltersScreen({super.key});

  @override
  ConsumerState<HistoryFiltersScreen> createState() =>
      _HistoryFiltersScreenState();
}

class _HistoryFiltersScreenState extends ConsumerState<HistoryFiltersScreen> {
  final TextEditingController _minWeightController = TextEditingController();
  final TextEditingController _maxWeightController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final filter = ref.read(historyFilterProvider);
    if (filter.minWeightKg != null) {
      _minWeightController.text = filter.minWeightKg!.toStringAsFixed(0);
    }
    if (filter.maxWeightKg != null) {
      _maxWeightController.text = filter.maxWeightKg!.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _minWeightController.dispose();
    _maxWeightController.dispose();
    super.dispose();
  }

  void _syncWeightRange() {
    final minKg = double.tryParse(_minWeightController.text.trim());
    final maxKg = double.tryParse(_maxWeightController.text.trim());
    ref.read(historyFilterProvider.notifier).setWeightRange(
          minKg: minKg,
          maxKg: maxKg,
        );
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final filter = ref.read(historyFilterProvider);
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: (isFrom ? filter.fromDate : filter.toDate) ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1),
    );
    if (picked == null) return;
    ref.read(historyFilterProvider.notifier).setCustomRange(
          fromDate: isFrom ? picked : filter.fromDate,
          toDate: isFrom ? filter.toDate : picked,
        );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final filter = ref.watch(historyFilterProvider);
    final notifier = ref.read(historyFilterProvider.notifier);
    final allShapes = ref.watch(allShapesProvider);
    final materials =
        ref.watch(materialsListProvider).asData?.value ?? const [];
    final allHistory =
        ref.watch(calculationHistoryProvider).asData?.value ?? const [];
    final matchCount = allHistory.where((item) => filter.matches(item)).length;
    final df = DateFormat('dd MMM yyyy');

    return Scaffold(
      appBar: AppBar(
        title: const Text('History Filters'),
        actions: [
          TextButton(
            key: const Key('btn-reset-history-filters'),
            onPressed: () {
              _minWeightController.clear();
              _maxWeightController.clear();
              notifier.resetAll();
            },
            child: const Text('Reset All'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                MetrologyStatusPill(
                  label: 'FILTER SAVED LOGS',
                  foregroundColor: scheme.tertiary,
                ),
                Text(
                  '$matchCount matching logs',
                  style: AppTextStyles.labelMd(scheme.primary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 1. Date Range
          Text(
            'DATE RANGE',
            style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: HistoryDatePreset.values.map((preset) {
              return ChoiceChip(
                label: Text(preset.label),
                selected: filter.datePreset == preset,
                onSelected: (_) => notifier.setDatePreset(preset),
              );
            }).toList(),
          ),
          if (filter.datePreset == HistoryDatePreset.custom) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickDate(isFrom: true),
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text(
                      filter.fromDate != null
                          ? 'From: ${df.format(filter.fromDate!)}'
                          : 'From Date',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickDate(isFrom: false),
                    icon: const Icon(Icons.event, size: 16),
                    label: Text(
                      filter.toDate != null
                          ? 'To: ${df.format(filter.toDate!)}'
                          : 'To Date',
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),

          // 2. Structural Cross Sections Multi-Select Grid
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'FILTER BY SHAPE',
                  style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${filter.selectedShapeTypes.length} Selected',
                style: AppTextStyles.labelSm(scheme.primary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Builder(
            builder: (context) {
              final scale =
                  (MediaQuery.textScalerOf(context).scale(12) / 12.0)
                      .clamp(1.0, 1.5);
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: allShapes.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  mainAxisExtent: 86 * scale,
                ),
            itemBuilder: (context, index) {
              final shape = allShapes[index];
              final selected = filter.selectedShapeTypes.contains(shape.type);
              return InkWell(
                key: Key('filter-shape-${shape.type.name}'),
                borderRadius: BorderRadius.circular(12),
                onTap: () => notifier.toggleShapeType(shape.type),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: selected
                        ? scheme.primary
                        : metrology.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          selected ? scheme.primary : metrology.calibratedBorder,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ShapeSchematicIcon(
                        shapeType: shape.type,
                        size: 30,
                        isSelected: selected,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        shape.name.split('(').first.trim(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.labelSm(
                          selected ? scheme.onPrimary : scheme.onSurface,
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
          const SizedBox(height: 18),

          // 3. Alloy Filter
          Text(
            'ALLOY CLASSIFICATION',
            style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: materials.take(10).map((mat) {
              final selected = filter.selectedMaterialIds.contains(mat.id);
              return FilterChip(
                label: Text(mat.name.split('(').first.trim()),
                selected: selected,
                onSelected: (_) => notifier.toggleMaterialId(mat.id),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),

          // 4. Weight Range & Valuation Filter
          Text(
            'MASS & VALUATION RANGE',
            style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('filter-min-weight'),
                  controller: _minWeightController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Min Weight (kg)',
                    isDense: true,
                  ),
                  onChanged: (_) => _syncWeightRange(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  key: const Key('filter-max-weight'),
                  controller: _maxWeightController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Max Weight (kg)',
                    isDense: true,
                  ),
                  onChanged: (_) => _syncWeightRange(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Only records with INR valuation',
                  style: AppTextStyles.bodyMd(scheme.onSurface),
                ),
              ),
              Switch(
                value: filter.onlyWithValuation,
                onChanged: (v) => notifier.setOnlyWithValuation(v),
              ),
            ],
          ),
          const SizedBox(height: 20),

          ElevatedButton.icon(
            key: const Key('btn-apply-history-filters'),
            onPressed: () => context.pop(),
            icon: const Icon(Icons.check),
            label: Text('Apply Filters ($matchCount matches)'),
          ),
        ],
      ),
    );
  }
}
