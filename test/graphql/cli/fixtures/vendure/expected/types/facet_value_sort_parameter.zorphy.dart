// dart format width=80
part of 'facet_value_sort_parameter.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class FacetValueSortParameter
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const FacetValueSortParameter.fromTrusted({
    this.code,
    this.createdAt,
    this.facetId,
    this.id,
    this.name,
    this.updatedAt,
  });

  final SortOrder? code;

  final SortOrder? createdAt;

  final SortOrder? facetId;

  final SortOrder? id;

  final SortOrder? name;

  final SortOrder? updatedAt;

  static const FacetValueSortParameterLenses lenses =
      FacetValueSortParameterLenses();

  static const ZorphyValueDescriptor<FacetValueSortParameter> descriptor =
      _FacetValueSortParameterDescriptor._();

  static const String codePointer = '/code';

  static const String createdAtPointer = '/createdAt';

  static const String facetIdPointer = '/facetId';

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String updatedAtPointer = '/updatedAt';

  FacetValueSortParameterCopyWith get copyWith =>
      _FacetValueSortParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FacetValueSortParameter &&
        this.code == other.code &&
        this.createdAt == other.createdAt &&
        this.facetId == other.facetId &&
        this.id == other.id &&
        this.name == other.name &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode =>
      Object.hashAll([code, createdAt, facetId, id, name, updatedAt]);

  @override
  String toString() =>
      'FacetValueSortParameter(code: ${code}, createdAt: ${createdAt}, facetId: ${facetId}, id: ${id}, name: ${name}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<FacetValueSortParameter> fromWire(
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
      return BoundaryErr<FacetValueSortParameter>(
        targetType: 'FacetValueSortParameter',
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
          'code',
          'createdAt',
          'facetId',
          'id',
          'name',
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
    final Object? raw_code = rawMap['code'];
    SortOrder? _code;
    if (raw_code != null) {
      _code = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_code,
        (v) => SortOrder.fromWire(v),
        codePointer,
        violations,
        mode: mode,
      );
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
    final Object? raw_facetId = rawMap['facetId'];
    SortOrder? _facetId;
    if (raw_facetId != null) {
      _facetId = _boundaryEnumFromWire<SortOrder>(
        SortOrder.values,
        raw_facetId,
        (v) => SortOrder.fromWire(v),
        facetIdPointer,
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
      return BoundaryErr<FacetValueSortParameter>(
        targetType: 'FacetValueSortParameter',
        violations: violations,
      );
    }
    return BoundaryOk<FacetValueSortParameter>(
      FacetValueSortParameter.fromTrusted(
        code: _code,
        createdAt: _createdAt,
        facetId: _facetId,
        id: _id,
        name: _name,
        updatedAt: _updatedAt,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding FacetValueSortParameter',
      );
    }
    final map = <String, Object?>{};
    final _code = this.code;
    if (_code != null) {
      map['code'] = _code.toWire();
    }
    final _createdAt = this.createdAt;
    if (_createdAt != null) {
      map['createdAt'] = _createdAt.toWire();
    }
    final _facetId = this.facetId;
    if (_facetId != null) {
      map['facetId'] = _facetId.toWire();
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id.toWire();
    }
    final _name = this.name;
    if (_name != null) {
      map['name'] = _name.toWire();
    }
    final _updatedAt = this.updatedAt;
    if (_updatedAt != null) {
      map['updatedAt'] = _updatedAt.toWire();
    }
    return map;
  }

  static ZorphyBoundaryResult<FacetValueSortParameter> fromJson(
    Map<String, dynamic> json,
  ) {
    return FacetValueSortParameter.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [FacetValueSortParameter].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<FacetValueSortParameter, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      codePointer => ZorphyLens<FacetValueSortParameter, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as SortOrder?),
      ),
      createdAtPointer => ZorphyLens<FacetValueSortParameter, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as SortOrder?),
      ),
      facetIdPointer => ZorphyLens<FacetValueSortParameter, Object?>(
        path: facetIdPointer,
        get: (root) => root.facetId,
        set: (root, value) => root.copyWith(facetId: value as SortOrder?),
      ),
      idPointer => ZorphyLens<FacetValueSortParameter, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as SortOrder?),
      ),
      namePointer => ZorphyLens<FacetValueSortParameter, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as SortOrder?),
      ),
      updatedAtPointer => ZorphyLens<FacetValueSortParameter, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as SortOrder?),
      ),
      _ => null,
    };
  }
}

abstract interface class FacetValueSortParameterCopyWith {
  FacetValueSortParameter call({
    Object? code = _sentinel,
    Object? createdAt = _sentinel,
    Object? facetId = _sentinel,
    Object? id = _sentinel,
    Object? name = _sentinel,
    Object? updatedAt = _sentinel,
  });
}

final class _FacetValueSortParameterCopyWith
    implements FacetValueSortParameterCopyWith {
  const _FacetValueSortParameterCopyWith(this._value);

  final FacetValueSortParameter _value;

  @override
  FacetValueSortParameter call({
    Object? code = _sentinel,
    Object? createdAt = _sentinel,
    Object? facetId = _sentinel,
    Object? id = _sentinel,
    Object? name = _sentinel,
    Object? updatedAt = _sentinel,
  }) {
    _value;
    return FacetValueSortParameter.fromTrusted(
      code: _zorphyCopyWithIdentical(code, _sentinel)
          ? _value.code
          : code as SortOrder?,
      createdAt: _zorphyCopyWithIdentical(createdAt, _sentinel)
          ? _value.createdAt
          : createdAt as SortOrder?,
      facetId: _zorphyCopyWithIdentical(facetId, _sentinel)
          ? _value.facetId
          : facetId as SortOrder?,
      id: _zorphyCopyWithIdentical(id, _sentinel)
          ? _value.id
          : id as SortOrder?,
      name: _zorphyCopyWithIdentical(name, _sentinel)
          ? _value.name
          : name as SortOrder?,
      updatedAt: _zorphyCopyWithIdentical(updatedAt, _sentinel)
          ? _value.updatedAt
          : updatedAt as SortOrder?,
    );
  }
}

class FacetValueSortParameterMockData {
  FacetValueSortParameterMockData._();

  static FacetValueSortParameter single({int seed = 0, int depth = 0}) {
    return FacetValueSortParameter.fromTrusted(
      code: SortOrder.values[seed % SortOrder.values.length],
      createdAt: SortOrder.values[seed % SortOrder.values.length],
      facetId: SortOrder.values[seed % SortOrder.values.length],
      id: SortOrder.values[seed % SortOrder.values.length],
      name: SortOrder.values[seed % SortOrder.values.length],
      updatedAt: SortOrder.values[seed % SortOrder.values.length],
    );
  }

  static FacetValueSortParameter? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<FacetValueSortParameter> list({int count = 10}) {
    return List<FacetValueSortParameter>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class FacetValueSortParameterWireFixtures {
  FacetValueSortParameterWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return FacetValueSortParameterMockData.single(seed: seed).toWire();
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

/// Typed lenses over [FacetValueSortParameter] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `FacetValueSortParameter.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class FacetValueSortParameterLenses {
  const FacetValueSortParameterLenses();

  ZorphyLens<FacetValueSortParameter, SortOrder?> get code =>
      const ZorphyLens<FacetValueSortParameter, SortOrder?>(
        path: FacetValueSortParameter.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static SortOrder? _getCode(FacetValueSortParameter root) => root.code;

  static FacetValueSortParameter _setCode(
    FacetValueSortParameter root,
    SortOrder? value,
  ) => root.copyWith(code: value);

  ZorphyLens<FacetValueSortParameter, SortOrder?> get createdAt =>
      const ZorphyLens<FacetValueSortParameter, SortOrder?>(
        path: FacetValueSortParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static SortOrder? _getCreatedAt(FacetValueSortParameter root) =>
      root.createdAt;

  static FacetValueSortParameter _setCreatedAt(
    FacetValueSortParameter root,
    SortOrder? value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<FacetValueSortParameter, SortOrder?> get facetId =>
      const ZorphyLens<FacetValueSortParameter, SortOrder?>(
        path: FacetValueSortParameter.facetIdPointer,
        get: _getFacetId,
        set: _setFacetId,
      );

  static SortOrder? _getFacetId(FacetValueSortParameter root) => root.facetId;

  static FacetValueSortParameter _setFacetId(
    FacetValueSortParameter root,
    SortOrder? value,
  ) => root.copyWith(facetId: value);

  ZorphyLens<FacetValueSortParameter, SortOrder?> get id =>
      const ZorphyLens<FacetValueSortParameter, SortOrder?>(
        path: FacetValueSortParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static SortOrder? _getId(FacetValueSortParameter root) => root.id;

  static FacetValueSortParameter _setId(
    FacetValueSortParameter root,
    SortOrder? value,
  ) => root.copyWith(id: value);

  ZorphyLens<FacetValueSortParameter, SortOrder?> get name =>
      const ZorphyLens<FacetValueSortParameter, SortOrder?>(
        path: FacetValueSortParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static SortOrder? _getName(FacetValueSortParameter root) => root.name;

  static FacetValueSortParameter _setName(
    FacetValueSortParameter root,
    SortOrder? value,
  ) => root.copyWith(name: value);

  ZorphyLens<FacetValueSortParameter, SortOrder?> get updatedAt =>
      const ZorphyLens<FacetValueSortParameter, SortOrder?>(
        path: FacetValueSortParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static SortOrder? _getUpdatedAt(FacetValueSortParameter root) =>
      root.updatedAt;

  static FacetValueSortParameter _setUpdatedAt(
    FacetValueSortParameter root,
    SortOrder? value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [FacetValueSortParameter] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `FacetValueSortParameterFields.all`.
abstract final class FacetValueSortParameterFields {
  static const ZorphyField<FacetValueSortParameter, SortOrder?> code =
      ZorphyField<FacetValueSortParameter, SortOrder?>(
        name: 'code',
        jsonKey: 'code',
        pointer: FacetValueSortParameter.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<FacetValueSortParameter, SortOrder?> createdAt =
      ZorphyField<FacetValueSortParameter, SortOrder?>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: FacetValueSortParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<FacetValueSortParameter, SortOrder?> facetId =
      ZorphyField<FacetValueSortParameter, SortOrder?>(
        name: 'facetId',
        jsonKey: 'facetId',
        pointer: FacetValueSortParameter.facetIdPointer,
        get: _getFacetId,
        set: _setFacetId,
      );

  static const ZorphyField<FacetValueSortParameter, SortOrder?> id =
      ZorphyField<FacetValueSortParameter, SortOrder?>(
        name: 'id',
        jsonKey: 'id',
        pointer: FacetValueSortParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<FacetValueSortParameter, SortOrder?> name =
      ZorphyField<FacetValueSortParameter, SortOrder?>(
        name: 'name',
        jsonKey: 'name',
        pointer: FacetValueSortParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<FacetValueSortParameter, SortOrder?> updatedAt =
      ZorphyField<FacetValueSortParameter, SortOrder?>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: FacetValueSortParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<FacetValueSortParameter, Object?>> all =
      List.unmodifiable([
        code.asObject,
        createdAt.asObject,
        facetId.asObject,
        id.asObject,
        name.asObject,
        updatedAt.asObject,
      ]);

  static SortOrder? _getCode(FacetValueSortParameter root) => root.code;

  static FacetValueSortParameter _setCode(
    FacetValueSortParameter root,
    SortOrder? value,
  ) => root.copyWith(code: value);

  static SortOrder? _getCreatedAt(FacetValueSortParameter root) =>
      root.createdAt;

  static FacetValueSortParameter _setCreatedAt(
    FacetValueSortParameter root,
    SortOrder? value,
  ) => root.copyWith(createdAt: value);

  static SortOrder? _getFacetId(FacetValueSortParameter root) => root.facetId;

  static FacetValueSortParameter _setFacetId(
    FacetValueSortParameter root,
    SortOrder? value,
  ) => root.copyWith(facetId: value);

  static SortOrder? _getId(FacetValueSortParameter root) => root.id;

  static FacetValueSortParameter _setId(
    FacetValueSortParameter root,
    SortOrder? value,
  ) => root.copyWith(id: value);

  static SortOrder? _getName(FacetValueSortParameter root) => root.name;

  static FacetValueSortParameter _setName(
    FacetValueSortParameter root,
    SortOrder? value,
  ) => root.copyWith(name: value);

  static SortOrder? _getUpdatedAt(FacetValueSortParameter root) =>
      root.updatedAt;

  static FacetValueSortParameter _setUpdatedAt(
    FacetValueSortParameter root,
    SortOrder? value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [FacetValueSortParameter] (arrrrny/zorphy#1167).
final class _FacetValueSortParameterDescriptor
    implements ZorphyValueDescriptor<FacetValueSortParameter> {
  const _FacetValueSortParameterDescriptor._();

  static final List<ZorphyDescriptorField<FacetValueSortParameter, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<FacetValueSortParameter, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as SortOrder?),
    )),
    (ZorphyDescriptorField<FacetValueSortParameter, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as SortOrder?),
    )),
    (ZorphyDescriptorField<FacetValueSortParameter, Object?>(
      'facetId',
      (entity) => entity.facetId,
      (entity, value) => entity.copyWith(facetId: value as SortOrder?),
    )),
    (ZorphyDescriptorField<FacetValueSortParameter, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as SortOrder?),
    )),
    (ZorphyDescriptorField<FacetValueSortParameter, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as SortOrder?),
    )),
    (ZorphyDescriptorField<FacetValueSortParameter, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as SortOrder?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    FacetValueSortParameter.codePointer,
    FacetValueSortParameter.createdAtPointer,
    FacetValueSortParameter.facetIdPointer,
    FacetValueSortParameter.idPointer,
    FacetValueSortParameter.namePointer,
    FacetValueSortParameter.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    FacetValueSortParameter.codePointer,
    FacetValueSortParameter.createdAtPointer,
    FacetValueSortParameter.facetIdPointer,
    FacetValueSortParameter.idPointer,
    FacetValueSortParameter.namePointer,
    FacetValueSortParameter.updatedAtPointer,
  ];

  String get typeName {
    return 'FacetValueSortParameter';
  }

  List<ZorphyDescriptorField<FacetValueSortParameter, Object?>> get fields {
    return [
      ZorphyDescriptorField<FacetValueSortParameter, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as SortOrder?),
      ),
      ZorphyDescriptorField<FacetValueSortParameter, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as SortOrder?),
      ),
      ZorphyDescriptorField<FacetValueSortParameter, Object?>(
        'facetId',
        (entity) => entity.facetId,
        (entity, value) => entity.copyWith(facetId: value as SortOrder?),
      ),
      ZorphyDescriptorField<FacetValueSortParameter, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as SortOrder?),
      ),
      ZorphyDescriptorField<FacetValueSortParameter, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as SortOrder?),
      ),
      ZorphyDescriptorField<FacetValueSortParameter, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as SortOrder?),
      ),
    ];
  }

  Map<String, Object?> toWire(FacetValueSortParameter entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<FacetValueSortParameter> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return FacetValueSortParameter.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<FacetValueSortParameter, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<FacetValueSortParameter, Object?>?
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
