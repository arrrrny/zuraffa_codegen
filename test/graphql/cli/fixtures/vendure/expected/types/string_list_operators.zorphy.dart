// dart format width=80
part of 'string_list_operators.dart';

// ignore_for_file: type=lint
final class StringListOperators
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const StringListOperators.fromTrusted({required this.inList});

  final String inList;

  static const StringListOperatorsLenses lenses = StringListOperatorsLenses();

  static const ZorphyValueDescriptor<StringListOperators> descriptor =
      _StringListOperatorsDescriptor._();

  static const String inListPointer = '/inList';

  StringListOperatorsCopyWith get copyWith =>
      _StringListOperatorsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StringListOperators && this.inList == other.inList;
  }

  @override
  int get hashCode => Object.hashAll([inList]);

  @override
  String toString() => 'StringListOperators(inList: ${inList})';

  static ZorphyBoundaryResult<StringListOperators> fromWire(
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
      return BoundaryErr<StringListOperators>(
        targetType: 'StringListOperators',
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
        if (!<String>{'inList'}.contains(key)) {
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
    final Object? raw_inList = rawMap['inList'];
    final String? _inList = _boundaryAs<String>(
      raw_inList,
      inListPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<StringListOperators>(
        targetType: 'StringListOperators',
        violations: violations,
      );
    }
    return BoundaryOk<StringListOperators>(
      StringListOperators.fromTrusted(inList: _inList!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding StringListOperators',
      );
    }
    final map = <String, Object?>{};
    map['inList'] = this.inList;
    return map;
  }

  static ZorphyBoundaryResult<StringListOperators> fromJson(
    Map<String, dynamic> json,
  ) {
    return StringListOperators.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [StringListOperators].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<StringListOperators, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      inListPointer => ZorphyLens<StringListOperators, Object?>(
        path: inListPointer,
        get: (root) => root.inList,
        set: (root, value) => root.copyWith(inList: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class StringListOperatorsCopyWith {
  StringListOperators call({String? inList});
}

final class _StringListOperatorsCopyWith
    implements StringListOperatorsCopyWith {
  const _StringListOperatorsCopyWith(this._value);

  final StringListOperators _value;

  @override
  StringListOperators call({Object? inList}) {
    _value;
    return StringListOperators.fromTrusted(
      inList: inList == null ? _value.inList : inList as String,
    );
  }
}

class StringListOperatorsMockData {
  StringListOperatorsMockData._();

  static StringListOperators single({int seed = 0, int depth = 0}) {
    return StringListOperators.fromTrusted(inList: 'inlist-${seed}');
  }

  static StringListOperators? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<StringListOperators> list({int count = 10}) {
    return List<StringListOperators>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class StringListOperatorsWireFixtures {
  StringListOperatorsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return StringListOperatorsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('inList'));
    maps.add(Map<String, Object?>.of(base)..['inList'] = 12345);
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

/// Typed lenses over [StringListOperators] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `StringListOperators.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class StringListOperatorsLenses {
  const StringListOperatorsLenses();

  ZorphyLens<StringListOperators, String> get inList =>
      const ZorphyLens<StringListOperators, String>(
        path: StringListOperators.inListPointer,
        get: _getInList,
        set: _setInList,
      );

  static String _getInList(StringListOperators root) => root.inList;

  static StringListOperators _setInList(
    StringListOperators root,
    String value,
  ) => root.copyWith(inList: value);
}

/// Typed field descriptors over [StringListOperators] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `StringListOperatorsFields.all`.
abstract final class StringListOperatorsFields {
  static const ZorphyField<StringListOperators, String> inList =
      ZorphyField<StringListOperators, String>(
        name: 'inList',
        jsonKey: 'inList',
        pointer: StringListOperators.inListPointer,
        get: _getInList,
        set: _setInList,
      );

  static final List<ZorphyField<StringListOperators, Object?>> all =
      List.unmodifiable([inList.asObject]);

  static String _getInList(StringListOperators root) => root.inList;

  static StringListOperators _setInList(
    StringListOperators root,
    String value,
  ) => root.copyWith(inList: value);
}

/// The reflection-free value descriptor for [StringListOperators] (arrrrny/zorphy#1167).
final class _StringListOperatorsDescriptor
    implements ZorphyValueDescriptor<StringListOperators> {
  const _StringListOperatorsDescriptor._();

  static final List<ZorphyDescriptorField<StringListOperators, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<StringListOperators, Object?>(
      'inList',
      (entity) => entity.inList,
      (entity, value) => entity.copyWith(inList: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    StringListOperators.inListPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    StringListOperators.inListPointer,
  ];

  String get typeName {
    return 'StringListOperators';
  }

  List<ZorphyDescriptorField<StringListOperators, Object?>> get fields {
    return [
      ZorphyDescriptorField<StringListOperators, Object?>(
        'inList',
        (entity) => entity.inList,
        (entity, value) => entity.copyWith(inList: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(StringListOperators entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<StringListOperators> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return StringListOperators.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<StringListOperators, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<StringListOperators, Object?>?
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
