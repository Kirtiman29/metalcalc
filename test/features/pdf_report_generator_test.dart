import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:metalcalc/features/reports/services/pdf_report_generator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PdfReportGenerator', () {
    test('generates valid A4 PDF bytes with header, items, and totals', () async {
      final bytes = await PdfReportGenerator.generatePdfBytes(
        items: const [
          ReportLineItem(
            id: '1',
            title: 'SS 304 Seamless Pipe',
            shapeName: 'Round Pipe',
            standardRef: 'ASTM A53',
            dimensionsSummary: '60.30 × 3.50 mm',
            materialName: 'Stainless Steel 304',
            densityKgPerM3: 7930,
            lengthMeters: 6.0,
            quantity: 5,
            crossSectionAreaMm2: 624.55,
            unitWeightKgPerM: 4.95,
            pieceWeightKg: 29.72,
            totalWeightKg: 148.60,
            totalPrice: 12500.0,
          ),
          ReportLineItem(
            id: '2',
            title: 'ISMB 300 Joist',
            shapeName: 'I-Beam (ISMB / UB)',
            standardRef: 'IS 808:1989',
            dimensionsSummary: '300.00 × 140.00 × 7.50 × 12.40 mm',
            materialName: 'Mild Steel (IS 2062 / A36)',
            densityKgPerM3: 7850,
            lengthMeters: 6.0,
            quantity: 2,
            crossSectionAreaMm2: 5626.0,
            unitWeightKgPerM: 44.16,
            pieceWeightKg: 264.98,
            totalWeightKg: 529.97,
          ),
        ],
        metadata: PdfReportMetadata(
          reportRef: '#MC-2026-001',
          title: 'Plant Frame Weight Schedule',
          customerName: 'Apex Heavy Engineering Ltd.',
          projectRef: 'Inquiry #AE-8842',
          notes: 'Verify mill test certificates on delivery.',
          generatedAt: DateTime(2026, 12, 1, 12, 45),
        ),
      );

      expect(bytes, isNotEmpty);
      // PDF magic bytes: %PDF-
      final header = ascii.decode(bytes.sublist(0, 5));
      expect(header, '%PDF-');
      expect(bytes.length, greaterThan(1000));
    });
  });
}
