// dart format width=80
part of 'collection_sort_parameter.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class CollectionSortParameter
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CollectionSortParameter.fromTrusted({
    this.createdAt,
    this.description,
    this.id,
    this.name,
    this.parentId,
    this.position,
    this.slug,
    this.updatedAt,
  });

  final SortOrder? createdAt;

  final SortOrder? description;

  final SortOrder? id;

  final SortOrder? name;

  final SortOrder? parentId;

  final SortOrder? position;

  final SortOrder? slug;

  final SortOrder? updatedAt;

  static const CollectionSortParameterLenses lenses =
      CollectionSortParameterLenses();

  static const ZorphyValueDescriptor<CollectionSortParameter> descriptor =
      _CollectionSortParameterDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String descriptionPointer = '/description';

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String parentIdPointer = '/parentId';

  static const String positionPointer = '/position';

  static const String slugPointer = '/slug';

  static const String updatedAtPointer = '/updatedAt';

  CollectionSortParameterCopyWith get copyWith =>
      _CollectionSortParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CollectionSortParameter &&
        this.createdAt == other.createdAt &&
        this.description == other.description &&
        this.id == other.id &&
        this.name == other.name &&
        this.parentId == other.parentId &&
        this.position == other.position &&
        this.slug == other.slug &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    createdAt,
    description,
    id,
    name,
    parentId,
    position,
    slug,
    updatedAt,
  ]);

  @override
  String toString() =>
      'CollectionSortParameter(createdAt: ${createdAt}, description: ${description}, id: ${id}, name: ${name}, parentId: ${parentId}, position: ${position}, slug: ${slug}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<CollectionSortParameter> fromWire(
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
      return BoundaryErr<CollectionSortParameter>(
        targetType: 'CollectionSortParameter',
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
          'parentId',
          'position',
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
    final Object? raw_parentId = rawMap['parentId'];
    SortOrder? _parentId;
    if (raw_parentId != null) {
      _parentId = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_parentId,
        (v) => SortOrder.fromWire(v),
        parentIdPointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_position = rawMap['position'];
    SortOrder? _position;
    if (raw_position != null) {
      _position = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_position,
        (v) => SortOrder.fromWire(v),
        positionPointer,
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
      return BoundaryErr<CollectionSortParameter>(
        targetType: 'CollectionSortParameter',
        violations: violations,
      );
    }
    return BoundaryOk<CollectionSortParameter>(
      CollectionSortParameter.fromTrusted(
        createdAt: _createdAt,
        description: _description,
        id: _id,
        name: _name,
        parentId: _parentId,
        position: _position,
        slug: _slug,
        updatedAt: _updatedAt,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CollectionSortParameter',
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
    final _parentId = this.parentId;
    if (_parentId != null) {
      map['parentId'] = _parentId.toWire();
    }
    final _position = this.position;
    if (_position != null) {
      map['position'] = _position.toWire();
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

  static ZorphyBoundaryResult<CollectionSortParameter> fromJson(
    Map<String, dynamic> json,
  ) {
    return CollectionSortParameter.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CollectionSortParameter].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CollectionSortParameter, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<CollectionSortParameter, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as SortOrder?),
      ),
      descriptionPointer => ZorphyLens<CollectionSortParameter, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as SortOrder?),
      ),
      idPointer => ZorphyLens<CollectionSortParameter, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as SortOrder?),
      ),
      namePointer => ZorphyLens<CollectionSortParameter, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as SortOrder?),
      ),
      parentIdPointer => ZorphyLens<CollectionSortParameter, Object?>(
        path: parentIdPointer,
        get: (root) => root.parentId,
        set: (root, value) => root.copyWith(parentId: value as SortOrder?),
      ),
      positionPointer => ZorphyLens<CollectionSortParameter, Object?>(
        path: positionPointer,
        get: (root) => root.position,
        set: (root, value) => root.copyWith(position: value as SortOrder?),
      ),
      slugPointer => ZorphyLens<CollectionSortParameter, Object?>(
        path: slugPointer,
        get: (root) => root.slug,
        set: (root, value) => root.copyWith(slug: value as SortOrder?),
      ),
      updatedAtPointer => ZorphyLens<CollectionSortParameter, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as SortOrder?),
      ),
      _ => null,
    };
  }
}

abstract interface class CollectionSortParameterCopyWith {
  CollectionSortParameter call({
    Object? createdAt = _sentinel,
    Object? description = _sentinel,
    Object? id = _sentinel,
    Object? name = _sentinel,
    Object? parentId = _sentinel,
    Object? position = _sentinel,
    Object? slug = _sentinel,
    Object? updatedAt = _sentinel,
  });
}

final class _CollectionSortParameterCopyWith
    implements CollectionSortParameterCopyWith {
  const _CollectionSortParameterCopyWith(this._value);

  final CollectionSortParameter _value;

  @override
  CollectionSortParameter call({
    Object? createdAt = _sentinel,
    Object? description = _sentinel,
    Object? id = _sentinel,
    Object? name = _sentinel,
    Object? parentId = _sentinel,
    Object? position = _sentinel,
    Object? slug = _sentinel,
    Object? updatedAt = _sentinel,
  }) {
    _value;
    return CollectionSortParameter.fromTrusted(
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
      parentId: _zorphyCopyWithIdentical(parentId, _sentinel)
          ? _value.parentId
          : parentId as SortOrder?,
      position: _zorphyCopyWithIdentical(position, _sentinel)
          ? _value.position
          : position as SortOrder?,
      slug: _zorphyCopyWithIdentical(slug, _sentinel)
          ? _value.slug
          : slug as SortOrder?,
      updatedAt: _zorphyCopyWithIdentical(updatedAt, _sentinel)
          ? _value.updatedAt
          : updatedAt as SortOrder?,
    );
  }
}

class CollectionSortParameterMockData {
  CollectionSortParameterMockData._();

  static CollectionSortParameter single({int seed = 0, int depth = 0}) {
    return CollectionSortParameter.fromTrusted(
      createdAt: SortOrder.values[seed % SortOrder.values.length],
      description: SortOrder.values[seed % SortOrder.values.length],
      id: SortOrder.values[seed % SortOrder.values.length],
      name: SortOrder.values[seed % SortOrder.values.length],
      parentId: SortOrder.values[seed % SortOrder.values.length],
      position: SortOrder.values[seed % SortOrder.values.length],
      slug: SortOrder.values[seed % SortOrder.values.length],
      updatedAt: SortOrder.values[seed % SortOrder.values.length],
    );
  }

  static CollectionSortParameter? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CollectionSortParameter> list({int count = 10}) {
    return List<CollectionSortParameter>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CollectionSortParameterWireFixtures {
  CollectionSortParameterWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CollectionSortParameterMockData.single(seed: seed).toWire();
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

/// Typed lenses over [CollectionSortParameter] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CollectionSortParameter.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CollectionSortParameterLenses {
  const CollectionSortParameterLenses();

  ZorphyLens<CollectionSortParameter, SortOrder?> get createdAt =>
      const ZorphyLens<CollectionSortParameter, SortOrder?>(
        path: CollectionSortParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static SortOrder? _getCreatedAt(CollectionSortParameter root) =>
      root.createdAt;

  static CollectionSortParameter _setCreatedAt(
    CollectionSortParameter root,
    SortOrder? value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<CollectionSortParameter, SortOrder?> get description =>
      const ZorphyLens<CollectionSortParameter, SortOrder?>(
        path: CollectionSortParameter.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static SortOrder? _getDescription(CollectionSortParameter root) =>
      root.description;

  static CollectionSortParameter _setDescription(
    CollectionSortParameter root,
    SortOrder? value,
  ) => root.copyWith(description: value);

  ZorphyLens<CollectionSortParameter, SortOrder?> get id =>
      const ZorphyLens<CollectionSortParameter, SortOrder?>(
        path: CollectionSortParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static SortOrder? _getId(CollectionSortParameter root) => root.id;

  static CollectionSortParameter _setId(
    CollectionSortParameter root,
    SortOrder? value,
  ) => root.copyWith(id: value);

  ZorphyLens<CollectionSortParameter, SortOrder?> get name =>
      const ZorphyLens<CollectionSortParameter, SortOrder?>(
        path: CollectionSortParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static SortOrder? _getName(CollectionSortParameter root) => root.name;

  static CollectionSortParameter _setName(
    CollectionSortParameter root,
    SortOrder? value,
  ) => root.copyWith(name: value);

  ZorphyLens<CollectionSortParameter, SortOrder?> get parentId =>
      const ZorphyLens<CollectionSortParameter, SortOrder?>(
        path: CollectionSortParameter.parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static SortOrder? _getParentId(CollectionSortParameter root) => root.parentId;

  static CollectionSortParameter _setParentId(
    CollectionSortParameter root,
    SortOrder? value,
  ) => root.copyWith(parentId: value);

  ZorphyLens<CollectionSortParameter, SortOrder?> get position =>
      const ZorphyLens<CollectionSortParameter, SortOrder?>(
        path: CollectionSortParameter.positionPointer,
        get: _getPosition,
        set: _setPosition,
      );

  static SortOrder? _getPosition(CollectionSortParameter root) => root.position;

  static CollectionSortParameter _setPosition(
    CollectionSortParameter root,
    SortOrder? value,
  ) => root.copyWith(position: value);

  ZorphyLens<CollectionSortParameter, SortOrder?> get slug =>
      const ZorphyLens<CollectionSortParameter, SortOrder?>(
        path: CollectionSortParameter.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static SortOrder? _getSlug(CollectionSortParameter root) => root.slug;

  static CollectionSortParameter _setSlug(
    CollectionSortParameter root,
    SortOrder? value,
  ) => root.copyWith(slug: value);

  ZorphyLens<CollectionSortParameter, SortOrder?> get updatedAt =>
      const ZorphyLens<CollectionSortParameter, SortOrder?>(
        path: CollectionSortParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static SortOrder? _getUpdatedAt(CollectionSortParameter root) =>
      root.updatedAt;

  static CollectionSortParameter _setUpdatedAt(
    CollectionSortParameter root,
    SortOrder? value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [CollectionSortParameter] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CollectionSortParameterFields.all`.
abstract final class CollectionSortParameterFields {
  static const ZorphyField<CollectionSortParameter, SortOrder?> createdAt =
      ZorphyField<CollectionSortParameter, SortOrder?>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: CollectionSortParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<CollectionSortParameter, SortOrder?> description =
      ZorphyField<CollectionSortParameter, SortOrder?>(
        name: 'description',
        jsonKey: 'description',
        pointer: CollectionSortParameter.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<CollectionSortParameter, SortOrder?> id =
      ZorphyField<CollectionSortParameter, SortOrder?>(
        name: 'id',
        jsonKey: 'id',
        pointer: CollectionSortParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<CollectionSortParameter, SortOrder?> name =
      ZorphyField<CollectionSortParameter, SortOrder?>(
        name: 'name',
        jsonKey: 'name',
        pointer: CollectionSortParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<CollectionSortParameter, SortOrder?> parentId =
      ZorphyField<CollectionSortParameter, SortOrder?>(
        name: 'parentId',
        jsonKey: 'parentId',
        pointer: CollectionSortParameter.parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static const ZorphyField<CollectionSortParameter, SortOrder?> position =
      ZorphyField<CollectionSortParameter, SortOrder?>(
        name: 'position',
        jsonKey: 'position',
        pointer: CollectionSortParameter.positionPointer,
        get: _getPosition,
        set: _setPosition,
      );

  static const ZorphyField<CollectionSortParameter, SortOrder?> slug =
      ZorphyField<CollectionSortParameter, SortOrder?>(
        name: 'slug',
        jsonKey: 'slug',
        pointer: CollectionSortParameter.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static const ZorphyField<CollectionSortParameter, SortOrder?> updatedAt =
      ZorphyField<CollectionSortParameter, SortOrder?>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: CollectionSortParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<CollectionSortParameter, Object?>> all =
      List.unmodifiable([
        createdAt.asObject,
        description.asObject,
        id.asObject,
        name.asObject,
        parentId.asObject,
        position.asObject,
        slug.asObject,
        updatedAt.asObject,
      ]);

  static SortOrder? _getCreatedAt(CollectionSortParameter root) =>
      root.createdAt;

  static CollectionSortParameter _setCreatedAt(
    CollectionSortParameter root,
    SortOrder? value,
  ) => root.copyWith(createdAt: value);

  static SortOrder? _getDescription(CollectionSortParameter root) =>
      root.description;

  static CollectionSortParameter _setDescription(
    CollectionSortParameter root,
    SortOrder? value,
  ) => root.copyWith(description: value);

  static SortOrder? _getId(CollectionSortParameter root) => root.id;

  static CollectionSortParameter _setId(
    CollectionSortParameter root,
    SortOrder? value,
  ) => root.copyWith(id: value);

  static SortOrder? _getName(CollectionSortParameter root) => root.name;

  static CollectionSortParameter _setName(
    CollectionSortParameter root,
    SortOrder? value,
  ) => root.copyWith(name: value);

  static SortOrder? _getParentId(CollectionSortParameter root) => root.parentId;

  static CollectionSortParameter _setParentId(
    CollectionSortParameter root,
    SortOrder? value,
  ) => root.copyWith(parentId: value);

  static SortOrder? _getPosition(CollectionSortParameter root) => root.position;

  static CollectionSortParameter _setPosition(
    CollectionSortParameter root,
    SortOrder? value,
  ) => root.copyWith(position: value);

  static SortOrder? _getSlug(CollectionSortParameter root) => root.slug;

  static CollectionSortParameter _setSlug(
    CollectionSortParameter root,
    SortOrder? value,
  ) => root.copyWith(slug: value);

  static SortOrder? _getUpdatedAt(CollectionSortParameter root) =>
      root.updatedAt;

  static CollectionSortParameter _setUpdatedAt(
    CollectionSortParameter root,
    SortOrder? value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [CollectionSortParameter] (arrrrny/zorphy#1167).
final class _CollectionSortParameterDescriptor
    implements ZorphyValueDescriptor<CollectionSortParameter> {
  const _CollectionSortParameterDescriptor._();

  static final List<ZorphyDescriptorField<CollectionSortParameter, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<CollectionSortParameter, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as SortOrder?),
    )),
    (ZorphyDescriptorField<CollectionSortParameter, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as SortOrder?),
    )),
    (ZorphyDescriptorField<CollectionSortParameter, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as SortOrder?),
    )),
    (ZorphyDescriptorField<CollectionSortParameter, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as SortOrder?),
    )),
    (ZorphyDescriptorField<CollectionSortParameter, Object?>(
      'parentId',
      (entity) => entity.parentId,
      (entity, value) => entity.copyWith(parentId: value as SortOrder?),
    )),
    (ZorphyDescriptorField<CollectionSortParameter, Object?>(
      'position',
      (entity) => entity.position,
      (entity, value) => entity.copyWith(position: value as SortOrder?),
    )),
    (ZorphyDescriptorField<CollectionSortParameter, Object?>(
      'slug',
      (entity) => entity.slug,
      (entity, value) => entity.copyWith(slug: value as SortOrder?),
    )),
    (ZorphyDescriptorField<CollectionSortParameter, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as SortOrder?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CollectionSortParameter.createdAtPointer,
    CollectionSortParameter.descriptionPointer,
    CollectionSortParameter.idPointer,
    CollectionSortParameter.namePointer,
    CollectionSortParameter.parentIdPointer,
    CollectionSortParameter.positionPointer,
    CollectionSortParameter.slugPointer,
    CollectionSortParameter.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CollectionSortParameter.createdAtPointer,
    CollectionSortParameter.descriptionPointer,
    CollectionSortParameter.idPointer,
    CollectionSortParameter.namePointer,
    CollectionSortParameter.parentIdPointer,
    CollectionSortParameter.positionPointer,
    CollectionSortParameter.slugPointer,
    CollectionSortParameter.updatedAtPointer,
  ];

  String get typeName {
    return 'CollectionSortParameter';
  }

  List<ZorphyDescriptorField<CollectionSortParameter, Object?>> get fields {
    return [
      ZorphyDescriptorField<CollectionSortParameter, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as SortOrder?),
      ),
      ZorphyDescriptorField<CollectionSortParameter, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as SortOrder?),
      ),
      ZorphyDescriptorField<CollectionSortParameter, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as SortOrder?),
      ),
      ZorphyDescriptorField<CollectionSortParameter, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as SortOrder?),
      ),
      ZorphyDescriptorField<CollectionSortParameter, Object?>(
        'parentId',
        (entity) => entity.parentId,
        (entity, value) => entity.copyWith(parentId: value as SortOrder?),
      ),
      ZorphyDescriptorField<CollectionSortParameter, Object?>(
        'position',
        (entity) => entity.position,
        (entity, value) => entity.copyWith(position: value as SortOrder?),
      ),
      ZorphyDescriptorField<CollectionSortParameter, Object?>(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as SortOrder?),
      ),
      ZorphyDescriptorField<CollectionSortParameter, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as SortOrder?),
      ),
    ];
  }

  Map<String, Object?> toWire(CollectionSortParameter entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CollectionSortParameter> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CollectionSortParameter.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CollectionSortParameter, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CollectionSortParameter, Object?>?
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
