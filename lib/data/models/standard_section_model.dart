import 'metal_shape_model.dart';

/// Standard rolled structural steel families per IS 808, IS 4923, IS 1161, IS 2062.
enum StandardSectionFamily {
  ismb('Beams (ISMB)', 'Indian Standard Medium Flange Beams'),
  ishb('Columns (ISHB)', 'Indian Standard Heavy Weight Beams'),
  ismc('Channels (ISMC)', 'Indian Standard Medium Weight Channels'),
  isa('Angles (ISA)', 'Indian Standard Equal Leg Angles'),
  rhs('Rect. Hollow (RHS)', 'IS 4923 Rectangular Hollow Sections'),
  shs('Square Hollow (SHS)', 'IS 4923 Square Hollow Sections'),
  chs('Circular Tubes (CHS)', 'IS 1161 Circular Hollow Sections'),
  plate('Std. Plates', 'IS 2062 Structural Steel Plates (1m Width)');

  const StandardSectionFamily(this.label, this.description);
  final String label;
  final String description;
}

/// Published rolled steel profile specification from IS 808:1989.
class StandardSectionModel {
  const StandardSectionModel({
    required this.id,
    required this.designation,
    required this.family,
    required this.shapeType,
    required this.unitWeightKgPerM,
    required this.areaCm2,
    required this.depthOrLegMm,
    required this.widthOrLegMm,
    required this.webThicknessMm,
    required this.flangeOrLegThicknessMm,
    required this.momentOfInertiaXCm4,
    required this.sectionModulusXCm3,
    this.standardRef = 'IS 808:1989',
    this.note = 'Standard Stocking Profile',
    this.isPopular = false,
  });

  final String id;
  final String designation;
  final StandardSectionFamily family;
  final MetalShapeType shapeType;
  final double unitWeightKgPerM;
  final double areaCm2;
  final double depthOrLegMm;
  final double widthOrLegMm;
  final double webThicknessMm;
  final double flangeOrLegThicknessMm;
  final double momentOfInertiaXCm4;
  final double sectionModulusXCm3;
  final String standardRef;
  final String note;
  final bool isPopular;

  double get areaMm2 => areaCm2 * 100.0;

  String get dimensionsSummary => switch (shapeType) {
        MetalShapeType.roundPipe =>
          '${depthOrLegMm.toStringAsFixed(1)} × ${flangeOrLegThicknessMm.toStringAsFixed(1)} mm',
        MetalShapeType.metalPlate =>
          '${widthOrLegMm.toStringAsFixed(0)} × ${flangeOrLegThicknessMm.toStringAsFixed(0)} mm',
        MetalShapeType.squareTube =>
          '${depthOrLegMm.toStringAsFixed(0)} × ${depthOrLegMm.toStringAsFixed(0)} mm',
        _ =>
          '${depthOrLegMm.toStringAsFixed(0)} × ${widthOrLegMm.toStringAsFixed(0)} mm',
      };

  /// Maps published dimensions to the corresponding [CalculatorState.dimensionsRaw] keys.
  Map<String, String> toCalculatorRawDimensions() {
    return switch (shapeType) {
      MetalShapeType.equalAngle => {
          'legA': depthOrLegMm.toString(),
          'thickness': flangeOrLegThicknessMm.toString(),
        },
      MetalShapeType.rectangularTube => {
          'width': widthOrLegMm.toString(),
          'height': depthOrLegMm.toString(),
          'wallThickness': flangeOrLegThicknessMm.toString(),
        },
      MetalShapeType.squareTube => {
          'width': depthOrLegMm.toString(),
          'wallThickness': flangeOrLegThicknessMm.toString(),
        },
      MetalShapeType.roundPipe => {
          'outerDiameter': depthOrLegMm.toString(),
          'wallThickness': flangeOrLegThicknessMm.toString(),
        },
      MetalShapeType.metalPlate => {
          'width': widthOrLegMm.toString(),
          'thickness': flangeOrLegThicknessMm.toString(),
        },
      _ => {
          'depth': depthOrLegMm.toString(),
          'flangeWidth': widthOrLegMm.toString(),
          'webThickness': webThicknessMm.toString(),
          'flangeThickness': flangeOrLegThicknessMm.toString(),
        },
    };
  }
}
