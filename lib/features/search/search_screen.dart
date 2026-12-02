import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/metrology_badge.dart';
import '../../data/models/metal_material_model.dart';
import '../../data/models/metal_shape_model.dart';
import '../../data/models/saved_calculation_model.dart';
import '../../data/models/standard_section_model.dart';
import '../../shared/widgets/shape_schematic_icon.dart';
import '../calculator/models/shape_calculation_spec.dart';
import '../calculator/providers/calculator_provider.dart';
import '../history/providers/history_provider.dart';
import '../materials/providers/materials_provider.dart';
import '../settings/providers/preferences_provider.dart';
import '../shapes/providers/shape_selection_provider.dart';
import '../standard_sections/providers/standard_sections_provider.dart';

enum _SearchFilter {
  all('All'),
  shapes('Shapes'),
  materials('Materials'),
  sections('IS Sections'),
  history('History');

  const _SearchFilter(this.label);
  final String label;
}

/// Unified offline Global Search across all 20 Shapes, 20+ Alloys,
/// IS 808 Standard Sections, and Saved Calculation History.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';
  _SearchFilter _filter = _SearchFilter.all;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyQuery(String q) {
    _controller.value = TextEditingValue(
      text: q,
      selection: TextSelection.collapsed(offset: q.length),
    );
    setState(() => _query = q);
  }

  void _recordSearchIfNeeded() {
    if (_query.trim().isNotEmpty) {
      ref.read(appPreferencesProvider.notifier).addRecentSearch(_query);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final prefsState = ref.watch(appPreferencesProvider);

    final allShapes = ref.watch(allShapesProvider);
    final allSections = ref.watch(allStandardSectionsProvider);
    final materials =
        ref.watch(materialsListProvider).asData?.value ?? const [];
    final history =
        ref.watch(calculationHistoryProvider).asData?.value ?? const [];

    final q = _query.trim().toLowerCase();

    final matchedShapes = (_filter == _SearchFilter.all ||
            _filter == _SearchFilter.shapes)
        ? allShapes.where((s) {
            if (q.isEmpty) return _filter == _SearchFilter.shapes;
            return s.name.toLowerCase().contains(q) ||
                s.description.toLowerCase().contains(q) ||
                s.standardRef.toLowerCase().contains(q) ||
                s.category.label.toLowerCase().contains(q);
          }).toList()
        : const <MetalShapeModel>[];

    final matchedMaterials = (_filter == _SearchFilter.all ||
            _filter == _SearchFilter.materials)
        ? materials.where((m) {
            if (q.isEmpty) return _filter == _SearchFilter.materials;
            return m.name.toLowerCase().contains(q) ||
                m.gradeCode.toLowerCase().contains(q) ||
                m.category.toLowerCase().contains(q);
          }).toList()
        : const <MetalMaterialModel>[];

    final matchedSections = (_filter == _SearchFilter.all ||
            _filter == _SearchFilter.sections)
        ? allSections.where((sec) {
            if (q.isEmpty) return _filter == _SearchFilter.sections;
            return sec.designation.toLowerCase().contains(q) ||
                sec.family.label.toLowerCase().contains(q) ||
                sec.note.toLowerCase().contains(q);
          }).toList()
        : const <StandardSectionModel>[];

    final matchedHistory = (_filter == _SearchFilter.all ||
            _filter == _SearchFilter.history)
        ? history.where((h) {
            if (q.isEmpty) return _filter == _SearchFilter.history;
            return h.title.toLowerCase().contains(q) ||
                h.materialName.toLowerCase().contains(q);
          }).toList()
        : const <SavedCalculationModel>[];

    final showDiscovery = q.isEmpty && _filter == _SearchFilter.all;
    final hasAnyResult = matchedShapes.isNotEmpty ||
        matchedMaterials.isNotEmpty ||
        matchedSections.isNotEmpty ||
        matchedHistory.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Active Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: Container(
                decoration: BoxDecoration(
                  color: metrology.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: metrology.calibratedBorder),
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Back',
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    Expanded(
                      child: TextField(
                        key: const Key('global-search-input'),
                        controller: _controller,
                        autofocus: true,
                        decoration: const InputDecoration(
                          hintText: 'Search alloys, shapes, ISMB, logs...',
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        onChanged: (v) => setState(() => _query = v),
                        onSubmitted: (_) => _recordSearchIfNeeded(),
                      ),
                    ),
                    if (_query.isNotEmpty)
                      IconButton(
                        tooltip: 'Clear',
                        onPressed: () => _applyQuery(''),
                        icon: const Icon(Icons.close, size: 19),
                      ),
                  ],
                ),
              ),
            ),

            // Category Filter Chips
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _SearchFilter.values.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final f = _SearchFilter.values[index];
                  final active = _filter == f;
                  return ChoiceChip(
                    label: Text(
                      f.label,
                      style: AppTextStyles.labelMd(
                        active ? scheme.onPrimary : scheme.onSurfaceVariant,
                      ),
                    ),
                    selected: active,
                    selectedColor: scheme.primary,
                    backgroundColor: metrology.surfaceContainerHigh,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _filter = f),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),

            // Search Results or Discovery View
            Expanded(
              child: showDiscovery
                  ? _buildDiscoveryView(
                      context,
                      prefsState.recentSearches,
                    )
                  : !hasAnyResult
                      ? _buildEmptyState(context)
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                          children: [
                            if (matchedShapes.isNotEmpty) ...[
                              _SectionHeader(
                                title: 'SHAPES',
                                count: matchedShapes.length,
                              ),
                              const SizedBox(height: 8),
                              ...matchedShapes.map(
                                (shape) => _ShapeResultCard(
                                  shape: shape,
                                  onTap: () {
                                    _recordSearchIfNeeded();
                                    ref
                                        .read(selectedShapeTypeProvider.notifier)
                                        .select(shape.type);
                                    context.go(
                                      '${AppRoutes.calculate}?shape=${shape.type.name}',
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            if (matchedMaterials.isNotEmpty) ...[
                              _SectionHeader(
                                title: 'MATERIALS',
                                count: matchedMaterials.length,
                              ),
                              const SizedBox(height: 8),
                              ...matchedMaterials.map(
                                (mat) => _MaterialResultCard(
                                  material: mat,
                                  onSelect: () {
                                    _recordSearchIfNeeded();
                                    ref
                                        .read(
                                          selectedMaterialIdProvider.notifier,
                                        )
                                        .select(mat.id);
                                    context.go(AppRoutes.calculate);
                                  },
                                  onInspect: () {
                                    _recordSearchIfNeeded();
                                    context.push('/materials/${mat.id}');
                                  },
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            if (matchedSections.isNotEmpty) ...[
                              _SectionHeader(
                                title: 'STANDARD SECTIONS (IS 808)',
                                count: matchedSections.length,
                              ),
                              const SizedBox(height: 8),
                              ...matchedSections.map(
                                (sec) => _SectionResultCard(
                                  section: sec,
                                  onTap: () {
                                    _recordSearchIfNeeded();
                                    ref
                                        .read(calculatorProvider.notifier)
                                        .applyStandardSection(sec);
                                    context.go(AppRoutes.calculate);
                                  },
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            if (matchedHistory.isNotEmpty) ...[
                              _SectionHeader(
                                title: 'SAVED HISTORY',
                                count: matchedHistory.length,
                              ),
                              const SizedBox(height: 8),
                              ...matchedHistory.map(
                                (record) => _HistoryResultCard(
                                  record: record,
                                  onTap: () {
                                    _recordSearchIfNeeded();
                                    context.push('/history/${record.id}');
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscoveryView(BuildContext context, List<String> recentSearches) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;

    const suggestions = [
      (title: 'SS 304', subtitle: 'Austenitic 7,930 kg/m³', query: 'SS 304'),
      (title: 'Round Pipe', subtitle: 'OD × WT × L', query: 'Round Pipe'),
      (title: 'ISMB 200', subtitle: 'IS 808 Beam 25.4 kg/m', query: 'ISMB 200'),
      (title: 'Al 6061', subtitle: 'Non-Ferrous 2,700', query: '6061'),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
      children: [
        if (recentSearches.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'RECENT SEARCHES',
                  style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: () => ref
                    .read(appPreferencesProvider.notifier)
                    .clearRecentSearches(),
                child: const Text('Clear all'),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: recentSearches.map((q) {
              return InputChip(
                avatar: const Icon(Icons.history, size: 16),
                label: Text(q),
                onPressed: () => _applyQuery(q),
                onDeleted: () => ref
                    .read(appPreferencesProvider.notifier)
                    .removeRecentSearch(q),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
        ],
        Text(
          'QUICK SUGGESTIONS',
          style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 10),
        Builder(
          builder: (context) {
            final scale =
                (MediaQuery.textScalerOf(context).scale(12) / 12.0).clamp(1.0, 1.5);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: suggestions.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                mainAxisExtent: 68 * scale,
              ),
              itemBuilder: (context, index) {
                final item = suggestions[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _applyQuery(item.query),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: metrology.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelLg(scheme.onSurface),
                        ),
                        Text(
                          item.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 42, color: scheme.outline),
            const SizedBox(height: 10),
            Text(
              'No matches found for "$_query"',
              textAlign: TextAlign.center,
              style: AppTextStyles.headlineSm(scheme.onSurface),
            ),
            const SizedBox(height: 4),
            Text(
              'Try searching shapes (Round Pipe), alloys (SS 304), or sections (ISMB 300).',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.labelSm(scheme.onSurfaceVariant)),
        Text('$count matches', style: AppTextStyles.labelSm(scheme.primary)),
      ],
    );
  }
}

class _ShapeResultCard extends StatelessWidget {
  const _ShapeResultCard({required this.shape, required this.onTap});

  final MetalShapeModel shape;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: metrology.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: metrology.calibratedBorder),
          ),
          child: Row(
            children: [
              ShapeSchematicIcon(shapeType: shape.type, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shape.name,
                      style: AppTextStyles.headlineSm(scheme.onSurface),
                    ),
                    Text(
                      '${shape.shortDimensionsTag} • ${shape.standardRef}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              FilledButton.tonal(
                onPressed: onTap,
                child: const Text('Calculate'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MaterialResultCard extends StatelessWidget {
  const _MaterialResultCard({
    required this.material,
    required this.onSelect,
    required this.onInspect,
  });

  final MetalMaterialModel material;
  final VoidCallback onSelect;
  final VoidCallback onInspect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onInspect,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: metrology.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: metrology.calibratedBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: metrology.tertiaryFixed,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.science_outlined, color: scheme.tertiary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      material.name,
                      style: AppTextStyles.bodyMd(scheme.onSurface).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${material.gradeCode} • ${AppFormatters.formatDensity(material.densityKgPerM3)}',
                      style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: onSelect,
                child: const Text('Use'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionResultCard extends StatelessWidget {
  const _SectionResultCard({required this.section, required this.onTap});

  final StandardSectionModel section;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: metrology.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: metrology.calibratedBorder),
          ),
          child: Row(
            children: [
              ShapeSchematicIcon(shapeType: section.shapeType, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          section.designation,
                          style: AppTextStyles.headlineSm(scheme.onSurface),
                        ),
                        const SizedBox(width: 8),
                        MetrologyStatusPill(label: section.standardRef),
                      ],
                    ),
                    Text(
                      '${section.dimensionsSummary} • ${AppFormatters.formatNumber(section.unitWeightKgPerM)} kg/m',
                      style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              FilledButton.tonal(
                onPressed: onTap,
                child: const Text('Load'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryResultCard extends StatelessWidget {
  const _HistoryResultCard({required this.record, required this.onTap});

  final SavedCalculationModel record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final dims = ShapeCalculationSpec.compactSummary(
      record.shapeType,
      record.dimensionsMm,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: metrology.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: metrology.calibratedBorder),
          ),
          child: Row(
            children: [
              ShapeSchematicIcon(shapeType: record.shapeType, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.title,
                      style: AppTextStyles.bodyMd(scheme.onSurface).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$dims • ${record.materialName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Text(
                AppFormatters.formatWeightKg(record.totalWeightKg),
                style: AppTextStyles.numericTable(scheme.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
