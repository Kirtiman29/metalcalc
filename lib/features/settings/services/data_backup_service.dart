import 'dart:convert';

import '../../../data/models/metal_material_model.dart';
import '../../../data/models/saved_calculation_model.dart';
import '../../../data/repositories/calculation_repository.dart';
import '../../../data/repositories/material_repository.dart';

/// Versioned local JSON backup serializer and importer for offline persistence.
abstract final class DataBackupService {
  static const String formatVersion = 'metalcalc_backup_v1';

  /// Serializes custom materials and all saved calculations to formatted JSON.
  static String encodeBackupJson({
    required List<MetalMaterialModel> materials,
    required List<SavedCalculationModel> calculations,
    DateTime? exportedAt,
  }) {
    final customMaterials = materials.where((m) => m.isCustom).toList();
    final payload = {
      'format': formatVersion,
      'exportedAt': (exportedAt ?? DateTime.now()).toIso8601String(),
      'customMaterials': customMaterials
          .map(
            (m) => {
              'id': m.id,
              'name': m.name,
              'gradeCode': m.gradeCode,
              'category': m.category,
              'densityKgPerM3': m.densityKgPerM3,
              'defaultPricePerKg': m.defaultPricePerKg,
              'isCustom': m.isCustom,
              'isFavorite': m.isFavorite,
            },
          )
          .toList(),
      'calculations': calculations
          .map(
            (c) => {
              'id': c.id,
              'title': c.title,
              'shapeType': c.shapeType.name,
              'materialId': c.materialId,
              'materialName': c.materialName,
              'densityKgPerM3': c.densityKgPerM3,
              'dimensionsMm': c.dimensionsMm,
              'lengthMeters': c.lengthMeters,
              'quantity': c.quantity,
              'crossSectionAreaMm2': c.crossSectionAreaMm2,
              'unitWeightKgPerM': c.unitWeightKgPerM,
              'pieceWeightKg': c.pieceWeightKg,
              'totalWeightKg': c.totalWeightKg,
              'totalPrice': c.totalPrice,
              'createdAt': c.createdAt.toIso8601String(),
            },
          )
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Validates [rawJson] and restores custom alloys and calculations into SQLite.
  static Future<({int materialsRestored, int calculationsRestored})>
      importBackupJson(
    String rawJson, {
    required MaterialRepository materialRepo,
    required CalculationRepository calcRepo,
  }) async {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup root must be a JSON object.');
    }

    final format = decoded['format'];
    if (format != formatVersion) {
      throw const FormatException('Unsupported backup format version.');
    }

    var matCount = 0;
    final rawMats = decoded['customMaterials'];
    if (rawMats is List) {
      for (final item in rawMats) {
        if (item is! Map<String, dynamic>) continue;
        final id = (item['id'] as String?)?.trim();
        final name = (item['name'] as String?)?.trim();
        final density = (item['densityKgPerM3'] as num?)?.toDouble();
        if (id == null ||
            id.isEmpty ||
            name == null ||
            name.isEmpty ||
            density == null ||
            density <= 0) {
          continue;
        }
        await materialRepo.saveMaterial(
          MetalMaterialModel(
            id: id,
            name: name,
            gradeCode: (item['gradeCode'] as String?) ?? 'Custom',
            category: (item['category'] as String?) ?? 'Custom',
            densityKgPerM3: density,
            defaultPricePerKg:
                (item['defaultPricePerKg'] as num?)?.toDouble() ?? 0.0,
            isCustom: true,
            isFavorite: (item['isFavorite'] as bool?) ?? false,
          ),
        );
        matCount++;
      }
    }

    var calcCount = 0;
    final rawCalcs = decoded['calculations'];
    if (rawCalcs is List) {
      for (final item in rawCalcs) {
        if (item is! Map<String, dynamic>) continue;
        final id = (item['id'] as String?)?.trim();
        final title = (item['title'] as String?)?.trim();
        final shapeRaw = (item['shapeType'] as String?) ?? 'roundPipe';
        if (id == null || id.isEmpty || title == null || title.isEmpty) {
          continue;
        }
        final rawDims = item['dimensionsMm'];
        final dimsMap = <String, double>{};
        if (rawDims is Map) {
          for (final entry in rawDims.entries) {
            final v = (entry.value as num?)?.toDouble();
            if (v != null) dimsMap[entry.key.toString()] = v;
          }
        }
        final createdStr = item['createdAt'] as String?;
        final createdAt =
            createdStr != null ? DateTime.tryParse(createdStr) : null;

        await calcRepo.saveCalculation(
          SavedCalculationModel(
            id: id,
            title: title,
            shapeType: SavedCalculationModel.parseShapeType(shapeRaw),
            materialId: (item['materialId'] as String?) ?? 'mild-steel-a36',
            materialName:
                (item['materialName'] as String?) ?? 'Mild Steel (IS 2062)',
            densityKgPerM3:
                (item['densityKgPerM3'] as num?)?.toDouble() ?? 7850.0,
            dimensionsMm: dimsMap,
            lengthMeters: (item['lengthMeters'] as num?)?.toDouble() ?? 1.0,
            quantity: (item['quantity'] as num?)?.toInt() ?? 1,
            crossSectionAreaMm2:
                (item['crossSectionAreaMm2'] as num?)?.toDouble() ?? 0.0,
            unitWeightKgPerM:
                (item['unitWeightKgPerM'] as num?)?.toDouble() ?? 0.0,
            pieceWeightKg: (item['pieceWeightKg'] as num?)?.toDouble() ?? 0.0,
            totalWeightKg: (item['totalWeightKg'] as num?)?.toDouble() ?? 0.0,
            totalPrice: (item['totalPrice'] as num?)?.toDouble(),
            createdAt: createdAt ?? DateTime.now(),
          ),
        );
        calcCount++;
      }
    }

    return (materialsRestored: matCount, calculationsRestored: calcCount);
  }
}
