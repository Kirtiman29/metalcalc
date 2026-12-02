import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/metrology_badge.dart';
import '../../settings/providers/preferences_provider.dart';

/// Controls PDF layout template and section visibility for generated reports.
class ReportConfigScreen extends ConsumerWidget {
  const ReportConfigScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final prefs = ref.watch(appPreferencesProvider);
    final notifier = ref.read(appPreferencesProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Report Configuration')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: metrology.calibratedBorder),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const MetrologyStatusPill(
                  label: 'PDF CONTENT & LAYOUT',
                  icon: Icons.tune,
                ),
                TextButton.icon(
                  onPressed: () => context.push(AppRoutes.companyProfile),
                  icon: const Icon(Icons.business_outlined, size: 18),
                  label: const Text('Edit Company'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'PDF LAYOUT STYLE',
            style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Material(
            color: metrology.surfaceContainerLowest,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              side: BorderSide(color: metrology.calibratedBorder),
            ),
            child: Column(
              children: [
                for (final layout in ReportPdfLayout.values) ...[
                  ListTile(
                    key: ValueKey('layout-${layout.name}'),
                    onTap: () => notifier.updateReportConfig(layout: layout),
                    leading: Icon(
                      prefs.reportLayout == layout
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: prefs.reportLayout == layout
                          ? scheme.primary
                          : scheme.outline,
                    ),
                    title: Text(layout.label),
                    subtitle: Text(layout.description),
                  ),
                  if (layout != ReportPdfLayout.values.last)
                    Divider(height: 1, color: metrology.calibratedBorder),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'INCLUDED SECTIONS',
            style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Material(
            color: metrology.surfaceContainerLowest,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              side: BorderSide(color: metrology.calibratedBorder),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  key: const ValueKey('switch-include-company'),
                  title: const Text('Include Company Details'),
                  subtitle: Text(
                    prefs.companyName.isEmpty
                        ? 'Configure Company Profile to show letterhead'
                        : prefs.companyName,
                  ),
                  value: prefs.reportIncludeCompanyDetails,
                  onChanged: (v) =>
                      notifier.updateReportConfig(includeCompanyDetails: v),
                ),
                Divider(height: 1, color: metrology.calibratedBorder),
                SwitchListTile(
                  key: const ValueKey('switch-include-formula'),
                  title: const Text('Include Engineering Formula'),
                  subtitle: const Text('Show W = A × L × ρ × 10⁻⁶ specification'),
                  value: prefs.reportIncludeFormula,
                  onChanged: (v) =>
                      notifier.updateReportConfig(includeFormula: v),
                ),
                Divider(height: 1, color: metrology.calibratedBorder),
                SwitchListTile(
                  key: const ValueKey('switch-include-dimensions'),
                  title: const Text('Include Cross-Section Dimensions'),
                  subtitle: const Text('Show mm dimensions column in schedule'),
                  value: prefs.reportIncludeDimensions,
                  onChanged: (v) =>
                      notifier.updateReportConfig(includeDimensions: v),
                ),
                Divider(height: 1, color: metrology.calibratedBorder),
                SwitchListTile(
                  key: const ValueKey('switch-include-material'),
                  title: const Text('Include Material & Density'),
                  subtitle: const Text('Display alloy grade and kg/m³ density'),
                  value: prefs.reportIncludeMaterialDetails,
                  onChanged: (v) =>
                      notifier.updateReportConfig(includeMaterialDetails: v),
                ),
                Divider(height: 1, color: metrology.calibratedBorder),
                SwitchListTile(
                  key: const ValueKey('switch-include-gst'),
                  title: const Text('Include Pricing & GST Valuation'),
                  subtitle: const Text('Show cost columns and total valuation box'),
                  value: prefs.reportIncludeGst,
                  onChanged: (v) => notifier.updateReportConfig(includeGst: v),
                ),
                Divider(height: 1, color: metrology.calibratedBorder),
                SwitchListTile(
                  key: const ValueKey('switch-include-notes'),
                  title: const Text('Include Notes & Calibration Footer'),
                  subtitle: const Text('Print remarks and engineering disclaimer'),
                  value: prefs.reportIncludeNotes,
                  onChanged: (v) =>
                      notifier.updateReportConfig(includeNotes: v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
