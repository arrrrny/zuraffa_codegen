// dart format width=80
part of 'facet_sort_parameter.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class FacetSortParameter
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const FacetSortParameter.fromTrusted({
    this.code,
    this.createdAt,
    this.id,
    this.name,
    this.updatedAt,
  });

  final SortOrder? code;

  final SortOrder? createdAt;

  final SortOrder? id;

  final SortOrder? name;

  final SortOrder? updatedAt;

  static const FacetSortParameterLenses lenses = FacetSortParameterLenses();

  static const ZorphyValueDescriptor<FacetSortParameter> descriptor =
      _FacetSortParameterDescriptor._();

  static const String codePointer = '/code';

  static const String createdAtPointer = '/createdAt';

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String updatedAtPointer = '/updatedAt';

  FacetSortParameterCopyWith get copyWith => _FacetSortParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FacetSortParameter &&
        this.code == other.code &&
        this.createdAt == other.createdAt &&
        this.id == other.id &&
        this.name == other.name &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([code, createdAt, id, name, updatedAt]);

  @override
  String toString() =>
      'FacetSortParameter(code: ${code}, createdAt: ${createdAt}, id: ${id}, name: ${name}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<FacetSortParameter> fromWire(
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
      return BoundaryErr<FacetSortParameter>(
        targetType: 'FacetSortParameter',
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
      return BoundaryErr<FacetSortParameter>(
        targetType: 'FacetSortParameter',
        violations: violations,
      );
    }
    return BoundaryOk<FacetSortParameter>(
      FacetSortParameter.fromTrusted(
        code: _code,
        createdAt: _createdAt,
        id: _id,
        name: _name,
        updatedAt: _updatedAt,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding FacetSortParameter',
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

  static ZorphyBoundaryResult<FacetSortParameter> fromJson(
    Map<String, dynamic> json,
  ) {
    return FacetSortParameter.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [FacetSortParameter].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<FacetSortParameter, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      codePointer => ZorphyLens<FacetSortParameter, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as SortOrder?),
      ),
      createdAtPointer => ZorphyLens<FacetSortParameter, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as SortOrder?),
      ),
      idPointer => ZorphyLens<FacetSortParameter, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as SortOrder?),
      ),
      namePointer => ZorphyLens<FacetSortParameter, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as SortOrder?),
      ),
      updatedAtPointer => ZorphyLens<FacetSortParameter, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as SortOrder?),
      ),
      _ => null,
    };
  }
}

abstract interface class FacetSortParameterCopyWith {
  FacetSortParameter call({
    Object? code = _sentinel,
    Object? createdAt = _sentinel,
    Object? id = _sentinel,
    Object? name = _sentinel,
    Object? updatedAt = _sentinel,
  });
}

final class _FacetSortParameterCopyWith implements FacetSortParameterCopyWith {
  const _FacetSortParameterCopyWith(this._value);

  final FacetSortParameter _value;

  @override
  FacetSortParameter call({
    Object? code = _sentinel,
    Object? createdAt = _sentinel,
    Object? id = _sentinel,
    Object? name = _sentinel,
    Object? updatedAt = _sentinel,
  }) {
    _value;
    return FacetSortParameter.fromTrusted(
      code: _zorphyCopyWithIdentical(code, _sentinel)
          ? _value.code
          : code as SortOrder?,
      createdAt: _zorphyCopyWithIdentical(createdAt, _sentinel)
          ? _value.createdAt
          : createdAt as SortOrder?,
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

class FacetSortParameterMockData {
  FacetSortParameterMockData._();

  static FacetSortParameter single({int seed = 0, int depth = 0}) {
    return FacetSortParameter.fromTrusted(
      code: SortOrder.values[seed % SortOrder.values.length],
      createdAt: SortOrder.values[seed % SortOrder.values.length],
      id: SortOrder.values[seed % SortOrder.values.length],
      name: SortOrder.values[seed % SortOrder.values.length],
      updatedAt: SortOrder.values[seed % SortOrder.values.length],
    );
  }

  static FacetSortParameter? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<FacetSortParameter> list({int count = 10}) {
    return List<FacetSortParameter>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class FacetSortParameterWireFixtures {
  FacetSortParameterWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return FacetSortParameterMockData.single(seed: seed).toWire();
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

/// Typed lenses over [FacetSortParameter] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `FacetSortParameter.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class FacetSortParameterLenses {
  const FacetSortParameterLenses();

  ZorphyLens<FacetSortParameter, SortOrder?> get code =>
      const ZorphyLens<FacetSortParameter, SortOrder?>(
        path: FacetSortParameter.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static SortOrder? _getCode(FacetSortParameter root) => root.code;

  static FacetSortParameter _setCode(
    FacetSortParameter root,
    SortOrder? value,
  ) => root.copyWith(code: value);

  ZorphyLens<FacetSortParameter, SortOrder?> get createdAt =>
      const ZorphyLens<FacetSortParameter, SortOrder?>(
        path: FacetSortParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static SortOrder? _getCreatedAt(FacetSortParameter root) => root.createdAt;

  static FacetSortParameter _setCreatedAt(
    FacetSortParameter root,
    SortOrder? value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<FacetSortParameter, SortOrder?> get id =>
      const ZorphyLens<FacetSortParameter, SortOrder?>(
        path: FacetSortParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static SortOrder? _getId(FacetSortParameter root) => root.id;

  static FacetSortParameter _setId(FacetSortParameter root, SortOrder? value) =>
      root.copyWith(id: value);

  ZorphyLens<FacetSortParameter, SortOrder?> get name =>
      const ZorphyLens<FacetSortParameter, SortOrder?>(
        path: FacetSortParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static SortOrder? _getName(FacetSortParameter root) => root.name;

  static FacetSortParameter _setName(
    FacetSortParameter root,
    SortOrder? value,
  ) => root.copyWith(name: value);

  ZorphyLens<FacetSortParameter, SortOrder?> get updatedAt =>
      const ZorphyLens<FacetSortParameter, SortOrder?>(
        path: FacetSortParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static SortOrder? _getUpdatedAt(FacetSortParameter root) => root.updatedAt;

  static FacetSortParameter _setUpdatedAt(
    FacetSortParameter root,
    SortOrder? value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [FacetSortParameter] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `FacetSortParameterFields.all`.
abstract final class FacetSortParameterFields {
  static const ZorphyField<FacetSortParameter, SortOrder?> code =
      ZorphyField<FacetSortParameter, SortOrder?>(
        name: 'code',
        jsonKey: 'code',
        pointer: FacetSortParameter.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<FacetSortParameter, SortOrder?> createdAt =
      ZorphyField<FacetSortParameter, SortOrder?>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: FacetSortParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<FacetSortParameter, SortOrder?> id =
      ZorphyField<FacetSortParameter, SortOrder?>(
        name: 'id',
        jsonKey: 'id',
        pointer: FacetSortParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<FacetSortParameter, SortOrder?> name =
      ZorphyField<FacetSortParameter, SortOrder?>(
        name: 'name',
        jsonKey: 'name',
        pointer: FacetSortParameter.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<FacetSortParameter, SortOrder?> updatedAt =
      ZorphyField<FacetSortParameter, SortOrder?>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: FacetSortParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<FacetSortParameter, Object?>> all =
      List.unmodifiable([
        code.asObject,
        createdAt.asObject,
        id.asObject,
        name.asObject,
        updatedAt.asObject,
      ]);

  static SortOrder? _getCode(FacetSortParameter root) => root.code;

  static FacetSortParameter _setCode(
    FacetSortParameter root,
    SortOrder? value,
  ) => root.copyWith(code: value);

  static SortOrder? _getCreatedAt(FacetSortParameter root) => root.createdAt;

  static FacetSortParameter _setCreatedAt(
    FacetSortParameter root,
    SortOrder? value,
  ) => root.copyWith(createdAt: value);

  static SortOrder? _getId(FacetSortParameter root) => root.id;

  static FacetSortParameter _setId(FacetSortParameter root, SortOrder? value) =>
      root.copyWith(id: value);

  static SortOrder? _getName(FacetSortParameter root) => root.name;

  static FacetSortParameter _setName(
    FacetSortParameter root,
    SortOrder? value,
  ) => root.copyWith(name: value);

  static SortOrder? _getUpdatedAt(FacetSortParameter root) => root.updatedAt;

  static FacetSortParameter _setUpdatedAt(
    FacetSortParameter root,
    SortOrder? value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [FacetSortParameter] (arrrrny/zorphy#1167).
final class _FacetSortParameterDescriptor
    implements ZorphyValueDescriptor<FacetSortParameter> {
  const _FacetSortParameterDescriptor._();

  static final List<ZorphyDescriptorField<FacetSortParameter, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<FacetSortParameter, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as SortOrder?),
    )),
    (ZorphyDescriptorField<FacetSortParameter, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as SortOrder?),
    )),
    (ZorphyDescriptorField<FacetSortParameter, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as SortOrder?),
    )),
    (ZorphyDescriptorField<FacetSortParameter, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as SortOrder?),
    )),
    (ZorphyDescriptorField<FacetSortParameter, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as SortOrder?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    FacetSortParameter.codePointer,
    FacetSortParameter.createdAtPointer,
    FacetSortParameter.idPointer,
    FacetSortParameter.namePointer,
    FacetSortParameter.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    FacetSortParameter.codePointer,
    FacetSortParameter.createdAtPointer,
    FacetSortParameter.idPointer,
    FacetSortParameter.namePointer,
    FacetSortParameter.updatedAtPointer,
  ];

  String get typeName {
    return 'FacetSortParameter';
  }

  List<ZorphyDescriptorField<FacetSortParameter, Object?>> get fields {
    return [
      ZorphyDescriptorField<FacetSortParameter, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as SortOrder?),
      ),
      ZorphyDescriptorField<FacetSortParameter, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as SortOrder?),
      ),
      ZorphyDescriptorField<FacetSortParameter, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as SortOrder?),
      ),
      ZorphyDescriptorField<FacetSortParameter, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as SortOrder?),
      ),
      ZorphyDescriptorField<FacetSortParameter, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as SortOrder?),
      ),
    ];
  }

  Map<String, Object?> toWire(FacetSortParameter entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<FacetSortParameter> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return FacetSortParameter.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<FacetSortParameter, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<FacetSortParameter, Object?>?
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
