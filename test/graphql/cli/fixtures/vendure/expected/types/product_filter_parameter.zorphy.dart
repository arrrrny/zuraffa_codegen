// dart format width=80
part of 'product_filter_parameter.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ProductFilterParameter
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ProductFilterParameter.fromTrusted({
    this.createdAt,
    this.description,
    this.id,
    this.languageCode,
    this.name,
    this.slug,
    this.updatedAt,
  });

  final DateOperators? createdAt;

  final StringOperators? description;

  final IDOperators? id;

  final StringOperators? languageCode;

  final StringOperators? name;

  final StringOperators? slug;

  final DateOperators? updatedAt;

  static const ProductFilterParameterLenses lenses =
      ProductFilterParameterLenses();

  static const ZorphyValueDescriptor<ProductFilterParameter> descriptor =
      _ProductFilterParameterDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String descriptionPointer = '/description';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String slugPointer = '/slug';

  static const String updatedAtPointer = '/updatedAt';

  ProductFilterParameterCopyWith get copyWith =>
      _ProductFilterParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductFilterParameter &&
        this.createdAt == other.createdAt &&
        this.description == other.description &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        this.slug == other.slug &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    createdAt,
    description,
    id,
    languageCode,
    name,
    slug,
    updatedAt,
  ]);

  @override
  String toString() =>
      'ProductFilterParameter(createdAt: ${createdAt}, description: ${description}, id: ${id}, languageCode: ${languageCode}, name: ${name}, slug: ${slug}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<ProductFilterParameter> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<ProductFilterParameter>(
        targetType: 'ProductFilterParameter',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'createdAt',
          'description',
          'id',
          'languageCode',
          'name',
          'slug',
          'updatedAt',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_createdAt = rawMap['createdAt'];
    DateOperators? _createdAt;
    if (raw_createdAt != null) {
      final map_createdAt = _boundaryObject(
        raw_createdAt,
        createdAtPointer,
        violations,
      );
      if (map_createdAt != null) {
        DateOperators.fromWire(
          map_createdAt,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _createdAt = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, createdAtPointer),
          ),
        );
      }
    }
    final Object? raw_description = rawMap['description'];
    StringOperators? _description;
    if (raw_description != null) {
      final map_description = _boundaryObject(
        raw_description,
        descriptionPointer,
        violations,
      );
      if (map_description != null) {
        StringOperators.fromWire(
          map_description,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _description = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, descriptionPointer),
          ),
        );
      }
    }
    final Object? raw_id = rawMap['id'];
    IDOperators? _id;
    if (raw_id != null) {
      final map_id = _boundaryObject(raw_id, idPointer, violations);
      if (map_id != null) {
        IDOperators.fromWire(
          map_id,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _id = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, idPointer)),
        );
      }
    }
    final Object? raw_languageCode = rawMap['languageCode'];
    StringOperators? _languageCode;
    if (raw_languageCode != null) {
      final map_languageCode = _boundaryObject(
        raw_languageCode,
        languageCodePointer,
        violations,
      );
      if (map_languageCode != null) {
        StringOperators.fromWire(
          map_languageCode,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _languageCode = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, languageCodePointer),
          ),
        );
      }
    }
    final Object? raw_name = rawMap['name'];
    StringOperators? _name;
    if (raw_name != null) {
      final map_name = _boundaryObject(raw_name, namePointer, violations);
      if (map_name != null) {
        StringOperators.fromWire(
          map_name,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _name = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, namePointer)),
        );
      }
    }
    final Object? raw_slug = rawMap['slug'];
    StringOperators? _slug;
    if (raw_slug != null) {
      final map_slug = _boundaryObject(raw_slug, slugPointer, violations);
      if (map_slug != null) {
        StringOperators.fromWire(
          map_slug,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _slug = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, slugPointer)),
        );
      }
    }
    final Object? raw_updatedAt = rawMap['updatedAt'];
    DateOperators? _updatedAt;
    if (raw_updatedAt != null) {
      final map_updatedAt = _boundaryObject(
        raw_updatedAt,
        updatedAtPointer,
        violations,
      );
      if (map_updatedAt != null) {
        DateOperators.fromWire(
          map_updatedAt,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _updatedAt = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, updatedAtPointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ProductFilterParameter>(
        targetType: 'ProductFilterParameter',
        violations: violations,
      );
    }
    return BoundaryOk<ProductFilterParameter>(
      ProductFilterParameter.fromTrusted(
        createdAt: _createdAt,
        description: _description,
        id: _id,
        languageCode: _languageCode,
        name: _name,
        slug: _slug,
        updatedAt: _updatedAt,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ProductFilterParameter',
      );
    }
    final map = <String, Object?>{};
    final _createdAt = this.createdAt;
    if (_createdAt != null) {
      map['createdAt'] = _createdAt.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _description = this.description;
    if (_description != null) {
      map['description'] = _description.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _languageCode = this.languageCode;
    if (_languageCode != null) {
      map['languageCode'] = _languageCode.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _name = this.name;
    if (_name != null) {
      map['name'] = _name.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _slug = this.slug;
    if (_slug != null) {
      map['slug'] = _slug.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _updatedAt = this.updatedAt;
    if (_updatedAt != null) {
      map['updatedAt'] = _updatedAt.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    return map;
  }

  static ZorphyBoundaryResult<ProductFilterParameter> fromJson(
    Map<String, dynamic> json,
  ) {
    return ProductFilterParameter.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProductFilterParameter].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProductFilterParameter, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<ProductFilterParameter, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateOperators?),
      ),
      descriptionPointer => ZorphyLens<ProductFilterParameter, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) =>
            root.copyWith(description: value as StringOperators?),
      ),
      idPointer => ZorphyLens<ProductFilterParameter, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as IDOperators?),
      ),
      languageCodePointer => ZorphyLens<ProductFilterParameter, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as StringOperators?),
      ),
      namePointer => ZorphyLens<ProductFilterParameter, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as StringOperators?),
      ),
      slugPointer => ZorphyLens<ProductFilterParameter, Object?>(
        path: slugPointer,
        get: (root) => root.slug,
        set: (root, value) => root.copyWith(slug: value as StringOperators?),
      ),
      updatedAtPointer => ZorphyLens<ProductFilterParameter, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateOperators?),
      ),
      _ => null,
    };
  }
}

abstract interface class ProductFilterParameterCopyWith {
  ProductFilterParameter call({
    Object? createdAt = _sentinel,
    Object? description = _sentinel,
    Object? id = _sentinel,
    Object? languageCode = _sentinel,
    Object? name = _sentinel,
    Object? slug = _sentinel,
    Object? updatedAt = _sentinel,
  });
}

final class _ProductFilterParameterCopyWith
    implements ProductFilterParameterCopyWith {
  const _ProductFilterParameterCopyWith(this._value);

  final ProductFilterParameter _value;

  @override
  ProductFilterParameter call({
    Object? createdAt = _sentinel,
    Object? description = _sentinel,
    Object? id = _sentinel,
    Object? languageCode = _sentinel,
    Object? name = _sentinel,
    Object? slug = _sentinel,
    Object? updatedAt = _sentinel,
  }) {
    _value;
    return ProductFilterParameter.fromTrusted(
      createdAt: _zorphyCopyWithIdentical(createdAt, _sentinel)
          ? _value.createdAt
          : createdAt as DateOperators?,
      description: _zorphyCopyWithIdentical(description, _sentinel)
          ? _value.description
          : description as StringOperators?,
      id: _zorphyCopyWithIdentical(id, _sentinel)
          ? _value.id
          : id as IDOperators?,
      languageCode: _zorphyCopyWithIdentical(languageCode, _sentinel)
          ? _value.languageCode
          : languageCode as StringOperators?,
      name: _zorphyCopyWithIdentical(name, _sentinel)
          ? _value.name
          : name as StringOperators?,
      slug: _zorphyCopyWithIdentical(slug, _sentinel)
          ? _value.slug
          : slug as StringOperators?,
      updatedAt: _zorphyCopyWithIdentical(updatedAt, _sentinel)
          ? _value.updatedAt
          : updatedAt as DateOperators?,
    );
  }
}

class ProductFilterParameterMockData {
  ProductFilterParameterMockData._();

  static ProductFilterParameter single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ProductFilterParameterMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ProductFilterParameter.fromTrusted(
      createdAt: DateOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      description: StringOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      id: IDOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      languageCode: StringOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      name: StringOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      slug: StringOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      updatedAt: DateOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static ProductFilterParameter? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ProductFilterParameter> list({int count = 10}) {
    return List<ProductFilterParameter>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ProductFilterParameterWireFixtures {
  ProductFilterParameterWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProductFilterParameterMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final maps = <Map<String, Object?>>[];
    return maps;
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) {
    return 'null';
  }
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

List<FieldViolation> _boundaryPrefix(
  List<FieldViolation> violations,
  String path,
) {
  return violations
      .map(
        (violation) => FieldViolation(
          path: path + violation.path,
          expected: violation.expected,
          actual: violation.actual,
          code: violation.code,
        ),
      )
      .toList();
}

Map<String, Object?>? _boundaryObject(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is Map<String, Object?>) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [ProductFilterParameter] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProductFilterParameter.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProductFilterParameterLenses {
  const ProductFilterParameterLenses();

  ZorphyLens<ProductFilterParameter, DateOperators?> get createdAt =>
      const ZorphyLens<ProductFilterParameter, DateOperators?>(
        path: ProductFilterParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateOperators? _getCreatedAt(ProductFilterParameter root) =>
      root.createdAt;

  static ProductFilterParameter _setCreatedAt(
    ProductFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<ProductFilterParameter, StringOperators?> get description =>
      const ZorphyLens<ProductFilterParameter, StringOperators?>(
        path: ProductFilterParameter.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static StringOperators? _getDescription(ProductFilterParameter root) =>
      root.description;

  static ProductFilterParameter _setDescription(
    ProductFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(description: value);

  ZorphyLens<ProductFilterParameter, IDOperators?> get id =>
      const ZorphyLens<ProductFilterParameter, IDOperators?>(
        path: ProductFilterParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static IDOperators? _getId(ProductFilterParameter root) => root.id;

  static ProductFilterParameter _setId(
    ProductFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(id: value);

  ZorphyLens<ProductFilterParameter, StringOperators?> get languageCode =>
      const ZorphyLens<ProductFilterParameter, StringOperators?>(
        path: ProductFilterParameter.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static StringOperators? _getLanguageCode(ProductFilterParameter root) =>
      root.languageCode;

  static ProductFilterParameter _setLanguageCode(
    ProductFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<ProductFilterParameter, StringOperators?> get name =>
      const ZorphyLens<ProductFilterParameter, StringOperators?>(
        path: ProductFilterParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static StringOperators? _getName(ProductFilterParameter root) => root.name;

  static ProductFilterParameter _setName(
    ProductFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(name: value);

  ZorphyLens<ProductFilterParameter, StringOperators?> get slug =>
      const ZorphyLens<ProductFilterParameter, StringOperators?>(
        path: ProductFilterParameter.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static StringOperators? _getSlug(ProductFilterParameter root) => root.slug;

  static ProductFilterParameter _setSlug(
    ProductFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(slug: value);

  ZorphyLens<ProductFilterParameter, DateOperators?> get updatedAt =>
      const ZorphyLens<ProductFilterParameter, DateOperators?>(
        path: ProductFilterParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateOperators? _getUpdatedAt(ProductFilterParameter root) =>
      root.updatedAt;

  static ProductFilterParameter _setUpdatedAt(
    ProductFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [ProductFilterParameter] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProductFilterParameterFields.all`.
abstract final class ProductFilterParameterFields {
  static const ZorphyField<ProductFilterParameter, DateOperators?> createdAt =
      ZorphyField<ProductFilterParameter, DateOperators?>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: ProductFilterParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<ProductFilterParameter, StringOperators?>
  description = ZorphyField<ProductFilterParameter, StringOperators?>(
    name: 'description',
    jsonKey: 'description',
    pointer: ProductFilterParameter.descriptionPointer,
    get: _getDescription,
    set: _setDescription,
  );

  static const ZorphyField<ProductFilterParameter, IDOperators?> id =
      ZorphyField<ProductFilterParameter, IDOperators?>(
        name: 'id',
        jsonKey: 'id',
        pointer: ProductFilterParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<ProductFilterParameter, StringOperators?>
  languageCode = ZorphyField<ProductFilterParameter, StringOperators?>(
    name: 'languageCode',
    jsonKey: 'languageCode',
    pointer: ProductFilterParameter.languageCodePointer,
    get: _getLanguageCode,
    set: _setLanguageCode,
  );

  static const ZorphyField<ProductFilterParameter, StringOperators?> name =
      ZorphyField<ProductFilterParameter, StringOperators?>(
        name: 'name',
        jsonKey: 'name',
        pointer: ProductFilterParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<ProductFilterParameter, StringOperators?> slug =
      ZorphyField<ProductFilterParameter, StringOperators?>(
        name: 'slug',
        jsonKey: 'slug',
        pointer: ProductFilterParameter.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static const ZorphyField<ProductFilterParameter, DateOperators?> updatedAt =
      ZorphyField<ProductFilterParameter, DateOperators?>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: ProductFilterParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<ProductFilterParameter, Object?>> all =
      List.unmodifiable([
        createdAt.asObject,
        description.asObject,
        id.asObject,
        languageCode.asObject,
        name.asObject,
        slug.asObject,
        updatedAt.asObject,
      ]);

  static DateOperators? _getCreatedAt(ProductFilterParameter root) =>
      root.createdAt;

  static ProductFilterParameter _setCreatedAt(
    ProductFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(createdAt: value);

  static StringOperators? _getDescription(ProductFilterParameter root) =>
      root.description;

  static ProductFilterParameter _setDescription(
    ProductFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(description: value);

  static IDOperators? _getId(ProductFilterParameter root) => root.id;

  static ProductFilterParameter _setId(
    ProductFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(id: value);

  static StringOperators? _getLanguageCode(ProductFilterParameter root) =>
      root.languageCode;

  static ProductFilterParameter _setLanguageCode(
    ProductFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(languageCode: value);

  static StringOperators? _getName(ProductFilterParameter root) => root.name;

  static ProductFilterParameter _setName(
    ProductFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(name: value);

  static StringOperators? _getSlug(ProductFilterParameter root) => root.slug;

  static ProductFilterParameter _setSlug(
    ProductFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(slug: value);

  static DateOperators? _getUpdatedAt(ProductFilterParameter root) =>
      root.updatedAt;

  static ProductFilterParameter _setUpdatedAt(
    ProductFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [ProductFilterParameter] (arrrrny/zorphy#1167).
final class _ProductFilterParameterDescriptor
    implements ZorphyValueDescriptor<ProductFilterParameter> {
  const _ProductFilterParameterDescriptor._();

  static final List<ZorphyDescriptorField<ProductFilterParameter, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ProductFilterParameter, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateOperators?),
    )),
    (ZorphyDescriptorField<ProductFilterParameter, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) =>
          entity.copyWith(description: value as StringOperators?),
    )),
    (ZorphyDescriptorField<ProductFilterParameter, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as IDOperators?),
    )),
    (ZorphyDescriptorField<ProductFilterParameter, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) =>
          entity.copyWith(languageCode: value as StringOperators?),
    )),
    (ZorphyDescriptorField<ProductFilterParameter, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as StringOperators?),
    )),
    (ZorphyDescriptorField<ProductFilterParameter, Object?>(
      'slug',
      (entity) => entity.slug,
      (entity, value) => entity.copyWith(slug: value as StringOperators?),
    )),
    (ZorphyDescriptorField<ProductFilterParameter, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateOperators?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ProductFilterParameter.createdAtPointer,
    ProductFilterParameter.descriptionPointer,
    ProductFilterParameter.idPointer,
    ProductFilterParameter.languageCodePointer,
    ProductFilterParameter.namePointer,
    ProductFilterParameter.slugPointer,
    ProductFilterParameter.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ProductFilterParameter.createdAtPointer,
    ProductFilterParameter.descriptionPointer,
    ProductFilterParameter.idPointer,
    ProductFilterParameter.languageCodePointer,
    ProductFilterParameter.namePointer,
    ProductFilterParameter.slugPointer,
    ProductFilterParameter.updatedAtPointer,
  ];

  String get typeName {
    return 'ProductFilterParameter';
  }

  List<ZorphyDescriptorField<ProductFilterParameter, Object?>> get fields {
    return [
      ZorphyDescriptorField<ProductFilterParameter, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateOperators?),
      ),
      ZorphyDescriptorField<ProductFilterParameter, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) =>
            entity.copyWith(description: value as StringOperators?),
      ),
      ZorphyDescriptorField<ProductFilterParameter, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as IDOperators?),
      ),
      ZorphyDescriptorField<ProductFilterParameter, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) =>
            entity.copyWith(languageCode: value as StringOperators?),
      ),
      ZorphyDescriptorField<ProductFilterParameter, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as StringOperators?),
      ),
      ZorphyDescriptorField<ProductFilterParameter, Object?>(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as StringOperators?),
      ),
      ZorphyDescriptorField<ProductFilterParameter, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateOperators?),
      ),
    ];
  }

  Map<String, Object?> toWire(ProductFilterParameter entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ProductFilterParameter> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ProductFilterParameter.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ProductFilterParameter, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ProductFilterParameter, Object?>?
  _descriptorByPointer(String pointer) {
    final trimmed = pointer.startsWith('/') ? pointer.substring(1) : pointer;
    final tokens = trimmed
        .split('/')
        .map((t) => t.replaceAll('~1', '/').replaceAll('~0', '~'))
        .toList();
    final canonical = '/${tokens.join('/')}';
    for (var i = 0; i < _descriptorAllFields.length; i++) {
      if (_descriptorPointers[i] == canonical ||
          _descriptorWirePointers[i] == canonical) {
        return _descriptorAllFields[i];
      }
    }
    return null;
  }
}
