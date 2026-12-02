import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/metrology_badge.dart';
import 'providers/batch_provider.dart';

/// Multi-item Bill of Materials / Batch Calculation list and creation hub.
class BatchCalculatorScreen extends ConsumerWidget {
  const BatchCalculatorScreen({super.key});

  Future<void> _showCreateBatchDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final result = await showDialog<
        ({String name, String customer, String notes})>(
      context: context,
      builder: (_) => const _CreateBatchDialog(),
    );

    if (result == null) return;
    final created = await ref.read(batchControllerProvider).createBatch(
          batchName: result.name.isEmpty
              ? 'Batch ${DateFormat('dd MMM HH:mm').format(DateTime.now())}'
              : result.name,
          customerName: result.customer,
          notes: result.notes,
        );
    if (context.mounted) {
      context.push(AppRoutes.batchDetailPath(created.id));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final batchesAsync = ref.watch(batchesListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Batch Calculator'),
        actions: [
          TextButton.icon(
            onPressed: () => _showCreateBatchDialog(context, ref),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('New'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: metrology.calibratedBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const MetrologyStatusPill(
                  label: 'MULTI-ITEM BOQ ESTIMATE',
                  icon: Icons.layers_outlined,
                ),
                const SizedBox(height: 8),
                Text(
                  'Combine Mixed Structural Profiles',
                  style: AppTextStyles.headlineSm(scheme.onSurface),
                ),
                const SizedBox(height: 4),
                Text(
                  'Group bars, pipes, plates & structural sections into one Bill of Materials with alloy-wise weight breakdown and PDF export.',
                  style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const ValueKey('btn-new-batch'),
                    onPressed: () => _showCreateBatchDialog(context, ref),
                    icon: const Icon(Icons.add_box_outlined, size: 18),
                    label: const Text('Create New Batch'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'SAVED BATCH ESTIMATES',
            style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          batchesAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => Text('Error loading batches: $err'),
            data: (batches) {
              if (batches.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: metrology.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    border: Border.all(color: metrology.calibratedBorder),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 36,
                        color: scheme.secondary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No batch estimates yet',
                        style: AppTextStyles.bodyMd(scheme.onSurface).copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Create a batch to combine e.g. 10 Round Bars + 20 Square Tubes + 5 Plates into one schedule.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  for (final batch in batches) ...[
                    Material(
                      color: metrology.surfaceContainerLowest,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        side: BorderSide(color: metrology.calibratedBorder),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () =>
                            context.push(AppRoutes.batchDetailPath(batch.id)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: metrology.primaryFixed,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.assignment_outlined,
                                  color: scheme.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      batch.batchName,
                                      style: AppTextStyles.bodyMd(
                                        scheme.onSurface,
                                      ).copyWith(fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      [
                                        if (batch.customerName.isNotEmpty)
                                          batch.customerName,
                                        DateFormat('dd MMM yyyy')
                                            .format(batch.updatedAt),
                                      ].join(' • '),
                                      style: AppTextStyles.bodySm(
                                        scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    AppFormatters.formatWeightKg(
                                      batch.totalWeightKg,
                                    ),
                                    style: AppTextStyles.numericTable(
                                      scheme.primary,
                                    ).copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  if (batch.totalCost != null)
                                    Text(
                                      AppFormatters.formatCurrency(
                                        batch.totalCost!,
                                      ),
                                      style: AppTextStyles.labelSm(
                                        scheme.tertiary,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(width: 4),
                              IconButton(
                                tooltip: 'Delete Batch',
                                icon: Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: scheme.error,
                                ),
                                onPressed: () => ref
                                    .read(batchControllerProvider)
                                    .deleteBatch(batch.id),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CreateBatchDialog extends StatefulWidget {
  const _CreateBatchDialog();

  @override
  State<_CreateBatchDialog> createState() => _CreateBatchDialogState();
}

class _CreateBatchDialogState extends State<_CreateBatchDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _clientController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _clientController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New Batch Estimate'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const ValueKey('input-batch-name'),
            controller: _nameController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Batch Name *',
              hintText: 'e.g. Truss Fabrication Lot #12',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const ValueKey('input-batch-customer'),
            controller: _clientController,
            decoration: const InputDecoration(
              labelText: 'Client / Project (Optional)',
              hintText: 'e.g. Metro Yard Shed B',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _notesController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Notes (Optional)',
              hintText: 'Grade tolerance or dispatch notes',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('btn-confirm-create-batch'),
          onPressed: () => Navigator.of(context).pop((
            name: _nameController.text.trim(),
            customer: _clientController.text.trim(),
            notes: _notesController.text.trim(),
          )),
          child: const Text('Create Batch'),
        ),
      ],
    );
  }
}
