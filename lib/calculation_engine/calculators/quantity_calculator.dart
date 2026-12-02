/// Piece-count result from target total weight and single-piece weight.
class QuantityCalculationResult {
  const QuantityCalculationResult({
    required this.targetWeightKg,
    required this.pieceWeightKg,
    required this.exactPieces,
    required this.fullPiecesCount,
    required this.minimumPiecesToCoverTarget,
    required this.actualWeightForFullPiecesKg,
    required this.remainingWeightDeficitKg,
    required this.excessWeightForMinimumCoverKg,
  });

  final double targetWeightKg;
  final double pieceWeightKg;
  final double exactPieces;
  final int fullPiecesCount;
  final int minimumPiecesToCoverTarget;
  final double actualWeightForFullPiecesKg;
  final double remainingWeightDeficitKg;
  final double excessWeightForMinimumCoverKg;
}

/// Pure offline quantity solver for procurement and cutting schedules.
abstract final class QuantityCalculator {
  static const double _eps = 1e-9;

  static double _requirePositive(double value, String name) {
    if (!value.isFinite || value <= 0) {
      throw ArgumentError.value(value, name, '$name must be > 0');
    }
    return value;
  }

  static QuantityCalculationResult calculate({
    required double targetWeightKg,
    required double pieceWeightKg,
  }) {
    final target = _requirePositive(targetWeightKg, 'targetWeightKg');
    final piece = _requirePositive(pieceWeightKg, 'pieceWeightKg');

    final exactPieces = target / piece;
    var fullPiecesCount = exactPieces.floor();
    var actualWeight = fullPiecesCount * piece;
    var deficit = target - actualWeight;

    // Handle floating-point precision when target is an exact multiple.
    if ((piece - deficit).abs() <= _eps) {
      fullPiecesCount += 1;
      actualWeight = fullPiecesCount * piece;
      deficit = 0.0;
    } else if (deficit.abs() <= _eps) {
      deficit = 0.0;
      actualWeight = target;
    }

    final minCover = deficit > 1e-6 ? fullPiecesCount + 1 : fullPiecesCount;
    final excess = (minCover * piece) - target;

    return QuantityCalculationResult(
      targetWeightKg: target,
      pieceWeightKg: piece,
      exactPieces: exactPieces,
      fullPiecesCount: fullPiecesCount,
      minimumPiecesToCoverTarget: minCover,
      actualWeightForFullPiecesKg: actualWeight,
      remainingWeightDeficitKg: deficit < 0 ? 0.0 : deficit,
      excessWeightForMinimumCoverKg: excess.abs() <= _eps ? 0.0 : excess,
    );
  }
}
