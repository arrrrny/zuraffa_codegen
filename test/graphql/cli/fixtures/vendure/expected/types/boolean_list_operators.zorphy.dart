// dart format width=80
part of 'boolean_list_operators.dart';

// ignore_for_file: type=lint
final class BooleanListOperators
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const BooleanListOperators.fromTrusted({required this.inList});

  final bool inList;

  static const BooleanListOperatorsLenses lenses = BooleanListOperatorsLenses();

  static const ZorphyValueDescriptor<BooleanListOperators> descriptor =
      _BooleanListOperatorsDescriptor._();

  static const String inListPointer = '/inList';

  BooleanListOperatorsCopyWith get copyWith =>
      _BooleanListOperatorsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BooleanListOperators && this.inList == other.inList;
  }

  @override
  int get hashCode => Object.hashAll([inList]);

  @override
  String toString() => 'BooleanListOperators(inList: ${inList})';

  static ZorphyBoundaryResult<BooleanListOperators> fromWire(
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
      return BoundaryErr<BooleanListOperators>(
        targetType: 'BooleanListOperators',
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
    final bool? _inList = _boundaryAs<bool>(
      raw_inList,
      inListPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<BooleanListOperators>(
        targetType: 'BooleanListOperators',
        violations: violations,
      );
    }
    return BoundaryOk<BooleanListOperators>(
      BooleanListOperators.fromTrusted(inList: _inList!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding BooleanListOperators',
      );
    }
    final map = <String, Object?>{};
    map['inList'] = this.inList;
    return map;
  }

  static ZorphyBoundaryResult<BooleanListOperators> fromJson(
    Map<String, dynamic> json,
  ) {
    return BooleanListOperators.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [BooleanListOperators].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<BooleanListOperators, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      inListPointer => ZorphyLens<BooleanListOperators, Object?>(
        path: inListPointer,
        get: (root) => root.inList,
        set: (root, value) => root.copyWith(inList: value as bool),
      ),
      _ => null,
    };
  }
}

abstract interface class BooleanListOperatorsCopyWith {
  BooleanListOperators call({bool? inList});
}

final class _BooleanListOperatorsCopyWith
    implements BooleanListOperatorsCopyWith {
  const _BooleanListOperatorsCopyWith(this._value);

  final BooleanListOperators _value;

  @override
  BooleanListOperators call({Object? inList}) {
    _value;
    return BooleanListOperators.fromTrusted(
      inList: inList == null ? _value.inList : inList as bool,
    );
  }
}

class BooleanListOperatorsMockData {
  BooleanListOperatorsMockData._();

  static BooleanListOperators single({int seed = 0, int depth = 0}) {
    return BooleanListOperators.fromTrusted(inList: (seed + 867) % 2 == 0);
  }

  static BooleanListOperators? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<BooleanListOperators> list({int count = 10}) {
    return List<BooleanListOperators>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class BooleanListOperatorsWireFixtures {
  BooleanListOperatorsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return BooleanListOperatorsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('inList'));
    maps.add(Map<String, Object?>.of(base)..['inList'] = 'not-a-bool');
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

/// Typed lenses over [BooleanListOperators] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `BooleanListOperators.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class BooleanListOperatorsLenses {
  const BooleanListOperatorsLenses();

  ZorphyLens<BooleanListOperators, bool> get inList =>
      const ZorphyLens<BooleanListOperators, bool>(
        path: BooleanListOperators.inListPointer,
        get: _getInList,
        set: _setInList,
      );

  static bool _getInList(BooleanListOperators root) => root.inList;

  static BooleanListOperators _setInList(
    BooleanListOperators root,
    bool value,
  ) => root.copyWith(inList: value);
}

/// Typed field descriptors over [BooleanListOperators] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `BooleanListOperatorsFields.all`.
abstract final class BooleanListOperatorsFields {
  static const ZorphyField<BooleanListOperators, bool> inList =
      ZorphyField<BooleanListOperators, bool>(
        name: 'inList',
        jsonKey: 'inList',
        pointer: BooleanListOperators.inListPointer,
        get: _getInList,
        set: _setInList,
      );

  static final List<ZorphyField<BooleanListOperators, Object?>> all =
      List.unmodifiable([inList.asObject]);

  static bool _getInList(BooleanListOperators root) => root.inList;

  static BooleanListOperators _setInList(
    BooleanListOperators root,
    bool value,
  ) => root.copyWith(inList: value);
}

/// The reflection-free value descriptor for [BooleanListOperators] (arrrrny/zorphy#1167).
final class _BooleanListOperatorsDescriptor
    implements ZorphyValueDescriptor<BooleanListOperators> {
  const _BooleanListOperatorsDescriptor._();

  static final List<ZorphyDescriptorField<BooleanListOperators, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<BooleanListOperators, Object?>(
      'inList',
      (entity) => entity.inList,
      (entity, value) => entity.copyWith(inList: value as bool),
    )),
  ];

  static final List<String> _descriptorPointers = [
    BooleanListOperators.inListPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    BooleanListOperators.inListPointer,
  ];

  String get typeName {
    return 'BooleanListOperators';
  }

  List<ZorphyDescriptorField<BooleanListOperators, Object?>> get fields {
    return [
      ZorphyDescriptorField<BooleanListOperators, Object?>(
        'inList',
        (entity) => entity.inList,
        (entity, value) => entity.copyWith(inList: value as bool),
      ),
    ];
  }

  Map<String, Object?> toWire(BooleanListOperators entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<BooleanListOperators> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return BooleanListOperators.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<BooleanListOperators, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<BooleanListOperators, Object?>?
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
