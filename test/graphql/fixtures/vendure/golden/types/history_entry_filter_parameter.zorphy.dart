// dart format width=80
part of 'history_entry_filter_parameter.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class HistoryEntryFilterParameter
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const HistoryEntryFilterParameter.fromTrusted({
    this.createdAt,
    this.id,
    this.type,
    this.updatedAt,
  });

  final DateOperators? createdAt;

  final IDOperators? id;

  final StringOperators? type;

  final DateOperators? updatedAt;

  static const HistoryEntryFilterParameterLenses lenses =
      HistoryEntryFilterParameterLenses();

  static const ZorphyValueDescriptor<HistoryEntryFilterParameter> descriptor =
      _HistoryEntryFilterParameterDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String idPointer = '/id';

  static const String typePointer = '/type';

  static const String updatedAtPointer = '/updatedAt';

  HistoryEntryFilterParameterCopyWith get copyWith =>
      _HistoryEntryFilterParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HistoryEntryFilterParameter &&
        this.createdAt == other.createdAt &&
        this.id == other.id &&
        this.type == other.type &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([createdAt, id, type, updatedAt]);

  @override
  String toString() =>
      'HistoryEntryFilterParameter(createdAt: ${createdAt}, id: ${id}, type: ${type}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<HistoryEntryFilterParameter> fromWire(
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
      return BoundaryErr<HistoryEntryFilterParameter>(
        targetType: 'HistoryEntryFilterParameter',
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
        if (!<String>{'createdAt', 'id', 'type', 'updatedAt'}.contains(key)) {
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
    final Object? raw_type = rawMap['type'];
    StringOperators? _type;
    if (raw_type != null) {
      final map_type = _boundaryObject(raw_type, typePointer, violations);
      if (map_type != null) {
        StringOperators.fromWire(
          map_type,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _type = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, typePointer)),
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
      return BoundaryErr<HistoryEntryFilterParameter>(
        targetType: 'HistoryEntryFilterParameter',
        violations: violations,
      );
    }
    return BoundaryOk<HistoryEntryFilterParameter>(
      HistoryEntryFilterParameter.fromTrusted(
        createdAt: _createdAt,
        id: _id,
        type: _type,
        updatedAt: _updatedAt,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding HistoryEntryFilterParameter',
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
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _type = this.type;
    if (_type != null) {
      map['type'] = _type.toWire(depth: depth + 1, maxDepth: maxDepth);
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

  static ZorphyBoundaryResult<HistoryEntryFilterParameter> fromJson(
    Map<String, dynamic> json,
  ) {
    return HistoryEntryFilterParameter.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [HistoryEntryFilterParameter].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<HistoryEntryFilterParameter, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<HistoryEntryFilterParameter, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateOperators?),
      ),
      idPointer => ZorphyLens<HistoryEntryFilterParameter, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as IDOperators?),
      ),
      typePointer => ZorphyLens<HistoryEntryFilterParameter, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as StringOperators?),
      ),
      updatedAtPointer => ZorphyLens<HistoryEntryFilterParameter, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateOperators?),
      ),
      _ => null,
    };
  }
}

abstract interface class HistoryEntryFilterParameterCopyWith {
  HistoryEntryFilterParameter call({
    Object? createdAt = _sentinel,
    Object? id = _sentinel,
    Object? type = _sentinel,
    Object? updatedAt = _sentinel,
  });
}

final class _HistoryEntryFilterParameterCopyWith
    implements HistoryEntryFilterParameterCopyWith {
  const _HistoryEntryFilterParameterCopyWith(this._value);

  final HistoryEntryFilterParameter _value;

  @override
  HistoryEntryFilterParameter call({
    Object? createdAt = _sentinel,
    Object? id = _sentinel,
    Object? type = _sentinel,
    Object? updatedAt = _sentinel,
  }) {
    _value;
    return HistoryEntryFilterParameter.fromTrusted(
      createdAt: _zorphyCopyWithIdentical(createdAt, _sentinel)
          ? _value.createdAt
          : createdAt as DateOperators?,
      id: _zorphyCopyWithIdentical(id, _sentinel)
          ? _value.id
          : id as IDOperators?,
      type: _zorphyCopyWithIdentical(type, _sentinel)
          ? _value.type
          : type as StringOperators?,
      updatedAt: _zorphyCopyWithIdentical(updatedAt, _sentinel)
          ? _value.updatedAt
          : updatedAt as DateOperators?,
    );
  }
}

class HistoryEntryFilterParameterMockData {
  HistoryEntryFilterParameterMockData._();

  static HistoryEntryFilterParameter single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'HistoryEntryFilterParameterMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return HistoryEntryFilterParameter.fromTrusted(
      createdAt: DateOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      id: IDOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      type: StringOperatorsMockData.maybeSingle(seed: seed, depth: depth + 1),
      updatedAt: DateOperatorsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static HistoryEntryFilterParameter? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<HistoryEntryFilterParameter> list({int count = 10}) {
    return List<HistoryEntryFilterParameter>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class HistoryEntryFilterParameterWireFixtures {
  HistoryEntryFilterParameterWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return HistoryEntryFilterParameterMockData.single(seed: seed).toWire();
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

/// Typed lenses over [HistoryEntryFilterParameter] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `HistoryEntryFilterParameter.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class HistoryEntryFilterParameterLenses {
  const HistoryEntryFilterParameterLenses();

  ZorphyLens<HistoryEntryFilterParameter, DateOperators?> get createdAt =>
      const ZorphyLens<HistoryEntryFilterParameter, DateOperators?>(
        path: HistoryEntryFilterParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateOperators? _getCreatedAt(HistoryEntryFilterParameter root) =>
      root.createdAt;

  static HistoryEntryFilterParameter _setCreatedAt(
    HistoryEntryFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<HistoryEntryFilterParameter, IDOperators?> get id =>
      const ZorphyLens<HistoryEntryFilterParameter, IDOperators?>(
        path: HistoryEntryFilterParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static IDOperators? _getId(HistoryEntryFilterParameter root) => root.id;

  static HistoryEntryFilterParameter _setId(
    HistoryEntryFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(id: value);

  ZorphyLens<HistoryEntryFilterParameter, StringOperators?> get type =>
      const ZorphyLens<HistoryEntryFilterParameter, StringOperators?>(
        path: HistoryEntryFilterParameter.typePointer,
        get: _getType,
        set: _setType,
      );

  static StringOperators? _getType(HistoryEntryFilterParameter root) =>
      root.type;

  static HistoryEntryFilterParameter _setType(
    HistoryEntryFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(type: value);

  ZorphyLens<HistoryEntryFilterParameter, DateOperators?> get updatedAt =>
      const ZorphyLens<HistoryEntryFilterParameter, DateOperators?>(
        path: HistoryEntryFilterParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateOperators? _getUpdatedAt(HistoryEntryFilterParameter root) =>
      root.updatedAt;

  static HistoryEntryFilterParameter _setUpdatedAt(
    HistoryEntryFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [HistoryEntryFilterParameter] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `HistoryEntryFilterParameterFields.all`.
abstract final class HistoryEntryFilterParameterFields {
  static const ZorphyField<HistoryEntryFilterParameter, DateOperators?>
  createdAt = ZorphyField<HistoryEntryFilterParameter, DateOperators?>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: HistoryEntryFilterParameter.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<HistoryEntryFilterParameter, IDOperators?> id =
      ZorphyField<HistoryEntryFilterParameter, IDOperators?>(
        name: 'id',
        jsonKey: 'id',
        pointer: HistoryEntryFilterParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<HistoryEntryFilterParameter, StringOperators?> type =
      ZorphyField<HistoryEntryFilterParameter, StringOperators?>(
        name: 'type',
        jsonKey: 'type',
        pointer: HistoryEntryFilterParameter.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<HistoryEntryFilterParameter, DateOperators?>
  updatedAt = ZorphyField<HistoryEntryFilterParameter, DateOperators?>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: HistoryEntryFilterParameter.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static final List<ZorphyField<HistoryEntryFilterParameter, Object?>> all =
      List.unmodifiable([
        createdAt.asObject,
        id.asObject,
        type.asObject,
        updatedAt.asObject,
      ]);

  static DateOperators? _getCreatedAt(HistoryEntryFilterParameter root) =>
      root.createdAt;

  static HistoryEntryFilterParameter _setCreatedAt(
    HistoryEntryFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(createdAt: value);

  static IDOperators? _getId(HistoryEntryFilterParameter root) => root.id;

  static HistoryEntryFilterParameter _setId(
    HistoryEntryFilterParameter root,
    IDOperators? value,
  ) => root.copyWith(id: value);

  static StringOperators? _getType(HistoryEntryFilterParameter root) =>
      root.type;

  static HistoryEntryFilterParameter _setType(
    HistoryEntryFilterParameter root,
    StringOperators? value,
  ) => root.copyWith(type: value);

  static DateOperators? _getUpdatedAt(HistoryEntryFilterParameter root) =>
      root.updatedAt;

  static HistoryEntryFilterParameter _setUpdatedAt(
    HistoryEntryFilterParameter root,
    DateOperators? value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [HistoryEntryFilterParameter] (arrrrny/zorphy#1167).
final class _HistoryEntryFilterParameterDescriptor
    implements ZorphyValueDescriptor<HistoryEntryFilterParameter> {
  const _HistoryEntryFilterParameterDescriptor._();

  static final List<ZorphyDescriptorField<HistoryEntryFilterParameter, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<HistoryEntryFilterParameter, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateOperators?),
    )),
    (ZorphyDescriptorField<HistoryEntryFilterParameter, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as IDOperators?),
    )),
    (ZorphyDescriptorField<HistoryEntryFilterParameter, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as StringOperators?),
    )),
    (ZorphyDescriptorField<HistoryEntryFilterParameter, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateOperators?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    HistoryEntryFilterParameter.createdAtPointer,
    HistoryEntryFilterParameter.idPointer,
    HistoryEntryFilterParameter.typePointer,
    HistoryEntryFilterParameter.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    HistoryEntryFilterParameter.createdAtPointer,
    HistoryEntryFilterParameter.idPointer,
    HistoryEntryFilterParameter.typePointer,
    HistoryEntryFilterParameter.updatedAtPointer,
  ];

  String get typeName {
    return 'HistoryEntryFilterParameter';
  }

  List<ZorphyDescriptorField<HistoryEntryFilterParameter, Object?>> get fields {
    return [
      ZorphyDescriptorField<HistoryEntryFilterParameter, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateOperators?),
      ),
      ZorphyDescriptorField<HistoryEntryFilterParameter, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as IDOperators?),
      ),
      ZorphyDescriptorField<HistoryEntryFilterParameter, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as StringOperators?),
      ),
      ZorphyDescriptorField<HistoryEntryFilterParameter, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateOperators?),
      ),
    ];
  }

  Map<String, Object?> toWire(HistoryEntryFilterParameter entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<HistoryEntryFilterParameter> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return HistoryEntryFilterParameter.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<HistoryEntryFilterParameter, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<HistoryEntryFilterParameter, Object?>?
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
