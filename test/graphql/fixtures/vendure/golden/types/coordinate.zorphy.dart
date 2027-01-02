// dart format width=80
part of 'coordinate.dart';

// ignore_for_file: type=lint
final class Coordinate implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const Coordinate.fromTrusted({required this.x, required this.y});

  final double x;

  final double y;

  static const CoordinateLenses lenses = CoordinateLenses();

  static const ZorphyValueDescriptor<Coordinate> descriptor =
      _CoordinateDescriptor._();

  static const String xPointer = '/x';

  static const String yPointer = '/y';

  CoordinateCopyWith get copyWith => _CoordinateCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Coordinate && this.x == other.x && this.y == other.y;
  }

  @override
  int get hashCode => Object.hashAll([x, y]);

  @override
  String toString() => 'Coordinate(x: ${x}, y: ${y})';

  static ZorphyBoundaryResult<Coordinate> fromWire(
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
      return BoundaryErr<Coordinate>(
        targetType: 'Coordinate',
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
        if (!<String>{'x', 'y'}.contains(key)) {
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
    final Object? raw_x = rawMap['x'];
    final double? _x = _boundaryDouble(raw_x, xPointer, violations);
    final Object? raw_y = rawMap['y'];
    final double? _y = _boundaryDouble(raw_y, yPointer, violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<Coordinate>(
        targetType: 'Coordinate',
        violations: violations,
      );
    }
    return BoundaryOk<Coordinate>(Coordinate.fromTrusted(x: _x!, y: _y!));
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Coordinate',
      );
    }
    final map = <String, Object?>{};
    map['x'] = this.x;
    map['y'] = this.y;
    return map;
  }

  static ZorphyBoundaryResult<Coordinate> fromJson(Map<String, dynamic> json) {
    return Coordinate.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Coordinate].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Coordinate, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      xPointer => ZorphyLens<Coordinate, Object?>(
        path: xPointer,
        get: (root) => root.x,
        set: (root, value) => root.copyWith(x: value as double),
      ),
      yPointer => ZorphyLens<Coordinate, Object?>(
        path: yPointer,
        get: (root) => root.y,
        set: (root, value) => root.copyWith(y: value as double),
      ),
      _ => null,
    };
  }
}

abstract interface class CoordinateCopyWith {
  Coordinate call({double? x, double? y});
}

final class _CoordinateCopyWith implements CoordinateCopyWith {
  const _CoordinateCopyWith(this._value);

  final Coordinate _value;

  @override
  Coordinate call({Object? x, Object? y}) {
    _value;
    return Coordinate.fromTrusted(
      x: x == null ? _value.x : x as double,
      y: y == null ? _value.y : y as double,
    );
  }
}

class CoordinateMockData {
  CoordinateMockData._();

  static Coordinate single({int seed = 0, int depth = 0}) {
    return Coordinate.fromTrusted(
      x: (seed % 97 + 120).toDouble() + 0.5,
      y: (seed % 97 + 121).toDouble() + 0.5,
    );
  }

  static Coordinate? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Coordinate> list({int count = 10}) {
    return List<Coordinate>.generate(count, (index) => single(seed: index));
  }
}

class CoordinateWireFixtures {
  CoordinateWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CoordinateMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('x'));
    maps.add(Map<String, Object?>.of(base)..['x'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('y'));
    maps.add(Map<String, Object?>.of(base)..['y'] = 'not-a-number');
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

/// Typed lenses over [Coordinate] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Coordinate.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CoordinateLenses {
  const CoordinateLenses();

  ZorphyLens<Coordinate, double> get x => const ZorphyLens<Coordinate, double>(
    path: Coordinate.xPointer,
    get: _getX,
    set: _setX,
  );

  static double _getX(Coordinate root) => root.x;

  static Coordinate _setX(Coordinate root, double value) =>
      root.copyWith(x: value);

  ZorphyLens<Coordinate, double> get y => const ZorphyLens<Coordinate, double>(
    path: Coordinate.yPointer,
    get: _getY,
    set: _setY,
  );

  static double _getY(Coordinate root) => root.y;

  static Coordinate _setY(Coordinate root, double value) =>
      root.copyWith(y: value);
}

/// Typed field descriptors over [Coordinate] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CoordinateFields.all`.
abstract final class CoordinateFields {
  static const ZorphyField<Coordinate, double> x =
      ZorphyField<Coordinate, double>(
        name: 'x',
        jsonKey: 'x',
        pointer: Coordinate.xPointer,
        get: _getX,
        set: _setX,
      );

  static const ZorphyField<Coordinate, double> y =
      ZorphyField<Coordinate, double>(
        name: 'y',
        jsonKey: 'y',
        pointer: Coordinate.yPointer,
        get: _getY,
        set: _setY,
      );

  static final List<ZorphyField<Coordinate, Object?>> all = List.unmodifiable([
    x.asObject,
    y.asObject,
  ]);

  static double _getX(Coordinate root) => root.x;

  static Coordinate _setX(Coordinate root, double value) =>
      root.copyWith(x: value);

  static double _getY(Coordinate root) => root.y;

  static Coordinate _setY(Coordinate root, double value) =>
      root.copyWith(y: value);
}

/// The reflection-free value descriptor for [Coordinate] (arrrrny/zorphy#1167).
final class _CoordinateDescriptor implements ZorphyValueDescriptor<Coordinate> {
  const _CoordinateDescriptor._();

  static final List<ZorphyDescriptorField<Coordinate, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Coordinate, Object?>(
      'x',
      (entity) => entity.x,
      (entity, value) => entity.copyWith(x: value as double),
    )),
    (ZorphyDescriptorField<Coordinate, Object?>(
      'y',
      (entity) => entity.y,
      (entity, value) => entity.copyWith(y: value as double),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Coordinate.xPointer,
    Coordinate.yPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Coordinate.xPointer,
    Coordinate.yPointer,
  ];

  String get typeName {
    return 'Coordinate';
  }

  List<ZorphyDescriptorField<Coordinate, Object?>> get fields {
    return [
      ZorphyDescriptorField<Coordinate, Object?>(
        'x',
        (entity) => entity.x,
        (entity, value) => entity.copyWith(x: value as double),
      ),
      ZorphyDescriptorField<Coordinate, Object?>(
        'y',
        (entity) => entity.y,
        (entity, value) => entity.copyWith(y: value as double),
      ),
    ];
  }

  Map<String, Object?> toWire(Coordinate entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Coordinate> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Coordinate.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<Coordinate, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<Coordinate, Object?>? _descriptorByPointer(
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
