import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_logo_mark.dart';
import '../../core/widgets/metrology_badge.dart';
import '../history/providers/history_provider.dart';
import '../materials/providers/materials_provider.dart';
import 'providers/preferences_provider.dart';
import 'screens/data_management_screen.dart';
import 'screens/units_precision_screen.dart';
import 'theme_controller.dart';

enum SettingsViewMode {
  dashboard,
  unitsPrecision,
  appearanceDefaults,
  dataManagement,
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({
    this.mode = SettingsViewMode.dashboard,
    super.key,
  });

  final SettingsViewMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (mode == SettingsViewMode.unitsPrecision) {
      return const UnitsPrecisionScreen();
    }
    if (mode == SettingsViewMode.dataManagement) {
      return const DataManagementScreen();
    }
    if (mode == SettingsViewMode.appearanceDefaults) {
      return _buildAppearanceDefaults(context, ref);
    }
    return _buildDashboard(context, ref);
  }

  Widget _buildAppearanceDefaults(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final currentMode = ref.watch(themeModeProvider);
    final prefs = ref.watch(appPreferencesProvider);
    final notifier = ref.read(appPreferencesProvider.notifier);
    final materials =
        ref.watch(materialsListProvider).asData?.value ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Appearance & Defaults')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Text(
            'INTERFACE THEME & CONTRAST',
            style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text('Engineering Light'),
                  icon: Icon(Icons.light_mode_outlined),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text('High-Contrast'),
                  icon: Icon(Icons.dark_mode_outlined),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('System'),
                  icon: Icon(Icons.brightness_auto_outlined),
                ),
              ],
              selected: {currentMode},
              onSelectionChanged: (selection) {
                ref
                    .read(themeModeProvider.notifier)
                    .setThemeMode(selection.first);
              },
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'WORKSHOP DEFAULTS',
            style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: metrology.calibratedBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Default Currency',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'INR', label: Text('INR ₹')),
                      ButtonSegment(value: 'USD', label: Text('USD \$')),
                      ButtonSegment(value: 'EUR', label: Text('EUR €')),
                      ButtonSegment(value: 'GBP', label: Text('GBP £')),
                    ],
                    selected: {prefs.defaultCurrencyCode},
                    onSelectionChanged: (sel) =>
                        notifier.setCurrencyCode(sel.first),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Default Piece Quantity',
                            style: Theme.of(context).textTheme.titleSmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Pre-filled quantity in calculator',
                            style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      children: [
                        IconButton.filledTonal(
                          onPressed: prefs.defaultQuantity > 1
                              ? () => notifier.setDefaultQuantity(
                                    prefs.defaultQuantity - 1,
                                  )
                              : null,
                          icon: const Icon(Icons.remove, size: 18),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            '${prefs.defaultQuantity}',
                            style: AppTextStyles.numericTable(scheme.onSurface),
                          ),
                        ),
                        IconButton.filledTonal(
                          onPressed: () => notifier.setDefaultQuantity(
                            prefs.defaultQuantity + 1,
                          ),
                          icon: const Icon(Icons.add, size: 18),
                        ),
                      ],
                    ),
                  ],
                ),
                if (materials.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: materials.any(
                      (m) => m.id == prefs.defaultMaterialId,
                    )
                        ? prefs.defaultMaterialId
                        : materials.first.id,
                    decoration: const InputDecoration(
                      labelText: 'Default Alloy',
                    ),
                    items: materials
                        .map(
                          (m) => DropdownMenuItem(
                            value: m.id,
                            child: Text(
                              '${m.name} (${AppFormatters.formatDensity(m.densityKgPerM3)})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (id) {
                      if (id != null) notifier.setDefaultMaterialId(id);
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final prefs = ref.watch(appPreferencesProvider);
    final notifier = ref.read(appPreferencesProvider.notifier);
    final themeMode = ref.watch(themeModeProvider);
    final activeMaterial =
        ref.watch(selectedMaterialProvider).asData?.value;
    final materialsCount =
        ref.watch(materialsListProvider).asData?.value.length ?? 20;
    final historyCount =
        ref.watch(calculationHistoryProvider).asData?.value.length ?? 0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // Core Telemetry Header Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: metrology.surfaceContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppLogoMark(size: 40, borderRadius: 10),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'MetalCalc Core',
                              style: AppTextStyles.headlineSm(
                                scheme.onSurface,
                              ),
                            ),
                            MetrologyStatusPill(
                              label: AppConstants.coreVersion,
                              foregroundColor: scheme.primary,
                            ),
                            MetrologyStatusPill(
                              label: 'ISO 9001',
                              foregroundColor: scheme.tertiary,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Precision Metrology Engine Active',
                          style: AppTextStyles.bodySm(
                            scheme.onSurfaceVariant,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: metrology.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'LOCAL VAULT TELEMETRY',
                      style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                    ),
                    Text(
                      '$materialsCount Alloys • $historyCount Logs',
                      style: AppTextStyles.numericTable(scheme.onSurface),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Section 1: Calculation & Measurement
        Text(
          'CALCULATION & MEASUREMENT',
          style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        Material(
          color: metrology.surfaceContainerLowest,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: metrology.calibratedBorder),
          ),
          child: Column(
            children: [
              ListTile(
                key: const Key('tile-units-precision'),
                leading: Icon(Icons.straighten, color: scheme.primary),
                title: const Text('Units & Precision'),
                subtitle: Text(
                  '${prefs.activePreset.label} • ${prefs.decimalPrecision} Decimals',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.settingsUnits),
              ),
              const Divider(height: 1),
              ListTile(
                key: const Key('tile-default-alloy'),
                leading: Icon(Icons.category_outlined, color: scheme.secondary),
                title: const Text('Default Alloy Profile'),
                subtitle: Text(
                  activeMaterial != null
                      ? '${activeMaterial.name} (${AppFormatters.formatDensity(activeMaterial.densityKgPerM3)})'
                      : 'Mild Steel (7,850 kg/m³)',
                ),
                trailing: TextButton(
                  onPressed: () => context.push(AppRoutes.materialSelector),
                  child: const Text('Change'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Section 2: Commercial & Currencies
        Text(
          'COMMERCIAL & CURRENCIES',
          style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: metrology.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: metrology.calibratedBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Base Ledger Currency',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'INR', label: Text('INR ₹')),
                    ButtonSegment(value: 'USD', label: Text('USD \$')),
                    ButtonSegment(value: 'EUR', label: Text('EUR €')),
                    ButtonSegment(value: 'GBP', label: Text('GBP £')),
                  ],
                  selected: {prefs.defaultCurrencyCode},
                  onSelectionChanged: (sel) =>
                      notifier.setCurrencyCode(sel.first),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Default Tax / GST Rate',
                      style: Theme.of(context).textTheme.titleSmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${prefs.defaultTaxPercent.toStringAsFixed(0)}% Applied',
                    style: AppTextStyles.labelMd(scheme.primary),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [0.0, 5.0, 12.0, 18.0, 28.0].map((rate) {
                  return ChoiceChip(
                    label: Text('${rate.toStringAsFixed(0)}%'),
                    selected: (prefs.defaultTaxPercent - rate).abs() < 0.01,
                    onSelected: (_) => notifier.setDefaultTaxPercent(rate),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Section 3: Appearance, Data & Docs
        Text(
          'SYSTEM, DATA & DOCUMENTATION',
          style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        Material(
          color: metrology.surfaceContainerLowest,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: metrology.calibratedBorder),
          ),
          child: Column(
            children: [
              ListTile(
                key: const Key('tile-company-profile'),
                leading: Icon(Icons.business_outlined, color: scheme.primary),
                title: const Text('Company Profile'),
                subtitle: Text(
                  prefs.companyName.isEmpty
                      ? 'Optional GSTIN, address & PDF letterhead'
                      : prefs.companyName,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.companyProfile),
              ),
              const Divider(height: 1),
              ListTile(
                key: const Key('tile-report-config'),
                leading: Icon(Icons.tune, color: scheme.secondary),
                title: const Text('Report Configuration'),
                subtitle: Text('Layout: ${prefs.reportLayout.label}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.reportConfig),
              ),
              const Divider(height: 1),
              ListTile(
                key: const Key('tile-appearance-defaults'),
                leading: Icon(Icons.light_mode_outlined, color: scheme.primary),
                title: const Text('Appearance & Defaults'),
                subtitle: Text('Theme: ${themeMode.name.toUpperCase()}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.settingsAppearance),
              ),
              const Divider(height: 1),
              ListTile(
                key: const Key('tile-data-management'),
                leading: Icon(Icons.storage_outlined, color: scheme.tertiary),
                title: const Text('Data Management & Backup'),
                subtitle: const Text('Export/Import JSON backup, Clear logs'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.settingsData),
              ),
              const Divider(height: 1),
              ListTile(
                key: const Key('tile-setup-guide'),
                leading: Icon(Icons.architecture, color: scheme.secondary),
                title: const Text('Setup Guide'),
                subtitle: const Text('Re-run onboarding & shop defaults'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.onboarding),
              ),
              const Divider(height: 1),
              ListTile(
                key: const Key('tile-help-about'),
                leading: Icon(Icons.help_outline, color: scheme.primary),
                title: const Text('Help & About'),
                subtitle: const Text(
                  'Formulas, 20 alloy densities & tolerance disclaimer',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.help),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Zero Telemetry Compliance Footer
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 15, color: scheme.tertiary),
            const SizedBox(width: 6),
            Text(
              'ON-DEVICE PRECISION METROLOGY',
              style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
            ),
          ],
        ),
      ],
    );
  }
}
