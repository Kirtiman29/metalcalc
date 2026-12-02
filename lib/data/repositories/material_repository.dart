import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/daos/material_dao.dart';
import '../models/metal_material_model.dart';

/// Contract for accessing built-in and custom metal alloys.
abstract interface class MaterialRepository {
  Future<List<MetalMaterialModel>> getAllMaterials();
  Stream<List<MetalMaterialModel>> watchAllMaterials();
  Future<void> saveMaterial(MetalMaterialModel material);
  Future<int> deleteCustomMaterial(String id);
}

/// Default offline seed repository matching industrial density standards (20 alloys).
class DefaultMaterialRepository implements MaterialRepository {
  const DefaultMaterialRepository();

  static const List<MetalMaterialModel> seedMaterials = [
    MetalMaterialModel(
      id: 'mild-steel-a36',
      name: 'Mild Steel (IS 2062 / A36)',
      gradeCode: 'A36 / Fe 410',
      category: 'Carbon Steel',
      densityKgPerM3: 7850,
      defaultPricePerKg: 72.0,
    ),
    MetalMaterialModel(
      id: 'carbon-steel-1045',
      name: 'Carbon Steel (EN8 / AISI 1045)',
      gradeCode: 'AISI 1045 / C45',
      category: 'Carbon Steel',
      densityKgPerM3: 7850,
      defaultPricePerKg: 85.0,
    ),
    MetalMaterialModel(
      id: 'ss-304',
      name: 'Stainless Steel 304',
      gradeCode: 'AISI 304 / 1.4301',
      category: 'Stainless',
      densityKgPerM3: 7930,
      defaultPricePerKg: 245.0,
      isFavorite: true,
    ),
    MetalMaterialModel(
      id: 'ss-316',
      name: 'Stainless Steel 316',
      gradeCode: 'AISI 316 / 1.4401',
      category: 'Stainless',
      densityKgPerM3: 8000,
      defaultPricePerKg: 340.0,
    ),
    MetalMaterialModel(
      id: 'ss-202',
      name: 'Stainless Steel 202',
      gradeCode: 'AISI 202 / 1.4373',
      category: 'Stainless',
      densityKgPerM3: 7800,
      defaultPricePerKg: 175.0,
    ),
    MetalMaterialModel(
      id: 'ss-430',
      name: 'Stainless Steel 430',
      gradeCode: 'AISI 430 / 1.4016',
      category: 'Stainless',
      densityKgPerM3: 7750,
      defaultPricePerKg: 165.0,
    ),
    MetalMaterialModel(
      id: 'alloy-steel-4140',
      name: 'Alloy Steel (EN19 / AISI 4140)',
      gradeCode: '4140 / 42CrMo4',
      category: 'Alloy Steel',
      densityKgPerM3: 7850,
      defaultPricePerKg: 130.0,
    ),
    MetalMaterialModel(
      id: 'tool-steel-d2',
      name: 'Tool Steel (D2 / HCHCr)',
      gradeCode: 'AISI D2 / 1.2379',
      category: 'Tool Steel',
      densityKgPerM3: 7700,
      defaultPricePerKg: 380.0,
    ),
    MetalMaterialModel(
      id: 'alum-6061-t6',
      name: 'Aluminium 6061-T6',
      gradeCode: 'EN AW-6061',
      category: 'Aluminium',
      densityKgPerM3: 2700,
      defaultPricePerKg: 295.0,
    ),
    MetalMaterialModel(
      id: 'alum-6063',
      name: 'Aluminium 6063-T5',
      gradeCode: 'EN AW-6063',
      category: 'Aluminium',
      densityKgPerM3: 2700,
      defaultPricePerKg: 275.0,
    ),
    MetalMaterialModel(
      id: 'alum-7075',
      name: 'Aluminium 7075-T6',
      gradeCode: 'EN AW-7075',
      category: 'Aluminium',
      densityKgPerM3: 2810,
      defaultPricePerKg: 490.0,
    ),
    MetalMaterialModel(
      id: 'alum-1100',
      name: 'Aluminium 1100',
      gradeCode: 'AA 1100 / EC',
      category: 'Aluminium',
      densityKgPerM3: 2710,
      defaultPricePerKg: 260.0,
    ),
    MetalMaterialModel(
      id: 'copper-c11000',
      name: 'Copper (ETP / C11000)',
      gradeCode: 'Cu-ETP / C11000',
      category: 'Copper & Brass',
      densityKgPerM3: 8960,
      defaultPricePerKg: 820.0,
    ),
    MetalMaterialModel(
      id: 'brass-c36000',
      name: 'Brass (Yellow)',
      gradeCode: 'C36000 / CuZn39Pb3',
      category: 'Copper & Brass',
      densityKgPerM3: 8500,
      defaultPricePerKg: 580.0,
    ),
    MetalMaterialModel(
      id: 'bronze-c93200',
      name: 'Bearing Bronze',
      gradeCode: 'SAE 660 / C93200',
      category: 'Copper & Brass',
      densityKgPerM3: 8800,
      defaultPricePerKg: 760.0,
    ),
    MetalMaterialModel(
      id: 'cast-iron-grey',
      name: 'Cast Iron (Grey FG 260)',
      gradeCode: 'IS 210 FG 260',
      category: 'Other Metals',
      densityKgPerM3: 7200,
      defaultPricePerKg: 90.0,
    ),
    MetalMaterialModel(
      id: 'zinc-pure',
      name: 'Zinc (SHG Commercial)',
      gradeCode: 'ASTM B6 / Z13001',
      category: 'Other Metals',
      densityKgPerM3: 7140,
      defaultPricePerKg: 285.0,
    ),
    MetalMaterialModel(
      id: 'lead-pure',
      name: 'Lead (Refined)',
      gradeCode: 'ASTM B29',
      category: 'Other Metals',
      densityKgPerM3: 11340,
      defaultPricePerKg: 230.0,
    ),
    MetalMaterialModel(
      id: 'titanium-gr5',
      name: 'Titanium Grade 5 (Ti-6Al-4V)',
      gradeCode: 'ASTM B348 / R56400',
      category: 'Other Metals',
      densityKgPerM3: 4430,
      defaultPricePerKg: 2800.0,
    ),
    MetalMaterialModel(
      id: 'nickel-200',
      name: 'Nickel 200',
      gradeCode: 'UNS N02200',
      category: 'Other Metals',
      densityKgPerM3: 8890,
      defaultPricePerKg: 1950.0,
    ),
  ];

  @override
  Future<List<MetalMaterialModel>> getAllMaterials() async => seedMaterials;

  @override
  Stream<List<MetalMaterialModel>> watchAllMaterials() =>
      Stream.value(seedMaterials);

  @override
  Future<void> saveMaterial(MetalMaterialModel material) async {}

  @override
  Future<int> deleteCustomMaterial(String id) async => 0;
}

/// Drift SQLite-backed [MaterialRepository].
class DriftMaterialRepository implements MaterialRepository {
  DriftMaterialRepository(this._dao);

  final MaterialDao _dao;

  MetalMaterialModel _toModel(MaterialsTableData row) {
    return MetalMaterialModel(
      id: row.id,
      name: row.name,
      gradeCode: row.gradeCode,
      category: row.category,
      densityKgPerM3: row.density,
      defaultPricePerKg: row.defaultPricePerKg,
      isCustom: row.isCustom,
      isFavorite: row.isFavorite,
    );
  }

  @override
  Future<List<MetalMaterialModel>> getAllMaterials() async {
    final rows = await _dao.getAllMaterials();
    return rows.map(_toModel).toList();
  }

  @override
  Stream<List<MetalMaterialModel>> watchAllMaterials() {
    return _dao.watchAllMaterials().map((rows) => rows.map(_toModel).toList());
  }

  @override
  Future<void> saveMaterial(MetalMaterialModel material) {
    return _dao.upsertMaterial(
      MaterialsTableCompanion.insert(
        id: material.id,
        name: material.name,
        gradeCode: Value(material.gradeCode),
        density: material.densityKgPerM3,
        category: material.category,
        defaultPricePerKg: Value(material.defaultPricePerKg),
        isCustom: Value(material.isCustom),
        isFavorite: Value(material.isFavorite),
      ),
    );
  }

  @override
  Future<int> deleteCustomMaterial(String id) => _dao.deleteCustomMaterial(id);
}
