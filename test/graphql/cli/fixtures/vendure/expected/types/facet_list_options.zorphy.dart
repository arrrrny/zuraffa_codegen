// dart format width=80
part of 'facet_list_options.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class FacetListOptions
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const FacetListOptions.fromTrusted({
    this.filter,
    this.filterOperator,
    this.skip,
    this.sort,
    this.take,
  });

  final FacetFilterParameter? filter;

  final LogicalOperator? filterOperator;

  final int? skip;

  final FacetSortParameter? sort;

  final int? take;

  static const FacetListOptionsLenses lenses = FacetListOptionsLenses();

  static const ZorphyValueDescriptor<FacetListOptions> descriptor =
      _FacetListOptionsDescriptor._();

  static const String filterPointer = '/filter';

  static const String filterOperatorPointer = '/filterOperator';

  static const String skipPointer = '/skip';

  static const String sortPointer = '/sort';

  static const String takePointer = '/take';

  FacetListOptionsCopyWith get copyWith => _FacetListOptionsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FacetListOptions &&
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
      'FacetListOptions(filter: ${filter}, filterOperator: ${filterOperator}, skip: ${skip}, sort: ${sort}, take: ${take})';

  static ZorphyBoundaryResult<FacetListOptions> fromWire(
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
      return BoundaryErr<FacetListOptions>(
        targetType: 'FacetListOptions',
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
    FacetFilterParameter? _filter;
    if (raw_filter != null) {
      final map_filter = _boundaryObject(raw_filter, filterPointer, violations);
      if (map_filter != null) {
        FacetFilterParameter.fromWire(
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
    FacetSortParameter? _sort;
    if (raw_sort != null) {
      final map_sort = _boundaryObject(raw_sort, sortPointer, violations);
      if (map_sort != null) {
        FacetSortParameter.fromWire(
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
      return BoundaryErr<FacetListOptions>(
        targetType: 'FacetListOptions',
        violations: violations,
      );
    }
    return BoundaryOk<FacetListOptions>(
      FacetListOptions.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding FacetListOptions',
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

  static ZorphyBoundaryResult<FacetListOptions> fromJson(
    Map<String, dynamic> json,
  ) {
    return FacetListOptions.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [FacetListOptions].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<FacetListOptions, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      filterPointer => ZorphyLens<FacetListOptions, Object?>(
        path: filterPointer,
        get: (root) => root.filter,
        set: (root, value) =>
            root.copyWith(filter: value as FacetFilterParameter?),
      ),
      filterOperatorPointer => ZorphyLens<FacetListOptions, Object?>(
        path: filterOperatorPointer,
        get: (root) => root.filterOperator,
        set: (root, value) =>
            root.copyWith(filterOperator: value as LogicalOperator?),
      ),
      skipPointer => ZorphyLens<FacetListOptions, Object?>(
        path: skipPointer,
        get: (root) => root.skip,
        set: (root, value) => root.copyWith(skip: value as int?),
      ),
      sortPointer => ZorphyLens<FacetListOptions, Object?>(
        path: sortPointer,
        get: (root) => root.sort,
        set: (root, value) => root.copyWith(sort: value as FacetSortParameter?),
      ),
      takePointer => ZorphyLens<FacetListOptions, Object?>(
        path: takePointer,
        get: (root) => root.take,
        set: (root, value) => root.copyWith(take: value as int?),
      ),
      _ => null,
    };
  }
}

abstract interface class FacetListOptionsCopyWith {
  FacetListOptions call({
    Object? filter = _sentinel,
    Object? filterOperator = _sentinel,
    Object? skip = _sentinel,
    Object? sort = _sentinel,
    Object? take = _sentinel,
  });
}

final class _FacetListOptionsCopyWith implements FacetListOptionsCopyWith {
  const _FacetListOptionsCopyWith(this._value);

  final FacetListOptions _value;

  @override
  FacetListOptions call({
    Object? filter = _sentinel,
    Object? filterOperator = _sentinel,
    Object? skip = _sentinel,
    Object? sort = _sentinel,
    Object? take = _sentinel,
  }) {
    _value;
    return FacetListOptions.fromTrusted(
      filter: _zorphyCopyWithIdentical(filter, _sentinel)
          ? _value.filter
          : filter as FacetFilterParameter?,
      filterOperator: _zorphyCopyWithIdentical(filterOperator, _sentinel)
          ? _value.filterOperator
          : filterOperator as LogicalOperator?,
      skip: _zorphyCopyWithIdentical(skip, _sentinel)
          ? _value.skip
          : skip as int?,
      sort: _zorphyCopyWithIdentical(sort, _sentinel)
          ? _value.sort
          : sort as FacetSortParameter?,
      take: _zorphyCopyWithIdentical(take, _sentinel)
          ? _value.take
          : take as int?,
    );
  }
}

class FacetListOptionsMockData {
  FacetListOptionsMockData._();

  static FacetListOptions single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'FacetListOptionsMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return FacetListOptions.fromTrusted(
      filter: FacetFilterParameterMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      filterOperator:
          LogicalOperator.values[seed % LogicalOperator.values.length],
      skip: seed % 97 + 159,
      sort: FacetSortParameterMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      take: seed % 97 + 391,
    );
  }

  static FacetListOptions? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<FacetListOptions> list({int count = 10}) {
    return List<FacetListOptions>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class FacetListOptionsWireFixtures {
  FacetListOptionsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return FacetListOptionsMockData.single(seed: seed).toWire();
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

/// Typed lenses over [FacetListOptions] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `FacetListOptions.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class FacetListOptionsLenses {
  const FacetListOptionsLenses();

  ZorphyLens<FacetListOptions, FacetFilterParameter?> get filter =>
      const ZorphyLens<FacetListOptions, FacetFilterParameter?>(
        path: FacetListOptions.filterPointer,
        get: _getFilter,
        set: _setFilter,
      );

  static FacetFilterParameter? _getFilter(FacetListOptions root) => root.filter;

  static FacetListOptions _setFilter(
    FacetListOptions root,
    FacetFilterParameter? value,
  ) => root.copyWith(filter: value);

  ZorphyLens<FacetListOptions, LogicalOperator?> get filterOperator =>
      const ZorphyLens<FacetListOptions, LogicalOperator?>(
        path: FacetListOptions.filterOperatorPointer,
        get: _getFilterOperator,
        set: _setFilterOperator,
      );

  static LogicalOperator? _getFilterOperator(FacetListOptions root) =>
      root.filterOperator;

  static FacetListOptions _setFilterOperator(
    FacetListOptions root,
    LogicalOperator? value,
  ) => root.copyWith(filterOperator: value);

  ZorphyLens<FacetListOptions, int?> get skip =>
      const ZorphyLens<FacetListOptions, int?>(
        path: FacetListOptions.skipPointer,
        get: _getSkip,
        set: _setSkip,
      );

  static int? _getSkip(FacetListOptions root) => root.skip;

  static FacetListOptions _setSkip(FacetListOptions root, int? value) =>
      root.copyWith(skip: value);

  ZorphyLens<FacetListOptions, FacetSortParameter?> get sort =>
      const ZorphyLens<FacetListOptions, FacetSortParameter?>(
        path: FacetListOptions.sortPointer,
        get: _getSort,
        set: _setSort,
      );

  static FacetSortParameter? _getSort(FacetListOptions root) => root.sort;

  static FacetListOptions _setSort(
    FacetListOptions root,
    FacetSortParameter? value,
  ) => root.copyWith(sort: value);

  ZorphyLens<FacetListOptions, int?> get take =>
      const ZorphyLens<FacetListOptions, int?>(
        path: FacetListOptions.takePointer,
        get: _getTake,
        set: _setTake,
      );

  static int? _getTake(FacetListOptions root) => root.take;

  static FacetListOptions _setTake(FacetListOptions root, int? value) =>
      root.copyWith(take: value);
}

/// Typed field descriptors over [FacetListOptions] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `FacetListOptionsFields.all`.
abstract final class FacetListOptionsFields {
  static const ZorphyField<FacetListOptions, FacetFilterParameter?> filter =
      ZorphyField<FacetListOptions, FacetFilterParameter?>(
        name: 'filter',
        jsonKey: 'filter',
        pointer: FacetListOptions.filterPointer,
        get: _getFilter,
        set: _setFilter,
      );

  static const ZorphyField<FacetListOptions, LogicalOperator?> filterOperator =
      ZorphyField<FacetListOptions, LogicalOperator?>(
        name: 'filterOperator',
        jsonKey: 'filterOperator',
        pointer: FacetListOptions.filterOperatorPointer,
        get: _getFilterOperator,
        set: _setFilterOperator,
      );

  static const ZorphyField<FacetListOptions, int?> skip =
      ZorphyField<FacetListOptions, int?>(
        name: 'skip',
        jsonKey: 'skip',
        pointer: FacetListOptions.skipPointer,
        get: _getSkip,
        set: _setSkip,
      );

  static const ZorphyField<FacetListOptions, FacetSortParameter?> sort =
      ZorphyField<FacetListOptions, FacetSortParameter?>(
        name: 'sort',
        jsonKey: 'sort',
        pointer: FacetListOptions.sortPointer,
        get: _getSort,
        set: _setSort,
      );

  static const ZorphyField<FacetListOptions, int?> take =
      ZorphyField<FacetListOptions, int?>(
        name: 'take',
        jsonKey: 'take',
        pointer: FacetListOptions.takePointer,
        get: _getTake,
        set: _setTake,
      );

  static final List<ZorphyField<FacetListOptions, Object?>> all =
      List.unmodifiable([
        filter.asObject,
        filterOperator.asObject,
        skip.asObject,
        sort.asObject,
        take.asObject,
      ]);

  static FacetFilterParameter? _getFilter(FacetListOptions root) => root.filter;

  static FacetListOptions _setFilter(
    FacetListOptions root,
    FacetFilterParameter? value,
  ) => root.copyWith(filter: value);

  static LogicalOperator? _getFilterOperator(FacetListOptions root) =>
      root.filterOperator;

  static FacetListOptions _setFilterOperator(
    FacetListOptions root,
    LogicalOperator? value,
  ) => root.copyWith(filterOperator: value);

  static int? _getSkip(FacetListOptions root) => root.skip;

  static FacetListOptions _setSkip(FacetListOptions root, int? value) =>
      root.copyWith(skip: value);

  static FacetSortParameter? _getSort(FacetListOptions root) => root.sort;

  static FacetListOptions _setSort(
    FacetListOptions root,
    FacetSortParameter? value,
  ) => root.copyWith(sort: value);

  static int? _getTake(FacetListOptions root) => root.take;

  static FacetListOptions _setTake(FacetListOptions root, int? value) =>
      root.copyWith(take: value);
}

/// The reflection-free value descriptor for [FacetListOptions] (arrrrny/zorphy#1167).
final class _FacetListOptionsDescriptor
    implements ZorphyValueDescriptor<FacetListOptions> {
  const _FacetListOptionsDescriptor._();

  static final List<ZorphyDescriptorField<FacetListOptions, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<FacetListOptions, Object?>(
      'filter',
      (entity) => entity.filter,
      (entity, value) =>
          entity.copyWith(filter: value as FacetFilterParameter?),
    )),
    (ZorphyDescriptorField<FacetListOptions, Object?>(
      'filterOperator',
      (entity) => entity.filterOperator,
      (entity, value) =>
          entity.copyWith(filterOperator: value as LogicalOperator?),
    )),
    (ZorphyDescriptorField<FacetListOptions, Object?>(
      'skip',
      (entity) => entity.skip,
      (entity, value) => entity.copyWith(skip: value as int?),
    )),
    (ZorphyDescriptorField<FacetListOptions, Object?>(
      'sort',
      (entity) => entity.sort,
      (entity, value) => entity.copyWith(sort: value as FacetSortParameter?),
    )),
    (ZorphyDescriptorField<FacetListOptions, Object?>(
      'take',
      (entity) => entity.take,
      (entity, value) => entity.copyWith(take: value as int?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    FacetListOptions.filterPointer,
    FacetListOptions.filterOperatorPointer,
    FacetListOptions.skipPointer,
    FacetListOptions.sortPointer,
    FacetListOptions.takePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    FacetListOptions.filterPointer,
    FacetListOptions.filterOperatorPointer,
    FacetListOptions.skipPointer,
    FacetListOptions.sortPointer,
    FacetListOptions.takePointer,
  ];

  String get typeName {
    return 'FacetListOptions';
  }

  List<ZorphyDescriptorField<FacetListOptions, Object?>> get fields {
    return [
      ZorphyDescriptorField<FacetListOptions, Object?>(
        'filter',
        (entity) => entity.filter,
        (entity, value) =>
            entity.copyWith(filter: value as FacetFilterParameter?),
      ),
      ZorphyDescriptorField<FacetListOptions, Object?>(
        'filterOperator',
        (entity) => entity.filterOperator,
        (entity, value) =>
            entity.copyWith(filterOperator: value as LogicalOperator?),
      ),
      ZorphyDescriptorField<FacetListOptions, Object?>(
        'skip',
        (entity) => entity.skip,
        (entity, value) => entity.copyWith(skip: value as int?),
      ),
      ZorphyDescriptorField<FacetListOptions, Object?>(
        'sort',
        (entity) => entity.sort,
        (entity, value) => entity.copyWith(sort: value as FacetSortParameter?),
      ),
      ZorphyDescriptorField<FacetListOptions, Object?>(
        'take',
        (entity) => entity.take,
        (entity, value) => entity.copyWith(take: value as int?),
      ),
    ];
  }

  Map<String, Object?> toWire(FacetListOptions entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<FacetListOptions> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return FacetListOptions.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<FacetListOptions, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<FacetListOptions, Object?>? _descriptorByPointer(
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
