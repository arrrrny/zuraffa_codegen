// dart format width=80
part of 'product_list_options.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ProductListOptions
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ProductListOptions.fromTrusted({
    this.filter,
    this.filterOperator,
    this.skip,
    this.sort,
    this.take,
  });

  final ProductFilterParameter? filter;

  final LogicalOperator? filterOperator;

  final int? skip;

  final ProductSortParameter? sort;

  final int? take;

  static const ProductListOptionsLenses lenses = ProductListOptionsLenses();

  static const ZorphyValueDescriptor<ProductListOptions> descriptor =
      _ProductListOptionsDescriptor._();

  static const String filterPointer = '/filter';

  static const String filterOperatorPointer = '/filterOperator';

  static const String skipPointer = '/skip';

  static const String sortPointer = '/sort';

  static const String takePointer = '/take';

  ProductListOptionsCopyWith get copyWith => _ProductListOptionsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductListOptions &&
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
      'ProductListOptions(filter: ${filter}, filterOperator: ${filterOperator}, skip: ${skip}, sort: ${sort}, take: ${take})';

  static ZorphyBoundaryResult<ProductListOptions> fromWire(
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
      return BoundaryErr<ProductListOptions>(
        targetType: 'ProductListOptions',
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
    ProductFilterParameter? _filter;
    if (raw_filter != null) {
      final map_filter = _boundaryObject(raw_filter, filterPointer, violations);
      if (map_filter != null) {
        ProductFilterParameter.fromWire(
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
    ProductSortParameter? _sort;
    if (raw_sort != null) {
      final map_sort = _boundaryObject(raw_sort, sortPointer, violations);
      if (map_sort != null) {
        ProductSortParameter.fromWire(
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
      return BoundaryErr<ProductListOptions>(
        targetType: 'ProductListOptions',
        violations: violations,
      );
    }
    return BoundaryOk<ProductListOptions>(
      ProductListOptions.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ProductListOptions',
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

  static ZorphyBoundaryResult<ProductListOptions> fromJson(
    Map<String, dynamic> json,
  ) {
    return ProductListOptions.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProductListOptions].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProductListOptions, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      filterPointer => ZorphyLens<ProductListOptions, Object?>(
        path: filterPointer,
        get: (root) => root.filter,
        set: (root, value) =>
            root.copyWith(filter: value as ProductFilterParameter?),
      ),
      filterOperatorPointer => ZorphyLens<ProductListOptions, Object?>(
        path: filterOperatorPointer,
        get: (root) => root.filterOperator,
        set: (root, value) =>
            root.copyWith(filterOperator: value as LogicalOperator?),
      ),
      skipPointer => ZorphyLens<ProductListOptions, Object?>(
        path: skipPointer,
        get: (root) => root.skip,
        set: (root, value) => root.copyWith(skip: value as int?),
      ),
      sortPointer => ZorphyLens<ProductListOptions, Object?>(
        path: sortPointer,
        get: (root) => root.sort,
        set: (root, value) =>
            root.copyWith(sort: value as ProductSortParameter?),
      ),
      takePointer => ZorphyLens<ProductListOptions, Object?>(
        path: takePointer,
        get: (root) => root.take,
        set: (root, value) => root.copyWith(take: value as int?),
      ),
      _ => null,
    };
  }
}

abstract interface class ProductListOptionsCopyWith {
  ProductListOptions call({
    Object? filter = _sentinel,
    Object? filterOperator = _sentinel,
    Object? skip = _sentinel,
    Object? sort = _sentinel,
    Object? take = _sentinel,
  });
}

final class _ProductListOptionsCopyWith implements ProductListOptionsCopyWith {
  const _ProductListOptionsCopyWith(this._value);

  final ProductListOptions _value;

  @override
  ProductListOptions call({
    Object? filter = _sentinel,
    Object? filterOperator = _sentinel,
    Object? skip = _sentinel,
    Object? sort = _sentinel,
    Object? take = _sentinel,
  }) {
    _value;
    return ProductListOptions.fromTrusted(
      filter: _zorphyCopyWithIdentical(filter, _sentinel)
          ? _value.filter
          : filter as ProductFilterParameter?,
      filterOperator: _zorphyCopyWithIdentical(filterOperator, _sentinel)
          ? _value.filterOperator
          : filterOperator as LogicalOperator?,
      skip: _zorphyCopyWithIdentical(skip, _sentinel)
          ? _value.skip
          : skip as int?,
      sort: _zorphyCopyWithIdentical(sort, _sentinel)
          ? _value.sort
          : sort as ProductSortParameter?,
      take: _zorphyCopyWithIdentical(take, _sentinel)
          ? _value.take
          : take as int?,
    );
  }
}

class ProductListOptionsMockData {
  ProductListOptionsMockData._();

  static ProductListOptions single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ProductListOptionsMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ProductListOptions.fromTrusted(
      filter: ProductFilterParameterMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      filterOperator:
          LogicalOperator.values[seed % LogicalOperator.values.length],
      skip: seed % 97 + 159,
      sort: ProductSortParameterMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      take: seed % 97 + 391,
    );
  }

  static ProductListOptions? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ProductListOptions> list({int count = 10}) {
    return List<ProductListOptions>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ProductListOptionsWireFixtures {
  ProductListOptionsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProductListOptionsMockData.single(seed: seed).toWire();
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

/// Typed lenses over [ProductListOptions] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProductListOptions.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProductListOptionsLenses {
  const ProductListOptionsLenses();

  ZorphyLens<ProductListOptions, ProductFilterParameter?> get filter =>
      const ZorphyLens<ProductListOptions, ProductFilterParameter?>(
        path: ProductListOptions.filterPointer,
        get: _getFilter,
        set: _setFilter,
      );

  static ProductFilterParameter? _getFilter(ProductListOptions root) =>
      root.filter;

  static ProductListOptions _setFilter(
    ProductListOptions root,
    ProductFilterParameter? value,
  ) => root.copyWith(filter: value);

  ZorphyLens<ProductListOptions, LogicalOperator?> get filterOperator =>
      const ZorphyLens<ProductListOptions, LogicalOperator?>(
        path: ProductListOptions.filterOperatorPointer,
        get: _getFilterOperator,
        set: _setFilterOperator,
      );

  static LogicalOperator? _getFilterOperator(ProductListOptions root) =>
      root.filterOperator;

  static ProductListOptions _setFilterOperator(
    ProductListOptions root,
    LogicalOperator? value,
  ) => root.copyWith(filterOperator: value);

  ZorphyLens<ProductListOptions, int?> get skip =>
      const ZorphyLens<ProductListOptions, int?>(
        path: ProductListOptions.skipPointer,
        get: _getSkip,
        set: _setSkip,
      );

  static int? _getSkip(ProductListOptions root) => root.skip;

  static ProductListOptions _setSkip(ProductListOptions root, int? value) =>
      root.copyWith(skip: value);

  ZorphyLens<ProductListOptions, ProductSortParameter?> get sort =>
      const ZorphyLens<ProductListOptions, ProductSortParameter?>(
        path: ProductListOptions.sortPointer,
        get: _getSort,
        set: _setSort,
      );

  static ProductSortParameter? _getSort(ProductListOptions root) => root.sort;

  static ProductListOptions _setSort(
    ProductListOptions root,
    ProductSortParameter? value,
  ) => root.copyWith(sort: value);

  ZorphyLens<ProductListOptions, int?> get take =>
      const ZorphyLens<ProductListOptions, int?>(
        path: ProductListOptions.takePointer,
        get: _getTake,
        set: _setTake,
      );

  static int? _getTake(ProductListOptions root) => root.take;

  static ProductListOptions _setTake(ProductListOptions root, int? value) =>
      root.copyWith(take: value);
}

/// Typed field descriptors over [ProductListOptions] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProductListOptionsFields.all`.
abstract final class ProductListOptionsFields {
  static const ZorphyField<ProductListOptions, ProductFilterParameter?> filter =
      ZorphyField<ProductListOptions, ProductFilterParameter?>(
        name: 'filter',
        jsonKey: 'filter',
        pointer: ProductListOptions.filterPointer,
        get: _getFilter,
        set: _setFilter,
      );

  static const ZorphyField<ProductListOptions, LogicalOperator?>
  filterOperator = ZorphyField<ProductListOptions, LogicalOperator?>(
    name: 'filterOperator',
    jsonKey: 'filterOperator',
    pointer: ProductListOptions.filterOperatorPointer,
    get: _getFilterOperator,
    set: _setFilterOperator,
  );

  static const ZorphyField<ProductListOptions, int?> skip =
      ZorphyField<ProductListOptions, int?>(
        name: 'skip',
        jsonKey: 'skip',
        pointer: ProductListOptions.skipPointer,
        get: _getSkip,
        set: _setSkip,
      );

  static const ZorphyField<ProductListOptions, ProductSortParameter?> sort =
      ZorphyField<ProductListOptions, ProductSortParameter?>(
        name: 'sort',
        jsonKey: 'sort',
        pointer: ProductListOptions.sortPointer,
        get: _getSort,
        set: _setSort,
      );

  static const ZorphyField<ProductListOptions, int?> take =
      ZorphyField<ProductListOptions, int?>(
        name: 'take',
        jsonKey: 'take',
        pointer: ProductListOptions.takePointer,
        get: _getTake,
        set: _setTake,
      );

  static final List<ZorphyField<ProductListOptions, Object?>> all =
      List.unmodifiable([
        filter.asObject,
        filterOperator.asObject,
        skip.asObject,
        sort.asObject,
        take.asObject,
      ]);

  static ProductFilterParameter? _getFilter(ProductListOptions root) =>
      root.filter;

  static ProductListOptions _setFilter(
    ProductListOptions root,
    ProductFilterParameter? value,
  ) => root.copyWith(filter: value);

  static LogicalOperator? _getFilterOperator(ProductListOptions root) =>
      root.filterOperator;

  static ProductListOptions _setFilterOperator(
    ProductListOptions root,
    LogicalOperator? value,
  ) => root.copyWith(filterOperator: value);

  static int? _getSkip(ProductListOptions root) => root.skip;

  static ProductListOptions _setSkip(ProductListOptions root, int? value) =>
      root.copyWith(skip: value);

  static ProductSortParameter? _getSort(ProductListOptions root) => root.sort;

  static ProductListOptions _setSort(
    ProductListOptions root,
    ProductSortParameter? value,
  ) => root.copyWith(sort: value);

  static int? _getTake(ProductListOptions root) => root.take;

  static ProductListOptions _setTake(ProductListOptions root, int? value) =>
      root.copyWith(take: value);
}

/// The reflection-free value descriptor for [ProductListOptions] (arrrrny/zorphy#1167).
final class _ProductListOptionsDescriptor
    implements ZorphyValueDescriptor<ProductListOptions> {
  const _ProductListOptionsDescriptor._();

  static final List<ZorphyDescriptorField<ProductListOptions, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ProductListOptions, Object?>(
      'filter',
      (entity) => entity.filter,
      (entity, value) =>
          entity.copyWith(filter: value as ProductFilterParameter?),
    )),
    (ZorphyDescriptorField<ProductListOptions, Object?>(
      'filterOperator',
      (entity) => entity.filterOperator,
      (entity, value) =>
          entity.copyWith(filterOperator: value as LogicalOperator?),
    )),
    (ZorphyDescriptorField<ProductListOptions, Object?>(
      'skip',
      (entity) => entity.skip,
      (entity, value) => entity.copyWith(skip: value as int?),
    )),
    (ZorphyDescriptorField<ProductListOptions, Object?>(
      'sort',
      (entity) => entity.sort,
      (entity, value) => entity.copyWith(sort: value as ProductSortParameter?),
    )),
    (ZorphyDescriptorField<ProductListOptions, Object?>(
      'take',
      (entity) => entity.take,
      (entity, value) => entity.copyWith(take: value as int?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ProductListOptions.filterPointer,
    ProductListOptions.filterOperatorPointer,
    ProductListOptions.skipPointer,
    ProductListOptions.sortPointer,
    ProductListOptions.takePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ProductListOptions.filterPointer,
    ProductListOptions.filterOperatorPointer,
    ProductListOptions.skipPointer,
    ProductListOptions.sortPointer,
    ProductListOptions.takePointer,
  ];

  String get typeName {
    return 'ProductListOptions';
  }

  List<ZorphyDescriptorField<ProductListOptions, Object?>> get fields {
    return [
      ZorphyDescriptorField<ProductListOptions, Object?>(
        'filter',
        (entity) => entity.filter,
        (entity, value) =>
            entity.copyWith(filter: value as ProductFilterParameter?),
      ),
      ZorphyDescriptorField<ProductListOptions, Object?>(
        'filterOperator',
        (entity) => entity.filterOperator,
        (entity, value) =>
            entity.copyWith(filterOperator: value as LogicalOperator?),
      ),
      ZorphyDescriptorField<ProductListOptions, Object?>(
        'skip',
        (entity) => entity.skip,
        (entity, value) => entity.copyWith(skip: value as int?),
      ),
      ZorphyDescriptorField<ProductListOptions, Object?>(
        'sort',
        (entity) => entity.sort,
        (entity, value) =>
            entity.copyWith(sort: value as ProductSortParameter?),
      ),
      ZorphyDescriptorField<ProductListOptions, Object?>(
        'take',
        (entity) => entity.take,
        (entity, value) => entity.copyWith(take: value as int?),
      ),
    ];
  }

  Map<String, Object?> toWire(ProductListOptions entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ProductListOptions> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ProductListOptions.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ProductListOptions, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ProductListOptions, Object?>?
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
