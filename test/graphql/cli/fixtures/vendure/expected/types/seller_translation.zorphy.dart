// dart format width=80
part of 'seller_translation.dart';

// ignore_for_file: type=lint
final class SellerTranslation
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const SellerTranslation.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.languageCode,
  });

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final LanguageCode languageCode;

  static const SellerTranslationLenses lenses = SellerTranslationLenses();

  static const ZorphySingleKeyDescriptor<SellerTranslation> descriptor =
      _SellerTranslationDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String languageCodePointer = '/languageCode';

  SellerTranslationCopyWith get copyWith => _SellerTranslationCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SellerTranslation &&
        this.id == other.id &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.languageCode == other.languageCode;
  }

  @override
  int get hashCode => Object.hashAll([id, createdAt, updatedAt, languageCode]);

  @override
  String toString() =>
      'SellerTranslation(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, languageCode: ${languageCode})';

  String get principalKey => id;

  static ZorphyBoundaryResult<SellerTranslation> fromWire(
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
      return BoundaryErr<SellerTranslation>(
        targetType: 'SellerTranslation',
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
          'id',
          'createdAt',
          'updatedAt',
          'languageCode',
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<SellerTranslation>(
        targetType: 'SellerTranslation',
        violations: violations,
      );
    }
    return BoundaryOk<SellerTranslation>(
      SellerTranslation.fromTrusted(
        id: _id!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        languageCode: _languageCode!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SellerTranslation',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['languageCode'] = this.languageCode.toWire();
    return map;
  }

  static ZorphyBoundaryResult<SellerTranslation> fromJson(
    Map<String, dynamic> json,
  ) {
    return SellerTranslation.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SellerTranslation].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SellerTranslation, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<SellerTranslation, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      createdAtPointer => ZorphyLens<SellerTranslation, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      updatedAtPointer => ZorphyLens<SellerTranslation, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      languageCodePointer => ZorphyLens<SellerTranslation, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      _ => null,
    };
  }
}

abstract interface class SellerTranslationCopyWith {
  SellerTranslation call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    LanguageCode? languageCode,
  });
}

final class _SellerTranslationCopyWith implements SellerTranslationCopyWith {
  const _SellerTranslationCopyWith(this._value);

  final SellerTranslation _value;

  @override
  SellerTranslation call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? languageCode,
  }) {
    _value;
    return SellerTranslation.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
    );
  }
}

final class SellerTranslationPatch implements ZorphyPatch<SellerTranslation> {
  SellerTranslationPatch({
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
    PatchValue<LanguageCode> languageCode = const PatchValue.unchanged(),
  }) : id = id,
       createdAt = createdAt,
       updatedAt = updatedAt,
       languageCode = languageCode;

  final PatchValue<String> id;

  final PatchValue<DateTime> createdAt;

  final PatchValue<DateTime> updatedAt;

  final PatchValue<LanguageCode> languageCode;

  SellerTranslationPatch withId(String value) {
    return SellerTranslationPatch(
      id: PatchValue.set(value),
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      languageCode: this.languageCode,
    );
  }

  SellerTranslationPatch withCreatedAt(DateTime value) {
    return SellerTranslationPatch(
      id: this.id,
      createdAt: PatchValue.set(value),
      updatedAt: this.updatedAt,
      languageCode: this.languageCode,
    );
  }

  SellerTranslationPatch withUpdatedAt(DateTime value) {
    return SellerTranslationPatch(
      id: this.id,
      createdAt: this.createdAt,
      updatedAt: PatchValue.set(value),
      languageCode: this.languageCode,
    );
  }

  SellerTranslationPatch withLanguageCode(LanguageCode value) {
    return SellerTranslationPatch(
      id: this.id,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      languageCode: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return id.isUnchanged &&
        createdAt.isUnchanged &&
        updatedAt.isUnchanged &&
        languageCode.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? SellerTranslation.idPointer
            : '${SellerTranslation.idPointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? SellerTranslation.createdAtPointer
            : '${SellerTranslation.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? SellerTranslation.updatedAtPointer
            : '${SellerTranslation.updatedAtPointer}$pointer',
      );
    }
    for (final pointer in this.languageCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? SellerTranslation.languageCodePointer
            : '${SellerTranslation.languageCodePointer}$pointer',
      );
    }
    return paths;
  }

  @override
  SellerTranslation apply(covariant SellerTranslation target) {
    if (isEmpty) return target;
    return target.copyWith(
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
      languageCode: this.languageCode.isUnchanged
          ? target.languageCode
          : this.languageCode.valueOrNull,
    );
  }

  @override
  SellerTranslationPatch compose(ZorphyPatch<SellerTranslation> next) {
    if (next.isEmpty) return this;
    if (next is! SellerTranslationPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'SellerTranslationPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return SellerTranslationPatch(
      id: next.id.isUnchanged ? this.id : next.id,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
      languageCode: next.languageCode.isUnchanged
          ? this.languageCode
          : next.languageCode,
    );
  }

  @override
  SellerTranslationPatch invert(SellerTranslation before) {
    return SellerTranslationPatch(
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
      languageCode: this.languageCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.languageCode),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    if (this.languageCode.isSet)
      wire['languageCode'] = this.languageCode.valueOrNull == null
          ? null
          : EnumName(this.languageCode.valueOrNull!).name;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'SellerTranslation',
      'patchKind': 'SellerTranslation',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static SellerTranslationPatch diff(
    SellerTranslation previous,
    SellerTranslation next,
  ) {
    if (identical(previous, next)) return SellerTranslationPatch();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_languageCode = previous.languageCode != next.languageCode
        ? PatchValue<LanguageCode>.set(next.languageCode)
        : const PatchValue<LanguageCode>.unchanged();
    return SellerTranslationPatch(
      id: patch_id,
      createdAt: patch_createdAt,
      updatedAt: patch_updatedAt,
      languageCode: patch_languageCode,
    );
  }

  static ZorphyBoundaryResult<SellerTranslationPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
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
    if (violations.isNotEmpty) {
      return BoundaryErr<SellerTranslationPatch>(
        targetType: 'SellerTranslationPatch',
        violations: violations,
      );
    }
    return BoundaryOk<SellerTranslationPatch>(
      SellerTranslationPatch(
        id: idValue ?? const PatchValue<String>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
        languageCode:
            languageCodeValue ?? const PatchValue<LanguageCode>.unchanged(),
      ),
    );
  }
}

class SellerTranslationMockData {
  SellerTranslationMockData._();

  static SellerTranslation single({int seed = 0, int depth = 0}) {
    return SellerTranslation.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
    );
  }

  static SellerTranslation? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SellerTranslation> list({int count = 10}) {
    return List<SellerTranslation>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static SellerTranslationPatch samplePatch() {
    var patch = SellerTranslationPatch();
    patch = patch.withId('id-${0}');
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    patch = patch.withLanguageCode(
      LanguageCode.values[0 % LanguageCode.values.length],
    );
    return patch;
  }
}

class SellerTranslationWireFixtures {
  SellerTranslationWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SellerTranslationMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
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

/// Typed lenses over [SellerTranslation] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SellerTranslation.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SellerTranslationLenses {
  const SellerTranslationLenses();

  ZorphyLens<SellerTranslation, String> get id =>
      const ZorphyLens<SellerTranslation, String>(
        path: SellerTranslation.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(SellerTranslation root) => root.id;

  static SellerTranslation _setId(SellerTranslation root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<SellerTranslation, DateTime> get createdAt =>
      const ZorphyLens<SellerTranslation, DateTime>(
        path: SellerTranslation.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(SellerTranslation root) => root.createdAt;

  static SellerTranslation _setCreatedAt(
    SellerTranslation root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<SellerTranslation, DateTime> get updatedAt =>
      const ZorphyLens<SellerTranslation, DateTime>(
        path: SellerTranslation.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(SellerTranslation root) => root.updatedAt;

  static SellerTranslation _setUpdatedAt(
    SellerTranslation root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<SellerTranslation, LanguageCode> get languageCode =>
      const ZorphyLens<SellerTranslation, LanguageCode>(
        path: SellerTranslation.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(SellerTranslation root) =>
      root.languageCode;

  static SellerTranslation _setLanguageCode(
    SellerTranslation root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);
}

/// Typed field descriptors over [SellerTranslation] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SellerTranslationFields.all`.
abstract final class SellerTranslationFields {
  static const ZorphyField<SellerTranslation, String> id =
      ZorphyField<SellerTranslation, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: SellerTranslation.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<SellerTranslation, DateTime> createdAt =
      ZorphyField<SellerTranslation, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: SellerTranslation.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<SellerTranslation, DateTime> updatedAt =
      ZorphyField<SellerTranslation, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: SellerTranslation.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<SellerTranslation, LanguageCode> languageCode =
      ZorphyField<SellerTranslation, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: SellerTranslation.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static final List<ZorphyField<SellerTranslation, Object?>> all =
      List.unmodifiable([
        id.asObject,
        createdAt.asObject,
        updatedAt.asObject,
        languageCode.asObject,
      ]);

  static String _getId(SellerTranslation root) => root.id;

  static SellerTranslation _setId(SellerTranslation root, String value) =>
      root.copyWith(id: value);

  static DateTime _getCreatedAt(SellerTranslation root) => root.createdAt;

  static SellerTranslation _setCreatedAt(
    SellerTranslation root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(SellerTranslation root) => root.updatedAt;

  static SellerTranslation _setUpdatedAt(
    SellerTranslation root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static LanguageCode _getLanguageCode(SellerTranslation root) =>
      root.languageCode;

  static SellerTranslation _setLanguageCode(
    SellerTranslation root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);
}

/// The reflection-free descriptor for [SellerTranslation] (issue #251).
final class _SellerTranslationDescriptor
    implements
        ZorphySingleKeyDescriptor<SellerTranslation>,
        ZorphyPatchWireDecodable<SellerTranslation>,
        ZorphyKeyMapDigestible<SellerTranslation>,
        ZorphySingleKeyDigestible<SellerTranslation> {
  const _SellerTranslationDescriptor._();

  static final List<ZorphyDescriptorField<SellerTranslation, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SellerTranslation, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<SellerTranslation, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<SellerTranslation, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<SellerTranslation, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SellerTranslation.idPointer,
    SellerTranslation.createdAtPointer,
    SellerTranslation.updatedAtPointer,
    SellerTranslation.languageCodePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SellerTranslation.idPointer,
    SellerTranslation.createdAtPointer,
    SellerTranslation.updatedAtPointer,
    SellerTranslation.languageCodePointer,
  ];

  String get typeName {
    return 'SellerTranslation';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<SellerTranslation, Object?>>
  get principalKeyFields {
    return [
      ZorphyDescriptorField<SellerTranslation, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<SellerTranslation, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(SellerTranslation entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(SellerTranslation entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'SellerTranslation',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(SellerTranslation entity) {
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

  Object? keyComponent(SellerTranslation entity, String field) {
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
          path: SellerTranslation.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'SellerTranslation',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<SellerTranslation, Object?>> get fields {
    return [
      ZorphyDescriptorField<SellerTranslation, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<SellerTranslation, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<SellerTranslation, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<SellerTranslation, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
    ];
  }

  List<ZorphyIndex<SellerTranslation>> get indexes {
    return const <ZorphyIndex<SellerTranslation>>[];
  }

  ZorphyPatch<SellerTranslation> diff(
    SellerTranslation previous,
    SellerTranslation next,
  ) {
    return SellerTranslationPatch.diff(previous, next);
  }

  SellerTranslation applyPatch(
    SellerTranslation entity,
    ZorphyPatch<SellerTranslation> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(SellerTranslation entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SellerTranslation> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SellerTranslation.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<SellerTranslation>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return SellerTranslationPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<SellerTranslation>>>(
          (value) => BoundaryOk<ZorphyPatch<SellerTranslation>>(value),
          (error) => BoundaryErr<ZorphyPatch<SellerTranslation>>(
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

  Object principalKeyOf(SellerTranslation entity) {
    return entity.id;
  }

  ZorphyDescriptorField<SellerTranslation, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<SellerTranslation> a,
    ZorphyPatch<SellerTranslation> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<SellerTranslation> composePatches(
    ZorphyPatch<SellerTranslation> base,
    ZorphyPatch<SellerTranslation> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<SellerTranslation, Object?>?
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
