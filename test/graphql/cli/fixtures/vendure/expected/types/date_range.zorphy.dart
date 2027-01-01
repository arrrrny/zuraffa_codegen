// dart format width=80
part of 'date_range.dart';

// ignore_for_file: type=lint
final class DateRange implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const DateRange.fromTrusted({required this.end, required this.start});

  final DateTime end;

  final DateTime start;

  static const DateRangeLenses lenses = DateRangeLenses();

  static const ZorphyValueDescriptor<DateRange> descriptor =
      _DateRangeDescriptor._();

  static const String endPointer = '/end';

  static const String startPointer = '/start';

  DateRangeCopyWith get copyWith => _DateRangeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DateRange &&
        this.end == other.end &&
        this.start == other.start;
  }

  @override
  int get hashCode => Object.hashAll([end, start]);

  @override
  String toString() => 'DateRange(end: ${end}, start: ${start})';

  static ZorphyBoundaryResult<DateRange> fromWire(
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
      return BoundaryErr<DateRange>(
        targetType: 'DateRange',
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
    final DateTime? _end = _boundaryDateTime(raw_end, endPointer, violations);
    final Object? raw_start = rawMap['start'];
    final DateTime? _start = _boundaryDateTime(
      raw_start,
      startPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<DateRange>(
        targetType: 'DateRange',
        violations: violations,
      );
    }
    return BoundaryOk<DateRange>(
      DateRange.fromTrusted(end: _end!, start: _start!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding DateRange',
      );
    }
    final map = <String, Object?>{};
    map['end'] = this.end.toIso8601String();
    map['start'] = this.start.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<DateRange> fromJson(Map<String, dynamic> json) {
    return DateRange.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [DateRange].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<DateRange, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      endPointer => ZorphyLens<DateRange, Object?>(
        path: endPointer,
        get: (root) => root.end,
        set: (root, value) => root.copyWith(end: value as DateTime),
      ),
      startPointer => ZorphyLens<DateRange, Object?>(
        path: startPointer,
        get: (root) => root.start,
        set: (root, value) => root.copyWith(start: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class DateRangeCopyWith {
  DateRange call({DateTime? end, DateTime? start});
}

final class _DateRangeCopyWith implements DateRangeCopyWith {
  const _DateRangeCopyWith(this._value);

  final DateRange _value;

  @override
  DateRange call({Object? end, Object? start}) {
    _value;
    return DateRange.fromTrusted(
      end: end == null ? _value.end : end as DateTime,
      start: start == null ? _value.start : start as DateTime,
    );
  }
}

class DateRangeMockData {
  DateRangeMockData._();

  static DateRange single({int seed = 0, int depth = 0}) {
    return DateRange.fromTrusted(
      end: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 571)),
      start: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 538)),
    );
  }

  static DateRange? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<DateRange> list({int count = 10}) {
    return List<DateRange>.generate(count, (index) => single(seed: index));
  }
}

class DateRangeWireFixtures {
  DateRangeWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return DateRangeMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('end'));
    maps.add(Map<String, Object?>.of(base)..['end'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('start'));
    maps.add(Map<String, Object?>.of(base)..['start'] = 'not-a-datetime');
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

DateTime? _boundaryDateTime(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      return parsed;
    }
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'DateTime (ISO-8601 String)',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [DateRange] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `DateRange.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DateRangeLenses {
  const DateRangeLenses();

  ZorphyLens<DateRange, DateTime> get end =>
      const ZorphyLens<DateRange, DateTime>(
        path: DateRange.endPointer,
        get: _getEnd,
        set: _setEnd,
      );

  static DateTime _getEnd(DateRange root) => root.end;

  static DateRange _setEnd(DateRange root, DateTime value) =>
      root.copyWith(end: value);

  ZorphyLens<DateRange, DateTime> get start =>
      const ZorphyLens<DateRange, DateTime>(
        path: DateRange.startPointer,
        get: _getStart,
        set: _setStart,
      );

  static DateTime _getStart(DateRange root) => root.start;

  static DateRange _setStart(DateRange root, DateTime value) =>
      root.copyWith(start: value);
}

/// Typed field descriptors over [DateRange] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DateRangeFields.all`.
abstract final class DateRangeFields {
  static const ZorphyField<DateRange, DateTime> end =
      ZorphyField<DateRange, DateTime>(
        name: 'end',
        jsonKey: 'end',
        pointer: DateRange.endPointer,
        get: _getEnd,
        set: _setEnd,
      );

  static const ZorphyField<DateRange, DateTime> start =
      ZorphyField<DateRange, DateTime>(
        name: 'start',
        jsonKey: 'start',
        pointer: DateRange.startPointer,
        get: _getStart,
        set: _setStart,
      );

  static final List<ZorphyField<DateRange, Object?>> all = List.unmodifiable([
    end.asObject,
    start.asObject,
  ]);

  static DateTime _getEnd(DateRange root) => root.end;

  static DateRange _setEnd(DateRange root, DateTime value) =>
      root.copyWith(end: value);

  static DateTime _getStart(DateRange root) => root.start;

  static DateRange _setStart(DateRange root, DateTime value) =>
      root.copyWith(start: value);
}

/// The reflection-free value descriptor for [DateRange] (arrrrny/zorphy#1167).
final class _DateRangeDescriptor implements ZorphyValueDescriptor<DateRange> {
  const _DateRangeDescriptor._();

  static final List<ZorphyDescriptorField<DateRange, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<DateRange, Object?>(
      'end',
      (entity) => entity.end,
      (entity, value) => entity.copyWith(end: value as DateTime),
    )),
    (ZorphyDescriptorField<DateRange, Object?>(
      'start',
      (entity) => entity.start,
      (entity, value) => entity.copyWith(start: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    DateRange.endPointer,
    DateRange.startPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    DateRange.endPointer,
    DateRange.startPointer,
  ];

  String get typeName {
    return 'DateRange';
  }

  List<ZorphyDescriptorField<DateRange, Object?>> get fields {
    return [
      ZorphyDescriptorField<DateRange, Object?>(
        'end',
        (entity) => entity.end,
        (entity, value) => entity.copyWith(end: value as DateTime),
      ),
      ZorphyDescriptorField<DateRange, Object?>(
        'start',
        (entity) => entity.start,
        (entity, value) => entity.copyWith(start: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(DateRange entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<DateRange> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return DateRange.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<DateRange, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<DateRange, Object?>? _descriptorByPointer(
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
