// dart format width=80
part of 'search_input.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class SearchInput implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  SearchInput.fromTrusted({
    this.collectionId,
    this.collectionSlug,
    List<FacetValueFilterInput>? facetValueFilters,
    this.groupByProduct,
    this.skip,
    this.sort,
    this.take,
    this.term,
  }) : facetValueFilters = facetValueFilters == null
           ? null
           : List<FacetValueFilterInput>.unmodifiable(facetValueFilters);

  final String? collectionId;

  final String? collectionSlug;

  final List<FacetValueFilterInput>? facetValueFilters;

  final bool? groupByProduct;

  final int? skip;

  final SearchResultSortParameter? sort;

  final int? take;

  final String? term;

  static const SearchInputLenses lenses = SearchInputLenses();

  static const ZorphyValueDescriptor<SearchInput> descriptor =
      _SearchInputDescriptor._();

  static const String collectionIdPointer = '/collectionId';

  static const String collectionSlugPointer = '/collectionSlug';

  static const String facetValueFiltersPointer = '/facetValueFilters';

  static const String groupByProductPointer = '/groupByProduct';

  static const String skipPointer = '/skip';

  static const String sortPointer = '/sort';

  static const String takePointer = '/take';

  static const String termPointer = '/term';

  SearchInputCopyWith get copyWith => _SearchInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchInput &&
        this.collectionId == other.collectionId &&
        this.collectionSlug == other.collectionSlug &&
        ZorphyCollections.equals(
          this.facetValueFilters,
          other.facetValueFilters,
        ) &&
        this.groupByProduct == other.groupByProduct &&
        this.skip == other.skip &&
        this.sort == other.sort &&
        this.take == other.take &&
        this.term == other.term;
  }

  @override
  int get hashCode => Object.hashAll([
    collectionId,
    collectionSlug,
    ZorphyCollections.hash(facetValueFilters),
    groupByProduct,
    skip,
    sort,
    take,
    term,
  ]);

  @override
  String toString() =>
      'SearchInput(collectionId: ${collectionId}, collectionSlug: ${collectionSlug}, facetValueFilters: ${facetValueFilters}, groupByProduct: ${groupByProduct}, skip: ${skip}, sort: ${sort}, take: ${take}, term: ${term})';

  static ZorphyBoundaryResult<SearchInput> fromWire(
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
      return BoundaryErr<SearchInput>(
        targetType: 'SearchInput',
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
          'collectionId',
          'collectionSlug',
          'facetValueFilters',
          'groupByProduct',
          'skip',
          'sort',
          'take',
          'term',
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
    final Object? raw_collectionId = rawMap['collectionId'];
    String? _collectionId;
    if (raw_collectionId != null) {
      _collectionId = _boundaryAs<String>(
        raw_collectionId,
        collectionIdPointer,
        violations,
      );
    }
    final Object? raw_collectionSlug = rawMap['collectionSlug'];
    String? _collectionSlug;
    if (raw_collectionSlug != null) {
      _collectionSlug = _boundaryAs<String>(
        raw_collectionSlug,
        collectionSlugPointer,
        violations,
      );
    }
    final Object? raw_facetValueFilters = rawMap['facetValueFilters'];
    List<FacetValueFilterInput>? _facetValueFilters;
    if (raw_facetValueFilters != null) {
      final list_facetValueFilters = _boundaryList(
        raw_facetValueFilters,
        facetValueFiltersPointer,
        violations,
      );
      if (list_facetValueFilters != null) {
        final decoded_facetValueFilters = <FacetValueFilterInput>[];
        for (var i = 0; i < list_facetValueFilters.length; i++) {
          final path_facetValueFilters = facetValueFiltersPointer + '[$i]';
          final element_facetValueFilters = _boundaryObject(
            list_facetValueFilters[i],
            path_facetValueFilters,
            violations,
          );
          if (element_facetValueFilters != null) {
            FacetValueFilterInput.fromWire(
              element_facetValueFilters,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_facetValueFilters.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_facetValueFilters),
              ),
            );
          }
        }
        _facetValueFilters = decoded_facetValueFilters;
      }
    }
    final Object? raw_groupByProduct = rawMap['groupByProduct'];
    bool? _groupByProduct;
    if (raw_groupByProduct != null) {
      _groupByProduct = _boundaryAs<bool>(
        raw_groupByProduct,
        groupByProductPointer,
        violations,
      );
    }
    final Object? raw_skip = rawMap['skip'];
    int? _skip;
    if (raw_skip != null) {
      _skip = _boundaryAs<int>(raw_skip, skipPointer, violations);
    }
    final Object? raw_sort = rawMap['sort'];
    SearchResultSortParameter? _sort;
    if (raw_sort != null) {
      final map_sort = _boundaryObject(raw_sort, sortPointer, violations);
      if (map_sort != null) {
        SearchResultSortParameter.fromWire(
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
    final Object? raw_term = rawMap['term'];
    String? _term;
    if (raw_term != null) {
      _term = _boundaryAs<String>(raw_term, termPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchInput>(
        targetType: 'SearchInput',
        violations: violations,
      );
    }
    return BoundaryOk<SearchInput>(
      SearchInput.fromTrusted(
        collectionId: _collectionId,
        collectionSlug: _collectionSlug,
        facetValueFilters: _facetValueFilters,
        groupByProduct: _groupByProduct,
        skip: _skip,
        sort: _sort,
        take: _take,
        term: _term,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchInput',
      );
    }
    final map = <String, Object?>{};
    final _collectionId = this.collectionId;
    if (_collectionId != null) {
      map['collectionId'] = _collectionId;
    }
    final _collectionSlug = this.collectionSlug;
    if (_collectionSlug != null) {
      map['collectionSlug'] = _collectionSlug;
    }
    final _facetValueFilters = this.facetValueFilters;
    if (_facetValueFilters != null) {
      map['facetValueFilters'] = _facetValueFilters
          .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
          .toList();
    }
    final _groupByProduct = this.groupByProduct;
    if (_groupByProduct != null) {
      map['groupByProduct'] = _groupByProduct;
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
    final _term = this.term;
    if (_term != null) {
      map['term'] = _term;
    }
    return map;
  }

  static ZorphyBoundaryResult<SearchInput> fromJson(Map<String, dynamic> json) {
    return SearchInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchInput, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      collectionIdPointer => ZorphyLens<SearchInput, Object?>(
        path: collectionIdPointer,
        get: (root) => root.collectionId,
        set: (root, value) => root.copyWith(collectionId: value as String?),
      ),
      collectionSlugPointer => ZorphyLens<SearchInput, Object?>(
        path: collectionSlugPointer,
        get: (root) => root.collectionSlug,
        set: (root, value) => root.copyWith(collectionSlug: value as String?),
      ),
      facetValueFiltersPointer => ZorphyLens<SearchInput, Object?>(
        path: facetValueFiltersPointer,
        get: (root) => root.facetValueFilters,
        set: (root, value) => root.copyWith(
          facetValueFilters: value as List<FacetValueFilterInput>?,
        ),
      ),
      groupByProductPointer => ZorphyLens<SearchInput, Object?>(
        path: groupByProductPointer,
        get: (root) => root.groupByProduct,
        set: (root, value) => root.copyWith(groupByProduct: value as bool?),
      ),
      skipPointer => ZorphyLens<SearchInput, Object?>(
        path: skipPointer,
        get: (root) => root.skip,
        set: (root, value) => root.copyWith(skip: value as int?),
      ),
      sortPointer => ZorphyLens<SearchInput, Object?>(
        path: sortPointer,
        get: (root) => root.sort,
        set: (root, value) =>
            root.copyWith(sort: value as SearchResultSortParameter?),
      ),
      takePointer => ZorphyLens<SearchInput, Object?>(
        path: takePointer,
        get: (root) => root.take,
        set: (root, value) => root.copyWith(take: value as int?),
      ),
      termPointer => ZorphyLens<SearchInput, Object?>(
        path: termPointer,
        get: (root) => root.term,
        set: (root, value) => root.copyWith(term: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class SearchInputCopyWith {
  SearchInput call({
    Object? collectionId = _sentinel,
    Object? collectionSlug = _sentinel,
    Object? facetValueFilters = _sentinel,
    Object? groupByProduct = _sentinel,
    Object? skip = _sentinel,
    Object? sort = _sentinel,
    Object? take = _sentinel,
    Object? term = _sentinel,
  });
}

final class _SearchInputCopyWith implements SearchInputCopyWith {
  const _SearchInputCopyWith(this._value);

  final SearchInput _value;

  @override
  SearchInput call({
    Object? collectionId = _sentinel,
    Object? collectionSlug = _sentinel,
    Object? facetValueFilters = _sentinel,
    Object? groupByProduct = _sentinel,
    Object? skip = _sentinel,
    Object? sort = _sentinel,
    Object? take = _sentinel,
    Object? term = _sentinel,
  }) {
    _value;
    return SearchInput.fromTrusted(
      collectionId: _zorphyCopyWithIdentical(collectionId, _sentinel)
          ? _value.collectionId
          : collectionId as String?,
      collectionSlug: _zorphyCopyWithIdentical(collectionSlug, _sentinel)
          ? _value.collectionSlug
          : collectionSlug as String?,
      facetValueFilters: _zorphyCopyWithIdentical(facetValueFilters, _sentinel)
          ? _value.facetValueFilters
          : facetValueFilters as List<FacetValueFilterInput>?,
      groupByProduct: _zorphyCopyWithIdentical(groupByProduct, _sentinel)
          ? _value.groupByProduct
          : groupByProduct as bool?,
      skip: _zorphyCopyWithIdentical(skip, _sentinel)
          ? _value.skip
          : skip as int?,
      sort: _zorphyCopyWithIdentical(sort, _sentinel)
          ? _value.sort
          : sort as SearchResultSortParameter?,
      take: _zorphyCopyWithIdentical(take, _sentinel)
          ? _value.take
          : take as int?,
      term: _zorphyCopyWithIdentical(term, _sentinel)
          ? _value.term
          : term as String?,
    );
  }
}

class SearchInputMockData {
  SearchInputMockData._();

  static SearchInput single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SearchInputMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SearchInput.fromTrusted(
      collectionId: 'collectionid-${seed}',
      collectionSlug: 'collectionslug-${seed}',
      facetValueFilters: [
        ?FacetValueFilterInputMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      groupByProduct: (seed + 521) % 2 == 0,
      skip: seed % 97 + 159,
      sort: SearchResultSortParameterMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      take: seed % 97 + 391,
      term: 'term-${seed}',
    );
  }

  static SearchInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchInput> list({int count = 10}) {
    return List<SearchInput>.generate(count, (index) => single(seed: index));
  }
}

class SearchInputWireFixtures {
  SearchInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchInputMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['collectionId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['collectionSlug'] = 12345);
    maps.add(
      Map<String, Object?>.of(base)..['facetValueFilters'] = 'not-a-list',
    );
    maps.add(Map<String, Object?>.of(base)..['groupByProduct'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['skip'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..['take'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..['term'] = 12345);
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

List<Object?>? _boundaryList(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is List<Object?>) {
    return value;
  }
  if (value is List) {
    return List<Object?>.of(value);
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'List<Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [SearchInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchInputLenses {
  const SearchInputLenses();

  ZorphyLens<SearchInput, String?> get collectionId =>
      const ZorphyLens<SearchInput, String?>(
        path: SearchInput.collectionIdPointer,
        get: _getCollectionId,
        set: _setCollectionId,
      );

  static String? _getCollectionId(SearchInput root) => root.collectionId;

  static SearchInput _setCollectionId(SearchInput root, String? value) =>
      root.copyWith(collectionId: value);

  ZorphyLens<SearchInput, String?> get collectionSlug =>
      const ZorphyLens<SearchInput, String?>(
        path: SearchInput.collectionSlugPointer,
        get: _getCollectionSlug,
        set: _setCollectionSlug,
      );

  static String? _getCollectionSlug(SearchInput root) => root.collectionSlug;

  static SearchInput _setCollectionSlug(SearchInput root, String? value) =>
      root.copyWith(collectionSlug: value);

  ZorphyLens<SearchInput, List<FacetValueFilterInput>?> get facetValueFilters =>
      const ZorphyLens<SearchInput, List<FacetValueFilterInput>?>(
        path: SearchInput.facetValueFiltersPointer,
        get: _getFacetValueFilters,
        set: _setFacetValueFilters,
      );

  static List<FacetValueFilterInput>? _getFacetValueFilters(SearchInput root) =>
      root.facetValueFilters;

  static SearchInput _setFacetValueFilters(
    SearchInput root,
    List<FacetValueFilterInput>? value,
  ) => root.copyWith(facetValueFilters: value);

  ZorphyLens<SearchInput, bool?> get groupByProduct =>
      const ZorphyLens<SearchInput, bool?>(
        path: SearchInput.groupByProductPointer,
        get: _getGroupByProduct,
        set: _setGroupByProduct,
      );

  static bool? _getGroupByProduct(SearchInput root) => root.groupByProduct;

  static SearchInput _setGroupByProduct(SearchInput root, bool? value) =>
      root.copyWith(groupByProduct: value);

  ZorphyLens<SearchInput, int?> get skip => const ZorphyLens<SearchInput, int?>(
    path: SearchInput.skipPointer,
    get: _getSkip,
    set: _setSkip,
  );

  static int? _getSkip(SearchInput root) => root.skip;

  static SearchInput _setSkip(SearchInput root, int? value) =>
      root.copyWith(skip: value);

  ZorphyLens<SearchInput, SearchResultSortParameter?> get sort =>
      const ZorphyLens<SearchInput, SearchResultSortParameter?>(
        path: SearchInput.sortPointer,
        get: _getSort,
        set: _setSort,
      );

  static SearchResultSortParameter? _getSort(SearchInput root) => root.sort;

  static SearchInput _setSort(
    SearchInput root,
    SearchResultSortParameter? value,
  ) => root.copyWith(sort: value);

  ZorphyLens<SearchInput, int?> get take => const ZorphyLens<SearchInput, int?>(
    path: SearchInput.takePointer,
    get: _getTake,
    set: _setTake,
  );

  static int? _getTake(SearchInput root) => root.take;

  static SearchInput _setTake(SearchInput root, int? value) =>
      root.copyWith(take: value);

  ZorphyLens<SearchInput, String?> get term =>
      const ZorphyLens<SearchInput, String?>(
        path: SearchInput.termPointer,
        get: _getTerm,
        set: _setTerm,
      );

  static String? _getTerm(SearchInput root) => root.term;

  static SearchInput _setTerm(SearchInput root, String? value) =>
      root.copyWith(term: value);
}

/// Typed field descriptors over [SearchInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchInputFields.all`.
abstract final class SearchInputFields {
  static const ZorphyField<SearchInput, String?> collectionId =
      ZorphyField<SearchInput, String?>(
        name: 'collectionId',
        jsonKey: 'collectionId',
        pointer: SearchInput.collectionIdPointer,
        get: _getCollectionId,
        set: _setCollectionId,
      );

  static const ZorphyField<SearchInput, String?> collectionSlug =
      ZorphyField<SearchInput, String?>(
        name: 'collectionSlug',
        jsonKey: 'collectionSlug',
        pointer: SearchInput.collectionSlugPointer,
        get: _getCollectionSlug,
        set: _setCollectionSlug,
      );

  static const ZorphyField<SearchInput, List<FacetValueFilterInput>?>
  facetValueFilters = ZorphyField<SearchInput, List<FacetValueFilterInput>?>(
    name: 'facetValueFilters',
    jsonKey: 'facetValueFilters',
    pointer: SearchInput.facetValueFiltersPointer,
    get: _getFacetValueFilters,
    set: _setFacetValueFilters,
  );

  static const ZorphyField<SearchInput, bool?> groupByProduct =
      ZorphyField<SearchInput, bool?>(
        name: 'groupByProduct',
        jsonKey: 'groupByProduct',
        pointer: SearchInput.groupByProductPointer,
        get: _getGroupByProduct,
        set: _setGroupByProduct,
      );

  static const ZorphyField<SearchInput, int?> skip =
      ZorphyField<SearchInput, int?>(
        name: 'skip',
        jsonKey: 'skip',
        pointer: SearchInput.skipPointer,
        get: _getSkip,
        set: _setSkip,
      );

  static const ZorphyField<SearchInput, SearchResultSortParameter?> sort =
      ZorphyField<SearchInput, SearchResultSortParameter?>(
        name: 'sort',
        jsonKey: 'sort',
        pointer: SearchInput.sortPointer,
        get: _getSort,
        set: _setSort,
      );

  static const ZorphyField<SearchInput, int?> take =
      ZorphyField<SearchInput, int?>(
        name: 'take',
        jsonKey: 'take',
        pointer: SearchInput.takePointer,
        get: _getTake,
        set: _setTake,
      );

  static const ZorphyField<SearchInput, String?> term =
      ZorphyField<SearchInput, String?>(
        name: 'term',
        jsonKey: 'term',
        pointer: SearchInput.termPointer,
        get: _getTerm,
        set: _setTerm,
      );

  static final List<ZorphyField<SearchInput, Object?>> all = List.unmodifiable([
    collectionId.asObject,
    collectionSlug.asObject,
    facetValueFilters.asObject,
    groupByProduct.asObject,
    skip.asObject,
    sort.asObject,
    take.asObject,
    term.asObject,
  ]);

  static String? _getCollectionId(SearchInput root) => root.collectionId;

  static SearchInput _setCollectionId(SearchInput root, String? value) =>
      root.copyWith(collectionId: value);

  static String? _getCollectionSlug(SearchInput root) => root.collectionSlug;

  static SearchInput _setCollectionSlug(SearchInput root, String? value) =>
      root.copyWith(collectionSlug: value);

  static List<FacetValueFilterInput>? _getFacetValueFilters(SearchInput root) =>
      root.facetValueFilters;

  static SearchInput _setFacetValueFilters(
    SearchInput root,
    List<FacetValueFilterInput>? value,
  ) => root.copyWith(facetValueFilters: value);

  static bool? _getGroupByProduct(SearchInput root) => root.groupByProduct;

  static SearchInput _setGroupByProduct(SearchInput root, bool? value) =>
      root.copyWith(groupByProduct: value);

  static int? _getSkip(SearchInput root) => root.skip;

  static SearchInput _setSkip(SearchInput root, int? value) =>
      root.copyWith(skip: value);

  static SearchResultSortParameter? _getSort(SearchInput root) => root.sort;

  static SearchInput _setSort(
    SearchInput root,
    SearchResultSortParameter? value,
  ) => root.copyWith(sort: value);

  static int? _getTake(SearchInput root) => root.take;

  static SearchInput _setTake(SearchInput root, int? value) =>
      root.copyWith(take: value);

  static String? _getTerm(SearchInput root) => root.term;

  static SearchInput _setTerm(SearchInput root, String? value) =>
      root.copyWith(term: value);
}

/// The reflection-free value descriptor for [SearchInput] (arrrrny/zorphy#1167).
final class _SearchInputDescriptor
    implements ZorphyValueDescriptor<SearchInput> {
  const _SearchInputDescriptor._();

  static final List<ZorphyDescriptorField<SearchInput, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SearchInput, Object?>(
      'collectionId',
      (entity) => entity.collectionId,
      (entity, value) => entity.copyWith(collectionId: value as String?),
    )),
    (ZorphyDescriptorField<SearchInput, Object?>(
      'collectionSlug',
      (entity) => entity.collectionSlug,
      (entity, value) => entity.copyWith(collectionSlug: value as String?),
    )),
    (ZorphyDescriptorField<SearchInput, Object?>(
      'facetValueFilters',
      (entity) => entity.facetValueFilters,
      (entity, value) => entity.copyWith(
        facetValueFilters: value as List<FacetValueFilterInput>?,
      ),
    )),
    (ZorphyDescriptorField<SearchInput, Object?>(
      'groupByProduct',
      (entity) => entity.groupByProduct,
      (entity, value) => entity.copyWith(groupByProduct: value as bool?),
    )),
    (ZorphyDescriptorField<SearchInput, Object?>(
      'skip',
      (entity) => entity.skip,
      (entity, value) => entity.copyWith(skip: value as int?),
    )),
    (ZorphyDescriptorField<SearchInput, Object?>(
      'sort',
      (entity) => entity.sort,
      (entity, value) =>
          entity.copyWith(sort: value as SearchResultSortParameter?),
    )),
    (ZorphyDescriptorField<SearchInput, Object?>(
      'take',
      (entity) => entity.take,
      (entity, value) => entity.copyWith(take: value as int?),
    )),
    (ZorphyDescriptorField<SearchInput, Object?>(
      'term',
      (entity) => entity.term,
      (entity, value) => entity.copyWith(term: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchInput.collectionIdPointer,
    SearchInput.collectionSlugPointer,
    SearchInput.facetValueFiltersPointer,
    SearchInput.groupByProductPointer,
    SearchInput.skipPointer,
    SearchInput.sortPointer,
    SearchInput.takePointer,
    SearchInput.termPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchInput.collectionIdPointer,
    SearchInput.collectionSlugPointer,
    SearchInput.facetValueFiltersPointer,
    SearchInput.groupByProductPointer,
    SearchInput.skipPointer,
    SearchInput.sortPointer,
    SearchInput.takePointer,
    SearchInput.termPointer,
  ];

  String get typeName {
    return 'SearchInput';
  }

  List<ZorphyDescriptorField<SearchInput, Object?>> get fields {
    return [
      ZorphyDescriptorField<SearchInput, Object?>(
        'collectionId',
        (entity) => entity.collectionId,
        (entity, value) => entity.copyWith(collectionId: value as String?),
      ),
      ZorphyDescriptorField<SearchInput, Object?>(
        'collectionSlug',
        (entity) => entity.collectionSlug,
        (entity, value) => entity.copyWith(collectionSlug: value as String?),
      ),
      ZorphyDescriptorField<SearchInput, Object?>(
        'facetValueFilters',
        (entity) => entity.facetValueFilters,
        (entity, value) => entity.copyWith(
          facetValueFilters: value as List<FacetValueFilterInput>?,
        ),
      ),
      ZorphyDescriptorField<SearchInput, Object?>(
        'groupByProduct',
        (entity) => entity.groupByProduct,
        (entity, value) => entity.copyWith(groupByProduct: value as bool?),
      ),
      ZorphyDescriptorField<SearchInput, Object?>(
        'skip',
        (entity) => entity.skip,
        (entity, value) => entity.copyWith(skip: value as int?),
      ),
      ZorphyDescriptorField<SearchInput, Object?>(
        'sort',
        (entity) => entity.sort,
        (entity, value) =>
            entity.copyWith(sort: value as SearchResultSortParameter?),
      ),
      ZorphyDescriptorField<SearchInput, Object?>(
        'take',
        (entity) => entity.take,
        (entity, value) => entity.copyWith(take: value as int?),
      ),
      ZorphyDescriptorField<SearchInput, Object?>(
        'term',
        (entity) => entity.term,
        (entity, value) => entity.copyWith(term: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(SearchInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchInput.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SearchInput, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SearchInput, Object?>? _descriptorByPointer(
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
