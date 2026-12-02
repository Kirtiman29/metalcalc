import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/utils/formatters.dart';
import '../../../data/models/calculation_batch_model.dart';
import '../../../data/models/saved_calculation_model.dart';
import '../../../data/repositories/shape_repository.dart';
import '../../calculator/models/calculator_state.dart';
import '../../calculator/models/shape_calculation_spec.dart';
import '../../settings/providers/preferences_provider.dart';

/// Normalized line item rendered in both the in-app A4 preview and PDF export.
class ReportLineItem {
  const ReportLineItem({
    required this.id,
    required this.title,
    required this.shapeName,
    required this.standardRef,
    required this.dimensionsSummary,
    required this.materialName,
    required this.densityKgPerM3,
    required this.lengthMeters,
    required this.quantity,
    required this.crossSectionAreaMm2,
    required this.unitWeightKgPerM,
    required this.pieceWeightKg,
    required this.totalWeightKg,
    this.totalPrice,
  });

  final String id;
  final String title;
  final String shapeName;
  final String standardRef;
  final String dimensionsSummary;
  final String materialName;
  final double densityKgPerM3;
  final double lengthMeters;
  final int quantity;
  final double crossSectionAreaMm2;
  final double unitWeightKgPerM;
  final double pieceWeightKg;
  final double totalWeightKg;
  final double? totalPrice;

  factory ReportLineItem.fromCalculatorState(
    CalculatorState state,
    ShapeRepository shapeRepo,
  ) {
    final result = state.weightResult!;
    final material = state.calculatedMaterial!;
    final shapeType = state.calculatedShapeType ?? state.shapeType;
    final shape = shapeRepo.getByType(shapeType);
    final customTitle = state.calculationName.trim();

    return ReportLineItem(
      id: 'active-calc',
      title: customTitle.isNotEmpty
          ? customTitle
          : '${material.name} ${shape.name}',
      shapeName: shape.name,
      standardRef: state.calculatedStandardSection?.standardRef ??
          shape.standardRef.split('•').first.trim(),
      dimensionsSummary: ShapeCalculationSpec.compactSummary(
        shapeType,
        state.calculatedDimensionsMm,
      ),
      materialName: material.name,
      densityKgPerM3: result.densityKgPerM3,
      lengthMeters: result.lengthMeters,
      quantity: result.quantity,
      crossSectionAreaMm2: result.crossSectionAreaMm2,
      unitWeightKgPerM: result.unitWeightKgPerM,
      pieceWeightKg: result.pieceWeightKg,
      totalWeightKg: result.totalWeightKg,
      totalPrice: state.priceResult?.grandTotal,
    );
  }

  factory ReportLineItem.fromSavedCalculation(
    SavedCalculationModel saved,
    ShapeRepository shapeRepo,
  ) {
    final shape = shapeRepo.getByType(saved.shapeType);
    return ReportLineItem(
      id: saved.id,
      title: saved.title,
      shapeName: shape.name,
      standardRef: shape.standardRef.split('•').first.trim(),
      dimensionsSummary: ShapeCalculationSpec.compactSummary(
        saved.shapeType,
        saved.dimensionsMm,
      ),
      materialName: saved.materialName,
      densityKgPerM3: saved.densityKgPerM3,
      lengthMeters: saved.lengthMeters,
      quantity: saved.quantity,
      crossSectionAreaMm2: saved.crossSectionAreaMm2,
      unitWeightKgPerM: saved.unitWeightKgPerM,
      pieceWeightKg: saved.pieceWeightKg,
      totalWeightKg: saved.totalWeightKg,
      totalPrice: saved.totalPrice,
    );
  }

  factory ReportLineItem.fromBatchItem(
    BatchItemModel item,
    ShapeRepository shapeRepo,
  ) {
    final shape = shapeRepo.getByType(item.shapeType);
    return ReportLineItem(
      id: item.id,
      title: item.itemTitle,
      shapeName: shape.name,
      standardRef: shape.standardRef.split('•').first.trim(),
      dimensionsSummary: ShapeCalculationSpec.compactSummary(
        item.shapeType,
        item.dimensionsMm,
      ),
      materialName: item.materialName,
      densityKgPerM3: item.densityKgPerM3,
      lengthMeters: item.lengthMeters,
      quantity: item.quantity,
      crossSectionAreaMm2: item.crossSectionAreaMm2,
      unitWeightKgPerM: item.unitWeightKgPerM,
      pieceWeightKg: item.pieceWeightKg,
      totalWeightKg: item.totalWeightKg,
      totalPrice: item.totalPrice,
    );
  }
}

/// Optional business letterhead metadata for PDF reports.
class PdfCompanyProfile {
  const PdfCompanyProfile({
    this.companyName = '',
    this.gstin = '',
    this.phone = '',
    this.email = '',
    this.address = '',
  });

  final String companyName;
  final String gstin;
  final String phone;
  final String email;
  final String address;

  bool get hasContent =>
      companyName.trim().isNotEmpty ||
      gstin.trim().isNotEmpty ||
      phone.trim().isNotEmpty ||
      email.trim().isNotEmpty ||
      address.trim().isNotEmpty;
}

/// Toggle options controlling PDF sections and layout.
class PdfReportConfig {
  const PdfReportConfig({
    this.includeCompanyDetails = true,
    this.includeFormula = true,
    this.includeDimensions = true,
    this.includeMaterialDetails = true,
    this.includeGst = true,
    this.includeNotes = true,
    this.layout = ReportPdfLayout.detailed,
  });

  final bool includeCompanyDetails;
  final bool includeFormula;
  final bool includeDimensions;
  final bool includeMaterialDetails;
  final bool includeGst;
  final bool includeNotes;
  final ReportPdfLayout layout;
}

/// Header & client metadata for a generated MetalCalc PDF report.
class PdfReportMetadata {
  const PdfReportMetadata({
    required this.reportRef,
    required this.title,
    required this.generatedAt,
    this.customerName = '',
    this.projectRef = '',
    this.notes = '',
    this.currencyCode = 'INR',
    this.companyProfile = const PdfCompanyProfile(),
    this.config = const PdfReportConfig(),
  });

  final String reportRef;
  final String title;
  final DateTime generatedAt;
  final String customerName;
  final String projectRef;
  final String notes;
  final String currencyCode;
  final PdfCompanyProfile companyProfile;
  final PdfReportConfig config;
}

/// Generates A4 vector PDF documents using `package:pdf`.
abstract final class PdfReportGenerator {
  static final PdfColor _primaryColor = PdfColor.fromInt(0xFF004BA4);
  static final PdfColor _surfaceLow = PdfColor.fromInt(0xFFEEF4FC);
  static final PdfColor _borderColor = PdfColor.fromInt(0xFFC2C6D5);
  static final PdfColor _textDark = PdfColor.fromInt(0xFF161C22);
  static final PdfColor _textMuted = PdfColor.fromInt(0xFF424752);

  static pw.ThemeData? _cachedTheme;
  static bool _hasUnicodeFont = false;

  static Future<pw.ThemeData?> _resolveUnicodeTheme() async {
    if (_cachedTheme != null) return _cachedTheme;
    try {
      final baseData = await rootBundle.load('assets/fonts/Inter-Regular.ttf');
      final boldData = await rootBundle.load('assets/fonts/Inter-Bold.ttf');
      final baseFont = pw.Font.ttf(baseData);
      final boldFont = pw.Font.ttf(boldData);
      _hasUnicodeFont = true;
      _cachedTheme = pw.ThemeData.withFont(
        base: baseFont,
        bold: boldFont,
      );
      return _cachedTheme;
    } catch (_) {
      return null;
    }
  }

  static String _currencyPrefix(String currencyCode) {
    if (!_hasUnicodeFont) return '$currencyCode ';
    switch (currencyCode.toUpperCase()) {
      case 'INR':
        return '₹ ';
      case 'USD':
        return '\$ ';
      case 'EUR':
        return '€ ';
      case 'GBP':
        return '£ ';
      default:
        return '$currencyCode ';
    }
  }

  /// Generates an A4 vector PDF byte buffer for [items] and [metadata].
  static Future<Uint8List> generatePdfBytes({
    required List<ReportLineItem> items,
    required PdfReportMetadata metadata,
  }) async {
    final pdfTheme = await _resolveUnicodeTheme();
    final doc = pw.Document(
      theme: pdfTheme,
      title: metadata.title,
      author: metadata.companyProfile.companyName.trim().isNotEmpty
          ? metadata.companyProfile.companyName.trim()
          : 'MetalCalc Metrology Engine',
    );

    final cfg = metadata.config;
    final company = metadata.companyProfile;
    final totalWeightKg =
        items.fold<double>(0.0, (sum, item) => sum + item.totalWeightKg);
    final totalMetricTonnes = totalWeightKg / 1000.0;
    final totalPieces =
        items.fold<int>(0, (sum, item) => sum + item.quantity);
    final showPrice =
        cfg.includeGst && items.any((item) => item.totalPrice != null);
    final totalValuation = items.fold<double>(
      0.0,
      (sum, item) => sum + (item.totalPrice ?? 0.0),
    );
    final dateText = DateFormat('dd-MMM-yyyy HH:mm').format(metadata.generatedAt);
    final compactPadding = cfg.layout == ReportPdfLayout.compact ? 4.0 : 6.0;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          // Optional Company Letterhead Banner
          if (cfg.includeCompanyDetails && company.hasContent) ...[
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: _primaryColor, width: 1.0),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        if (company.companyName.trim().isNotEmpty)
                          pw.Text(
                            company.companyName.trim(),
                            style: pw.TextStyle(
                              fontSize: 13,
                              fontWeight: pw.FontWeight.bold,
                              color: _textDark,
                            ),
                          ),
                        if (company.address.trim().isNotEmpty) ...[
                          pw.SizedBox(height: 2),
                          pw.Text(
                            company.address.trim(),
                            style: pw.TextStyle(fontSize: 8.5, color: _textMuted),
                          ),
                        ],
                      ],
                    ),
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      if (company.gstin.trim().isNotEmpty)
                        pw.Text(
                          'GSTIN: ${company.gstin.trim()}',
                          style: pw.TextStyle(
                            fontSize: 8.5,
                            fontWeight: pw.FontWeight.bold,
                            color: _primaryColor,
                          ),
                        ),
                      if (company.phone.trim().isNotEmpty)
                        pw.Text(
                          company.phone.trim(),
                          style: pw.TextStyle(fontSize: 8.5, color: _textMuted),
                        ),
                      if (company.email.trim().isNotEmpty)
                        pw.Text(
                          company.email.trim(),
                          style: pw.TextStyle(fontSize: 8.5, color: _textMuted),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 10),
          ],

          // Header Banner
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: _surfaceLow,
              borderRadius: pw.BorderRadius.circular(6),
              border: pw.Border.all(color: _borderColor, width: 0.75),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        cfg.layout == ReportPdfLayout.quotation
                            ? 'METALCALC COMMERCIAL QUOTATION'
                            : 'METALCALC ENGINEERING REPORT',
                        style: pw.TextStyle(
                          fontSize: 15,
                          fontWeight: pw.FontWeight.bold,
                          color: _primaryColor,
                        ),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        metadata.title,
                        style: pw.TextStyle(
                          fontSize: 11,
                          fontWeight: pw.FontWeight.bold,
                          color: _textDark,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'Precision Industrial Metrology & Material Schedule (${cfg.layout.label})',
                        style: pw.TextStyle(fontSize: 9, color: _textMuted),
                      ),
                    ],
                  ),
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: pw.BoxDecoration(
                        color: _primaryColor,
                        borderRadius: pw.BorderRadius.circular(4),
                      ),
                      child: pw.Text(
                        metadata.reportRef,
                        style: pw.TextStyle(
                          fontSize: 9,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.white,
                        ),
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Date: $dateText',
                      style: pw.TextStyle(fontSize: 8.5, color: _textMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (metadata.customerName.trim().isNotEmpty ||
              metadata.projectRef.trim().isNotEmpty) ...[
            pw.SizedBox(height: 12),
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: _borderColor, width: 0.75),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  if (metadata.customerName.trim().isNotEmpty)
                    pw.Text(
                      'Client: ${metadata.customerName.trim()}',
                      style: pw.TextStyle(fontSize: 9.5, color: _textDark),
                    ),
                  if (metadata.projectRef.trim().isNotEmpty)
                    pw.Text(
                      'Project Ref: ${metadata.projectRef.trim()}',
                      style: pw.TextStyle(fontSize: 9.5, color: _textDark),
                    ),
                ],
              ),
            ),
          ],

          if (cfg.includeFormula) ...[
            pw.SizedBox(height: 10),
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: pw.BoxDecoration(
                color: _surfaceLow,
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Text(
                'Governing Formula: Weight (kg) = Area (mm2) x Length (m) x Density (kg/m3) x 1e-6 x Qty',
                style: pw.TextStyle(fontSize: 8.5, color: _primaryColor),
              ),
            ),
          ],

          pw.SizedBox(height: 14),
          pw.Text(
            'ITEMIZED DIMENSIONAL & WEIGHT SCHEDULE',
            style: pw.TextStyle(
              fontSize: 9.5,
              fontWeight: pw.FontWeight.bold,
              color: _textMuted,
            ),
          ),
          pw.SizedBox(height: 6),

          // Itemized Metrology Table (ASCII-safe units for Type1 Helvetica)
          pw.TableHelper.fromTextArray(
            border: pw.TableBorder.all(color: _borderColor, width: 0.5),
            headerStyle: pw.TextStyle(
              fontSize: 8.5,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: pw.BoxDecoration(color: _primaryColor),
            cellStyle: pw.TextStyle(fontSize: 8.5, color: _textDark),
            cellPadding: pw.EdgeInsets.symmetric(
              horizontal: 6,
              vertical: compactPadding,
            ),
            headers: [
              '#',
              cfg.includeMaterialDetails ? 'Profile & Material' : 'Profile',
              if (cfg.includeDimensions) 'Dims (mm)',
              'Qty / Len',
              'Unit Mass',
              'Total Mass',
              if (showPrice) 'Amount (${metadata.currencyCode})',
            ],
            data: List.generate(items.length, (index) {
              final item = items[index];
              final profileCell = cfg.includeMaterialDetails
                  ? '${item.title}\n${item.materialName} (${item.densityKgPerM3.toStringAsFixed(0)} kg/m3)'
                  : '${item.title} (${item.shapeName})';
              return [
                '${index + 1}'.padLeft(2, '0'),
                profileCell,
                if (cfg.includeDimensions)
                  item.dimensionsSummary.replaceAll('×', 'x'),
                '${item.quantity} pcs @ ${AppFormatters.formatNumber(item.lengthMeters)}m',
                '${AppFormatters.formatNumber(item.unitWeightKgPerM)} kg/m',
                '${AppFormatters.formatNumber(item.totalWeightKg)} kg',
                if (showPrice)
                  item.totalPrice != null
                      ? '${_currencyPrefix(metadata.currencyCode)}${AppFormatters.formatNumber(item.totalPrice!)}'
                      : '-',
              ];
            }),
          ),

          pw.SizedBox(height: 16),

          // Summary Row
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    color: _surfaceLow,
                    borderRadius: pw.BorderRadius.circular(6),
                    border: pw.Border.all(color: _borderColor, width: 0.75),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'TOTAL CERTIFIED MASS',
                        style: pw.TextStyle(
                          fontSize: 8.5,
                          fontWeight: pw.FontWeight.bold,
                          color: _textMuted,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        '${AppFormatters.formatNumber(totalWeightKg)} kg',
                        style: pw.TextStyle(
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                          color: _primaryColor,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        '${AppFormatters.formatNumber(totalMetricTonnes, decimals: 3)} Metric Tonnes | $totalPieces total pieces',
                        style: pw.TextStyle(fontSize: 8.5, color: _textMuted),
                      ),
                    ],
                  ),
                ),
              ),
              if (showPrice) ...[
                pw.SizedBox(width: 12),
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.all(12),
                    decoration: pw.BoxDecoration(
                      color: _primaryColor,
                      borderRadius: pw.BorderRadius.circular(6),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'ESTIMATED VALUATION',
                          style: pw.TextStyle(
                            fontSize: 8.5,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          '${_currencyPrefix(metadata.currencyCode)}${AppFormatters.formatNumber(totalValuation)}',
                          style: pw.TextStyle(
                            fontSize: 18,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          'Includes applicable line-item taxes',
                          style: pw.TextStyle(
                            fontSize: 8.5,
                            color: PdfColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),

          if (cfg.includeNotes) ...[
            if (metadata.notes.trim().isNotEmpty) ...[
              pw.SizedBox(height: 12),
              pw.Text(
                'Notes: ${metadata.notes.trim()}',
                style: pw.TextStyle(fontSize: 9, color: _textMuted),
              ),
            ],
            pw.SizedBox(height: 18),
            pw.Divider(color: _borderColor, thickness: 0.5),
            pw.SizedBox(height: 6),
            pw.Text(
              'Generated by MetalCalc Metrology Core | Standard reference density at 20 C | Verify mill tolerances prior to procurement.',
              style: pw.TextStyle(fontSize: 8, color: _textMuted),
            ),
          ],
        ],
      ),
    );

    return doc.save();
  }
}
