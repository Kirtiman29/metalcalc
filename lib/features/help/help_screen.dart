import 'package:flutter/material.dart';

import '../../calculation_engine/unit_conversion/unit_converter.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_logo_mark.dart';
import '../../core/widgets/metrology_badge.dart';
import '../../data/repositories/material_repository.dart';

/// Engineering documentation, governing formulas, density table, and accuracy
/// disclaimer screen matching Stitch UI `help_about`.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;

    return Scaffold(
      appBar: AppBar(title: const Text('Help & About')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Hero App Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: metrology.calibratedBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const AppLogoMark(size: 54, borderRadius: 14),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MetrologyStatusPill(
                            label: 'READY ${AppConstants.coreVersion}',
                            foregroundColor: scheme.tertiary,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'MetalCalc Precision',
                            style: AppTextStyles.headlineSm(scheme.onSurface),
                          ),
                          Text(
                            'Industrial Metrology & Density Engine',
                            style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Icon(Icons.verified, size: 16, color: scheme.tertiary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Offline Core • Double-precision floating-point accuracy',
                        style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _TelemetryChip(label: 'SHAPES', value: '20'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _TelemetryChip(label: 'ALLOYS', value: '20+'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _TelemetryChip(label: 'NETWORK', value: '0 req/s'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Accordion 1: Quick Start Guide
          _HelpAccordionCard(
            icon: Icons.play_circle_outline,
            title: 'Quick Start Guide',
            initiallyExpanded: true,
            children: [
              const _StepTile(
                step: '1',
                title: 'Select Cross-Section Profile',
                detail:
                    'Choose from 20 metal shapes (bars, pipes, tubes, plates, sheets, angles, beams, rebar, rings, custom) or IS 808 tables.',
              ),
              const SizedBox(height: 8),
              const _StepTile(
                step: '2',
                title: 'Enter Calibrated Dimensions',
                detail:
                    'Use mm, cm, or inches. Built-in boundary guards block invalid geometry such as 2 × Wall Thickness ≥ OD.',
              ),
              const SizedBox(height: 8),
              const _StepTile(
                step: '3',
                title: 'Choose Alloy, Save & Export PDF',
                detail:
                    'Select any of the 20 standard alloys or custom vault densities, view step-by-step math, and share A4 PDF schedules.',
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Accordion 2: Governing Formulas
          _HelpAccordionCard(
            icon: Icons.functions,
            title: 'Governing Formulas & Math',
            children: const [
              _FormulaBlock(
                name: 'General Mass Equation',
                standard: 'SI CORE',
                formula: 'W (kg) = Area (mm²) × Length (m) × ρ (kg/m³) × 10⁻⁶',
              ),
              SizedBox(height: 8),
              _FormulaBlock(
                name: 'Round Bar & Deformed Rebar',
                standard: 'DIN 1013 / IS 1786',
                formula: 'A = (π / 4) × D²   (nominal steel ≈ D² / 162 kg/m)',
              ),
              SizedBox(height: 8),
              _FormulaBlock(
                name: 'Round Pipe & Annular Ring',
                standard: 'ASTM A53 / EN 10216',
                formula: 'A = (π / 4) × (OD² − ID²),  ID = OD − 2T',
              ),
              SizedBox(height: 8),
              _FormulaBlock(
                name: 'Square & Rectangular Hollow Tubes',
                standard: 'IS 4923 / ASTM A500',
                formula: 'A = (W × H) − ((W − 2T) × (H − 2T))',
              ),
              SizedBox(height: 8),
              _FormulaBlock(
                name: 'Circular Plate / Blank Disc',
                standard: 'ASME BLANK',
                formula: 'W (kg) = (π / 4) × D² × T (mm) × ρ (kg/m³) × 10⁻⁹',
              ),
              SizedBox(height: 8),
              _FormulaBlock(
                name: 'Hexagonal Bar (Across Flats s)',
                standard: 'DIN 1015',
                formula: 'A = (√3 / 2) × s² ≈ 0.866025 × s²',
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Accordion 3: Standard Alloy Densities Table
          _HelpAccordionCard(
            icon: Icons.table_chart_outlined,
            title: 'Standard Alloy Densities (20)',
            children: DefaultMaterialRepository.seedMaterials.map((m) {
              final lbIn3 = UnitConverter.kgPerM3ToDensity(
                m.densityKgPerM3,
                DensityUnit.lbPerIn3,
              );
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        m.name,
                        style: AppTextStyles.bodySm(scheme.onSurface),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${AppFormatters.formatNumber(m.densityKgPerM3, decimals: 0)} kg/m³ (${lbIn3.toStringAsFixed(3)} lb/in³)',
                      style: AppTextStyles.labelSm(scheme.primary),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          // Accordion 4: Calculation Accuracy & Tolerance Disclaimer
          _HelpAccordionCard(
            icon: Icons.gpp_maybe_outlined,
            title: 'Accuracy & Tolerance Disclaimer',
            children: [
              Text(
                '• Theoretical Weight: Calculated strictly from ideal sharp-corner or circular geometry using nominal alloy density.\n'
                '• Catalogue Mass (IS 808): Structural sections (ISMB, ISHB, ISMC, ISA) use published theoretical mass/m including rolled root fillets and flange tapers.\n'
                '• Custom Geometry: Custom Section outputs reflect user-supplied area and density.\n'
                '• Actual Shipment Weight: Mill rolling tolerances, surface scale, coatings, and alloy temper variations can cause physical weighbridge differences. Always verify mill test certificates prior to commercial settlement.',
                style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TelemetryChip extends StatelessWidget {
  const _TelemetryChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: metrology.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(label, style: AppTextStyles.labelSm(scheme.onSurfaceVariant)),
          const SizedBox(height: 2),
          Text(value, style: AppTextStyles.numericTable(scheme.primary)),
        ],
      ),
    );
  }
}

class _HelpAccordionCard extends StatelessWidget {
  const _HelpAccordionCard({
    required this.icon,
    required this.title,
    required this.children,
    this.initiallyExpanded = false,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;

    return Material(
      color: metrology.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: metrology.calibratedBorder),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          leading: Icon(icon, color: scheme.primary),
          title: Text(title, style: AppTextStyles.headlineSm(scheme.onSurface)),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.step,
    required this.title,
    required this.detail,
  });

  final String step;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: metrology.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: metrology.primaryFixed,
            child: Text(step, style: AppTextStyles.labelSm(scheme.primary)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMd(scheme.onSurface).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FormulaBlock extends StatelessWidget {
  const _FormulaBlock({
    required this.name,
    required this.standard,
    required this.formula,
  });

  final String name;
  final String standard;
  final String formula;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: metrology.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: AppTextStyles.bodyMd(scheme.onSurface).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(standard, style: AppTextStyles.labelSm(scheme.primary)),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              formula,
              style: AppTextStyles.numericTable(scheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
