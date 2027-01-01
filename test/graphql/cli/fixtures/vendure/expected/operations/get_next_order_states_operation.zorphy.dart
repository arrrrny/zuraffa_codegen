// dart format width=80
part of 'get_next_order_states_operation.dart';

// ignore_for_file: type=lint
final class GetNextOrderStatesData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetNextOrderStatesData.fromTrusted({required List<String> nextOrderStates})
    : nextOrderStates = List<String>.unmodifiable(nextOrderStates);

  final List<String> nextOrderStates;

  static const GetNextOrderStatesDataLenses lenses =
      GetNextOrderStatesDataLenses();

  static const ZorphyValueDescriptor<GetNextOrderStatesData> descriptor =
      _GetNextOrderStatesDataDescriptor._();

  static const String nextOrderStatesPointer = '/nextOrderStates';

  GetNextOrderStatesDataCopyWith get copyWith =>
      _GetNextOrderStatesDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetNextOrderStatesData &&
        ZorphyCollections.equals(this.nextOrderStates, other.nextOrderStates);
  }

  @override
  int get hashCode => Object.hashAll([ZorphyCollections.hash(nextOrderStates)]);

  @override
  String toString() =>
      'GetNextOrderStatesData(nextOrderStates: ${nextOrderStates})';

  static ZorphyBoundaryResult<GetNextOrderStatesData> fromWire(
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
      return BoundaryErr<GetNextOrderStatesData>(
        targetType: 'GetNextOrderStatesData',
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
        if (!<String>{'nextOrderStates'}.contains(key)) {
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
    final Object? raw_nextOrderStates = rawMap['nextOrderStates'];
    List<String>? _nextOrderStates;
    final list_nextOrderStates = _boundaryList(
      raw_nextOrderStates,
      nextOrderStatesPointer,
      violations,
    );
    if (list_nextOrderStates != null) {
      final decoded_nextOrderStates = <String>[];
      for (var i = 0; i < list_nextOrderStates.length; i++) {
        final path_nextOrderStates = nextOrderStatesPointer + '[$i]';
        final element_nextOrderStates = _boundaryAs<String>(
          list_nextOrderStates[i],
          path_nextOrderStates,
          violations,
        );
        if (element_nextOrderStates != null) {
          decoded_nextOrderStates.add(element_nextOrderStates);
        }
      }
      _nextOrderStates = decoded_nextOrderStates;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetNextOrderStatesData>(
        targetType: 'GetNextOrderStatesData',
        violations: violations,
      );
    }
    return BoundaryOk<GetNextOrderStatesData>(
      GetNextOrderStatesData.fromTrusted(nextOrderStates: _nextOrderStates!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetNextOrderStatesData',
      );
    }
    final map = <String, Object?>{};
    map['nextOrderStates'] = this.nextOrderStates;
    return map;
  }

  static ZorphyBoundaryResult<GetNextOrderStatesData> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetNextOrderStatesData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetNextOrderStatesData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetNextOrderStatesData, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      nextOrderStatesPointer => ZorphyLens<GetNextOrderStatesData, Object?>(
        path: nextOrderStatesPointer,
        get: (root) => root.nextOrderStates,
        set: (root, value) =>
            root.copyWith(nextOrderStates: value as List<String>),
      ),
      _ => null,
    };
  }
}

abstract interface class GetNextOrderStatesDataCopyWith {
  GetNextOrderStatesData call({List<String>? nextOrderStates});
}

final class _GetNextOrderStatesDataCopyWith
    implements GetNextOrderStatesDataCopyWith {
  const _GetNextOrderStatesDataCopyWith(this._value);

  final GetNextOrderStatesData _value;

  @override
  GetNextOrderStatesData call({Object? nextOrderStates}) {
    _value;
    return GetNextOrderStatesData.fromTrusted(
      nextOrderStates: nextOrderStates == null
          ? _value.nextOrderStates
          : nextOrderStates as List<String>,
    );
  }
}

class GetNextOrderStatesDataMockData {
  GetNextOrderStatesDataMockData._();

  static GetNextOrderStatesData single({int seed = 0, int depth = 0}) {
    return GetNextOrderStatesData.fromTrusted(
      nextOrderStates: ['nextorderstates-${seed}'],
    );
  }

  static GetNextOrderStatesData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetNextOrderStatesData> list({int count = 10}) {
    return List<GetNextOrderStatesData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetNextOrderStatesDataWireFixtures {
  GetNextOrderStatesDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetNextOrderStatesDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('nextOrderStates'));
    maps.add(Map<String, Object?>.of(base)..['nextOrderStates'] = 'not-a-list');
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

/// Typed lenses over [GetNextOrderStatesData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetNextOrderStatesData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetNextOrderStatesDataLenses {
  const GetNextOrderStatesDataLenses();

  ZorphyLens<GetNextOrderStatesData, List<String>> get nextOrderStates =>
      const ZorphyLens<GetNextOrderStatesData, List<String>>(
        path: GetNextOrderStatesData.nextOrderStatesPointer,
        get: _getNextOrderStates,
        set: _setNextOrderStates,
      );

  static List<String> _getNextOrderStates(GetNextOrderStatesData root) =>
      root.nextOrderStates;

  static GetNextOrderStatesData _setNextOrderStates(
    GetNextOrderStatesData root,
    List<String> value,
  ) => root.copyWith(nextOrderStates: value);
}

/// Typed field descriptors over [GetNextOrderStatesData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetNextOrderStatesDataFields.all`.
abstract final class GetNextOrderStatesDataFields {
  static const ZorphyField<GetNextOrderStatesData, List<String>>
  nextOrderStates = ZorphyField<GetNextOrderStatesData, List<String>>(
    name: 'nextOrderStates',
    jsonKey: 'nextOrderStates',
    pointer: GetNextOrderStatesData.nextOrderStatesPointer,
    get: _getNextOrderStates,
    set: _setNextOrderStates,
  );

  static final List<ZorphyField<GetNextOrderStatesData, Object?>> all =
      List.unmodifiable([nextOrderStates.asObject]);

  static List<String> _getNextOrderStates(GetNextOrderStatesData root) =>
      root.nextOrderStates;

  static GetNextOrderStatesData _setNextOrderStates(
    GetNextOrderStatesData root,
    List<String> value,
  ) => root.copyWith(nextOrderStates: value);
}

/// The reflection-free value descriptor for [GetNextOrderStatesData] (arrrrny/zorphy#1167).
final class _GetNextOrderStatesDataDescriptor
    implements ZorphyValueDescriptor<GetNextOrderStatesData> {
  const _GetNextOrderStatesDataDescriptor._();

  static final List<ZorphyDescriptorField<GetNextOrderStatesData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetNextOrderStatesData, Object?>(
      'nextOrderStates',
      (entity) => entity.nextOrderStates,
      (entity, value) =>
          entity.copyWith(nextOrderStates: value as List<String>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetNextOrderStatesData.nextOrderStatesPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetNextOrderStatesData.nextOrderStatesPointer,
  ];

  String get typeName {
    return 'GetNextOrderStatesData';
  }

  List<ZorphyDescriptorField<GetNextOrderStatesData, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetNextOrderStatesData, Object?>(
        'nextOrderStates',
        (entity) => entity.nextOrderStates,
        (entity, value) =>
            entity.copyWith(nextOrderStates: value as List<String>),
      ),
    ];
  }

  Map<String, Object?> toWire(GetNextOrderStatesData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetNextOrderStatesData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetNextOrderStatesData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetNextOrderStatesData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetNextOrderStatesData, Object?>?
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
