import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_logo_mark.dart';
import '../../../core/widgets/metrology_badge.dart';
import '../../settings/providers/preferences_provider.dart';
import '../providers/reports_provider.dart';
import '../services/pdf_report_generator.dart';

/// Stitch-styled A4 vector PDF report preview with native Print and Share actions.
class PdfReportPreviewScreen extends ConsumerStatefulWidget {
  const PdfReportPreviewScreen({super.key});

  @override
  ConsumerState<PdfReportPreviewScreen> createState() =>
      _PdfReportPreviewScreenState();
}

class _PdfReportPreviewScreenState
    extends ConsumerState<PdfReportPreviewScreen> {
  double _zoom = 1.0;
  bool _isBusy = false;

  Future<void> _printOrSavePdf() async {
    setState(() => _isBusy = true);
    try {
      final bytes = await buildActiveReportPdfBytes(ref);
      await Printing.layoutPdf(
        name: 'metalcalc_report.pdf',
        onLayout: (_) async => bytes,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PDF print dialog is unavailable on this platform.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _sharePdf() async {
    setState(() => _isBusy = true);
    try {
      final bytes = await buildActiveReportPdfBytes(ref);
      try {
        await Printing.sharePdf(
          bytes: bytes,
          filename: 'metalcalc_report.pdf',
        );
      } catch (_) {
        final tempDir = await getTemporaryDirectory();
        final file = File(
          '${tempDir.path}${Platform.pathSeparator}metalcalc_report.pdf',
        );
        await file.writeAsBytes(bytes, flush: true);
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(file.path)],
            text: 'MetalCalc Engineering Weight Report',
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PDF sharing is unavailable on this platform.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;
    final draft = ref.watch(reportDraftProvider);
    final items = ref.watch(activeReportItemsProvider);
    final prefs = ref.watch(appPreferencesProvider);

    final totalWeightKg =
        items.fold<double>(0.0, (sum, item) => sum + item.totalWeightKg);
    final totalTonnes = totalWeightKg / 1000.0;
    final showPrice =
        prefs.reportIncludeGst && items.any((item) => item.totalPrice != null);
    final totalValuation = items.fold<double>(
      0.0,
      (sum, item) => sum + (item.totalPrice ?? 0.0),
    );
    final dateStr = DateFormat('dd-MMM-yyyy').format(DateTime.now());
    final hasCompanyBanner = prefs.reportIncludeCompanyDetails &&
        prefs.companyName.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pdf Report Preview'),
        actions: [
          IconButton(
            key: const ValueKey('btn-preview-report-config'),
            tooltip: 'Report Configuration',
            onPressed: () => context.push(AppRoutes.reportConfig),
            icon: const Icon(Icons.tune),
          ),
          IconButton(
            key: const ValueKey('btn-share-pdf'),
            tooltip: 'Share PDF',
            onPressed: items.isEmpty || _isBusy ? null : _sharePdf,
            icon: const Icon(Icons.share_outlined),
          ),
          IconButton(
            key: const ValueKey('btn-print-pdf'),
            tooltip: 'Print / Save PDF',
            onPressed: items.isEmpty || _isBusy ? null : _printOrSavePdf,
            icon: const Icon(Icons.print_outlined),
          ),
        ],
      ),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Select at least one calculation to preview the PDF report.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMd(scheme.onSurfaceVariant),
                ),
              ),
            )
          : Column(
              children: [
                // Viewport Toolbar
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: metrology.surfaceContainer,
                    border: Border(
                      bottom: BorderSide(color: metrology.calibratedBorder),
                    ),
                  ),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          MetrologyStatusPill(
                            label: 'A4 • Vector PDF',
                            backgroundColor: metrology.surfaceContainerHigh,
                            foregroundColor: scheme.secondary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${items.length} ${items.length == 1 ? 'item' : 'items'}',
                            style:
                                AppTextStyles.labelSm(scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: metrology.surfaceContainerLowest,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusDefault),
                          border: Border.all(color: metrology.calibratedBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              key: const ValueKey('btn-zoom-out'),
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.zoom_out, size: 18),
                              onPressed: _zoom > 0.75
                                  ? () => setState(() => _zoom -= 0.25)
                                  : null,
                            ),
                            Text(
                              '${(_zoom * 100).round()}%',
                              key: const ValueKey('zoom-level-text'),
                              style: AppTextStyles.labelMd(scheme.onSurface),
                            ),
                            IconButton(
                              key: const ValueKey('btn-zoom-in'),
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.zoom_in, size: 18),
                              onPressed: _zoom < 1.5
                                  ? () => setState(() => _zoom += 0.25)
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (prefs.reportIncludeCompanyDetails &&
                    prefs.companyName.trim().isEmpty)
                  InkWell(
                    key: const ValueKey('btn-preview-add-shop-hint'),
                    onTap: () => context.push(AppRoutes.companyProfile),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      color: metrology.primaryFixed,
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
                              'Tap to add your Shop Name & GSTIN to this PDF bill',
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

                // Realistic A4 Sheet Preview
                Expanded(
                  child: Container(
                    color: metrology.surfaceContainerHigh,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: Transform.scale(
                          scale: _zoom,
                          alignment: Alignment.topCenter,
                          child: Container(
                            width: double.infinity,
                            constraints: const BoxConstraints(maxWidth: 680),
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: metrology.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(4),
                              border:
                                  Border.all(color: metrology.calibratedBorder),
                              boxShadow: [
                                BoxShadow(
                                  color: scheme.onSurface.withValues(alpha: 0.08),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (hasCompanyBanner) ...[
                                  Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(bottom: 10),
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: scheme.primary,
                                        width: 1,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        AppTheme.radiusDefault,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                prefs.companyName.trim(),
                                                style: AppTextStyles.bodyMd(
                                                  scheme.onSurface,
                                                ).copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              if (prefs.companyAddress
                                                  .trim()
                                                  .isNotEmpty)
                                                Text(
                                                  prefs.companyAddress.trim(),
                                                  style: AppTextStyles.bodySm(
                                                    scheme.onSurfaceVariant,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            if (prefs.companyGstin
                                                .trim()
                                                .isNotEmpty)
                                              Text(
                                                'GSTIN: ${prefs.companyGstin.trim()}',
                                                style: AppTextStyles.labelSm(
                                                  scheme.primary,
                                                ),
                                              ),
                                            if (prefs.companyPhone
                                                .trim()
                                                .isNotEmpty)
                                              Text(
                                                prefs.companyPhone.trim(),
                                                style: AppTextStyles.labelSm(
                                                  scheme.onSurfaceVariant,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],

                                // Sheet Header
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: metrology.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(
                                      AppTheme.radiusDefault,
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const AppLogoMark(
                                        size: 40,
                                        borderRadius: 8,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              prefs.reportLayout ==
                                                      ReportPdfLayout.quotation
                                                  ? 'METALCALC COMMERCIAL QUOTATION'
                                                  : 'METALCALC METROLOGY REPORT',
                                              style: AppTextStyles.labelMd(
                                                scheme.primary,
                                              ).copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              draft.title.trim().isEmpty
                                                  ? 'Engineering Weight Schedule'
                                                  : draft.title.trim(),
                                              style: AppTextStyles.bodyMd(
                                                scheme.onSurface,
                                              ).copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              'Date: $dateStr • ${prefs.reportLayout.label}',
                                              style: AppTextStyles.labelSm(
                                                scheme.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                if (prefs.reportIncludeFormula) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: metrology.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(
                                        AppTheme.radiusDefault,
                                      ),
                                    ),
                                    child: Text(
                                      'Formula: Weight (kg) = Area (mm²) × Length (m) × Density (kg/m³) × 10⁻⁶ × Qty',
                                      style: AppTextStyles.labelSm(
                                        scheme.primary,
                                      ),
                                    ),
                                  ),
                                ],

                                if (draft.customerName.trim().isNotEmpty ||
                                    draft.projectRef.trim().isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: metrology.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(
                                        AppTheme.radiusDefault,
                                      ),
                                    ),
                                    child: Wrap(
                                      spacing: 16,
                                      runSpacing: 4,
                                      children: [
                                        if (draft.customerName.trim().isNotEmpty)
                                          Text(
                                            'Client: ${draft.customerName.trim()}',
                                            style: AppTextStyles.bodySm(
                                              scheme.onSurface,
                                            ),
                                          ),
                                        if (draft.projectRef.trim().isNotEmpty)
                                          Text(
                                            'Project: ${draft.projectRef.trim()}',
                                            style: AppTextStyles.labelMd(
                                              scheme.secondary,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 14),
                                Text(
                                  'CERTIFIED DIMENSIONAL & WEIGHT SCHEDULE',
                                  style: AppTextStyles.labelSm(
                                    scheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 8),

                                // Line Items Table
                                for (var i = 0; i < items.length; i++)
                                  _ReportSheetItemRow(
                                    index: i + 1,
                                    item: items[i],
                                    showDimensions:
                                        prefs.reportIncludeDimensions,
                                    showMaterial:
                                        prefs.reportIncludeMaterialDetails,
                                    showPrice: prefs.reportIncludeGst,
                                  ),

                                const SizedBox(height: 14),

                                // Totals Callout
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: metrology.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(
                                      AppTheme.radiusDefault,
                                    ),
                                  ),
                                  child: Wrap(
                                    spacing: 12,
                                    runSpacing: 8,
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'TOTAL LOT MASS',
                                            style: AppTextStyles.labelSm(
                                              scheme.onSurfaceVariant,
                                            ),
                                          ),
                                          Text(
                                            AppFormatters.formatWeightKg(
                                              totalWeightKg,
                                            ),
                                            key: const ValueKey(
                                              'preview-total-mass',
                                            ),
                                            style:
                                                AppTextStyles.numericDisplay(
                                              scheme.primary,
                                            ).copyWith(fontSize: 22),
                                          ),
                                          Text(
                                            '≈ ${AppFormatters.formatNumber(totalTonnes, decimals: 3)} Metric Tonnes',
                                            style: AppTextStyles.labelSm(
                                              scheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (showPrice)
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              'EST. VALUATION',
                                              style: AppTextStyles.labelSm(
                                                scheme.onSurfaceVariant,
                                              ),
                                            ),
                                            Text(
                                              AppFormatters.formatCurrency(
                                                totalValuation,
                                              ),
                                              style:
                                                  AppTextStyles.numericDisplay(
                                                scheme.tertiary,
                                              ).copyWith(fontSize: 20),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ),
                                if (prefs.reportIncludeNotes) ...[
                                  if (draft.notes.trim().isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      'Notes: ${draft.notes.trim()}',
                                      style: AppTextStyles.bodySm(
                                        scheme.onSurface,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 12),
                                  Text(
                                    'Calibration Guarantee: Calculated offline using ASTM/DIN/IS 808 nominal reference densities at 20°C.',
                                    style: AppTextStyles.bodySm(
                                      scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Bottom Export Action Bar
                SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    decoration: BoxDecoration(
                      color: metrology.surfaceContainerLowest,
                      border: Border(
                        top: BorderSide(color: metrology.calibratedBorder),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isBusy ? null : _sharePdf,
                            icon: const Icon(Icons.share_outlined, size: 18),
                            label: const Text('Share PDF'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isBusy ? null : _printOrSavePdf,
                            icon: const Icon(Icons.print_outlined, size: 18),
                            label: const Text('Print / Save PDF'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ReportSheetItemRow extends StatelessWidget {
  const _ReportSheetItemRow({
    required this.index,
    required this.item,
    this.showDimensions = true,
    this.showMaterial = true,
    this.showPrice = true,
  });

  final int index;
  final ReportLineItem item;
  final bool showDimensions;
  final bool showMaterial;
  final bool showPrice;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final metrology = context.metrologyColors;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: index.isOdd
            ? metrology.surfaceContainerLowest
            : metrology.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(color: metrology.calibratedBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            index.toString().padLeft(2, '0'),
            style: AppTextStyles.labelMd(scheme.secondary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: AppTextStyles.bodyMd(scheme.onSurface).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  [
                    if (showDimensions) item.dimensionsSummary,
                    '${item.quantity} pcs @ ${AppFormatters.formatNumber(item.lengthMeters)}m',
                  ].join(' • '),
                  style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
                ),
                if (showMaterial)
                  Text(
                    '${item.materialName} (${AppFormatters.formatDensity(item.densityKgPerM3)})',
                    style: AppTextStyles.bodySm(scheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                AppFormatters.formatWeightKg(item.totalWeightKg),
                style: AppTextStyles.numericTable(scheme.primary).copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${AppFormatters.formatNumber(item.unitWeightKgPerM)} kg/m',
                style: AppTextStyles.labelSm(scheme.onSurfaceVariant),
              ),
              if (showPrice && item.totalPrice != null)
                Text(
                  AppFormatters.formatCurrency(item.totalPrice!),
                  style: AppTextStyles.labelMd(scheme.tertiary),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
