// dart format width=80
part of 'string_operators.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class StringOperators
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  StringOperators.fromTrusted({
    this.contains,
    this.eq,
    List<String>? in$,
    this.isNull,
    this.notContains,
    this.notEq,
    List<String>? notIn,
    this.regex,
  }) : in$ = in$ == null ? null : List<String>.unmodifiable(in$),
       notIn = notIn == null ? null : List<String>.unmodifiable(notIn);

  final String? contains;

  final String? eq;

  final List<String>? in$;

  final bool? isNull;

  final String? notContains;

  final String? notEq;

  final List<String>? notIn;

  final String? regex;

  static const StringOperatorsLenses lenses = StringOperatorsLenses();

  static const ZorphyValueDescriptor<StringOperators> descriptor =
      _StringOperatorsDescriptor._();

  static const String containsPointer = '/contains';

  static const String eqPointer = '/eq';

  static const String in$Pointer = '/in';

  static const String isNullPointer = '/isNull';

  static const String notContainsPointer = '/notContains';

  static const String notEqPointer = '/notEq';

  static const String notInPointer = '/notIn';

  static const String regexPointer = '/regex';

  StringOperatorsCopyWith get copyWith => _StringOperatorsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StringOperators &&
        this.contains == other.contains &&
        this.eq == other.eq &&
        ZorphyCollections.equals(this.in$, other.in$) &&
        this.isNull == other.isNull &&
        this.notContains == other.notContains &&
        this.notEq == other.notEq &&
        ZorphyCollections.equals(this.notIn, other.notIn) &&
        this.regex == other.regex;
  }

  @override
  int get hashCode => Object.hashAll([
    contains,
    eq,
    ZorphyCollections.hash(in$),
    isNull,
    notContains,
    notEq,
    ZorphyCollections.hash(notIn),
    regex,
  ]);

  @override
  String toString() =>
      'StringOperators(contains: ${contains}, eq: ${eq}, in\$: ${in$}, isNull: ${isNull}, notContains: ${notContains}, notEq: ${notEq}, notIn: ${notIn}, regex: ${regex})';

  static ZorphyBoundaryResult<StringOperators> fromWire(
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
      return BoundaryErr<StringOperators>(
        targetType: 'StringOperators',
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
          'contains',
          'eq',
          'in',
          'isNull',
          'notContains',
          'notEq',
          'notIn',
          'regex',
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
    final Object? raw_contains = rawMap['contains'];
    String? _contains;
    if (raw_contains != null) {
      _contains = _boundaryAs<String>(
        raw_contains,
        containsPointer,
        violations,
      );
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
    final Object? raw_notContains = rawMap['notContains'];
    String? _notContains;
    if (raw_notContains != null) {
      _notContains = _boundaryAs<String>(
        raw_notContains,
        notContainsPointer,
        violations,
      );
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
    final Object? raw_regex = rawMap['regex'];
    String? _regex;
    if (raw_regex != null) {
      _regex = _boundaryAs<String>(raw_regex, regexPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<StringOperators>(
        targetType: 'StringOperators',
        violations: violations,
      );
    }
    return BoundaryOk<StringOperators>(
      StringOperators.fromTrusted(
        contains: _contains,
        eq: _eq,
        in$: _in$,
        isNull: _isNull,
        notContains: _notContains,
        notEq: _notEq,
        notIn: _notIn,
        regex: _regex,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding StringOperators',
      );
    }
    final map = <String, Object?>{};
    final _contains = this.contains;
    if (_contains != null) {
      map['contains'] = _contains;
    }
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
    final _notContains = this.notContains;
    if (_notContains != null) {
      map['notContains'] = _notContains;
    }
    final _notEq = this.notEq;
    if (_notEq != null) {
      map['notEq'] = _notEq;
    }
    final _notIn = this.notIn;
    if (_notIn != null) {
      map['notIn'] = _notIn;
    }
    final _regex = this.regex;
    if (_regex != null) {
      map['regex'] = _regex;
    }
    return map;
  }

  static ZorphyBoundaryResult<StringOperators> fromJson(
    Map<String, dynamic> json,
  ) {
    return StringOperators.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [StringOperators].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<StringOperators, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      containsPointer => ZorphyLens<StringOperators, Object?>(
        path: containsPointer,
        get: (root) => root.contains,
        set: (root, value) => root.copyWith(contains: value as String?),
      ),
      eqPointer => ZorphyLens<StringOperators, Object?>(
        path: eqPointer,
        get: (root) => root.eq,
        set: (root, value) => root.copyWith(eq: value as String?),
      ),
      in$Pointer => ZorphyLens<StringOperators, Object?>(
        path: in$Pointer,
        get: (root) => root.in$,
        set: (root, value) => root.copyWith(in$: value as List<String>?),
      ),
      isNullPointer => ZorphyLens<StringOperators, Object?>(
        path: isNullPointer,
        get: (root) => root.isNull,
        set: (root, value) => root.copyWith(isNull: value as bool?),
      ),
      notContainsPointer => ZorphyLens<StringOperators, Object?>(
        path: notContainsPointer,
        get: (root) => root.notContains,
        set: (root, value) => root.copyWith(notContains: value as String?),
      ),
      notEqPointer => ZorphyLens<StringOperators, Object?>(
        path: notEqPointer,
        get: (root) => root.notEq,
        set: (root, value) => root.copyWith(notEq: value as String?),
      ),
      notInPointer => ZorphyLens<StringOperators, Object?>(
        path: notInPointer,
        get: (root) => root.notIn,
        set: (root, value) => root.copyWith(notIn: value as List<String>?),
      ),
      regexPointer => ZorphyLens<StringOperators, Object?>(
        path: regexPointer,
        get: (root) => root.regex,
        set: (root, value) => root.copyWith(regex: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class StringOperatorsCopyWith {
  StringOperators call({
    Object? contains = _sentinel,
    Object? eq = _sentinel,
    Object? in$ = _sentinel,
    Object? isNull = _sentinel,
    Object? notContains = _sentinel,
    Object? notEq = _sentinel,
    Object? notIn = _sentinel,
    Object? regex = _sentinel,
  });
}

final class _StringOperatorsCopyWith implements StringOperatorsCopyWith {
  const _StringOperatorsCopyWith(this._value);

  final StringOperators _value;

  @override
  StringOperators call({
    Object? contains = _sentinel,
    Object? eq = _sentinel,
    Object? in$ = _sentinel,
    Object? isNull = _sentinel,
    Object? notContains = _sentinel,
    Object? notEq = _sentinel,
    Object? notIn = _sentinel,
    Object? regex = _sentinel,
  }) {
    _value;
    return StringOperators.fromTrusted(
      contains: _zorphyCopyWithIdentical(contains, _sentinel)
          ? _value.contains
          : contains as String?,
      eq: _zorphyCopyWithIdentical(eq, _sentinel) ? _value.eq : eq as String?,
      in$: _zorphyCopyWithIdentical(in$, _sentinel)
          ? _value.in$
          : in$ as List<String>?,
      isNull: _zorphyCopyWithIdentical(isNull, _sentinel)
          ? _value.isNull
          : isNull as bool?,
      notContains: _zorphyCopyWithIdentical(notContains, _sentinel)
          ? _value.notContains
          : notContains as String?,
      notEq: _zorphyCopyWithIdentical(notEq, _sentinel)
          ? _value.notEq
          : notEq as String?,
      notIn: _zorphyCopyWithIdentical(notIn, _sentinel)
          ? _value.notIn
          : notIn as List<String>?,
      regex: _zorphyCopyWithIdentical(regex, _sentinel)
          ? _value.regex
          : regex as String?,
    );
  }
}

class StringOperatorsMockData {
  StringOperatorsMockData._();

  static StringOperators single({int seed = 0, int depth = 0}) {
    return StringOperators.fromTrusted(
      contains: 'contains-${seed}',
      eq: 'eq-${seed}',
      in$: ['in--${seed}'],
      isNull: (seed + 361) % 2 == 0,
      notContains: 'notcontains-${seed}',
      notEq: 'noteq-${seed}',
      notIn: ['notin-${seed}'],
      regex: 'regex-${seed}',
    );
  }

  static StringOperators? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<StringOperators> list({int count = 10}) {
    return List<StringOperators>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class StringOperatorsWireFixtures {
  StringOperatorsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return StringOperatorsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['contains'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['eq'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['in'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['isNull'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['notContains'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['notEq'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['notIn'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['regex'] = 12345);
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

/// Typed lenses over [StringOperators] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `StringOperators.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class StringOperatorsLenses {
  const StringOperatorsLenses();

  ZorphyLens<StringOperators, String?> get contains =>
      const ZorphyLens<StringOperators, String?>(
        path: StringOperators.containsPointer,
        get: _getContains,
        set: _setContains,
      );

  static String? _getContains(StringOperators root) => root.contains;

  static StringOperators _setContains(StringOperators root, String? value) =>
      root.copyWith(contains: value);

  ZorphyLens<StringOperators, String?> get eq =>
      const ZorphyLens<StringOperators, String?>(
        path: StringOperators.eqPointer,
        get: _getEq,
        set: _setEq,
      );

  static String? _getEq(StringOperators root) => root.eq;

  static StringOperators _setEq(StringOperators root, String? value) =>
      root.copyWith(eq: value);

  ZorphyLens<StringOperators, List<String>?> get in$ =>
      const ZorphyLens<StringOperators, List<String>?>(
        path: StringOperators.in$Pointer,
        get: _getIn$,
        set: _setIn$,
      );

  static List<String>? _getIn$(StringOperators root) => root.in$;

  static StringOperators _setIn$(StringOperators root, List<String>? value) =>
      root.copyWith(in$: value);

  ZorphyLens<StringOperators, bool?> get isNull =>
      const ZorphyLens<StringOperators, bool?>(
        path: StringOperators.isNullPointer,
        get: _getIsNull,
        set: _setIsNull,
      );

  static bool? _getIsNull(StringOperators root) => root.isNull;

  static StringOperators _setIsNull(StringOperators root, bool? value) =>
      root.copyWith(isNull: value);

  ZorphyLens<StringOperators, String?> get notContains =>
      const ZorphyLens<StringOperators, String?>(
        path: StringOperators.notContainsPointer,
        get: _getNotContains,
        set: _setNotContains,
      );

  static String? _getNotContains(StringOperators root) => root.notContains;

  static StringOperators _setNotContains(StringOperators root, String? value) =>
      root.copyWith(notContains: value);

  ZorphyLens<StringOperators, String?> get notEq =>
      const ZorphyLens<StringOperators, String?>(
        path: StringOperators.notEqPointer,
        get: _getNotEq,
        set: _setNotEq,
      );

  static String? _getNotEq(StringOperators root) => root.notEq;

  static StringOperators _setNotEq(StringOperators root, String? value) =>
      root.copyWith(notEq: value);

  ZorphyLens<StringOperators, List<String>?> get notIn =>
      const ZorphyLens<StringOperators, List<String>?>(
        path: StringOperators.notInPointer,
        get: _getNotIn,
        set: _setNotIn,
      );

  static List<String>? _getNotIn(StringOperators root) => root.notIn;

  static StringOperators _setNotIn(StringOperators root, List<String>? value) =>
      root.copyWith(notIn: value);

  ZorphyLens<StringOperators, String?> get regex =>
      const ZorphyLens<StringOperators, String?>(
        path: StringOperators.regexPointer,
        get: _getRegex,
        set: _setRegex,
      );

  static String? _getRegex(StringOperators root) => root.regex;

  static StringOperators _setRegex(StringOperators root, String? value) =>
      root.copyWith(regex: value);
}

/// Typed field descriptors over [StringOperators] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `StringOperatorsFields.all`.
abstract final class StringOperatorsFields {
  static const ZorphyField<StringOperators, String?> contains =
      ZorphyField<StringOperators, String?>(
        name: 'contains',
        jsonKey: 'contains',
        pointer: StringOperators.containsPointer,
        get: _getContains,
        set: _setContains,
      );

  static const ZorphyField<StringOperators, String?> eq =
      ZorphyField<StringOperators, String?>(
        name: 'eq',
        jsonKey: 'eq',
        pointer: StringOperators.eqPointer,
        get: _getEq,
        set: _setEq,
      );

  static const ZorphyField<StringOperators, List<String>?> in$ =
      ZorphyField<StringOperators, List<String>?>(
        name: 'in\$',
        jsonKey: 'in',
        pointer: StringOperators.in$Pointer,
        wireName: 'in',
        get: _getIn$,
        set: _setIn$,
      );

  static const ZorphyField<StringOperators, bool?> isNull =
      ZorphyField<StringOperators, bool?>(
        name: 'isNull',
        jsonKey: 'isNull',
        pointer: StringOperators.isNullPointer,
        get: _getIsNull,
        set: _setIsNull,
      );

  static const ZorphyField<StringOperators, String?> notContains =
      ZorphyField<StringOperators, String?>(
        name: 'notContains',
        jsonKey: 'notContains',
        pointer: StringOperators.notContainsPointer,
        get: _getNotContains,
        set: _setNotContains,
      );

  static const ZorphyField<StringOperators, String?> notEq =
      ZorphyField<StringOperators, String?>(
        name: 'notEq',
        jsonKey: 'notEq',
        pointer: StringOperators.notEqPointer,
        get: _getNotEq,
        set: _setNotEq,
      );

  static const ZorphyField<StringOperators, List<String>?> notIn =
      ZorphyField<StringOperators, List<String>?>(
        name: 'notIn',
        jsonKey: 'notIn',
        pointer: StringOperators.notInPointer,
        get: _getNotIn,
        set: _setNotIn,
      );

  static const ZorphyField<StringOperators, String?> regex =
      ZorphyField<StringOperators, String?>(
        name: 'regex',
        jsonKey: 'regex',
        pointer: StringOperators.regexPointer,
        get: _getRegex,
        set: _setRegex,
      );

  static final List<ZorphyField<StringOperators, Object?>> all =
      List.unmodifiable([
        contains.asObject,
        eq.asObject,
        in$.asObject,
        isNull.asObject,
        notContains.asObject,
        notEq.asObject,
        notIn.asObject,
        regex.asObject,
      ]);

  static String? _getContains(StringOperators root) => root.contains;

  static StringOperators _setContains(StringOperators root, String? value) =>
      root.copyWith(contains: value);

  static String? _getEq(StringOperators root) => root.eq;

  static StringOperators _setEq(StringOperators root, String? value) =>
      root.copyWith(eq: value);

  static List<String>? _getIn$(StringOperators root) => root.in$;

  static StringOperators _setIn$(StringOperators root, List<String>? value) =>
      root.copyWith(in$: value);

  static bool? _getIsNull(StringOperators root) => root.isNull;

  static StringOperators _setIsNull(StringOperators root, bool? value) =>
      root.copyWith(isNull: value);

  static String? _getNotContains(StringOperators root) => root.notContains;

  static StringOperators _setNotContains(StringOperators root, String? value) =>
      root.copyWith(notContains: value);

  static String? _getNotEq(StringOperators root) => root.notEq;

  static StringOperators _setNotEq(StringOperators root, String? value) =>
      root.copyWith(notEq: value);

  static List<String>? _getNotIn(StringOperators root) => root.notIn;

  static StringOperators _setNotIn(StringOperators root, List<String>? value) =>
      root.copyWith(notIn: value);

  static String? _getRegex(StringOperators root) => root.regex;

  static StringOperators _setRegex(StringOperators root, String? value) =>
      root.copyWith(regex: value);
}

/// The reflection-free value descriptor for [StringOperators] (arrrrny/zorphy#1167).
final class _StringOperatorsDescriptor
    implements ZorphyValueDescriptor<StringOperators> {
  const _StringOperatorsDescriptor._();

  static final List<ZorphyDescriptorField<StringOperators, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<StringOperators, Object?>(
      'contains',
      (entity) => entity.contains,
      (entity, value) => entity.copyWith(contains: value as String?),
    )),
    (ZorphyDescriptorField<StringOperators, Object?>(
      'eq',
      (entity) => entity.eq,
      (entity, value) => entity.copyWith(eq: value as String?),
    )),
    (ZorphyDescriptorField<StringOperators, Object?>(
      'in\$',
      (entity) => entity.in$,
      (entity, value) => entity.copyWith(in$: value as List<String>?),
    )),
    (ZorphyDescriptorField<StringOperators, Object?>(
      'isNull',
      (entity) => entity.isNull,
      (entity, value) => entity.copyWith(isNull: value as bool?),
    )),
    (ZorphyDescriptorField<StringOperators, Object?>(
      'notContains',
      (entity) => entity.notContains,
      (entity, value) => entity.copyWith(notContains: value as String?),
    )),
    (ZorphyDescriptorField<StringOperators, Object?>(
      'notEq',
      (entity) => entity.notEq,
      (entity, value) => entity.copyWith(notEq: value as String?),
    )),
    (ZorphyDescriptorField<StringOperators, Object?>(
      'notIn',
      (entity) => entity.notIn,
      (entity, value) => entity.copyWith(notIn: value as List<String>?),
    )),
    (ZorphyDescriptorField<StringOperators, Object?>(
      'regex',
      (entity) => entity.regex,
      (entity, value) => entity.copyWith(regex: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    StringOperators.containsPointer,
    StringOperators.eqPointer,
    StringOperators.in$Pointer,
    StringOperators.isNullPointer,
    StringOperators.notContainsPointer,
    StringOperators.notEqPointer,
    StringOperators.notInPointer,
    StringOperators.regexPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    StringOperators.containsPointer,
    StringOperators.eqPointer,
    '/in',
    StringOperators.isNullPointer,
    StringOperators.notContainsPointer,
    StringOperators.notEqPointer,
    StringOperators.notInPointer,
    StringOperators.regexPointer,
  ];

  String get typeName {
    return 'StringOperators';
  }

  List<ZorphyDescriptorField<StringOperators, Object?>> get fields {
    return [
      ZorphyDescriptorField<StringOperators, Object?>(
        'contains',
        (entity) => entity.contains,
        (entity, value) => entity.copyWith(contains: value as String?),
      ),
      ZorphyDescriptorField<StringOperators, Object?>(
        'eq',
        (entity) => entity.eq,
        (entity, value) => entity.copyWith(eq: value as String?),
      ),
      ZorphyDescriptorField<StringOperators, Object?>(
        'in\$',
        (entity) => entity.in$,
        (entity, value) => entity.copyWith(in$: value as List<String>?),
      ),
      ZorphyDescriptorField<StringOperators, Object?>(
        'isNull',
        (entity) => entity.isNull,
        (entity, value) => entity.copyWith(isNull: value as bool?),
      ),
      ZorphyDescriptorField<StringOperators, Object?>(
        'notContains',
        (entity) => entity.notContains,
        (entity, value) => entity.copyWith(notContains: value as String?),
      ),
      ZorphyDescriptorField<StringOperators, Object?>(
        'notEq',
        (entity) => entity.notEq,
        (entity, value) => entity.copyWith(notEq: value as String?),
      ),
      ZorphyDescriptorField<StringOperators, Object?>(
        'notIn',
        (entity) => entity.notIn,
        (entity, value) => entity.copyWith(notIn: value as List<String>?),
      ),
      ZorphyDescriptorField<StringOperators, Object?>(
        'regex',
        (entity) => entity.regex,
        (entity, value) => entity.copyWith(regex: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(StringOperators entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<StringOperators> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return StringOperators.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<StringOperators, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<StringOperators, Object?>? _descriptorByPointer(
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
