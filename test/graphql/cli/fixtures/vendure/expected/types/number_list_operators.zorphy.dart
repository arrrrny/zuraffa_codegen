// dart format width=80
part of 'number_list_operators.dart';

// ignore_for_file: type=lint
final class NumberListOperators
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const NumberListOperators.fromTrusted({required this.inList});

  final double inList;

  static const NumberListOperatorsLenses lenses = NumberListOperatorsLenses();

  static const ZorphyValueDescriptor<NumberListOperators> descriptor =
      _NumberListOperatorsDescriptor._();

  static const String inListPointer = '/inList';

  NumberListOperatorsCopyWith get copyWith =>
      _NumberListOperatorsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NumberListOperators && this.inList == other.inList;
  }

  @override
  int get hashCode => Object.hashAll([inList]);

  @override
  String toString() => 'NumberListOperators(inList: ${inList})';

  static ZorphyBoundaryResult<NumberListOperators> fromWire(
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
      return BoundaryErr<NumberListOperators>(
        targetType: 'NumberListOperators',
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
    final double? _inList = _boundaryDouble(
      raw_inList,
      inListPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<NumberListOperators>(
        targetType: 'NumberListOperators',
        violations: violations,
      );
    }
    return BoundaryOk<NumberListOperators>(
      NumberListOperators.fromTrusted(inList: _inList!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding NumberListOperators',
      );
    }
    final map = <String, Object?>{};
    map['inList'] = this.inList;
    return map;
  }

  static ZorphyBoundaryResult<NumberListOperators> fromJson(
    Map<String, dynamic> json,
  ) {
    return NumberListOperators.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [NumberListOperators].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<NumberListOperators, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      inListPointer => ZorphyLens<NumberListOperators, Object?>(
        path: inListPointer,
        get: (root) => root.inList,
        set: (root, value) => root.copyWith(inList: value as double),
      ),
      _ => null,
    };
  }
}

abstract interface class NumberListOperatorsCopyWith {
  NumberListOperators call({double? inList});
}

final class _NumberListOperatorsCopyWith
    implements NumberListOperatorsCopyWith {
  const _NumberListOperatorsCopyWith(this._value);

  final NumberListOperators _value;

  @override
  NumberListOperators call({Object? inList}) {
    _value;
    return NumberListOperators.fromTrusted(
      inList: inList == null ? _value.inList : inList as double,
    );
  }
}

class NumberListOperatorsMockData {
  NumberListOperatorsMockData._();

  static NumberListOperators single({int seed = 0, int depth = 0}) {
    return NumberListOperators.fromTrusted(
      inList: (seed % 97 + 867).toDouble() + 0.5,
    );
  }

  static NumberListOperators? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<NumberListOperators> list({int count = 10}) {
    return List<NumberListOperators>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class NumberListOperatorsWireFixtures {
  NumberListOperatorsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return NumberListOperatorsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('inList'));
    maps.add(Map<String, Object?>.of(base)..['inList'] = 'not-a-number');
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

/// Typed lenses over [NumberListOperators] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `NumberListOperators.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class NumberListOperatorsLenses {
  const NumberListOperatorsLenses();

  ZorphyLens<NumberListOperators, double> get inList =>
      const ZorphyLens<NumberListOperators, double>(
        path: NumberListOperators.inListPointer,
        get: _getInList,
        set: _setInList,
      );

  static double _getInList(NumberListOperators root) => root.inList;

  static NumberListOperators _setInList(
    NumberListOperators root,
    double value,
  ) => root.copyWith(inList: value);
}

/// Typed field descriptors over [NumberListOperators] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `NumberListOperatorsFields.all`.
abstract final class NumberListOperatorsFields {
  static const ZorphyField<NumberListOperators, double> inList =
      ZorphyField<NumberListOperators, double>(
        name: 'inList',
        jsonKey: 'inList',
        pointer: NumberListOperators.inListPointer,
        get: _getInList,
        set: _setInList,
      );

  static final List<ZorphyField<NumberListOperators, Object?>> all =
      List.unmodifiable([inList.asObject]);

  static double _getInList(NumberListOperators root) => root.inList;

  static NumberListOperators _setInList(
    NumberListOperators root,
    double value,
  ) => root.copyWith(inList: value);
}

/// The reflection-free value descriptor for [NumberListOperators] (arrrrny/zorphy#1167).
final class _NumberListOperatorsDescriptor
    implements ZorphyValueDescriptor<NumberListOperators> {
  const _NumberListOperatorsDescriptor._();

  static final List<ZorphyDescriptorField<NumberListOperators, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<NumberListOperators, Object?>(
      'inList',
      (entity) => entity.inList,
      (entity, value) => entity.copyWith(inList: value as double),
    )),
  ];

  static final List<String> _descriptorPointers = [
    NumberListOperators.inListPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    NumberListOperators.inListPointer,
  ];

  String get typeName {
    return 'NumberListOperators';
  }

  List<ZorphyDescriptorField<NumberListOperators, Object?>> get fields {
    return [
      ZorphyDescriptorField<NumberListOperators, Object?>(
        'inList',
        (entity) => entity.inList,
        (entity, value) => entity.copyWith(inList: value as double),
      ),
    ];
  }

  Map<String, Object?> toWire(NumberListOperators entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<NumberListOperators> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return NumberListOperators.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<NumberListOperators, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<NumberListOperators, Object?>?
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
