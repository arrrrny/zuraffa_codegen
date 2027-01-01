// dart format width=80
part of 'number_operators.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class NumberOperators
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const NumberOperators.fromTrusted({
    this.between,
    this.eq,
    this.gt,
    this.gte,
    this.isNull,
    this.lt,
    this.lte,
  });

  final NumberRange? between;

  final double? eq;

  final double? gt;

  final double? gte;

  final bool? isNull;

  final double? lt;

  final double? lte;

  static const NumberOperatorsLenses lenses = NumberOperatorsLenses();

  static const ZorphyValueDescriptor<NumberOperators> descriptor =
      _NumberOperatorsDescriptor._();

  static const String betweenPointer = '/between';

  static const String eqPointer = '/eq';

  static const String gtPointer = '/gt';

  static const String gtePointer = '/gte';

  static const String isNullPointer = '/isNull';

  static const String ltPointer = '/lt';

  static const String ltePointer = '/lte';

  NumberOperatorsCopyWith get copyWith => _NumberOperatorsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NumberOperators &&
        this.between == other.between &&
        this.eq == other.eq &&
        this.gt == other.gt &&
        this.gte == other.gte &&
        this.isNull == other.isNull &&
        this.lt == other.lt &&
        this.lte == other.lte;
  }

  @override
  int get hashCode => Object.hashAll([between, eq, gt, gte, isNull, lt, lte]);

  @override
  String toString() =>
      'NumberOperators(between: ${between}, eq: ${eq}, gt: ${gt}, gte: ${gte}, isNull: ${isNull}, lt: ${lt}, lte: ${lte})';

  static ZorphyBoundaryResult<NumberOperators> fromWire(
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
      return BoundaryErr<NumberOperators>(
        targetType: 'NumberOperators',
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
          'between',
          'eq',
          'gt',
          'gte',
          'isNull',
          'lt',
          'lte',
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
    final Object? raw_between = rawMap['between'];
    NumberRange? _between;
    if (raw_between != null) {
      final map_between = _boundaryObject(
        raw_between,
        betweenPointer,
        violations,
      );
      if (map_between != null) {
        NumberRange.fromWire(
          map_between,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _between = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, betweenPointer),
          ),
        );
      }
    }
    final Object? raw_eq = rawMap['eq'];
    double? _eq;
    if (raw_eq != null) {
      _eq = _boundaryDouble(raw_eq, eqPointer, violations);
    }
    final Object? raw_gt = rawMap['gt'];
    double? _gt;
    if (raw_gt != null) {
      _gt = _boundaryDouble(raw_gt, gtPointer, violations);
    }
    final Object? raw_gte = rawMap['gte'];
    double? _gte;
    if (raw_gte != null) {
      _gte = _boundaryDouble(raw_gte, gtePointer, violations);
    }
    final Object? raw_isNull = rawMap['isNull'];
    bool? _isNull;
    if (raw_isNull != null) {
      _isNull = _boundaryAs<bool>(raw_isNull, isNullPointer, violations);
    }
    final Object? raw_lt = rawMap['lt'];
    double? _lt;
    if (raw_lt != null) {
      _lt = _boundaryDouble(raw_lt, ltPointer, violations);
    }
    final Object? raw_lte = rawMap['lte'];
    double? _lte;
    if (raw_lte != null) {
      _lte = _boundaryDouble(raw_lte, ltePointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<NumberOperators>(
        targetType: 'NumberOperators',
        violations: violations,
      );
    }
    return BoundaryOk<NumberOperators>(
      NumberOperators.fromTrusted(
        between: _between,
        eq: _eq,
        gt: _gt,
        gte: _gte,
        isNull: _isNull,
        lt: _lt,
        lte: _lte,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding NumberOperators',
      );
    }
    final map = <String, Object?>{};
    final _between = this.between;
    if (_between != null) {
      map['between'] = _between.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _eq = this.eq;
    if (_eq != null) {
      map['eq'] = _eq;
    }
    final _gt = this.gt;
    if (_gt != null) {
      map['gt'] = _gt;
    }
    final _gte = this.gte;
    if (_gte != null) {
      map['gte'] = _gte;
    }
    final _isNull = this.isNull;
    if (_isNull != null) {
      map['isNull'] = _isNull;
    }
    final _lt = this.lt;
    if (_lt != null) {
      map['lt'] = _lt;
    }
    final _lte = this.lte;
    if (_lte != null) {
      map['lte'] = _lte;
    }
    return map;
  }

  static ZorphyBoundaryResult<NumberOperators> fromJson(
    Map<String, dynamic> json,
  ) {
    return NumberOperators.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [NumberOperators].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<NumberOperators, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      betweenPointer => ZorphyLens<NumberOperators, Object?>(
        path: betweenPointer,
        get: (root) => root.between,
        set: (root, value) => root.copyWith(between: value as NumberRange?),
      ),
      eqPointer => ZorphyLens<NumberOperators, Object?>(
        path: eqPointer,
        get: (root) => root.eq,
        set: (root, value) => root.copyWith(eq: value as double?),
      ),
      gtPointer => ZorphyLens<NumberOperators, Object?>(
        path: gtPointer,
        get: (root) => root.gt,
        set: (root, value) => root.copyWith(gt: value as double?),
      ),
      gtePointer => ZorphyLens<NumberOperators, Object?>(
        path: gtePointer,
        get: (root) => root.gte,
        set: (root, value) => root.copyWith(gte: value as double?),
      ),
      isNullPointer => ZorphyLens<NumberOperators, Object?>(
        path: isNullPointer,
        get: (root) => root.isNull,
        set: (root, value) => root.copyWith(isNull: value as bool?),
      ),
      ltPointer => ZorphyLens<NumberOperators, Object?>(
        path: ltPointer,
        get: (root) => root.lt,
        set: (root, value) => root.copyWith(lt: value as double?),
      ),
      ltePointer => ZorphyLens<NumberOperators, Object?>(
        path: ltePointer,
        get: (root) => root.lte,
        set: (root, value) => root.copyWith(lte: value as double?),
      ),
      _ => null,
    };
  }
}

abstract interface class NumberOperatorsCopyWith {
  NumberOperators call({
    Object? between = _sentinel,
    Object? eq = _sentinel,
    Object? gt = _sentinel,
    Object? gte = _sentinel,
    Object? isNull = _sentinel,
    Object? lt = _sentinel,
    Object? lte = _sentinel,
  });
}

final class _NumberOperatorsCopyWith implements NumberOperatorsCopyWith {
  const _NumberOperatorsCopyWith(this._value);

  final NumberOperators _value;

  @override
  NumberOperators call({
    Object? between = _sentinel,
    Object? eq = _sentinel,
    Object? gt = _sentinel,
    Object? gte = _sentinel,
    Object? isNull = _sentinel,
    Object? lt = _sentinel,
    Object? lte = _sentinel,
  }) {
    _value;
    return NumberOperators.fromTrusted(
      between: _zorphyCopyWithIdentical(between, _sentinel)
          ? _value.between
          : between as NumberRange?,
      eq: _zorphyCopyWithIdentical(eq, _sentinel) ? _value.eq : eq as double?,
      gt: _zorphyCopyWithIdentical(gt, _sentinel) ? _value.gt : gt as double?,
      gte: _zorphyCopyWithIdentical(gte, _sentinel)
          ? _value.gte
          : gte as double?,
      isNull: _zorphyCopyWithIdentical(isNull, _sentinel)
          ? _value.isNull
          : isNull as bool?,
      lt: _zorphyCopyWithIdentical(lt, _sentinel) ? _value.lt : lt as double?,
      lte: _zorphyCopyWithIdentical(lte, _sentinel)
          ? _value.lte
          : lte as double?,
    );
  }
}

class NumberOperatorsMockData {
  NumberOperatorsMockData._();

  static NumberOperators single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'NumberOperatorsMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return NumberOperators.fromTrusted(
      between: NumberRangeMockData.maybeSingle(seed: seed, depth: depth + 1),
      eq: (seed % 97 + 244).toDouble() + 0.5,
      gt: (seed % 97 + 309).toDouble() + 0.5,
      gte: (seed % 97 + 680).toDouble() + 0.5,
      isNull: (seed + 361) % 2 == 0,
      lt: (seed % 97 + 464).toDouble() + 0.5,
      lte: (seed % 97 + 485).toDouble() + 0.5,
    );
  }

  static NumberOperators? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<NumberOperators> list({int count = 10}) {
    return List<NumberOperators>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class NumberOperatorsWireFixtures {
  NumberOperatorsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return NumberOperatorsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['eq'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..['gt'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..['gte'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..['isNull'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['lt'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..['lte'] = 'not-a-number');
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

double? _boundaryDouble(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'double',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [NumberOperators] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `NumberOperators.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class NumberOperatorsLenses {
  const NumberOperatorsLenses();

  ZorphyLens<NumberOperators, NumberRange?> get between =>
      const ZorphyLens<NumberOperators, NumberRange?>(
        path: NumberOperators.betweenPointer,
        get: _getBetween,
        set: _setBetween,
      );

  static NumberRange? _getBetween(NumberOperators root) => root.between;

  static NumberOperators _setBetween(
    NumberOperators root,
    NumberRange? value,
  ) => root.copyWith(between: value);

  ZorphyLens<NumberOperators, double?> get eq =>
      const ZorphyLens<NumberOperators, double?>(
        path: NumberOperators.eqPointer,
        get: _getEq,
        set: _setEq,
      );

  static double? _getEq(NumberOperators root) => root.eq;

  static NumberOperators _setEq(NumberOperators root, double? value) =>
      root.copyWith(eq: value);

  ZorphyLens<NumberOperators, double?> get gt =>
      const ZorphyLens<NumberOperators, double?>(
        path: NumberOperators.gtPointer,
        get: _getGt,
        set: _setGt,
      );

  static double? _getGt(NumberOperators root) => root.gt;

  static NumberOperators _setGt(NumberOperators root, double? value) =>
      root.copyWith(gt: value);

  ZorphyLens<NumberOperators, double?> get gte =>
      const ZorphyLens<NumberOperators, double?>(
        path: NumberOperators.gtePointer,
        get: _getGte,
        set: _setGte,
      );

  static double? _getGte(NumberOperators root) => root.gte;

  static NumberOperators _setGte(NumberOperators root, double? value) =>
      root.copyWith(gte: value);

  ZorphyLens<NumberOperators, bool?> get isNull =>
      const ZorphyLens<NumberOperators, bool?>(
        path: NumberOperators.isNullPointer,
        get: _getIsNull,
        set: _setIsNull,
      );

  static bool? _getIsNull(NumberOperators root) => root.isNull;

  static NumberOperators _setIsNull(NumberOperators root, bool? value) =>
      root.copyWith(isNull: value);

  ZorphyLens<NumberOperators, double?> get lt =>
      const ZorphyLens<NumberOperators, double?>(
        path: NumberOperators.ltPointer,
        get: _getLt,
        set: _setLt,
      );

  static double? _getLt(NumberOperators root) => root.lt;

  static NumberOperators _setLt(NumberOperators root, double? value) =>
      root.copyWith(lt: value);

  ZorphyLens<NumberOperators, double?> get lte =>
      const ZorphyLens<NumberOperators, double?>(
        path: NumberOperators.ltePointer,
        get: _getLte,
        set: _setLte,
      );

  static double? _getLte(NumberOperators root) => root.lte;

  static NumberOperators _setLte(NumberOperators root, double? value) =>
      root.copyWith(lte: value);
}

/// Typed field descriptors over [NumberOperators] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `NumberOperatorsFields.all`.
abstract final class NumberOperatorsFields {
  static const ZorphyField<NumberOperators, NumberRange?> between =
      ZorphyField<NumberOperators, NumberRange?>(
        name: 'between',
        jsonKey: 'between',
        pointer: NumberOperators.betweenPointer,
        get: _getBetween,
        set: _setBetween,
      );

  static const ZorphyField<NumberOperators, double?> eq =
      ZorphyField<NumberOperators, double?>(
        name: 'eq',
        jsonKey: 'eq',
        pointer: NumberOperators.eqPointer,
        get: _getEq,
        set: _setEq,
      );

  static const ZorphyField<NumberOperators, double?> gt =
      ZorphyField<NumberOperators, double?>(
        name: 'gt',
        jsonKey: 'gt',
        pointer: NumberOperators.gtPointer,
        get: _getGt,
        set: _setGt,
      );

  static const ZorphyField<NumberOperators, double?> gte =
      ZorphyField<NumberOperators, double?>(
        name: 'gte',
        jsonKey: 'gte',
        pointer: NumberOperators.gtePointer,
        get: _getGte,
        set: _setGte,
      );

  static const ZorphyField<NumberOperators, bool?> isNull =
      ZorphyField<NumberOperators, bool?>(
        name: 'isNull',
        jsonKey: 'isNull',
        pointer: NumberOperators.isNullPointer,
        get: _getIsNull,
        set: _setIsNull,
      );

  static const ZorphyField<NumberOperators, double?> lt =
      ZorphyField<NumberOperators, double?>(
        name: 'lt',
        jsonKey: 'lt',
        pointer: NumberOperators.ltPointer,
        get: _getLt,
        set: _setLt,
      );

  static const ZorphyField<NumberOperators, double?> lte =
      ZorphyField<NumberOperators, double?>(
        name: 'lte',
        jsonKey: 'lte',
        pointer: NumberOperators.ltePointer,
        get: _getLte,
        set: _setLte,
      );

  static final List<ZorphyField<NumberOperators, Object?>> all =
      List.unmodifiable([
        between.asObject,
        eq.asObject,
        gt.asObject,
        gte.asObject,
        isNull.asObject,
        lt.asObject,
        lte.asObject,
      ]);

  static NumberRange? _getBetween(NumberOperators root) => root.between;

  static NumberOperators _setBetween(
    NumberOperators root,
    NumberRange? value,
  ) => root.copyWith(between: value);

  static double? _getEq(NumberOperators root) => root.eq;

  static NumberOperators _setEq(NumberOperators root, double? value) =>
      root.copyWith(eq: value);

  static double? _getGt(NumberOperators root) => root.gt;

  static NumberOperators _setGt(NumberOperators root, double? value) =>
      root.copyWith(gt: value);

  static double? _getGte(NumberOperators root) => root.gte;

  static NumberOperators _setGte(NumberOperators root, double? value) =>
      root.copyWith(gte: value);

  static bool? _getIsNull(NumberOperators root) => root.isNull;

  static NumberOperators _setIsNull(NumberOperators root, bool? value) =>
      root.copyWith(isNull: value);

  static double? _getLt(NumberOperators root) => root.lt;

  static NumberOperators _setLt(NumberOperators root, double? value) =>
      root.copyWith(lt: value);

  static double? _getLte(NumberOperators root) => root.lte;

  static NumberOperators _setLte(NumberOperators root, double? value) =>
      root.copyWith(lte: value);
}

/// The reflection-free value descriptor for [NumberOperators] (arrrrny/zorphy#1167).
final class _NumberOperatorsDescriptor
    implements ZorphyValueDescriptor<NumberOperators> {
  const _NumberOperatorsDescriptor._();

  static final List<ZorphyDescriptorField<NumberOperators, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<NumberOperators, Object?>(
      'between',
      (entity) => entity.between,
      (entity, value) => entity.copyWith(between: value as NumberRange?),
    )),
    (ZorphyDescriptorField<NumberOperators, Object?>(
      'eq',
      (entity) => entity.eq,
      (entity, value) => entity.copyWith(eq: value as double?),
    )),
    (ZorphyDescriptorField<NumberOperators, Object?>(
      'gt',
      (entity) => entity.gt,
      (entity, value) => entity.copyWith(gt: value as double?),
    )),
    (ZorphyDescriptorField<NumberOperators, Object?>(
      'gte',
      (entity) => entity.gte,
      (entity, value) => entity.copyWith(gte: value as double?),
    )),
    (ZorphyDescriptorField<NumberOperators, Object?>(
      'isNull',
      (entity) => entity.isNull,
      (entity, value) => entity.copyWith(isNull: value as bool?),
    )),
    (ZorphyDescriptorField<NumberOperators, Object?>(
      'lt',
      (entity) => entity.lt,
      (entity, value) => entity.copyWith(lt: value as double?),
    )),
    (ZorphyDescriptorField<NumberOperators, Object?>(
      'lte',
      (entity) => entity.lte,
      (entity, value) => entity.copyWith(lte: value as double?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    NumberOperators.betweenPointer,
    NumberOperators.eqPointer,
    NumberOperators.gtPointer,
    NumberOperators.gtePointer,
    NumberOperators.isNullPointer,
    NumberOperators.ltPointer,
    NumberOperators.ltePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    NumberOperators.betweenPointer,
    NumberOperators.eqPointer,
    NumberOperators.gtPointer,
    NumberOperators.gtePointer,
    NumberOperators.isNullPointer,
    NumberOperators.ltPointer,
    NumberOperators.ltePointer,
  ];

  String get typeName {
    return 'NumberOperators';
  }

  List<ZorphyDescriptorField<NumberOperators, Object?>> get fields {
    return [
      ZorphyDescriptorField<NumberOperators, Object?>(
        'between',
        (entity) => entity.between,
        (entity, value) => entity.copyWith(between: value as NumberRange?),
      ),
      ZorphyDescriptorField<NumberOperators, Object?>(
        'eq',
        (entity) => entity.eq,
        (entity, value) => entity.copyWith(eq: value as double?),
      ),
      ZorphyDescriptorField<NumberOperators, Object?>(
        'gt',
        (entity) => entity.gt,
        (entity, value) => entity.copyWith(gt: value as double?),
      ),
      ZorphyDescriptorField<NumberOperators, Object?>(
        'gte',
        (entity) => entity.gte,
        (entity, value) => entity.copyWith(gte: value as double?),
      ),
      ZorphyDescriptorField<NumberOperators, Object?>(
        'isNull',
        (entity) => entity.isNull,
        (entity, value) => entity.copyWith(isNull: value as bool?),
      ),
      ZorphyDescriptorField<NumberOperators, Object?>(
        'lt',
        (entity) => entity.lt,
        (entity, value) => entity.copyWith(lt: value as double?),
      ),
      ZorphyDescriptorField<NumberOperators, Object?>(
        'lte',
        (entity) => entity.lte,
        (entity, value) => entity.copyWith(lte: value as double?),
      ),
    ];
  }

  Map<String, Object?> toWire(NumberOperators entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<NumberOperators> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return NumberOperators.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<NumberOperators, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<NumberOperators, Object?>? _descriptorByPointer(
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
