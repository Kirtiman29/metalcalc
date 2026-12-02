import '../../../data/models/metal_shape_model.dart';
import '../../../data/models/saved_calculation_model.dart';

/// Time window filter for the Reports Analytics dashboard.
enum AnalyticsTimeframe {
  daily('Today'),
  weekly('7 Days'),
  monthly('30 Days'),
  allTime('All Time');

  const AnalyticsTimeframe(this.label);
  final String label;
}

class BreakdownMetric {
  const BreakdownMetric({
    required this.label,
    required this.count,
    required this.totalWeightKg,
    required this.sharePercent,
  });

  final String label;
  final int count;
  final double totalWeightKg;
  final double sharePercent;
}

/// Aggregated metrics across saved calculations for a given [AnalyticsTimeframe].
class ReportsAnalyticsSummary {
  const ReportsAnalyticsSummary({
    required this.totalCalculations,
    required this.totalWeightKg,
    required this.totalQuantity,
    required this.totalEstimatedCost,
    required this.materialBreakdown,
    required this.shapeBreakdown,
  });

  final int totalCalculations;
  final double totalWeightKg;
  final int totalQuantity;
  final double totalEstimatedCost;
  final List<BreakdownMetric> materialBreakdown;
  final List<BreakdownMetric> shapeBreakdown;

  static List<SavedCalculationModel> filterByTimeframe(
    List<SavedCalculationModel> records,
    AnalyticsTimeframe timeframe, {
    DateTime? now,
  }) {
    final refNow = now ?? DateTime.now();
    return switch (timeframe) {
      AnalyticsTimeframe.daily => records.where((r) {
          return r.createdAt.year == refNow.year &&
              r.createdAt.month == refNow.month &&
              r.createdAt.day == refNow.day;
        }).toList(),
      AnalyticsTimeframe.weekly => records
          .where((r) => !r.createdAt.isBefore(refNow.subtract(const Duration(days: 7))))
          .toList(),
      AnalyticsTimeframe.monthly => records
          .where((r) => !r.createdAt.isBefore(refNow.subtract(const Duration(days: 30))))
          .toList(),
      AnalyticsTimeframe.allTime => records,
    };
  }

  static ReportsAnalyticsSummary compute(
    List<SavedCalculationModel> records,
    AnalyticsTimeframe timeframe, {
    Map<MetalShapeType, String> shapeNames = const {},
    DateTime? now,
  }) {
    final filtered = filterByTimeframe(records, timeframe, now: now);
    final totalWeight =
        filtered.fold<double>(0.0, (sum, r) => sum + r.totalWeightKg);
    final totalQty = filtered.fold<int>(0, (sum, r) => sum + r.quantity);
    final totalCost = filtered.fold<double>(
      0.0,
      (sum, r) => sum + (r.totalPrice ?? 0.0),
    );

    final byMaterial = <String, List<SavedCalculationModel>>{};
    final byShape = <MetalShapeType, List<SavedCalculationModel>>{};
    for (final r in filtered) {
      byMaterial.putIfAbsent(r.materialName, () => []).add(r);
      byShape.putIfAbsent(r.shapeType, () => []).add(r);
    }

    List<BreakdownMetric> toMetrics<K>(
      Map<K, List<SavedCalculationModel>> grouped,
      String Function(K key) labelFor,
    ) {
      final list = grouped.entries.map((entry) {
        final w = entry.value.fold<double>(0.0, (s, e) => s + e.totalWeightKg);
        final pct = totalWeight > 0 ? (w / totalWeight) * 100.0 : 0.0;
        return BreakdownMetric(
          label: labelFor(entry.key),
          count: entry.value.length,
          totalWeightKg: w,
          sharePercent: pct,
        );
      }).toList();
      list.sort((a, b) => b.totalWeightKg.compareTo(a.totalWeightKg));
      return list;
    }

    return ReportsAnalyticsSummary(
      totalCalculations: filtered.length,
      totalWeightKg: totalWeight,
      totalQuantity: totalQty,
      totalEstimatedCost: totalCost,
      materialBreakdown: toMetrics(byMaterial, (k) => k),
      shapeBreakdown: toMetrics(
        byShape,
        (k) => shapeNames[k] ?? k.name,
      ),
    );
  }
}
