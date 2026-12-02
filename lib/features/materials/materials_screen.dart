import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/metrology_badge.dart';
import '../../data/models/metal_material_model.dart';
import 'providers/materials_provider.dart';
import 'screens/custom_material_form_screen.dart';

enum MaterialsViewMode { list, selector, addEdit, detail }

class MaterialsScreen extends ConsumerStatefulWidget {
  const MaterialsScreen({
    this.mode = MaterialsViewMode.list,
    this.materialId,
    super.key,
  });

  final MaterialsViewMode mode;
  final String? materialId;

  @override
  ConsumerState<MaterialsScreen> createState() => _MaterialsScreenState();
}

class _MaterialsScreenState extends ConsumerState<MaterialsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<MetalMaterialModel> _filterMaterials(List<MetalMaterialModel> items) {
    final q = _searchQuery.trim().toLowerCase();
    return items.where((item) {
      final matchesCategory =
          _selectedCategory == 'All' || item.category == _selectedCategory;
      if (!matchesCategory) return false;
      if (q.isEmpty) return true;
      return item.name.toLowerCase().contains(q) ||
          item.gradeCode.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q);
    }).toList();
  }

  void _selectAndProceed(MetalMaterialModel material) {
    ref.read(selectedMaterialIdProvider.notifier).select(material.id);
    if (widget.mode == MaterialsViewMode.selector && context.canPop()) {
      context.pop(material);
    } else {
      context.go(AppRoutes.calculate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final materialsAsync = ref.watch(materialsListProvider);

    if (widget.mode == MaterialsViewMode.addEdit) {
      return CustomMaterialFormScreen(editMaterialId: widget.materialId);
    }

    if (widget.mode == MaterialsViewMode.detail) {
      return materialsAsync.when(
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (err, _) => Scaffold(
          appBar: AppBar(title: const Text('Material Details')),
          body: Center(child: Text('Error loading material: $err')),
        ),
        data: (materials) {
          final material = materials.firstWhere(
            (m) => m.id == widget.materialId,
            orElse: () => materials.first,
          );
          return _MaterialDetailView(
            material: material,
            onUseInCalculator: () => _selectAndProceed(material),
          );
        },
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final selectedId = ref.watch(selectedMaterialIdProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.mode == MaterialsViewMode.selector
              ? 'Alloy Selector'
              : 'Material Repository',
        ),
        actions: [
          IconButton(
            key: const Key('btn-add-custom-material'),
            tooltip: 'Add Custom Material',
            onPressed: () => context.push(AppRoutes.materialAdd),
            icon: const Icon(Icons.add_circle_outline),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: MetrologyStatusPill(
                label: 'ASTM / DIN / IS',
                backgroundColor: metrology.surfaceContainerHigh,
                foregroundColor: scheme.secondary,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.materialAdd),
        icon: const Icon(Icons.add),
        label: const Text('Add Custom'),
      ),
      body: materialsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Failed to load alloys: $err')),
        data: (materials) {
          final categories = <String>{
            'All',
            ...materials.map((m) => m.category),
          }.toList();
          final filtered = _filterMaterials(materials);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select an alloy to apply its calibrated density from the repository.',
                      style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _searchController,
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                      decoration: InputDecoration(
                        hintText: 'Search alloy name, grade, or category...',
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
                  ],
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    final isActive = _selectedCategory == cat;
                    return ChoiceChip(
                      label: Text(
                        cat,
                        style: AppTextStyles.labelMd(
                          isActive ? scheme.onPrimary : scheme.onSurfaceVariant,
                        ),
                      ),
                      selected: isActive,
                      selectedColor: scheme.primary,
                      backgroundColor: metrology.surfaceContainerHigh,
                      showCheckmark: false,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'No matching alloys found.',
                          style: AppTextStyles.bodyMd(scheme.onSurfaceVariant),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final material = filtered[index];
                          final isSelected = material.id == selectedId;
                          return _MaterialCard(
                            material: material,
                            isSelected: isSelected,
                            isSelectorMode:
                                widget.mode == MaterialsViewMode.selector,
                            onSelect: () => _selectAndProceed(material),
                            onInspect: () => context.push(
                              '/materials/${material.id}',
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MaterialCard extends StatelessWidget {
  const _MaterialCard({
    required this.material,
    required this.isSelected,
    required this.isSelectorMode,
    required this.onSelect,
    required this.onInspect,
  });

  final MetalMaterialModel material;
  final bool isSelected;
  final bool isSelectorMode;
  final VoidCallback onSelect;
  final VoidCallback onInspect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: metrology.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: isSelected ? scheme.primary : metrology.calibratedBorder,
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      material.name,
                      style: AppTextStyles.headlineSm(scheme.onSurface),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      material.gradeCode,
                      style: AppTextStyles.labelMd(scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                MetrologyStatusPill(
                  label: 'SELECTED',
                  icon: Icons.check_circle,
                  backgroundColor: metrology.primaryFixed,
                  foregroundColor: scheme.primary,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppTheme.radiusDefault),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _SpecCell(
                    label: 'DENSITY',
                    value: AppFormatters.formatDensity(material.densityKgPerM3),
                  ),
                ),
                Expanded(
                  child: _SpecCell(
                    label: 'CATEGORY',
                    value: material.category,
                  ),
                ),
                _SpecCell(
                  label: 'CUSTOM',
                  value: material.isCustom ? 'Yes' : 'No',
                  alignEnd: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  key: ValueKey('select-material-${material.id}'),
                  onPressed: onSelect,
                  icon: Icon(
                    isSelectorMode ? Icons.check_circle_outline : Icons.calculate_outlined,
                    size: 18,
                  ),
                  label: Text(
                    isSelectorMode ? 'Select Material' : 'Use in Calculator',
                  ),
                ),
              ),
              if (!isSelectorMode) ...[
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Material Details',
                  onPressed: onInspect,
                  icon: const Icon(Icons.info_outline),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _SpecCell extends StatelessWidget {
  const _SpecCell({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.numericTable(scheme.onSurface),
        ),
      ],
    );
  }
}

class _MaterialDetailView extends StatelessWidget {
  const _MaterialDetailView({
    required this.material,
    required this.onUseInCalculator,
  });

  final MetalMaterialModel material;
  final VoidCallback onUseInCalculator;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;

    return Scaffold(
      appBar: AppBar(title: Text(material.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: metrology.calibratedBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MetrologyStatusPill(label: material.category),
                const SizedBox(height: 8),
                Text(
                  material.name,
                  style: AppTextStyles.headlineMd(scheme.onSurface),
                ),
                Text(
                  material.gradeCode,
                  style: AppTextStyles.labelLg(scheme.secondary),
                ),
                const Divider(height: 24),
                _DetailRow(
                  label: 'Material',
                  value: material.name,
                ),
                _DetailRow(
                  label: 'Density',
                  value: AppFormatters.formatDensity(material.densityKgPerM3),
                ),
                _DetailRow(
                  label: 'Category',
                  value: material.category,
                ),
                _DetailRow(
                  label: 'Custom',
                  value: material.isCustom ? 'Yes' : 'No',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onUseInCalculator,
            icon: const Icon(Icons.calculate_outlined),
            label: const Text('Use in Calculator'),
          ),
          if (material.isCustom) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const Key('btn-edit-custom-material'),
              onPressed: () =>
                  context.push('${AppRoutes.materialAdd}?id=${material.id}'),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit or Delete Custom Alloy'),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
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
    );
  }
}
