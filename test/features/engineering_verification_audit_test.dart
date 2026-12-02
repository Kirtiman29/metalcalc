import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metalcalc/calculation_engine/calculators/weight_calculator.dart';
import 'package:metalcalc/data/database/app_database.dart';
import 'package:metalcalc/data/models/metal_shape_model.dart';
import 'package:metalcalc/data/models/standard_section_model.dart';
import 'package:metalcalc/data/repositories/batch_repository.dart';
import 'package:metalcalc/data/repositories/calculation_repository.dart';
import 'package:metalcalc/data/repositories/material_repository.dart';
import 'package:metalcalc/data/repositories/standard_section_repository.dart';
import 'package:metalcalc/features/settings/services/data_backup_service.dart';

void main() {
  group('Engineering Calculation & Tolerance Audit', () {
    const steelDensityKgPerM3 = 7850.0;

    test('Round bars and deformed rebars match engineering D^2/162 benchmark', () {
      // Documented tolerance: <= 0.01 kg/m vs (pi/4 * d^2 * 7.85e-3)
      final round25 = WeightCalculator.roundBar(
        diameterMm: 25,
        lengthMeters: 6,
        densityKgPerM3: steelDensityKgPerM3,
        quantity: 2,
      );
      expect(round25.unitWeightKgPerM, closeTo(3.8534, 0.005));
      expect(round25.pieceWeightKg, closeTo(23.1202, 0.01));
      expect(round25.totalWeightKg, closeTo(46.2404, 0.02));

      for (final dia in <double>[8, 10, 12, 16, 20, 25, 32]) {
        final rebar = WeightCalculator.rebar(
          diameterMm: dia,
          lengthMeters: 12,
          densityKgPerM3: steelDensityKgPerM3,
        );
        final fieldThumbRuleKgPerM = (dia * dia) / 162.19;
        expect(
          rebar.unitWeightKgPerM,
          closeTo(fieldThumbRuleKgPerM, 0.01),
          reason: 'Rebar $dia mm unit weight within 0.01 kg/m tolerance',
        );
      }
    });

    test('Hollow pipes, tubes, circular plates, rings, angles, and shapes match analytical formulas', () {
      // IS 1239 50mm NB Medium Steel Pipe: OD 60.3mm, WT 3.65mm -> ~5.098 kg/m
      final nb50Pipe = WeightCalculator.roundPipe(
        outerDiameterMm: 60.3,
        wallThicknessMm: 3.65,
        lengthMeters: 6,
        densityKgPerM3: steelDensityKgPerM3,
      );
      expect(nb50Pipe.unitWeightKgPerM, closeTo(5.098, 0.01));

      // Square Tube 50x50x3.0 -> A = 2500 - 1936 = 564 mm^2 -> 4.4274 kg/m
      final shs50 = WeightCalculator.squareTube(
        widthMm: 50,
        wallThicknessMm: 3,
        lengthMeters: 6,
        densityKgPerM3: steelDensityKgPerM3,
      );
      expect(shs50.crossSectionAreaMm2, closeTo(564.0, 0.001));
      expect(shs50.unitWeightKgPerM, closeTo(4.4274, 0.005));

      // Rectangular Tube 80x40x3 -> A = 3200 - (74*34 = 2516) = 684 mm^2
      final rhs80x40 = WeightCalculator.rectangularTube(
        widthMm: 80,
        heightMm: 40,
        wallThicknessMm: 3,
        lengthMeters: 1,
        densityKgPerM3: steelDensityKgPerM3,
      );
      expect(rhs80x40.crossSectionAreaMm2, closeTo(684.0, 0.001));
      expect(rhs80x40.unitWeightKgPerM, closeTo(5.3694, 0.005));

      // MS Plate 1000 x 10 mm, L = 2m -> 157.0 kg
      final plate = WeightCalculator.rectangularPlate(
        widthMm: 1000,
        thicknessMm: 10,
        lengthMeters: 2,
        densityKgPerM3: steelDensityKgPerM3,
      );
      expect(plate.pieceWeightKg, closeTo(157.0, 0.001));

      // Circular Plate Dia 500 mm, Thick 10 mm -> (pi/4*0.25)*0.01*7850 = 15.413 kg
      final disc = WeightCalculator.circularPlate(
        diameterMm: 500,
        thicknessMm: 10,
        densityKgPerM3: steelDensityKgPerM3,
      );
      expect(disc.pieceWeightKg, closeTo(15.4134, 0.01));

      // Round Ring OD 100, ID 60, L = 1m -> (pi/4)*(10000-3600)*7.85e-3 = 39.458 kg
      final ring = WeightCalculator.roundRing(
        outerDiameterMm: 100,
        innerDiameterMm: 60,
        lengthMeters: 1,
        densityKgPerM3: steelDensityKgPerM3,
      );
      expect(ring.pieceWeightKg, closeTo(39.4584, 0.01));

      // Equal Angle 50x50x5 -> A = (100 - 5)*5 = 475 mm^2 -> 3.72875 kg/m
      final angle = WeightCalculator.equalAngle(
        legWidthMm: 50,
        thicknessMm: 5,
        lengthMeters: 1,
        densityKgPerM3: steelDensityKgPerM3,
      );
      expect(angle.crossSectionAreaMm2, closeTo(475.0, 0.001));
      expect(angle.unitWeightKgPerM, closeTo(3.7288, 0.005));

      // Hex Bar across flats s = 20 mm -> A = (sqrt(3)/2)*400 = 346.410 mm^2 -> 2.7193 kg/m
      final hex = WeightCalculator.hexagonalBar(
        acrossFlatsMm: 20,
        lengthMeters: 1,
        densityKgPerM3: steelDensityKgPerM3,
      );
      expect(hex.crossSectionAreaMm2, closeTo(346.410, 0.01));
      expect(hex.unitWeightKgPerM, closeTo(2.7193, 0.005));
    });

    test('IS 808 catalogue theoretical weights match Area * 0.785 within fillet tolerance', () {
      const repo = DefaultStandardSectionRepository();
      final allSections = repo.getAllSections();
      expect(allSections.length, greaterThanOrEqualTo(20));

      for (final section in allSections) {
        // Cross-check mass consistency: Area (cm^2) * 0.785 == kg/m
        final expectedKgPerM = section.areaCm2 * 0.785;
        expect(
          section.unitWeightKgPerM,
          closeTo(expectedKgPerM, 0.45),
          reason: '${section.designation} weight must align with area*0.785',
        );

        // For I-Beam/H-Beam sections, simplified rectangular nominal geometry
        // omits rolled root fillets & flange taper (IS 808 documented tolerance < 8%).
        if (section.family == StandardSectionFamily.ismb ||
            section.family == StandardSectionFamily.ishb) {
          final calc = WeightCalculator.iBeam(
            depthMm: section.depthOrLegMm,
            flangeWidthMm: section.widthOrLegMm,
            webThicknessMm: section.webThicknessMm,
            flangeThicknessMm: section.flangeOrLegThicknessMm,
            lengthMeters: 1,
            densityKgPerM3: steelDensityKgPerM3,
          );
          final relativeDiff =
              (calc.unitWeightKgPerM - section.unitWeightKgPerM).abs() /
                  section.unitWeightKgPerM;
          expect(
            relativeDiff,
            lessThan(0.08),
            reason:
                '${section.designation} simplified nominal formula within 8% rolled fillet & taper tolerance',
          );
        }
      }
    });

    test('Boundary & invalid geometry inputs throw ArgumentError cleanly', () {
      expect(
        () => WeightCalculator.roundBar(
          diameterMm: 0,
          lengthMeters: 1,
          densityKgPerM3: steelDensityKgPerM3,
        ),
        throwsArgumentError,
      );
      expect(
        () => WeightCalculator.roundPipe(
          outerDiameterMm: 20,
          wallThicknessMm: 10,
          lengthMeters: 1,
          densityKgPerM3: steelDensityKgPerM3,
        ),
        throwsArgumentError,
      );
      expect(
        () => WeightCalculator.roundRing(
          outerDiameterMm: 40,
          innerDiameterMm: 45,
          lengthMeters: 1,
          densityKgPerM3: steelDensityKgPerM3,
        ),
        throwsArgumentError,
      );
      expect(
        () => WeightCalculator.equalAngle(
          legWidthMm: 25,
          thicknessMm: 25,
          lengthMeters: 1,
          densityKgPerM3: steelDensityKgPerM3,
        ),
        throwsArgumentError,
      );
      expect(
        () => WeightCalculator.customSection(
          areaMm2: double.nan,
          lengthMeters: 1,
          densityKgPerM3: steelDensityKgPerM3,
        ),
        throwsArgumentError,
      );
    });
  });

  group('Offline Persistence, Migration & Backup Error Handling Audit', () {
    test('Database initializes v3 schema, seeds materials, and handles corrupt backup JSON safely', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final materialRepo = DriftMaterialRepository(db.materialDao);
      final calcRepo = DriftCalculationRepository(db.calculationDao);
      final batchRepo = DriftBatchRepository(db.batchDao);

      // Default seed materials are populated offline on schema create
      final materials = await materialRepo.getAllMaterials();
      expect(materials.length, greaterThanOrEqualTo(15));
      expect(await batchRepo.getAllBatches(), isEmpty);

      // Reject malformed JSON and unsupported versions without corrupting DB
      expect(
        () => DataBackupService.importBackupJson(
          '{invalid_json',
          materialRepo: materialRepo,
          calcRepo: calcRepo,
        ),
        throwsFormatException,
      );
      expect(
        () => DataBackupService.importBackupJson(
          jsonEncode({'format': 'unknown_v99'}),
          materialRepo: materialRepo,
          calcRepo: calcRepo,
        ),
        throwsFormatException,
      );

      // Partial invalid records are skipped safely while valid records import cleanly
      final mixedPayload = jsonEncode({
        'format': DataBackupService.formatVersion,
        'customMaterials': [
          {
            'id': 'bad-empty-name',
            'name': '',
            'densityKgPerM3': 7850,
          },
          {
            'id': 'bad-neg-density',
            'name': 'Invalid',
            'densityKgPerM3': -10,
          },
          {
            'id': 'custom-ti-gr5',
            'name': 'Ti-6Al-4V',
            'gradeCode': 'Grade 5',
            'category': 'Titanium',
            'densityKgPerM3': 4430.0,
            'defaultPricePerKg': 2200.0,
          },
        ],
        'calculations': [
          {
            'id': 'missing-title',
            'title': '',
          },
          {
            'id': 'calc-audit-1',
            'title': 'Audit Plate',
            'shapeType': MetalShapeType.metalPlate.name,
            'materialId': 'custom-ti-gr5',
            'materialName': 'Ti-6Al-4V',
            'densityKgPerM3': 4430.0,
            'dimensionsMm': {'width': 100.0, 'thickness': 5.0},
            'lengthMeters': 1.0,
            'quantity': 1,
            'crossSectionAreaMm2': 500.0,
            'unitWeightKgPerM': 2.215,
            'pieceWeightKg': 2.215,
            'totalWeightKg': 2.215,
            'totalPrice': 4873.0,
            'createdAt': DateTime(2026, 12, 1).toIso8601String(),
          },
        ],
      });

      final restored = await DataBackupService.importBackupJson(
        mixedPayload,
        materialRepo: materialRepo,
        calcRepo: calcRepo,
      );
      expect(restored.materialsRestored, 1);
      expect(restored.calculationsRestored, 1);

      final savedCalcs = await calcRepo.getAllCalculations();
      expect(savedCalcs.length, 1);
      expect(savedCalcs.first.title, 'Audit Plate');
    });
  });
}
