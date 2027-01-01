// dart format width=80
part of 'product_sort_parameter.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ProductSortParameter
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ProductSortParameter.fromTrusted({
    this.createdAt,
    this.description,
    this.id,
    this.name,
    this.slug,
    this.updatedAt,
  });

  final SortOrder? createdAt;

  final SortOrder? description;

  final SortOrder? id;

  final SortOrder? name;

  final SortOrder? slug;

  final SortOrder? updatedAt;

  static const ProductSortParameterLenses lenses = ProductSortParameterLenses();

  static const ZorphyValueDescriptor<ProductSortParameter> descriptor =
      _ProductSortParameterDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String descriptionPointer = '/description';

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String slugPointer = '/slug';

  static const String updatedAtPointer = '/updatedAt';

  ProductSortParameterCopyWith get copyWith =>
      _ProductSortParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductSortParameter &&
        this.createdAt == other.createdAt &&
        this.description == other.description &&
        this.id == other.id &&
        this.name == other.name &&
        this.slug == other.slug &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode =>
      Object.hashAll([createdAt, description, id, name, slug, updatedAt]);

  @override
  String toString() =>
      'ProductSortParameter(createdAt: ${createdAt}, description: ${description}, id: ${id}, name: ${name}, slug: ${slug}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<ProductSortParameter> fromWire(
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
      return BoundaryErr<ProductSortParameter>(
        targetType: 'ProductSortParameter',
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
    SortOrder? _createdAt;
    if (raw_createdAt != null) {
      _createdAt = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_createdAt,
        (v) => SortOrder.fromWire(v),
        createdAtPointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_description = rawMap['description'];
    SortOrder? _description;
    if (raw_description != null) {
      _description = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_description,
        (v) => SortOrder.fromWire(v),
        descriptionPointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_id = rawMap['id'];
    SortOrder? _id;
    if (raw_id != null) {
      _id = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_id,
        (v) => SortOrder.fromWire(v),
        idPointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_name = rawMap['name'];
    SortOrder? _name;
    if (raw_name != null) {
      _name = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_name,
        (v) => SortOrder.fromWire(v),
        namePointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_slug = rawMap['slug'];
    SortOrder? _slug;
    if (raw_slug != null) {
      _slug = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_slug,
        (v) => SortOrder.fromWire(v),
        slugPointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_updatedAt = rawMap['updatedAt'];
    SortOrder? _updatedAt;
    if (raw_updatedAt != null) {
      _updatedAt = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_updatedAt,
        (v) => SortOrder.fromWire(v),
        updatedAtPointer,
        violations,
        mode: mode,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ProductSortParameter>(
        targetType: 'ProductSortParameter',
        violations: violations,
      );
    }
    return BoundaryOk<ProductSortParameter>(
      ProductSortParameter.fromTrusted(
        createdAt: _createdAt,
        description: _description,
        id: _id,
        name: _name,
        slug: _slug,
        updatedAt: _updatedAt,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ProductSortParameter',
      );
    }
    final map = <String, Object?>{};
    final _createdAt = this.createdAt;
    if (_createdAt != null) {
      map['createdAt'] = _createdAt.toWire();
    }
    final _description = this.description;
    if (_description != null) {
      map['description'] = _description.toWire();
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id.toWire();
    }
    final _name = this.name;
    if (_name != null) {
      map['name'] = _name.toWire();
    }
    final _slug = this.slug;
    if (_slug != null) {
      map['slug'] = _slug.toWire();
    }
    final _updatedAt = this.updatedAt;
    if (_updatedAt != null) {
      map['updatedAt'] = _updatedAt.toWire();
    }
    return map;
  }

  static ZorphyBoundaryResult<ProductSortParameter> fromJson(
    Map<String, dynamic> json,
  ) {
    return ProductSortParameter.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProductSortParameter].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProductSortParameter, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<ProductSortParameter, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as SortOrder?),
      ),
      descriptionPointer => ZorphyLens<ProductSortParameter, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as SortOrder?),
      ),
      idPointer => ZorphyLens<ProductSortParameter, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as SortOrder?),
      ),
      namePointer => ZorphyLens<ProductSortParameter, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as SortOrder?),
      ),
      slugPointer => ZorphyLens<ProductSortParameter, Object?>(
        path: slugPointer,
        get: (root) => root.slug,
        set: (root, value) => root.copyWith(slug: value as SortOrder?),
      ),
      updatedAtPointer => ZorphyLens<ProductSortParameter, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as SortOrder?),
      ),
      _ => null,
    };
  }
}

abstract interface class ProductSortParameterCopyWith {
  ProductSortParameter call({
    Object? createdAt = _sentinel,
    Object? description = _sentinel,
    Object? id = _sentinel,
    Object? name = _sentinel,
    Object? slug = _sentinel,
    Object? updatedAt = _sentinel,
  });
}

final class _ProductSortParameterCopyWith
    implements ProductSortParameterCopyWith {
  const _ProductSortParameterCopyWith(this._value);

  final ProductSortParameter _value;

  @override
  ProductSortParameter call({
    Object? createdAt = _sentinel,
    Object? description = _sentinel,
    Object? id = _sentinel,
    Object? name = _sentinel,
    Object? slug = _sentinel,
    Object? updatedAt = _sentinel,
  }) {
    _value;
    return ProductSortParameter.fromTrusted(
      createdAt: _zorphyCopyWithIdentical(createdAt, _sentinel)
          ? _value.createdAt
          : createdAt as SortOrder?,
      description: _zorphyCopyWithIdentical(description, _sentinel)
          ? _value.description
          : description as SortOrder?,
      id: _zorphyCopyWithIdentical(id, _sentinel)
          ? _value.id
          : id as SortOrder?,
      name: _zorphyCopyWithIdentical(name, _sentinel)
          ? _value.name
          : name as SortOrder?,
      slug: _zorphyCopyWithIdentical(slug, _sentinel)
          ? _value.slug
          : slug as SortOrder?,
      updatedAt: _zorphyCopyWithIdentical(updatedAt, _sentinel)
          ? _value.updatedAt
          : updatedAt as SortOrder?,
    );
  }
}

class ProductSortParameterMockData {
  ProductSortParameterMockData._();

  static ProductSortParameter single({int seed = 0, int depth = 0}) {
    return ProductSortParameter.fromTrusted(
      createdAt: SortOrder.values[seed % SortOrder.values.length],
      description: SortOrder.values[seed % SortOrder.values.length],
      id: SortOrder.values[seed % SortOrder.values.length],
      name: SortOrder.values[seed % SortOrder.values.length],
      slug: SortOrder.values[seed % SortOrder.values.length],
      updatedAt: SortOrder.values[seed % SortOrder.values.length],
    );
  }

  static ProductSortParameter? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ProductSortParameter> list({int count = 10}) {
    return List<ProductSortParameter>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ProductSortParameterWireFixtures {
  ProductSortParameterWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProductSortParameterMockData.single(seed: seed).toWire();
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

T? _boundaryEnumFromWire<T extends Enum>(
  List<T> values,
  Object? raw,
  T? Function(String) parse,
  String path,
  List<FieldViolation> violations, {
  T? unknownValue = null,
  ZorphyWireMode mode = ZorphyWireMode.tolerant,
}) {
  if (raw is String) {
    try {
      final parsed = parse(raw);
      if (parsed != null) {
        return parsed;
      }
    } on Object {
      return ZorphyPatchWire.enumByName<T>(
        values,
        raw,
        path,
        violations,
        unknownValue: unknownValue,
        mode: mode,
      );
    }
  }
  return ZorphyPatchWire.enumByName<T>(
    values,
    raw,
    path,
    violations,
    unknownValue: unknownValue,
    mode: mode,
  );
}

/// Typed lenses over [ProductSortParameter] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProductSortParameter.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProductSortParameterLenses {
  const ProductSortParameterLenses();

  ZorphyLens<ProductSortParameter, SortOrder?> get createdAt =>
      const ZorphyLens<ProductSortParameter, SortOrder?>(
        path: ProductSortParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static SortOrder? _getCreatedAt(ProductSortParameter root) => root.createdAt;

  static ProductSortParameter _setCreatedAt(
    ProductSortParameter root,
    SortOrder? value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<ProductSortParameter, SortOrder?> get description =>
      const ZorphyLens<ProductSortParameter, SortOrder?>(
        path: ProductSortParameter.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static SortOrder? _getDescription(ProductSortParameter root) =>
      root.description;

  static ProductSortParameter _setDescription(
    ProductSortParameter root,
    SortOrder? value,
  ) => root.copyWith(description: value);

  ZorphyLens<ProductSortParameter, SortOrder?> get id =>
      const ZorphyLens<ProductSortParameter, SortOrder?>(
        path: ProductSortParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static SortOrder? _getId(ProductSortParameter root) => root.id;

  static ProductSortParameter _setId(
    ProductSortParameter root,
    SortOrder? value,
  ) => root.copyWith(id: value);

  ZorphyLens<ProductSortParameter, SortOrder?> get name =>
      const ZorphyLens<ProductSortParameter, SortOrder?>(
        path: ProductSortParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static SortOrder? _getName(ProductSortParameter root) => root.name;

  static ProductSortParameter _setName(
    ProductSortParameter root,
    SortOrder? value,
  ) => root.copyWith(name: value);

  ZorphyLens<ProductSortParameter, SortOrder?> get slug =>
      const ZorphyLens<ProductSortParameter, SortOrder?>(
        path: ProductSortParameter.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static SortOrder? _getSlug(ProductSortParameter root) => root.slug;

  static ProductSortParameter _setSlug(
    ProductSortParameter root,
    SortOrder? value,
  ) => root.copyWith(slug: value);

  ZorphyLens<ProductSortParameter, SortOrder?> get updatedAt =>
      const ZorphyLens<ProductSortParameter, SortOrder?>(
        path: ProductSortParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static SortOrder? _getUpdatedAt(ProductSortParameter root) => root.updatedAt;

  static ProductSortParameter _setUpdatedAt(
    ProductSortParameter root,
    SortOrder? value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [ProductSortParameter] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProductSortParameterFields.all`.
abstract final class ProductSortParameterFields {
  static const ZorphyField<ProductSortParameter, SortOrder?> createdAt =
      ZorphyField<ProductSortParameter, SortOrder?>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: ProductSortParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<ProductSortParameter, SortOrder?> description =
      ZorphyField<ProductSortParameter, SortOrder?>(
        name: 'description',
        jsonKey: 'description',
        pointer: ProductSortParameter.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<ProductSortParameter, SortOrder?> id =
      ZorphyField<ProductSortParameter, SortOrder?>(
        name: 'id',
        jsonKey: 'id',
        pointer: ProductSortParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<ProductSortParameter, SortOrder?> name =
      ZorphyField<ProductSortParameter, SortOrder?>(
        name: 'name',
        jsonKey: 'name',
        pointer: ProductSortParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<ProductSortParameter, SortOrder?> slug =
      ZorphyField<ProductSortParameter, SortOrder?>(
        name: 'slug',
        jsonKey: 'slug',
        pointer: ProductSortParameter.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static const ZorphyField<ProductSortParameter, SortOrder?> updatedAt =
      ZorphyField<ProductSortParameter, SortOrder?>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: ProductSortParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<ProductSortParameter, Object?>> all =
      List.unmodifiable([
        createdAt.asObject,
        description.asObject,
        id.asObject,
        name.asObject,
        slug.asObject,
        updatedAt.asObject,
      ]);

  static SortOrder? _getCreatedAt(ProductSortParameter root) => root.createdAt;

  static ProductSortParameter _setCreatedAt(
    ProductSortParameter root,
    SortOrder? value,
  ) => root.copyWith(createdAt: value);

  static SortOrder? _getDescription(ProductSortParameter root) =>
      root.description;

  static ProductSortParameter _setDescription(
    ProductSortParameter root,
    SortOrder? value,
  ) => root.copyWith(description: value);

  static SortOrder? _getId(ProductSortParameter root) => root.id;

  static ProductSortParameter _setId(
    ProductSortParameter root,
    SortOrder? value,
  ) => root.copyWith(id: value);

  static SortOrder? _getName(ProductSortParameter root) => root.name;

  static ProductSortParameter _setName(
    ProductSortParameter root,
    SortOrder? value,
  ) => root.copyWith(name: value);

  static SortOrder? _getSlug(ProductSortParameter root) => root.slug;

  static ProductSortParameter _setSlug(
    ProductSortParameter root,
    SortOrder? value,
  ) => root.copyWith(slug: value);

  static SortOrder? _getUpdatedAt(ProductSortParameter root) => root.updatedAt;

  static ProductSortParameter _setUpdatedAt(
    ProductSortParameter root,
    SortOrder? value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [ProductSortParameter] (arrrrny/zorphy#1167).
final class _ProductSortParameterDescriptor
    implements ZorphyValueDescriptor<ProductSortParameter> {
  const _ProductSortParameterDescriptor._();

  static final List<ZorphyDescriptorField<ProductSortParameter, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ProductSortParameter, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as SortOrder?),
    )),
    (ZorphyDescriptorField<ProductSortParameter, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as SortOrder?),
    )),
    (ZorphyDescriptorField<ProductSortParameter, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as SortOrder?),
    )),
    (ZorphyDescriptorField<ProductSortParameter, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as SortOrder?),
    )),
    (ZorphyDescriptorField<ProductSortParameter, Object?>(
      'slug',
      (entity) => entity.slug,
      (entity, value) => entity.copyWith(slug: value as SortOrder?),
    )),
    (ZorphyDescriptorField<ProductSortParameter, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as SortOrder?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ProductSortParameter.createdAtPointer,
    ProductSortParameter.descriptionPointer,
    ProductSortParameter.idPointer,
    ProductSortParameter.namePointer,
    ProductSortParameter.slugPointer,
    ProductSortParameter.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ProductSortParameter.createdAtPointer,
    ProductSortParameter.descriptionPointer,
    ProductSortParameter.idPointer,
    ProductSortParameter.namePointer,
    ProductSortParameter.slugPointer,
    ProductSortParameter.updatedAtPointer,
  ];

  String get typeName {
    return 'ProductSortParameter';
  }

  List<ZorphyDescriptorField<ProductSortParameter, Object?>> get fields {
    return [
      ZorphyDescriptorField<ProductSortParameter, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as SortOrder?),
      ),
      ZorphyDescriptorField<ProductSortParameter, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as SortOrder?),
      ),
      ZorphyDescriptorField<ProductSortParameter, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as SortOrder?),
      ),
      ZorphyDescriptorField<ProductSortParameter, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as SortOrder?),
      ),
      ZorphyDescriptorField<ProductSortParameter, Object?>(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as SortOrder?),
      ),
      ZorphyDescriptorField<ProductSortParameter, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as SortOrder?),
      ),
    ];
  }

  Map<String, Object?> toWire(ProductSortParameter entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ProductSortParameter> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ProductSortParameter.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ProductSortParameter, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ProductSortParameter, Object?>?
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
