import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/metrology_badge.dart';
import '../../data/models/metal_shape_model.dart';
import '../../data/models/saved_calculation_model.dart';
import '../calculator/providers/calculator_provider.dart';
import '../history/providers/history_provider.dart';
import '../settings/providers/preferences_provider.dart';
import '../shapes/providers/shape_selection_provider.dart';
import 'models/reports_analytics.dart';
import 'providers/reports_provider.dart';
import 'screens/pdf_report_preview_screen.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({this.isPreview = false, super.key});

  final bool isPreview;

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _customerController = TextEditingController();
  final TextEditingController _projectController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  AnalyticsTimeframe _timeframe = AnalyticsTimeframe.allTime;
  bool _showShapeBreakdown = false;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(reportDraftProvider);
    _titleController.text = draft.title;
    _customerController.text = draft.customerName;
    _projectController.text = draft.projectRef;
    _notesController.text = draft.notes;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _customerController.dispose();
    _projectController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isPreview) {
      return const PdfReportPreviewScreen();
    }

    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final draft = ref.watch(reportDraftProvider);
    final activeItems = ref.watch(activeReportItemsProvider);
    final historyAsync = ref.watch(calculationHistoryProvider);
    final activeCalc = ref.watch(calculatorProvider);
    final prefs = ref.watch(appPreferencesProvider);
    final allShapes = ref.watch(allShapesProvider);
    final shapeNames = <MetalShapeType, String>{
      for (final s in allShapes) s.type: s.name,
    };

    final totalMass = activeItems.fold<double>(
      0.0,
      (sum, item) => sum + item.totalWeightKg,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // Report Summary & CTA Banner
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
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const MetrologyStatusPill(
                      label: 'VECTOR PDF ENGINE',
                      icon: Icons.picture_as_pdf_outlined,
                    ),
                    Text(
                      '${activeItems.length} ${activeItems.length == 1 ? 'item' : 'items'}',
                      style: AppTextStyles.labelMd(scheme.primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Engineering Bill of Materials',
                style: AppTextStyles.headlineSm(scheme.onSurface),
              ),
              const SizedBox(height: 4),
              Text(
                'Combined Weight: ${AppFormatters.formatWeightKg(totalMass)}',
                style: AppTextStyles.numericTable(scheme.primary),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                key: const ValueKey('btn-preview-pdf-report'),
                onPressed: activeItems.isEmpty
                    ? null
                    : () => context.push(AppRoutes.reportPreview),
                icon: const Icon(Icons.preview_outlined, size: 18),
                label: const Text('Preview & Export PDF'),
              ),
              if (activeCalc.weightResult != null) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  key: const ValueKey('btn-use-active-calc'),
                  onPressed: () {
                    ref
                        .read(reportDraftProvider.notifier)
                        .loadFromCalculatorState(activeCalc);
                    context.push(AppRoutes.reportPreview);
                  },
                  icon: const Icon(Icons.bolt, size: 18),
                  label: const Text('Export Latest Calculator Result'),
                ),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(
                    key: const ValueKey('btn-open-batch-calculator'),
                    avatar: Icon(
                      Icons.layers_outlined,
                      size: 16,
                      color: scheme.primary,
                    ),
                    label: const Text('Batch Estimates'),
                    onPressed: () => context.push(AppRoutes.batchCalculator),
                  ),
                  ActionChip(
                    key: const ValueKey('btn-open-company-profile'),
                    avatar: Icon(
                      Icons.business_outlined,
                      size: 16,
                      color: scheme.primary,
                    ),
                    label: Text(
                      prefs.companyName.isEmpty
                          ? 'Company Profile'
                          : prefs.companyName,
                    ),
                    onPressed: () => context.push(AppRoutes.companyProfile),
                  ),
                  ActionChip(
                    key: const ValueKey('btn-open-report-config'),
                    avatar: Icon(
                      Icons.tune,
                      size: 16,
                      color: scheme.primary,
                    ),
                    label: const Text('PDF Config'),
                    onPressed: () => context.push(AppRoutes.reportConfig),
                  ),
                ],
              ),
              if (prefs.companyName.trim().isEmpty) ...[
                const SizedBox(height: 10),
                InkWell(
                  key: const ValueKey('btn-reports-add-shop-hint'),
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => context.push(AppRoutes.companyProfile),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: metrology.primaryFixed,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.storefront_outlined,
                          size: 16,
                          color: metrology.onPrimaryFixed,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Tip: Add your Shop Name & GSTIN for branded PDF bills',
                            style: AppTextStyles.bodySm(
                              metrology.onPrimaryFixed,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          size: 16,
                          color: metrology.onPrimaryFixed,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Client & Project Details
        Text(
          'REPORT METADATA',
          style: AppTextStyles.labelMd(scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: metrology.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: metrology.calibratedBorder),
          ),
          child: Column(
            children: [
              TextField(
                controller: _titleController,
                onChanged: (v) => ref
                    .read(reportDraftProvider.notifier)
                    .updateMetadata(title: v),
                decoration: const InputDecoration(
                  labelText: 'Report Title',
                  hintText: 'Structural & Metal Weight Schedule',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _customerController,
                onChanged: (v) => ref
                    .read(reportDraftProvider.notifier)
                    .updateMetadata(customerName: v),
                decoration: const InputDecoration(
                  labelText: 'Client / Consignee (Optional)',
                  hintText: 'e.g. Apex Heavy Engineering Ltd.',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _projectController,
                onChanged: (v) => ref
                    .read(reportDraftProvider.notifier)
                    .updateMetadata(projectRef: v),
                decoration: const InputDecoration(
                  labelText: 'Project / Inquiry Ref (Optional)',
                  hintText: 'e.g. #QT-2026-108',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _notesController,
                maxLines: 2,
                onChanged: (v) => ref
                    .read(reportDraftProvider.notifier)
                    .updateMetadata(notes: v),
                decoration: const InputDecoration(
                  labelText: 'Remarks / Notes (Optional)',
                  hintText: 'Delivery schedule, tolerance notes...',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Analytics Dashboard Section
        historyAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
          data: (records) => _buildAnalyticsDashboard(
            context,
            records: records,
            shapeNames: shapeNames,
          ),
        ),
        const SizedBox(height: 16),

        // Saved Calculations Selection List
        historyAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Text('Error loading saved calculations: $err'),
          data: (records) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'SAVED ITEMS (${records.length})',
                        style: AppTextStyles.labelMd(scheme.onSurfaceVariant),
                      ),
                      if (records.isNotEmpty)
                        Wrap(
                          spacing: 4,
                          children: [
                            TextButton(
                              onPressed: () => ref
                                  .read(reportDraftProvider.notifier)
                                  .selectAllHistory(records),
                              child: const Text('Select All'),
                            ),
                            TextButton(
                              onPressed: () => ref
                                  .read(reportDraftProvider.notifier)
                                  .clearSelection(),
                              child: const Text('Auto (Top 5)'),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                if (records.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: metrology.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      border: Border.all(color: metrology.calibratedBorder),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'No saved calculations yet',
                          style: AppTextStyles.bodyMd(scheme.onSurface).copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Save calculations to build multi-item PDF reports, or export directly from the Calculator Result screen.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  )
                else
                  for (final item in records) ...[
                    Material(
                      color: metrology.surfaceContainerLowest,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        side: BorderSide(color: metrology.calibratedBorder),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: CheckboxListTile(
                        value: draft.selectedHistoryIds.contains(item.id),
                        onChanged: (_) => ref
                            .read(reportDraftProvider.notifier)
                            .toggleHistoryItem(item.id),
                        title: Text(
                          item.title,
                          style: AppTextStyles.bodyMd(scheme.onSurface)
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${item.materialName} • ${item.quantity} pcs @ ${AppFormatters.formatNumber(item.lengthMeters)}m',
                          style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                        ),
                        secondary: Text(
                          AppFormatters.formatWeightKg(item.totalWeightKg),
                          style: AppTextStyles.numericTable(scheme.primary),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildAnalyticsDashboard(
    BuildContext context, {
    required List<SavedCalculationModel> records,
    required Map<MetalShapeType, String> shapeNames,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final summary = ReportsAnalyticsSummary.compute(
      records,
      _timeframe,
      shapeNames: shapeNames,
    );
    final breakdownList = _showShapeBreakdown
        ? summary.shapeBreakdown
        : summary.materialBreakdown;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'REPORTS ANALYTICS',
              style: AppTextStyles.labelMd(scheme.onSurfaceVariant),
            ),
            Text(
              '${summary.totalCalculations} logs',
              style: AppTextStyles.labelSm(scheme.primary),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final tf in AnalyticsTimeframe.values)
              ChoiceChip(
                key: ValueKey('analytics-tf-${tf.name}'),
                label: Text(tf.label),
                selected: _timeframe == tf,
                onSelected: (_) => setState(() => _timeframe = tf),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _AnalyticsKpiCard(
                label: 'Calculations',
                value: '${summary.totalCalculations}',
                icon: Icons.functions,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _AnalyticsKpiCard(
                label: 'Total Weight',
                value: AppFormatters.formatWeightKg(summary.totalWeightKg),
                icon: Icons.scale_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _AnalyticsKpiCard(
                label: 'Total Pieces',
                value: '${summary.totalQuantity} pcs',
                icon: Icons.tag,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _AnalyticsKpiCard(
                label: 'Est. Cost',
                value: AppFormatters.formatCurrency(summary.totalEstimatedCost),
                icon: Icons.payments_outlined,
              ),
            ),
          ],
        ),
        if (summary.materialBreakdown.isNotEmpty ||
            summary.shapeBreakdown.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: metrology.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: metrology.calibratedBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        _showShapeBreakdown
                            ? 'SHAPE-WISE DISTRIBUTION'
                            : 'MATERIAL-WISE DISTRIBUTION',
                        style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                      ),
                      SegmentedButton<bool>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(value: false, label: Text('Material')),
                          ButtonSegment(value: true, label: Text('Shape')),
                        ],
                        selected: {_showShapeBreakdown},
                        onSelectionChanged: (s) =>
                            setState(() => _showShapeBreakdown = s.first),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                for (final item in breakdownList.take(5)) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${item.label} (${item.count})',
                          style: AppTextStyles.bodySm(scheme.onSurface)
                              .copyWith(fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '${AppFormatters.formatWeightKg(item.totalWeightKg)} (${item.sharePercent.toStringAsFixed(0)}%)',
                        style: AppTextStyles.numericTable(scheme.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: (item.sharePercent / 100.0).clamp(0.0, 1.0),
                    backgroundColor: metrology.surfaceContainerHigh,
                  ),
                  if (item != breakdownList.take(5).last)
                    const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _AnalyticsKpiCard extends StatelessWidget {
  const _AnalyticsKpiCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: metrology.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: metrology.calibratedBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: scheme.secondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.numericTable(scheme.primary).copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
