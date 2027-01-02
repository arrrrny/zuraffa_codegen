// dart format width=80
part of 'facet_value_translation.dart';

// ignore_for_file: type=lint
final class FacetValueTranslation
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const FacetValueTranslation.fromTrusted({
    required this.createdAt,
    required this.id,
    required this.languageCode,
    required this.name,
    required this.updatedAt,
  });

  final DateTime createdAt;

  final String id;

  final LanguageCode languageCode;

  final String name;

  final DateTime updatedAt;

  static const FacetValueTranslationLenses lenses =
      FacetValueTranslationLenses();

  static const ZorphySingleKeyDescriptor<FacetValueTranslation> descriptor =
      _FacetValueTranslationDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String updatedAtPointer = '/updatedAt';

  FacetValueTranslationCopyWith get copyWith =>
      _FacetValueTranslationCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FacetValueTranslation &&
        this.createdAt == other.createdAt &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode =>
      Object.hashAll([createdAt, id, languageCode, name, updatedAt]);

  @override
  String toString() =>
      'FacetValueTranslation(createdAt: ${createdAt}, id: ${id}, languageCode: ${languageCode}, name: ${name}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<FacetValueTranslation> fromWire(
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
      return BoundaryErr<FacetValueTranslation>(
        targetType: 'FacetValueTranslation',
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
          'id',
          'languageCode',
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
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
      return BoundaryErr<FacetValueTranslation>(
        targetType: 'FacetValueTranslation',
        violations: violations,
      );
    }
    return BoundaryOk<FacetValueTranslation>(
      FacetValueTranslation.fromTrusted(
        createdAt: _createdAt!,
        id: _id!,
        languageCode: _languageCode!,
        name: _name!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding FacetValueTranslation',
      );
    }
    final map = <String, Object?>{};
    map['createdAt'] = this.createdAt.toIso8601String();
    map['id'] = this.id;
    map['languageCode'] = this.languageCode.toWire();
    map['name'] = this.name;
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<FacetValueTranslation> fromJson(
    Map<String, dynamic> json,
  ) {
    return FacetValueTranslation.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [FacetValueTranslation].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<FacetValueTranslation, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<FacetValueTranslation, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      idPointer => ZorphyLens<FacetValueTranslation, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      languageCodePointer => ZorphyLens<FacetValueTranslation, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      namePointer => ZorphyLens<FacetValueTranslation, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      updatedAtPointer => ZorphyLens<FacetValueTranslation, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class FacetValueTranslationCopyWith {
  FacetValueTranslation call({
    DateTime? createdAt,
    String? id,
    LanguageCode? languageCode,
    String? name,
    DateTime? updatedAt,
  });
}

final class _FacetValueTranslationCopyWith
    implements FacetValueTranslationCopyWith {
  const _FacetValueTranslationCopyWith(this._value);

  final FacetValueTranslation _value;

  @override
  FacetValueTranslation call({
    Object? createdAt,
    Object? id,
    Object? languageCode,
    Object? name,
    Object? updatedAt,
  }) {
    _value;
    return FacetValueTranslation.fromTrusted(
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      id: id == null ? _value.id : id as String,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      name: name == null ? _value.name : name as String,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class FacetValueTranslationPatch
    implements ZorphyPatch<FacetValueTranslation> {
  FacetValueTranslationPatch({
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<LanguageCode> languageCode = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : createdAt = createdAt,
       id = id,
       languageCode = languageCode,
       name = name,
       updatedAt = updatedAt;

  final PatchValue<DateTime> createdAt;

  final PatchValue<String> id;

  final PatchValue<LanguageCode> languageCode;

  final PatchValue<String> name;

  final PatchValue<DateTime> updatedAt;

  FacetValueTranslationPatch withCreatedAt(DateTime value) {
    return FacetValueTranslationPatch(
      createdAt: PatchValue.set(value),
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  FacetValueTranslationPatch withId(String value) {
    return FacetValueTranslationPatch(
      createdAt: this.createdAt,
      id: PatchValue.set(value),
      languageCode: this.languageCode,
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  FacetValueTranslationPatch withLanguageCode(LanguageCode value) {
    return FacetValueTranslationPatch(
      createdAt: this.createdAt,
      id: this.id,
      languageCode: PatchValue.set(value),
      name: this.name,
      updatedAt: this.updatedAt,
    );
  }

  FacetValueTranslationPatch withName(String value) {
    return FacetValueTranslationPatch(
      createdAt: this.createdAt,
      id: this.id,
      languageCode: this.languageCode,
      name: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  FacetValueTranslationPatch withUpdatedAt(DateTime value) {
    return FacetValueTranslationPatch(
      createdAt: this.createdAt,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return createdAt.isUnchanged &&
        id.isUnchanged &&
        languageCode.isUnchanged &&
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
            ? FacetValueTranslation.createdAtPointer
            : '${FacetValueTranslation.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? FacetValueTranslation.idPointer
            : '${FacetValueTranslation.idPointer}$pointer',
      );
    }
    for (final pointer in this.languageCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? FacetValueTranslation.languageCodePointer
            : '${FacetValueTranslation.languageCodePointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? FacetValueTranslation.namePointer
            : '${FacetValueTranslation.namePointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? FacetValueTranslation.updatedAtPointer
            : '${FacetValueTranslation.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  FacetValueTranslation apply(covariant FacetValueTranslation target) {
    if (isEmpty) return target;
    return target.copyWith(
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      languageCode: this.languageCode.isUnchanged
          ? target.languageCode
          : this.languageCode.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  FacetValueTranslationPatch compose(ZorphyPatch<FacetValueTranslation> next) {
    if (next.isEmpty) return this;
    if (next is! FacetValueTranslationPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'FacetValueTranslationPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return FacetValueTranslationPatch(
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      id: next.id.isUnchanged ? this.id : next.id,
      languageCode: next.languageCode.isUnchanged
          ? this.languageCode
          : next.languageCode,
      name: next.name.isUnchanged ? this.name : next.name,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  FacetValueTranslationPatch invert(FacetValueTranslation before) {
    return FacetValueTranslationPatch(
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      languageCode: this.languageCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.languageCode),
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
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.languageCode.isSet)
      wire['languageCode'] = this.languageCode.valueOrNull == null
          ? null
          : EnumName(this.languageCode.valueOrNull!).name;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'FacetValueTranslation',
      'patchKind': 'FacetValueTranslation',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static FacetValueTranslationPatch diff(
    FacetValueTranslation previous,
    FacetValueTranslation next,
  ) {
    if (identical(previous, next)) return FacetValueTranslationPatch();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_languageCode = previous.languageCode != next.languageCode
        ? PatchValue<LanguageCode>.set(next.languageCode)
        : const PatchValue<LanguageCode>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return FacetValueTranslationPatch(
      createdAt: patch_createdAt,
      id: patch_id,
      languageCode: patch_languageCode,
      name: patch_name,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<FacetValueTranslationPatch> fromWire(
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
    PatchValue<LanguageCode>? languageCodeValue;
    if (ops != null && ops.containsKey('languageCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['languageCode'],
        '$prefix/languageCode',
        violations,
      );
      languageCodeValue = (() {
        final languageCodeDecoded = ZorphyPatchWire.enumByName<LanguageCode>(
          LanguageCode.values,
          rawValue,
          '$prefix/languageCode',
          violations,
          mode: mode,
        );
        return languageCodeDecoded == null
            ? null
            : PatchValue<LanguageCode>.set(languageCodeDecoded);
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
      return BoundaryErr<FacetValueTranslationPatch>(
        targetType: 'FacetValueTranslationPatch',
        violations: violations,
      );
    }
    return BoundaryOk<FacetValueTranslationPatch>(
      FacetValueTranslationPatch(
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        languageCode:
            languageCodeValue ?? const PatchValue<LanguageCode>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class FacetValueTranslationMockData {
  FacetValueTranslationMockData._();

  static FacetValueTranslation single({int seed = 0, int depth = 0}) {
    return FacetValueTranslation.fromTrusted(
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static FacetValueTranslation? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<FacetValueTranslation> list({int count = 10}) {
    return List<FacetValueTranslation>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static FacetValueTranslationPatch samplePatch() {
    var patch = FacetValueTranslationPatch();
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withId('id-${0}');
    patch = patch.withLanguageCode(
      LanguageCode.values[0 % LanguageCode.values.length],
    );
    patch = patch.withName('name-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class FacetValueTranslationWireFixtures {
  FacetValueTranslationWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return FacetValueTranslationMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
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

/// Typed lenses over [FacetValueTranslation] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `FacetValueTranslation.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class FacetValueTranslationLenses {
  const FacetValueTranslationLenses();

  ZorphyLens<FacetValueTranslation, DateTime> get createdAt =>
      const ZorphyLens<FacetValueTranslation, DateTime>(
        path: FacetValueTranslation.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(FacetValueTranslation root) => root.createdAt;

  static FacetValueTranslation _setCreatedAt(
    FacetValueTranslation root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<FacetValueTranslation, String> get id =>
      const ZorphyLens<FacetValueTranslation, String>(
        path: FacetValueTranslation.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(FacetValueTranslation root) => root.id;

  static FacetValueTranslation _setId(
    FacetValueTranslation root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<FacetValueTranslation, LanguageCode> get languageCode =>
      const ZorphyLens<FacetValueTranslation, LanguageCode>(
        path: FacetValueTranslation.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(FacetValueTranslation root) =>
      root.languageCode;

  static FacetValueTranslation _setLanguageCode(
    FacetValueTranslation root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<FacetValueTranslation, String> get name =>
      const ZorphyLens<FacetValueTranslation, String>(
        path: FacetValueTranslation.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(FacetValueTranslation root) => root.name;

  static FacetValueTranslation _setName(
    FacetValueTranslation root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<FacetValueTranslation, DateTime> get updatedAt =>
      const ZorphyLens<FacetValueTranslation, DateTime>(
        path: FacetValueTranslation.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(FacetValueTranslation root) => root.updatedAt;

  static FacetValueTranslation _setUpdatedAt(
    FacetValueTranslation root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [FacetValueTranslation] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `FacetValueTranslationFields.all`.
abstract final class FacetValueTranslationFields {
  static const ZorphyField<FacetValueTranslation, DateTime> createdAt =
      ZorphyField<FacetValueTranslation, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: FacetValueTranslation.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<FacetValueTranslation, String> id =
      ZorphyField<FacetValueTranslation, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: FacetValueTranslation.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<FacetValueTranslation, LanguageCode> languageCode =
      ZorphyField<FacetValueTranslation, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: FacetValueTranslation.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<FacetValueTranslation, String> name =
      ZorphyField<FacetValueTranslation, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: FacetValueTranslation.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<FacetValueTranslation, DateTime> updatedAt =
      ZorphyField<FacetValueTranslation, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: FacetValueTranslation.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<FacetValueTranslation, Object?>> all =
      List.unmodifiable([
        createdAt.asObject,
        id.asObject,
        languageCode.asObject,
        name.asObject,
        updatedAt.asObject,
      ]);

  static DateTime _getCreatedAt(FacetValueTranslation root) => root.createdAt;

  static FacetValueTranslation _setCreatedAt(
    FacetValueTranslation root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static String _getId(FacetValueTranslation root) => root.id;

  static FacetValueTranslation _setId(
    FacetValueTranslation root,
    String value,
  ) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(FacetValueTranslation root) =>
      root.languageCode;

  static FacetValueTranslation _setLanguageCode(
    FacetValueTranslation root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(FacetValueTranslation root) => root.name;

  static FacetValueTranslation _setName(
    FacetValueTranslation root,
    String value,
  ) => root.copyWith(name: value);

  static DateTime _getUpdatedAt(FacetValueTranslation root) => root.updatedAt;

  static FacetValueTranslation _setUpdatedAt(
    FacetValueTranslation root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [FacetValueTranslation] (issue #251).
final class _FacetValueTranslationDescriptor
    implements
        ZorphySingleKeyDescriptor<FacetValueTranslation>,
        ZorphyPatchWireDecodable<FacetValueTranslation>,
        ZorphyKeyMapDigestible<FacetValueTranslation>,
        ZorphySingleKeyDigestible<FacetValueTranslation> {
  const _FacetValueTranslationDescriptor._();

  static final List<ZorphyDescriptorField<FacetValueTranslation, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<FacetValueTranslation, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<FacetValueTranslation, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<FacetValueTranslation, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<FacetValueTranslation, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<FacetValueTranslation, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    FacetValueTranslation.createdAtPointer,
    FacetValueTranslation.idPointer,
    FacetValueTranslation.languageCodePointer,
    FacetValueTranslation.namePointer,
    FacetValueTranslation.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    FacetValueTranslation.createdAtPointer,
    FacetValueTranslation.idPointer,
    FacetValueTranslation.languageCodePointer,
    FacetValueTranslation.namePointer,
    FacetValueTranslation.updatedAtPointer,
  ];

  String get typeName {
    return 'FacetValueTranslation';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<FacetValueTranslation, Object?>>
  get principalKeyFields {
    return [
      ZorphyDescriptorField<FacetValueTranslation, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<FacetValueTranslation, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(FacetValueTranslation entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(FacetValueTranslation entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'FacetValueTranslation',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(FacetValueTranslation entity) {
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

  Object? keyComponent(FacetValueTranslation entity, String field) {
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
          path: FacetValueTranslation.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'FacetValueTranslation',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<FacetValueTranslation, Object?>> get fields {
    return [
      ZorphyDescriptorField<FacetValueTranslation, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<FacetValueTranslation, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<FacetValueTranslation, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<FacetValueTranslation, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<FacetValueTranslation, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<FacetValueTranslation>> get indexes {
    return const <ZorphyIndex<FacetValueTranslation>>[];
  }

  ZorphyPatch<FacetValueTranslation> diff(
    FacetValueTranslation previous,
    FacetValueTranslation next,
  ) {
    return FacetValueTranslationPatch.diff(previous, next);
  }

  FacetValueTranslation applyPatch(
    FacetValueTranslation entity,
    ZorphyPatch<FacetValueTranslation> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(FacetValueTranslation entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<FacetValueTranslation> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return FacetValueTranslation.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<FacetValueTranslation>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return FacetValueTranslationPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<FacetValueTranslation>>>(
          (value) => BoundaryOk<ZorphyPatch<FacetValueTranslation>>(value),
          (error) => BoundaryErr<ZorphyPatch<FacetValueTranslation>>(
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

  Object principalKeyOf(FacetValueTranslation entity) {
    return entity.id;
  }

  ZorphyDescriptorField<FacetValueTranslation, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<FacetValueTranslation> a,
    ZorphyPatch<FacetValueTranslation> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<FacetValueTranslation> composePatches(
    ZorphyPatch<FacetValueTranslation> base,
    ZorphyPatch<FacetValueTranslation> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<FacetValueTranslation, Object?>?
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
