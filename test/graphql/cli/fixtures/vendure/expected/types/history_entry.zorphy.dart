// dart format width=80
part of 'history_entry.dart';

// ignore_for_file: type=lint
final class HistoryEntry
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const HistoryEntry.fromTrusted({
    required this.createdAt,
    required this.data,
    required this.id,
    required this.type,
    required this.updatedAt,
  });

  final DateTime createdAt;

  final Object data;

  final String id;

  final HistoryEntryType type;

  final DateTime updatedAt;

  static const HistoryEntryLenses lenses = HistoryEntryLenses();

  static const ZorphySingleKeyDescriptor<HistoryEntry> descriptor =
      _HistoryEntryDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String dataPointer = '/data';

  static const String idPointer = '/id';

  static const String typePointer = '/type';

  static const String updatedAtPointer = '/updatedAt';

  HistoryEntryCopyWith get copyWith => _HistoryEntryCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HistoryEntry &&
        this.createdAt == other.createdAt &&
        this.data == other.data &&
        this.id == other.id &&
        this.type == other.type &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([createdAt, data, id, type, updatedAt]);

  @override
  String toString() =>
      'HistoryEntry(createdAt: ${createdAt}, data: ${data}, id: ${id}, type: ${type}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<HistoryEntry> fromWire(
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
      return BoundaryErr<HistoryEntry>(
        targetType: 'HistoryEntry',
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
          'data',
          'id',
          'type',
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
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_data = rawMap['data'];
    final Object? _data = _boundaryAs<Object>(
      raw_data,
      dataPointer,
      violations,
    );
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_type = rawMap['type'];
    final HistoryEntryType? _type = _boundaryEnumFromWire<HistoryEntryType>(
      HistoryEntryType.values,
      raw_type,
      (v) => HistoryEntryType.fromWire(v),
      typePointer,
      violations,
      mode: mode,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<HistoryEntry>(
        targetType: 'HistoryEntry',
        violations: violations,
      );
    }
    return BoundaryOk<HistoryEntry>(
      HistoryEntry.fromTrusted(
        createdAt: _createdAt!,
        data: _data!,
        id: _id!,
        type: _type!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding HistoryEntry',
      );
    }
    final map = <String, Object?>{};
    map['createdAt'] = this.createdAt.toIso8601String();
    map['data'] = this.data;
    map['id'] = this.id;
    map['type'] = this.type.toWire();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<HistoryEntry> fromJson(
    Map<String, dynamic> json,
  ) {
    return HistoryEntry.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [HistoryEntry].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<HistoryEntry, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<HistoryEntry, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      dataPointer => ZorphyLens<HistoryEntry, Object?>(
        path: dataPointer,
        get: (root) => root.data,
        set: (root, value) => root.copyWith(data: value as Object),
      ),
      idPointer => ZorphyLens<HistoryEntry, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      typePointer => ZorphyLens<HistoryEntry, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as HistoryEntryType),
      ),
      updatedAtPointer => ZorphyLens<HistoryEntry, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class HistoryEntryCopyWith {
  HistoryEntry call({
    DateTime? createdAt,
    Object? data,
    String? id,
    HistoryEntryType? type,
    DateTime? updatedAt,
  });
}

final class _HistoryEntryCopyWith implements HistoryEntryCopyWith {
  const _HistoryEntryCopyWith(this._value);

  final HistoryEntry _value;

  @override
  HistoryEntry call({
    Object? createdAt,
    Object? data,
    Object? id,
    Object? type,
    Object? updatedAt,
  }) {
    _value;
    return HistoryEntry.fromTrusted(
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      data: data == null ? _value.data : data,
      id: id == null ? _value.id : id as String,
      type: type == null ? _value.type : type as HistoryEntryType,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class HistoryEntryPatch implements ZorphyPatch<HistoryEntry> {
  HistoryEntryPatch({
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object> data = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<HistoryEntryType> type = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : createdAt = createdAt,
       data = data,
       id = id,
       type = type,
       updatedAt = updatedAt;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object> data;

  final PatchValue<String> id;

  final PatchValue<HistoryEntryType> type;

  final PatchValue<DateTime> updatedAt;

  HistoryEntryPatch withCreatedAt(DateTime value) {
    return HistoryEntryPatch(
      createdAt: PatchValue.set(value),
      data: this.data,
      id: this.id,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  HistoryEntryPatch withData(Object value) {
    return HistoryEntryPatch(
      createdAt: this.createdAt,
      data: PatchValue.set(value),
      id: this.id,
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  HistoryEntryPatch withId(String value) {
    return HistoryEntryPatch(
      createdAt: this.createdAt,
      data: this.data,
      id: PatchValue.set(value),
      type: this.type,
      updatedAt: this.updatedAt,
    );
  }

  HistoryEntryPatch withType(HistoryEntryType value) {
    return HistoryEntryPatch(
      createdAt: this.createdAt,
      data: this.data,
      id: this.id,
      type: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  HistoryEntryPatch withUpdatedAt(DateTime value) {
    return HistoryEntryPatch(
      createdAt: this.createdAt,
      data: this.data,
      id: this.id,
      type: this.type,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return createdAt.isUnchanged &&
        data.isUnchanged &&
        id.isUnchanged &&
        type.isUnchanged &&
        updatedAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? HistoryEntry.createdAtPointer
            : '${HistoryEntry.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.data.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? HistoryEntry.dataPointer
            : '${HistoryEntry.dataPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? HistoryEntry.idPointer
            : '${HistoryEntry.idPointer}$pointer',
      );
    }
    for (final pointer in this.type.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? HistoryEntry.typePointer
            : '${HistoryEntry.typePointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? HistoryEntry.updatedAtPointer
            : '${HistoryEntry.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  HistoryEntry apply(covariant HistoryEntry target) {
    if (isEmpty) return target;
    return target.copyWith(
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      data: this.data.isUnchanged ? target.data : this.data.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      type: this.type.isUnchanged ? target.type : this.type.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  HistoryEntryPatch compose(ZorphyPatch<HistoryEntry> next) {
    if (next.isEmpty) return this;
    if (next is! HistoryEntryPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'HistoryEntryPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return HistoryEntryPatch(
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      data: next.data.isUnchanged ? this.data : next.data,
      id: next.id.isUnchanged ? this.id : next.id,
      type: next.type.isUnchanged ? this.type : next.type,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  HistoryEntryPatch invert(HistoryEntry before) {
    return HistoryEntryPatch(
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      data: this.data.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.data),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      type: this.type.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.type),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.data.isSet) wire['data'] = this.data.valueOrNull;
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.type.isSet)
      wire['type'] = this.type.valueOrNull == null
          ? null
          : EnumName(this.type.valueOrNull!).name;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'HistoryEntry',
      'patchKind': 'HistoryEntry',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static HistoryEntryPatch diff(HistoryEntry previous, HistoryEntry next) {
    if (identical(previous, next)) return HistoryEntryPatch();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_data = previous.data != next.data
        ? PatchValue<Object>.set(next.data)
        : const PatchValue<Object>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_type = previous.type != next.type
        ? PatchValue<HistoryEntryType>.set(next.type)
        : const PatchValue<HistoryEntryType>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return HistoryEntryPatch(
      createdAt: patch_createdAt,
      data: patch_data,
      id: patch_id,
      type: patch_type,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<HistoryEntryPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<DateTime>? createdAtValue;
    if (ops != null && ops.containsKey('createdAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['createdAt'],
        '$prefix/createdAt',
        violations,
      );
      createdAtValue = (() {
        final createdAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/createdAt',
          violations,
        );
        return createdAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(createdAtDecoded);
      })();
    }
    PatchValue<Object>? dataValue;
    if (ops != null && ops.containsKey('data')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['data'],
        '$prefix/data',
        violations,
      );
      dataValue = (() {
        final dataDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/data',
          violations,
        );
        return dataDecoded == null ? null : PatchValue<Object>.set(dataDecoded);
      })();
    }
    PatchValue<String>? idValue;
    if (ops != null && ops.containsKey('id')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['id'],
        '$prefix/id',
        violations,
      );
      idValue = (() {
        final idDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/id',
          violations,
        );
        return idDecoded == null ? null : PatchValue<String>.set(idDecoded);
      })();
    }
    PatchValue<HistoryEntryType>? typeValue;
    if (ops != null && ops.containsKey('type')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['type'],
        '$prefix/type',
        violations,
      );
      typeValue = (() {
        final typeDecoded = ZorphyPatchWire.enumByName<HistoryEntryType>(
          HistoryEntryType.values,
          rawValue,
          '$prefix/type',
          violations,
          mode: mode,
        );
        return typeDecoded == null
            ? null
            : PatchValue<HistoryEntryType>.set(typeDecoded);
      })();
    }
    PatchValue<DateTime>? updatedAtValue;
    if (ops != null && ops.containsKey('updatedAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['updatedAt'],
        '$prefix/updatedAt',
        violations,
      );
      updatedAtValue = (() {
        final updatedAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/updatedAt',
          violations,
        );
        return updatedAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(updatedAtDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<HistoryEntryPatch>(
        targetType: 'HistoryEntryPatch',
        violations: violations,
      );
    }
    return BoundaryOk<HistoryEntryPatch>(
      HistoryEntryPatch(
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        data: dataValue ?? const PatchValue<Object>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        type: typeValue ?? const PatchValue<HistoryEntryType>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class HistoryEntryMockData {
  HistoryEntryMockData._();

  static HistoryEntry single({int seed = 0, int depth = 0}) {
    throw UnsupportedError(
      'HistoryEntryMockData has no seedable value: data is Object, which this emitter cannot seed',
    );
  }

  static HistoryEntry? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<HistoryEntry> list({int count = 10}) {
    return List<HistoryEntry>.generate(count, (index) => single(seed: index));
  }

  static HistoryEntryPatch samplePatch() {
    var patch = HistoryEntryPatch();
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withId('id-${0}');
    patch = patch.withType(
      HistoryEntryType.values[0 % HistoryEntryType.values.length],
    );
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class HistoryEntryWireFixtures {
  HistoryEntryWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return HistoryEntryMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('data'));
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('type'));
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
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

T? _boundaryAs<T>(Object? value, String path, List<FieldViolation> violations) {
  if (value is T) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: '$T',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

DateTime? _boundaryDateTime(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      return parsed;
    }
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'DateTime (ISO-8601 String)',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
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

/// Typed lenses over [HistoryEntry] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `HistoryEntry.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class HistoryEntryLenses {
  const HistoryEntryLenses();

  ZorphyLens<HistoryEntry, DateTime> get createdAt =>
      const ZorphyLens<HistoryEntry, DateTime>(
        path: HistoryEntry.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(HistoryEntry root) => root.createdAt;

  static HistoryEntry _setCreatedAt(HistoryEntry root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<HistoryEntry, Object> get data =>
      const ZorphyLens<HistoryEntry, Object>(
        path: HistoryEntry.dataPointer,
        get: _getData,
        set: _setData,
      );

  static Object _getData(HistoryEntry root) => root.data;

  static HistoryEntry _setData(HistoryEntry root, Object value) =>
      root.copyWith(data: value);

  ZorphyLens<HistoryEntry, String> get id =>
      const ZorphyLens<HistoryEntry, String>(
        path: HistoryEntry.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(HistoryEntry root) => root.id;

  static HistoryEntry _setId(HistoryEntry root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<HistoryEntry, HistoryEntryType> get type =>
      const ZorphyLens<HistoryEntry, HistoryEntryType>(
        path: HistoryEntry.typePointer,
        get: _getType,
        set: _setType,
      );

  static HistoryEntryType _getType(HistoryEntry root) => root.type;

  static HistoryEntry _setType(HistoryEntry root, HistoryEntryType value) =>
      root.copyWith(type: value);

  ZorphyLens<HistoryEntry, DateTime> get updatedAt =>
      const ZorphyLens<HistoryEntry, DateTime>(
        path: HistoryEntry.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(HistoryEntry root) => root.updatedAt;

  static HistoryEntry _setUpdatedAt(HistoryEntry root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [HistoryEntry] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `HistoryEntryFields.all`.
abstract final class HistoryEntryFields {
  static const ZorphyField<HistoryEntry, DateTime> createdAt =
      ZorphyField<HistoryEntry, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: HistoryEntry.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<HistoryEntry, Object> data =
      ZorphyField<HistoryEntry, Object>(
        name: 'data',
        jsonKey: 'data',
        pointer: HistoryEntry.dataPointer,
        get: _getData,
        set: _setData,
      );

  static const ZorphyField<HistoryEntry, String> id =
      ZorphyField<HistoryEntry, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: HistoryEntry.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<HistoryEntry, HistoryEntryType> type =
      ZorphyField<HistoryEntry, HistoryEntryType>(
        name: 'type',
        jsonKey: 'type',
        pointer: HistoryEntry.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<HistoryEntry, DateTime> updatedAt =
      ZorphyField<HistoryEntry, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: HistoryEntry.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<HistoryEntry, Object?>> all = List.unmodifiable(
    [
      createdAt.asObject,
      data.asObject,
      id.asObject,
      type.asObject,
      updatedAt.asObject,
    ],
  );

  static DateTime _getCreatedAt(HistoryEntry root) => root.createdAt;

  static HistoryEntry _setCreatedAt(HistoryEntry root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object _getData(HistoryEntry root) => root.data;

  static HistoryEntry _setData(HistoryEntry root, Object value) =>
      root.copyWith(data: value);

  static String _getId(HistoryEntry root) => root.id;

  static HistoryEntry _setId(HistoryEntry root, String value) =>
      root.copyWith(id: value);

  static HistoryEntryType _getType(HistoryEntry root) => root.type;

  static HistoryEntry _setType(HistoryEntry root, HistoryEntryType value) =>
      root.copyWith(type: value);

  static DateTime _getUpdatedAt(HistoryEntry root) => root.updatedAt;

  static HistoryEntry _setUpdatedAt(HistoryEntry root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [HistoryEntry] (issue #251).
final class _HistoryEntryDescriptor
    implements
        ZorphySingleKeyDescriptor<HistoryEntry>,
        ZorphyPatchWireDecodable<HistoryEntry>,
        ZorphyKeyMapDigestible<HistoryEntry>,
        ZorphySingleKeyDigestible<HistoryEntry> {
  const _HistoryEntryDescriptor._();

  static final List<ZorphyDescriptorField<HistoryEntry, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<HistoryEntry, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<HistoryEntry, Object?>(
      'data',
      (entity) => entity.data,
      (entity, value) => entity.copyWith(data: value as Object),
    )),
    (ZorphyDescriptorField<HistoryEntry, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<HistoryEntry, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as HistoryEntryType),
    )),
    (ZorphyDescriptorField<HistoryEntry, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    HistoryEntry.createdAtPointer,
    HistoryEntry.dataPointer,
    HistoryEntry.idPointer,
    HistoryEntry.typePointer,
    HistoryEntry.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    HistoryEntry.createdAtPointer,
    HistoryEntry.dataPointer,
    HistoryEntry.idPointer,
    HistoryEntry.typePointer,
    HistoryEntry.updatedAtPointer,
  ];

  String get typeName {
    return 'HistoryEntry';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<HistoryEntry, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<HistoryEntry, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<HistoryEntry, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(HistoryEntry entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(HistoryEntry entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'HistoryEntry',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(HistoryEntry entity) {
    return _keySegment('id', entity.id);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'id', 'expected String');
    }
    return _keySegment('id', key);
  }

  Object? keyComponent(HistoryEntry entity, String field) {
    switch (field) {
      case 'id':
        return entity.id;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['id'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: HistoryEntry.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'HistoryEntry',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<HistoryEntry, Object?>> get fields {
    return [
      ZorphyDescriptorField<HistoryEntry, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<HistoryEntry, Object?>(
        'data',
        (entity) => entity.data,
        (entity, value) => entity.copyWith(data: value as Object),
      ),
      ZorphyDescriptorField<HistoryEntry, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<HistoryEntry, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as HistoryEntryType),
      ),
      ZorphyDescriptorField<HistoryEntry, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<HistoryEntry>> get indexes {
    return const <ZorphyIndex<HistoryEntry>>[];
  }

  ZorphyPatch<HistoryEntry> diff(HistoryEntry previous, HistoryEntry next) {
    return HistoryEntryPatch.diff(previous, next);
  }

  HistoryEntry applyPatch(
    HistoryEntry entity,
    ZorphyPatch<HistoryEntry> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(HistoryEntry entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<HistoryEntry> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return HistoryEntry.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<HistoryEntry>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return HistoryEntryPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<HistoryEntry>>>(
          (value) => BoundaryOk<ZorphyPatch<HistoryEntry>>(value),
          (error) => BoundaryErr<ZorphyPatch<HistoryEntry>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('id', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(HistoryEntry entity) {
    return entity.id;
  }

  ZorphyDescriptorField<HistoryEntry, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<HistoryEntry> a,
    ZorphyPatch<HistoryEntry> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<HistoryEntry> composePatches(
    ZorphyPatch<HistoryEntry> base,
    ZorphyPatch<HistoryEntry> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<HistoryEntry, Object?>? _descriptorByPointer(
    String pointer,
  ) {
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
