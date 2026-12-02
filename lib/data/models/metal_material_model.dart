/// Represents a metal alloy and its physical density & pricing metadata.
class MetalMaterialModel {
  const MetalMaterialModel({
    required this.id,
    required this.name,
    required this.gradeCode,
    required this.category,
    required this.densityKgPerM3,
    this.defaultPricePerKg = 0.0,
    this.isCustom = false,
    this.isFavorite = false,
  });

  final String id;
  final String name;
  final String gradeCode;
  final String category;
  final double densityKgPerM3;
  final double defaultPricePerKg;
  final bool isCustom;
  final bool isFavorite;
}
