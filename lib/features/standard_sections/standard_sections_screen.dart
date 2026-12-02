import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/metrology_badge.dart';
import '../../data/models/metal_shape_model.dart';
import '../../data/models/standard_section_model.dart';
import '../../shared/widgets/shape_schematic_icon.dart';
import '../calculator/providers/calculator_provider.dart';
import 'providers/standard_sections_provider.dart';

class StandardSectionsScreen extends ConsumerStatefulWidget {
  const StandardSectionsScreen({super.key});

  @override
  ConsumerState<StandardSectionsScreen> createState() =>
      _StandardSectionsScreenState();
}

class _StandardSectionsScreenState
    extends ConsumerState<StandardSectionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  StandardSectionFamily _selectedFamily = StandardSectionFamily.ismb;
  String _searchQuery = '';
  bool _sortMassDescending = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<StandardSectionModel> _filteredSections(
    List<StandardSectionModel> all,
  ) {
    final q = _searchQuery.trim().toLowerCase();
    final items = all.where((s) {
      if (s.family != _selectedFamily) return false;
      if (q.isEmpty) return true;
      return s.designation.toLowerCase().contains(q) ||
          s.dimensionsSummary.toLowerCase().contains(q) ||
          s.note.toLowerCase().contains(q);
    }).toList();

    items.sort((a, b) => _sortMassDescending
        ? b.unitWeightKgPerM.compareTo(a.unitWeightKgPerM)
        : a.unitWeightKgPerM.compareTo(b.unitWeightKgPerM));
    return items;
  }

  MetalShapeType _shapeTypeForFamily(StandardSectionFamily family) {
    return switch (family) {
      StandardSectionFamily.ismb => MetalShapeType.iBeam,
      StandardSectionFamily.ishb => MetalShapeType.hBeam,
      StandardSectionFamily.ismc => MetalShapeType.cChannel,
      StandardSectionFamily.isa => MetalShapeType.equalAngle,
      StandardSectionFamily.rhs => MetalShapeType.rectangularTube,
      StandardSectionFamily.shs => MetalShapeType.squareTube,
      StandardSectionFamily.chs => MetalShapeType.roundPipe,
      StandardSectionFamily.plate => MetalShapeType.metalPlate,
    };
  }

  void _useInCalculator(StandardSectionModel section) {
    ref.read(calculatorProvider.notifier).applyStandardSection(section);
    context.go(AppRoutes.calculate);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final allSections = ref.watch(allStandardSectionsProvider);
    final sections = _filteredSections(allSections);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Standard Section Catalogue'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: MetrologyStatusPill(
                label: 'IS 808:1989',
                backgroundColor: metrology.tertiaryFixed,
                foregroundColor: metrology.onTertiaryFixed,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // BIS Spec Strip
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: metrology.surfaceContainerLow,
            child: Row(
              children: [
                Icon(Icons.verified, size: 16, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Bureau of Indian Standards (IS 808) • Published Rolled Tolerances',
                    style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),

          // Family Horizontal Switcher
          Container(
            color: metrology.surfaceContainer,
            height: 54,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: StandardSectionFamily.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final family = StandardSectionFamily.values[index];
                final active = _selectedFamily == family;
                return ChoiceChip(
                  key: ValueKey('family-chip-${family.name}'),
                  label: Text(
                    family.label,
                    style: AppTextStyles.labelMd(
                      active ? scheme.onPrimary : scheme.onSurfaceVariant,
                    ),
                  ),
                  selected: active,
                  selectedColor: scheme.primary,
                  backgroundColor: metrology.surfaceContainerLowest,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _selectedFamily = family),
                );
              },
            ),
          ),

          // Search + Sort Row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText:
                        'Search designation (e.g. ISMB 300, ISMC 150, ISA 50)...',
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
                            _selectedFamily.label.toUpperCase(),
                            style: AppTextStyles.labelMd(scheme.onSurface),
                          ),
                          MetrologyStatusPill(
                            label: '${sections.length} SIZES',
                            backgroundColor: metrology.surfaceContainerHigh,
                            foregroundColor: scheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => setState(
                        () => _sortMassDescending = !_sortMassDescending,
                      ),
                      icon: Icon(
                        _sortMassDescending
                            ? Icons.arrow_downward
                            : Icons.arrow_upward,
                        size: 16,
                      ),
                      label: const Text('Sort by Mass'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Sections List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                // Family Cross-Section Reference Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: metrology.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    border: Border.all(color: metrology.calibratedBorder),
                  ),
                  child: Row(
                    children: [
                      ShapeSchematicIcon(
                        shapeType: _shapeTypeForFamily(_selectedFamily),
                        size: 56,
                        isSelected: true,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_selectedFamily.label} Cross-Section',
                              style: AppTextStyles.headlineSm(scheme.onSurface),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _selectedFamily.description,
                              style:
                                  AppTextStyles.bodySm(scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                if (sections.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        'No matching standard sections found.',
                        style: AppTextStyles.bodyMd(scheme.onSurfaceVariant),
                      ),
                    ),
                  )
                else
                  for (final section in sections) ...[
                    _StandardSectionCard(
                      section: section,
                      onUseInCalculator: () => _useInCalculator(section),
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StandardSectionCard extends StatelessWidget {
  const _StandardSectionCard({
    required this.section,
    required this.onUseInCalculator,
  });

  final StandardSectionModel section;
  final VoidCallback onUseInCalculator;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final isSingleThickness = section.shapeType == MetalShapeType.equalAngle ||
        section.shapeType == MetalShapeType.rectangularTube ||
        section.shapeType == MetalShapeType.squareTube ||
        section.shapeType == MetalShapeType.roundPipe ||
        section.shapeType == MetalShapeType.metalPlate;
    final thicknessLabel = isSingleThickness
        ? '${section.flangeOrLegThicknessMm} mm'
        : '${section.webThicknessMm} / ${section.flangeOrLegThicknessMm} mm';

    return Material(
      color: metrology.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        side: BorderSide(
          color: section.isPopular
              ? scheme.primary.withValues(alpha: 0.45)
              : metrology.calibratedBorder,
          width: section.isPopular ? 1.5 : 1,
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                          section.designation,
                          style: AppTextStyles.headlineSm(scheme.primary),
                        ),
                        if (section.isPopular)
                          MetrologyStatusPill(
                            label: 'POPULAR',
                            icon: Icons.star,
                            backgroundColor: metrology.primaryFixed,
                            foregroundColor: metrology.onPrimaryFixed,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: AppFormatters.formatNumber(
                            section.unitWeightKgPerM,
                            decimals: 1,
                          ),
                          style: AppTextStyles.headlineSm(scheme.primary),
                        ),
                        TextSpan(
                          text: ' kg/m',
                          style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: metrology.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppTheme.radiusDefault),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _SectionMetric(
                        label: 'DIMENSIONS',
                        value: section.dimensionsSummary,
                      ),
                    ),
                    Expanded(
                      child: _SectionMetric(
                        label: isSingleThickness ? 'THICKNESS' : 'tw / tf',
                        value: thicknessLabel,
                      ),
                    ),
                    _SectionMetric(
                      label: 'AREA (A)',
                      value: '${section.areaCm2} cm²',
                      alignEnd: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              section.note,
              style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
            ),
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: metrology.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppTheme.radiusDefault),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SectionMetric(
                      label: 'MOMENT OF INERTIA (Ixx)',
                      value: '${section.momentOfInertiaXCm4} cm⁴',
                    ),
                  ),
                  Expanded(
                    child: _SectionMetric(
                      label: 'ELASTIC MODULUS (Zxx)',
                      value: '${section.sectionModulusXCm3} cm³',
                      alignEnd: true,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              key: ValueKey('use-section-${section.id}'),
              onPressed: onUseInCalculator,
              icon: const Icon(Icons.calculate_outlined, size: 18),
              label: const Text('Use in Calculator (Auto-Fill)'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionMetric extends StatelessWidget {
  const _SectionMetric({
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
        Text(label, style: AppTextStyles.labelSm(scheme.onSurfaceVariant)),
        const SizedBox(height: 2),
        Text(value, style: AppTextStyles.numericTable(scheme.onSurface)),
      ],
    );
  }
}
