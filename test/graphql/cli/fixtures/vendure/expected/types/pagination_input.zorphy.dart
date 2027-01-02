// dart format width=80
part of 'pagination_input.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class PaginationInput
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const PaginationInput.fromTrusted({
    this.pageParam,
    this.offsetParam,
    this.limitParam,
    required this.limit,
    this.pageBase,
  });

  final String? pageParam;

  final String? offsetParam;

  final String? limitParam;

  final int limit;

  final int? pageBase;

  static const PaginationInputLenses lenses = PaginationInputLenses();

  static const ZorphyValueDescriptor<PaginationInput> descriptor =
      _PaginationInputDescriptor._();

  static const String pageParamPointer = '/pageParam';

  static const String offsetParamPointer = '/offsetParam';

  static const String limitParamPointer = '/limitParam';

  static const String limitPointer = '/limit';

  static const String pageBasePointer = '/pageBase';

  PaginationInputCopyWith get copyWith => _PaginationInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaginationInput &&
        this.pageParam == other.pageParam &&
        this.offsetParam == other.offsetParam &&
        this.limitParam == other.limitParam &&
        this.limit == other.limit &&
        this.pageBase == other.pageBase;
  }

  @override
  int get hashCode =>
      Object.hashAll([pageParam, offsetParam, limitParam, limit, pageBase]);

  @override
  String toString() =>
      'PaginationInput(pageParam: ${pageParam}, offsetParam: ${offsetParam}, limitParam: ${limitParam}, limit: ${limit}, pageBase: ${pageBase})';

  static ZorphyBoundaryResult<PaginationInput> fromWire(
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
      return BoundaryErr<PaginationInput>(
        targetType: 'PaginationInput',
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
        if (!<String>{
          'pageParam',
          'offsetParam',
          'limitParam',
          'limit',
          'pageBase',
        }.contains(key)) {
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
    final Object? raw_pageParam = rawMap['pageParam'];
    String? _pageParam;
    if (raw_pageParam != null) {
      _pageParam = _boundaryAs<String>(
        raw_pageParam,
        pageParamPointer,
        violations,
      );
    }
    final Object? raw_offsetParam = rawMap['offsetParam'];
    String? _offsetParam;
    if (raw_offsetParam != null) {
      _offsetParam = _boundaryAs<String>(
        raw_offsetParam,
        offsetParamPointer,
        violations,
      );
    }
    final Object? raw_limitParam = rawMap['limitParam'];
    String? _limitParam;
    if (raw_limitParam != null) {
      _limitParam = _boundaryAs<String>(
        raw_limitParam,
        limitParamPointer,
        violations,
      );
    }
    final Object? raw_limit = rawMap['limit'];
    final int? _limit = _boundaryAs<int>(raw_limit, limitPointer, violations);
    final Object? raw_pageBase = rawMap['pageBase'];
    int? _pageBase;
    if (raw_pageBase != null) {
      _pageBase = _boundaryAs<int>(raw_pageBase, pageBasePointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<PaginationInput>(
        targetType: 'PaginationInput',
        violations: violations,
      );
    }
    return BoundaryOk<PaginationInput>(
      PaginationInput.fromTrusted(
        pageParam: _pageParam,
        offsetParam: _offsetParam,
        limitParam: _limitParam,
        limit: _limit!,
        pageBase: _pageBase,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding PaginationInput',
      );
    }
    final map = <String, Object?>{};
    final _pageParam = this.pageParam;
    if (_pageParam != null) {
      map['pageParam'] = _pageParam;
    }
    final _offsetParam = this.offsetParam;
    if (_offsetParam != null) {
      map['offsetParam'] = _offsetParam;
    }
    final _limitParam = this.limitParam;
    if (_limitParam != null) {
      map['limitParam'] = _limitParam;
    }
    map['limit'] = this.limit;
    final _pageBase = this.pageBase;
    if (_pageBase != null) {
      map['pageBase'] = _pageBase;
    }
    return map;
  }

  static ZorphyBoundaryResult<PaginationInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return PaginationInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [PaginationInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<PaginationInput, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      pageParamPointer => ZorphyLens<PaginationInput, Object?>(
        path: pageParamPointer,
        get: (root) => root.pageParam,
        set: (root, value) => root.copyWith(pageParam: value as String?),
      ),
      offsetParamPointer => ZorphyLens<PaginationInput, Object?>(
        path: offsetParamPointer,
        get: (root) => root.offsetParam,
        set: (root, value) => root.copyWith(offsetParam: value as String?),
      ),
      limitParamPointer => ZorphyLens<PaginationInput, Object?>(
        path: limitParamPointer,
        get: (root) => root.limitParam,
        set: (root, value) => root.copyWith(limitParam: value as String?),
      ),
      limitPointer => ZorphyLens<PaginationInput, Object?>(
        path: limitPointer,
        get: (root) => root.limit,
        set: (root, value) => root.copyWith(limit: value as int),
      ),
      pageBasePointer => ZorphyLens<PaginationInput, Object?>(
        path: pageBasePointer,
        get: (root) => root.pageBase,
        set: (root, value) => root.copyWith(pageBase: value as int?),
      ),
      _ => null,
    };
  }
}

abstract interface class PaginationInputCopyWith {
  PaginationInput call({
    Object? pageParam = _sentinel,
    Object? offsetParam = _sentinel,
    Object? limitParam = _sentinel,
    int? limit,
    Object? pageBase = _sentinel,
  });
}

final class _PaginationInputCopyWith implements PaginationInputCopyWith {
  const _PaginationInputCopyWith(this._value);

  final PaginationInput _value;

  @override
  PaginationInput call({
    Object? pageParam = _sentinel,
    Object? offsetParam = _sentinel,
    Object? limitParam = _sentinel,
    Object? limit,
    Object? pageBase = _sentinel,
  }) {
    _value;
    return PaginationInput.fromTrusted(
      pageParam: _zorphyCopyWithIdentical(pageParam, _sentinel)
          ? _value.pageParam
          : pageParam as String?,
      offsetParam: _zorphyCopyWithIdentical(offsetParam, _sentinel)
          ? _value.offsetParam
          : offsetParam as String?,
      limitParam: _zorphyCopyWithIdentical(limitParam, _sentinel)
          ? _value.limitParam
          : limitParam as String?,
      limit: limit == null ? _value.limit : limit as int,
      pageBase: _zorphyCopyWithIdentical(pageBase, _sentinel)
          ? _value.pageBase
          : pageBase as int?,
    );
  }
}

class PaginationInputMockData {
  PaginationInputMockData._();

  static PaginationInput single({int seed = 0, int depth = 0}) {
    return PaginationInput.fromTrusted(
      pageParam: 'pageparam-${seed}',
      offsetParam: 'offsetparam-${seed}',
      limitParam: 'limitparam-${seed}',
      limit: seed % 97 + 443,
      pageBase: seed % 97 + 752,
    );
  }

  static PaginationInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<PaginationInput> list({int count = 10}) {
    return List<PaginationInput>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class PaginationInputWireFixtures {
  PaginationInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return PaginationInputMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['pageParam'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['offsetParam'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['limitParam'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('limit'));
    maps.add(Map<String, Object?>.of(base)..['limit'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..['pageBase'] = 'not-an-int');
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

/// Typed lenses over [PaginationInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PaginationInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PaginationInputLenses {
  const PaginationInputLenses();

  ZorphyLens<PaginationInput, String?> get pageParam =>
      const ZorphyLens<PaginationInput, String?>(
        path: PaginationInput.pageParamPointer,
        get: _getPageParam,
        set: _setPageParam,
      );

  static String? _getPageParam(PaginationInput root) => root.pageParam;

  static PaginationInput _setPageParam(PaginationInput root, String? value) =>
      root.copyWith(pageParam: value);

  ZorphyLens<PaginationInput, String?> get offsetParam =>
      const ZorphyLens<PaginationInput, String?>(
        path: PaginationInput.offsetParamPointer,
        get: _getOffsetParam,
        set: _setOffsetParam,
      );

  static String? _getOffsetParam(PaginationInput root) => root.offsetParam;

  static PaginationInput _setOffsetParam(PaginationInput root, String? value) =>
      root.copyWith(offsetParam: value);

  ZorphyLens<PaginationInput, String?> get limitParam =>
      const ZorphyLens<PaginationInput, String?>(
        path: PaginationInput.limitParamPointer,
        get: _getLimitParam,
        set: _setLimitParam,
      );

  static String? _getLimitParam(PaginationInput root) => root.limitParam;

  static PaginationInput _setLimitParam(PaginationInput root, String? value) =>
      root.copyWith(limitParam: value);

  ZorphyLens<PaginationInput, int> get limit =>
      const ZorphyLens<PaginationInput, int>(
        path: PaginationInput.limitPointer,
        get: _getLimit,
        set: _setLimit,
      );

  static int _getLimit(PaginationInput root) => root.limit;

  static PaginationInput _setLimit(PaginationInput root, int value) =>
      root.copyWith(limit: value);

  ZorphyLens<PaginationInput, int?> get pageBase =>
      const ZorphyLens<PaginationInput, int?>(
        path: PaginationInput.pageBasePointer,
        get: _getPageBase,
        set: _setPageBase,
      );

  static int? _getPageBase(PaginationInput root) => root.pageBase;

  static PaginationInput _setPageBase(PaginationInput root, int? value) =>
      root.copyWith(pageBase: value);
}

/// Typed field descriptors over [PaginationInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PaginationInputFields.all`.
abstract final class PaginationInputFields {
  static const ZorphyField<PaginationInput, String?> pageParam =
      ZorphyField<PaginationInput, String?>(
        name: 'pageParam',
        jsonKey: 'pageParam',
        pointer: PaginationInput.pageParamPointer,
        get: _getPageParam,
        set: _setPageParam,
      );

  static const ZorphyField<PaginationInput, String?> offsetParam =
      ZorphyField<PaginationInput, String?>(
        name: 'offsetParam',
        jsonKey: 'offsetParam',
        pointer: PaginationInput.offsetParamPointer,
        get: _getOffsetParam,
        set: _setOffsetParam,
      );

  static const ZorphyField<PaginationInput, String?> limitParam =
      ZorphyField<PaginationInput, String?>(
        name: 'limitParam',
        jsonKey: 'limitParam',
        pointer: PaginationInput.limitParamPointer,
        get: _getLimitParam,
        set: _setLimitParam,
      );

  static const ZorphyField<PaginationInput, int> limit =
      ZorphyField<PaginationInput, int>(
        name: 'limit',
        jsonKey: 'limit',
        pointer: PaginationInput.limitPointer,
        get: _getLimit,
        set: _setLimit,
      );

  static const ZorphyField<PaginationInput, int?> pageBase =
      ZorphyField<PaginationInput, int?>(
        name: 'pageBase',
        jsonKey: 'pageBase',
        pointer: PaginationInput.pageBasePointer,
        get: _getPageBase,
        set: _setPageBase,
      );

  static final List<ZorphyField<PaginationInput, Object?>> all =
      List.unmodifiable([
        pageParam.asObject,
        offsetParam.asObject,
        limitParam.asObject,
        limit.asObject,
        pageBase.asObject,
      ]);

  static String? _getPageParam(PaginationInput root) => root.pageParam;

  static PaginationInput _setPageParam(PaginationInput root, String? value) =>
      root.copyWith(pageParam: value);

  static String? _getOffsetParam(PaginationInput root) => root.offsetParam;

  static PaginationInput _setOffsetParam(PaginationInput root, String? value) =>
      root.copyWith(offsetParam: value);

  static String? _getLimitParam(PaginationInput root) => root.limitParam;

  static PaginationInput _setLimitParam(PaginationInput root, String? value) =>
      root.copyWith(limitParam: value);

  static int _getLimit(PaginationInput root) => root.limit;

  static PaginationInput _setLimit(PaginationInput root, int value) =>
      root.copyWith(limit: value);

  static int? _getPageBase(PaginationInput root) => root.pageBase;

  static PaginationInput _setPageBase(PaginationInput root, int? value) =>
      root.copyWith(pageBase: value);
}

/// The reflection-free value descriptor for [PaginationInput] (arrrrny/zorphy#1167).
final class _PaginationInputDescriptor
    implements ZorphyValueDescriptor<PaginationInput> {
  const _PaginationInputDescriptor._();

  static final List<ZorphyDescriptorField<PaginationInput, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<PaginationInput, Object?>(
      'pageParam',
      (entity) => entity.pageParam,
      (entity, value) => entity.copyWith(pageParam: value as String?),
    )),
    (ZorphyDescriptorField<PaginationInput, Object?>(
      'offsetParam',
      (entity) => entity.offsetParam,
      (entity, value) => entity.copyWith(offsetParam: value as String?),
    )),
    (ZorphyDescriptorField<PaginationInput, Object?>(
      'limitParam',
      (entity) => entity.limitParam,
      (entity, value) => entity.copyWith(limitParam: value as String?),
    )),
    (ZorphyDescriptorField<PaginationInput, Object?>(
      'limit',
      (entity) => entity.limit,
      (entity, value) => entity.copyWith(limit: value as int),
    )),
    (ZorphyDescriptorField<PaginationInput, Object?>(
      'pageBase',
      (entity) => entity.pageBase,
      (entity, value) => entity.copyWith(pageBase: value as int?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    PaginationInput.pageParamPointer,
    PaginationInput.offsetParamPointer,
    PaginationInput.limitParamPointer,
    PaginationInput.limitPointer,
    PaginationInput.pageBasePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    PaginationInput.pageParamPointer,
    PaginationInput.offsetParamPointer,
    PaginationInput.limitParamPointer,
    PaginationInput.limitPointer,
    PaginationInput.pageBasePointer,
  ];

  String get typeName {
    return 'PaginationInput';
  }

  List<ZorphyDescriptorField<PaginationInput, Object?>> get fields {
    return [
      ZorphyDescriptorField<PaginationInput, Object?>(
        'pageParam',
        (entity) => entity.pageParam,
        (entity, value) => entity.copyWith(pageParam: value as String?),
      ),
      ZorphyDescriptorField<PaginationInput, Object?>(
        'offsetParam',
        (entity) => entity.offsetParam,
        (entity, value) => entity.copyWith(offsetParam: value as String?),
      ),
      ZorphyDescriptorField<PaginationInput, Object?>(
        'limitParam',
        (entity) => entity.limitParam,
        (entity, value) => entity.copyWith(limitParam: value as String?),
      ),
      ZorphyDescriptorField<PaginationInput, Object?>(
        'limit',
        (entity) => entity.limit,
        (entity, value) => entity.copyWith(limit: value as int),
      ),
      ZorphyDescriptorField<PaginationInput, Object?>(
        'pageBase',
        (entity) => entity.pageBase,
        (entity, value) => entity.copyWith(pageBase: value as int?),
      ),
    ];
  }

  Map<String, Object?> toWire(PaginationInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<PaginationInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return PaginationInput.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<PaginationInput, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<PaginationInput, Object?>? _descriptorByPointer(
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
