// dart format width=80
part of 'date_operators.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class DateOperators
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const DateOperators.fromTrusted({
    this.after,
    this.before,
    this.between,
    this.eq,
    this.isNull,
  });

  final DateTime? after;

  final DateTime? before;

  final DateRange? between;

  final DateTime? eq;

  final bool? isNull;

  static const DateOperatorsLenses lenses = DateOperatorsLenses();

  static const ZorphyValueDescriptor<DateOperators> descriptor =
      _DateOperatorsDescriptor._();

  static const String afterPointer = '/after';

  static const String beforePointer = '/before';

  static const String betweenPointer = '/between';

  static const String eqPointer = '/eq';

  static const String isNullPointer = '/isNull';

  DateOperatorsCopyWith get copyWith => _DateOperatorsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DateOperators &&
        this.after == other.after &&
        this.before == other.before &&
        this.between == other.between &&
        this.eq == other.eq &&
        this.isNull == other.isNull;
  }

  @override
  int get hashCode => Object.hashAll([after, before, between, eq, isNull]);

  @override
  String toString() =>
      'DateOperators(after: ${after}, before: ${before}, between: ${between}, eq: ${eq}, isNull: ${isNull})';

  static ZorphyBoundaryResult<DateOperators> fromWire(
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
      return BoundaryErr<DateOperators>(
        targetType: 'DateOperators',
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
          'after',
          'before',
          'between',
          'eq',
          'isNull',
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
    final Object? raw_after = rawMap['after'];
    DateTime? _after;
    if (raw_after != null) {
      _after = _boundaryDateTime(raw_after, afterPointer, violations);
    }
    final Object? raw_before = rawMap['before'];
    DateTime? _before;
    if (raw_before != null) {
      _before = _boundaryDateTime(raw_before, beforePointer, violations);
    }
    final Object? raw_between = rawMap['between'];
    DateRange? _between;
    if (raw_between != null) {
      final map_between = _boundaryObject(
        raw_between,
        betweenPointer,
        violations,
      );
      if (map_between != null) {
        DateRange.fromWire(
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
    DateTime? _eq;
    if (raw_eq != null) {
      _eq = _boundaryDateTime(raw_eq, eqPointer, violations);
    }
    final Object? raw_isNull = rawMap['isNull'];
    bool? _isNull;
    if (raw_isNull != null) {
      _isNull = _boundaryAs<bool>(raw_isNull, isNullPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<DateOperators>(
        targetType: 'DateOperators',
        violations: violations,
      );
    }
    return BoundaryOk<DateOperators>(
      DateOperators.fromTrusted(
        after: _after,
        before: _before,
        between: _between,
        eq: _eq,
        isNull: _isNull,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding DateOperators',
      );
    }
    final map = <String, Object?>{};
    final _after = this.after;
    if (_after != null) {
      map['after'] = _after.toIso8601String();
    }
    final _before = this.before;
    if (_before != null) {
      map['before'] = _before.toIso8601String();
    }
    final _between = this.between;
    if (_between != null) {
      map['between'] = _between.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _eq = this.eq;
    if (_eq != null) {
      map['eq'] = _eq.toIso8601String();
    }
    final _isNull = this.isNull;
    if (_isNull != null) {
      map['isNull'] = _isNull;
    }
    return map;
  }

  static ZorphyBoundaryResult<DateOperators> fromJson(
    Map<String, dynamic> json,
  ) {
    return DateOperators.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [DateOperators].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<DateOperators, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      afterPointer => ZorphyLens<DateOperators, Object?>(
        path: afterPointer,
        get: (root) => root.after,
        set: (root, value) => root.copyWith(after: value as DateTime?),
      ),
      beforePointer => ZorphyLens<DateOperators, Object?>(
        path: beforePointer,
        get: (root) => root.before,
        set: (root, value) => root.copyWith(before: value as DateTime?),
      ),
      betweenPointer => ZorphyLens<DateOperators, Object?>(
        path: betweenPointer,
        get: (root) => root.between,
        set: (root, value) => root.copyWith(between: value as DateRange?),
      ),
      eqPointer => ZorphyLens<DateOperators, Object?>(
        path: eqPointer,
        get: (root) => root.eq,
        set: (root, value) => root.copyWith(eq: value as DateTime?),
      ),
      isNullPointer => ZorphyLens<DateOperators, Object?>(
        path: isNullPointer,
        get: (root) => root.isNull,
        set: (root, value) => root.copyWith(isNull: value as bool?),
      ),
      _ => null,
    };
  }
}

abstract interface class DateOperatorsCopyWith {
  DateOperators call({
    Object? after = _sentinel,
    Object? before = _sentinel,
    Object? between = _sentinel,
    Object? eq = _sentinel,
    Object? isNull = _sentinel,
  });
}

final class _DateOperatorsCopyWith implements DateOperatorsCopyWith {
  const _DateOperatorsCopyWith(this._value);

  final DateOperators _value;

  @override
  DateOperators call({
    Object? after = _sentinel,
    Object? before = _sentinel,
    Object? between = _sentinel,
    Object? eq = _sentinel,
    Object? isNull = _sentinel,
  }) {
    _value;
    return DateOperators.fromTrusted(
      after: _zorphyCopyWithIdentical(after, _sentinel)
          ? _value.after
          : after as DateTime?,
      before: _zorphyCopyWithIdentical(before, _sentinel)
          ? _value.before
          : before as DateTime?,
      between: _zorphyCopyWithIdentical(between, _sentinel)
          ? _value.between
          : between as DateRange?,
      eq: _zorphyCopyWithIdentical(eq, _sentinel) ? _value.eq : eq as DateTime?,
      isNull: _zorphyCopyWithIdentical(isNull, _sentinel)
          ? _value.isNull
          : isNull as bool?,
    );
  }
}

class DateOperatorsMockData {
  DateOperatorsMockData._();

  static DateOperators single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'DateOperatorsMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return DateOperators.fromTrusted(
      after: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 940)),
      before: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 407)),
      between: DateRangeMockData.maybeSingle(seed: seed, depth: depth + 1),
      eq: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 244)),
      isNull: (seed + 361) % 2 == 0,
    );
  }

  static DateOperators? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<DateOperators> list({int count = 10}) {
    return List<DateOperators>.generate(count, (index) => single(seed: index));
  }
}

class DateOperatorsWireFixtures {
  DateOperatorsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return DateOperatorsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['after'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..['before'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..['eq'] = 'not-a-datetime');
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

/// Typed lenses over [DateOperators] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `DateOperators.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DateOperatorsLenses {
  const DateOperatorsLenses();

  ZorphyLens<DateOperators, DateTime?> get after =>
      const ZorphyLens<DateOperators, DateTime?>(
        path: DateOperators.afterPointer,
        get: _getAfter,
        set: _setAfter,
      );

  static DateTime? _getAfter(DateOperators root) => root.after;

  static DateOperators _setAfter(DateOperators root, DateTime? value) =>
      root.copyWith(after: value);

  ZorphyLens<DateOperators, DateTime?> get before =>
      const ZorphyLens<DateOperators, DateTime?>(
        path: DateOperators.beforePointer,
        get: _getBefore,
        set: _setBefore,
      );

  static DateTime? _getBefore(DateOperators root) => root.before;

  static DateOperators _setBefore(DateOperators root, DateTime? value) =>
      root.copyWith(before: value);

  ZorphyLens<DateOperators, DateRange?> get between =>
      const ZorphyLens<DateOperators, DateRange?>(
        path: DateOperators.betweenPointer,
        get: _getBetween,
        set: _setBetween,
      );

  static DateRange? _getBetween(DateOperators root) => root.between;

  static DateOperators _setBetween(DateOperators root, DateRange? value) =>
      root.copyWith(between: value);

  ZorphyLens<DateOperators, DateTime?> get eq =>
      const ZorphyLens<DateOperators, DateTime?>(
        path: DateOperators.eqPointer,
        get: _getEq,
        set: _setEq,
      );

  static DateTime? _getEq(DateOperators root) => root.eq;

  static DateOperators _setEq(DateOperators root, DateTime? value) =>
      root.copyWith(eq: value);

  ZorphyLens<DateOperators, bool?> get isNull =>
      const ZorphyLens<DateOperators, bool?>(
        path: DateOperators.isNullPointer,
        get: _getIsNull,
        set: _setIsNull,
      );

  static bool? _getIsNull(DateOperators root) => root.isNull;

  static DateOperators _setIsNull(DateOperators root, bool? value) =>
      root.copyWith(isNull: value);
}

/// Typed field descriptors over [DateOperators] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DateOperatorsFields.all`.
abstract final class DateOperatorsFields {
  static const ZorphyField<DateOperators, DateTime?> after =
      ZorphyField<DateOperators, DateTime?>(
        name: 'after',
        jsonKey: 'after',
        pointer: DateOperators.afterPointer,
        get: _getAfter,
        set: _setAfter,
      );

  static const ZorphyField<DateOperators, DateTime?> before =
      ZorphyField<DateOperators, DateTime?>(
        name: 'before',
        jsonKey: 'before',
        pointer: DateOperators.beforePointer,
        get: _getBefore,
        set: _setBefore,
      );

  static const ZorphyField<DateOperators, DateRange?> between =
      ZorphyField<DateOperators, DateRange?>(
        name: 'between',
        jsonKey: 'between',
        pointer: DateOperators.betweenPointer,
        get: _getBetween,
        set: _setBetween,
      );

  static const ZorphyField<DateOperators, DateTime?> eq =
      ZorphyField<DateOperators, DateTime?>(
        name: 'eq',
        jsonKey: 'eq',
        pointer: DateOperators.eqPointer,
        get: _getEq,
        set: _setEq,
      );

  static const ZorphyField<DateOperators, bool?> isNull =
      ZorphyField<DateOperators, bool?>(
        name: 'isNull',
        jsonKey: 'isNull',
        pointer: DateOperators.isNullPointer,
        get: _getIsNull,
        set: _setIsNull,
      );

  static final List<ZorphyField<DateOperators, Object?>> all =
      List.unmodifiable([
        after.asObject,
        before.asObject,
        between.asObject,
        eq.asObject,
        isNull.asObject,
      ]);

  static DateTime? _getAfter(DateOperators root) => root.after;

  static DateOperators _setAfter(DateOperators root, DateTime? value) =>
      root.copyWith(after: value);

  static DateTime? _getBefore(DateOperators root) => root.before;

  static DateOperators _setBefore(DateOperators root, DateTime? value) =>
      root.copyWith(before: value);

  static DateRange? _getBetween(DateOperators root) => root.between;

  static DateOperators _setBetween(DateOperators root, DateRange? value) =>
      root.copyWith(between: value);

  static DateTime? _getEq(DateOperators root) => root.eq;

  static DateOperators _setEq(DateOperators root, DateTime? value) =>
      root.copyWith(eq: value);

  static bool? _getIsNull(DateOperators root) => root.isNull;

  static DateOperators _setIsNull(DateOperators root, bool? value) =>
      root.copyWith(isNull: value);
}

/// The reflection-free value descriptor for [DateOperators] (arrrrny/zorphy#1167).
final class _DateOperatorsDescriptor
    implements ZorphyValueDescriptor<DateOperators> {
  const _DateOperatorsDescriptor._();

  static final List<ZorphyDescriptorField<DateOperators, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<DateOperators, Object?>(
      'after',
      (entity) => entity.after,
      (entity, value) => entity.copyWith(after: value as DateTime?),
    )),
    (ZorphyDescriptorField<DateOperators, Object?>(
      'before',
      (entity) => entity.before,
      (entity, value) => entity.copyWith(before: value as DateTime?),
    )),
    (ZorphyDescriptorField<DateOperators, Object?>(
      'between',
      (entity) => entity.between,
      (entity, value) => entity.copyWith(between: value as DateRange?),
    )),
    (ZorphyDescriptorField<DateOperators, Object?>(
      'eq',
      (entity) => entity.eq,
      (entity, value) => entity.copyWith(eq: value as DateTime?),
    )),
    (ZorphyDescriptorField<DateOperators, Object?>(
      'isNull',
      (entity) => entity.isNull,
      (entity, value) => entity.copyWith(isNull: value as bool?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    DateOperators.afterPointer,
    DateOperators.beforePointer,
    DateOperators.betweenPointer,
    DateOperators.eqPointer,
    DateOperators.isNullPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    DateOperators.afterPointer,
    DateOperators.beforePointer,
    DateOperators.betweenPointer,
    DateOperators.eqPointer,
    DateOperators.isNullPointer,
  ];

  String get typeName {
    return 'DateOperators';
  }

  List<ZorphyDescriptorField<DateOperators, Object?>> get fields {
    return [
      ZorphyDescriptorField<DateOperators, Object?>(
        'after',
        (entity) => entity.after,
        (entity, value) => entity.copyWith(after: value as DateTime?),
      ),
      ZorphyDescriptorField<DateOperators, Object?>(
        'before',
        (entity) => entity.before,
        (entity, value) => entity.copyWith(before: value as DateTime?),
      ),
      ZorphyDescriptorField<DateOperators, Object?>(
        'between',
        (entity) => entity.between,
        (entity, value) => entity.copyWith(between: value as DateRange?),
      ),
      ZorphyDescriptorField<DateOperators, Object?>(
        'eq',
        (entity) => entity.eq,
        (entity, value) => entity.copyWith(eq: value as DateTime?),
      ),
      ZorphyDescriptorField<DateOperators, Object?>(
        'isNull',
        (entity) => entity.isNull,
        (entity, value) => entity.copyWith(isNull: value as bool?),
      ),
    ];
  }

  Map<String, Object?> toWire(DateOperators entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<DateOperators> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return DateOperators.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<DateOperators, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<DateOperators, Object?>? _descriptorByPointer(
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
