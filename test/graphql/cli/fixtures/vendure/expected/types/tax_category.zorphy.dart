// dart format width=80
part of 'tax_category.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class TaxCategory
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const TaxCategory.fromTrusted({
    required this.createdAt,
    this.customFields,
    required this.id,
    required this.isDefault,
    required this.name,
    required this.updatedAt,
  });

  final DateTime createdAt;

  final Object? customFields;

  final String id;

  final bool isDefault;

  final String name;

  final DateTime updatedAt;

  static const TaxCategoryLenses lenses = TaxCategoryLenses();

  static const ZorphySingleKeyDescriptor<TaxCategory> descriptor =
      _TaxCategoryDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String idPointer = '/id';

  static const String isDefaultPointer = '/isDefault';

  static const String namePointer = '/name';

  static const String updatedAtPointer = '/updatedAt';

  TaxCategoryCopyWith get copyWith => _TaxCategoryCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TaxCategory &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.id == other.id &&
        this.isDefault == other.isDefault &&
        this.name == other.name &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode =>
      Object.hashAll([createdAt, customFields, id, isDefault, name, updatedAt]);

  @override
  String toString() =>
      'TaxCategory(createdAt: ${createdAt}, customFields: ${customFields}, id: ${id}, isDefault: ${isDefault}, name: ${name}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<TaxCategory> fromWire(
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
      return BoundaryErr<TaxCategory>(
        targetType: 'TaxCategory',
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
          'isDefault',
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
    final Object? raw_isDefault = rawMap['isDefault'];
    final bool? _isDefault = _boundaryAs<bool>(
      raw_isDefault,
      isDefaultPointer,
      violations,
    );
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
      return BoundaryErr<TaxCategory>(
        targetType: 'TaxCategory',
        violations: violations,
      );
    }
    return BoundaryOk<TaxCategory>(
      TaxCategory.fromTrusted(
        createdAt: _createdAt!,
        customFields: _customFields,
        id: _id!,
        isDefault: _isDefault!,
        name: _name!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding TaxCategory',
      );
    }
    final map = <String, Object?>{};
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['id'] = this.id;
    map['isDefault'] = this.isDefault;
    map['name'] = this.name;
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<TaxCategory> fromJson(Map<String, dynamic> json) {
    return TaxCategory.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [TaxCategory].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<TaxCategory, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<TaxCategory, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<TaxCategory, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      idPointer => ZorphyLens<TaxCategory, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      isDefaultPointer => ZorphyLens<TaxCategory, Object?>(
        path: isDefaultPointer,
        get: (root) => root.isDefault,
        set: (root, value) => root.copyWith(isDefault: value as bool),
      ),
      namePointer => ZorphyLens<TaxCategory, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      updatedAtPointer => ZorphyLens<TaxCategory, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class TaxCategoryCopyWith {
  TaxCategory call({
    DateTime? createdAt,
    Object? customFields = _sentinel,
    String? id,
    bool? isDefault,
    String? name,
    DateTime? updatedAt,
  });
}

final class _TaxCategoryCopyWith implements TaxCategoryCopyWith {
  const _TaxCategoryCopyWith(this._value);

  final TaxCategory _value;

  @override
  TaxCategory call({
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? id,
    Object? isDefault,
    Object? name,
    Object? updatedAt,
  }) {
    _value;
    return TaxCategory.fromTrusted(
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      id: id == null ? _value.id : id as String,
      isDefault: isDefault == null ? _value.isDefault : isDefault as bool,
      name: name == null ? _value.name : name as String,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class TaxCategoryPatch implements ZorphyPatch<TaxCategory> {
  TaxCategoryPatch({
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<bool> isDefault = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : createdAt = createdAt,
       customFields = customFields,
       id = id,
       isDefault = isDefault,
       name = name,
       updatedAt = updatedAt;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<String> id;

  final PatchValue<bool> isDefault;

  final PatchValue<String> name;

  final PatchValue<DateTime> updatedAt;

  TaxCategoryPatch withCreatedAt(DateTime value) {
    return TaxCategoryPatch(
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      id: this.id,
      isDefault: this.isDefault,
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  TaxCategoryPatch withCustomFields(Object? value) {
    return TaxCategoryPatch(
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      id: this.id,
      isDefault: this.isDefault,
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  TaxCategoryPatch withId(String value) {
    return TaxCategoryPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: PatchValue.set(value),
      isDefault: this.isDefault,
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  TaxCategoryPatch withIsDefault(bool value) {
    return TaxCategoryPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      isDefault: PatchValue.set(value),
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  TaxCategoryPatch withName(String value) {
    return TaxCategoryPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      isDefault: this.isDefault,
      name: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  TaxCategoryPatch withUpdatedAt(DateTime value) {
    return TaxCategoryPatch(
      createdAt: this.createdAt,
      customFields: this.customFields,
      id: this.id,
      isDefault: this.isDefault,
      name: this.name,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return createdAt.isUnchanged &&
        customFields.isUnchanged &&
        id.isUnchanged &&
        isDefault.isUnchanged &&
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
            ? TaxCategory.createdAtPointer
            : '${TaxCategory.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? TaxCategory.customFieldsPointer
            : '${TaxCategory.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? TaxCategory.idPointer
            : '${TaxCategory.idPointer}$pointer',
      );
    }
    for (final pointer in this.isDefault.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? TaxCategory.isDefaultPointer
            : '${TaxCategory.isDefaultPointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? TaxCategory.namePointer
            : '${TaxCategory.namePointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? TaxCategory.updatedAtPointer
            : '${TaxCategory.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  TaxCategory apply(covariant TaxCategory target) {
    if (isEmpty) return target;
    return target.copyWith(
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      isDefault: this.isDefault.isUnchanged
          ? target.isDefault
          : this.isDefault.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  TaxCategoryPatch compose(ZorphyPatch<TaxCategory> next) {
    if (next.isEmpty) return this;
    if (next is! TaxCategoryPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'TaxCategoryPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return TaxCategoryPatch(
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      id: next.id.isUnchanged ? this.id : next.id,
      isDefault: next.isDefault.isUnchanged ? this.isDefault : next.isDefault,
      name: next.name.isUnchanged ? this.name : next.name,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  TaxCategoryPatch invert(TaxCategory before) {
    return TaxCategoryPatch(
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      isDefault: this.isDefault.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.isDefault),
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
    if (this.isDefault.isSet) wire['isDefault'] = this.isDefault.valueOrNull;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'TaxCategory',
      'patchKind': 'TaxCategory',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static TaxCategoryPatch diff(TaxCategory previous, TaxCategory next) {
    if (identical(previous, next)) return TaxCategoryPatch();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_isDefault = previous.isDefault != next.isDefault
        ? PatchValue<bool>.set(next.isDefault)
        : const PatchValue<bool>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return TaxCategoryPatch(
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      id: patch_id,
      isDefault: patch_isDefault,
      name: patch_name,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<TaxCategoryPatch> fromWire(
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
    PatchValue<bool>? isDefaultValue;
    if (ops != null && ops.containsKey('isDefault')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['isDefault'],
        '$prefix/isDefault',
        violations,
      );
      isDefaultValue = (() {
        final isDefaultDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/isDefault',
          violations,
        );
        return isDefaultDecoded == null
            ? null
            : PatchValue<bool>.set(isDefaultDecoded);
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
      return BoundaryErr<TaxCategoryPatch>(
        targetType: 'TaxCategoryPatch',
        violations: violations,
      );
    }
    return BoundaryOk<TaxCategoryPatch>(
      TaxCategoryPatch(
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        isDefault: isDefaultValue ?? const PatchValue<bool>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class TaxCategoryMockData {
  TaxCategoryMockData._();

  static TaxCategory single({int seed = 0, int depth = 0}) {
    return TaxCategory.fromTrusted(
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      id: 'id-${seed}',
      isDefault: (seed + 399) % 2 == 0,
      name: 'name-${seed}',
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static TaxCategory? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<TaxCategory> list({int count = 10}) {
    return List<TaxCategory>.generate(count, (index) => single(seed: index));
  }

  static TaxCategoryPatch samplePatch() {
    var patch = TaxCategoryPatch();
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withId('id-${0}');
    patch = patch.withIsDefault((0 + 399) % 2 == 0);
    patch = patch.withName('name-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class TaxCategoryWireFixtures {
  TaxCategoryWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return TaxCategoryMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('isDefault'));
    maps.add(Map<String, Object?>.of(base)..['isDefault'] = 'not-a-bool');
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

/// Typed lenses over [TaxCategory] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `TaxCategory.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class TaxCategoryLenses {
  const TaxCategoryLenses();

  ZorphyLens<TaxCategory, DateTime> get createdAt =>
      const ZorphyLens<TaxCategory, DateTime>(
        path: TaxCategory.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(TaxCategory root) => root.createdAt;

  static TaxCategory _setCreatedAt(TaxCategory root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<TaxCategory, Object?> get customFields =>
      const ZorphyLens<TaxCategory, Object?>(
        path: TaxCategory.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(TaxCategory root) => root.customFields;

  static TaxCategory _setCustomFields(TaxCategory root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<TaxCategory, String> get id =>
      const ZorphyLens<TaxCategory, String>(
        path: TaxCategory.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(TaxCategory root) => root.id;

  static TaxCategory _setId(TaxCategory root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<TaxCategory, bool> get isDefault =>
      const ZorphyLens<TaxCategory, bool>(
        path: TaxCategory.isDefaultPointer,
        get: _getIsDefault,
        set: _setIsDefault,
      );

  static bool _getIsDefault(TaxCategory root) => root.isDefault;

  static TaxCategory _setIsDefault(TaxCategory root, bool value) =>
      root.copyWith(isDefault: value);

  ZorphyLens<TaxCategory, String> get name =>
      const ZorphyLens<TaxCategory, String>(
        path: TaxCategory.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(TaxCategory root) => root.name;

  static TaxCategory _setName(TaxCategory root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<TaxCategory, DateTime> get updatedAt =>
      const ZorphyLens<TaxCategory, DateTime>(
        path: TaxCategory.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(TaxCategory root) => root.updatedAt;

  static TaxCategory _setUpdatedAt(TaxCategory root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [TaxCategory] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `TaxCategoryFields.all`.
abstract final class TaxCategoryFields {
  static const ZorphyField<TaxCategory, DateTime> createdAt =
      ZorphyField<TaxCategory, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: TaxCategory.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<TaxCategory, Object?> customFields =
      ZorphyField<TaxCategory, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: TaxCategory.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<TaxCategory, String> id =
      ZorphyField<TaxCategory, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: TaxCategory.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<TaxCategory, bool> isDefault =
      ZorphyField<TaxCategory, bool>(
        name: 'isDefault',
        jsonKey: 'isDefault',
        pointer: TaxCategory.isDefaultPointer,
        get: _getIsDefault,
        set: _setIsDefault,
      );

  static const ZorphyField<TaxCategory, String> name =
      ZorphyField<TaxCategory, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: TaxCategory.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<TaxCategory, DateTime> updatedAt =
      ZorphyField<TaxCategory, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: TaxCategory.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<TaxCategory, Object?>> all = List.unmodifiable([
    createdAt.asObject,
    customFields.asObject,
    id.asObject,
    isDefault.asObject,
    name.asObject,
    updatedAt.asObject,
  ]);

  static DateTime _getCreatedAt(TaxCategory root) => root.createdAt;

  static TaxCategory _setCreatedAt(TaxCategory root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(TaxCategory root) => root.customFields;

  static TaxCategory _setCustomFields(TaxCategory root, Object? value) =>
      root.copyWith(customFields: value);

  static String _getId(TaxCategory root) => root.id;

  static TaxCategory _setId(TaxCategory root, String value) =>
      root.copyWith(id: value);

  static bool _getIsDefault(TaxCategory root) => root.isDefault;

  static TaxCategory _setIsDefault(TaxCategory root, bool value) =>
      root.copyWith(isDefault: value);

  static String _getName(TaxCategory root) => root.name;

  static TaxCategory _setName(TaxCategory root, String value) =>
      root.copyWith(name: value);

  static DateTime _getUpdatedAt(TaxCategory root) => root.updatedAt;

  static TaxCategory _setUpdatedAt(TaxCategory root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [TaxCategory] (issue #251).
final class _TaxCategoryDescriptor
    implements
        ZorphySingleKeyDescriptor<TaxCategory>,
        ZorphyPatchWireDecodable<TaxCategory>,
        ZorphyKeyMapDigestible<TaxCategory>,
        ZorphySingleKeyDigestible<TaxCategory> {
  const _TaxCategoryDescriptor._();

  static final List<ZorphyDescriptorField<TaxCategory, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<TaxCategory, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<TaxCategory, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<TaxCategory, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<TaxCategory, Object?>(
      'isDefault',
      (entity) => entity.isDefault,
      (entity, value) => entity.copyWith(isDefault: value as bool),
    )),
    (ZorphyDescriptorField<TaxCategory, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<TaxCategory, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    TaxCategory.createdAtPointer,
    TaxCategory.customFieldsPointer,
    TaxCategory.idPointer,
    TaxCategory.isDefaultPointer,
    TaxCategory.namePointer,
    TaxCategory.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    TaxCategory.createdAtPointer,
    TaxCategory.customFieldsPointer,
    TaxCategory.idPointer,
    TaxCategory.isDefaultPointer,
    TaxCategory.namePointer,
    TaxCategory.updatedAtPointer,
  ];

  String get typeName {
    return 'TaxCategory';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<TaxCategory, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<TaxCategory, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<TaxCategory, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(TaxCategory entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(TaxCategory entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'TaxCategory',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(TaxCategory entity) {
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

  Object? keyComponent(TaxCategory entity, String field) {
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
          path: TaxCategory.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'TaxCategory',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<TaxCategory, Object?>> get fields {
    return [
      ZorphyDescriptorField<TaxCategory, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<TaxCategory, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<TaxCategory, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<TaxCategory, Object?>(
        'isDefault',
        (entity) => entity.isDefault,
        (entity, value) => entity.copyWith(isDefault: value as bool),
      ),
      ZorphyDescriptorField<TaxCategory, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<TaxCategory, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<TaxCategory>> get indexes {
    return const <ZorphyIndex<TaxCategory>>[];
  }

  ZorphyPatch<TaxCategory> diff(TaxCategory previous, TaxCategory next) {
    return TaxCategoryPatch.diff(previous, next);
  }

  TaxCategory applyPatch(TaxCategory entity, ZorphyPatch<TaxCategory> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(TaxCategory entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<TaxCategory> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return TaxCategory.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<TaxCategory>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return TaxCategoryPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<TaxCategory>>>(
          (value) => BoundaryOk<ZorphyPatch<TaxCategory>>(value),
          (error) => BoundaryErr<ZorphyPatch<TaxCategory>>(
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

  Object principalKeyOf(TaxCategory entity) {
    return entity.id;
  }

  ZorphyDescriptorField<TaxCategory, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<TaxCategory> a,
    ZorphyPatch<TaxCategory> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<TaxCategory> composePatches(
    ZorphyPatch<TaxCategory> base,
    ZorphyPatch<TaxCategory> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<TaxCategory, Object?>? _descriptorByPointer(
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
