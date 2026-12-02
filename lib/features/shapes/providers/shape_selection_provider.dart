import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/metal_shape_model.dart';
import '../../../data/repositories/shape_repository.dart';

/// Provides the shape repository instance.
final shapeRepositoryProvider = Provider<ShapeRepository>((ref) {
  return const DefaultShapeRepository();
});

/// Provides the full catalog of metal shapes.
final allShapesProvider = Provider<List<MetalShapeModel>>((ref) {
  return ref.watch(shapeRepositoryProvider).getAllShapes();
});

/// Holds the currently selected [MetalShapeType] for the calculator flow.
class SelectedShapeNotifier extends Notifier<MetalShapeType> {
  @override
  MetalShapeType build() => MetalShapeType.roundPipe;

  void select(MetalShapeType type) {
    state = type;
  }

  void selectByName(String? name) {
    if (name == null || name.isEmpty) return;
    for (final type in MetalShapeType.values) {
      if (type.name == name) {
        state = type;
        return;
      }
    }
  }
}

final selectedShapeTypeProvider =
    NotifierProvider<SelectedShapeNotifier, MetalShapeType>(
  SelectedShapeNotifier.new,
);

/// Resolves the full [MetalShapeModel] for the currently selected shape.
final selectedShapeProvider = Provider<MetalShapeModel>((ref) {
  final type = ref.watch(selectedShapeTypeProvider);
  return ref.watch(shapeRepositoryProvider).getByType(type);
});
