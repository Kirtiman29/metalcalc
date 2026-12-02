import 'package:intl/intl.dart';

/// Numeric and currency formatting utilities for MetalCalc.
abstract final class AppFormatters {
  /// Global default decimal precision synced from user settings (0-3).
  static int defaultDecimals = 2;

  /// Global default currency symbol synced from user settings.
  static String defaultCurrencySymbol = '₹';

  static String formatNumber(double value, {int? decimals}) {
    final d = (decimals ?? defaultDecimals).clamp(0, 6);
    final pattern = d > 0 ? '#,##0.${'0' * d}' : '#,##0';
    return NumberFormat(pattern).format(value);
  }

  static String formatWeightKg(double kg, {int? decimals}) {
    return '${formatNumber(kg, decimals: decimals)} kg';
  }

  static String formatCurrency(
    double amount, {
    String? symbol,
    int decimals = 2,
  }) {
    final sym = symbol ?? defaultCurrencySymbol;
    return '$sym${formatNumber(amount, decimals: decimals)}';
  }

  static String formatDensity(double kgPerCubicMeter) {
    return '${formatNumber(kgPerCubicMeter, decimals: 0)} kg/m³';
  }
}
