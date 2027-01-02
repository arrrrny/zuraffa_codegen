// dart format width=80
part of 'range.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Range implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const Range.fromTrusted({required this.start, this.end, this.limit});

  final int start;

  final int? end;

  final int? limit;

  static const RangeLenses lenses = RangeLenses();

  static const ZorphyValueDescriptor<Range> descriptor = _RangeDescriptor._();

  static const String startPointer = '/start';

  static const String endPointer = '/end';

  static const String limitPointer = '/limit';

  RangeCopyWith get copyWith => _RangeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Range &&
        this.start == other.start &&
        this.end == other.end &&
        this.limit == other.limit;
  }

  @override
  int get hashCode => Object.hashAll([start, end, limit]);

  @override
  String toString() => 'Range(start: ${start}, end: ${end}, limit: ${limit})';

  static ZorphyBoundaryResult<Range> fromWire(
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
      return BoundaryErr<Range>(
        targetType: 'Range',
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
        if (!<String>{'start', 'end', 'limit'}.contains(key)) {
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
    final Object? raw_start = rawMap['start'];
    final int? _start = _boundaryAs<int>(raw_start, startPointer, violations);
    final Object? raw_end = rawMap['end'];
    int? _end;
    if (raw_end != null) {
      _end = _boundaryAs<int>(raw_end, endPointer, violations);
    }
    final Object? raw_limit = rawMap['limit'];
    int? _limit;
    if (raw_limit != null) {
      _limit = _boundaryAs<int>(raw_limit, limitPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<Range>(targetType: 'Range', violations: violations);
    }
    return BoundaryOk<Range>(
      Range.fromTrusted(start: _start!, end: _end, limit: _limit),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Range',
      );
    }
    final map = <String, Object?>{};
    map['start'] = this.start;
    final _end = this.end;
    if (_end != null) {
      map['end'] = _end;
    }
    final _limit = this.limit;
    if (_limit != null) {
      map['limit'] = _limit;
    }
    return map;
  }

  static ZorphyBoundaryResult<Range> fromJson(Map<String, dynamic> json) {
    return Range.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Range].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Range, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      startPointer => ZorphyLens<Range, Object?>(
        path: startPointer,
        get: (root) => root.start,
        set: (root, value) => root.copyWith(start: value as int),
      ),
      endPointer => ZorphyLens<Range, Object?>(
        path: endPointer,
        get: (root) => root.end,
        set: (root, value) => root.copyWith(end: value as int?),
      ),
      limitPointer => ZorphyLens<Range, Object?>(
        path: limitPointer,
        get: (root) => root.limit,
        set: (root, value) => root.copyWith(limit: value as int?),
      ),
      _ => null,
    };
  }
}

abstract interface class RangeCopyWith {
  Range call({int? start, Object? end = _sentinel, Object? limit = _sentinel});
}

final class _RangeCopyWith implements RangeCopyWith {
  const _RangeCopyWith(this._value);

  final Range _value;

  @override
  Range call({
    Object? start,
    Object? end = _sentinel,
    Object? limit = _sentinel,
  }) {
    _value;
    return Range.fromTrusted(
      start: start == null ? _value.start : start as int,
      end: _zorphyCopyWithIdentical(end, _sentinel) ? _value.end : end as int?,
      limit: _zorphyCopyWithIdentical(limit, _sentinel)
          ? _value.limit
          : limit as int?,
    );
  }
}

class RangeMockData {
  RangeMockData._();

  static Range single({int seed = 0, int depth = 0}) {
    return Range.fromTrusted(
      start: seed % 97 + 538,
      end: seed % 97 + 571,
      limit: seed % 97 + 443,
    );
  }

  static Range? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Range> list({int count = 10}) {
    return List<Range>.generate(count, (index) => single(seed: index));
  }
}

class RangeWireFixtures {
  RangeWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RangeMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('start'));
    maps.add(Map<String, Object?>.of(base)..['start'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..['end'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..['limit'] = 'not-an-int');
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

/// Typed lenses over [Range] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Range.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RangeLenses {
  const RangeLenses();

  ZorphyLens<Range, int> get start => const ZorphyLens<Range, int>(
    path: Range.startPointer,
    get: _getStart,
    set: _setStart,
  );

  static int _getStart(Range root) => root.start;

  static Range _setStart(Range root, int value) => root.copyWith(start: value);

  ZorphyLens<Range, int?> get end => const ZorphyLens<Range, int?>(
    path: Range.endPointer,
    get: _getEnd,
    set: _setEnd,
  );

  static int? _getEnd(Range root) => root.end;

  static Range _setEnd(Range root, int? value) => root.copyWith(end: value);

  ZorphyLens<Range, int?> get limit => const ZorphyLens<Range, int?>(
    path: Range.limitPointer,
    get: _getLimit,
    set: _setLimit,
  );

  static int? _getLimit(Range root) => root.limit;

  static Range _setLimit(Range root, int? value) => root.copyWith(limit: value);
}

/// Typed field descriptors over [Range] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RangeFields.all`.
abstract final class RangeFields {
  static const ZorphyField<Range, int> start = ZorphyField<Range, int>(
    name: 'start',
    jsonKey: 'start',
    pointer: Range.startPointer,
    get: _getStart,
    set: _setStart,
  );

  static const ZorphyField<Range, int?> end = ZorphyField<Range, int?>(
    name: 'end',
    jsonKey: 'end',
    pointer: Range.endPointer,
    get: _getEnd,
    set: _setEnd,
  );

  static const ZorphyField<Range, int?> limit = ZorphyField<Range, int?>(
    name: 'limit',
    jsonKey: 'limit',
    pointer: Range.limitPointer,
    get: _getLimit,
    set: _setLimit,
  );

  static final List<ZorphyField<Range, Object?>> all = List.unmodifiable([
    start.asObject,
    end.asObject,
    limit.asObject,
  ]);

  static int _getStart(Range root) => root.start;

  static Range _setStart(Range root, int value) => root.copyWith(start: value);

  static int? _getEnd(Range root) => root.end;

  static Range _setEnd(Range root, int? value) => root.copyWith(end: value);

  static int? _getLimit(Range root) => root.limit;

  static Range _setLimit(Range root, int? value) => root.copyWith(limit: value);
}

/// The reflection-free value descriptor for [Range] (arrrrny/zorphy#1167).
final class _RangeDescriptor implements ZorphyValueDescriptor<Range> {
  const _RangeDescriptor._();

  static final List<ZorphyDescriptorField<Range, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Range, Object?>(
      'start',
      (entity) => entity.start,
      (entity, value) => entity.copyWith(start: value as int),
    )),
    (ZorphyDescriptorField<Range, Object?>(
      'end',
      (entity) => entity.end,
      (entity, value) => entity.copyWith(end: value as int?),
    )),
    (ZorphyDescriptorField<Range, Object?>(
      'limit',
      (entity) => entity.limit,
      (entity, value) => entity.copyWith(limit: value as int?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Range.startPointer,
    Range.endPointer,
    Range.limitPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Range.startPointer,
    Range.endPointer,
    Range.limitPointer,
  ];

  String get typeName {
    return 'Range';
  }

  List<ZorphyDescriptorField<Range, Object?>> get fields {
    return [
      ZorphyDescriptorField<Range, Object?>(
        'start',
        (entity) => entity.start,
        (entity, value) => entity.copyWith(start: value as int),
      ),
      ZorphyDescriptorField<Range, Object?>(
        'end',
        (entity) => entity.end,
        (entity, value) => entity.copyWith(end: value as int?),
      ),
      ZorphyDescriptorField<Range, Object?>(
        'limit',
        (entity) => entity.limit,
        (entity, value) => entity.copyWith(limit: value as int?),
      ),
    ];
  }

  Map<String, Object?> toWire(Range entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Range> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Range.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<Range, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<Range, Object?>? _descriptorByPointer(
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
