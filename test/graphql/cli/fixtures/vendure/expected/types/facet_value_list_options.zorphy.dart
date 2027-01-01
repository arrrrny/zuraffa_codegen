// dart format width=80
part of 'facet_value_list_options.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class FacetValueListOptions
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const FacetValueListOptions.fromTrusted({
    this.filter,
    this.filterOperator,
    this.skip,
    this.sort,
    this.take,
  });

  final FacetValueFilterParameter? filter;

  final LogicalOperator? filterOperator;

  final int? skip;

  final FacetValueSortParameter? sort;

  final int? take;

  static const FacetValueListOptionsLenses lenses =
      FacetValueListOptionsLenses();

  static const ZorphyValueDescriptor<FacetValueListOptions> descriptor =
      _FacetValueListOptionsDescriptor._();

  static const String filterPointer = '/filter';

  static const String filterOperatorPointer = '/filterOperator';

  static const String skipPointer = '/skip';

  static const String sortPointer = '/sort';

  static const String takePointer = '/take';

  FacetValueListOptionsCopyWith get copyWith =>
      _FacetValueListOptionsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FacetValueListOptions &&
        this.filter == other.filter &&
        this.filterOperator == other.filterOperator &&
        this.skip == other.skip &&
        this.sort == other.sort &&
        this.take == other.take;
  }

  @override
  int get hashCode =>
      Object.hashAll([filter, filterOperator, skip, sort, take]);

  @override
  String toString() =>
      'FacetValueListOptions(filter: ${filter}, filterOperator: ${filterOperator}, skip: ${skip}, sort: ${sort}, take: ${take})';

  static ZorphyBoundaryResult<FacetValueListOptions> fromWire(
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
      return BoundaryErr<FacetValueListOptions>(
        targetType: 'FacetValueListOptions',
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
          'filter',
          'filterOperator',
          'skip',
          'sort',
          'take',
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
    final Object? raw_filter = rawMap['filter'];
    FacetValueFilterParameter? _filter;
    if (raw_filter != null) {
      final map_filter = _boundaryObject(raw_filter, filterPointer, violations);
      if (map_filter != null) {
        FacetValueFilterParameter.fromWire(
          map_filter,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _filter = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, filterPointer),
          ),
        );
      }
    }
    final Object? raw_filterOperator = rawMap['filterOperator'];
    LogicalOperator? _filterOperator;
    if (raw_filterOperator != null) {
      _filterOperator = _boundaryEnumFromWire<LogicalOperator>(
        LogicalOperator.values,
        raw_filterOperator,
        (v) => LogicalOperator.fromWire(v),
        filterOperatorPointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_skip = rawMap['skip'];
    int? _skip;
    if (raw_skip != null) {
      _skip = _boundaryAs<int>(raw_skip, skipPointer, violations);
    }
    final Object? raw_sort = rawMap['sort'];
    FacetValueSortParameter? _sort;
    if (raw_sort != null) {
      final map_sort = _boundaryObject(raw_sort, sortPointer, violations);
      if (map_sort != null) {
        FacetValueSortParameter.fromWire(
          map_sort,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _sort = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, sortPointer)),
        );
      }
    }
    final Object? raw_take = rawMap['take'];
    int? _take;
    if (raw_take != null) {
      _take = _boundaryAs<int>(raw_take, takePointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<FacetValueListOptions>(
        targetType: 'FacetValueListOptions',
        violations: violations,
      );
    }
    return BoundaryOk<FacetValueListOptions>(
      FacetValueListOptions.fromTrusted(
        filter: _filter,
        filterOperator: _filterOperator,
        skip: _skip,
        sort: _sort,
        take: _take,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding FacetValueListOptions',
      );
    }
    final map = <String, Object?>{};
    final _filter = this.filter;
    if (_filter != null) {
      map['filter'] = _filter.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _filterOperator = this.filterOperator;
    if (_filterOperator != null) {
      map['filterOperator'] = _filterOperator.toWire();
    }
    final _skip = this.skip;
    if (_skip != null) {
      map['skip'] = _skip;
    }
    final _sort = this.sort;
    if (_sort != null) {
      map['sort'] = _sort.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _take = this.take;
    if (_take != null) {
      map['take'] = _take;
    }
    return map;
  }

  static ZorphyBoundaryResult<FacetValueListOptions> fromJson(
    Map<String, dynamic> json,
  ) {
    return FacetValueListOptions.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [FacetValueListOptions].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<FacetValueListOptions, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      filterPointer => ZorphyLens<FacetValueListOptions, Object?>(
        path: filterPointer,
        get: (root) => root.filter,
        set: (root, value) =>
            root.copyWith(filter: value as FacetValueFilterParameter?),
      ),
      filterOperatorPointer => ZorphyLens<FacetValueListOptions, Object?>(
        path: filterOperatorPointer,
        get: (root) => root.filterOperator,
        set: (root, value) =>
            root.copyWith(filterOperator: value as LogicalOperator?),
      ),
      skipPointer => ZorphyLens<FacetValueListOptions, Object?>(
        path: skipPointer,
        get: (root) => root.skip,
        set: (root, value) => root.copyWith(skip: value as int?),
      ),
      sortPointer => ZorphyLens<FacetValueListOptions, Object?>(
        path: sortPointer,
        get: (root) => root.sort,
        set: (root, value) =>
            root.copyWith(sort: value as FacetValueSortParameter?),
      ),
      takePointer => ZorphyLens<FacetValueListOptions, Object?>(
        path: takePointer,
        get: (root) => root.take,
        set: (root, value) => root.copyWith(take: value as int?),
      ),
      _ => null,
    };
  }
}

abstract interface class FacetValueListOptionsCopyWith {
  FacetValueListOptions call({
    Object? filter = _sentinel,
    Object? filterOperator = _sentinel,
    Object? skip = _sentinel,
    Object? sort = _sentinel,
    Object? take = _sentinel,
  });
}

final class _FacetValueListOptionsCopyWith
    implements FacetValueListOptionsCopyWith {
  const _FacetValueListOptionsCopyWith(this._value);

  final FacetValueListOptions _value;

  @override
  FacetValueListOptions call({
    Object? filter = _sentinel,
    Object? filterOperator = _sentinel,
    Object? skip = _sentinel,
    Object? sort = _sentinel,
    Object? take = _sentinel,
  }) {
    _value;
    return FacetValueListOptions.fromTrusted(
      filter: _zorphyCopyWithIdentical(filter, _sentinel)
          ? _value.filter
          : filter as FacetValueFilterParameter?,
      filterOperator: _zorphyCopyWithIdentical(filterOperator, _sentinel)
          ? _value.filterOperator
          : filterOperator as LogicalOperator?,
      skip: _zorphyCopyWithIdentical(skip, _sentinel)
          ? _value.skip
          : skip as int?,
      sort: _zorphyCopyWithIdentical(sort, _sentinel)
          ? _value.sort
          : sort as FacetValueSortParameter?,
      take: _zorphyCopyWithIdentical(take, _sentinel)
          ? _value.take
          : take as int?,
    );
  }
}

class FacetValueListOptionsMockData {
  FacetValueListOptionsMockData._();

  static FacetValueListOptions single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'FacetValueListOptionsMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return FacetValueListOptions.fromTrusted(
      filter: FacetValueFilterParameterMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      filterOperator:
          LogicalOperator.values[seed % LogicalOperator.values.length],
      skip: seed % 97 + 159,
      sort: FacetValueSortParameterMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      take: seed % 97 + 391,
    );
  }

  static FacetValueListOptions? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<FacetValueListOptions> list({int count = 10}) {
    return List<FacetValueListOptions>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class FacetValueListOptionsWireFixtures {
  FacetValueListOptionsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return FacetValueListOptionsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['skip'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..['take'] = 'not-an-int');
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

T? _boundaryEnumFromWire<T extends Enum>(
  List<T> values,
  Object? raw,
  T? Function(String) parse,
  String path,
  List<FieldViolation> violations, {
  T? unknownValue = null,
  ZorphyWireMode mode = ZorphyWireMode.tolerant,
}) {
  if (raw is String) {
    try {
      final parsed = parse(raw);
      if (parsed != null) {
        return parsed;
      }
    } on Object {
      return ZorphyPatchWire.enumByName<T>(
        values,
        raw,
        path,
        violations,
        unknownValue: unknownValue,
        mode: mode,
      );
    }
  }
  return ZorphyPatchWire.enumByName<T>(
    values,
    raw,
    path,
    violations,
    unknownValue: unknownValue,
    mode: mode,
  );
}

/// Typed lenses over [FacetValueListOptions] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `FacetValueListOptions.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class FacetValueListOptionsLenses {
  const FacetValueListOptionsLenses();

  ZorphyLens<FacetValueListOptions, FacetValueFilterParameter?> get filter =>
      const ZorphyLens<FacetValueListOptions, FacetValueFilterParameter?>(
        path: FacetValueListOptions.filterPointer,
        get: _getFilter,
        set: _setFilter,
      );

  static FacetValueFilterParameter? _getFilter(FacetValueListOptions root) =>
      root.filter;

  static FacetValueListOptions _setFilter(
    FacetValueListOptions root,
    FacetValueFilterParameter? value,
  ) => root.copyWith(filter: value);

  ZorphyLens<FacetValueListOptions, LogicalOperator?> get filterOperator =>
      const ZorphyLens<FacetValueListOptions, LogicalOperator?>(
        path: FacetValueListOptions.filterOperatorPointer,
        get: _getFilterOperator,
        set: _setFilterOperator,
      );

  static LogicalOperator? _getFilterOperator(FacetValueListOptions root) =>
      root.filterOperator;

  static FacetValueListOptions _setFilterOperator(
    FacetValueListOptions root,
    LogicalOperator? value,
  ) => root.copyWith(filterOperator: value);

  ZorphyLens<FacetValueListOptions, int?> get skip =>
      const ZorphyLens<FacetValueListOptions, int?>(
        path: FacetValueListOptions.skipPointer,
        get: _getSkip,
        set: _setSkip,
      );

  static int? _getSkip(FacetValueListOptions root) => root.skip;

  static FacetValueListOptions _setSkip(
    FacetValueListOptions root,
    int? value,
  ) => root.copyWith(skip: value);

  ZorphyLens<FacetValueListOptions, FacetValueSortParameter?> get sort =>
      const ZorphyLens<FacetValueListOptions, FacetValueSortParameter?>(
        path: FacetValueListOptions.sortPointer,
        get: _getSort,
        set: _setSort,
      );

  static FacetValueSortParameter? _getSort(FacetValueListOptions root) =>
      root.sort;

  static FacetValueListOptions _setSort(
    FacetValueListOptions root,
    FacetValueSortParameter? value,
  ) => root.copyWith(sort: value);

  ZorphyLens<FacetValueListOptions, int?> get take =>
      const ZorphyLens<FacetValueListOptions, int?>(
        path: FacetValueListOptions.takePointer,
        get: _getTake,
        set: _setTake,
      );

  static int? _getTake(FacetValueListOptions root) => root.take;

  static FacetValueListOptions _setTake(
    FacetValueListOptions root,
    int? value,
  ) => root.copyWith(take: value);
}

/// Typed field descriptors over [FacetValueListOptions] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `FacetValueListOptionsFields.all`.
abstract final class FacetValueListOptionsFields {
  static const ZorphyField<FacetValueListOptions, FacetValueFilterParameter?>
  filter = ZorphyField<FacetValueListOptions, FacetValueFilterParameter?>(
    name: 'filter',
    jsonKey: 'filter',
    pointer: FacetValueListOptions.filterPointer,
    get: _getFilter,
    set: _setFilter,
  );

  static const ZorphyField<FacetValueListOptions, LogicalOperator?>
  filterOperator = ZorphyField<FacetValueListOptions, LogicalOperator?>(
    name: 'filterOperator',
    jsonKey: 'filterOperator',
    pointer: FacetValueListOptions.filterOperatorPointer,
    get: _getFilterOperator,
    set: _setFilterOperator,
  );

  static const ZorphyField<FacetValueListOptions, int?> skip =
      ZorphyField<FacetValueListOptions, int?>(
        name: 'skip',
        jsonKey: 'skip',
        pointer: FacetValueListOptions.skipPointer,
        get: _getSkip,
        set: _setSkip,
      );

  static const ZorphyField<FacetValueListOptions, FacetValueSortParameter?>
  sort = ZorphyField<FacetValueListOptions, FacetValueSortParameter?>(
    name: 'sort',
    jsonKey: 'sort',
    pointer: FacetValueListOptions.sortPointer,
    get: _getSort,
    set: _setSort,
  );

  static const ZorphyField<FacetValueListOptions, int?> take =
      ZorphyField<FacetValueListOptions, int?>(
        name: 'take',
        jsonKey: 'take',
        pointer: FacetValueListOptions.takePointer,
        get: _getTake,
        set: _setTake,
      );

  static final List<ZorphyField<FacetValueListOptions, Object?>> all =
      List.unmodifiable([
        filter.asObject,
        filterOperator.asObject,
        skip.asObject,
        sort.asObject,
        take.asObject,
      ]);

  static FacetValueFilterParameter? _getFilter(FacetValueListOptions root) =>
      root.filter;

  static FacetValueListOptions _setFilter(
    FacetValueListOptions root,
    FacetValueFilterParameter? value,
  ) => root.copyWith(filter: value);

  static LogicalOperator? _getFilterOperator(FacetValueListOptions root) =>
      root.filterOperator;

  static FacetValueListOptions _setFilterOperator(
    FacetValueListOptions root,
    LogicalOperator? value,
  ) => root.copyWith(filterOperator: value);

  static int? _getSkip(FacetValueListOptions root) => root.skip;

  static FacetValueListOptions _setSkip(
    FacetValueListOptions root,
    int? value,
  ) => root.copyWith(skip: value);

  static FacetValueSortParameter? _getSort(FacetValueListOptions root) =>
      root.sort;

  static FacetValueListOptions _setSort(
    FacetValueListOptions root,
    FacetValueSortParameter? value,
  ) => root.copyWith(sort: value);

  static int? _getTake(FacetValueListOptions root) => root.take;

  static FacetValueListOptions _setTake(
    FacetValueListOptions root,
    int? value,
  ) => root.copyWith(take: value);
}

/// The reflection-free value descriptor for [FacetValueListOptions] (arrrrny/zorphy#1167).
final class _FacetValueListOptionsDescriptor
    implements ZorphyValueDescriptor<FacetValueListOptions> {
  const _FacetValueListOptionsDescriptor._();

  static final List<ZorphyDescriptorField<FacetValueListOptions, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<FacetValueListOptions, Object?>(
      'filter',
      (entity) => entity.filter,
      (entity, value) =>
          entity.copyWith(filter: value as FacetValueFilterParameter?),
    )),
    (ZorphyDescriptorField<FacetValueListOptions, Object?>(
      'filterOperator',
      (entity) => entity.filterOperator,
      (entity, value) =>
          entity.copyWith(filterOperator: value as LogicalOperator?),
    )),
    (ZorphyDescriptorField<FacetValueListOptions, Object?>(
      'skip',
      (entity) => entity.skip,
      (entity, value) => entity.copyWith(skip: value as int?),
    )),
    (ZorphyDescriptorField<FacetValueListOptions, Object?>(
      'sort',
      (entity) => entity.sort,
      (entity, value) =>
          entity.copyWith(sort: value as FacetValueSortParameter?),
    )),
    (ZorphyDescriptorField<FacetValueListOptions, Object?>(
      'take',
      (entity) => entity.take,
      (entity, value) => entity.copyWith(take: value as int?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    FacetValueListOptions.filterPointer,
    FacetValueListOptions.filterOperatorPointer,
    FacetValueListOptions.skipPointer,
    FacetValueListOptions.sortPointer,
    FacetValueListOptions.takePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    FacetValueListOptions.filterPointer,
    FacetValueListOptions.filterOperatorPointer,
    FacetValueListOptions.skipPointer,
    FacetValueListOptions.sortPointer,
    FacetValueListOptions.takePointer,
  ];

  String get typeName {
    return 'FacetValueListOptions';
  }

  List<ZorphyDescriptorField<FacetValueListOptions, Object?>> get fields {
    return [
      ZorphyDescriptorField<FacetValueListOptions, Object?>(
        'filter',
        (entity) => entity.filter,
        (entity, value) =>
            entity.copyWith(filter: value as FacetValueFilterParameter?),
      ),
      ZorphyDescriptorField<FacetValueListOptions, Object?>(
        'filterOperator',
        (entity) => entity.filterOperator,
        (entity, value) =>
            entity.copyWith(filterOperator: value as LogicalOperator?),
      ),
      ZorphyDescriptorField<FacetValueListOptions, Object?>(
        'skip',
        (entity) => entity.skip,
        (entity, value) => entity.copyWith(skip: value as int?),
      ),
      ZorphyDescriptorField<FacetValueListOptions, Object?>(
        'sort',
        (entity) => entity.sort,
        (entity, value) =>
            entity.copyWith(sort: value as FacetValueSortParameter?),
      ),
      ZorphyDescriptorField<FacetValueListOptions, Object?>(
        'take',
        (entity) => entity.take,
        (entity, value) => entity.copyWith(take: value as int?),
      ),
    ];
  }

  Map<String, Object?> toWire(FacetValueListOptions entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<FacetValueListOptions> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return FacetValueListOptions.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<FacetValueListOptions, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<FacetValueListOptions, Object?>?
  _descriptorByPointer(String pointer) {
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
