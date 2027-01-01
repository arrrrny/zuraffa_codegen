// dart format width=80
part of 'pagination.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Pagination implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const Pagination.fromTrusted({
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

  static const PaginationLenses lenses = PaginationLenses();

  static const ZorphyValueDescriptor<Pagination> descriptor =
      _PaginationDescriptor._();

  static const String pageParamPointer = '/pageParam';

  static const String offsetParamPointer = '/offsetParam';

  static const String limitParamPointer = '/limitParam';

  static const String limitPointer = '/limit';

  static const String pageBasePointer = '/pageBase';

  PaginationCopyWith get copyWith => _PaginationCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Pagination &&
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
      'Pagination(pageParam: ${pageParam}, offsetParam: ${offsetParam}, limitParam: ${limitParam}, limit: ${limit}, pageBase: ${pageBase})';

  static ZorphyBoundaryResult<Pagination> fromWire(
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
      return BoundaryErr<Pagination>(
        targetType: 'Pagination',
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
      return BoundaryErr<Pagination>(
        targetType: 'Pagination',
        violations: violations,
      );
    }
    return BoundaryOk<Pagination>(
      Pagination.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Pagination',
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

  static ZorphyBoundaryResult<Pagination> fromJson(Map<String, dynamic> json) {
    return Pagination.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Pagination].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Pagination, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      pageParamPointer => ZorphyLens<Pagination, Object?>(
        path: pageParamPointer,
        get: (root) => root.pageParam,
        set: (root, value) => root.copyWith(pageParam: value as String?),
      ),
      offsetParamPointer => ZorphyLens<Pagination, Object?>(
        path: offsetParamPointer,
        get: (root) => root.offsetParam,
        set: (root, value) => root.copyWith(offsetParam: value as String?),
      ),
      limitParamPointer => ZorphyLens<Pagination, Object?>(
        path: limitParamPointer,
        get: (root) => root.limitParam,
        set: (root, value) => root.copyWith(limitParam: value as String?),
      ),
      limitPointer => ZorphyLens<Pagination, Object?>(
        path: limitPointer,
        get: (root) => root.limit,
        set: (root, value) => root.copyWith(limit: value as int),
      ),
      pageBasePointer => ZorphyLens<Pagination, Object?>(
        path: pageBasePointer,
        get: (root) => root.pageBase,
        set: (root, value) => root.copyWith(pageBase: value as int?),
      ),
      _ => null,
    };
  }
}

abstract interface class PaginationCopyWith {
  Pagination call({
    Object? pageParam = _sentinel,
    Object? offsetParam = _sentinel,
    Object? limitParam = _sentinel,
    int? limit,
    Object? pageBase = _sentinel,
  });
}

final class _PaginationCopyWith implements PaginationCopyWith {
  const _PaginationCopyWith(this._value);

  final Pagination _value;

  @override
  Pagination call({
    Object? pageParam = _sentinel,
    Object? offsetParam = _sentinel,
    Object? limitParam = _sentinel,
    Object? limit,
    Object? pageBase = _sentinel,
  }) {
    _value;
    return Pagination.fromTrusted(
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

class PaginationMockData {
  PaginationMockData._();

  static Pagination single({int seed = 0, int depth = 0}) {
    return Pagination.fromTrusted(
      pageParam: 'pageparam-${seed}',
      offsetParam: 'offsetparam-${seed}',
      limitParam: 'limitparam-${seed}',
      limit: seed % 97 + 443,
      pageBase: seed % 97 + 752,
    );
  }

  static Pagination? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Pagination> list({int count = 10}) {
    return List<Pagination>.generate(count, (index) => single(seed: index));
  }
}

class PaginationWireFixtures {
  PaginationWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return PaginationMockData.single(seed: seed).toWire();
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

/// Typed lenses over [Pagination] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Pagination.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PaginationLenses {
  const PaginationLenses();

  ZorphyLens<Pagination, String?> get pageParam =>
      const ZorphyLens<Pagination, String?>(
        path: Pagination.pageParamPointer,
        get: _getPageParam,
        set: _setPageParam,
      );

  static String? _getPageParam(Pagination root) => root.pageParam;

  static Pagination _setPageParam(Pagination root, String? value) =>
      root.copyWith(pageParam: value);

  ZorphyLens<Pagination, String?> get offsetParam =>
      const ZorphyLens<Pagination, String?>(
        path: Pagination.offsetParamPointer,
        get: _getOffsetParam,
        set: _setOffsetParam,
      );

  static String? _getOffsetParam(Pagination root) => root.offsetParam;

  static Pagination _setOffsetParam(Pagination root, String? value) =>
      root.copyWith(offsetParam: value);

  ZorphyLens<Pagination, String?> get limitParam =>
      const ZorphyLens<Pagination, String?>(
        path: Pagination.limitParamPointer,
        get: _getLimitParam,
        set: _setLimitParam,
      );

  static String? _getLimitParam(Pagination root) => root.limitParam;

  static Pagination _setLimitParam(Pagination root, String? value) =>
      root.copyWith(limitParam: value);

  ZorphyLens<Pagination, int> get limit => const ZorphyLens<Pagination, int>(
    path: Pagination.limitPointer,
    get: _getLimit,
    set: _setLimit,
  );

  static int _getLimit(Pagination root) => root.limit;

  static Pagination _setLimit(Pagination root, int value) =>
      root.copyWith(limit: value);

  ZorphyLens<Pagination, int?> get pageBase =>
      const ZorphyLens<Pagination, int?>(
        path: Pagination.pageBasePointer,
        get: _getPageBase,
        set: _setPageBase,
      );

  static int? _getPageBase(Pagination root) => root.pageBase;

  static Pagination _setPageBase(Pagination root, int? value) =>
      root.copyWith(pageBase: value);
}

/// Typed field descriptors over [Pagination] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PaginationFields.all`.
abstract final class PaginationFields {
  static const ZorphyField<Pagination, String?> pageParam =
      ZorphyField<Pagination, String?>(
        name: 'pageParam',
        jsonKey: 'pageParam',
        pointer: Pagination.pageParamPointer,
        get: _getPageParam,
        set: _setPageParam,
      );

  static const ZorphyField<Pagination, String?> offsetParam =
      ZorphyField<Pagination, String?>(
        name: 'offsetParam',
        jsonKey: 'offsetParam',
        pointer: Pagination.offsetParamPointer,
        get: _getOffsetParam,
        set: _setOffsetParam,
      );

  static const ZorphyField<Pagination, String?> limitParam =
      ZorphyField<Pagination, String?>(
        name: 'limitParam',
        jsonKey: 'limitParam',
        pointer: Pagination.limitParamPointer,
        get: _getLimitParam,
        set: _setLimitParam,
      );

  static const ZorphyField<Pagination, int> limit =
      ZorphyField<Pagination, int>(
        name: 'limit',
        jsonKey: 'limit',
        pointer: Pagination.limitPointer,
        get: _getLimit,
        set: _setLimit,
      );

  static const ZorphyField<Pagination, int?> pageBase =
      ZorphyField<Pagination, int?>(
        name: 'pageBase',
        jsonKey: 'pageBase',
        pointer: Pagination.pageBasePointer,
        get: _getPageBase,
        set: _setPageBase,
      );

  static final List<ZorphyField<Pagination, Object?>> all = List.unmodifiable([
    pageParam.asObject,
    offsetParam.asObject,
    limitParam.asObject,
    limit.asObject,
    pageBase.asObject,
  ]);

  static String? _getPageParam(Pagination root) => root.pageParam;

  static Pagination _setPageParam(Pagination root, String? value) =>
      root.copyWith(pageParam: value);

  static String? _getOffsetParam(Pagination root) => root.offsetParam;

  static Pagination _setOffsetParam(Pagination root, String? value) =>
      root.copyWith(offsetParam: value);

  static String? _getLimitParam(Pagination root) => root.limitParam;

  static Pagination _setLimitParam(Pagination root, String? value) =>
      root.copyWith(limitParam: value);

  static int _getLimit(Pagination root) => root.limit;

  static Pagination _setLimit(Pagination root, int value) =>
      root.copyWith(limit: value);

  static int? _getPageBase(Pagination root) => root.pageBase;

  static Pagination _setPageBase(Pagination root, int? value) =>
      root.copyWith(pageBase: value);
}

/// The reflection-free value descriptor for [Pagination] (arrrrny/zorphy#1167).
final class _PaginationDescriptor implements ZorphyValueDescriptor<Pagination> {
  const _PaginationDescriptor._();

  static final List<ZorphyDescriptorField<Pagination, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Pagination, Object?>(
      'pageParam',
      (entity) => entity.pageParam,
      (entity, value) => entity.copyWith(pageParam: value as String?),
    )),
    (ZorphyDescriptorField<Pagination, Object?>(
      'offsetParam',
      (entity) => entity.offsetParam,
      (entity, value) => entity.copyWith(offsetParam: value as String?),
    )),
    (ZorphyDescriptorField<Pagination, Object?>(
      'limitParam',
      (entity) => entity.limitParam,
      (entity, value) => entity.copyWith(limitParam: value as String?),
    )),
    (ZorphyDescriptorField<Pagination, Object?>(
      'limit',
      (entity) => entity.limit,
      (entity, value) => entity.copyWith(limit: value as int),
    )),
    (ZorphyDescriptorField<Pagination, Object?>(
      'pageBase',
      (entity) => entity.pageBase,
      (entity, value) => entity.copyWith(pageBase: value as int?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Pagination.pageParamPointer,
    Pagination.offsetParamPointer,
    Pagination.limitParamPointer,
    Pagination.limitPointer,
    Pagination.pageBasePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Pagination.pageParamPointer,
    Pagination.offsetParamPointer,
    Pagination.limitParamPointer,
    Pagination.limitPointer,
    Pagination.pageBasePointer,
  ];

  String get typeName {
    return 'Pagination';
  }

  List<ZorphyDescriptorField<Pagination, Object?>> get fields {
    return [
      ZorphyDescriptorField<Pagination, Object?>(
        'pageParam',
        (entity) => entity.pageParam,
        (entity, value) => entity.copyWith(pageParam: value as String?),
      ),
      ZorphyDescriptorField<Pagination, Object?>(
        'offsetParam',
        (entity) => entity.offsetParam,
        (entity, value) => entity.copyWith(offsetParam: value as String?),
      ),
      ZorphyDescriptorField<Pagination, Object?>(
        'limitParam',
        (entity) => entity.limitParam,
        (entity, value) => entity.copyWith(limitParam: value as String?),
      ),
      ZorphyDescriptorField<Pagination, Object?>(
        'limit',
        (entity) => entity.limit,
        (entity, value) => entity.copyWith(limit: value as int),
      ),
      ZorphyDescriptorField<Pagination, Object?>(
        'pageBase',
        (entity) => entity.pageBase,
        (entity, value) => entity.copyWith(pageBase: value as int?),
      ),
    ];
  }

  Map<String, Object?> toWire(Pagination entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Pagination> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Pagination.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<Pagination, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<Pagination, Object?>? _descriptorByPointer(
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
