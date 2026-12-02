import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/metrology_badge.dart';
import '../../data/models/metal_shape_model.dart';
import '../../shared/widgets/shape_schematic_icon.dart';
import 'providers/shape_selection_provider.dart';

enum _ShapeFilter {
  all('All'),
  popular('Popular Shapes'),
  bars('Bars'),
  pipesAndTubes('Pipes & Tubes'),
  platesAndSheets('Plates & Sheets'),
  structural('Structural Sections'),
  custom('Custom Shapes');

  const _ShapeFilter(this.label);
  final String label;
}

class ShapesScreen extends ConsumerStatefulWidget {
  const ShapesScreen({this.showCategoriesOnly = false, super.key});

  final bool showCategoriesOnly;

  @override
  ConsumerState<ShapesScreen> createState() => _ShapesScreenState();
}

class _ShapesScreenState extends ConsumerState<ShapesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  _ShapeFilter _activeFilter = _ShapeFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<MetalShapeModel> _filterShapes(List<MetalShapeModel> allShapes) {
    final q = _searchQuery.trim().toLowerCase();
    return allShapes.where((shape) {
      final matchesFilter = switch (_activeFilter) {
        _ShapeFilter.all => true,
        _ShapeFilter.popular => shape.isPopular,
        _ShapeFilter.bars => shape.category == ShapeCategory.bars,
        _ShapeFilter.pipesAndTubes =>
          shape.category == ShapeCategory.pipesAndTubes,
        _ShapeFilter.platesAndSheets =>
          shape.category == ShapeCategory.platesAndSheets,
        _ShapeFilter.structural =>
          shape.category == ShapeCategory.structuralSections,
        _ShapeFilter.custom => shape.category == ShapeCategory.custom,
      };
      if (!matchesFilter) return false;
      if (q.isEmpty) return true;
      return shape.name.toLowerCase().contains(q) ||
          shape.description.toLowerCase().contains(q) ||
          shape.standardRef.toLowerCase().contains(q) ||
          shape.category.label.toLowerCase().contains(q);
    }).toList();
  }

  void _onSelectShape(MetalShapeModel shape) {
    if (!shape.isSupportedInMvp) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${shape.name} will be enabled in Phase 2.6. Try Round Bar, Round Pipe, Square Tube, or Rectangular Plate.',
          ),
        ),
      );
      return;
    }
    ref.read(selectedShapeTypeProvider.notifier).select(shape.type);
    context.go('${AppRoutes.calculate}?shape=${shape.type.name}');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final allShapes = ref.watch(allShapesProvider);
    final selectedType = ref.watch(selectedShapeTypeProvider);
    final filteredShapes = _filterShapes(allShapes);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.showCategoriesOnly ? 'All Categories' : 'Select Metal Profile',
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: MetrologyStatusPill(
                label: '${allShapes.length} Standards',
                backgroundColor: metrology.secondaryFixed,
                foregroundColor: metrology.onSecondaryFixed,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose a calibrated cross-section to configure dimensions and calculate weight.',
                  style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: 'Search shape name, standard, or dimensions...',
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
              itemCount: _ShapeFilter.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = _ShapeFilter.values[index];
                final isActive = _activeFilter == filter;
                return ChoiceChip(
                  label: Text(
                    filter.label,
                    style: AppTextStyles.labelMd(
                      isActive ? scheme.onPrimary : scheme.onSurfaceVariant,
                    ),
                  ),
                  selected: isActive,
                  selectedColor: scheme.primary,
                  backgroundColor: metrology.surfaceContainerHigh,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _activeFilter = filter),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filteredShapes.isEmpty
                ? Center(
                    child: Text(
                      'No matching profiles found.',
                      style: AppTextStyles.bodyMd(scheme.onSurfaceVariant),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: filteredShapes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final shape = filteredShapes[index];
                      final isSelected = shape.type == selectedType;
                      return _ShapeSelectionCard(
                        shape: shape,
                        isSelected: isSelected,
                        onTap: () => _onSelectShape(shape),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ShapeSelectionCard extends StatelessWidget {
  const _ShapeSelectionCard({
    required this.shape,
    required this.isSelected,
    required this.onTap,
  });

  final MetalShapeModel shape;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;

    return Material(
      color: metrology.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: isSelected ? scheme.primary : metrology.calibratedBorder,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShapeSchematicIcon(
                shapeType: shape.type,
                size: 54,
                isSelected: isSelected,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            shape.name,
                            style: AppTextStyles.headlineSm(
                              isSelected ? scheme.primary : scheme.onSurface,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        MetrologyStatusPill(
                          label: shape.isSupportedInMvp ? 'READY' : 'SOON',
                          backgroundColor: shape.isSupportedInMvp
                              ? metrology.tertiaryFixed
                              : metrology.surfaceContainerHigh,
                          foregroundColor: shape.isSupportedInMvp
                              ? metrology.onTertiaryFixed
                              : scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: metrology.primaryFixed,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusSm),
                          ),
                          child: Text(
                            shape.shortDimensionsTag,
                            style: AppTextStyles.labelSm(
                              metrology.onPrimaryFixed,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            shape.category.label,
                            style: AppTextStyles.bodySm(
                              scheme.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      shape.formulaLabel,
                      style: AppTextStyles.numericTable(scheme.onSurface),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.verified_outlined,
                          size: 13,
                          color: scheme.tertiary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            shape.standardRef,
                            style: AppTextStyles.labelSm(
                              scheme.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                isSelected ? Icons.check_circle : Icons.chevron_right,
                color: isSelected ? scheme.primary : scheme.onSurfaceVariant,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
