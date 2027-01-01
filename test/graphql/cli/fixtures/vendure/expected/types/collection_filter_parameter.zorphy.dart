// dart format width=80
part of 'collection_filter_parameter.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class CollectionFilterParameter
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CollectionFilterParameter.fromTrusted({
    this.createdAt,
    this.description,
    this.id,
    this.languageCode,
    this.name,
    this.parentId,
    this.position,
    this.slug,
    this.updatedAt,
  });

  final DateOperators? createdAt;

  final StringOperators? description;

  final IDOperators? id;

  final StringOperators? languageCode;

  final StringOperators? name;

  final IDOperators? parentId;

  final NumberOperators? position;

  final StringOperators? slug;

  final DateOperators? updatedAt;

  static const CollectionFilterParameterLenses lenses =
      CollectionFilterParameterLenses();

  static const ZorphyValueDescriptor<CollectionFilterParameter> descriptor =
      _CollectionFilterParameterDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String descriptionPointer = '/description';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String parentIdPointer = '/parentId';

  static const String positionPointer = '/position';

  static const String slugPointer = '/slug';

  static const String updatedAtPointer = '/updatedAt';

  CollectionFilterParameterCopyWith get copyWith =>
      _CollectionFilterParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CollectionFilterParameter &&
        this.createdAt == other.createdAt &&
        this.description == other.description &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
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
    languageCode,
    name,
    parentId,
    position,
    slug,
    updatedAt,
  ]);

  @override
  String toString() =>
      'CollectionFilterParameter(createdAt: ${createdAt}, description: ${description}, id: ${id}, languageCode: ${languageCode}, name: ${name}, parentId: ${parentId}, position: ${position}, slug: ${slug}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<CollectionFilterParameter> fromWire(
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
      return BoundaryErr<CollectionFilterParameter>(
        targetType: 'CollectionFilterParameter',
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
    final Object? raw_parentId = rawMap['parentId'];
    IDOperators? _parentId;
    if (raw_parentId != null) {
      final map_parentId = _boundaryObject(
        raw_parentId,
        parentIdPointer,
        violations,
      );
      if (map_parentId != null) {
        IDOperators.fromWire(
          map_parentId,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _parentId = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, parentIdPointer),
          ),
        );
      }
    }
    final Object? raw_position = rawMap['position'];
    NumberOperators? _position;
    if (raw_position != null) {
      final map_position = _boundaryObject(
        raw_position,
        positionPointer,
        violations,
      );
      if (map_position != null) {
        NumberOperators.fromWire(
          map_position,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _position = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, positionPointer),
          ),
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
      return BoundaryErr<CollectionFilterParameter>(
        targetType: 'CollectionFilterParameter',
        violations: violations,
      );
    }
    return BoundaryOk<CollectionFilterParameter>(
      CollectionFilterParameter.fromTrusted(
        createdAt: _createdAt,
        description: _description,
        id: _id,
        languageCode: _languageCode,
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CollectionFilterParameter',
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
    final _parentId = this.parentId;
    if (_parentId != null) {
      map['parentId'] = _parentId.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _position = this.position;
    if (_position != null) {
      map['position'] = _position.toWire(depth: depth + 1, maxDepth: maxDepth);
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

  static ZorphyBoundaryResult<CollectionFilterParameter> fromJson(
    Map<String, dynamic> json,
  ) {
    return CollectionFilterParameter.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CollectionFilterParameter].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CollectionFilterParameter, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<CollectionFilterParameter, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateOperators?),
      ),
      descriptionPointer => ZorphyLens<CollectionFilterParameter, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) =>
            root.copyWith(description: value as StringOperators?),
      ),
      idPointer => ZorphyLens<CollectionFilterParameter, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as IDOperators?),
      ),
      languageCodePointer => ZorphyLens<CollectionFilterParameter, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as StringOperators?),
      ),
      namePointer => ZorphyLens<CollectionFilterParameter, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as StringOperators?),
      ),
      parentIdPointer => ZorphyLens<CollectionFilterParameter, Object?>(
        path: parentIdPointer,
        get: (root) => root.parentId,
        set: (root, value) => root.copyWith(parentId: value as IDOperators?),
      ),
      positionPointer => ZorphyLens<CollectionFilterParameter, Object?>(
        path: positionPointer,
        get: (root) => root.position,
        set: (root, value) =>
            root.copyWith(position: value as NumberOperators?),
      ),
      slugPointer => ZorphyLens<CollectionFilterParameter, Object?>(
        path: slugPointer,
        get: (root) => root.slug,
        set: (root, value) => root.copyWith(slug: value as StringOperators?),
      ),
      updatedAtPointer => ZorphyLens<CollectionFilterParameter, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateOperators?),
      ),
      _ => null,
    };
  }
}

abstract interface class CollectionFilterParameterCopyWith {
  CollectionFilterParameter call({
    Object? createdAt = _sentinel,
    Object? description = _sentinel,
    Object? id = _sentinel,
    Object? languageCode = _sentinel,
    Object? name = _sentinel,
    Object? parentId = _sentinel,
    Object? position = _sentinel,
    Object? slug = _sentinel,
    Object? updatedAt = _sentinel,
  });
}

final class _CollectionFilterParameterCopyWith
    implements CollectionFilterParameterCopyWith {
  const _CollectionFilterParameterCopyWith(this._value);

  final CollectionFilterParameter _value;

  @override
  CollectionFilterParameter call({
    Object? createdAt = _sentinel,
    Object? description = _sentinel,
    Object? id = _sentinel,
    Object? languageCode = _sentinel,
    Object? name = _sentinel,
    Object? parentId = _sentinel,
    Object? position = _sentinel,
    Object? slug = _sentinel,
    Object? updatedAt = _sentinel,
  }) {
    _value;
    return CollectionFilterParameter.fromTrusted(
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
      parentId: _zorphyCopyWithIdentical(parentId, _sentinel)
          ? _value.parentId
          : parentId as IDOperators?,
      position: _zorphyCopyWithIdentical(position, _sentinel)
          ? _value.position
          : position as NumberOperators?,
      slug: _zorphyCopyWithIdentical(slug, _sentinel)
          ? _value.slug
          : slug as StringOperators?,
      updatedAt: _zorphyCopyWithIdentical(updatedAt, _sentinel)
          ? _value.updatedAt
          : updatedAt as DateOperators?,
    );
  }
}

class CollectionFilterParameterMockData {
  CollectionFilterParameterMockData._();

  static CollectionFilterParameter single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'CollectionFilterParameterMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CollectionFilterParameter.fromTrusted(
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
      parentId: IDOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      position: NumberOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      slug: StringOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      updatedAt: DateOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static CollectionFilterParameter? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CollectionFilterParameter> list({int count = 10}) {
    return List<CollectionFilterParameter>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CollectionFilterParameterWireFixtures {
  CollectionFilterParameterWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CollectionFilterParameterMockData.single(seed: seed).toWire();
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

/// Typed lenses over [CollectionFilterParameter] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CollectionFilterParameter.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CollectionFilterParameterLenses {
  const CollectionFilterParameterLenses();

  ZorphyLens<CollectionFilterParameter, DateOperators?> get createdAt =>
      const ZorphyLens<CollectionFilterParameter, DateOperators?>(
        path: CollectionFilterParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateOperators? _getCreatedAt(CollectionFilterParameter root) =>
      root.createdAt;

  static CollectionFilterParameter _setCreatedAt(
    CollectionFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<CollectionFilterParameter, StringOperators?> get description =>
      const ZorphyLens<CollectionFilterParameter, StringOperators?>(
        path: CollectionFilterParameter.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static StringOperators? _getDescription(CollectionFilterParameter root) =>
      root.description;

  static CollectionFilterParameter _setDescription(
    CollectionFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(description: value);

  ZorphyLens<CollectionFilterParameter, IDOperators?> get id =>
      const ZorphyLens<CollectionFilterParameter, IDOperators?>(
        path: CollectionFilterParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static IDOperators? _getId(CollectionFilterParameter root) => root.id;

  static CollectionFilterParameter _setId(
    CollectionFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(id: value);

  ZorphyLens<CollectionFilterParameter, StringOperators?> get languageCode =>
      const ZorphyLens<CollectionFilterParameter, StringOperators?>(
        path: CollectionFilterParameter.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static StringOperators? _getLanguageCode(CollectionFilterParameter root) =>
      root.languageCode;

  static CollectionFilterParameter _setLanguageCode(
    CollectionFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<CollectionFilterParameter, StringOperators?> get name =>
      const ZorphyLens<CollectionFilterParameter, StringOperators?>(
        path: CollectionFilterParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static StringOperators? _getName(CollectionFilterParameter root) => root.name;

  static CollectionFilterParameter _setName(
    CollectionFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(name: value);

  ZorphyLens<CollectionFilterParameter, IDOperators?> get parentId =>
      const ZorphyLens<CollectionFilterParameter, IDOperators?>(
        path: CollectionFilterParameter.parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static IDOperators? _getParentId(CollectionFilterParameter root) =>
      root.parentId;

  static CollectionFilterParameter _setParentId(
    CollectionFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(parentId: value);

  ZorphyLens<CollectionFilterParameter, NumberOperators?> get position =>
      const ZorphyLens<CollectionFilterParameter, NumberOperators?>(
        path: CollectionFilterParameter.positionPointer,
        get: _getPosition,
        set: _setPosition,
      );

  static NumberOperators? _getPosition(CollectionFilterParameter root) =>
      root.position;

  static CollectionFilterParameter _setPosition(
    CollectionFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(position: value);

  ZorphyLens<CollectionFilterParameter, StringOperators?> get slug =>
      const ZorphyLens<CollectionFilterParameter, StringOperators?>(
        path: CollectionFilterParameter.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static StringOperators? _getSlug(CollectionFilterParameter root) => root.slug;

  static CollectionFilterParameter _setSlug(
    CollectionFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(slug: value);

  ZorphyLens<CollectionFilterParameter, DateOperators?> get updatedAt =>
      const ZorphyLens<CollectionFilterParameter, DateOperators?>(
        path: CollectionFilterParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateOperators? _getUpdatedAt(CollectionFilterParameter root) =>
      root.updatedAt;

  static CollectionFilterParameter _setUpdatedAt(
    CollectionFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [CollectionFilterParameter] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CollectionFilterParameterFields.all`.
abstract final class CollectionFilterParameterFields {
  static const ZorphyField<CollectionFilterParameter, DateOperators?>
  createdAt = ZorphyField<CollectionFilterParameter, DateOperators?>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: CollectionFilterParameter.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<CollectionFilterParameter, StringOperators?>
  description = ZorphyField<CollectionFilterParameter, StringOperators?>(
    name: 'description',
    jsonKey: 'description',
    pointer: CollectionFilterParameter.descriptionPointer,
    get: _getDescription,
    set: _setDescription,
  );

  static const ZorphyField<CollectionFilterParameter, IDOperators?> id =
      ZorphyField<CollectionFilterParameter, IDOperators?>(
        name: 'id',
        jsonKey: 'id',
        pointer: CollectionFilterParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<CollectionFilterParameter, StringOperators?>
  languageCode = ZorphyField<CollectionFilterParameter, StringOperators?>(
    name: 'languageCode',
    jsonKey: 'languageCode',
    pointer: CollectionFilterParameter.languageCodePointer,
    get: _getLanguageCode,
    set: _setLanguageCode,
  );

  static const ZorphyField<CollectionFilterParameter, StringOperators?> name =
      ZorphyField<CollectionFilterParameter, StringOperators?>(
        name: 'name',
        jsonKey: 'name',
        pointer: CollectionFilterParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<CollectionFilterParameter, IDOperators?> parentId =
      ZorphyField<CollectionFilterParameter, IDOperators?>(
        name: 'parentId',
        jsonKey: 'parentId',
        pointer: CollectionFilterParameter.parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static const ZorphyField<CollectionFilterParameter, NumberOperators?>
  position = ZorphyField<CollectionFilterParameter, NumberOperators?>(
    name: 'position',
    jsonKey: 'position',
    pointer: CollectionFilterParameter.positionPointer,
    get: _getPosition,
    set: _setPosition,
  );

  static const ZorphyField<CollectionFilterParameter, StringOperators?> slug =
      ZorphyField<CollectionFilterParameter, StringOperators?>(
        name: 'slug',
        jsonKey: 'slug',
        pointer: CollectionFilterParameter.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static const ZorphyField<CollectionFilterParameter, DateOperators?>
  updatedAt = ZorphyField<CollectionFilterParameter, DateOperators?>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: CollectionFilterParameter.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static final List<ZorphyField<CollectionFilterParameter, Object?>> all =
      List.unmodifiable([
        createdAt.asObject,
        description.asObject,
        id.asObject,
        languageCode.asObject,
        name.asObject,
        parentId.asObject,
        position.asObject,
        slug.asObject,
        updatedAt.asObject,
      ]);

  static DateOperators? _getCreatedAt(CollectionFilterParameter root) =>
      root.createdAt;

  static CollectionFilterParameter _setCreatedAt(
    CollectionFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(createdAt: value);

  static StringOperators? _getDescription(CollectionFilterParameter root) =>
      root.description;

  static CollectionFilterParameter _setDescription(
    CollectionFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(description: value);

  static IDOperators? _getId(CollectionFilterParameter root) => root.id;

  static CollectionFilterParameter _setId(
    CollectionFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(id: value);

  static StringOperators? _getLanguageCode(CollectionFilterParameter root) =>
      root.languageCode;

  static CollectionFilterParameter _setLanguageCode(
    CollectionFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(languageCode: value);

  static StringOperators? _getName(CollectionFilterParameter root) => root.name;

  static CollectionFilterParameter _setName(
    CollectionFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(name: value);

  static IDOperators? _getParentId(CollectionFilterParameter root) =>
      root.parentId;

  static CollectionFilterParameter _setParentId(
    CollectionFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(parentId: value);

  static NumberOperators? _getPosition(CollectionFilterParameter root) =>
      root.position;

  static CollectionFilterParameter _setPosition(
    CollectionFilterParameter root,
    NumberOperators? value,
  ) => root.copyWith(position: value);

  static StringOperators? _getSlug(CollectionFilterParameter root) => root.slug;

  static CollectionFilterParameter _setSlug(
    CollectionFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(slug: value);

  static DateOperators? _getUpdatedAt(CollectionFilterParameter root) =>
      root.updatedAt;

  static CollectionFilterParameter _setUpdatedAt(
    CollectionFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [CollectionFilterParameter] (arrrrny/zorphy#1167).
final class _CollectionFilterParameterDescriptor
    implements ZorphyValueDescriptor<CollectionFilterParameter> {
  const _CollectionFilterParameterDescriptor._();

  static final List<ZorphyDescriptorField<CollectionFilterParameter, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<CollectionFilterParameter, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateOperators?),
    )),
    (ZorphyDescriptorField<CollectionFilterParameter, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) =>
          entity.copyWith(description: value as StringOperators?),
    )),
    (ZorphyDescriptorField<CollectionFilterParameter, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as IDOperators?),
    )),
    (ZorphyDescriptorField<CollectionFilterParameter, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) =>
          entity.copyWith(languageCode: value as StringOperators?),
    )),
    (ZorphyDescriptorField<CollectionFilterParameter, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as StringOperators?),
    )),
    (ZorphyDescriptorField<CollectionFilterParameter, Object?>(
      'parentId',
      (entity) => entity.parentId,
      (entity, value) => entity.copyWith(parentId: value as IDOperators?),
    )),
    (ZorphyDescriptorField<CollectionFilterParameter, Object?>(
      'position',
      (entity) => entity.position,
      (entity, value) => entity.copyWith(position: value as NumberOperators?),
    )),
    (ZorphyDescriptorField<CollectionFilterParameter, Object?>(
      'slug',
      (entity) => entity.slug,
      (entity, value) => entity.copyWith(slug: value as StringOperators?),
    )),
    (ZorphyDescriptorField<CollectionFilterParameter, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateOperators?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CollectionFilterParameter.createdAtPointer,
    CollectionFilterParameter.descriptionPointer,
    CollectionFilterParameter.idPointer,
    CollectionFilterParameter.languageCodePointer,
    CollectionFilterParameter.namePointer,
    CollectionFilterParameter.parentIdPointer,
    CollectionFilterParameter.positionPointer,
    CollectionFilterParameter.slugPointer,
    CollectionFilterParameter.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CollectionFilterParameter.createdAtPointer,
    CollectionFilterParameter.descriptionPointer,
    CollectionFilterParameter.idPointer,
    CollectionFilterParameter.languageCodePointer,
    CollectionFilterParameter.namePointer,
    CollectionFilterParameter.parentIdPointer,
    CollectionFilterParameter.positionPointer,
    CollectionFilterParameter.slugPointer,
    CollectionFilterParameter.updatedAtPointer,
  ];

  String get typeName {
    return 'CollectionFilterParameter';
  }

  List<ZorphyDescriptorField<CollectionFilterParameter, Object?>> get fields {
    return [
      ZorphyDescriptorField<CollectionFilterParameter, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateOperators?),
      ),
      ZorphyDescriptorField<CollectionFilterParameter, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) =>
            entity.copyWith(description: value as StringOperators?),
      ),
      ZorphyDescriptorField<CollectionFilterParameter, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as IDOperators?),
      ),
      ZorphyDescriptorField<CollectionFilterParameter, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) =>
            entity.copyWith(languageCode: value as StringOperators?),
      ),
      ZorphyDescriptorField<CollectionFilterParameter, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as StringOperators?),
      ),
      ZorphyDescriptorField<CollectionFilterParameter, Object?>(
        'parentId',
        (entity) => entity.parentId,
        (entity, value) => entity.copyWith(parentId: value as IDOperators?),
      ),
      ZorphyDescriptorField<CollectionFilterParameter, Object?>(
        'position',
        (entity) => entity.position,
        (entity, value) => entity.copyWith(position: value as NumberOperators?),
      ),
      ZorphyDescriptorField<CollectionFilterParameter, Object?>(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as StringOperators?),
      ),
      ZorphyDescriptorField<CollectionFilterParameter, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateOperators?),
      ),
    ];
  }

  Map<String, Object?> toWire(CollectionFilterParameter entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CollectionFilterParameter> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CollectionFilterParameter.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CollectionFilterParameter, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CollectionFilterParameter, Object?>?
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
