// dart format width=80
part of 'seller.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Seller
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const Seller.fromTrusted({
    required this.createdAt,
    this.customFields,
    required this.id,
    required this.name,
    required this.updatedAt,
  });

  final DateTime createdAt;

  final Object? customFields;

  final String id;

  final String name;

  final DateTime updatedAt;

  static const SellerLenses lenses = SellerLenses();

  static const ZorphySingleKeyDescriptor<Seller> descriptor =
      _SellerDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String updatedAtPointer = '/updatedAt';

  SellerCopyWith get copyWith => _SellerCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Seller &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.id == other.id &&
        this.name == other.name &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode =>
      Object.hashAll([createdAt, customFields, id, name, updatedAt]);

  @override
  String toString() =>
      'Seller(createdAt: ${createdAt}, customFields: ${customFields}, id: ${id}, name: ${name}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Seller> fromWire(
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
      return BoundaryErr<Seller>(
        targetType: 'Seller',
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
          'customFields',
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
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_customFields = rawMap['customFields'];
    Object? _customFields;
    if (raw_customFields != null) {
      _customFields = _boundaryAs<Object>(
        raw_customFields,
        customFieldsPointer,
        violations,
      );
    }
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<Seller>(targetType: 'Seller', violations: violations);
    }
    return BoundaryOk<Seller>(
      Seller.fromTrusted(
        createdAt: _createdAt!,
        customFields: _customFields,
        id: _id!,
        name: _name!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Seller',
      );
    }
    final map = <String, Object?>{};
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['id'] = this.id;
    map['name'] = this.name;
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<Seller> fromJson(Map<String, dynamic> json) {
    return Seller.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Seller].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Seller, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<Seller, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<Seller, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      idPointer => ZorphyLens<Seller, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      namePointer => ZorphyLens<Seller, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      updatedAtPointer => ZorphyLens<Seller, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class SellerCopyWith {
  Seller call({
    DateTime? createdAt,
    Object? customFields = _sentinel,
    String? id,
    String? name,
    DateTime? updatedAt,
  });
}

final class _SellerCopyWith implements SellerCopyWith {
  const _SellerCopyWith(this._value);

  final Seller _value;

  @override
  Seller call({
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? id,
    Object? name,
    Object? updatedAt,
  }) {
    _value;
    return Seller.fromTrusted(
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class SellerPatch implements ZorphyPatch<Seller> {
  SellerPatch({
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : createdAt = createdAt,
       customFields = customFields,
       id = id,
       name = name,
       updatedAt = updatedAt;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<String> id;

  final PatchValue<String> name;

  final PatchValue<DateTime> updatedAt;

  SellerPatch withCreatedAt(DateTime value) {
    return SellerPatch(
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      id: this.id,
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  SellerPatch withCustomFields(Object? value) {
    return SellerPatch(
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      id: this.id,
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  SellerPatch withId(String value) {
    return SellerPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: PatchValue.set(value),
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  SellerPatch withName(String value) {
    return SellerPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      name: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  SellerPatch withUpdatedAt(DateTime value) {
    return SellerPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      name: this.name,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return createdAt.isUnchanged &&
        customFields.isUnchanged &&
        id.isUnchanged &&
        name.isUnchanged &&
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
            ? Seller.createdAtPointer
            : '${Seller.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Seller.customFieldsPointer
            : '${Seller.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty ? Seller.idPointer : '${Seller.idPointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty ? Seller.namePointer : '${Seller.namePointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Seller.updatedAtPointer
            : '${Seller.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Seller apply(covariant Seller target) {
    if (isEmpty) return target;
    return target.copyWith(
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  SellerPatch compose(ZorphyPatch<Seller> next) {
    if (next.isEmpty) return this;
    if (next is! SellerPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'SellerPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return SellerPatch(
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      id: next.id.isUnchanged ? this.id : next.id,
      name: next.name.isUnchanged ? this.name : next.name,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  SellerPatch invert(Seller before) {
    return SellerPatch(
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      name: this.name.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.name),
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
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Seller',
      'patchKind': 'Seller',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static SellerPatch diff(Seller previous, Seller next) {
    if (identical(previous, next)) return SellerPatch();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return SellerPatch(
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      id: patch_id,
      name: patch_name,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<SellerPatch> fromWire(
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
    PatchValue<Object?>? customFieldsValue;
    if (ops != null && ops.containsKey('customFields')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['customFields'],
        '$prefix/customFields',
        violations,
      );
      customFieldsValue = (() {
        if (rawValue == null) return PatchValue<Object?>.set(null);
        final customFieldsDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/customFields',
          violations,
        );
        return customFieldsDecoded == null
            ? null
            : PatchValue<Object?>.set(customFieldsDecoded);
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
    PatchValue<String>? nameValue;
    if (ops != null && ops.containsKey('name')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['name'],
        '$prefix/name',
        violations,
      );
      nameValue = (() {
        final nameDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/name',
          violations,
        );
        return nameDecoded == null ? null : PatchValue<String>.set(nameDecoded);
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
      return BoundaryErr<SellerPatch>(
        targetType: 'SellerPatch',
        violations: violations,
      );
    }
    return BoundaryOk<SellerPatch>(
      SellerPatch(
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class SellerMockData {
  SellerMockData._();

  static Seller single({int seed = 0, int depth = 0}) {
    return Seller.fromTrusted(
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      id: 'id-${seed}',
      name: 'name-${seed}',
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static Seller? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Seller> list({int count = 10}) {
    return List<Seller>.generate(count, (index) => single(seed: index));
  }

  static SellerPatch samplePatch() {
    var patch = SellerPatch();
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withId('id-${0}');
    patch = patch.withName('name-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class SellerWireFixtures {
  SellerWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SellerMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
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

/// Typed lenses over [Seller] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Seller.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SellerLenses {
  const SellerLenses();

  ZorphyLens<Seller, DateTime> get createdAt =>
      const ZorphyLens<Seller, DateTime>(
        path: Seller.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(Seller root) => root.createdAt;

  static Seller _setCreatedAt(Seller root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<Seller, Object?> get customFields =>
      const ZorphyLens<Seller, Object?>(
        path: Seller.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(Seller root) => root.customFields;

  static Seller _setCustomFields(Seller root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<Seller, String> get id => const ZorphyLens<Seller, String>(
    path: Seller.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Seller root) => root.id;

  static Seller _setId(Seller root, String value) => root.copyWith(id: value);

  ZorphyLens<Seller, String> get name => const ZorphyLens<Seller, String>(
    path: Seller.namePointer,
    get: _getName,
    set: _setName,
  );

  static String _getName(Seller root) => root.name;

  static Seller _setName(Seller root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<Seller, DateTime> get updatedAt =>
      const ZorphyLens<Seller, DateTime>(
        path: Seller.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(Seller root) => root.updatedAt;

  static Seller _setUpdatedAt(Seller root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [Seller] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SellerFields.all`.
abstract final class SellerFields {
  static const ZorphyField<Seller, DateTime> createdAt =
      ZorphyField<Seller, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: Seller.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<Seller, Object?> customFields =
      ZorphyField<Seller, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: Seller.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<Seller, String> id = ZorphyField<Seller, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: Seller.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<Seller, String> name = ZorphyField<Seller, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: Seller.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<Seller, DateTime> updatedAt =
      ZorphyField<Seller, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: Seller.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<Seller, Object?>> all = List.unmodifiable([
    createdAt.asObject,
    customFields.asObject,
    id.asObject,
    name.asObject,
    updatedAt.asObject,
  ]);

  static DateTime _getCreatedAt(Seller root) => root.createdAt;

  static Seller _setCreatedAt(Seller root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(Seller root) => root.customFields;

  static Seller _setCustomFields(Seller root, Object? value) =>
      root.copyWith(customFields: value);

  static String _getId(Seller root) => root.id;

  static Seller _setId(Seller root, String value) => root.copyWith(id: value);

  static String _getName(Seller root) => root.name;

  static Seller _setName(Seller root, String value) =>
      root.copyWith(name: value);

  static DateTime _getUpdatedAt(Seller root) => root.updatedAt;

  static Seller _setUpdatedAt(Seller root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [Seller] (issue #251).
final class _SellerDescriptor
    implements
        ZorphySingleKeyDescriptor<Seller>,
        ZorphyPatchWireDecodable<Seller>,
        ZorphyKeyMapDigestible<Seller>,
        ZorphySingleKeyDigestible<Seller> {
  const _SellerDescriptor._();

  static final List<ZorphyDescriptorField<Seller, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Seller, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<Seller, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<Seller, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<Seller, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<Seller, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Seller.createdAtPointer,
    Seller.customFieldsPointer,
    Seller.idPointer,
    Seller.namePointer,
    Seller.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Seller.createdAtPointer,
    Seller.customFieldsPointer,
    Seller.idPointer,
    Seller.namePointer,
    Seller.updatedAtPointer,
  ];

  String get typeName {
    return 'Seller';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Seller, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Seller, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Seller, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Seller entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Seller entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Seller',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Seller entity) {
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

  Object? keyComponent(Seller entity, String field) {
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
          path: Seller.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Seller',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Seller, Object?>> get fields {
    return [
      ZorphyDescriptorField<Seller, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<Seller, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<Seller, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<Seller, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<Seller, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<Seller>> get indexes {
    return const <ZorphyIndex<Seller>>[];
  }

  ZorphyPatch<Seller> diff(Seller previous, Seller next) {
    return SellerPatch.diff(previous, next);
  }

  Seller applyPatch(Seller entity, ZorphyPatch<Seller> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Seller entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Seller> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Seller.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Seller>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return SellerPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Seller>>>(
          (value) => BoundaryOk<ZorphyPatch<Seller>>(value),
          (error) => BoundaryErr<ZorphyPatch<Seller>>(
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

  Object principalKeyOf(Seller entity) {
    return entity.id;
  }

  ZorphyDescriptorField<Seller, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(ZorphyPatch<Seller> a, ZorphyPatch<Seller> b) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Seller> composePatches(
    ZorphyPatch<Seller> base,
    ZorphyPatch<Seller> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Seller, Object?>? _descriptorByPointer(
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
