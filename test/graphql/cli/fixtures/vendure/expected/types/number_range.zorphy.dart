// dart format width=80
part of 'number_range.dart';

// ignore_for_file: type=lint
final class NumberRange implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const NumberRange.fromTrusted({required this.end, required this.start});

  final double end;

  final double start;

  static const NumberRangeLenses lenses = NumberRangeLenses();

  static const ZorphyValueDescriptor<NumberRange> descriptor =
      _NumberRangeDescriptor._();

  static const String endPointer = '/end';

  static const String startPointer = '/start';

  NumberRangeCopyWith get copyWith => _NumberRangeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NumberRange &&
        this.end == other.end &&
        this.start == other.start;
  }

  @override
  int get hashCode => Object.hashAll([end, start]);

  @override
  String toString() => 'NumberRange(end: ${end}, start: ${start})';

  static ZorphyBoundaryResult<NumberRange> fromWire(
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
      return BoundaryErr<NumberRange>(
        targetType: 'NumberRange',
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
        if (!<String>{'end', 'start'}.contains(key)) {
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
    final Object? raw_end = rawMap['end'];
    final double? _end = _boundaryDouble(raw_end, endPointer, violations);
    final Object? raw_start = rawMap['start'];
    final double? _start = _boundaryDouble(raw_start, startPointer, violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<NumberRange>(
        targetType: 'NumberRange',
        violations: violations,
      );
    }
    return BoundaryOk<NumberRange>(
      NumberRange.fromTrusted(end: _end!, start: _start!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding NumberRange',
      );
    }
    final map = <String, Object?>{};
    map['end'] = this.end;
    map['start'] = this.start;
    return map;
  }

  static ZorphyBoundaryResult<NumberRange> fromJson(Map<String, dynamic> json) {
    return NumberRange.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [NumberRange].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<NumberRange, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      endPointer => ZorphyLens<NumberRange, Object?>(
        path: endPointer,
        get: (root) => root.end,
        set: (root, value) => root.copyWith(end: value as double),
      ),
      startPointer => ZorphyLens<NumberRange, Object?>(
        path: startPointer,
        get: (root) => root.start,
        set: (root, value) => root.copyWith(start: value as double),
      ),
      _ => null,
    };
  }
}

abstract interface class NumberRangeCopyWith {
  NumberRange call({double? end, double? start});
}

final class _NumberRangeCopyWith implements NumberRangeCopyWith {
  const _NumberRangeCopyWith(this._value);

  final NumberRange _value;

  @override
  NumberRange call({Object? end, Object? start}) {
    _value;
    return NumberRange.fromTrusted(
      end: end == null ? _value.end : end as double,
      start: start == null ? _value.start : start as double,
    );
  }
}

class NumberRangeMockData {
  NumberRangeMockData._();

  static NumberRange single({int seed = 0, int depth = 0}) {
    return NumberRange.fromTrusted(
      end: (seed % 97 + 571).toDouble() + 0.5,
      start: (seed % 97 + 538).toDouble() + 0.5,
    );
  }

  static NumberRange? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<NumberRange> list({int count = 10}) {
    return List<NumberRange>.generate(count, (index) => single(seed: index));
  }
}

class NumberRangeWireFixtures {
  NumberRangeWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return NumberRangeMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('end'));
    maps.add(Map<String, Object?>.of(base)..['end'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('start'));
    maps.add(Map<String, Object?>.of(base)..['start'] = 'not-a-number');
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

/// Typed lenses over [NumberRange] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `NumberRange.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class NumberRangeLenses {
  const NumberRangeLenses();

  ZorphyLens<NumberRange, double> get end =>
      const ZorphyLens<NumberRange, double>(
        path: NumberRange.endPointer,
        get: _getEnd,
        set: _setEnd,
      );

  static double _getEnd(NumberRange root) => root.end;

  static NumberRange _setEnd(NumberRange root, double value) =>
      root.copyWith(end: value);

  ZorphyLens<NumberRange, double> get start =>
      const ZorphyLens<NumberRange, double>(
        path: NumberRange.startPointer,
        get: _getStart,
        set: _setStart,
      );

  static double _getStart(NumberRange root) => root.start;

  static NumberRange _setStart(NumberRange root, double value) =>
      root.copyWith(start: value);
}

/// Typed field descriptors over [NumberRange] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `NumberRangeFields.all`.
abstract final class NumberRangeFields {
  static const ZorphyField<NumberRange, double> end =
      ZorphyField<NumberRange, double>(
        name: 'end',
        jsonKey: 'end',
        pointer: NumberRange.endPointer,
        get: _getEnd,
        set: _setEnd,
      );

  static const ZorphyField<NumberRange, double> start =
      ZorphyField<NumberRange, double>(
        name: 'start',
        jsonKey: 'start',
        pointer: NumberRange.startPointer,
        get: _getStart,
        set: _setStart,
      );

  static final List<ZorphyField<NumberRange, Object?>> all = List.unmodifiable([
    end.asObject,
    start.asObject,
  ]);

  static double _getEnd(NumberRange root) => root.end;

  static NumberRange _setEnd(NumberRange root, double value) =>
      root.copyWith(end: value);

  static double _getStart(NumberRange root) => root.start;

  static NumberRange _setStart(NumberRange root, double value) =>
      root.copyWith(start: value);
}

/// The reflection-free value descriptor for [NumberRange] (arrrrny/zorphy#1167).
final class _NumberRangeDescriptor
    implements ZorphyValueDescriptor<NumberRange> {
  const _NumberRangeDescriptor._();

  static final List<ZorphyDescriptorField<NumberRange, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<NumberRange, Object?>(
      'end',
      (entity) => entity.end,
      (entity, value) => entity.copyWith(end: value as double),
    )),
    (ZorphyDescriptorField<NumberRange, Object?>(
      'start',
      (entity) => entity.start,
      (entity, value) => entity.copyWith(start: value as double),
    )),
  ];

  static final List<String> _descriptorPointers = [
    NumberRange.endPointer,
    NumberRange.startPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    NumberRange.endPointer,
    NumberRange.startPointer,
  ];

  String get typeName {
    return 'NumberRange';
  }

  List<ZorphyDescriptorField<NumberRange, Object?>> get fields {
    return [
      ZorphyDescriptorField<NumberRange, Object?>(
        'end',
        (entity) => entity.end,
        (entity, value) => entity.copyWith(end: value as double),
      ),
      ZorphyDescriptorField<NumberRange, Object?>(
        'start',
        (entity) => entity.start,
        (entity, value) => entity.copyWith(start: value as double),
      ),
    ];
  }

  Map<String, Object?> toWire(NumberRange entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<NumberRange> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return NumberRange.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<NumberRange, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<NumberRange, Object?>? _descriptorByPointer(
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
