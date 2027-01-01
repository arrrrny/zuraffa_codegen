// dart format width=80
part of 'authentication_method.dart';

// ignore_for_file: type=lint
final class AuthenticationMethod
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  const AuthenticationMethod.fromTrusted({
    required this.createdAt,
    required this.id,
    required this.strategy,
    required this.updatedAt,
  });

  final DateTime createdAt;

  final String id;

  final String strategy;

  final DateTime updatedAt;

  static const AuthenticationMethodLenses lenses = AuthenticationMethodLenses();

  static const ZorphySingleKeyDescriptor<AuthenticationMethod> descriptor =
      _AuthenticationMethodDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String idPointer = '/id';

  static const String strategyPointer = '/strategy';

  static const String updatedAtPointer = '/updatedAt';

  AuthenticationMethodCopyWith get copyWith =>
      _AuthenticationMethodCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthenticationMethod &&
        this.createdAt == other.createdAt &&
        this.id == other.id &&
        this.strategy == other.strategy &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([createdAt, id, strategy, updatedAt]);

  @override
  String toString() =>
      'AuthenticationMethod(createdAt: ${createdAt}, id: ${id}, strategy: ${strategy}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<AuthenticationMethod> fromWire(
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
      return BoundaryErr<AuthenticationMethod>(
        targetType: 'AuthenticationMethod',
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
          'strategy',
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
    final Object? raw_strategy = rawMap['strategy'];
    final String? _strategy = _boundaryAs<String>(
      raw_strategy,
      strategyPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<AuthenticationMethod>(
        targetType: 'AuthenticationMethod',
        violations: violations,
      );
    }
    return BoundaryOk<AuthenticationMethod>(
      AuthenticationMethod.fromTrusted(
        createdAt: _createdAt!,
        id: _id!,
        strategy: _strategy!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AuthenticationMethod',
      );
    }
    final map = <String, Object?>{};
    map['createdAt'] = this.createdAt.toIso8601String();
    map['id'] = this.id;
    map['strategy'] = this.strategy;
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<AuthenticationMethod> fromJson(
    Map<String, dynamic> json,
  ) {
    return AuthenticationMethod.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AuthenticationMethod].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AuthenticationMethod, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      createdAtPointer => ZorphyLens<AuthenticationMethod, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      idPointer => ZorphyLens<AuthenticationMethod, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      strategyPointer => ZorphyLens<AuthenticationMethod, Object?>(
        path: strategyPointer,
        get: (root) => root.strategy,
        set: (root, value) => root.copyWith(strategy: value as String),
      ),
      updatedAtPointer => ZorphyLens<AuthenticationMethod, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class AuthenticationMethodCopyWith {
  AuthenticationMethod call({
    DateTime? createdAt,
    String? id,
    String? strategy,
    DateTime? updatedAt,
  });
}

final class _AuthenticationMethodCopyWith
    implements AuthenticationMethodCopyWith {
  const _AuthenticationMethodCopyWith(this._value);

  final AuthenticationMethod _value;

  @override
  AuthenticationMethod call({
    Object? createdAt,
    Object? id,
    Object? strategy,
    Object? updatedAt,
  }) {
    _value;
    return AuthenticationMethod.fromTrusted(
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      id: id == null ? _value.id : id as String,
      strategy: strategy == null ? _value.strategy : strategy as String,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class AuthenticationMethodPatch
    implements ZorphyPatch<AuthenticationMethod> {
  AuthenticationMethodPatch({
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String> strategy = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : createdAt = createdAt,
       id = id,
       strategy = strategy,
       updatedAt = updatedAt;

  final PatchValue<DateTime> createdAt;

  final PatchValue<String> id;

  final PatchValue<String> strategy;

  final PatchValue<DateTime> updatedAt;

  AuthenticationMethodPatch withCreatedAt(DateTime value) {
    return AuthenticationMethodPatch(
      createdAt: PatchValue.set(value),
      id: this.id,
      strategy: this.strategy,
      updatedAt: this.updatedAt,
    );
  }

  AuthenticationMethodPatch withId(String value) {
    return AuthenticationMethodPatch(
      createdAt: this.createdAt,
      id: PatchValue.set(value),
      strategy: this.strategy,
      updatedAt: this.updatedAt,
    );
  }

  AuthenticationMethodPatch withStrategy(String value) {
    return AuthenticationMethodPatch(
      createdAt: this.createdAt,
      id: this.id,
      strategy: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  AuthenticationMethodPatch withUpdatedAt(DateTime value) {
    return AuthenticationMethodPatch(
      createdAt: this.createdAt,
      id: this.id,
      strategy: this.strategy,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return createdAt.isUnchanged &&
        id.isUnchanged &&
        strategy.isUnchanged &&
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
            ? AuthenticationMethod.createdAtPointer
            : '${AuthenticationMethod.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? AuthenticationMethod.idPointer
            : '${AuthenticationMethod.idPointer}$pointer',
      );
    }
    for (final pointer in this.strategy.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? AuthenticationMethod.strategyPointer
            : '${AuthenticationMethod.strategyPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? AuthenticationMethod.updatedAtPointer
            : '${AuthenticationMethod.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  AuthenticationMethod apply(covariant AuthenticationMethod target) {
    if (isEmpty) return target;
    return target.copyWith(
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      strategy: this.strategy.isUnchanged
          ? target.strategy
          : this.strategy.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  AuthenticationMethodPatch compose(ZorphyPatch<AuthenticationMethod> next) {
    if (next.isEmpty) return this;
    if (next is! AuthenticationMethodPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'AuthenticationMethodPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return AuthenticationMethodPatch(
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      id: next.id.isUnchanged ? this.id : next.id,
      strategy: next.strategy.isUnchanged ? this.strategy : next.strategy,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  AuthenticationMethodPatch invert(AuthenticationMethod before) {
    return AuthenticationMethodPatch(
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      strategy: this.strategy.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.strategy),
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
    if (this.strategy.isSet) wire['strategy'] = this.strategy.valueOrNull;
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'AuthenticationMethod',
      'patchKind': 'AuthenticationMethod',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static AuthenticationMethodPatch diff(
    AuthenticationMethod previous,
    AuthenticationMethod next,
  ) {
    if (identical(previous, next)) return AuthenticationMethodPatch();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_strategy = previous.strategy != next.strategy
        ? PatchValue<String>.set(next.strategy)
        : const PatchValue<String>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return AuthenticationMethodPatch(
      createdAt: patch_createdAt,
      id: patch_id,
      strategy: patch_strategy,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<AuthenticationMethodPatch> fromWire(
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
    PatchValue<String>? strategyValue;
    if (ops != null && ops.containsKey('strategy')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['strategy'],
        '$prefix/strategy',
        violations,
      );
      strategyValue = (() {
        final strategyDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/strategy',
          violations,
        );
        return strategyDecoded == null
            ? null
            : PatchValue<String>.set(strategyDecoded);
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
      return BoundaryErr<AuthenticationMethodPatch>(
        targetType: 'AuthenticationMethodPatch',
        violations: violations,
      );
    }
    return BoundaryOk<AuthenticationMethodPatch>(
      AuthenticationMethodPatch(
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        strategy: strategyValue ?? const PatchValue<String>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class AuthenticationMethodMockData {
  AuthenticationMethodMockData._();

  static AuthenticationMethod single({int seed = 0, int depth = 0}) {
    return AuthenticationMethod.fromTrusted(
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      id: 'id-${seed}',
      strategy: 'strategy-${seed}',
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static AuthenticationMethod? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AuthenticationMethod> list({int count = 10}) {
    return List<AuthenticationMethod>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static AuthenticationMethodPatch samplePatch() {
    var patch = AuthenticationMethodPatch();
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withId('id-${0}');
    patch = patch.withStrategy('strategy-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class AuthenticationMethodWireFixtures {
  AuthenticationMethodWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AuthenticationMethodMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('strategy'));
    maps.add(Map<String, Object?>.of(base)..['strategy'] = 12345);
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

/// Typed lenses over [AuthenticationMethod] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AuthenticationMethod.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AuthenticationMethodLenses {
  const AuthenticationMethodLenses();

  ZorphyLens<AuthenticationMethod, DateTime> get createdAt =>
      const ZorphyLens<AuthenticationMethod, DateTime>(
        path: AuthenticationMethod.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(AuthenticationMethod root) => root.createdAt;

  static AuthenticationMethod _setCreatedAt(
    AuthenticationMethod root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<AuthenticationMethod, String> get id =>
      const ZorphyLens<AuthenticationMethod, String>(
        path: AuthenticationMethod.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(AuthenticationMethod root) => root.id;

  static AuthenticationMethod _setId(AuthenticationMethod root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<AuthenticationMethod, String> get strategy =>
      const ZorphyLens<AuthenticationMethod, String>(
        path: AuthenticationMethod.strategyPointer,
        get: _getStrategy,
        set: _setStrategy,
      );

  static String _getStrategy(AuthenticationMethod root) => root.strategy;

  static AuthenticationMethod _setStrategy(
    AuthenticationMethod root,
    String value,
  ) => root.copyWith(strategy: value);

  ZorphyLens<AuthenticationMethod, DateTime> get updatedAt =>
      const ZorphyLens<AuthenticationMethod, DateTime>(
        path: AuthenticationMethod.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(AuthenticationMethod root) => root.updatedAt;

  static AuthenticationMethod _setUpdatedAt(
    AuthenticationMethod root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [AuthenticationMethod] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AuthenticationMethodFields.all`.
abstract final class AuthenticationMethodFields {
  static const ZorphyField<AuthenticationMethod, DateTime> createdAt =
      ZorphyField<AuthenticationMethod, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: AuthenticationMethod.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<AuthenticationMethod, String> id =
      ZorphyField<AuthenticationMethod, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: AuthenticationMethod.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<AuthenticationMethod, String> strategy =
      ZorphyField<AuthenticationMethod, String>(
        name: 'strategy',
        jsonKey: 'strategy',
        pointer: AuthenticationMethod.strategyPointer,
        get: _getStrategy,
        set: _setStrategy,
      );

  static const ZorphyField<AuthenticationMethod, DateTime> updatedAt =
      ZorphyField<AuthenticationMethod, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: AuthenticationMethod.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<AuthenticationMethod, Object?>> all =
      List.unmodifiable([
        createdAt.asObject,
        id.asObject,
        strategy.asObject,
        updatedAt.asObject,
      ]);

  static DateTime _getCreatedAt(AuthenticationMethod root) => root.createdAt;

  static AuthenticationMethod _setCreatedAt(
    AuthenticationMethod root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static String _getId(AuthenticationMethod root) => root.id;

  static AuthenticationMethod _setId(AuthenticationMethod root, String value) =>
      root.copyWith(id: value);

  static String _getStrategy(AuthenticationMethod root) => root.strategy;

  static AuthenticationMethod _setStrategy(
    AuthenticationMethod root,
    String value,
  ) => root.copyWith(strategy: value);

  static DateTime _getUpdatedAt(AuthenticationMethod root) => root.updatedAt;

  static AuthenticationMethod _setUpdatedAt(
    AuthenticationMethod root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [AuthenticationMethod] (issue #251).
final class _AuthenticationMethodDescriptor
    implements
        ZorphySingleKeyDescriptor<AuthenticationMethod>,
        ZorphyPatchWireDecodable<AuthenticationMethod>,
        ZorphyKeyMapDigestible<AuthenticationMethod>,
        ZorphySingleKeyDigestible<AuthenticationMethod> {
  const _AuthenticationMethodDescriptor._();

  static final List<ZorphyDescriptorField<AuthenticationMethod, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<AuthenticationMethod, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<AuthenticationMethod, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<AuthenticationMethod, Object?>(
      'strategy',
      (entity) => entity.strategy,
      (entity, value) => entity.copyWith(strategy: value as String),
    )),
    (ZorphyDescriptorField<AuthenticationMethod, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    AuthenticationMethod.createdAtPointer,
    AuthenticationMethod.idPointer,
    AuthenticationMethod.strategyPointer,
    AuthenticationMethod.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    AuthenticationMethod.createdAtPointer,
    AuthenticationMethod.idPointer,
    AuthenticationMethod.strategyPointer,
    AuthenticationMethod.updatedAtPointer,
  ];

  String get typeName {
    return 'AuthenticationMethod';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<AuthenticationMethod, Object?>>
  get principalKeyFields {
    return [
      ZorphyDescriptorField<AuthenticationMethod, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<AuthenticationMethod, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(AuthenticationMethod entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(AuthenticationMethod entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'AuthenticationMethod',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(AuthenticationMethod entity) {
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

  Object? keyComponent(AuthenticationMethod entity, String field) {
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
          path: AuthenticationMethod.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'AuthenticationMethod',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<AuthenticationMethod, Object?>> get fields {
    return [
      ZorphyDescriptorField<AuthenticationMethod, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<AuthenticationMethod, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<AuthenticationMethod, Object?>(
        'strategy',
        (entity) => entity.strategy,
        (entity, value) => entity.copyWith(strategy: value as String),
      ),
      ZorphyDescriptorField<AuthenticationMethod, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<AuthenticationMethod>> get indexes {
    return const <ZorphyIndex<AuthenticationMethod>>[];
  }

  ZorphyPatch<AuthenticationMethod> diff(
    AuthenticationMethod previous,
    AuthenticationMethod next,
  ) {
    return AuthenticationMethodPatch.diff(previous, next);
  }

  AuthenticationMethod applyPatch(
    AuthenticationMethod entity,
    ZorphyPatch<AuthenticationMethod> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(AuthenticationMethod entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AuthenticationMethod> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AuthenticationMethod.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<AuthenticationMethod>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return AuthenticationMethodPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<AuthenticationMethod>>>(
          (value) => BoundaryOk<ZorphyPatch<AuthenticationMethod>>(value),
          (error) => BoundaryErr<ZorphyPatch<AuthenticationMethod>>(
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

  Object principalKeyOf(AuthenticationMethod entity) {
    return entity.id;
  }

  ZorphyDescriptorField<AuthenticationMethod, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<AuthenticationMethod> a,
    ZorphyPatch<AuthenticationMethod> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<AuthenticationMethod> composePatches(
    ZorphyPatch<AuthenticationMethod> base,
    ZorphyPatch<AuthenticationMethod> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<AuthenticationMethod, Object?>?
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
