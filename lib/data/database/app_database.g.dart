// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $MaterialsTableTable extends MaterialsTable
    with TableInfo<$MaterialsTableTable, MaterialsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MaterialsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gradeCodeMeta = const VerificationMeta(
    'gradeCode',
  );
  @override
  late final GeneratedColumn<String> gradeCode = GeneratedColumn<String>(
    'grade_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _densityMeta = const VerificationMeta(
    'density',
  );
  @override
  late final GeneratedColumn<double> density = GeneratedColumn<double>(
    'density',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultPricePerKgMeta = const VerificationMeta(
    'defaultPricePerKg',
  );
  @override
  late final GeneratedColumn<double> defaultPricePerKg =
      GeneratedColumn<double>(
        'default_price_per_kg',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _isCustomMeta = const VerificationMeta(
    'isCustom',
  );
  @override
  late final GeneratedColumn<bool> isCustom = GeneratedColumn<bool>(
    'is_custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_custom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    gradeCode,
    density,
    category,
    defaultPricePerKg,
    isCustom,
    isFavorite,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'materials';
  @override
  VerificationContext validateIntegrity(
    Insertable<MaterialsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('grade_code')) {
      context.handle(
        _gradeCodeMeta,
        gradeCode.isAcceptableOrUnknown(data['grade_code']!, _gradeCodeMeta),
      );
    }
    if (data.containsKey('density')) {
      context.handle(
        _densityMeta,
        density.isAcceptableOrUnknown(data['density']!, _densityMeta),
      );
    } else if (isInserting) {
      context.missing(_densityMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('default_price_per_kg')) {
      context.handle(
        _defaultPricePerKgMeta,
        defaultPricePerKg.isAcceptableOrUnknown(
          data['default_price_per_kg']!,
          _defaultPricePerKgMeta,
        ),
      );
    }
    if (data.containsKey('is_custom')) {
      context.handle(
        _isCustomMeta,
        isCustom.isAcceptableOrUnknown(data['is_custom']!, _isCustomMeta),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MaterialsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaterialsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      gradeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade_code'],
      )!,
      density: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}density'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      defaultPricePerKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}default_price_per_kg'],
      )!,
      isCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_custom'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
    );
  }

  @override
  $MaterialsTableTable createAlias(String alias) {
    return $MaterialsTableTable(attachedDatabase, alias);
  }
}

class MaterialsTableData extends DataClass
    implements Insertable<MaterialsTableData> {
  final String id;
  final String name;
  final String gradeCode;
  final double density;
  final String category;
  final double defaultPricePerKg;
  final bool isCustom;
  final bool isFavorite;
  const MaterialsTableData({
    required this.id,
    required this.name,
    required this.gradeCode,
    required this.density,
    required this.category,
    required this.defaultPricePerKg,
    required this.isCustom,
    required this.isFavorite,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['grade_code'] = Variable<String>(gradeCode);
    map['density'] = Variable<double>(density);
    map['category'] = Variable<String>(category);
    map['default_price_per_kg'] = Variable<double>(defaultPricePerKg);
    map['is_custom'] = Variable<bool>(isCustom);
    map['is_favorite'] = Variable<bool>(isFavorite);
    return map;
  }

  MaterialsTableCompanion toCompanion(bool nullToAbsent) {
    return MaterialsTableCompanion(
      id: Value(id),
      name: Value(name),
      gradeCode: Value(gradeCode),
      density: Value(density),
      category: Value(category),
      defaultPricePerKg: Value(defaultPricePerKg),
      isCustom: Value(isCustom),
      isFavorite: Value(isFavorite),
    );
  }

  factory MaterialsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaterialsTableData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      gradeCode: serializer.fromJson<String>(json['gradeCode']),
      density: serializer.fromJson<double>(json['density']),
      category: serializer.fromJson<String>(json['category']),
      defaultPricePerKg: serializer.fromJson<double>(json['defaultPricePerKg']),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'gradeCode': serializer.toJson<String>(gradeCode),
      'density': serializer.toJson<double>(density),
      'category': serializer.toJson<String>(category),
      'defaultPricePerKg': serializer.toJson<double>(defaultPricePerKg),
      'isCustom': serializer.toJson<bool>(isCustom),
      'isFavorite': serializer.toJson<bool>(isFavorite),
    };
  }

  MaterialsTableData copyWith({
    String? id,
    String? name,
    String? gradeCode,
    double? density,
    String? category,
    double? defaultPricePerKg,
    bool? isCustom,
    bool? isFavorite,
  }) => MaterialsTableData(
    id: id ?? this.id,
    name: name ?? this.name,
    gradeCode: gradeCode ?? this.gradeCode,
    density: density ?? this.density,
    category: category ?? this.category,
    defaultPricePerKg: defaultPricePerKg ?? this.defaultPricePerKg,
    isCustom: isCustom ?? this.isCustom,
    isFavorite: isFavorite ?? this.isFavorite,
  );
  MaterialsTableData copyWithCompanion(MaterialsTableCompanion data) {
    return MaterialsTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      gradeCode: data.gradeCode.present ? data.gradeCode.value : this.gradeCode,
      density: data.density.present ? data.density.value : this.density,
      category: data.category.present ? data.category.value : this.category,
      defaultPricePerKg: data.defaultPricePerKg.present
          ? data.defaultPricePerKg.value
          : this.defaultPricePerKg,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaterialsTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('gradeCode: $gradeCode, ')
          ..write('density: $density, ')
          ..write('category: $category, ')
          ..write('defaultPricePerKg: $defaultPricePerKg, ')
          ..write('isCustom: $isCustom, ')
          ..write('isFavorite: $isFavorite')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    gradeCode,
    density,
    category,
    defaultPricePerKg,
    isCustom,
    isFavorite,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaterialsTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.gradeCode == this.gradeCode &&
          other.density == this.density &&
          other.category == this.category &&
          other.defaultPricePerKg == this.defaultPricePerKg &&
          other.isCustom == this.isCustom &&
          other.isFavorite == this.isFavorite);
}

class MaterialsTableCompanion extends UpdateCompanion<MaterialsTableData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> gradeCode;
  final Value<double> density;
  final Value<String> category;
  final Value<double> defaultPricePerKg;
  final Value<bool> isCustom;
  final Value<bool> isFavorite;
  final Value<int> rowid;
  const MaterialsTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.gradeCode = const Value.absent(),
    this.density = const Value.absent(),
    this.category = const Value.absent(),
    this.defaultPricePerKg = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MaterialsTableCompanion.insert({
    required String id,
    required String name,
    this.gradeCode = const Value.absent(),
    required double density,
    required String category,
    this.defaultPricePerKg = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       density = Value(density),
       category = Value(category);
  static Insertable<MaterialsTableData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? gradeCode,
    Expression<double>? density,
    Expression<String>? category,
    Expression<double>? defaultPricePerKg,
    Expression<bool>? isCustom,
    Expression<bool>? isFavorite,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (gradeCode != null) 'grade_code': gradeCode,
      if (density != null) 'density': density,
      if (category != null) 'category': category,
      if (defaultPricePerKg != null) 'default_price_per_kg': defaultPricePerKg,
      if (isCustom != null) 'is_custom': isCustom,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MaterialsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? gradeCode,
    Value<double>? density,
    Value<String>? category,
    Value<double>? defaultPricePerKg,
    Value<bool>? isCustom,
    Value<bool>? isFavorite,
    Value<int>? rowid,
  }) {
    return MaterialsTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      gradeCode: gradeCode ?? this.gradeCode,
      density: density ?? this.density,
      category: category ?? this.category,
      defaultPricePerKg: defaultPricePerKg ?? this.defaultPricePerKg,
      isCustom: isCustom ?? this.isCustom,
      isFavorite: isFavorite ?? this.isFavorite,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (gradeCode.present) {
      map['grade_code'] = Variable<String>(gradeCode.value);
    }
    if (density.present) {
      map['density'] = Variable<double>(density.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (defaultPricePerKg.present) {
      map['default_price_per_kg'] = Variable<double>(defaultPricePerKg.value);
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaterialsTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('gradeCode: $gradeCode, ')
          ..write('density: $density, ')
          ..write('category: $category, ')
          ..write('defaultPricePerKg: $defaultPricePerKg, ')
          ..write('isCustom: $isCustom, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CalculationsTableTable extends CalculationsTable
    with TableInfo<$CalculationsTableTable, CalculationsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CalculationsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shapeTypeMeta = const VerificationMeta(
    'shapeType',
  );
  @override
  late final GeneratedColumn<String> shapeType = GeneratedColumn<String>(
    'shape_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _materialIdMeta = const VerificationMeta(
    'materialId',
  );
  @override
  late final GeneratedColumn<String> materialId = GeneratedColumn<String>(
    'material_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _materialNameMeta = const VerificationMeta(
    'materialName',
  );
  @override
  late final GeneratedColumn<String> materialName = GeneratedColumn<String>(
    'material_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _densityMeta = const VerificationMeta(
    'density',
  );
  @override
  late final GeneratedColumn<double> density = GeneratedColumn<double>(
    'density',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dimensionsJsonMeta = const VerificationMeta(
    'dimensionsJson',
  );
  @override
  late final GeneratedColumn<String> dimensionsJson = GeneratedColumn<String>(
    'dimensions_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lengthMeta = const VerificationMeta('length');
  @override
  late final GeneratedColumn<double> length = GeneratedColumn<double>(
    'length',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _crossSectionAreaMeta = const VerificationMeta(
    'crossSectionArea',
  );
  @override
  late final GeneratedColumn<double> crossSectionArea = GeneratedColumn<double>(
    'cross_section_area',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitWeightMeta = const VerificationMeta(
    'unitWeight',
  );
  @override
  late final GeneratedColumn<double> unitWeight = GeneratedColumn<double>(
    'unit_weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pieceWeightMeta = const VerificationMeta(
    'pieceWeight',
  );
  @override
  late final GeneratedColumn<double> pieceWeight = GeneratedColumn<double>(
    'piece_weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalWeightMeta = const VerificationMeta(
    'totalWeight',
  );
  @override
  late final GeneratedColumn<double> totalWeight = GeneratedColumn<double>(
    'total_weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalPriceMeta = const VerificationMeta(
    'totalPrice',
  );
  @override
  late final GeneratedColumn<double> totalPrice = GeneratedColumn<double>(
    'total_price',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    shapeType,
    materialId,
    materialName,
    density,
    dimensionsJson,
    length,
    quantity,
    crossSectionArea,
    unitWeight,
    pieceWeight,
    totalWeight,
    totalPrice,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calculations';
  @override
  VerificationContext validateIntegrity(
    Insertable<CalculationsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('shape_type')) {
      context.handle(
        _shapeTypeMeta,
        shapeType.isAcceptableOrUnknown(data['shape_type']!, _shapeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_shapeTypeMeta);
    }
    if (data.containsKey('material_id')) {
      context.handle(
        _materialIdMeta,
        materialId.isAcceptableOrUnknown(data['material_id']!, _materialIdMeta),
      );
    } else if (isInserting) {
      context.missing(_materialIdMeta);
    }
    if (data.containsKey('material_name')) {
      context.handle(
        _materialNameMeta,
        materialName.isAcceptableOrUnknown(
          data['material_name']!,
          _materialNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_materialNameMeta);
    }
    if (data.containsKey('density')) {
      context.handle(
        _densityMeta,
        density.isAcceptableOrUnknown(data['density']!, _densityMeta),
      );
    } else if (isInserting) {
      context.missing(_densityMeta);
    }
    if (data.containsKey('dimensions_json')) {
      context.handle(
        _dimensionsJsonMeta,
        dimensionsJson.isAcceptableOrUnknown(
          data['dimensions_json']!,
          _dimensionsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dimensionsJsonMeta);
    }
    if (data.containsKey('length')) {
      context.handle(
        _lengthMeta,
        length.isAcceptableOrUnknown(data['length']!, _lengthMeta),
      );
    } else if (isInserting) {
      context.missing(_lengthMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('cross_section_area')) {
      context.handle(
        _crossSectionAreaMeta,
        crossSectionArea.isAcceptableOrUnknown(
          data['cross_section_area']!,
          _crossSectionAreaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_crossSectionAreaMeta);
    }
    if (data.containsKey('unit_weight')) {
      context.handle(
        _unitWeightMeta,
        unitWeight.isAcceptableOrUnknown(data['unit_weight']!, _unitWeightMeta),
      );
    } else if (isInserting) {
      context.missing(_unitWeightMeta);
    }
    if (data.containsKey('piece_weight')) {
      context.handle(
        _pieceWeightMeta,
        pieceWeight.isAcceptableOrUnknown(
          data['piece_weight']!,
          _pieceWeightMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pieceWeightMeta);
    }
    if (data.containsKey('total_weight')) {
      context.handle(
        _totalWeightMeta,
        totalWeight.isAcceptableOrUnknown(
          data['total_weight']!,
          _totalWeightMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalWeightMeta);
    }
    if (data.containsKey('total_price')) {
      context.handle(
        _totalPriceMeta,
        totalPrice.isAcceptableOrUnknown(data['total_price']!, _totalPriceMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CalculationsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CalculationsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      shapeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shape_type'],
      )!,
      materialId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material_id'],
      )!,
      materialName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material_name'],
      )!,
      density: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}density'],
      )!,
      dimensionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dimensions_json'],
      )!,
      length: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}length'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      crossSectionArea: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cross_section_area'],
      )!,
      unitWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}unit_weight'],
      )!,
      pieceWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}piece_weight'],
      )!,
      totalWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_weight'],
      )!,
      totalPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_price'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CalculationsTableTable createAlias(String alias) {
    return $CalculationsTableTable(attachedDatabase, alias);
  }
}

class CalculationsTableData extends DataClass
    implements Insertable<CalculationsTableData> {
  final String id;
  final String title;
  final String shapeType;
  final String materialId;
  final String materialName;
  final double density;
  final String dimensionsJson;
  final double length;
  final int quantity;
  final double crossSectionArea;
  final double unitWeight;
  final double pieceWeight;
  final double totalWeight;
  final double? totalPrice;
  final DateTime createdAt;
  const CalculationsTableData({
    required this.id,
    required this.title,
    required this.shapeType,
    required this.materialId,
    required this.materialName,
    required this.density,
    required this.dimensionsJson,
    required this.length,
    required this.quantity,
    required this.crossSectionArea,
    required this.unitWeight,
    required this.pieceWeight,
    required this.totalWeight,
    this.totalPrice,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['shape_type'] = Variable<String>(shapeType);
    map['material_id'] = Variable<String>(materialId);
    map['material_name'] = Variable<String>(materialName);
    map['density'] = Variable<double>(density);
    map['dimensions_json'] = Variable<String>(dimensionsJson);
    map['length'] = Variable<double>(length);
    map['quantity'] = Variable<int>(quantity);
    map['cross_section_area'] = Variable<double>(crossSectionArea);
    map['unit_weight'] = Variable<double>(unitWeight);
    map['piece_weight'] = Variable<double>(pieceWeight);
    map['total_weight'] = Variable<double>(totalWeight);
    if (!nullToAbsent || totalPrice != null) {
      map['total_price'] = Variable<double>(totalPrice);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CalculationsTableCompanion toCompanion(bool nullToAbsent) {
    return CalculationsTableCompanion(
      id: Value(id),
      title: Value(title),
      shapeType: Value(shapeType),
      materialId: Value(materialId),
      materialName: Value(materialName),
      density: Value(density),
      dimensionsJson: Value(dimensionsJson),
      length: Value(length),
      quantity: Value(quantity),
      crossSectionArea: Value(crossSectionArea),
      unitWeight: Value(unitWeight),
      pieceWeight: Value(pieceWeight),
      totalWeight: Value(totalWeight),
      totalPrice: totalPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(totalPrice),
      createdAt: Value(createdAt),
    );
  }

  factory CalculationsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CalculationsTableData(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      shapeType: serializer.fromJson<String>(json['shapeType']),
      materialId: serializer.fromJson<String>(json['materialId']),
      materialName: serializer.fromJson<String>(json['materialName']),
      density: serializer.fromJson<double>(json['density']),
      dimensionsJson: serializer.fromJson<String>(json['dimensionsJson']),
      length: serializer.fromJson<double>(json['length']),
      quantity: serializer.fromJson<int>(json['quantity']),
      crossSectionArea: serializer.fromJson<double>(json['crossSectionArea']),
      unitWeight: serializer.fromJson<double>(json['unitWeight']),
      pieceWeight: serializer.fromJson<double>(json['pieceWeight']),
      totalWeight: serializer.fromJson<double>(json['totalWeight']),
      totalPrice: serializer.fromJson<double?>(json['totalPrice']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'shapeType': serializer.toJson<String>(shapeType),
      'materialId': serializer.toJson<String>(materialId),
      'materialName': serializer.toJson<String>(materialName),
      'density': serializer.toJson<double>(density),
      'dimensionsJson': serializer.toJson<String>(dimensionsJson),
      'length': serializer.toJson<double>(length),
      'quantity': serializer.toJson<int>(quantity),
      'crossSectionArea': serializer.toJson<double>(crossSectionArea),
      'unitWeight': serializer.toJson<double>(unitWeight),
      'pieceWeight': serializer.toJson<double>(pieceWeight),
      'totalWeight': serializer.toJson<double>(totalWeight),
      'totalPrice': serializer.toJson<double?>(totalPrice),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CalculationsTableData copyWith({
    String? id,
    String? title,
    String? shapeType,
    String? materialId,
    String? materialName,
    double? density,
    String? dimensionsJson,
    double? length,
    int? quantity,
    double? crossSectionArea,
    double? unitWeight,
    double? pieceWeight,
    double? totalWeight,
    Value<double?> totalPrice = const Value.absent(),
    DateTime? createdAt,
  }) => CalculationsTableData(
    id: id ?? this.id,
    title: title ?? this.title,
    shapeType: shapeType ?? this.shapeType,
    materialId: materialId ?? this.materialId,
    materialName: materialName ?? this.materialName,
    density: density ?? this.density,
    dimensionsJson: dimensionsJson ?? this.dimensionsJson,
    length: length ?? this.length,
    quantity: quantity ?? this.quantity,
    crossSectionArea: crossSectionArea ?? this.crossSectionArea,
    unitWeight: unitWeight ?? this.unitWeight,
    pieceWeight: pieceWeight ?? this.pieceWeight,
    totalWeight: totalWeight ?? this.totalWeight,
    totalPrice: totalPrice.present ? totalPrice.value : this.totalPrice,
    createdAt: createdAt ?? this.createdAt,
  );
  CalculationsTableData copyWithCompanion(CalculationsTableCompanion data) {
    return CalculationsTableData(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      shapeType: data.shapeType.present ? data.shapeType.value : this.shapeType,
      materialId: data.materialId.present
          ? data.materialId.value
          : this.materialId,
      materialName: data.materialName.present
          ? data.materialName.value
          : this.materialName,
      density: data.density.present ? data.density.value : this.density,
      dimensionsJson: data.dimensionsJson.present
          ? data.dimensionsJson.value
          : this.dimensionsJson,
      length: data.length.present ? data.length.value : this.length,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      crossSectionArea: data.crossSectionArea.present
          ? data.crossSectionArea.value
          : this.crossSectionArea,
      unitWeight: data.unitWeight.present
          ? data.unitWeight.value
          : this.unitWeight,
      pieceWeight: data.pieceWeight.present
          ? data.pieceWeight.value
          : this.pieceWeight,
      totalWeight: data.totalWeight.present
          ? data.totalWeight.value
          : this.totalWeight,
      totalPrice: data.totalPrice.present
          ? data.totalPrice.value
          : this.totalPrice,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CalculationsTableData(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('shapeType: $shapeType, ')
          ..write('materialId: $materialId, ')
          ..write('materialName: $materialName, ')
          ..write('density: $density, ')
          ..write('dimensionsJson: $dimensionsJson, ')
          ..write('length: $length, ')
          ..write('quantity: $quantity, ')
          ..write('crossSectionArea: $crossSectionArea, ')
          ..write('unitWeight: $unitWeight, ')
          ..write('pieceWeight: $pieceWeight, ')
          ..write('totalWeight: $totalWeight, ')
          ..write('totalPrice: $totalPrice, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    shapeType,
    materialId,
    materialName,
    density,
    dimensionsJson,
    length,
    quantity,
    crossSectionArea,
    unitWeight,
    pieceWeight,
    totalWeight,
    totalPrice,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CalculationsTableData &&
          other.id == this.id &&
          other.title == this.title &&
          other.shapeType == this.shapeType &&
          other.materialId == this.materialId &&
          other.materialName == this.materialName &&
          other.density == this.density &&
          other.dimensionsJson == this.dimensionsJson &&
          other.length == this.length &&
          other.quantity == this.quantity &&
          other.crossSectionArea == this.crossSectionArea &&
          other.unitWeight == this.unitWeight &&
          other.pieceWeight == this.pieceWeight &&
          other.totalWeight == this.totalWeight &&
          other.totalPrice == this.totalPrice &&
          other.createdAt == this.createdAt);
}

class CalculationsTableCompanion
    extends UpdateCompanion<CalculationsTableData> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> shapeType;
  final Value<String> materialId;
  final Value<String> materialName;
  final Value<double> density;
  final Value<String> dimensionsJson;
  final Value<double> length;
  final Value<int> quantity;
  final Value<double> crossSectionArea;
  final Value<double> unitWeight;
  final Value<double> pieceWeight;
  final Value<double> totalWeight;
  final Value<double?> totalPrice;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CalculationsTableCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.shapeType = const Value.absent(),
    this.materialId = const Value.absent(),
    this.materialName = const Value.absent(),
    this.density = const Value.absent(),
    this.dimensionsJson = const Value.absent(),
    this.length = const Value.absent(),
    this.quantity = const Value.absent(),
    this.crossSectionArea = const Value.absent(),
    this.unitWeight = const Value.absent(),
    this.pieceWeight = const Value.absent(),
    this.totalWeight = const Value.absent(),
    this.totalPrice = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CalculationsTableCompanion.insert({
    required String id,
    required String title,
    required String shapeType,
    required String materialId,
    required String materialName,
    required double density,
    required String dimensionsJson,
    required double length,
    required int quantity,
    required double crossSectionArea,
    required double unitWeight,
    required double pieceWeight,
    required double totalWeight,
    this.totalPrice = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       shapeType = Value(shapeType),
       materialId = Value(materialId),
       materialName = Value(materialName),
       density = Value(density),
       dimensionsJson = Value(dimensionsJson),
       length = Value(length),
       quantity = Value(quantity),
       crossSectionArea = Value(crossSectionArea),
       unitWeight = Value(unitWeight),
       pieceWeight = Value(pieceWeight),
       totalWeight = Value(totalWeight),
       createdAt = Value(createdAt);
  static Insertable<CalculationsTableData> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? shapeType,
    Expression<String>? materialId,
    Expression<String>? materialName,
    Expression<double>? density,
    Expression<String>? dimensionsJson,
    Expression<double>? length,
    Expression<int>? quantity,
    Expression<double>? crossSectionArea,
    Expression<double>? unitWeight,
    Expression<double>? pieceWeight,
    Expression<double>? totalWeight,
    Expression<double>? totalPrice,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (shapeType != null) 'shape_type': shapeType,
      if (materialId != null) 'material_id': materialId,
      if (materialName != null) 'material_name': materialName,
      if (density != null) 'density': density,
      if (dimensionsJson != null) 'dimensions_json': dimensionsJson,
      if (length != null) 'length': length,
      if (quantity != null) 'quantity': quantity,
      if (crossSectionArea != null) 'cross_section_area': crossSectionArea,
      if (unitWeight != null) 'unit_weight': unitWeight,
      if (pieceWeight != null) 'piece_weight': pieceWeight,
      if (totalWeight != null) 'total_weight': totalWeight,
      if (totalPrice != null) 'total_price': totalPrice,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CalculationsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? shapeType,
    Value<String>? materialId,
    Value<String>? materialName,
    Value<double>? density,
    Value<String>? dimensionsJson,
    Value<double>? length,
    Value<int>? quantity,
    Value<double>? crossSectionArea,
    Value<double>? unitWeight,
    Value<double>? pieceWeight,
    Value<double>? totalWeight,
    Value<double?>? totalPrice,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CalculationsTableCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      shapeType: shapeType ?? this.shapeType,
      materialId: materialId ?? this.materialId,
      materialName: materialName ?? this.materialName,
      density: density ?? this.density,
      dimensionsJson: dimensionsJson ?? this.dimensionsJson,
      length: length ?? this.length,
      quantity: quantity ?? this.quantity,
      crossSectionArea: crossSectionArea ?? this.crossSectionArea,
      unitWeight: unitWeight ?? this.unitWeight,
      pieceWeight: pieceWeight ?? this.pieceWeight,
      totalWeight: totalWeight ?? this.totalWeight,
      totalPrice: totalPrice ?? this.totalPrice,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (shapeType.present) {
      map['shape_type'] = Variable<String>(shapeType.value);
    }
    if (materialId.present) {
      map['material_id'] = Variable<String>(materialId.value);
    }
    if (materialName.present) {
      map['material_name'] = Variable<String>(materialName.value);
    }
    if (density.present) {
      map['density'] = Variable<double>(density.value);
    }
    if (dimensionsJson.present) {
      map['dimensions_json'] = Variable<String>(dimensionsJson.value);
    }
    if (length.present) {
      map['length'] = Variable<double>(length.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (crossSectionArea.present) {
      map['cross_section_area'] = Variable<double>(crossSectionArea.value);
    }
    if (unitWeight.present) {
      map['unit_weight'] = Variable<double>(unitWeight.value);
    }
    if (pieceWeight.present) {
      map['piece_weight'] = Variable<double>(pieceWeight.value);
    }
    if (totalWeight.present) {
      map['total_weight'] = Variable<double>(totalWeight.value);
    }
    if (totalPrice.present) {
      map['total_price'] = Variable<double>(totalPrice.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalculationsTableCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('shapeType: $shapeType, ')
          ..write('materialId: $materialId, ')
          ..write('materialName: $materialName, ')
          ..write('density: $density, ')
          ..write('dimensionsJson: $dimensionsJson, ')
          ..write('length: $length, ')
          ..write('quantity: $quantity, ')
          ..write('crossSectionArea: $crossSectionArea, ')
          ..write('unitWeight: $unitWeight, ')
          ..write('pieceWeight: $pieceWeight, ')
          ..write('totalWeight: $totalWeight, ')
          ..write('totalPrice: $totalPrice, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CalculationBatchesTableTable extends CalculationBatchesTable
    with TableInfo<$CalculationBatchesTableTable, CalculationBatchesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CalculationBatchesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _batchNameMeta = const VerificationMeta(
    'batchName',
  );
  @override
  late final GeneratedColumn<String> batchName = GeneratedColumn<String>(
    'batch_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerNameMeta = const VerificationMeta(
    'customerName',
  );
  @override
  late final GeneratedColumn<String> customerName = GeneratedColumn<String>(
    'customer_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _totalWeightMeta = const VerificationMeta(
    'totalWeight',
  );
  @override
  late final GeneratedColumn<double> totalWeight = GeneratedColumn<double>(
    'total_weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _totalCostMeta = const VerificationMeta(
    'totalCost',
  );
  @override
  late final GeneratedColumn<double> totalCost = GeneratedColumn<double>(
    'total_cost',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    batchName,
    customerName,
    notes,
    totalWeight,
    totalCost,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calculation_batches';
  @override
  VerificationContext validateIntegrity(
    Insertable<CalculationBatchesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('batch_name')) {
      context.handle(
        _batchNameMeta,
        batchName.isAcceptableOrUnknown(data['batch_name']!, _batchNameMeta),
      );
    } else if (isInserting) {
      context.missing(_batchNameMeta);
    }
    if (data.containsKey('customer_name')) {
      context.handle(
        _customerNameMeta,
        customerName.isAcceptableOrUnknown(
          data['customer_name']!,
          _customerNameMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('total_weight')) {
      context.handle(
        _totalWeightMeta,
        totalWeight.isAcceptableOrUnknown(
          data['total_weight']!,
          _totalWeightMeta,
        ),
      );
    }
    if (data.containsKey('total_cost')) {
      context.handle(
        _totalCostMeta,
        totalCost.isAcceptableOrUnknown(data['total_cost']!, _totalCostMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CalculationBatchesTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CalculationBatchesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      batchName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_name'],
      )!,
      customerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_name'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      totalWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_weight'],
      )!,
      totalCost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_cost'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CalculationBatchesTableTable createAlias(String alias) {
    return $CalculationBatchesTableTable(attachedDatabase, alias);
  }
}

class CalculationBatchesTableData extends DataClass
    implements Insertable<CalculationBatchesTableData> {
  final String id;
  final String batchName;
  final String customerName;
  final String notes;
  final double totalWeight;
  final double? totalCost;
  final DateTime createdAt;
  final DateTime updatedAt;
  const CalculationBatchesTableData({
    required this.id,
    required this.batchName,
    required this.customerName,
    required this.notes,
    required this.totalWeight,
    this.totalCost,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['batch_name'] = Variable<String>(batchName);
    map['customer_name'] = Variable<String>(customerName);
    map['notes'] = Variable<String>(notes);
    map['total_weight'] = Variable<double>(totalWeight);
    if (!nullToAbsent || totalCost != null) {
      map['total_cost'] = Variable<double>(totalCost);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CalculationBatchesTableCompanion toCompanion(bool nullToAbsent) {
    return CalculationBatchesTableCompanion(
      id: Value(id),
      batchName: Value(batchName),
      customerName: Value(customerName),
      notes: Value(notes),
      totalWeight: Value(totalWeight),
      totalCost: totalCost == null && nullToAbsent
          ? const Value.absent()
          : Value(totalCost),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CalculationBatchesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CalculationBatchesTableData(
      id: serializer.fromJson<String>(json['id']),
      batchName: serializer.fromJson<String>(json['batchName']),
      customerName: serializer.fromJson<String>(json['customerName']),
      notes: serializer.fromJson<String>(json['notes']),
      totalWeight: serializer.fromJson<double>(json['totalWeight']),
      totalCost: serializer.fromJson<double?>(json['totalCost']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'batchName': serializer.toJson<String>(batchName),
      'customerName': serializer.toJson<String>(customerName),
      'notes': serializer.toJson<String>(notes),
      'totalWeight': serializer.toJson<double>(totalWeight),
      'totalCost': serializer.toJson<double?>(totalCost),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CalculationBatchesTableData copyWith({
    String? id,
    String? batchName,
    String? customerName,
    String? notes,
    double? totalWeight,
    Value<double?> totalCost = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => CalculationBatchesTableData(
    id: id ?? this.id,
    batchName: batchName ?? this.batchName,
    customerName: customerName ?? this.customerName,
    notes: notes ?? this.notes,
    totalWeight: totalWeight ?? this.totalWeight,
    totalCost: totalCost.present ? totalCost.value : this.totalCost,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CalculationBatchesTableData copyWithCompanion(
    CalculationBatchesTableCompanion data,
  ) {
    return CalculationBatchesTableData(
      id: data.id.present ? data.id.value : this.id,
      batchName: data.batchName.present ? data.batchName.value : this.batchName,
      customerName: data.customerName.present
          ? data.customerName.value
          : this.customerName,
      notes: data.notes.present ? data.notes.value : this.notes,
      totalWeight: data.totalWeight.present
          ? data.totalWeight.value
          : this.totalWeight,
      totalCost: data.totalCost.present ? data.totalCost.value : this.totalCost,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CalculationBatchesTableData(')
          ..write('id: $id, ')
          ..write('batchName: $batchName, ')
          ..write('customerName: $customerName, ')
          ..write('notes: $notes, ')
          ..write('totalWeight: $totalWeight, ')
          ..write('totalCost: $totalCost, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    batchName,
    customerName,
    notes,
    totalWeight,
    totalCost,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CalculationBatchesTableData &&
          other.id == this.id &&
          other.batchName == this.batchName &&
          other.customerName == this.customerName &&
          other.notes == this.notes &&
          other.totalWeight == this.totalWeight &&
          other.totalCost == this.totalCost &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CalculationBatchesTableCompanion
    extends UpdateCompanion<CalculationBatchesTableData> {
  final Value<String> id;
  final Value<String> batchName;
  final Value<String> customerName;
  final Value<String> notes;
  final Value<double> totalWeight;
  final Value<double?> totalCost;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CalculationBatchesTableCompanion({
    this.id = const Value.absent(),
    this.batchName = const Value.absent(),
    this.customerName = const Value.absent(),
    this.notes = const Value.absent(),
    this.totalWeight = const Value.absent(),
    this.totalCost = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CalculationBatchesTableCompanion.insert({
    required String id,
    required String batchName,
    this.customerName = const Value.absent(),
    this.notes = const Value.absent(),
    this.totalWeight = const Value.absent(),
    this.totalCost = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       batchName = Value(batchName),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CalculationBatchesTableData> custom({
    Expression<String>? id,
    Expression<String>? batchName,
    Expression<String>? customerName,
    Expression<String>? notes,
    Expression<double>? totalWeight,
    Expression<double>? totalCost,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (batchName != null) 'batch_name': batchName,
      if (customerName != null) 'customer_name': customerName,
      if (notes != null) 'notes': notes,
      if (totalWeight != null) 'total_weight': totalWeight,
      if (totalCost != null) 'total_cost': totalCost,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CalculationBatchesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? batchName,
    Value<String>? customerName,
    Value<String>? notes,
    Value<double>? totalWeight,
    Value<double?>? totalCost,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CalculationBatchesTableCompanion(
      id: id ?? this.id,
      batchName: batchName ?? this.batchName,
      customerName: customerName ?? this.customerName,
      notes: notes ?? this.notes,
      totalWeight: totalWeight ?? this.totalWeight,
      totalCost: totalCost ?? this.totalCost,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (batchName.present) {
      map['batch_name'] = Variable<String>(batchName.value);
    }
    if (customerName.present) {
      map['customer_name'] = Variable<String>(customerName.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (totalWeight.present) {
      map['total_weight'] = Variable<double>(totalWeight.value);
    }
    if (totalCost.present) {
      map['total_cost'] = Variable<double>(totalCost.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalculationBatchesTableCompanion(')
          ..write('id: $id, ')
          ..write('batchName: $batchName, ')
          ..write('customerName: $customerName, ')
          ..write('notes: $notes, ')
          ..write('totalWeight: $totalWeight, ')
          ..write('totalCost: $totalCost, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BatchItemsTableTable extends BatchItemsTable
    with TableInfo<$BatchItemsTableTable, BatchItemsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BatchItemsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _batchIdMeta = const VerificationMeta(
    'batchId',
  );
  @override
  late final GeneratedColumn<String> batchId = GeneratedColumn<String>(
    'batch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _calculationIdMeta = const VerificationMeta(
    'calculationId',
  );
  @override
  late final GeneratedColumn<String> calculationId = GeneratedColumn<String>(
    'calculation_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _itemTitleMeta = const VerificationMeta(
    'itemTitle',
  );
  @override
  late final GeneratedColumn<String> itemTitle = GeneratedColumn<String>(
    'item_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shapeTypeMeta = const VerificationMeta(
    'shapeType',
  );
  @override
  late final GeneratedColumn<String> shapeType = GeneratedColumn<String>(
    'shape_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _materialIdMeta = const VerificationMeta(
    'materialId',
  );
  @override
  late final GeneratedColumn<String> materialId = GeneratedColumn<String>(
    'material_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _materialNameMeta = const VerificationMeta(
    'materialName',
  );
  @override
  late final GeneratedColumn<String> materialName = GeneratedColumn<String>(
    'material_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _densityMeta = const VerificationMeta(
    'density',
  );
  @override
  late final GeneratedColumn<double> density = GeneratedColumn<double>(
    'density',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dimensionsJsonMeta = const VerificationMeta(
    'dimensionsJson',
  );
  @override
  late final GeneratedColumn<String> dimensionsJson = GeneratedColumn<String>(
    'dimensions_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lengthMeta = const VerificationMeta('length');
  @override
  late final GeneratedColumn<double> length = GeneratedColumn<double>(
    'length',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _crossSectionAreaMeta = const VerificationMeta(
    'crossSectionArea',
  );
  @override
  late final GeneratedColumn<double> crossSectionArea = GeneratedColumn<double>(
    'cross_section_area',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitWeightMeta = const VerificationMeta(
    'unitWeight',
  );
  @override
  late final GeneratedColumn<double> unitWeight = GeneratedColumn<double>(
    'unit_weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pieceWeightMeta = const VerificationMeta(
    'pieceWeight',
  );
  @override
  late final GeneratedColumn<double> pieceWeight = GeneratedColumn<double>(
    'piece_weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalWeightMeta = const VerificationMeta(
    'totalWeight',
  );
  @override
  late final GeneratedColumn<double> totalWeight = GeneratedColumn<double>(
    'total_weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratePerKgMeta = const VerificationMeta(
    'ratePerKg',
  );
  @override
  late final GeneratedColumn<double> ratePerKg = GeneratedColumn<double>(
    'rate_per_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gstPercentMeta = const VerificationMeta(
    'gstPercent',
  );
  @override
  late final GeneratedColumn<double> gstPercent = GeneratedColumn<double>(
    'gst_percent',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalPriceMeta = const VerificationMeta(
    'totalPrice',
  );
  @override
  late final GeneratedColumn<double> totalPrice = GeneratedColumn<double>(
    'total_price',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    batchId,
    calculationId,
    itemTitle,
    shapeType,
    materialId,
    materialName,
    density,
    dimensionsJson,
    length,
    quantity,
    crossSectionArea,
    unitWeight,
    pieceWeight,
    totalWeight,
    ratePerKg,
    gstPercent,
    totalPrice,
    sortOrder,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'batch_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<BatchItemsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('batch_id')) {
      context.handle(
        _batchIdMeta,
        batchId.isAcceptableOrUnknown(data['batch_id']!, _batchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_batchIdMeta);
    }
    if (data.containsKey('calculation_id')) {
      context.handle(
        _calculationIdMeta,
        calculationId.isAcceptableOrUnknown(
          data['calculation_id']!,
          _calculationIdMeta,
        ),
      );
    }
    if (data.containsKey('item_title')) {
      context.handle(
        _itemTitleMeta,
        itemTitle.isAcceptableOrUnknown(data['item_title']!, _itemTitleMeta),
      );
    } else if (isInserting) {
      context.missing(_itemTitleMeta);
    }
    if (data.containsKey('shape_type')) {
      context.handle(
        _shapeTypeMeta,
        shapeType.isAcceptableOrUnknown(data['shape_type']!, _shapeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_shapeTypeMeta);
    }
    if (data.containsKey('material_id')) {
      context.handle(
        _materialIdMeta,
        materialId.isAcceptableOrUnknown(data['material_id']!, _materialIdMeta),
      );
    } else if (isInserting) {
      context.missing(_materialIdMeta);
    }
    if (data.containsKey('material_name')) {
      context.handle(
        _materialNameMeta,
        materialName.isAcceptableOrUnknown(
          data['material_name']!,
          _materialNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_materialNameMeta);
    }
    if (data.containsKey('density')) {
      context.handle(
        _densityMeta,
        density.isAcceptableOrUnknown(data['density']!, _densityMeta),
      );
    } else if (isInserting) {
      context.missing(_densityMeta);
    }
    if (data.containsKey('dimensions_json')) {
      context.handle(
        _dimensionsJsonMeta,
        dimensionsJson.isAcceptableOrUnknown(
          data['dimensions_json']!,
          _dimensionsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dimensionsJsonMeta);
    }
    if (data.containsKey('length')) {
      context.handle(
        _lengthMeta,
        length.isAcceptableOrUnknown(data['length']!, _lengthMeta),
      );
    } else if (isInserting) {
      context.missing(_lengthMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('cross_section_area')) {
      context.handle(
        _crossSectionAreaMeta,
        crossSectionArea.isAcceptableOrUnknown(
          data['cross_section_area']!,
          _crossSectionAreaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_crossSectionAreaMeta);
    }
    if (data.containsKey('unit_weight')) {
      context.handle(
        _unitWeightMeta,
        unitWeight.isAcceptableOrUnknown(data['unit_weight']!, _unitWeightMeta),
      );
    } else if (isInserting) {
      context.missing(_unitWeightMeta);
    }
    if (data.containsKey('piece_weight')) {
      context.handle(
        _pieceWeightMeta,
        pieceWeight.isAcceptableOrUnknown(
          data['piece_weight']!,
          _pieceWeightMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pieceWeightMeta);
    }
    if (data.containsKey('total_weight')) {
      context.handle(
        _totalWeightMeta,
        totalWeight.isAcceptableOrUnknown(
          data['total_weight']!,
          _totalWeightMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalWeightMeta);
    }
    if (data.containsKey('rate_per_kg')) {
      context.handle(
        _ratePerKgMeta,
        ratePerKg.isAcceptableOrUnknown(data['rate_per_kg']!, _ratePerKgMeta),
      );
    }
    if (data.containsKey('gst_percent')) {
      context.handle(
        _gstPercentMeta,
        gstPercent.isAcceptableOrUnknown(data['gst_percent']!, _gstPercentMeta),
      );
    }
    if (data.containsKey('total_price')) {
      context.handle(
        _totalPriceMeta,
        totalPrice.isAcceptableOrUnknown(data['total_price']!, _totalPriceMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BatchItemsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BatchItemsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      batchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_id'],
      )!,
      calculationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calculation_id'],
      ),
      itemTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_title'],
      )!,
      shapeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shape_type'],
      )!,
      materialId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material_id'],
      )!,
      materialName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material_name'],
      )!,
      density: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}density'],
      )!,
      dimensionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dimensions_json'],
      )!,
      length: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}length'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      crossSectionArea: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cross_section_area'],
      )!,
      unitWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}unit_weight'],
      )!,
      pieceWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}piece_weight'],
      )!,
      totalWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_weight'],
      )!,
      ratePerKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rate_per_kg'],
      ),
      gstPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gst_percent'],
      ),
      totalPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_price'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BatchItemsTableTable createAlias(String alias) {
    return $BatchItemsTableTable(attachedDatabase, alias);
  }
}

class BatchItemsTableData extends DataClass
    implements Insertable<BatchItemsTableData> {
  final String id;
  final String batchId;
  final String? calculationId;
  final String itemTitle;
  final String shapeType;
  final String materialId;
  final String materialName;
  final double density;
  final String dimensionsJson;
  final double length;
  final int quantity;
  final double crossSectionArea;
  final double unitWeight;
  final double pieceWeight;
  final double totalWeight;
  final double? ratePerKg;
  final double? gstPercent;
  final double? totalPrice;
  final int sortOrder;
  final DateTime createdAt;
  const BatchItemsTableData({
    required this.id,
    required this.batchId,
    this.calculationId,
    required this.itemTitle,
    required this.shapeType,
    required this.materialId,
    required this.materialName,
    required this.density,
    required this.dimensionsJson,
    required this.length,
    required this.quantity,
    required this.crossSectionArea,
    required this.unitWeight,
    required this.pieceWeight,
    required this.totalWeight,
    this.ratePerKg,
    this.gstPercent,
    this.totalPrice,
    required this.sortOrder,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['batch_id'] = Variable<String>(batchId);
    if (!nullToAbsent || calculationId != null) {
      map['calculation_id'] = Variable<String>(calculationId);
    }
    map['item_title'] = Variable<String>(itemTitle);
    map['shape_type'] = Variable<String>(shapeType);
    map['material_id'] = Variable<String>(materialId);
    map['material_name'] = Variable<String>(materialName);
    map['density'] = Variable<double>(density);
    map['dimensions_json'] = Variable<String>(dimensionsJson);
    map['length'] = Variable<double>(length);
    map['quantity'] = Variable<int>(quantity);
    map['cross_section_area'] = Variable<double>(crossSectionArea);
    map['unit_weight'] = Variable<double>(unitWeight);
    map['piece_weight'] = Variable<double>(pieceWeight);
    map['total_weight'] = Variable<double>(totalWeight);
    if (!nullToAbsent || ratePerKg != null) {
      map['rate_per_kg'] = Variable<double>(ratePerKg);
    }
    if (!nullToAbsent || gstPercent != null) {
      map['gst_percent'] = Variable<double>(gstPercent);
    }
    if (!nullToAbsent || totalPrice != null) {
      map['total_price'] = Variable<double>(totalPrice);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BatchItemsTableCompanion toCompanion(bool nullToAbsent) {
    return BatchItemsTableCompanion(
      id: Value(id),
      batchId: Value(batchId),
      calculationId: calculationId == null && nullToAbsent
          ? const Value.absent()
          : Value(calculationId),
      itemTitle: Value(itemTitle),
      shapeType: Value(shapeType),
      materialId: Value(materialId),
      materialName: Value(materialName),
      density: Value(density),
      dimensionsJson: Value(dimensionsJson),
      length: Value(length),
      quantity: Value(quantity),
      crossSectionArea: Value(crossSectionArea),
      unitWeight: Value(unitWeight),
      pieceWeight: Value(pieceWeight),
      totalWeight: Value(totalWeight),
      ratePerKg: ratePerKg == null && nullToAbsent
          ? const Value.absent()
          : Value(ratePerKg),
      gstPercent: gstPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(gstPercent),
      totalPrice: totalPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(totalPrice),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
    );
  }

  factory BatchItemsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BatchItemsTableData(
      id: serializer.fromJson<String>(json['id']),
      batchId: serializer.fromJson<String>(json['batchId']),
      calculationId: serializer.fromJson<String?>(json['calculationId']),
      itemTitle: serializer.fromJson<String>(json['itemTitle']),
      shapeType: serializer.fromJson<String>(json['shapeType']),
      materialId: serializer.fromJson<String>(json['materialId']),
      materialName: serializer.fromJson<String>(json['materialName']),
      density: serializer.fromJson<double>(json['density']),
      dimensionsJson: serializer.fromJson<String>(json['dimensionsJson']),
      length: serializer.fromJson<double>(json['length']),
      quantity: serializer.fromJson<int>(json['quantity']),
      crossSectionArea: serializer.fromJson<double>(json['crossSectionArea']),
      unitWeight: serializer.fromJson<double>(json['unitWeight']),
      pieceWeight: serializer.fromJson<double>(json['pieceWeight']),
      totalWeight: serializer.fromJson<double>(json['totalWeight']),
      ratePerKg: serializer.fromJson<double?>(json['ratePerKg']),
      gstPercent: serializer.fromJson<double?>(json['gstPercent']),
      totalPrice: serializer.fromJson<double?>(json['totalPrice']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'batchId': serializer.toJson<String>(batchId),
      'calculationId': serializer.toJson<String?>(calculationId),
      'itemTitle': serializer.toJson<String>(itemTitle),
      'shapeType': serializer.toJson<String>(shapeType),
      'materialId': serializer.toJson<String>(materialId),
      'materialName': serializer.toJson<String>(materialName),
      'density': serializer.toJson<double>(density),
      'dimensionsJson': serializer.toJson<String>(dimensionsJson),
      'length': serializer.toJson<double>(length),
      'quantity': serializer.toJson<int>(quantity),
      'crossSectionArea': serializer.toJson<double>(crossSectionArea),
      'unitWeight': serializer.toJson<double>(unitWeight),
      'pieceWeight': serializer.toJson<double>(pieceWeight),
      'totalWeight': serializer.toJson<double>(totalWeight),
      'ratePerKg': serializer.toJson<double?>(ratePerKg),
      'gstPercent': serializer.toJson<double?>(gstPercent),
      'totalPrice': serializer.toJson<double?>(totalPrice),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BatchItemsTableData copyWith({
    String? id,
    String? batchId,
    Value<String?> calculationId = const Value.absent(),
    String? itemTitle,
    String? shapeType,
    String? materialId,
    String? materialName,
    double? density,
    String? dimensionsJson,
    double? length,
    int? quantity,
    double? crossSectionArea,
    double? unitWeight,
    double? pieceWeight,
    double? totalWeight,
    Value<double?> ratePerKg = const Value.absent(),
    Value<double?> gstPercent = const Value.absent(),
    Value<double?> totalPrice = const Value.absent(),
    int? sortOrder,
    DateTime? createdAt,
  }) => BatchItemsTableData(
    id: id ?? this.id,
    batchId: batchId ?? this.batchId,
    calculationId: calculationId.present
        ? calculationId.value
        : this.calculationId,
    itemTitle: itemTitle ?? this.itemTitle,
    shapeType: shapeType ?? this.shapeType,
    materialId: materialId ?? this.materialId,
    materialName: materialName ?? this.materialName,
    density: density ?? this.density,
    dimensionsJson: dimensionsJson ?? this.dimensionsJson,
    length: length ?? this.length,
    quantity: quantity ?? this.quantity,
    crossSectionArea: crossSectionArea ?? this.crossSectionArea,
    unitWeight: unitWeight ?? this.unitWeight,
    pieceWeight: pieceWeight ?? this.pieceWeight,
    totalWeight: totalWeight ?? this.totalWeight,
    ratePerKg: ratePerKg.present ? ratePerKg.value : this.ratePerKg,
    gstPercent: gstPercent.present ? gstPercent.value : this.gstPercent,
    totalPrice: totalPrice.present ? totalPrice.value : this.totalPrice,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
  );
  BatchItemsTableData copyWithCompanion(BatchItemsTableCompanion data) {
    return BatchItemsTableData(
      id: data.id.present ? data.id.value : this.id,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
      calculationId: data.calculationId.present
          ? data.calculationId.value
          : this.calculationId,
      itemTitle: data.itemTitle.present ? data.itemTitle.value : this.itemTitle,
      shapeType: data.shapeType.present ? data.shapeType.value : this.shapeType,
      materialId: data.materialId.present
          ? data.materialId.value
          : this.materialId,
      materialName: data.materialName.present
          ? data.materialName.value
          : this.materialName,
      density: data.density.present ? data.density.value : this.density,
      dimensionsJson: data.dimensionsJson.present
          ? data.dimensionsJson.value
          : this.dimensionsJson,
      length: data.length.present ? data.length.value : this.length,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      crossSectionArea: data.crossSectionArea.present
          ? data.crossSectionArea.value
          : this.crossSectionArea,
      unitWeight: data.unitWeight.present
          ? data.unitWeight.value
          : this.unitWeight,
      pieceWeight: data.pieceWeight.present
          ? data.pieceWeight.value
          : this.pieceWeight,
      totalWeight: data.totalWeight.present
          ? data.totalWeight.value
          : this.totalWeight,
      ratePerKg: data.ratePerKg.present ? data.ratePerKg.value : this.ratePerKg,
      gstPercent: data.gstPercent.present
          ? data.gstPercent.value
          : this.gstPercent,
      totalPrice: data.totalPrice.present
          ? data.totalPrice.value
          : this.totalPrice,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BatchItemsTableData(')
          ..write('id: $id, ')
          ..write('batchId: $batchId, ')
          ..write('calculationId: $calculationId, ')
          ..write('itemTitle: $itemTitle, ')
          ..write('shapeType: $shapeType, ')
          ..write('materialId: $materialId, ')
          ..write('materialName: $materialName, ')
          ..write('density: $density, ')
          ..write('dimensionsJson: $dimensionsJson, ')
          ..write('length: $length, ')
          ..write('quantity: $quantity, ')
          ..write('crossSectionArea: $crossSectionArea, ')
          ..write('unitWeight: $unitWeight, ')
          ..write('pieceWeight: $pieceWeight, ')
          ..write('totalWeight: $totalWeight, ')
          ..write('ratePerKg: $ratePerKg, ')
          ..write('gstPercent: $gstPercent, ')
          ..write('totalPrice: $totalPrice, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    batchId,
    calculationId,
    itemTitle,
    shapeType,
    materialId,
    materialName,
    density,
    dimensionsJson,
    length,
    quantity,
    crossSectionArea,
    unitWeight,
    pieceWeight,
    totalWeight,
    ratePerKg,
    gstPercent,
    totalPrice,
    sortOrder,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BatchItemsTableData &&
          other.id == this.id &&
          other.batchId == this.batchId &&
          other.calculationId == this.calculationId &&
          other.itemTitle == this.itemTitle &&
          other.shapeType == this.shapeType &&
          other.materialId == this.materialId &&
          other.materialName == this.materialName &&
          other.density == this.density &&
          other.dimensionsJson == this.dimensionsJson &&
          other.length == this.length &&
          other.quantity == this.quantity &&
          other.crossSectionArea == this.crossSectionArea &&
          other.unitWeight == this.unitWeight &&
          other.pieceWeight == this.pieceWeight &&
          other.totalWeight == this.totalWeight &&
          other.ratePerKg == this.ratePerKg &&
          other.gstPercent == this.gstPercent &&
          other.totalPrice == this.totalPrice &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt);
}

class BatchItemsTableCompanion extends UpdateCompanion<BatchItemsTableData> {
  final Value<String> id;
  final Value<String> batchId;
  final Value<String?> calculationId;
  final Value<String> itemTitle;
  final Value<String> shapeType;
  final Value<String> materialId;
  final Value<String> materialName;
  final Value<double> density;
  final Value<String> dimensionsJson;
  final Value<double> length;
  final Value<int> quantity;
  final Value<double> crossSectionArea;
  final Value<double> unitWeight;
  final Value<double> pieceWeight;
  final Value<double> totalWeight;
  final Value<double?> ratePerKg;
  final Value<double?> gstPercent;
  final Value<double?> totalPrice;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const BatchItemsTableCompanion({
    this.id = const Value.absent(),
    this.batchId = const Value.absent(),
    this.calculationId = const Value.absent(),
    this.itemTitle = const Value.absent(),
    this.shapeType = const Value.absent(),
    this.materialId = const Value.absent(),
    this.materialName = const Value.absent(),
    this.density = const Value.absent(),
    this.dimensionsJson = const Value.absent(),
    this.length = const Value.absent(),
    this.quantity = const Value.absent(),
    this.crossSectionArea = const Value.absent(),
    this.unitWeight = const Value.absent(),
    this.pieceWeight = const Value.absent(),
    this.totalWeight = const Value.absent(),
    this.ratePerKg = const Value.absent(),
    this.gstPercent = const Value.absent(),
    this.totalPrice = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BatchItemsTableCompanion.insert({
    required String id,
    required String batchId,
    this.calculationId = const Value.absent(),
    required String itemTitle,
    required String shapeType,
    required String materialId,
    required String materialName,
    required double density,
    required String dimensionsJson,
    required double length,
    required int quantity,
    required double crossSectionArea,
    required double unitWeight,
    required double pieceWeight,
    required double totalWeight,
    this.ratePerKg = const Value.absent(),
    this.gstPercent = const Value.absent(),
    this.totalPrice = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       batchId = Value(batchId),
       itemTitle = Value(itemTitle),
       shapeType = Value(shapeType),
       materialId = Value(materialId),
       materialName = Value(materialName),
       density = Value(density),
       dimensionsJson = Value(dimensionsJson),
       length = Value(length),
       quantity = Value(quantity),
       crossSectionArea = Value(crossSectionArea),
       unitWeight = Value(unitWeight),
       pieceWeight = Value(pieceWeight),
       totalWeight = Value(totalWeight),
       createdAt = Value(createdAt);
  static Insertable<BatchItemsTableData> custom({
    Expression<String>? id,
    Expression<String>? batchId,
    Expression<String>? calculationId,
    Expression<String>? itemTitle,
    Expression<String>? shapeType,
    Expression<String>? materialId,
    Expression<String>? materialName,
    Expression<double>? density,
    Expression<String>? dimensionsJson,
    Expression<double>? length,
    Expression<int>? quantity,
    Expression<double>? crossSectionArea,
    Expression<double>? unitWeight,
    Expression<double>? pieceWeight,
    Expression<double>? totalWeight,
    Expression<double>? ratePerKg,
    Expression<double>? gstPercent,
    Expression<double>? totalPrice,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (batchId != null) 'batch_id': batchId,
      if (calculationId != null) 'calculation_id': calculationId,
      if (itemTitle != null) 'item_title': itemTitle,
      if (shapeType != null) 'shape_type': shapeType,
      if (materialId != null) 'material_id': materialId,
      if (materialName != null) 'material_name': materialName,
      if (density != null) 'density': density,
      if (dimensionsJson != null) 'dimensions_json': dimensionsJson,
      if (length != null) 'length': length,
      if (quantity != null) 'quantity': quantity,
      if (crossSectionArea != null) 'cross_section_area': crossSectionArea,
      if (unitWeight != null) 'unit_weight': unitWeight,
      if (pieceWeight != null) 'piece_weight': pieceWeight,
      if (totalWeight != null) 'total_weight': totalWeight,
      if (ratePerKg != null) 'rate_per_kg': ratePerKg,
      if (gstPercent != null) 'gst_percent': gstPercent,
      if (totalPrice != null) 'total_price': totalPrice,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BatchItemsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? batchId,
    Value<String?>? calculationId,
    Value<String>? itemTitle,
    Value<String>? shapeType,
    Value<String>? materialId,
    Value<String>? materialName,
    Value<double>? density,
    Value<String>? dimensionsJson,
    Value<double>? length,
    Value<int>? quantity,
    Value<double>? crossSectionArea,
    Value<double>? unitWeight,
    Value<double>? pieceWeight,
    Value<double>? totalWeight,
    Value<double?>? ratePerKg,
    Value<double?>? gstPercent,
    Value<double?>? totalPrice,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return BatchItemsTableCompanion(
      id: id ?? this.id,
      batchId: batchId ?? this.batchId,
      calculationId: calculationId ?? this.calculationId,
      itemTitle: itemTitle ?? this.itemTitle,
      shapeType: shapeType ?? this.shapeType,
      materialId: materialId ?? this.materialId,
      materialName: materialName ?? this.materialName,
      density: density ?? this.density,
      dimensionsJson: dimensionsJson ?? this.dimensionsJson,
      length: length ?? this.length,
      quantity: quantity ?? this.quantity,
      crossSectionArea: crossSectionArea ?? this.crossSectionArea,
      unitWeight: unitWeight ?? this.unitWeight,
      pieceWeight: pieceWeight ?? this.pieceWeight,
      totalWeight: totalWeight ?? this.totalWeight,
      ratePerKg: ratePerKg ?? this.ratePerKg,
      gstPercent: gstPercent ?? this.gstPercent,
      totalPrice: totalPrice ?? this.totalPrice,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (batchId.present) {
      map['batch_id'] = Variable<String>(batchId.value);
    }
    if (calculationId.present) {
      map['calculation_id'] = Variable<String>(calculationId.value);
    }
    if (itemTitle.present) {
      map['item_title'] = Variable<String>(itemTitle.value);
    }
    if (shapeType.present) {
      map['shape_type'] = Variable<String>(shapeType.value);
    }
    if (materialId.present) {
      map['material_id'] = Variable<String>(materialId.value);
    }
    if (materialName.present) {
      map['material_name'] = Variable<String>(materialName.value);
    }
    if (density.present) {
      map['density'] = Variable<double>(density.value);
    }
    if (dimensionsJson.present) {
      map['dimensions_json'] = Variable<String>(dimensionsJson.value);
    }
    if (length.present) {
      map['length'] = Variable<double>(length.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (crossSectionArea.present) {
      map['cross_section_area'] = Variable<double>(crossSectionArea.value);
    }
    if (unitWeight.present) {
      map['unit_weight'] = Variable<double>(unitWeight.value);
    }
    if (pieceWeight.present) {
      map['piece_weight'] = Variable<double>(pieceWeight.value);
    }
    if (totalWeight.present) {
      map['total_weight'] = Variable<double>(totalWeight.value);
    }
    if (ratePerKg.present) {
      map['rate_per_kg'] = Variable<double>(ratePerKg.value);
    }
    if (gstPercent.present) {
      map['gst_percent'] = Variable<double>(gstPercent.value);
    }
    if (totalPrice.present) {
      map['total_price'] = Variable<double>(totalPrice.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BatchItemsTableCompanion(')
          ..write('id: $id, ')
          ..write('batchId: $batchId, ')
          ..write('calculationId: $calculationId, ')
          ..write('itemTitle: $itemTitle, ')
          ..write('shapeType: $shapeType, ')
          ..write('materialId: $materialId, ')
          ..write('materialName: $materialName, ')
          ..write('density: $density, ')
          ..write('dimensionsJson: $dimensionsJson, ')
          ..write('length: $length, ')
          ..write('quantity: $quantity, ')
          ..write('crossSectionArea: $crossSectionArea, ')
          ..write('unitWeight: $unitWeight, ')
          ..write('pieceWeight: $pieceWeight, ')
          ..write('totalWeight: $totalWeight, ')
          ..write('ratePerKg: $ratePerKg, ')
          ..write('gstPercent: $gstPercent, ')
          ..write('totalPrice: $totalPrice, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MaterialsTableTable materialsTable = $MaterialsTableTable(this);
  late final $CalculationsTableTable calculationsTable =
      $CalculationsTableTable(this);
  late final $CalculationBatchesTableTable calculationBatchesTable =
      $CalculationBatchesTableTable(this);
  late final $BatchItemsTableTable batchItemsTable = $BatchItemsTableTable(
    this,
  );
  late final MaterialDao materialDao = MaterialDao(this as AppDatabase);
  late final CalculationDao calculationDao = CalculationDao(
    this as AppDatabase,
  );
  late final BatchDao batchDao = BatchDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    materialsTable,
    calculationsTable,
    calculationBatchesTable,
    batchItemsTable,
  ];
}

typedef $$MaterialsTableTableCreateCompanionBuilder =
    MaterialsTableCompanion Function({
      required String id,
      required String name,
      Value<String> gradeCode,
      required double density,
      required String category,
      Value<double> defaultPricePerKg,
      Value<bool> isCustom,
      Value<bool> isFavorite,
      Value<int> rowid,
    });
typedef $$MaterialsTableTableUpdateCompanionBuilder =
    MaterialsTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> gradeCode,
      Value<double> density,
      Value<String> category,
      Value<double> defaultPricePerKg,
      Value<bool> isCustom,
      Value<bool> isFavorite,
      Value<int> rowid,
    });

class $$MaterialsTableTableFilterComposer
    extends Composer<_$AppDatabase, $MaterialsTableTable> {
  $$MaterialsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gradeCode => $composableBuilder(
    column: $table.gradeCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get density => $composableBuilder(
    column: $table.density,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get defaultPricePerKg => $composableBuilder(
    column: $table.defaultPricePerKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MaterialsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $MaterialsTableTable> {
  $$MaterialsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gradeCode => $composableBuilder(
    column: $table.gradeCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get density => $composableBuilder(
    column: $table.density,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get defaultPricePerKg => $composableBuilder(
    column: $table.defaultPricePerKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MaterialsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $MaterialsTableTable> {
  $$MaterialsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get gradeCode =>
      $composableBuilder(column: $table.gradeCode, builder: (column) => column);

  GeneratedColumn<double> get density =>
      $composableBuilder(column: $table.density, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get defaultPricePerKg => $composableBuilder(
    column: $table.defaultPricePerKg,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCustom =>
      $composableBuilder(column: $table.isCustom, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );
}

class $$MaterialsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MaterialsTableTable,
          MaterialsTableData,
          $$MaterialsTableTableFilterComposer,
          $$MaterialsTableTableOrderingComposer,
          $$MaterialsTableTableAnnotationComposer,
          $$MaterialsTableTableCreateCompanionBuilder,
          $$MaterialsTableTableUpdateCompanionBuilder,
          (
            MaterialsTableData,
            BaseReferences<
              _$AppDatabase,
              $MaterialsTableTable,
              MaterialsTableData
            >,
          ),
          MaterialsTableData,
          PrefetchHooks Function()
        > {
  $$MaterialsTableTableTableManager(
    _$AppDatabase db,
    $MaterialsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MaterialsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MaterialsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MaterialsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> gradeCode = const Value.absent(),
                Value<double> density = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<double> defaultPricePerKg = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaterialsTableCompanion(
                id: id,
                name: name,
                gradeCode: gradeCode,
                density: density,
                category: category,
                defaultPricePerKg: defaultPricePerKg,
                isCustom: isCustom,
                isFavorite: isFavorite,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> gradeCode = const Value.absent(),
                required double density,
                required String category,
                Value<double> defaultPricePerKg = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaterialsTableCompanion.insert(
                id: id,
                name: name,
                gradeCode: gradeCode,
                density: density,
                category: category,
                defaultPricePerKg: defaultPricePerKg,
                isCustom: isCustom,
                isFavorite: isFavorite,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MaterialsTableTable, MaterialsTableData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MaterialsTableTable,
                    MaterialsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MaterialsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MaterialsTableTable,
      MaterialsTableData,
      $$MaterialsTableTableFilterComposer,
      $$MaterialsTableTableOrderingComposer,
      $$MaterialsTableTableAnnotationComposer,
      $$MaterialsTableTableCreateCompanionBuilder,
      $$MaterialsTableTableUpdateCompanionBuilder,
      (
        MaterialsTableData,
        BaseReferences<_$AppDatabase, $MaterialsTableTable, MaterialsTableData>,
      ),
      MaterialsTableData,
      PrefetchHooks Function()
    >;
typedef $$CalculationsTableTableCreateCompanionBuilder =
    CalculationsTableCompanion Function({
      required String id,
      required String title,
      required String shapeType,
      required String materialId,
      required String materialName,
      required double density,
      required String dimensionsJson,
      required double length,
      required int quantity,
      required double crossSectionArea,
      required double unitWeight,
      required double pieceWeight,
      required double totalWeight,
      Value<double?> totalPrice,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$CalculationsTableTableUpdateCompanionBuilder =
    CalculationsTableCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> shapeType,
      Value<String> materialId,
      Value<String> materialName,
      Value<double> density,
      Value<String> dimensionsJson,
      Value<double> length,
      Value<int> quantity,
      Value<double> crossSectionArea,
      Value<double> unitWeight,
      Value<double> pieceWeight,
      Value<double> totalWeight,
      Value<double?> totalPrice,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$CalculationsTableTableFilterComposer
    extends Composer<_$AppDatabase, $CalculationsTableTable> {
  $$CalculationsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shapeType => $composableBuilder(
    column: $table.shapeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get materialId => $composableBuilder(
    column: $table.materialId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get materialName => $composableBuilder(
    column: $table.materialName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get density => $composableBuilder(
    column: $table.density,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dimensionsJson => $composableBuilder(
    column: $table.dimensionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get length => $composableBuilder(
    column: $table.length,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get crossSectionArea => $composableBuilder(
    column: $table.crossSectionArea,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get unitWeight => $composableBuilder(
    column: $table.unitWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pieceWeight => $composableBuilder(
    column: $table.pieceWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalWeight => $composableBuilder(
    column: $table.totalWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalPrice => $composableBuilder(
    column: $table.totalPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CalculationsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CalculationsTableTable> {
  $$CalculationsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shapeType => $composableBuilder(
    column: $table.shapeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get materialId => $composableBuilder(
    column: $table.materialId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get materialName => $composableBuilder(
    column: $table.materialName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get density => $composableBuilder(
    column: $table.density,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dimensionsJson => $composableBuilder(
    column: $table.dimensionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get length => $composableBuilder(
    column: $table.length,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get crossSectionArea => $composableBuilder(
    column: $table.crossSectionArea,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get unitWeight => $composableBuilder(
    column: $table.unitWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pieceWeight => $composableBuilder(
    column: $table.pieceWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalWeight => $composableBuilder(
    column: $table.totalWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalPrice => $composableBuilder(
    column: $table.totalPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CalculationsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CalculationsTableTable> {
  $$CalculationsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get shapeType =>
      $composableBuilder(column: $table.shapeType, builder: (column) => column);

  GeneratedColumn<String> get materialId => $composableBuilder(
    column: $table.materialId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get materialName => $composableBuilder(
    column: $table.materialName,
    builder: (column) => column,
  );

  GeneratedColumn<double> get density =>
      $composableBuilder(column: $table.density, builder: (column) => column);

  GeneratedColumn<String> get dimensionsJson => $composableBuilder(
    column: $table.dimensionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<double> get length =>
      $composableBuilder(column: $table.length, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get crossSectionArea => $composableBuilder(
    column: $table.crossSectionArea,
    builder: (column) => column,
  );

  GeneratedColumn<double> get unitWeight => $composableBuilder(
    column: $table.unitWeight,
    builder: (column) => column,
  );

  GeneratedColumn<double> get pieceWeight => $composableBuilder(
    column: $table.pieceWeight,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalWeight => $composableBuilder(
    column: $table.totalWeight,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalPrice => $composableBuilder(
    column: $table.totalPrice,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CalculationsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CalculationsTableTable,
          CalculationsTableData,
          $$CalculationsTableTableFilterComposer,
          $$CalculationsTableTableOrderingComposer,
          $$CalculationsTableTableAnnotationComposer,
          $$CalculationsTableTableCreateCompanionBuilder,
          $$CalculationsTableTableUpdateCompanionBuilder,
          (
            CalculationsTableData,
            BaseReferences<
              _$AppDatabase,
              $CalculationsTableTable,
              CalculationsTableData
            >,
          ),
          CalculationsTableData,
          PrefetchHooks Function()
        > {
  $$CalculationsTableTableTableManager(
    _$AppDatabase db,
    $CalculationsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CalculationsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CalculationsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CalculationsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> shapeType = const Value.absent(),
                Value<String> materialId = const Value.absent(),
                Value<String> materialName = const Value.absent(),
                Value<double> density = const Value.absent(),
                Value<String> dimensionsJson = const Value.absent(),
                Value<double> length = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<double> crossSectionArea = const Value.absent(),
                Value<double> unitWeight = const Value.absent(),
                Value<double> pieceWeight = const Value.absent(),
                Value<double> totalWeight = const Value.absent(),
                Value<double?> totalPrice = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CalculationsTableCompanion(
                id: id,
                title: title,
                shapeType: shapeType,
                materialId: materialId,
                materialName: materialName,
                density: density,
                dimensionsJson: dimensionsJson,
                length: length,
                quantity: quantity,
                crossSectionArea: crossSectionArea,
                unitWeight: unitWeight,
                pieceWeight: pieceWeight,
                totalWeight: totalWeight,
                totalPrice: totalPrice,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String shapeType,
                required String materialId,
                required String materialName,
                required double density,
                required String dimensionsJson,
                required double length,
                required int quantity,
                required double crossSectionArea,
                required double unitWeight,
                required double pieceWeight,
                required double totalWeight,
                Value<double?> totalPrice = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CalculationsTableCompanion.insert(
                id: id,
                title: title,
                shapeType: shapeType,
                materialId: materialId,
                materialName: materialName,
                density: density,
                dimensionsJson: dimensionsJson,
                length: length,
                quantity: quantity,
                crossSectionArea: crossSectionArea,
                unitWeight: unitWeight,
                pieceWeight: pieceWeight,
                totalWeight: totalWeight,
                totalPrice: totalPrice,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CalculationsTableTable, CalculationsTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CalculationsTableTable,
                    CalculationsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CalculationsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CalculationsTableTable,
      CalculationsTableData,
      $$CalculationsTableTableFilterComposer,
      $$CalculationsTableTableOrderingComposer,
      $$CalculationsTableTableAnnotationComposer,
      $$CalculationsTableTableCreateCompanionBuilder,
      $$CalculationsTableTableUpdateCompanionBuilder,
      (
        CalculationsTableData,
        BaseReferences<
          _$AppDatabase,
          $CalculationsTableTable,
          CalculationsTableData
        >,
      ),
      CalculationsTableData,
      PrefetchHooks Function()
    >;
typedef $$CalculationBatchesTableTableCreateCompanionBuilder =
    CalculationBatchesTableCompanion Function({
      required String id,
      required String batchName,
      Value<String> customerName,
      Value<String> notes,
      Value<double> totalWeight,
      Value<double?> totalCost,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$CalculationBatchesTableTableUpdateCompanionBuilder =
    CalculationBatchesTableCompanion Function({
      Value<String> id,
      Value<String> batchName,
      Value<String> customerName,
      Value<String> notes,
      Value<double> totalWeight,
      Value<double?> totalCost,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$CalculationBatchesTableTableFilterComposer
    extends Composer<_$AppDatabase, $CalculationBatchesTableTable> {
  $$CalculationBatchesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get batchName => $composableBuilder(
    column: $table.batchName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalWeight => $composableBuilder(
    column: $table.totalWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalCost => $composableBuilder(
    column: $table.totalCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CalculationBatchesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CalculationBatchesTableTable> {
  $$CalculationBatchesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get batchName => $composableBuilder(
    column: $table.batchName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalWeight => $composableBuilder(
    column: $table.totalWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalCost => $composableBuilder(
    column: $table.totalCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CalculationBatchesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CalculationBatchesTableTable> {
  $$CalculationBatchesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get batchName =>
      $composableBuilder(column: $table.batchName, builder: (column) => column);

  GeneratedColumn<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<double> get totalWeight => $composableBuilder(
    column: $table.totalWeight,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalCost =>
      $composableBuilder(column: $table.totalCost, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CalculationBatchesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CalculationBatchesTableTable,
          CalculationBatchesTableData,
          $$CalculationBatchesTableTableFilterComposer,
          $$CalculationBatchesTableTableOrderingComposer,
          $$CalculationBatchesTableTableAnnotationComposer,
          $$CalculationBatchesTableTableCreateCompanionBuilder,
          $$CalculationBatchesTableTableUpdateCompanionBuilder,
          (
            CalculationBatchesTableData,
            BaseReferences<
              _$AppDatabase,
              $CalculationBatchesTableTable,
              CalculationBatchesTableData
            >,
          ),
          CalculationBatchesTableData,
          PrefetchHooks Function()
        > {
  $$CalculationBatchesTableTableTableManager(
    _$AppDatabase db,
    $CalculationBatchesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CalculationBatchesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CalculationBatchesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CalculationBatchesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> batchName = const Value.absent(),
                Value<String> customerName = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<double> totalWeight = const Value.absent(),
                Value<double?> totalCost = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CalculationBatchesTableCompanion(
                id: id,
                batchName: batchName,
                customerName: customerName,
                notes: notes,
                totalWeight: totalWeight,
                totalCost: totalCost,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String batchName,
                Value<String> customerName = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<double> totalWeight = const Value.absent(),
                Value<double?> totalCost = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CalculationBatchesTableCompanion.insert(
                id: id,
                batchName: batchName,
                customerName: customerName,
                notes: notes,
                totalWeight: totalWeight,
                totalCost: totalCost,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $CalculationBatchesTableTable,
                    CalculationBatchesTableData
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CalculationBatchesTableTable,
                    CalculationBatchesTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CalculationBatchesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CalculationBatchesTableTable,
      CalculationBatchesTableData,
      $$CalculationBatchesTableTableFilterComposer,
      $$CalculationBatchesTableTableOrderingComposer,
      $$CalculationBatchesTableTableAnnotationComposer,
      $$CalculationBatchesTableTableCreateCompanionBuilder,
      $$CalculationBatchesTableTableUpdateCompanionBuilder,
      (
        CalculationBatchesTableData,
        BaseReferences<
          _$AppDatabase,
          $CalculationBatchesTableTable,
          CalculationBatchesTableData
        >,
      ),
      CalculationBatchesTableData,
      PrefetchHooks Function()
    >;
typedef $$BatchItemsTableTableCreateCompanionBuilder =
    BatchItemsTableCompanion Function({
      required String id,
      required String batchId,
      Value<String?> calculationId,
      required String itemTitle,
      required String shapeType,
      required String materialId,
      required String materialName,
      required double density,
      required String dimensionsJson,
      required double length,
      required int quantity,
      required double crossSectionArea,
      required double unitWeight,
      required double pieceWeight,
      required double totalWeight,
      Value<double?> ratePerKg,
      Value<double?> gstPercent,
      Value<double?> totalPrice,
      Value<int> sortOrder,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$BatchItemsTableTableUpdateCompanionBuilder =
    BatchItemsTableCompanion Function({
      Value<String> id,
      Value<String> batchId,
      Value<String?> calculationId,
      Value<String> itemTitle,
      Value<String> shapeType,
      Value<String> materialId,
      Value<String> materialName,
      Value<double> density,
      Value<String> dimensionsJson,
      Value<double> length,
      Value<int> quantity,
      Value<double> crossSectionArea,
      Value<double> unitWeight,
      Value<double> pieceWeight,
      Value<double> totalWeight,
      Value<double?> ratePerKg,
      Value<double?> gstPercent,
      Value<double?> totalPrice,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$BatchItemsTableTableFilterComposer
    extends Composer<_$AppDatabase, $BatchItemsTableTable> {
  $$BatchItemsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get calculationId => $composableBuilder(
    column: $table.calculationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemTitle => $composableBuilder(
    column: $table.itemTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shapeType => $composableBuilder(
    column: $table.shapeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get materialId => $composableBuilder(
    column: $table.materialId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get materialName => $composableBuilder(
    column: $table.materialName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get density => $composableBuilder(
    column: $table.density,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dimensionsJson => $composableBuilder(
    column: $table.dimensionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get length => $composableBuilder(
    column: $table.length,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get crossSectionArea => $composableBuilder(
    column: $table.crossSectionArea,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get unitWeight => $composableBuilder(
    column: $table.unitWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pieceWeight => $composableBuilder(
    column: $table.pieceWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalWeight => $composableBuilder(
    column: $table.totalWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ratePerKg => $composableBuilder(
    column: $table.ratePerKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gstPercent => $composableBuilder(
    column: $table.gstPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalPrice => $composableBuilder(
    column: $table.totalPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BatchItemsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BatchItemsTableTable> {
  $$BatchItemsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get calculationId => $composableBuilder(
    column: $table.calculationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemTitle => $composableBuilder(
    column: $table.itemTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shapeType => $composableBuilder(
    column: $table.shapeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get materialId => $composableBuilder(
    column: $table.materialId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get materialName => $composableBuilder(
    column: $table.materialName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get density => $composableBuilder(
    column: $table.density,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dimensionsJson => $composableBuilder(
    column: $table.dimensionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get length => $composableBuilder(
    column: $table.length,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get crossSectionArea => $composableBuilder(
    column: $table.crossSectionArea,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get unitWeight => $composableBuilder(
    column: $table.unitWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pieceWeight => $composableBuilder(
    column: $table.pieceWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalWeight => $composableBuilder(
    column: $table.totalWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ratePerKg => $composableBuilder(
    column: $table.ratePerKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gstPercent => $composableBuilder(
    column: $table.gstPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalPrice => $composableBuilder(
    column: $table.totalPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BatchItemsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BatchItemsTableTable> {
  $$BatchItemsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get batchId =>
      $composableBuilder(column: $table.batchId, builder: (column) => column);

  GeneratedColumn<String> get calculationId => $composableBuilder(
    column: $table.calculationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get itemTitle =>
      $composableBuilder(column: $table.itemTitle, builder: (column) => column);

  GeneratedColumn<String> get shapeType =>
      $composableBuilder(column: $table.shapeType, builder: (column) => column);

  GeneratedColumn<String> get materialId => $composableBuilder(
    column: $table.materialId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get materialName => $composableBuilder(
    column: $table.materialName,
    builder: (column) => column,
  );

  GeneratedColumn<double> get density =>
      $composableBuilder(column: $table.density, builder: (column) => column);

  GeneratedColumn<String> get dimensionsJson => $composableBuilder(
    column: $table.dimensionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<double> get length =>
      $composableBuilder(column: $table.length, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get crossSectionArea => $composableBuilder(
    column: $table.crossSectionArea,
    builder: (column) => column,
  );

  GeneratedColumn<double> get unitWeight => $composableBuilder(
    column: $table.unitWeight,
    builder: (column) => column,
  );

  GeneratedColumn<double> get pieceWeight => $composableBuilder(
    column: $table.pieceWeight,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalWeight => $composableBuilder(
    column: $table.totalWeight,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ratePerKg =>
      $composableBuilder(column: $table.ratePerKg, builder: (column) => column);

  GeneratedColumn<double> get gstPercent => $composableBuilder(
    column: $table.gstPercent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalPrice => $composableBuilder(
    column: $table.totalPrice,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BatchItemsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BatchItemsTableTable,
          BatchItemsTableData,
          $$BatchItemsTableTableFilterComposer,
          $$BatchItemsTableTableOrderingComposer,
          $$BatchItemsTableTableAnnotationComposer,
          $$BatchItemsTableTableCreateCompanionBuilder,
          $$BatchItemsTableTableUpdateCompanionBuilder,
          (
            BatchItemsTableData,
            BaseReferences<
              _$AppDatabase,
              $BatchItemsTableTable,
              BatchItemsTableData
            >,
          ),
          BatchItemsTableData,
          PrefetchHooks Function()
        > {
  $$BatchItemsTableTableTableManager(
    _$AppDatabase db,
    $BatchItemsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BatchItemsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BatchItemsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BatchItemsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> batchId = const Value.absent(),
                Value<String?> calculationId = const Value.absent(),
                Value<String> itemTitle = const Value.absent(),
                Value<String> shapeType = const Value.absent(),
                Value<String> materialId = const Value.absent(),
                Value<String> materialName = const Value.absent(),
                Value<double> density = const Value.absent(),
                Value<String> dimensionsJson = const Value.absent(),
                Value<double> length = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<double> crossSectionArea = const Value.absent(),
                Value<double> unitWeight = const Value.absent(),
                Value<double> pieceWeight = const Value.absent(),
                Value<double> totalWeight = const Value.absent(),
                Value<double?> ratePerKg = const Value.absent(),
                Value<double?> gstPercent = const Value.absent(),
                Value<double?> totalPrice = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BatchItemsTableCompanion(
                id: id,
                batchId: batchId,
                calculationId: calculationId,
                itemTitle: itemTitle,
                shapeType: shapeType,
                materialId: materialId,
                materialName: materialName,
                density: density,
                dimensionsJson: dimensionsJson,
                length: length,
                quantity: quantity,
                crossSectionArea: crossSectionArea,
                unitWeight: unitWeight,
                pieceWeight: pieceWeight,
                totalWeight: totalWeight,
                ratePerKg: ratePerKg,
                gstPercent: gstPercent,
                totalPrice: totalPrice,
                sortOrder: sortOrder,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String batchId,
                Value<String?> calculationId = const Value.absent(),
                required String itemTitle,
                required String shapeType,
                required String materialId,
                required String materialName,
                required double density,
                required String dimensionsJson,
                required double length,
                required int quantity,
                required double crossSectionArea,
                required double unitWeight,
                required double pieceWeight,
                required double totalWeight,
                Value<double?> ratePerKg = const Value.absent(),
                Value<double?> gstPercent = const Value.absent(),
                Value<double?> totalPrice = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => BatchItemsTableCompanion.insert(
                id: id,
                batchId: batchId,
                calculationId: calculationId,
                itemTitle: itemTitle,
                shapeType: shapeType,
                materialId: materialId,
                materialName: materialName,
                density: density,
                dimensionsJson: dimensionsJson,
                length: length,
                quantity: quantity,
                crossSectionArea: crossSectionArea,
                unitWeight: unitWeight,
                pieceWeight: pieceWeight,
                totalWeight: totalWeight,
                ratePerKg: ratePerKg,
                gstPercent: gstPercent,
                totalPrice: totalPrice,
                sortOrder: sortOrder,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BatchItemsTableTable, BatchItemsTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $BatchItemsTableTable,
                    BatchItemsTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BatchItemsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BatchItemsTableTable,
      BatchItemsTableData,
      $$BatchItemsTableTableFilterComposer,
      $$BatchItemsTableTableOrderingComposer,
      $$BatchItemsTableTableAnnotationComposer,
      $$BatchItemsTableTableCreateCompanionBuilder,
      $$BatchItemsTableTableUpdateCompanionBuilder,
      (
        BatchItemsTableData,
        BaseReferences<
          _$AppDatabase,
          $BatchItemsTableTable,
          BatchItemsTableData
        >,
      ),
      BatchItemsTableData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MaterialsTableTableTableManager get materialsTable =>
      $$MaterialsTableTableTableManager(_db, _db.materialsTable);
  $$CalculationsTableTableTableManager get calculationsTable =>
      $$CalculationsTableTableTableManager(_db, _db.calculationsTable);
  $$CalculationBatchesTableTableTableManager get calculationBatchesTable =>
      $$CalculationBatchesTableTableTableManager(
        _db,
        _db.calculationBatchesTable,
      );
  $$BatchItemsTableTableTableManager get batchItemsTable =>
      $$BatchItemsTableTableTableManager(_db, _db.batchItemsTable);
}
