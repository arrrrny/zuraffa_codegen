// dart format width=80
part of 'boolean_operators.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class BooleanOperators
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const BooleanOperators.fromTrusted({this.eq, this.isNull});

  final bool? eq;

  final bool? isNull;

  static const BooleanOperatorsLenses lenses = BooleanOperatorsLenses();

  static const ZorphyValueDescriptor<BooleanOperators> descriptor =
      _BooleanOperatorsDescriptor._();

  static const String eqPointer = '/eq';

  static const String isNullPointer = '/isNull';

  BooleanOperatorsCopyWith get copyWith => _BooleanOperatorsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BooleanOperators &&
        this.eq == other.eq &&
        this.isNull == other.isNull;
  }

  @override
  int get hashCode => Object.hashAll([eq, isNull]);

  @override
  String toString() => 'BooleanOperators(eq: ${eq}, isNull: ${isNull})';

  static ZorphyBoundaryResult<BooleanOperators> fromWire(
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
      return BoundaryErr<BooleanOperators>(
        targetType: 'BooleanOperators',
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
        if (!<String>{'eq', 'isNull'}.contains(key)) {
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
    final Object? raw_eq = rawMap['eq'];
    bool? _eq;
    if (raw_eq != null) {
      _eq = _boundaryAs<bool>(raw_eq, eqPointer, violations);
    }
    final Object? raw_isNull = rawMap['isNull'];
    bool? _isNull;
    if (raw_isNull != null) {
      _isNull = _boundaryAs<bool>(raw_isNull, isNullPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<BooleanOperators>(
        targetType: 'BooleanOperators',
        violations: violations,
      );
    }
    return BoundaryOk<BooleanOperators>(
      BooleanOperators.fromTrusted(eq: _eq, isNull: _isNull),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding BooleanOperators',
      );
    }
    final map = <String, Object?>{};
    final _eq = this.eq;
    if (_eq != null) {
      map['eq'] = _eq;
    }
    final _isNull = this.isNull;
    if (_isNull != null) {
      map['isNull'] = _isNull;
    }
    return map;
  }

  static ZorphyBoundaryResult<BooleanOperators> fromJson(
    Map<String, dynamic> json,
  ) {
    return BooleanOperators.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [BooleanOperators].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<BooleanOperators, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      eqPointer => ZorphyLens<BooleanOperators, Object?>(
        path: eqPointer,
        get: (root) => root.eq,
        set: (root, value) => root.copyWith(eq: value as bool?),
      ),
      isNullPointer => ZorphyLens<BooleanOperators, Object?>(
        path: isNullPointer,
        get: (root) => root.isNull,
        set: (root, value) => root.copyWith(isNull: value as bool?),
      ),
      _ => null,
    };
  }
}

abstract interface class BooleanOperatorsCopyWith {
  BooleanOperators call({Object? eq = _sentinel, Object? isNull = _sentinel});
}

final class _BooleanOperatorsCopyWith implements BooleanOperatorsCopyWith {
  const _BooleanOperatorsCopyWith(this._value);

  final BooleanOperators _value;

  @override
  BooleanOperators call({Object? eq = _sentinel, Object? isNull = _sentinel}) {
    _value;
    return BooleanOperators.fromTrusted(
      eq: _zorphyCopyWithIdentical(eq, _sentinel) ? _value.eq : eq as bool?,
      isNull: _zorphyCopyWithIdentical(isNull, _sentinel)
          ? _value.isNull
          : isNull as bool?,
    );
  }
}

class BooleanOperatorsMockData {
  BooleanOperatorsMockData._();

  static BooleanOperators single({int seed = 0, int depth = 0}) {
    return BooleanOperators.fromTrusted(
      eq: seed.isEven,
      isNull: (seed + 361) % 2 == 0,
    );
  }

  static BooleanOperators? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<BooleanOperators> list({int count = 10}) {
    return List<BooleanOperators>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class BooleanOperatorsWireFixtures {
  BooleanOperatorsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return BooleanOperatorsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['eq'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['isNull'] = 'not-a-bool');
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

/// Typed lenses over [BooleanOperators] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `BooleanOperators.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class BooleanOperatorsLenses {
  const BooleanOperatorsLenses();

  ZorphyLens<BooleanOperators, bool?> get eq =>
      const ZorphyLens<BooleanOperators, bool?>(
        path: BooleanOperators.eqPointer,
        get: _getEq,
        set: _setEq,
      );

  static bool? _getEq(BooleanOperators root) => root.eq;

  static BooleanOperators _setEq(BooleanOperators root, bool? value) =>
      root.copyWith(eq: value);

  ZorphyLens<BooleanOperators, bool?> get isNull =>
      const ZorphyLens<BooleanOperators, bool?>(
        path: BooleanOperators.isNullPointer,
        get: _getIsNull,
        set: _setIsNull,
      );

  static bool? _getIsNull(BooleanOperators root) => root.isNull;

  static BooleanOperators _setIsNull(BooleanOperators root, bool? value) =>
      root.copyWith(isNull: value);
}

/// Typed field descriptors over [BooleanOperators] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `BooleanOperatorsFields.all`.
abstract final class BooleanOperatorsFields {
  static const ZorphyField<BooleanOperators, bool?> eq =
      ZorphyField<BooleanOperators, bool?>(
        name: 'eq',
        jsonKey: 'eq',
        pointer: BooleanOperators.eqPointer,
        get: _getEq,
        set: _setEq,
      );

  static const ZorphyField<BooleanOperators, bool?> isNull =
      ZorphyField<BooleanOperators, bool?>(
        name: 'isNull',
        jsonKey: 'isNull',
        pointer: BooleanOperators.isNullPointer,
        get: _getIsNull,
        set: _setIsNull,
      );

  static final List<ZorphyField<BooleanOperators, Object?>> all =
      List.unmodifiable([eq.asObject, isNull.asObject]);

  static bool? _getEq(BooleanOperators root) => root.eq;

  static BooleanOperators _setEq(BooleanOperators root, bool? value) =>
      root.copyWith(eq: value);

  static bool? _getIsNull(BooleanOperators root) => root.isNull;

  static BooleanOperators _setIsNull(BooleanOperators root, bool? value) =>
      root.copyWith(isNull: value);
}

/// The reflection-free value descriptor for [BooleanOperators] (arrrrny/zorphy#1167).
final class _BooleanOperatorsDescriptor
    implements ZorphyValueDescriptor<BooleanOperators> {
  const _BooleanOperatorsDescriptor._();

  static final List<ZorphyDescriptorField<BooleanOperators, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<BooleanOperators, Object?>(
      'eq',
      (entity) => entity.eq,
      (entity, value) => entity.copyWith(eq: value as bool?),
    )),
    (ZorphyDescriptorField<BooleanOperators, Object?>(
      'isNull',
      (entity) => entity.isNull,
      (entity, value) => entity.copyWith(isNull: value as bool?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    BooleanOperators.eqPointer,
    BooleanOperators.isNullPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    BooleanOperators.eqPointer,
    BooleanOperators.isNullPointer,
  ];

  String get typeName {
    return 'BooleanOperators';
  }

  List<ZorphyDescriptorField<BooleanOperators, Object?>> get fields {
    return [
      ZorphyDescriptorField<BooleanOperators, Object?>(
        'eq',
        (entity) => entity.eq,
        (entity, value) => entity.copyWith(eq: value as bool?),
      ),
      ZorphyDescriptorField<BooleanOperators, Object?>(
        'isNull',
        (entity) => entity.isNull,
        (entity, value) => entity.copyWith(isNull: value as bool?),
      ),
    ];
  }

  Map<String, Object?> toWire(BooleanOperators entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<BooleanOperators> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return BooleanOperators.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<BooleanOperators, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<BooleanOperators, Object?>? _descriptorByPointer(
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
