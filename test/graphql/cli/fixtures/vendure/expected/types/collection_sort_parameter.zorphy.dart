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
      _createdAt = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_createdAt,
        createdAtPointer,
        violations,
      );
    }
    final Object? raw_description = rawMap['description'];
    SortOrder? _description;
    if (raw_description != null) {
      _description = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_description,
        descriptionPointer,
        violations,
      );
    }
    final Object? raw_id = rawMap['id'];
    SortOrder? _id;
    if (raw_id != null) {
      _id = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_id,
        idPointer,
        violations,
      );
    }
    final Object? raw_name = rawMap['name'];
    SortOrder? _name;
    if (raw_name != null) {
      _name = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_name,
        namePointer,
        violations,
      );
    }
    final Object? raw_parentId = rawMap['parentId'];
    SortOrder? _parentId;
    if (raw_parentId != null) {
      _parentId = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_parentId,
        parentIdPointer,
        violations,
      );
    }
    final Object? raw_position = rawMap['position'];
    SortOrder? _position;
    if (raw_position != null) {
      _position = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_position,
        positionPointer,
        violations,
      );
    }
    final Object? raw_slug = rawMap['slug'];
    SortOrder? _slug;
    if (raw_slug != null) {
      _slug = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_slug,
        slugPointer,
        violations,
      );
    }
    final Object? raw_updatedAt = rawMap['updatedAt'];
    SortOrder? _updatedAt;
    if (raw_updatedAt != null) {
      _updatedAt = ZorphyPatchWire.enumByName<SortOrder>(
        SortOrder.values,
        raw_updatedAt,
        updatedAtPointer,
        violations,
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
      map['createdAt'] = _createdAt.name;
    }
    final _description = this.description;
    if (_description != null) {
      map['description'] = _description.name;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id.name;
    }
    final _name = this.name;
    if (_name != null) {
      map['name'] = _name.name;
    }
    final _parentId = this.parentId;
    if (_parentId != null) {
      map['parentId'] = _parentId.name;
    }
    final _position = this.position;
    if (_position != null) {
      map['position'] = _position.name;
    }
    final _slug = this.slug;
    if (_slug != null) {
      map['slug'] = _slug.name;
    }
    final _updatedAt = this.updatedAt;
    if (_updatedAt != null) {
      map['updatedAt'] = _updatedAt.name;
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

String _boundaryDescribe(Object? value) {
  if (value == null) {
    return 'null';
  }
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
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

  String get typeName {
    return 'CollectionSortParameter';
  }

  List<Field<CollectionSortParameter, Object?>> get fields {
    return [
      Field<CollectionSortParameter, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as SortOrder?),
      ),
      Field<CollectionSortParameter, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as SortOrder?),
      ),
      Field<CollectionSortParameter, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as SortOrder?),
      ),
      Field<CollectionSortParameter, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as SortOrder?),
      ),
      Field<CollectionSortParameter, Object?>(
        'parentId',
        (entity) => entity.parentId,
        (entity, value) => entity.copyWith(parentId: value as SortOrder?),
      ),
      Field<CollectionSortParameter, Object?>(
        'position',
        (entity) => entity.position,
        (entity, value) => entity.copyWith(position: value as SortOrder?),
      ),
      Field<CollectionSortParameter, Object?>(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as SortOrder?),
      ),
      Field<CollectionSortParameter, Object?>(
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

  Field<CollectionSortParameter, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
