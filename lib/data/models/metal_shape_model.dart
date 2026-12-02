/// Supported and upcoming metal cross-section profile types.
enum MetalShapeType {
  roundBar,
  roundPipe,
  squareBar,
  squareTube,
  rectangularBar,
  rectangularTube,
  flatBar,
  metalPlate,
  hexagonalBar,
  equalAngle,
  unequalAngle,
  iBeam,
  hBeam,
  cChannel,
  tSection,
  metalSheet,
  circularPlate,
  rebar,
  roundRing,
  customSection,
}

/// Grouping categories for the Shape Library and Shape Selection screen.
enum ShapeCategory {
  bars('Bars'),
  pipesAndTubes('Pipes & Tubes'),
  platesAndSheets('Plates & Sheets'),
  structuralSections('Structural Sections'),
  custom('Custom Shapes');

  const ShapeCategory(this.label);
  final String label;
}

/// Metadata descriptor for a metal profile shape.
class MetalShapeModel {
  const MetalShapeModel({
    required this.type,
    required this.name,
    required this.shortDimensionsTag,
    required this.description,
    required this.category,
    required this.formulaLabel,
    required this.standardRef,
    required this.dimensions,
    this.isPopular = false,
    this.isSupportedInMvp = false,
  });

  final MetalShapeType type;
  final String name;
  final String shortDimensionsTag;
  final String description;
  final ShapeCategory category;
  final String formulaLabel;
  final String standardRef;
  final List<String> dimensions;
  final bool isPopular;
  final bool isSupportedInMvp;
}
