import 'dart:convert';

import 'metal_shape_model.dart';

/// Material-wise aggregation summary across items in a batch.
class MaterialBatchSummary {
  const MaterialBatchSummary({
    required this.materialName,
    required this.itemCount,
    required this.totalPieces,
    required this.totalWeightKg,
    required this.totalCost,
  });

  final String materialName;
  final int itemCount;
  final int totalPieces;
  final double totalWeightKg;
  final double? totalCost;
}

/// A single profile/material line item within a calculation batch.
class BatchItemModel {
  const BatchItemModel({
    required this.id,
    required this.batchId,
    this.calculationId,
    required this.itemTitle,
    required this.shapeType,
    required this.materialId,
    required this.materialName,
    required this.densityKgPerM3,
    required this.dimensionsMm,
    required this.lengthMeters,
    required this.quantity,
    required this.crossSectionAreaMm2,
    required this.unitWeightKgPerM,
    required this.pieceWeightKg,
    required this.totalWeightKg,
    this.ratePerKg,
    this.gstPercent,
    this.totalPrice,
    this.sortOrder = 0,
    required this.createdAt,
  });

  final String id;
  final String batchId;
  final String? calculationId;
  final String itemTitle;
  final MetalShapeType shapeType;
  final String materialId;
  final String materialName;
  final double densityKgPerM3;
  final Map<String, double> dimensionsMm;
  final double lengthMeters;
  final int quantity;
  final double crossSectionAreaMm2;
  final double unitWeightKgPerM;
  final double pieceWeightKg;
  final double totalWeightKg;
  final double? ratePerKg;
  final double? gstPercent;
  final double? totalPrice;
  final int sortOrder;
  final DateTime createdAt;

  String get dimensionsJson => jsonEncode(dimensionsMm);

  BatchItemModel copyWith({
    String? id,
    String? batchId,
    String? calculationId,
    String? itemTitle,
    MetalShapeType? shapeType,
    String? materialId,
    String? materialName,
    double? densityKgPerM3,
    Map<String, double>? dimensionsMm,
    double? lengthMeters,
    int? quantity,
    double? crossSectionAreaMm2,
    double? unitWeightKgPerM,
    double? pieceWeightKg,
    double? totalWeightKg,
    double? ratePerKg,
    double? gstPercent,
    double? totalPrice,
    bool clearPrice = false,
    int? sortOrder,
    DateTime? createdAt,
  }) {
    return BatchItemModel(
      id: id ?? this.id,
      batchId: batchId ?? this.batchId,
      calculationId: calculationId ?? this.calculationId,
      itemTitle: itemTitle ?? this.itemTitle,
      shapeType: shapeType ?? this.shapeType,
      materialId: materialId ?? this.materialId,
      materialName: materialName ?? this.materialName,
      densityKgPerM3: densityKgPerM3 ?? this.densityKgPerM3,
      dimensionsMm: dimensionsMm ?? this.dimensionsMm,
      lengthMeters: lengthMeters ?? this.lengthMeters,
      quantity: quantity ?? this.quantity,
      crossSectionAreaMm2: crossSectionAreaMm2 ?? this.crossSectionAreaMm2,
      unitWeightKgPerM: unitWeightKgPerM ?? this.unitWeightKgPerM,
      pieceWeightKg: pieceWeightKg ?? this.pieceWeightKg,
      totalWeightKg: totalWeightKg ?? this.totalWeightKg,
      ratePerKg: clearPrice ? null : (ratePerKg ?? this.ratePerKg),
      gstPercent: clearPrice ? null : (gstPercent ?? this.gstPercent),
      totalPrice: clearPrice ? null : (totalPrice ?? this.totalPrice),
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Domain model for a named calculation batch (BOQ / Multi-Item Estimate).
class CalculationBatchModel {
  const CalculationBatchModel({
    required this.id,
    required this.batchName,
    this.customerName = '',
    this.notes = '',
    required this.totalWeightKg,
    this.totalCost,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String batchName;
  final String customerName;
  final String notes;
  final double totalWeightKg;
  final double? totalCost;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Aggregates [items] by material for display in Batch Detail and Analytics.
  static List<MaterialBatchSummary> summarizeByMaterial(
    List<BatchItemModel> items,
  ) {
    final groups = <String, List<BatchItemModel>>{};
    for (final item in items) {
      groups.putIfAbsent(item.materialName, () => []).add(item);
    }

    final summaries = groups.entries.map((entry) {
      final list = entry.value;
      final weight = list.fold<double>(0.0, (s, e) => s + e.totalWeightKg);
      final pieces = list.fold<int>(0, (s, e) => s + e.quantity);
      final hasCost = list.any((e) => e.totalPrice != null);
      final cost = hasCost
          ? list.fold<double>(0.0, (s, e) => s + (e.totalPrice ?? 0.0))
          : null;
      return MaterialBatchSummary(
        materialName: entry.key,
        itemCount: list.length,
        totalPieces: pieces,
        totalWeightKg: weight,
        totalCost: cost,
      );
    }).toList();

    summaries.sort((a, b) => b.totalWeightKg.compareTo(a.totalWeightKg));
    return summaries;
  }
}
