import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/metrology_badge.dart';
import '../../../data/database/database_provider.dart';
import '../../../data/repositories/material_repository.dart';
import '../../history/providers/history_provider.dart';
import '../../materials/providers/materials_provider.dart';
import '../services/data_backup_service.dart';

/// Local SQLite backup, restore, and vault maintenance screen.
class DataManagementScreen extends ConsumerWidget {
  const DataManagementScreen({super.key});

  Future<void> _exportJsonBackup(BuildContext context, WidgetRef ref) async {
    final materials = await ref.read(materialRepositoryProvider).getAllMaterials();
    final calculations =
        await ref.read(calculationRepositoryProvider).getAllCalculations();

    final jsonText = DataBackupService.encodeBackupJson(
      materials: materials,
      calculations: calculations,
    );

    try {
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/metalcalc_backup_${DateTime.now().millisecondsSinceEpoch}.json',
      );
      await file.writeAsString(jsonText);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: 'MetalCalc Local Data Backup',
        ),
      );
      return;
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: jsonText));
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Backup JSON Ready'),
          content: SingleChildScrollView(
            child: SelectableText(
              jsonText,
              style: AppTextStyles.labelSm(
                Theme.of(ctx).colorScheme.onSurface,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _importJsonBackup(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final submitted = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Import JSON Backup'),
        content: TextField(
          key: const Key('backup-import-textfield'),
          controller: controller,
          maxLines: 7,
          decoration: const InputDecoration(
            hintText: 'Paste exported metalcalc_backup_v1 JSON here...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('btn-confirm-import-backup'),
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (submitted == null || submitted.isEmpty) return;

    try {
      final res = await DataBackupService.importBackupJson(
        submitted,
        materialRepo: ref.read(materialRepositoryProvider),
        calcRepo: ref.read(calculationRepositoryProvider),
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Restored ${res.materialsRestored} custom alloys & ${res.calculationsRestored} calculations.',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid backup JSON: $e')),
      );
    }
  }

  Future<void> _restoreDefaultAlloys(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore 20 Default Alloys'),
        content: const Text(
          'Re-seeds all 20 built-in industrial alloys and default densities into your SQLite vault. Saved calculations and custom materials stay untouched.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final repo = ref.read(materialRepositoryProvider);
    for (final m in DefaultMaterialRepository.seedMaterials) {
      await repo.saveMaterial(m);
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('20 default alloys restored to SQLite vault.'),
      ),
    );
  }

  Future<void> _clearAllHistory(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All History'),
        content: const Text(
          'Permanently delete every saved calculation from local SQLite storage? Export a JSON backup first if needed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('btn-confirm-clear-history'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await ref.read(appDatabaseProvider).calculationDao.clearAllCalculations();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Calculation history cleared.')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final materials =
        ref.watch(materialsListProvider).asData?.value ?? const [];
    final history =
        ref.watch(calculationHistoryProvider).asData?.value ?? const [];
    final customCount = materials.where((m) => m.isCustom).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Data Management')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Vault Telemetry Summary
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: metrology.calibratedBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'LOCAL SQLITE VAULT',
                        style: AppTextStyles.labelSm(scheme.primary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: MetrologyStatusPill(
                        label: 'OFFLINE PERSISTENCE',
                        foregroundColor: scheme.tertiary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _VaultStat(
                        label: 'Saved Logs',
                        value: '${history.length}',
                      ),
                    ),
                    Expanded(
                      child: _VaultStat(
                        label: 'Total Alloys',
                        value: '${materials.length}',
                      ),
                    ),
                    Expanded(
                      child: _VaultStat(
                        label: 'Custom Alloys',
                        value: '$customCount',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'BACKUP & RESTORE',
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
                  key: const Key('tile-export-backup'),
                  leading: Icon(Icons.file_download, color: scheme.primary),
                  title: const Text('Export JSON Backup'),
                  subtitle: const Text(
                    'Share or copy saved calculations & custom alloys',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _exportJsonBackup(context, ref),
                ),
                const Divider(height: 1),
                ListTile(
                  key: const Key('tile-import-backup'),
                  leading: Icon(Icons.file_upload, color: scheme.secondary),
                  title: const Text('Import JSON Backup'),
                  subtitle: const Text(
                    'Restore custom alloys & saved calculations from JSON',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _importJsonBackup(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'MAINTENANCE',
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
                  key: const Key('tile-restore-defaults'),
                  leading: Icon(Icons.restore, color: scheme.tertiary),
                  title: const Text('Restore 20 Default Alloys'),
                  subtitle: const Text('Re-sync standard metal densities'),
                  onTap: () => _restoreDefaultAlloys(context, ref),
                ),
                const Divider(height: 1),
                ListTile(
                  key: const Key('tile-clear-history'),
                  leading: Icon(Icons.delete_sweep, color: scheme.error),
                  title: Text(
                    'Clear Calculation History',
                    style: TextStyle(color: scheme.error),
                  ),
                  subtitle: const Text('Removes all saved history records'),
                  onTap: () => _clearAllHistory(context, ref),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VaultStat extends StatelessWidget {
  const _VaultStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: AppTextStyles.numericDisplay(scheme.onSurface)),
        Text(label, style: AppTextStyles.labelSm(scheme.onSurfaceVariant)),
      ],
    );
  }
}
