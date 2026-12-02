import 'package:flutter_test/flutter_test.dart';
import 'package:metalcalc/calculation_engine/pricing/pricing_engine.dart';

void main() {
  group('PricingEngine', () {
    test('calculates subtotal, tax, and grand total', () {
      final price = PricingEngine.calculate(
        totalWeightKg: 100,
        ratePerKg: 75,
        taxPercent: 18,
      );

      expect(price.subtotal, closeTo(7500.0, 0.0001));
      expect(price.taxAmount, closeTo(1350.0, 0.0001));
      expect(price.cgstAmount, closeTo(675.0, 0.0001));
      expect(price.sgstAmount, closeTo(675.0, 0.0001));
      expect(price.igstAmount, 0.0);
      expect(price.grandTotal, closeTo(8850.0, 0.0001));
    });

    test('calculates discount, scrap allowance, loading charges, and IGST', () {
      // Base = 100 * 80 = 8000; Discount 5% = 400; Scrap 2% = 160; Extra = 240
      // Taxable = 8000 - 400 + 160 + 240 = 8000; IGST 18% = 1440; Grand = 9440
      final price = PricingEngine.calculate(
        totalWeightKg: 100,
        ratePerKg: 80,
        discountPercent: 5,
        scrapBufferPercent: 2,
        additionalCharges: 240,
        taxPercent: 18,
        gstMode: GstMode.igst,
      );

      expect(price.baseMaterialCost, closeTo(8000.0, 0.0001));
      expect(price.discountAmount, closeTo(400.0, 0.0001));
      expect(price.scrapAllowanceCost, closeTo(160.0, 0.0001));
      expect(price.additionalCharges, closeTo(240.0, 0.0001));
      expect(price.taxableAmount, closeTo(8000.0, 0.0001));
      expect(price.igstAmount, closeTo(1440.0, 0.0001));
      expect(price.cgstAmount, 0.0);
      expect(price.grandTotal, closeTo(9440.0, 0.0001));
    });

    test('supports perMeter and perPiece rate bases and GST exempt', () {
      final perMeter = PricingEngine.calculate(
        totalWeightKg: 50,
        ratePerKg: 250,
        rateBasis: PriceRateBasis.perMeter,
        totalLengthMeters: 12,
        gstMode: GstMode.none,
        taxPercent: 18,
      );
      expect(perMeter.baseMaterialCost, closeTo(3000.0, 0.0001));
      expect(perMeter.taxAmount, 0.0);
      expect(perMeter.grandTotal, closeTo(3000.0, 0.0001));

      final perPiece = PricingEngine.calculate(
        totalWeightKg: 50,
        ratePerKg: 500,
        rateBasis: PriceRateBasis.perPiece,
        quantity: 6,
      );
      expect(perPiece.baseMaterialCost, closeTo(3000.0, 0.0001));
    });

    test('defaults taxPercent to 0 when omitted', () {
      final price = PricingEngine.calculate(
        totalWeightKg: 12.5,
        ratePerKg: 80,
      );

      expect(price.subtotal, closeTo(1000.0, 0.0001));
      expect(price.taxAmount, 0.0);
      expect(price.grandTotal, closeTo(1000.0, 0.0001));
    });

    test('rejects negative or invalid inputs', () {
      expect(
        () => PricingEngine.calculate(totalWeightKg: -1, ratePerKg: 50),
        throwsArgumentError,
      );
      expect(
        () => PricingEngine.calculate(totalWeightKg: 10, ratePerKg: -5),
        throwsArgumentError,
      );
      expect(
        () => PricingEngine.calculate(
          totalWeightKg: 10,
          ratePerKg: 50,
          taxPercent: -1,
        ),
        throwsArgumentError,
      );
      expect(
        () => PricingEngine.calculate(
          totalWeightKg: 10,
          ratePerKg: 50,
          discountPercent: 120,
        ),
        throwsArgumentError,
      );
    });
  });
}
