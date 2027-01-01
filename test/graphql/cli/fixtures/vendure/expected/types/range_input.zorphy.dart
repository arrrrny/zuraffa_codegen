// dart format width=80
part of 'range_input.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class RangeInput implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const RangeInput.fromTrusted({required this.start, this.end, this.limit});

  final int start;

  final int? end;

  final int? limit;

  static const RangeInputLenses lenses = RangeInputLenses();

  static const ZorphyValueDescriptor<RangeInput> descriptor =
      _RangeInputDescriptor._();

  static const String startPointer = '/start';

  static const String endPointer = '/end';

  static const String limitPointer = '/limit';

  RangeInputCopyWith get copyWith => _RangeInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RangeInput &&
        this.start == other.start &&
        this.end == other.end &&
        this.limit == other.limit;
  }

  @override
  int get hashCode => Object.hashAll([start, end, limit]);

  @override
  String toString() =>
      'RangeInput(start: ${start}, end: ${end}, limit: ${limit})';

  static ZorphyBoundaryResult<RangeInput> fromWire(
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
      return BoundaryErr<RangeInput>(
        targetType: 'RangeInput',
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
      return BoundaryErr<RangeInput>(
        targetType: 'RangeInput',
        violations: violations,
      );
    }
    return BoundaryOk<RangeInput>(
      RangeInput.fromTrusted(start: _start!, end: _end, limit: _limit),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RangeInput',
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

  static ZorphyBoundaryResult<RangeInput> fromJson(Map<String, dynamic> json) {
    return RangeInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RangeInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RangeInput, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      startPointer => ZorphyLens<RangeInput, Object?>(
        path: startPointer,
        get: (root) => root.start,
        set: (root, value) => root.copyWith(start: value as int),
      ),
      endPointer => ZorphyLens<RangeInput, Object?>(
        path: endPointer,
        get: (root) => root.end,
        set: (root, value) => root.copyWith(end: value as int?),
      ),
      limitPointer => ZorphyLens<RangeInput, Object?>(
        path: limitPointer,
        get: (root) => root.limit,
        set: (root, value) => root.copyWith(limit: value as int?),
      ),
      _ => null,
    };
  }
}

abstract interface class RangeInputCopyWith {
  RangeInput call({
    int? start,
    Object? end = _sentinel,
    Object? limit = _sentinel,
  });
}

final class _RangeInputCopyWith implements RangeInputCopyWith {
  const _RangeInputCopyWith(this._value);

  final RangeInput _value;

  @override
  RangeInput call({
    Object? start,
    Object? end = _sentinel,
    Object? limit = _sentinel,
  }) {
    _value;
    return RangeInput.fromTrusted(
      start: start == null ? _value.start : start as int,
      end: _zorphyCopyWithIdentical(end, _sentinel) ? _value.end : end as int?,
      limit: _zorphyCopyWithIdentical(limit, _sentinel)
          ? _value.limit
          : limit as int?,
    );
  }
}

class RangeInputMockData {
  RangeInputMockData._();

  static RangeInput single({int seed = 0, int depth = 0}) {
    return RangeInput.fromTrusted(
      start: seed % 97 + 538,
      end: seed % 97 + 571,
      limit: seed % 97 + 443,
    );
  }

  static RangeInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RangeInput> list({int count = 10}) {
    return List<RangeInput>.generate(count, (index) => single(seed: index));
  }
}

class RangeInputWireFixtures {
  RangeInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RangeInputMockData.single(seed: seed).toWire();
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

/// Typed lenses over [RangeInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RangeInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RangeInputLenses {
  const RangeInputLenses();

  ZorphyLens<RangeInput, int> get start => const ZorphyLens<RangeInput, int>(
    path: RangeInput.startPointer,
    get: _getStart,
    set: _setStart,
  );

  static int _getStart(RangeInput root) => root.start;

  static RangeInput _setStart(RangeInput root, int value) =>
      root.copyWith(start: value);

  ZorphyLens<RangeInput, int?> get end => const ZorphyLens<RangeInput, int?>(
    path: RangeInput.endPointer,
    get: _getEnd,
    set: _setEnd,
  );

  static int? _getEnd(RangeInput root) => root.end;

  static RangeInput _setEnd(RangeInput root, int? value) =>
      root.copyWith(end: value);

  ZorphyLens<RangeInput, int?> get limit => const ZorphyLens<RangeInput, int?>(
    path: RangeInput.limitPointer,
    get: _getLimit,
    set: _setLimit,
  );

  static int? _getLimit(RangeInput root) => root.limit;

  static RangeInput _setLimit(RangeInput root, int? value) =>
      root.copyWith(limit: value);
}

/// Typed field descriptors over [RangeInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RangeInputFields.all`.
abstract final class RangeInputFields {
  static const ZorphyField<RangeInput, int> start =
      ZorphyField<RangeInput, int>(
        name: 'start',
        jsonKey: 'start',
        pointer: RangeInput.startPointer,
        get: _getStart,
        set: _setStart,
      );

  static const ZorphyField<RangeInput, int?> end =
      ZorphyField<RangeInput, int?>(
        name: 'end',
        jsonKey: 'end',
        pointer: RangeInput.endPointer,
        get: _getEnd,
        set: _setEnd,
      );

  static const ZorphyField<RangeInput, int?> limit =
      ZorphyField<RangeInput, int?>(
        name: 'limit',
        jsonKey: 'limit',
        pointer: RangeInput.limitPointer,
        get: _getLimit,
        set: _setLimit,
      );

  static final List<ZorphyField<RangeInput, Object?>> all = List.unmodifiable([
    start.asObject,
    end.asObject,
    limit.asObject,
  ]);

  static int _getStart(RangeInput root) => root.start;

  static RangeInput _setStart(RangeInput root, int value) =>
      root.copyWith(start: value);

  static int? _getEnd(RangeInput root) => root.end;

  static RangeInput _setEnd(RangeInput root, int? value) =>
      root.copyWith(end: value);

  static int? _getLimit(RangeInput root) => root.limit;

  static RangeInput _setLimit(RangeInput root, int? value) =>
      root.copyWith(limit: value);
}

/// The reflection-free value descriptor for [RangeInput] (arrrrny/zorphy#1167).
final class _RangeInputDescriptor implements ZorphyValueDescriptor<RangeInput> {
  const _RangeInputDescriptor._();

  static final List<ZorphyDescriptorField<RangeInput, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<RangeInput, Object?>(
      'start',
      (entity) => entity.start,
      (entity, value) => entity.copyWith(start: value as int),
    )),
    (ZorphyDescriptorField<RangeInput, Object?>(
      'end',
      (entity) => entity.end,
      (entity, value) => entity.copyWith(end: value as int?),
    )),
    (ZorphyDescriptorField<RangeInput, Object?>(
      'limit',
      (entity) => entity.limit,
      (entity, value) => entity.copyWith(limit: value as int?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RangeInput.startPointer,
    RangeInput.endPointer,
    RangeInput.limitPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RangeInput.startPointer,
    RangeInput.endPointer,
    RangeInput.limitPointer,
  ];

  String get typeName {
    return 'RangeInput';
  }

  List<ZorphyDescriptorField<RangeInput, Object?>> get fields {
    return [
      ZorphyDescriptorField<RangeInput, Object?>(
        'start',
        (entity) => entity.start,
        (entity, value) => entity.copyWith(start: value as int),
      ),
      ZorphyDescriptorField<RangeInput, Object?>(
        'end',
        (entity) => entity.end,
        (entity, value) => entity.copyWith(end: value as int?),
      ),
      ZorphyDescriptorField<RangeInput, Object?>(
        'limit',
        (entity) => entity.limit,
        (entity, value) => entity.copyWith(limit: value as int?),
      ),
    ];
  }

  Map<String, Object?> toWire(RangeInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RangeInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RangeInput.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RangeInput, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RangeInput, Object?>? _descriptorByPointer(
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
