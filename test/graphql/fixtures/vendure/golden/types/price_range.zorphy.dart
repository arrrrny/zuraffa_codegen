// dart format width=80
part of 'price_range.dart';

// ignore_for_file: type=lint
final class PriceRange implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const PriceRange.fromTrusted({required this.max, required this.min});

  final ZfaMoney max;

  final ZfaMoney min;

  static const PriceRangeLenses lenses = PriceRangeLenses();

  static const ZorphyValueDescriptor<PriceRange> descriptor =
      _PriceRangeDescriptor._();

  static const String maxPointer = '/max';

  static const String minPointer = '/min';

  PriceRangeCopyWith get copyWith => _PriceRangeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PriceRange &&
        this.max == other.max &&
        this.min == other.min;
  }

  @override
  int get hashCode => Object.hashAll([max, min]);

  @override
  String toString() => 'PriceRange(max: ${max}, min: ${min})';

  static ZorphyBoundaryResult<PriceRange> fromWire(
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
      return BoundaryErr<PriceRange>(
        targetType: 'PriceRange',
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
        if (!<String>{'max', 'min'}.contains(key)) {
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
    final Object? raw_max = rawMap['max'];
    ZfaMoney? _max;
    final map_max = _boundaryObject(raw_max, maxPointer, violations);
    if (map_max != null) {
      ZfaMoney.fromWire(
        map_max,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _max = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, maxPointer)),
      );
    }
    final Object? raw_min = rawMap['min'];
    ZfaMoney? _min;
    final map_min = _boundaryObject(raw_min, minPointer, violations);
    if (map_min != null) {
      ZfaMoney.fromWire(
        map_min,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _min = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, minPointer)),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<PriceRange>(
        targetType: 'PriceRange',
        violations: violations,
      );
    }
    return BoundaryOk<PriceRange>(
      PriceRange.fromTrusted(max: _max!, min: _min!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding PriceRange',
      );
    }
    final map = <String, Object?>{};
    map['max'] = this.max.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['min'] = this.min.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<PriceRange> fromJson(Map<String, dynamic> json) {
    return PriceRange.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [PriceRange].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<PriceRange, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      maxPointer => ZorphyLens<PriceRange, Object?>(
        path: maxPointer,
        get: (root) => root.max,
        set: (root, value) => root.copyWith(max: value as ZfaMoney),
      ),
      minPointer => ZorphyLens<PriceRange, Object?>(
        path: minPointer,
        get: (root) => root.min,
        set: (root, value) => root.copyWith(min: value as ZfaMoney),
      ),
      _ => null,
    };
  }
}

abstract interface class PriceRangeCopyWith {
  PriceRange call({ZfaMoney? max, ZfaMoney? min});
}

final class _PriceRangeCopyWith implements PriceRangeCopyWith {
  const _PriceRangeCopyWith(this._value);

  final PriceRange _value;

  @override
  PriceRange call({Object? max, Object? min}) {
    _value;
    return PriceRange.fromTrusted(
      max: max == null ? _value.max : max as ZfaMoney,
      min: min == null ? _value.min : min as ZfaMoney,
    );
  }
}

class PriceRangeMockData {
  PriceRangeMockData._();

  static PriceRange single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'PriceRangeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return PriceRange.fromTrusted(
      max: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      min: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static PriceRange? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<PriceRange> list({int count = 10}) {
    return List<PriceRange>.generate(count, (index) => single(seed: index));
  }
}

class PriceRangeWireFixtures {
  PriceRangeWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return PriceRangeMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('max'));
    maps.add(Map<String, Object?>.of(base)..remove('min'));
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

/// Typed lenses over [PriceRange] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PriceRange.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PriceRangeLenses {
  const PriceRangeLenses();

  ZorphyLens<PriceRange, ZfaMoney> get max =>
      const ZorphyLens<PriceRange, ZfaMoney>(
        path: PriceRange.maxPointer,
        get: _getMax,
        set: _setMax,
      );

  static ZfaMoney _getMax(PriceRange root) => root.max;

  static PriceRange _setMax(PriceRange root, ZfaMoney value) =>
      root.copyWith(max: value);

  ZorphyLens<PriceRange, ZfaMoney> get min =>
      const ZorphyLens<PriceRange, ZfaMoney>(
        path: PriceRange.minPointer,
        get: _getMin,
        set: _setMin,
      );

  static ZfaMoney _getMin(PriceRange root) => root.min;

  static PriceRange _setMin(PriceRange root, ZfaMoney value) =>
      root.copyWith(min: value);
}

/// Typed field descriptors over [PriceRange] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PriceRangeFields.all`.
abstract final class PriceRangeFields {
  static const ZorphyField<PriceRange, ZfaMoney> max =
      ZorphyField<PriceRange, ZfaMoney>(
        name: 'max',
        jsonKey: 'max',
        pointer: PriceRange.maxPointer,
        get: _getMax,
        set: _setMax,
      );

  static const ZorphyField<PriceRange, ZfaMoney> min =
      ZorphyField<PriceRange, ZfaMoney>(
        name: 'min',
        jsonKey: 'min',
        pointer: PriceRange.minPointer,
        get: _getMin,
        set: _setMin,
      );

  static final List<ZorphyField<PriceRange, Object?>> all = List.unmodifiable([
    max.asObject,
    min.asObject,
  ]);

  static ZfaMoney _getMax(PriceRange root) => root.max;

  static PriceRange _setMax(PriceRange root, ZfaMoney value) =>
      root.copyWith(max: value);

  static ZfaMoney _getMin(PriceRange root) => root.min;

  static PriceRange _setMin(PriceRange root, ZfaMoney value) =>
      root.copyWith(min: value);
}

/// The reflection-free value descriptor for [PriceRange] (arrrrny/zorphy#1167).
final class _PriceRangeDescriptor implements ZorphyValueDescriptor<PriceRange> {
  const _PriceRangeDescriptor._();

  static final List<ZorphyDescriptorField<PriceRange, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<PriceRange, Object?>(
      'max',
      (entity) => entity.max,
      (entity, value) => entity.copyWith(max: value as ZfaMoney),
    )),
    (ZorphyDescriptorField<PriceRange, Object?>(
      'min',
      (entity) => entity.min,
      (entity, value) => entity.copyWith(min: value as ZfaMoney),
    )),
  ];

  static final List<String> _descriptorPointers = [
    PriceRange.maxPointer,
    PriceRange.minPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    PriceRange.maxPointer,
    PriceRange.minPointer,
  ];

  String get typeName {
    return 'PriceRange';
  }

  List<ZorphyDescriptorField<PriceRange, Object?>> get fields {
    return [
      ZorphyDescriptorField<PriceRange, Object?>(
        'max',
        (entity) => entity.max,
        (entity, value) => entity.copyWith(max: value as ZfaMoney),
      ),
      ZorphyDescriptorField<PriceRange, Object?>(
        'min',
        (entity) => entity.min,
        (entity, value) => entity.copyWith(min: value as ZfaMoney),
      ),
    ];
  }

  Map<String, Object?> toWire(PriceRange entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<PriceRange> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return PriceRange.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<PriceRange, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<PriceRange, Object?>? _descriptorByPointer(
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
