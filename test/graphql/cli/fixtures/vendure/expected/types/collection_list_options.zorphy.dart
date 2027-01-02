// dart format width=80
part of 'collection_list_options.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class CollectionListOptions
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const CollectionListOptions.fromTrusted({
    this.filter,
    this.filterOperator,
    this.skip,
    this.sort,
    this.take,
    this.topLevelOnly,
  });

  final CollectionFilterParameter? filter;

  final LogicalOperator? filterOperator;

  final int? skip;

  final CollectionSortParameter? sort;

  final int? take;

  final bool? topLevelOnly;

  static const CollectionListOptionsLenses lenses =
      CollectionListOptionsLenses();

  static const ZorphyValueDescriptor<CollectionListOptions> descriptor =
      _CollectionListOptionsDescriptor._();

  static const String filterPointer = '/filter';

  static const String filterOperatorPointer = '/filterOperator';

  static const String skipPointer = '/skip';

  static const String sortPointer = '/sort';

  static const String takePointer = '/take';

  static const String topLevelOnlyPointer = '/topLevelOnly';

  CollectionListOptionsCopyWith get copyWith =>
      _CollectionListOptionsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CollectionListOptions &&
        this.filter == other.filter &&
        this.filterOperator == other.filterOperator &&
        this.skip == other.skip &&
        this.sort == other.sort &&
        this.take == other.take &&
        this.topLevelOnly == other.topLevelOnly;
  }

  @override
  int get hashCode =>
      Object.hashAll([filter, filterOperator, skip, sort, take, topLevelOnly]);

  @override
  String toString() =>
      'CollectionListOptions(filter: ${filter}, filterOperator: ${filterOperator}, skip: ${skip}, sort: ${sort}, take: ${take}, topLevelOnly: ${topLevelOnly})';

  static ZorphyBoundaryResult<CollectionListOptions> fromWire(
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
      return BoundaryErr<CollectionListOptions>(
        targetType: 'CollectionListOptions',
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
          'topLevelOnly',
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
    CollectionFilterParameter? _filter;
    if (raw_filter != null) {
      final map_filter = _boundaryObject(raw_filter, filterPointer, violations);
      if (map_filter != null) {
        CollectionFilterParameter.fromWire(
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
    CollectionSortParameter? _sort;
    if (raw_sort != null) {
      final map_sort = _boundaryObject(raw_sort, sortPointer, violations);
      if (map_sort != null) {
        CollectionSortParameter.fromWire(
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
    final Object? raw_topLevelOnly = rawMap['topLevelOnly'];
    bool? _topLevelOnly;
    if (raw_topLevelOnly != null) {
      _topLevelOnly = _boundaryAs<bool>(
        raw_topLevelOnly,
        topLevelOnlyPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CollectionListOptions>(
        targetType: 'CollectionListOptions',
        violations: violations,
      );
    }
    return BoundaryOk<CollectionListOptions>(
      CollectionListOptions.fromTrusted(
        filter: _filter,
        filterOperator: _filterOperator,
        skip: _skip,
        sort: _sort,
        take: _take,
        topLevelOnly: _topLevelOnly,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CollectionListOptions',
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
    final _topLevelOnly = this.topLevelOnly;
    if (_topLevelOnly != null) {
      map['topLevelOnly'] = _topLevelOnly;
    }
    return map;
  }

  static ZorphyBoundaryResult<CollectionListOptions> fromJson(
    Map<String, dynamic> json,
  ) {
    return CollectionListOptions.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CollectionListOptions].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CollectionListOptions, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      filterPointer => ZorphyLens<CollectionListOptions, Object?>(
        path: filterPointer,
        get: (root) => root.filter,
        set: (root, value) =>
            root.copyWith(filter: value as CollectionFilterParameter?),
      ),
      filterOperatorPointer => ZorphyLens<CollectionListOptions, Object?>(
        path: filterOperatorPointer,
        get: (root) => root.filterOperator,
        set: (root, value) =>
            root.copyWith(filterOperator: value as LogicalOperator?),
      ),
      skipPointer => ZorphyLens<CollectionListOptions, Object?>(
        path: skipPointer,
        get: (root) => root.skip,
        set: (root, value) => root.copyWith(skip: value as int?),
      ),
      sortPointer => ZorphyLens<CollectionListOptions, Object?>(
        path: sortPointer,
        get: (root) => root.sort,
        set: (root, value) =>
            root.copyWith(sort: value as CollectionSortParameter?),
      ),
      takePointer => ZorphyLens<CollectionListOptions, Object?>(
        path: takePointer,
        get: (root) => root.take,
        set: (root, value) => root.copyWith(take: value as int?),
      ),
      topLevelOnlyPointer => ZorphyLens<CollectionListOptions, Object?>(
        path: topLevelOnlyPointer,
        get: (root) => root.topLevelOnly,
        set: (root, value) => root.copyWith(topLevelOnly: value as bool?),
      ),
      _ => null,
    };
  }
}

abstract interface class CollectionListOptionsCopyWith {
  CollectionListOptions call({
    Object? filter = _sentinel,
    Object? filterOperator = _sentinel,
    Object? skip = _sentinel,
    Object? sort = _sentinel,
    Object? take = _sentinel,
    Object? topLevelOnly = _sentinel,
  });
}

final class _CollectionListOptionsCopyWith
    implements CollectionListOptionsCopyWith {
  const _CollectionListOptionsCopyWith(this._value);

  final CollectionListOptions _value;

  @override
  CollectionListOptions call({
    Object? filter = _sentinel,
    Object? filterOperator = _sentinel,
    Object? skip = _sentinel,
    Object? sort = _sentinel,
    Object? take = _sentinel,
    Object? topLevelOnly = _sentinel,
  }) {
    _value;
    return CollectionListOptions.fromTrusted(
      filter: _zorphyCopyWithIdentical(filter, _sentinel)
          ? _value.filter
          : filter as CollectionFilterParameter?,
      filterOperator: _zorphyCopyWithIdentical(filterOperator, _sentinel)
          ? _value.filterOperator
          : filterOperator as LogicalOperator?,
      skip: _zorphyCopyWithIdentical(skip, _sentinel)
          ? _value.skip
          : skip as int?,
      sort: _zorphyCopyWithIdentical(sort, _sentinel)
          ? _value.sort
          : sort as CollectionSortParameter?,
      take: _zorphyCopyWithIdentical(take, _sentinel)
          ? _value.take
          : take as int?,
      topLevelOnly: _zorphyCopyWithIdentical(topLevelOnly, _sentinel)
          ? _value.topLevelOnly
          : topLevelOnly as bool?,
    );
  }
}

class CollectionListOptionsMockData {
  CollectionListOptionsMockData._();

  static CollectionListOptions single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'CollectionListOptionsMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CollectionListOptions.fromTrusted(
      filter: CollectionFilterParameterMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      filterOperator:
          LogicalOperator.values[seed % LogicalOperator.values.length],
      skip: seed % 97 + 159,
      sort: CollectionSortParameterMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      take: seed % 97 + 391,
      topLevelOnly: (seed + 731) % 2 == 0,
    );
  }

  static CollectionListOptions? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CollectionListOptions> list({int count = 10}) {
    return List<CollectionListOptions>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CollectionListOptionsWireFixtures {
  CollectionListOptionsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CollectionListOptionsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['skip'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..['take'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..['topLevelOnly'] = 'not-a-bool');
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

/// Typed lenses over [CollectionListOptions] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CollectionListOptions.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CollectionListOptionsLenses {
  const CollectionListOptionsLenses();

  ZorphyLens<CollectionListOptions, CollectionFilterParameter?> get filter =>
      const ZorphyLens<CollectionListOptions, CollectionFilterParameter?>(
        path: CollectionListOptions.filterPointer,
        get: _getFilter,
        set: _setFilter,
      );

  static CollectionFilterParameter? _getFilter(CollectionListOptions root) =>
      root.filter;

  static CollectionListOptions _setFilter(
    CollectionListOptions root,
    CollectionFilterParameter? value,
  ) => root.copyWith(filter: value);

  ZorphyLens<CollectionListOptions, LogicalOperator?> get filterOperator =>
      const ZorphyLens<CollectionListOptions, LogicalOperator?>(
        path: CollectionListOptions.filterOperatorPointer,
        get: _getFilterOperator,
        set: _setFilterOperator,
      );

  static LogicalOperator? _getFilterOperator(CollectionListOptions root) =>
      root.filterOperator;

  static CollectionListOptions _setFilterOperator(
    CollectionListOptions root,
    LogicalOperator? value,
  ) => root.copyWith(filterOperator: value);

  ZorphyLens<CollectionListOptions, int?> get skip =>
      const ZorphyLens<CollectionListOptions, int?>(
        path: CollectionListOptions.skipPointer,
        get: _getSkip,
        set: _setSkip,
      );

  static int? _getSkip(CollectionListOptions root) => root.skip;

  static CollectionListOptions _setSkip(
    CollectionListOptions root,
    int? value,
  ) => root.copyWith(skip: value);

  ZorphyLens<CollectionListOptions, CollectionSortParameter?> get sort =>
      const ZorphyLens<CollectionListOptions, CollectionSortParameter?>(
        path: CollectionListOptions.sortPointer,
        get: _getSort,
        set: _setSort,
      );

  static CollectionSortParameter? _getSort(CollectionListOptions root) =>
      root.sort;

  static CollectionListOptions _setSort(
    CollectionListOptions root,
    CollectionSortParameter? value,
  ) => root.copyWith(sort: value);

  ZorphyLens<CollectionListOptions, int?> get take =>
      const ZorphyLens<CollectionListOptions, int?>(
        path: CollectionListOptions.takePointer,
        get: _getTake,
        set: _setTake,
      );

  static int? _getTake(CollectionListOptions root) => root.take;

  static CollectionListOptions _setTake(
    CollectionListOptions root,
    int? value,
  ) => root.copyWith(take: value);

  ZorphyLens<CollectionListOptions, bool?> get topLevelOnly =>
      const ZorphyLens<CollectionListOptions, bool?>(
        path: CollectionListOptions.topLevelOnlyPointer,
        get: _getTopLevelOnly,
        set: _setTopLevelOnly,
      );

  static bool? _getTopLevelOnly(CollectionListOptions root) =>
      root.topLevelOnly;

  static CollectionListOptions _setTopLevelOnly(
    CollectionListOptions root,
    bool? value,
  ) => root.copyWith(topLevelOnly: value);
}

/// Typed field descriptors over [CollectionListOptions] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CollectionListOptionsFields.all`.
abstract final class CollectionListOptionsFields {
  static const ZorphyField<CollectionListOptions, CollectionFilterParameter?>
  filter = ZorphyField<CollectionListOptions, CollectionFilterParameter?>(
    name: 'filter',
    jsonKey: 'filter',
    pointer: CollectionListOptions.filterPointer,
    get: _getFilter,
    set: _setFilter,
  );

  static const ZorphyField<CollectionListOptions, LogicalOperator?>
  filterOperator = ZorphyField<CollectionListOptions, LogicalOperator?>(
    name: 'filterOperator',
    jsonKey: 'filterOperator',
    pointer: CollectionListOptions.filterOperatorPointer,
    get: _getFilterOperator,
    set: _setFilterOperator,
  );

  static const ZorphyField<CollectionListOptions, int?> skip =
      ZorphyField<CollectionListOptions, int?>(
        name: 'skip',
        jsonKey: 'skip',
        pointer: CollectionListOptions.skipPointer,
        get: _getSkip,
        set: _setSkip,
      );

  static const ZorphyField<CollectionListOptions, CollectionSortParameter?>
  sort = ZorphyField<CollectionListOptions, CollectionSortParameter?>(
    name: 'sort',
    jsonKey: 'sort',
    pointer: CollectionListOptions.sortPointer,
    get: _getSort,
    set: _setSort,
  );

  static const ZorphyField<CollectionListOptions, int?> take =
      ZorphyField<CollectionListOptions, int?>(
        name: 'take',
        jsonKey: 'take',
        pointer: CollectionListOptions.takePointer,
        get: _getTake,
        set: _setTake,
      );

  static const ZorphyField<CollectionListOptions, bool?> topLevelOnly =
      ZorphyField<CollectionListOptions, bool?>(
        name: 'topLevelOnly',
        jsonKey: 'topLevelOnly',
        pointer: CollectionListOptions.topLevelOnlyPointer,
        get: _getTopLevelOnly,
        set: _setTopLevelOnly,
      );

  static final List<ZorphyField<CollectionListOptions, Object?>> all =
      List.unmodifiable([
        filter.asObject,
        filterOperator.asObject,
        skip.asObject,
        sort.asObject,
        take.asObject,
        topLevelOnly.asObject,
      ]);

  static CollectionFilterParameter? _getFilter(CollectionListOptions root) =>
      root.filter;

  static CollectionListOptions _setFilter(
    CollectionListOptions root,
    CollectionFilterParameter? value,
  ) => root.copyWith(filter: value);

  static LogicalOperator? _getFilterOperator(CollectionListOptions root) =>
      root.filterOperator;

  static CollectionListOptions _setFilterOperator(
    CollectionListOptions root,
    LogicalOperator? value,
  ) => root.copyWith(filterOperator: value);

  static int? _getSkip(CollectionListOptions root) => root.skip;

  static CollectionListOptions _setSkip(
    CollectionListOptions root,
    int? value,
  ) => root.copyWith(skip: value);

  static CollectionSortParameter? _getSort(CollectionListOptions root) =>
      root.sort;

  static CollectionListOptions _setSort(
    CollectionListOptions root,
    CollectionSortParameter? value,
  ) => root.copyWith(sort: value);

  static int? _getTake(CollectionListOptions root) => root.take;

  static CollectionListOptions _setTake(
    CollectionListOptions root,
    int? value,
  ) => root.copyWith(take: value);

  static bool? _getTopLevelOnly(CollectionListOptions root) =>
      root.topLevelOnly;

  static CollectionListOptions _setTopLevelOnly(
    CollectionListOptions root,
    bool? value,
  ) => root.copyWith(topLevelOnly: value);
}

/// The reflection-free value descriptor for [CollectionListOptions] (arrrrny/zorphy#1167).
final class _CollectionListOptionsDescriptor
    implements ZorphyValueDescriptor<CollectionListOptions> {
  const _CollectionListOptionsDescriptor._();

  static final List<ZorphyDescriptorField<CollectionListOptions, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<CollectionListOptions, Object?>(
      'filter',
      (entity) => entity.filter,
      (entity, value) =>
          entity.copyWith(filter: value as CollectionFilterParameter?),
    )),
    (ZorphyDescriptorField<CollectionListOptions, Object?>(
      'filterOperator',
      (entity) => entity.filterOperator,
      (entity, value) =>
          entity.copyWith(filterOperator: value as LogicalOperator?),
    )),
    (ZorphyDescriptorField<CollectionListOptions, Object?>(
      'skip',
      (entity) => entity.skip,
      (entity, value) => entity.copyWith(skip: value as int?),
    )),
    (ZorphyDescriptorField<CollectionListOptions, Object?>(
      'sort',
      (entity) => entity.sort,
      (entity, value) =>
          entity.copyWith(sort: value as CollectionSortParameter?),
    )),
    (ZorphyDescriptorField<CollectionListOptions, Object?>(
      'take',
      (entity) => entity.take,
      (entity, value) => entity.copyWith(take: value as int?),
    )),
    (ZorphyDescriptorField<CollectionListOptions, Object?>(
      'topLevelOnly',
      (entity) => entity.topLevelOnly,
      (entity, value) => entity.copyWith(topLevelOnly: value as bool?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    CollectionListOptions.filterPointer,
    CollectionListOptions.filterOperatorPointer,
    CollectionListOptions.skipPointer,
    CollectionListOptions.sortPointer,
    CollectionListOptions.takePointer,
    CollectionListOptions.topLevelOnlyPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    CollectionListOptions.filterPointer,
    CollectionListOptions.filterOperatorPointer,
    CollectionListOptions.skipPointer,
    CollectionListOptions.sortPointer,
    CollectionListOptions.takePointer,
    CollectionListOptions.topLevelOnlyPointer,
  ];

  String get typeName {
    return 'CollectionListOptions';
  }

  List<ZorphyDescriptorField<CollectionListOptions, Object?>> get fields {
    return [
      ZorphyDescriptorField<CollectionListOptions, Object?>(
        'filter',
        (entity) => entity.filter,
        (entity, value) =>
            entity.copyWith(filter: value as CollectionFilterParameter?),
      ),
      ZorphyDescriptorField<CollectionListOptions, Object?>(
        'filterOperator',
        (entity) => entity.filterOperator,
        (entity, value) =>
            entity.copyWith(filterOperator: value as LogicalOperator?),
      ),
      ZorphyDescriptorField<CollectionListOptions, Object?>(
        'skip',
        (entity) => entity.skip,
        (entity, value) => entity.copyWith(skip: value as int?),
      ),
      ZorphyDescriptorField<CollectionListOptions, Object?>(
        'sort',
        (entity) => entity.sort,
        (entity, value) =>
            entity.copyWith(sort: value as CollectionSortParameter?),
      ),
      ZorphyDescriptorField<CollectionListOptions, Object?>(
        'take',
        (entity) => entity.take,
        (entity, value) => entity.copyWith(take: value as int?),
      ),
      ZorphyDescriptorField<CollectionListOptions, Object?>(
        'topLevelOnly',
        (entity) => entity.topLevelOnly,
        (entity, value) => entity.copyWith(topLevelOnly: value as bool?),
      ),
    ];
  }

  Map<String, Object?> toWire(CollectionListOptions entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CollectionListOptions> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CollectionListOptions.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<CollectionListOptions, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<CollectionListOptions, Object?>?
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
