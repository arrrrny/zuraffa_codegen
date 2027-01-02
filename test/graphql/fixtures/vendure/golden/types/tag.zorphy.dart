// dart format width=80
part of 'tag.dart';

// ignore_for_file: type=lint
final class Tag
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const Tag.fromTrusted({
    required this.createdAt,
    required this.id,
    required this.updatedAt,
    required this.value,
  });

  final DateTime createdAt;

  final String id;

  final DateTime updatedAt;

  final String value;

  static const TagLenses lenses = TagLenses();

  static const ZorphySingleKeyDescriptor<Tag> descriptor = _TagDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String idPointer = '/id';

  static const String updatedAtPointer = '/updatedAt';

  static const String valuePointer = '/value';

  TagCopyWith get copyWith => _TagCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Tag &&
        this.createdAt == other.createdAt &&
        this.id == other.id &&
        this.updatedAt == other.updatedAt &&
        this.value == other.value;
  }

  @override
  int get hashCode => Object.hashAll([createdAt, id, updatedAt, value]);

  @override
  String toString() =>
      'Tag(createdAt: ${createdAt}, id: ${id}, updatedAt: ${updatedAt}, value: ${value})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Tag> fromWire(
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
      return BoundaryErr<Tag>(
        targetType: 'Tag',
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
        if (!<String>{'createdAt', 'id', 'updatedAt', 'value'}.contains(key)) {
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_value = rawMap['value'];
    final String? _value = _boundaryAs<String>(
      raw_value,
      valuePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<Tag>(targetType: 'Tag', violations: violations);
    }
    return BoundaryOk<Tag>(
      Tag.fromTrusted(
        createdAt: _createdAt!,
        id: _id!,
        updatedAt: _updatedAt!,
        value: _value!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Tag',
      );
    }
    final map = <String, Object?>{};
    map['createdAt'] = this.createdAt.toIso8601String();
    map['id'] = this.id;
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['value'] = this.value;
    return map;
  }

  static ZorphyBoundaryResult<Tag> fromJson(Map<String, dynamic> json) {
    return Tag.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Tag].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Tag, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<Tag, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      idPointer => ZorphyLens<Tag, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      updatedAtPointer => ZorphyLens<Tag, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      valuePointer => ZorphyLens<Tag, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class TagCopyWith {
  Tag call({
    DateTime? createdAt,
    String? id,
    DateTime? updatedAt,
    String? value,
  });
}

final class _TagCopyWith implements TagCopyWith {
  const _TagCopyWith(this._value);

  final Tag _value;

  @override
  Tag call({Object? createdAt, Object? id, Object? updatedAt, Object? value}) {
    _value;
    return Tag.fromTrusted(
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      id: id == null ? _value.id : id as String,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      value: value == null ? _value.value : value as String,
    );
  }
}

final class TagPatch implements ZorphyPatch<Tag> {
  TagPatch({
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
    PatchValue<String> value = const PatchValue.unchanged(),
  }) : createdAt = createdAt,
       id = id,
       updatedAt = updatedAt,
       value = value;

  final PatchValue<DateTime> createdAt;

  final PatchValue<String> id;

  final PatchValue<DateTime> updatedAt;

  final PatchValue<String> value;

  TagPatch withCreatedAt(DateTime value) {
    return TagPatch(
      createdAt: PatchValue.set(value),
      id: this.id,
      updatedAt: this.updatedAt,
      value: this.value,
    );
  }

  TagPatch withId(String value) {
    return TagPatch(
      createdAt: this.createdAt,
      id: PatchValue.set(value),
      updatedAt: this.updatedAt,
      value: this.value,
    );
  }

  TagPatch withUpdatedAt(DateTime value) {
    return TagPatch(
      createdAt: this.createdAt,
      id: this.id,
      updatedAt: PatchValue.set(value),
      value: this.value,
    );
  }

  TagPatch withValue(String value) {
    return TagPatch(
      createdAt: this.createdAt,
      id: this.id,
      updatedAt: this.updatedAt,
      value: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return createdAt.isUnchanged &&
        id.isUnchanged &&
        updatedAt.isUnchanged &&
        value.isUnchanged;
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
            ? Tag.createdAtPointer
            : '${Tag.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(pointer.isEmpty ? Tag.idPointer : '${Tag.idPointer}$pointer');
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Tag.updatedAtPointer
            : '${Tag.updatedAtPointer}$pointer',
      );
    }
    for (final pointer in this.value.changedPaths) {
      paths.add(
        pointer.isEmpty ? Tag.valuePointer : '${Tag.valuePointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Tag apply(covariant Tag target) {
    if (isEmpty) return target;
    return target.copyWith(
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
      value: this.value.isUnchanged ? target.value : this.value.valueOrNull,
    );
  }

  @override
  TagPatch compose(ZorphyPatch<Tag> next) {
    if (next.isEmpty) return this;
    if (next is! TagPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'TagPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return TagPatch(
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      id: next.id.isUnchanged ? this.id : next.id,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
      value: next.value.isUnchanged ? this.value : next.value,
    );
  }

  @override
  TagPatch invert(Tag before) {
    return TagPatch(
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
      value: this.value.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.value),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    if (this.value.isSet) wire['value'] = this.value.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Tag',
      'patchKind': 'Tag',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static TagPatch diff(Tag previous, Tag next) {
    if (identical(previous, next)) return TagPatch();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_value = previous.value != next.value
        ? PatchValue<String>.set(next.value)
        : const PatchValue<String>.unchanged();
    return TagPatch(
      createdAt: patch_createdAt,
      id: patch_id,
      updatedAt: patch_updatedAt,
      value: patch_value,
    );
  }

  static ZorphyBoundaryResult<TagPatch> fromWire(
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
    PatchValue<String>? valueValue;
    if (ops != null && ops.containsKey('value')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['value'],
        '$prefix/value',
        violations,
      );
      valueValue = (() {
        final valueDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/value',
          violations,
        );
        return valueDecoded == null
            ? null
            : PatchValue<String>.set(valueDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<TagPatch>(
        targetType: 'TagPatch',
        violations: violations,
      );
    }
    return BoundaryOk<TagPatch>(
      TagPatch(
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
        value: valueValue ?? const PatchValue<String>.unchanged(),
      ),
    );
  }
}

class TagMockData {
  TagMockData._();

  static Tag single({int seed = 0, int depth = 0}) {
    return Tag.fromTrusted(
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      id: 'id-${seed}',
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      value: 'value-${seed}',
    );
  }

  static Tag? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Tag> list({int count = 10}) {
    return List<Tag>.generate(count, (index) => single(seed: index));
  }

  static TagPatch samplePatch() {
    var patch = TagPatch();
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withId('id-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    patch = patch.withValue('value-${0}');
    return patch;
  }
}

class TagWireFixtures {
  TagWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return TagMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('value'));
    maps.add(Map<String, Object?>.of(base)..['value'] = 12345);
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

/// Typed lenses over [Tag] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Tag.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class TagLenses {
  const TagLenses();

  ZorphyLens<Tag, DateTime> get createdAt => const ZorphyLens<Tag, DateTime>(
    path: Tag.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static DateTime _getCreatedAt(Tag root) => root.createdAt;

  static Tag _setCreatedAt(Tag root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<Tag, String> get id => const ZorphyLens<Tag, String>(
    path: Tag.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Tag root) => root.id;

  static Tag _setId(Tag root, String value) => root.copyWith(id: value);

  ZorphyLens<Tag, DateTime> get updatedAt => const ZorphyLens<Tag, DateTime>(
    path: Tag.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static DateTime _getUpdatedAt(Tag root) => root.updatedAt;

  static Tag _setUpdatedAt(Tag root, DateTime value) =>
      root.copyWith(updatedAt: value);

  ZorphyLens<Tag, String> get value => const ZorphyLens<Tag, String>(
    path: Tag.valuePointer,
    get: _getValue,
    set: _setValue,
  );

  static String _getValue(Tag root) => root.value;

  static Tag _setValue(Tag root, String value) => root.copyWith(value: value);
}

/// Typed field descriptors over [Tag] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `TagFields.all`.
abstract final class TagFields {
  static const ZorphyField<Tag, DateTime> createdAt =
      ZorphyField<Tag, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: Tag.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<Tag, String> id = ZorphyField<Tag, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: Tag.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<Tag, DateTime> updatedAt =
      ZorphyField<Tag, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: Tag.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<Tag, String> value = ZorphyField<Tag, String>(
    name: 'value',
    jsonKey: 'value',
    pointer: Tag.valuePointer,
    get: _getValue,
    set: _setValue,
  );

  static final List<ZorphyField<Tag, Object?>> all = List.unmodifiable([
    createdAt.asObject,
    id.asObject,
    updatedAt.asObject,
    value.asObject,
  ]);

  static DateTime _getCreatedAt(Tag root) => root.createdAt;

  static Tag _setCreatedAt(Tag root, DateTime value) =>
      root.copyWith(createdAt: value);

  static String _getId(Tag root) => root.id;

  static Tag _setId(Tag root, String value) => root.copyWith(id: value);

  static DateTime _getUpdatedAt(Tag root) => root.updatedAt;

  static Tag _setUpdatedAt(Tag root, DateTime value) =>
      root.copyWith(updatedAt: value);

  static String _getValue(Tag root) => root.value;

  static Tag _setValue(Tag root, String value) => root.copyWith(value: value);
}

/// The reflection-free descriptor for [Tag] (issue #251).
final class _TagDescriptor
    implements
        ZorphySingleKeyDescriptor<Tag>,
        ZorphyPatchWireDecodable<Tag>,
        ZorphyKeyMapDigestible<Tag>,
        ZorphySingleKeyDigestible<Tag> {
  const _TagDescriptor._();

  static final List<ZorphyDescriptorField<Tag, Object?>> _descriptorAllFields =
      [
        (ZorphyDescriptorField<Tag, Object?>(
          'createdAt',
          (entity) => entity.createdAt,
          (entity, value) => entity.copyWith(createdAt: value as DateTime),
        )),
        (ZorphyDescriptorField<Tag, Object?>(
          'id',
          (entity) => entity.id,
          (entity, value) => entity.copyWith(id: value as String),
        )),
        (ZorphyDescriptorField<Tag, Object?>(
          'updatedAt',
          (entity) => entity.updatedAt,
          (entity, value) => entity.copyWith(updatedAt: value as DateTime),
        )),
        (ZorphyDescriptorField<Tag, Object?>(
          'value',
          (entity) => entity.value,
          (entity, value) => entity.copyWith(value: value as String),
        )),
      ];

  static final List<String> _descriptorPointers = [
    Tag.createdAtPointer,
    Tag.idPointer,
    Tag.updatedAtPointer,
    Tag.valuePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Tag.createdAtPointer,
    Tag.idPointer,
    Tag.updatedAtPointer,
    Tag.valuePointer,
  ];

  String get typeName {
    return 'Tag';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Tag, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Tag, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Tag, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Tag entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Tag entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Tag',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Tag entity) {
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

  Object? keyComponent(Tag entity, String field) {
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
          path: Tag.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Tag',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Tag, Object?>> get fields {
    return [
      ZorphyDescriptorField<Tag, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<Tag, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<Tag, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<Tag, Object?>(
        'value',
        (entity) => entity.value,
        (entity, value) => entity.copyWith(value: value as String),
      ),
    ];
  }

  List<ZorphyIndex<Tag>> get indexes {
    return const <ZorphyIndex<Tag>>[];
  }

  ZorphyPatch<Tag> diff(Tag previous, Tag next) {
    return TagPatch.diff(previous, next);
  }

  Tag applyPatch(Tag entity, ZorphyPatch<Tag> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Tag entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Tag> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Tag.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Tag>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return TagPatch.fromWire(raw).fold<ZorphyBoundaryResult<ZorphyPatch<Tag>>>(
      (value) => BoundaryOk<ZorphyPatch<Tag>>(value),
      (error) => BoundaryErr<ZorphyPatch<Tag>>(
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

  Object principalKeyOf(Tag entity) {
    return entity.id;
  }

  ZorphyDescriptorField<Tag, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(ZorphyPatch<Tag> a, ZorphyPatch<Tag> b) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Tag> composePatches(
    ZorphyPatch<Tag> base,
    ZorphyPatch<Tag> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Tag, Object?>? _descriptorByPointer(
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
