// dart format width=80
part of 'facet_value_result.dart';

// ignore_for_file: type=lint
final class FacetValueResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const FacetValueResult.fromTrusted({
    required this.count,
    required this.facetValue,
  });

  final int count;

  final FacetValue facetValue;

  static const FacetValueResultLenses lenses = FacetValueResultLenses();

  static const ZorphyValueDescriptor<FacetValueResult> descriptor =
      _FacetValueResultDescriptor._();

  static const String countPointer = '/count';

  static const String facetValuePointer = '/facetValue';

  FacetValueResultCopyWith get copyWith => _FacetValueResultCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FacetValueResult &&
        this.count == other.count &&
        this.facetValue == other.facetValue;
  }

  @override
  int get hashCode => Object.hashAll([count, facetValue]);

  @override
  String toString() =>
      'FacetValueResult(count: ${count}, facetValue: ${facetValue})';

  static ZorphyBoundaryResult<FacetValueResult> fromWire(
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
      return BoundaryErr<FacetValueResult>(
        targetType: 'FacetValueResult',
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
        if (!<String>{'count', 'facetValue'}.contains(key)) {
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
    final Object? raw_count = rawMap['count'];
    final int? _count = _boundaryAs<int>(raw_count, countPointer, violations);
    final Object? raw_facetValue = rawMap['facetValue'];
    FacetValue? _facetValue;
    final map_facetValue = _boundaryObject(
      raw_facetValue,
      facetValuePointer,
      violations,
    );
    if (map_facetValue != null) {
      FacetValue.fromWire(
        map_facetValue,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _facetValue = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, facetValuePointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<FacetValueResult>(
        targetType: 'FacetValueResult',
        violations: violations,
      );
    }
    return BoundaryOk<FacetValueResult>(
      FacetValueResult.fromTrusted(count: _count!, facetValue: _facetValue!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding FacetValueResult',
      );
    }
    final map = <String, Object?>{};
    map['count'] = this.count;
    map['facetValue'] = this.facetValue.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<FacetValueResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return FacetValueResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [FacetValueResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<FacetValueResult, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      countPointer => ZorphyLens<FacetValueResult, Object?>(
        path: countPointer,
        get: (root) => root.count,
        set: (root, value) => root.copyWith(count: value as int),
      ),
      facetValuePointer => ZorphyLens<FacetValueResult, Object?>(
        path: facetValuePointer,
        get: (root) => root.facetValue,
        set: (root, value) => root.copyWith(facetValue: value as FacetValue),
      ),
      _ => null,
    };
  }
}

abstract interface class FacetValueResultCopyWith {
  FacetValueResult call({int? count, FacetValue? facetValue});
}

final class _FacetValueResultCopyWith implements FacetValueResultCopyWith {
  const _FacetValueResultCopyWith(this._value);

  final FacetValueResult _value;

  @override
  FacetValueResult call({Object? count, Object? facetValue}) {
    _value;
    return FacetValueResult.fromTrusted(
      count: count == null ? _value.count : count as int,
      facetValue: facetValue == null
          ? _value.facetValue
          : facetValue as FacetValue,
    );
  }
}

class FacetValueResultMockData {
  FacetValueResultMockData._();

  static FacetValueResult single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'FacetValueResultMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return FacetValueResult.fromTrusted(
      count: seed % 97 + 343,
      facetValue: FacetValueMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static FacetValueResult? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<FacetValueResult> list({int count = 10}) {
    return List<FacetValueResult>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class FacetValueResultWireFixtures {
  FacetValueResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return FacetValueResultMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('count'));
    maps.add(Map<String, Object?>.of(base)..['count'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('facetValue'));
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

/// Typed lenses over [FacetValueResult] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `FacetValueResult.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class FacetValueResultLenses {
  const FacetValueResultLenses();

  ZorphyLens<FacetValueResult, int> get count =>
      const ZorphyLens<FacetValueResult, int>(
        path: FacetValueResult.countPointer,
        get: _getCount,
        set: _setCount,
      );

  static int _getCount(FacetValueResult root) => root.count;

  static FacetValueResult _setCount(FacetValueResult root, int value) =>
      root.copyWith(count: value);

  ZorphyLens<FacetValueResult, FacetValue> get facetValue =>
      const ZorphyLens<FacetValueResult, FacetValue>(
        path: FacetValueResult.facetValuePointer,
        get: _getFacetValue,
        set: _setFacetValue,
      );

  static FacetValue _getFacetValue(FacetValueResult root) => root.facetValue;

  static FacetValueResult _setFacetValue(
    FacetValueResult root,
    FacetValue value,
  ) => root.copyWith(facetValue: value);
}

/// Typed field descriptors over [FacetValueResult] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `FacetValueResultFields.all`.
abstract final class FacetValueResultFields {
  static const ZorphyField<FacetValueResult, int> count =
      ZorphyField<FacetValueResult, int>(
        name: 'count',
        jsonKey: 'count',
        pointer: FacetValueResult.countPointer,
        get: _getCount,
        set: _setCount,
      );

  static const ZorphyField<FacetValueResult, FacetValue> facetValue =
      ZorphyField<FacetValueResult, FacetValue>(
        name: 'facetValue',
        jsonKey: 'facetValue',
        pointer: FacetValueResult.facetValuePointer,
        get: _getFacetValue,
        set: _setFacetValue,
      );

  static final List<ZorphyField<FacetValueResult, Object?>> all =
      List.unmodifiable([count.asObject, facetValue.asObject]);

  static int _getCount(FacetValueResult root) => root.count;

  static FacetValueResult _setCount(FacetValueResult root, int value) =>
      root.copyWith(count: value);

  static FacetValue _getFacetValue(FacetValueResult root) => root.facetValue;

  static FacetValueResult _setFacetValue(
    FacetValueResult root,
    FacetValue value,
  ) => root.copyWith(facetValue: value);
}

/// The reflection-free value descriptor for [FacetValueResult] (arrrrny/zorphy#1167).
final class _FacetValueResultDescriptor
    implements ZorphyValueDescriptor<FacetValueResult> {
  const _FacetValueResultDescriptor._();

  static final List<ZorphyDescriptorField<FacetValueResult, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<FacetValueResult, Object?>(
      'count',
      (entity) => entity.count,
      (entity, value) => entity.copyWith(count: value as int),
    )),
    (ZorphyDescriptorField<FacetValueResult, Object?>(
      'facetValue',
      (entity) => entity.facetValue,
      (entity, value) => entity.copyWith(facetValue: value as FacetValue),
    )),
  ];

  static final List<String> _descriptorPointers = [
    FacetValueResult.countPointer,
    FacetValueResult.facetValuePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    FacetValueResult.countPointer,
    FacetValueResult.facetValuePointer,
  ];

  String get typeName {
    return 'FacetValueResult';
  }

  List<ZorphyDescriptorField<FacetValueResult, Object?>> get fields {
    return [
      ZorphyDescriptorField<FacetValueResult, Object?>(
        'count',
        (entity) => entity.count,
        (entity, value) => entity.copyWith(count: value as int),
      ),
      ZorphyDescriptorField<FacetValueResult, Object?>(
        'facetValue',
        (entity) => entity.facetValue,
        (entity, value) => entity.copyWith(facetValue: value as FacetValue),
      ),
    ];
  }

  Map<String, Object?> toWire(FacetValueResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<FacetValueResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return FacetValueResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<FacetValueResult, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<FacetValueResult, Object?>? _descriptorByPointer(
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
