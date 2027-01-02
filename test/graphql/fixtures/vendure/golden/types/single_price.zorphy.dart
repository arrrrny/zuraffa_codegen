// dart format width=80
part of 'single_price.dart';

// ignore_for_file: type=lint
final class SinglePrice implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SinglePrice.fromTrusted({required this.value});

  final ZfaMoney value;

  static const SinglePriceLenses lenses = SinglePriceLenses();

  static const ZorphyValueDescriptor<SinglePrice> descriptor =
      _SinglePriceDescriptor._();

  static const String valuePointer = '/value';

  SinglePriceCopyWith get copyWith => _SinglePriceCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SinglePrice && this.value == other.value;
  }

  @override
  int get hashCode => Object.hashAll([value]);

  @override
  String toString() => 'SinglePrice(value: ${value})';

  static ZorphyBoundaryResult<SinglePrice> fromWire(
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
      return BoundaryErr<SinglePrice>(
        targetType: 'SinglePrice',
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
        if (!<String>{'value'}.contains(key)) {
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
    final Object? raw_value = rawMap['value'];
    ZfaMoney? _value;
    final map_value = _boundaryObject(raw_value, valuePointer, violations);
    if (map_value != null) {
      ZfaMoney.fromWire(
        map_value,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _value = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, valuePointer)),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SinglePrice>(
        targetType: 'SinglePrice',
        violations: violations,
      );
    }
    return BoundaryOk<SinglePrice>(SinglePrice.fromTrusted(value: _value!));
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SinglePrice',
      );
    }
    final map = <String, Object?>{};
    map['value'] = this.value.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<SinglePrice> fromJson(Map<String, dynamic> json) {
    return SinglePrice.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SinglePrice].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SinglePrice, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      valuePointer => ZorphyLens<SinglePrice, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as ZfaMoney),
      ),
      _ => null,
    };
  }
}

abstract interface class SinglePriceCopyWith {
  SinglePrice call({ZfaMoney? value});
}

final class _SinglePriceCopyWith implements SinglePriceCopyWith {
  const _SinglePriceCopyWith(this._value);

  final SinglePrice _value;

  @override
  SinglePrice call({Object? value}) {
    _value;
    return SinglePrice.fromTrusted(
      value: value == null ? _value.value : value as ZfaMoney,
    );
  }
}

class SinglePriceMockData {
  SinglePriceMockData._();

  static SinglePrice single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SinglePriceMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SinglePrice.fromTrusted(
      value: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static SinglePrice? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SinglePrice> list({int count = 10}) {
    return List<SinglePrice>.generate(count, (index) => single(seed: index));
  }
}

class SinglePriceWireFixtures {
  SinglePriceWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SinglePriceMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('value'));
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

/// Typed lenses over [SinglePrice] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SinglePrice.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SinglePriceLenses {
  const SinglePriceLenses();

  ZorphyLens<SinglePrice, ZfaMoney> get value =>
      const ZorphyLens<SinglePrice, ZfaMoney>(
        path: SinglePrice.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static ZfaMoney _getValue(SinglePrice root) => root.value;

  static SinglePrice _setValue(SinglePrice root, ZfaMoney value) =>
      root.copyWith(value: value);
}

/// Typed field descriptors over [SinglePrice] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SinglePriceFields.all`.
abstract final class SinglePriceFields {
  static const ZorphyField<SinglePrice, ZfaMoney> value =
      ZorphyField<SinglePrice, ZfaMoney>(
        name: 'value',
        jsonKey: 'value',
        pointer: SinglePrice.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static final List<ZorphyField<SinglePrice, Object?>> all = List.unmodifiable([
    value.asObject,
  ]);

  static ZfaMoney _getValue(SinglePrice root) => root.value;

  static SinglePrice _setValue(SinglePrice root, ZfaMoney value) =>
      root.copyWith(value: value);
}

/// The reflection-free value descriptor for [SinglePrice] (arrrrny/zorphy#1167).
final class _SinglePriceDescriptor
    implements ZorphyValueDescriptor<SinglePrice> {
  const _SinglePriceDescriptor._();

  static final List<ZorphyDescriptorField<SinglePrice, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SinglePrice, Object?>(
      'value',
      (entity) => entity.value,
      (entity, value) => entity.copyWith(value: value as ZfaMoney),
    )),
  ];

  static final List<String> _descriptorPointers = [SinglePrice.valuePointer];

  static final List<String> _descriptorWirePointers = [
    SinglePrice.valuePointer,
  ];

  String get typeName {
    return 'SinglePrice';
  }

  List<ZorphyDescriptorField<SinglePrice, Object?>> get fields {
    return [
      ZorphyDescriptorField<SinglePrice, Object?>(
        'value',
        (entity) => entity.value,
        (entity, value) => entity.copyWith(value: value as ZfaMoney),
      ),
    ];
  }

  Map<String, Object?> toWire(SinglePrice entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SinglePrice> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SinglePrice.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SinglePrice, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SinglePrice, Object?>? _descriptorByPointer(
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
