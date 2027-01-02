// dart format width=80
part of 'id_list_operators.dart';

// ignore_for_file: type=lint
final class IDListOperators
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const IDListOperators.fromTrusted({required this.inList});

  final String inList;

  static const IDListOperatorsLenses lenses = IDListOperatorsLenses();

  static const ZorphyValueDescriptor<IDListOperators> descriptor =
      _IDListOperatorsDescriptor._();

  static const String inListPointer = '/inList';

  IDListOperatorsCopyWith get copyWith => _IDListOperatorsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is IDListOperators && this.inList == other.inList;
  }

  @override
  int get hashCode => Object.hashAll([inList]);

  @override
  String toString() => 'IDListOperators(inList: ${inList})';

  static ZorphyBoundaryResult<IDListOperators> fromWire(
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
      return BoundaryErr<IDListOperators>(
        targetType: 'IDListOperators',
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
      return BoundaryErr<IDListOperators>(
        targetType: 'IDListOperators',
        violations: violations,
      );
    }
    return BoundaryOk<IDListOperators>(
      IDListOperators.fromTrusted(inList: _inList!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding IDListOperators',
      );
    }
    final map = <String, Object?>{};
    map['inList'] = this.inList;
    return map;
  }

  static ZorphyBoundaryResult<IDListOperators> fromJson(
    Map<String, dynamic> json,
  ) {
    return IDListOperators.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [IDListOperators].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<IDListOperators, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      inListPointer => ZorphyLens<IDListOperators, Object?>(
        path: inListPointer,
        get: (root) => root.inList,
        set: (root, value) => root.copyWith(inList: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class IDListOperatorsCopyWith {
  IDListOperators call({String? inList});
}

final class _IDListOperatorsCopyWith implements IDListOperatorsCopyWith {
  const _IDListOperatorsCopyWith(this._value);

  final IDListOperators _value;

  @override
  IDListOperators call({Object? inList}) {
    _value;
    return IDListOperators.fromTrusted(
      inList: inList == null ? _value.inList : inList as String,
    );
  }
}

class IDListOperatorsMockData {
  IDListOperatorsMockData._();

  static IDListOperators single({int seed = 0, int depth = 0}) {
    return IDListOperators.fromTrusted(inList: 'inlist-${seed}');
  }

  static IDListOperators? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<IDListOperators> list({int count = 10}) {
    return List<IDListOperators>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class IDListOperatorsWireFixtures {
  IDListOperatorsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return IDListOperatorsMockData.single(seed: seed).toWire();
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

/// Typed lenses over [IDListOperators] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `IDListOperators.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class IDListOperatorsLenses {
  const IDListOperatorsLenses();

  ZorphyLens<IDListOperators, String> get inList =>
      const ZorphyLens<IDListOperators, String>(
        path: IDListOperators.inListPointer,
        get: _getInList,
        set: _setInList,
      );

  static String _getInList(IDListOperators root) => root.inList;

  static IDListOperators _setInList(IDListOperators root, String value) =>
      root.copyWith(inList: value);
}

/// Typed field descriptors over [IDListOperators] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `IDListOperatorsFields.all`.
abstract final class IDListOperatorsFields {
  static const ZorphyField<IDListOperators, String> inList =
      ZorphyField<IDListOperators, String>(
        name: 'inList',
        jsonKey: 'inList',
        pointer: IDListOperators.inListPointer,
        get: _getInList,
        set: _setInList,
      );

  static final List<ZorphyField<IDListOperators, Object?>> all =
      List.unmodifiable([inList.asObject]);

  static String _getInList(IDListOperators root) => root.inList;

  static IDListOperators _setInList(IDListOperators root, String value) =>
      root.copyWith(inList: value);
}

/// The reflection-free value descriptor for [IDListOperators] (arrrrny/zorphy#1167).
final class _IDListOperatorsDescriptor
    implements ZorphyValueDescriptor<IDListOperators> {
  const _IDListOperatorsDescriptor._();

  static final List<ZorphyDescriptorField<IDListOperators, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<IDListOperators, Object?>(
      'inList',
      (entity) => entity.inList,
      (entity, value) => entity.copyWith(inList: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    IDListOperators.inListPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    IDListOperators.inListPointer,
  ];

  String get typeName {
    return 'IDListOperators';
  }

  List<ZorphyDescriptorField<IDListOperators, Object?>> get fields {
    return [
      ZorphyDescriptorField<IDListOperators, Object?>(
        'inList',
        (entity) => entity.inList,
        (entity, value) => entity.copyWith(inList: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(IDListOperators entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<IDListOperators> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return IDListOperators.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<IDListOperators, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<IDListOperators, Object?>? _descriptorByPointer(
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
