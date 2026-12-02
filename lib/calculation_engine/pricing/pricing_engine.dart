/// Pricing, discount, fabrication allowance, and GST computation engine
/// (internal currency: INR).
enum PriceRateBasis {
  perKg('/ kg'),
  perMeter('/ m'),
  perPiece('/ pc');

  const PriceRateBasis(this.suffix);
  final String suffix;
}

enum GstMode {
  cgstSgst('CGST + SGST'),
  igst('IGST'),
  none('Exempt');

  const GstMode(this.label);
  final String label;
}

class PriceBreakdown {
  const PriceBreakdown({
    required this.subtotal,
    required this.taxAmount,
    required this.grandTotal,
    this.baseMaterialCost = 0.0,
    this.discountAmount = 0.0,
    this.scrapAllowanceCost = 0.0,
    this.additionalCharges = 0.0,
    this.gstMode = GstMode.cgstSgst,
    this.taxPercent = 0.0,
  });

  /// Taxable subtotal after discount and before GST (matches base cost when
  /// discount, scrap allowance, and additional charges are zero).
  final double subtotal;
  final double taxAmount;
  final double grandTotal;

  final double baseMaterialCost;
  final double discountAmount;
  final double scrapAllowanceCost;
  final double additionalCharges;
  final GstMode gstMode;
  final double taxPercent;

  double get taxableAmount => subtotal;
  double get fabricationAndScrapTotal => scrapAllowanceCost + additionalCharges;

  double get cgstAmount =>
      gstMode == GstMode.cgstSgst ? taxAmount / 2.0 : 0.0;

  double get sgstAmount =>
      gstMode == GstMode.cgstSgst ? taxAmount / 2.0 : 0.0;

  double get igstAmount => gstMode == GstMode.igst ? taxAmount : 0.0;
}

abstract final class PricingEngine {
  static double _requireNonNegative(double value, String name) {
    if (!value.isFinite || value < 0) {
      throw ArgumentError.value(value, name, '$name must be >= 0');
    }
    return value;
  }

  static double _requirePercent(double value, String name) {
    if (!value.isFinite || value < 0 || value > 100) {
      throw ArgumentError.value(
        value,
        name,
        '$name must be between 0 and 100',
      );
    }
    return value;
  }

  /// Calculates full commercial pricing breakdown.
  ///
  /// Backwards-compatible defaults allow calling with just [totalWeightKg],
  /// [ratePerKg], and optional [taxPercent].
  static PriceBreakdown calculate({
    required double totalWeightKg,
    required double ratePerKg,
    double taxPercent = 0.0,
    PriceRateBasis rateBasis = PriceRateBasis.perKg,
    double totalLengthMeters = 0.0,
    int quantity = 1,
    double discountPercent = 0.0,
    double scrapBufferPercent = 0.0,
    double additionalCharges = 0.0,
    GstMode gstMode = GstMode.cgstSgst,
  }) {
    final weight = _requireNonNegative(totalWeightKg, 'totalWeightKg');
    final rate = _requireNonNegative(ratePerKg, 'ratePerKg');
    final tax = gstMode == GstMode.none
        ? 0.0
        : _requireNonNegative(taxPercent, 'taxPercent');
    final lenM = _requireNonNegative(totalLengthMeters, 'totalLengthMeters');
    if (quantity < 0) {
      throw ArgumentError.value(quantity, 'quantity', 'quantity must be >= 0');
    }
    final discountPct = _requirePercent(discountPercent, 'discountPercent');
    final scrapPct = _requireNonNegative(scrapBufferPercent, 'scrapBufferPercent');
    final extraCharges =
        _requireNonNegative(additionalCharges, 'additionalCharges');

    final billableUnits = switch (rateBasis) {
      PriceRateBasis.perKg => weight,
      PriceRateBasis.perMeter => lenM,
      PriceRateBasis.perPiece => quantity.toDouble(),
    };

    final baseMaterialCost = billableUnits * rate;
    final discountAmount = baseMaterialCost * (discountPct / 100.0);
    final scrapAllowanceCost = baseMaterialCost * (scrapPct / 100.0);
    final taxableSubtotal = (baseMaterialCost - discountAmount) +
        scrapAllowanceCost +
        extraCharges;
    final taxAmount = taxableSubtotal * (tax / 100.0);
    final grandTotal = taxableSubtotal + taxAmount;

    return PriceBreakdown(
      subtotal: taxableSubtotal,
      taxAmount: taxAmount,
      grandTotal: grandTotal,
      baseMaterialCost: baseMaterialCost,
      discountAmount: discountAmount,
      scrapAllowanceCost: scrapAllowanceCost,
      additionalCharges: extraCharges,
      gstMode: gstMode,
      taxPercent: tax,
    );
  }
}
