// dart format width=80
part of 'history_entry_sort_parameter.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class HistoryEntrySortParameter
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const HistoryEntrySortParameter.fromTrusted({
    this.createdAt,
    this.id,
    this.updatedAt,
  });

  final SortOrder? createdAt;

  final SortOrder? id;

  final SortOrder? updatedAt;

  static const HistoryEntrySortParameterLenses lenses =
      HistoryEntrySortParameterLenses();

  static const ZorphyValueDescriptor<HistoryEntrySortParameter> descriptor =
      _HistoryEntrySortParameterDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String idPointer = '/id';

  static const String updatedAtPointer = '/updatedAt';

  HistoryEntrySortParameterCopyWith get copyWith =>
      _HistoryEntrySortParameterCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HistoryEntrySortParameter &&
        this.createdAt == other.createdAt &&
        this.id == other.id &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([createdAt, id, updatedAt]);

  @override
  String toString() =>
      'HistoryEntrySortParameter(createdAt: ${createdAt}, id: ${id}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<HistoryEntrySortParameter> fromWire(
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
      return BoundaryErr<HistoryEntrySortParameter>(
        targetType: 'HistoryEntrySortParameter',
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
        if (!<String>{'createdAt', 'id', 'updatedAt'}.contains(key)) {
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
      return BoundaryErr<HistoryEntrySortParameter>(
        targetType: 'HistoryEntrySortParameter',
        violations: violations,
      );
    }
    return BoundaryOk<HistoryEntrySortParameter>(
      HistoryEntrySortParameter.fromTrusted(
        createdAt: _createdAt,
        id: _id,
        updatedAt: _updatedAt,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding HistoryEntrySortParameter',
      );
    }
    final map = <String, Object?>{};
    final _createdAt = this.createdAt;
    if (_createdAt != null) {
      map['createdAt'] = _createdAt.toWire();
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id.toWire();
    }
    final _updatedAt = this.updatedAt;
    if (_updatedAt != null) {
      map['updatedAt'] = _updatedAt.toWire();
    }
    return map;
  }

  static ZorphyBoundaryResult<HistoryEntrySortParameter> fromJson(
    Map<String, dynamic> json,
  ) {
    return HistoryEntrySortParameter.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [HistoryEntrySortParameter].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<HistoryEntrySortParameter, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<HistoryEntrySortParameter, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as SortOrder?),
      ),
      idPointer => ZorphyLens<HistoryEntrySortParameter, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as SortOrder?),
      ),
      updatedAtPointer => ZorphyLens<HistoryEntrySortParameter, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as SortOrder?),
      ),
      _ => null,
    };
  }
}

abstract interface class HistoryEntrySortParameterCopyWith {
  HistoryEntrySortParameter call({
    Object? createdAt = _sentinel,
    Object? id = _sentinel,
    Object? updatedAt = _sentinel,
  });
}

final class _HistoryEntrySortParameterCopyWith
    implements HistoryEntrySortParameterCopyWith {
  const _HistoryEntrySortParameterCopyWith(this._value);

  final HistoryEntrySortParameter _value;

  @override
  HistoryEntrySortParameter call({
    Object? createdAt = _sentinel,
    Object? id = _sentinel,
    Object? updatedAt = _sentinel,
  }) {
    _value;
    return HistoryEntrySortParameter.fromTrusted(
      createdAt: _zorphyCopyWithIdentical(createdAt, _sentinel)
          ? _value.createdAt
          : createdAt as SortOrder?,
      id: _zorphyCopyWithIdentical(id, _sentinel)
          ? _value.id
          : id as SortOrder?,
      updatedAt: _zorphyCopyWithIdentical(updatedAt, _sentinel)
          ? _value.updatedAt
          : updatedAt as SortOrder?,
    );
  }
}

class HistoryEntrySortParameterMockData {
  HistoryEntrySortParameterMockData._();

  static HistoryEntrySortParameter single({int seed = 0, int depth = 0}) {
    return HistoryEntrySortParameter.fromTrusted(
      createdAt: SortOrder.values[seed % SortOrder.values.length],
      id: SortOrder.values[seed % SortOrder.values.length],
      updatedAt: SortOrder.values[seed % SortOrder.values.length],
    );
  }

  static HistoryEntrySortParameter? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<HistoryEntrySortParameter> list({int count = 10}) {
    return List<HistoryEntrySortParameter>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class HistoryEntrySortParameterWireFixtures {
  HistoryEntrySortParameterWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return HistoryEntrySortParameterMockData.single(seed: seed).toWire();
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

/// Typed lenses over [HistoryEntrySortParameter] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `HistoryEntrySortParameter.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class HistoryEntrySortParameterLenses {
  const HistoryEntrySortParameterLenses();

  ZorphyLens<HistoryEntrySortParameter, SortOrder?> get createdAt =>
      const ZorphyLens<HistoryEntrySortParameter, SortOrder?>(
        path: HistoryEntrySortParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static SortOrder? _getCreatedAt(HistoryEntrySortParameter root) =>
      root.createdAt;

  static HistoryEntrySortParameter _setCreatedAt(
    HistoryEntrySortParameter root,
    SortOrder? value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<HistoryEntrySortParameter, SortOrder?> get id =>
      const ZorphyLens<HistoryEntrySortParameter, SortOrder?>(
        path: HistoryEntrySortParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static SortOrder? _getId(HistoryEntrySortParameter root) => root.id;

  static HistoryEntrySortParameter _setId(
    HistoryEntrySortParameter root,
    SortOrder? value,
  ) => root.copyWith(id: value);

  ZorphyLens<HistoryEntrySortParameter, SortOrder?> get updatedAt =>
      const ZorphyLens<HistoryEntrySortParameter, SortOrder?>(
        path: HistoryEntrySortParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static SortOrder? _getUpdatedAt(HistoryEntrySortParameter root) =>
      root.updatedAt;

  static HistoryEntrySortParameter _setUpdatedAt(
    HistoryEntrySortParameter root,
    SortOrder? value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [HistoryEntrySortParameter] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `HistoryEntrySortParameterFields.all`.
abstract final class HistoryEntrySortParameterFields {
  static const ZorphyField<HistoryEntrySortParameter, SortOrder?> createdAt =
      ZorphyField<HistoryEntrySortParameter, SortOrder?>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: HistoryEntrySortParameter.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<HistoryEntrySortParameter, SortOrder?> id =
      ZorphyField<HistoryEntrySortParameter, SortOrder?>(
        name: 'id',
        jsonKey: 'id',
        pointer: HistoryEntrySortParameter.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<HistoryEntrySortParameter, SortOrder?> updatedAt =
      ZorphyField<HistoryEntrySortParameter, SortOrder?>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: HistoryEntrySortParameter.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<HistoryEntrySortParameter, Object?>> all =
      List.unmodifiable([createdAt.asObject, id.asObject, updatedAt.asObject]);

  static SortOrder? _getCreatedAt(HistoryEntrySortParameter root) =>
      root.createdAt;

  static HistoryEntrySortParameter _setCreatedAt(
    HistoryEntrySortParameter root,
    SortOrder? value,
  ) => root.copyWith(createdAt: value);

  static SortOrder? _getId(HistoryEntrySortParameter root) => root.id;

  static HistoryEntrySortParameter _setId(
    HistoryEntrySortParameter root,
    SortOrder? value,
  ) => root.copyWith(id: value);

  static SortOrder? _getUpdatedAt(HistoryEntrySortParameter root) =>
      root.updatedAt;

  static HistoryEntrySortParameter _setUpdatedAt(
    HistoryEntrySortParameter root,
    SortOrder? value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [HistoryEntrySortParameter] (arrrrny/zorphy#1167).
final class _HistoryEntrySortParameterDescriptor
    implements ZorphyValueDescriptor<HistoryEntrySortParameter> {
  const _HistoryEntrySortParameterDescriptor._();

  static final List<ZorphyDescriptorField<HistoryEntrySortParameter, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<HistoryEntrySortParameter, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as SortOrder?),
    )),
    (ZorphyDescriptorField<HistoryEntrySortParameter, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as SortOrder?),
    )),
    (ZorphyDescriptorField<HistoryEntrySortParameter, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as SortOrder?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    HistoryEntrySortParameter.createdAtPointer,
    HistoryEntrySortParameter.idPointer,
    HistoryEntrySortParameter.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    HistoryEntrySortParameter.createdAtPointer,
    HistoryEntrySortParameter.idPointer,
    HistoryEntrySortParameter.updatedAtPointer,
  ];

  String get typeName {
    return 'HistoryEntrySortParameter';
  }

  List<ZorphyDescriptorField<HistoryEntrySortParameter, Object?>> get fields {
    return [
      ZorphyDescriptorField<HistoryEntrySortParameter, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as SortOrder?),
      ),
      ZorphyDescriptorField<HistoryEntrySortParameter, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as SortOrder?),
      ),
      ZorphyDescriptorField<HistoryEntrySortParameter, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as SortOrder?),
      ),
    ];
  }

  Map<String, Object?> toWire(HistoryEntrySortParameter entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<HistoryEntrySortParameter> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return HistoryEntrySortParameter.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<HistoryEntrySortParameter, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<HistoryEntrySortParameter, Object?>?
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
