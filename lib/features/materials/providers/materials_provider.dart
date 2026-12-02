import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/database/database_provider.dart';
import '../../../data/models/metal_material_model.dart';
import '../../../data/repositories/material_repository.dart';

/// Provides the Drift-backed material repository instance.
final materialRepositoryProvider = Provider<MaterialRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DriftMaterialRepository(db.materialDao);
});

/// Streams all alloys dynamically from SQLite via [MaterialRepository].
final materialsListProvider =
    StreamProvider<List<MetalMaterialModel>>((ref) {
  return ref.watch(materialRepositoryProvider).watchAllMaterials();
});

/// Holds the currently selected material ID for the calculator flow.
class SelectedMaterialNotifier extends Notifier<String> {
  @override
  String build() => 'mild-steel-a36';

  void select(String materialId) {
    state = materialId;
  }
}

final selectedMaterialIdProvider =
    NotifierProvider<SelectedMaterialNotifier, String>(
  SelectedMaterialNotifier.new,
);

/// Resolves the active [MetalMaterialModel] from [materialsListProvider].
final selectedMaterialProvider = Provider<AsyncValue<MetalMaterialModel>>((ref) {
  final selectedId = ref.watch(selectedMaterialIdProvider);
  final materialsAsync = ref.watch(materialsListProvider);

  return materialsAsync.whenData((materials) {
    return materials.firstWhere(
      (m) => m.id == selectedId,
      orElse: () => materials.first,
    );
  });
});
