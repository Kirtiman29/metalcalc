import 'dart:convert';
import '../models/metal_shape_model.dart';

/// Domain model representing a persisted metal weight calculation record.
class SavedCalculationModel {
  const SavedCalculationModel({
    required this.id,
    required this.title,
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
    required this.createdAt,
    this.totalPrice,
  });

  final String id;
  final String title;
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
  final double? totalPrice;
  final DateTime createdAt;

  String get dimensionsJson => jsonEncode(dimensionsMm);

  static Map<String, double> decodeDimensions(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) return const {};
    return decoded.map(
      (key, value) => MapEntry(key, (value as num).toDouble()),
    );
  }

  static MetalShapeType parseShapeType(String raw) {
    return MetalShapeType.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => MetalShapeType.roundPipe,
    );
  }
}
