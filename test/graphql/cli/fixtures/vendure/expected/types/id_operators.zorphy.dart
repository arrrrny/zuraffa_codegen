// dart format width=80
part of 'id_operators.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class IDOperators implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  IDOperators.fromTrusted({
    this.eq,
    List<String>? in$,
    this.isNull,
    this.notEq,
    List<String>? notIn,
  }) : in$ = in$ == null ? null : List<String>.unmodifiable(in$),
       notIn = notIn == null ? null : List<String>.unmodifiable(notIn);

  final String? eq;

  final List<String>? in$;

  final bool? isNull;

  final String? notEq;

  final List<String>? notIn;

  static const IDOperatorsLenses lenses = IDOperatorsLenses();

  static const ZorphyValueDescriptor<IDOperators> descriptor =
      _IDOperatorsDescriptor._();

  static const String eqPointer = '/eq';

  static const String in$Pointer = '/in';

  static const String isNullPointer = '/isNull';

  static const String notEqPointer = '/notEq';

  static const String notInPointer = '/notIn';

  IDOperatorsCopyWith get copyWith => _IDOperatorsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is IDOperators &&
        this.eq == other.eq &&
        ZorphyCollections.equals(this.in$, other.in$) &&
        this.isNull == other.isNull &&
        this.notEq == other.notEq &&
        ZorphyCollections.equals(this.notIn, other.notIn);
  }

  @override
  int get hashCode => Object.hashAll([
    eq,
    ZorphyCollections.hash(in$),
    isNull,
    notEq,
    ZorphyCollections.hash(notIn),
  ]);

  @override
  String toString() =>
      'IDOperators(eq: ${eq}, in\$: ${in$}, isNull: ${isNull}, notEq: ${notEq}, notIn: ${notIn})';

  static ZorphyBoundaryResult<IDOperators> fromWire(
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
      return BoundaryErr<IDOperators>(
        targetType: 'IDOperators',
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
        if (!<String>{'eq', 'in', 'isNull', 'notEq', 'notIn'}.contains(key)) {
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
    String? _eq;
    if (raw_eq != null) {
      _eq = _boundaryAs<String>(raw_eq, eqPointer, violations);
    }
    final Object? raw_in$ = rawMap['in'];
    List<String>? _in$;
    if (raw_in$ != null) {
      final list_in$ = _boundaryList(raw_in$, in$Pointer, violations);
      if (list_in$ != null) {
        final decoded_in$ = <String>[];
        for (var i = 0; i < list_in$.length; i++) {
          final path_in$ = in$Pointer + '[$i]';
          final element_in$ = _boundaryAs<String>(
            list_in$[i],
            path_in$,
            violations,
          );
          if (element_in$ != null) {
            decoded_in$.add(element_in$);
          }
        }
        _in$ = decoded_in$;
      }
    }
    final Object? raw_isNull = rawMap['isNull'];
    bool? _isNull;
    if (raw_isNull != null) {
      _isNull = _boundaryAs<bool>(raw_isNull, isNullPointer, violations);
    }
    final Object? raw_notEq = rawMap['notEq'];
    String? _notEq;
    if (raw_notEq != null) {
      _notEq = _boundaryAs<String>(raw_notEq, notEqPointer, violations);
    }
    final Object? raw_notIn = rawMap['notIn'];
    List<String>? _notIn;
    if (raw_notIn != null) {
      final list_notIn = _boundaryList(raw_notIn, notInPointer, violations);
      if (list_notIn != null) {
        final decoded_notIn = <String>[];
        for (var i = 0; i < list_notIn.length; i++) {
          final path_notIn = notInPointer + '[$i]';
          final element_notIn = _boundaryAs<String>(
            list_notIn[i],
            path_notIn,
            violations,
          );
          if (element_notIn != null) {
            decoded_notIn.add(element_notIn);
          }
        }
        _notIn = decoded_notIn;
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<IDOperators>(
        targetType: 'IDOperators',
        violations: violations,
      );
    }
    return BoundaryOk<IDOperators>(
      IDOperators.fromTrusted(
        eq: _eq,
        in$: _in$,
        isNull: _isNull,
        notEq: _notEq,
        notIn: _notIn,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding IDOperators',
      );
    }
    final map = <String, Object?>{};
    final _eq = this.eq;
    if (_eq != null) {
      map['eq'] = _eq;
    }
    final _in$ = this.in$;
    if (_in$ != null) {
      map['in'] = _in$;
    }
    final _isNull = this.isNull;
    if (_isNull != null) {
      map['isNull'] = _isNull;
    }
    final _notEq = this.notEq;
    if (_notEq != null) {
      map['notEq'] = _notEq;
    }
    final _notIn = this.notIn;
    if (_notIn != null) {
      map['notIn'] = _notIn;
    }
    return map;
  }

  static ZorphyBoundaryResult<IDOperators> fromJson(Map<String, dynamic> json) {
    return IDOperators.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [IDOperators].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<IDOperators, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      eqPointer => ZorphyLens<IDOperators, Object?>(
        path: eqPointer,
        get: (root) => root.eq,
        set: (root, value) => root.copyWith(eq: value as String?),
      ),
      in$Pointer => ZorphyLens<IDOperators, Object?>(
        path: in$Pointer,
        get: (root) => root.in$,
        set: (root, value) => root.copyWith(in$: value as List<String>?),
      ),
      isNullPointer => ZorphyLens<IDOperators, Object?>(
        path: isNullPointer,
        get: (root) => root.isNull,
        set: (root, value) => root.copyWith(isNull: value as bool?),
      ),
      notEqPointer => ZorphyLens<IDOperators, Object?>(
        path: notEqPointer,
        get: (root) => root.notEq,
        set: (root, value) => root.copyWith(notEq: value as String?),
      ),
      notInPointer => ZorphyLens<IDOperators, Object?>(
        path: notInPointer,
        get: (root) => root.notIn,
        set: (root, value) => root.copyWith(notIn: value as List<String>?),
      ),
      _ => null,
    };
  }
}

abstract interface class IDOperatorsCopyWith {
  IDOperators call({
    Object? eq = _sentinel,
    Object? in$ = _sentinel,
    Object? isNull = _sentinel,
    Object? notEq = _sentinel,
    Object? notIn = _sentinel,
  });
}

final class _IDOperatorsCopyWith implements IDOperatorsCopyWith {
  const _IDOperatorsCopyWith(this._value);

  final IDOperators _value;

  @override
  IDOperators call({
    Object? eq = _sentinel,
    Object? in$ = _sentinel,
    Object? isNull = _sentinel,
    Object? notEq = _sentinel,
    Object? notIn = _sentinel,
  }) {
    _value;
    return IDOperators.fromTrusted(
      eq: _zorphyCopyWithIdentical(eq, _sentinel) ? _value.eq : eq as String?,
      in$: _zorphyCopyWithIdentical(in$, _sentinel)
          ? _value.in$
          : in$ as List<String>?,
      isNull: _zorphyCopyWithIdentical(isNull, _sentinel)
          ? _value.isNull
          : isNull as bool?,
      notEq: _zorphyCopyWithIdentical(notEq, _sentinel)
          ? _value.notEq
          : notEq as String?,
      notIn: _zorphyCopyWithIdentical(notIn, _sentinel)
          ? _value.notIn
          : notIn as List<String>?,
    );
  }
}

class IDOperatorsMockData {
  IDOperatorsMockData._();

  static IDOperators single({int seed = 0, int depth = 0}) {
    return IDOperators.fromTrusted(
      eq: 'eq-${seed}',
      in$: ['in--${seed}'],
      isNull: (seed + 361) % 2 == 0,
      notEq: 'noteq-${seed}',
      notIn: ['notin-${seed}'],
    );
  }

  static IDOperators? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<IDOperators> list({int count = 10}) {
    return List<IDOperators>.generate(count, (index) => single(seed: index));
  }
}

class IDOperatorsWireFixtures {
  IDOperatorsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return IDOperatorsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['eq'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['in'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['isNull'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['notEq'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['notIn'] = 'not-a-list');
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

List<Object?>? _boundaryList(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is List<Object?>) {
    return value;
  }
  if (value is List) {
    return List<Object?>.of(value);
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'List<Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [IDOperators] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `IDOperators.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class IDOperatorsLenses {
  const IDOperatorsLenses();

  ZorphyLens<IDOperators, String?> get eq =>
      const ZorphyLens<IDOperators, String?>(
        path: IDOperators.eqPointer,
        get: _getEq,
        set: _setEq,
      );

  static String? _getEq(IDOperators root) => root.eq;

  static IDOperators _setEq(IDOperators root, String? value) =>
      root.copyWith(eq: value);

  ZorphyLens<IDOperators, List<String>?> get in$ =>
      const ZorphyLens<IDOperators, List<String>?>(
        path: IDOperators.in$Pointer,
        get: _getIn$,
        set: _setIn$,
      );

  static List<String>? _getIn$(IDOperators root) => root.in$;

  static IDOperators _setIn$(IDOperators root, List<String>? value) =>
      root.copyWith(in$: value);

  ZorphyLens<IDOperators, bool?> get isNull =>
      const ZorphyLens<IDOperators, bool?>(
        path: IDOperators.isNullPointer,
        get: _getIsNull,
        set: _setIsNull,
      );

  static bool? _getIsNull(IDOperators root) => root.isNull;

  static IDOperators _setIsNull(IDOperators root, bool? value) =>
      root.copyWith(isNull: value);

  ZorphyLens<IDOperators, String?> get notEq =>
      const ZorphyLens<IDOperators, String?>(
        path: IDOperators.notEqPointer,
        get: _getNotEq,
        set: _setNotEq,
      );

  static String? _getNotEq(IDOperators root) => root.notEq;

  static IDOperators _setNotEq(IDOperators root, String? value) =>
      root.copyWith(notEq: value);

  ZorphyLens<IDOperators, List<String>?> get notIn =>
      const ZorphyLens<IDOperators, List<String>?>(
        path: IDOperators.notInPointer,
        get: _getNotIn,
        set: _setNotIn,
      );

  static List<String>? _getNotIn(IDOperators root) => root.notIn;

  static IDOperators _setNotIn(IDOperators root, List<String>? value) =>
      root.copyWith(notIn: value);
}

/// Typed field descriptors over [IDOperators] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `IDOperatorsFields.all`.
abstract final class IDOperatorsFields {
  static const ZorphyField<IDOperators, String?> eq =
      ZorphyField<IDOperators, String?>(
        name: 'eq',
        jsonKey: 'eq',
        pointer: IDOperators.eqPointer,
        get: _getEq,
        set: _setEq,
      );

  static const ZorphyField<IDOperators, List<String>?> in$ =
      ZorphyField<IDOperators, List<String>?>(
        name: 'in\$',
        jsonKey: 'in',
        pointer: IDOperators.in$Pointer,
        wireName: 'in',
        get: _getIn$,
        set: _setIn$,
      );

  static const ZorphyField<IDOperators, bool?> isNull =
      ZorphyField<IDOperators, bool?>(
        name: 'isNull',
        jsonKey: 'isNull',
        pointer: IDOperators.isNullPointer,
        get: _getIsNull,
        set: _setIsNull,
      );

  static const ZorphyField<IDOperators, String?> notEq =
      ZorphyField<IDOperators, String?>(
        name: 'notEq',
        jsonKey: 'notEq',
        pointer: IDOperators.notEqPointer,
        get: _getNotEq,
        set: _setNotEq,
      );

  static const ZorphyField<IDOperators, List<String>?> notIn =
      ZorphyField<IDOperators, List<String>?>(
        name: 'notIn',
        jsonKey: 'notIn',
        pointer: IDOperators.notInPointer,
        get: _getNotIn,
        set: _setNotIn,
      );

  static final List<ZorphyField<IDOperators, Object?>> all = List.unmodifiable([
    eq.asObject,
    in$.asObject,
    isNull.asObject,
    notEq.asObject,
    notIn.asObject,
  ]);

  static String? _getEq(IDOperators root) => root.eq;

  static IDOperators _setEq(IDOperators root, String? value) =>
      root.copyWith(eq: value);

  static List<String>? _getIn$(IDOperators root) => root.in$;

  static IDOperators _setIn$(IDOperators root, List<String>? value) =>
      root.copyWith(in$: value);

  static bool? _getIsNull(IDOperators root) => root.isNull;

  static IDOperators _setIsNull(IDOperators root, bool? value) =>
      root.copyWith(isNull: value);

  static String? _getNotEq(IDOperators root) => root.notEq;

  static IDOperators _setNotEq(IDOperators root, String? value) =>
      root.copyWith(notEq: value);

  static List<String>? _getNotIn(IDOperators root) => root.notIn;

  static IDOperators _setNotIn(IDOperators root, List<String>? value) =>
      root.copyWith(notIn: value);
}

/// The reflection-free value descriptor for [IDOperators] (arrrrny/zorphy#1167).
final class _IDOperatorsDescriptor
    implements ZorphyValueDescriptor<IDOperators> {
  const _IDOperatorsDescriptor._();

  static final List<ZorphyDescriptorField<IDOperators, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<IDOperators, Object?>(
      'eq',
      (entity) => entity.eq,
      (entity, value) => entity.copyWith(eq: value as String?),
    )),
    (ZorphyDescriptorField<IDOperators, Object?>(
      'in\$',
      (entity) => entity.in$,
      (entity, value) => entity.copyWith(in$: value as List<String>?),
    )),
    (ZorphyDescriptorField<IDOperators, Object?>(
      'isNull',
      (entity) => entity.isNull,
      (entity, value) => entity.copyWith(isNull: value as bool?),
    )),
    (ZorphyDescriptorField<IDOperators, Object?>(
      'notEq',
      (entity) => entity.notEq,
      (entity, value) => entity.copyWith(notEq: value as String?),
    )),
    (ZorphyDescriptorField<IDOperators, Object?>(
      'notIn',
      (entity) => entity.notIn,
      (entity, value) => entity.copyWith(notIn: value as List<String>?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    IDOperators.eqPointer,
    IDOperators.in$Pointer,
    IDOperators.isNullPointer,
    IDOperators.notEqPointer,
    IDOperators.notInPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    IDOperators.eqPointer,
    '/in',
    IDOperators.isNullPointer,
    IDOperators.notEqPointer,
    IDOperators.notInPointer,
  ];

  String get typeName {
    return 'IDOperators';
  }

  List<ZorphyDescriptorField<IDOperators, Object?>> get fields {
    return [
      ZorphyDescriptorField<IDOperators, Object?>(
        'eq',
        (entity) => entity.eq,
        (entity, value) => entity.copyWith(eq: value as String?),
      ),
      ZorphyDescriptorField<IDOperators, Object?>(
        'in\$',
        (entity) => entity.in$,
        (entity, value) => entity.copyWith(in$: value as List<String>?),
      ),
      ZorphyDescriptorField<IDOperators, Object?>(
        'isNull',
        (entity) => entity.isNull,
        (entity, value) => entity.copyWith(isNull: value as bool?),
      ),
      ZorphyDescriptorField<IDOperators, Object?>(
        'notEq',
        (entity) => entity.notEq,
        (entity, value) => entity.copyWith(notEq: value as String?),
      ),
      ZorphyDescriptorField<IDOperators, Object?>(
        'notIn',
        (entity) => entity.notIn,
        (entity, value) => entity.copyWith(notIn: value as List<String>?),
      ),
    ];
  }

  Map<String, Object?> toWire(IDOperators entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<IDOperators> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return IDOperators.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<IDOperators, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<IDOperators, Object?>? _descriptorByPointer(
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
