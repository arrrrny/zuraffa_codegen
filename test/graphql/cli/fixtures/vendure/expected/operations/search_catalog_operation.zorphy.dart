// dart format width=80
part of 'search_catalog_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class SearchCatalogVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchCatalogVariables.fromTrusted({required this.input});

  final SearchInput input;

  static const SearchCatalogVariablesLenses lenses =
      SearchCatalogVariablesLenses();

  static const ZorphyValueDescriptor<SearchCatalogVariables> descriptor =
      _SearchCatalogVariablesDescriptor._();

  static const String inputPointer = '/input';

  SearchCatalogVariablesCopyWith get copyWith =>
      _SearchCatalogVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogVariables && this.input == other.input;
  }

  @override
  int get hashCode => Object.hashAll([input]);

  @override
  String toString() => 'SearchCatalogVariables(input: ${input})';

  static ZorphyBoundaryResult<SearchCatalogVariables> fromWire(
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
      return BoundaryErr<SearchCatalogVariables>(
        targetType: 'SearchCatalogVariables',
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
        if (!<String>{'input'}.contains(key)) {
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
    final Object? raw_input = rawMap['input'];
    SearchInput? _input;
    final map_input = _boundaryObject(raw_input, inputPointer, violations);
    if (map_input != null) {
      SearchInput.fromWire(
        map_input,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _input = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, inputPointer)),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchCatalogVariables>(
        targetType: 'SearchCatalogVariables',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogVariables>(
      SearchCatalogVariables.fromTrusted(input: _input!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogVariables',
      );
    }
    final map = <String, Object?>{};
    map['input'] = this.input.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<SearchCatalogVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return SearchCatalogVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchCatalogVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      inputPointer => ZorphyLens<SearchCatalogVariables, Object?>(
        path: inputPointer,
        get: (root) => root.input,
        set: (root, value) => root.copyWith(input: value as SearchInput),
      ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogVariablesCopyWith {
  SearchCatalogVariables call({SearchInput? input});
}

final class _SearchCatalogVariablesCopyWith
    implements SearchCatalogVariablesCopyWith {
  const _SearchCatalogVariablesCopyWith(this._value);

  final SearchCatalogVariables _value;

  @override
  SearchCatalogVariables call({Object? input}) {
    _value;
    return SearchCatalogVariables.fromTrusted(
      input: input == null ? _value.input : input as SearchInput,
    );
  }
}

class SearchCatalogVariablesMockData {
  SearchCatalogVariablesMockData._();

  static SearchCatalogVariables single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SearchCatalogVariablesMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SearchCatalogVariables.fromTrusted(
      input: SearchInputMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static SearchCatalogVariables? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogVariables> list({int count = 10}) {
    return List<SearchCatalogVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchCatalogVariablesWireFixtures {
  SearchCatalogVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('input'));
    return maps;
  }
}

final class SearchCatalogData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchCatalogData.fromTrusted({required this.search});

  final SearchCatalogDataSearch search;

  static const SearchCatalogDataLenses lenses = SearchCatalogDataLenses();

  static const ZorphyValueDescriptor<SearchCatalogData> descriptor =
      _SearchCatalogDataDescriptor._();

  static const String searchPointer = '/search';

  SearchCatalogDataCopyWith get copyWith => _SearchCatalogDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogData && this.search == other.search;
  }

  @override
  int get hashCode => Object.hashAll([search]);

  @override
  String toString() => 'SearchCatalogData(search: ${search})';

  static ZorphyBoundaryResult<SearchCatalogData> fromWire(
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
      return BoundaryErr<SearchCatalogData>(
        targetType: 'SearchCatalogData',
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
        if (!<String>{'search'}.contains(key)) {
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
    final Object? raw_search = rawMap['search'];
    SearchCatalogDataSearch? _search;
    final map_search = _boundaryObject(raw_search, searchPointer, violations);
    if (map_search != null) {
      SearchCatalogDataSearch.fromWire(
        map_search,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _search = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, searchPointer)),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchCatalogData>(
        targetType: 'SearchCatalogData',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogData>(
      SearchCatalogData.fromTrusted(search: _search!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogData',
      );
    }
    final map = <String, Object?>{};
    map['search'] = this.search.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<SearchCatalogData> fromJson(
    Map<String, dynamic> json,
  ) {
    return SearchCatalogData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchCatalogData, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/search/')) {
        final nested = SearchCatalogDataSearch.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<SearchCatalogData, SearchCatalogDataSearch>(
          path: searchPointer,
          get: (root) => root.search,
          set: (root, value) => root.copyWith(search: value),
        ).then(nested);
      }
    }
    return switch (pointer) {
      searchPointer => ZorphyLens<SearchCatalogData, Object?>(
        path: searchPointer,
        get: (root) => root.search,
        set: (root, value) =>
            root.copyWith(search: value as SearchCatalogDataSearch),
      ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataCopyWith {
  SearchCatalogData call({SearchCatalogDataSearch? search});
}

final class _SearchCatalogDataCopyWith implements SearchCatalogDataCopyWith {
  const _SearchCatalogDataCopyWith(this._value);

  final SearchCatalogData _value;

  @override
  SearchCatalogData call({Object? search}) {
    _value;
    return SearchCatalogData.fromTrusted(
      search: search == null
          ? _value.search
          : search as SearchCatalogDataSearch,
    );
  }
}

class SearchCatalogDataMockData {
  SearchCatalogDataMockData._();

  static SearchCatalogData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SearchCatalogDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SearchCatalogData.fromTrusted(
      search: SearchCatalogDataSearchMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static SearchCatalogData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogData> list({int count = 10}) {
    return List<SearchCatalogData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchCatalogDataWireFixtures {
  SearchCatalogDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('search'));
    return maps;
  }
}

final class SearchCatalogDataSearch
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  SearchCatalogDataSearch.fromTrusted({
    required List<SearchCatalogDataSearchItems> items,
    required this.totalItems,
    required List<SearchCatalogDataSearchFacetValues> facetValues,
    required List<SearchCatalogDataSearchCollections> collections,
  }) : items = List<SearchCatalogDataSearchItems>.unmodifiable(items),
       facetValues = List<SearchCatalogDataSearchFacetValues>.unmodifiable(
         facetValues,
       ),
       collections = List<SearchCatalogDataSearchCollections>.unmodifiable(
         collections,
       );

  final List<SearchCatalogDataSearchItems> items;

  final int totalItems;

  final List<SearchCatalogDataSearchFacetValues> facetValues;

  final List<SearchCatalogDataSearchCollections> collections;

  static const SearchCatalogDataSearchLenses lenses =
      SearchCatalogDataSearchLenses();

  static const ZorphyValueDescriptor<SearchCatalogDataSearch> descriptor =
      _SearchCatalogDataSearchDescriptor._();

  static const String itemsPointer = '/items';

  static const String totalItemsPointer = '/totalItems';

  static const String facetValuesPointer = '/facetValues';

  static const String collectionsPointer = '/collections';

  SearchCatalogDataSearchCopyWith get copyWith =>
      _SearchCatalogDataSearchCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogDataSearch &&
        ZorphyCollections.equals(this.items, other.items) &&
        this.totalItems == other.totalItems &&
        ZorphyCollections.equals(this.facetValues, other.facetValues) &&
        ZorphyCollections.equals(this.collections, other.collections);
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(items),
    totalItems,
    ZorphyCollections.hash(facetValues),
    ZorphyCollections.hash(collections),
  ]);

  @override
  String toString() =>
      'SearchCatalogDataSearch(items: ${items}, totalItems: ${totalItems}, facetValues: ${facetValues}, collections: ${collections})';

  static ZorphyBoundaryResult<SearchCatalogDataSearch> fromWire(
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
      return BoundaryErr<SearchCatalogDataSearch>(
        targetType: 'SearchCatalogDataSearch',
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
          'items',
          'totalItems',
          'facetValues',
          'collections',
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
    final Object? raw_items = rawMap['items'];
    List<SearchCatalogDataSearchItems>? _items;
    final list_items = _boundaryList(raw_items, itemsPointer, violations);
    if (list_items != null) {
      final decoded_items = <SearchCatalogDataSearchItems>[];
      for (var i = 0; i < list_items.length; i++) {
        final path_items = itemsPointer + '[$i]';
        final element_items = _boundaryObject(
          list_items[i],
          path_items,
          violations,
        );
        if (element_items != null) {
          SearchCatalogDataSearchItems.fromWire(
            element_items,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_items.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_items),
            ),
          );
        }
      }
      _items = decoded_items;
    }
    final Object? raw_totalItems = rawMap['totalItems'];
    final int? _totalItems = _boundaryAs<int>(
      raw_totalItems,
      totalItemsPointer,
      violations,
    );
    final Object? raw_facetValues = rawMap['facetValues'];
    List<SearchCatalogDataSearchFacetValues>? _facetValues;
    final list_facetValues = _boundaryList(
      raw_facetValues,
      facetValuesPointer,
      violations,
    );
    if (list_facetValues != null) {
      final decoded_facetValues = <SearchCatalogDataSearchFacetValues>[];
      for (var i = 0; i < list_facetValues.length; i++) {
        final path_facetValues = facetValuesPointer + '[$i]';
        final element_facetValues = _boundaryObject(
          list_facetValues[i],
          path_facetValues,
          violations,
        );
        if (element_facetValues != null) {
          SearchCatalogDataSearchFacetValues.fromWire(
            element_facetValues,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_facetValues.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_facetValues),
            ),
          );
        }
      }
      _facetValues = decoded_facetValues;
    }
    final Object? raw_collections = rawMap['collections'];
    List<SearchCatalogDataSearchCollections>? _collections;
    final list_collections = _boundaryList(
      raw_collections,
      collectionsPointer,
      violations,
    );
    if (list_collections != null) {
      final decoded_collections = <SearchCatalogDataSearchCollections>[];
      for (var i = 0; i < list_collections.length; i++) {
        final path_collections = collectionsPointer + '[$i]';
        final element_collections = _boundaryObject(
          list_collections[i],
          path_collections,
          violations,
        );
        if (element_collections != null) {
          SearchCatalogDataSearchCollections.fromWire(
            element_collections,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_collections.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_collections),
            ),
          );
        }
      }
      _collections = decoded_collections;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchCatalogDataSearch>(
        targetType: 'SearchCatalogDataSearch',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogDataSearch>(
      SearchCatalogDataSearch.fromTrusted(
        items: _items!,
        totalItems: _totalItems!,
        facetValues: _facetValues!,
        collections: _collections!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearch',
      );
    }
    final map = <String, Object?>{};
    map['items'] = this.items
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['totalItems'] = this.totalItems;
    map['facetValues'] = this.facetValues
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['collections'] = this.collections
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<SearchCatalogDataSearch> fromJson(
    Map<String, dynamic> json,
  ) {
    return SearchCatalogDataSearch.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearch].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchCatalogDataSearch, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      itemsPointer => ZorphyLens<SearchCatalogDataSearch, Object?>(
        path: itemsPointer,
        get: (root) => root.items,
        set: (root, value) =>
            root.copyWith(items: value as List<SearchCatalogDataSearchItems>),
      ),
      totalItemsPointer => ZorphyLens<SearchCatalogDataSearch, Object?>(
        path: totalItemsPointer,
        get: (root) => root.totalItems,
        set: (root, value) => root.copyWith(totalItems: value as int),
      ),
      facetValuesPointer => ZorphyLens<SearchCatalogDataSearch, Object?>(
        path: facetValuesPointer,
        get: (root) => root.facetValues,
        set: (root, value) => root.copyWith(
          facetValues: value as List<SearchCatalogDataSearchFacetValues>,
        ),
      ),
      collectionsPointer => ZorphyLens<SearchCatalogDataSearch, Object?>(
        path: collectionsPointer,
        get: (root) => root.collections,
        set: (root, value) => root.copyWith(
          collections: value as List<SearchCatalogDataSearchCollections>,
        ),
      ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchCopyWith {
  SearchCatalogDataSearch call({
    List<SearchCatalogDataSearchItems>? items,
    int? totalItems,
    List<SearchCatalogDataSearchFacetValues>? facetValues,
    List<SearchCatalogDataSearchCollections>? collections,
  });
}

final class _SearchCatalogDataSearchCopyWith
    implements SearchCatalogDataSearchCopyWith {
  const _SearchCatalogDataSearchCopyWith(this._value);

  final SearchCatalogDataSearch _value;

  @override
  SearchCatalogDataSearch call({
    Object? items,
    Object? totalItems,
    Object? facetValues,
    Object? collections,
  }) {
    _value;
    return SearchCatalogDataSearch.fromTrusted(
      items: items == null
          ? _value.items
          : items as List<SearchCatalogDataSearchItems>,
      totalItems: totalItems == null ? _value.totalItems : totalItems as int,
      facetValues: facetValues == null
          ? _value.facetValues
          : facetValues as List<SearchCatalogDataSearchFacetValues>,
      collections: collections == null
          ? _value.collections
          : collections as List<SearchCatalogDataSearchCollections>,
    );
  }
}

class SearchCatalogDataSearchMockData {
  SearchCatalogDataSearchMockData._();

  static SearchCatalogDataSearch single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SearchCatalogDataSearchMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SearchCatalogDataSearch.fromTrusted(
      items: [
        ?SearchCatalogDataSearchItemsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      totalItems: seed % 97 + 372,
      facetValues: [
        ?SearchCatalogDataSearchFacetValuesMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      collections: [
        ?SearchCatalogDataSearchCollectionsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static SearchCatalogDataSearch? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearch> list({int count = 10}) {
    return List<SearchCatalogDataSearch>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchCatalogDataSearchWireFixtures {
  SearchCatalogDataSearchWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('items'));
    maps.add(Map<String, Object?>.of(base)..['items'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('totalItems'));
    maps.add(Map<String, Object?>.of(base)..['totalItems'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('facetValues'));
    maps.add(Map<String, Object?>.of(base)..['facetValues'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('collections'));
    maps.add(Map<String, Object?>.of(base)..['collections'] = 'not-a-list');
    return maps;
  }
}

final class SearchCatalogDataSearchItems
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  SearchCatalogDataSearchItems.fromTrusted({
    required this.sku,
    required this.slug,
    required this.productId,
    required this.productName,
    this.productAsset,
    required this.productVariantId,
    required this.productVariantName,
    this.productVariantAsset,
    required this.price,
    required this.priceWithTax,
    required this.currencyCode,
    required this.description,
    required List<String> facetIds,
    required List<String> facetValueIds,
    required List<String> collectionIds,
    required this.score,
    required this.inStock,
  }) : facetIds = List<String>.unmodifiable(facetIds),
       facetValueIds = List<String>.unmodifiable(facetValueIds),
       collectionIds = List<String>.unmodifiable(collectionIds);

  final String sku;

  final String slug;

  final String productId;

  final String productName;

  final SearchCatalogDataSearchItemsProductAsset? productAsset;

  final String productVariantId;

  final String productVariantName;

  final SearchCatalogDataSearchItemsProductVariantAsset? productVariantAsset;

  final SearchResultPrice price;

  final SearchResultPrice priceWithTax;

  final CurrencyCode currencyCode;

  final String description;

  final List<String> facetIds;

  final List<String> facetValueIds;

  final List<String> collectionIds;

  final double score;

  final bool inStock;

  static const SearchCatalogDataSearchItemsLenses lenses =
      SearchCatalogDataSearchItemsLenses();

  static const ZorphyValueDescriptor<SearchCatalogDataSearchItems> descriptor =
      _SearchCatalogDataSearchItemsDescriptor._();

  static const String skuPointer = '/sku';

  static const String slugPointer = '/slug';

  static const String productIdPointer = '/productId';

  static const String productNamePointer = '/productName';

  static const String productAssetPointer = '/productAsset';

  static const String productVariantIdPointer = '/productVariantId';

  static const String productVariantNamePointer = '/productVariantName';

  static const String productVariantAssetPointer = '/productVariantAsset';

  static const String pricePointer = '/price';

  static const String priceWithTaxPointer = '/priceWithTax';

  static const String currencyCodePointer = '/currencyCode';

  static const String descriptionPointer = '/description';

  static const String facetIdsPointer = '/facetIds';

  static const String facetValueIdsPointer = '/facetValueIds';

  static const String collectionIdsPointer = '/collectionIds';

  static const String scorePointer = '/score';

  static const String inStockPointer = '/inStock';

  SearchCatalogDataSearchItemsCopyWith get copyWith =>
      _SearchCatalogDataSearchItemsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogDataSearchItems &&
        this.sku == other.sku &&
        this.slug == other.slug &&
        this.productId == other.productId &&
        this.productName == other.productName &&
        this.productAsset == other.productAsset &&
        this.productVariantId == other.productVariantId &&
        this.productVariantName == other.productVariantName &&
        this.productVariantAsset == other.productVariantAsset &&
        this.price == other.price &&
        this.priceWithTax == other.priceWithTax &&
        this.currencyCode == other.currencyCode &&
        this.description == other.description &&
        ZorphyCollections.equals(this.facetIds, other.facetIds) &&
        ZorphyCollections.equals(this.facetValueIds, other.facetValueIds) &&
        ZorphyCollections.equals(this.collectionIds, other.collectionIds) &&
        this.score == other.score &&
        this.inStock == other.inStock;
  }

  @override
  int get hashCode => Object.hashAll([
    sku,
    slug,
    productId,
    productName,
    productAsset,
    productVariantId,
    productVariantName,
    productVariantAsset,
    price,
    priceWithTax,
    currencyCode,
    description,
    ZorphyCollections.hash(facetIds),
    ZorphyCollections.hash(facetValueIds),
    ZorphyCollections.hash(collectionIds),
    score,
    inStock,
  ]);

  @override
  String toString() =>
      'SearchCatalogDataSearchItems(sku: ${sku}, slug: ${slug}, productId: ${productId}, productName: ${productName}, productAsset: ${productAsset}, productVariantId: ${productVariantId}, productVariantName: ${productVariantName}, productVariantAsset: ${productVariantAsset}, price: ${price}, priceWithTax: ${priceWithTax}, currencyCode: ${currencyCode}, description: ${description}, facetIds: ${facetIds}, facetValueIds: ${facetValueIds}, collectionIds: ${collectionIds}, score: ${score}, inStock: ${inStock})';

  static ZorphyBoundaryResult<SearchCatalogDataSearchItems> fromWire(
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
      return BoundaryErr<SearchCatalogDataSearchItems>(
        targetType: 'SearchCatalogDataSearchItems',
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
          'sku',
          'slug',
          'productId',
          'productName',
          'productAsset',
          'productVariantId',
          'productVariantName',
          'productVariantAsset',
          'price',
          'priceWithTax',
          'currencyCode',
          'description',
          'facetIds',
          'facetValueIds',
          'collectionIds',
          'score',
          'inStock',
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
    final Object? raw_sku = rawMap['sku'];
    final String? _sku = _boundaryAs<String>(raw_sku, skuPointer, violations);
    final Object? raw_slug = rawMap['slug'];
    final String? _slug = _boundaryAs<String>(
      raw_slug,
      slugPointer,
      violations,
    );
    final Object? raw_productId = rawMap['productId'];
    final String? _productId = _boundaryAs<String>(
      raw_productId,
      productIdPointer,
      violations,
    );
    final Object? raw_productName = rawMap['productName'];
    final String? _productName = _boundaryAs<String>(
      raw_productName,
      productNamePointer,
      violations,
    );
    final Object? raw_productAsset = rawMap['productAsset'];
    SearchCatalogDataSearchItemsProductAsset? _productAsset;
    if (raw_productAsset != null) {
      final map_productAsset = _boundaryObject(
        raw_productAsset,
        productAssetPointer,
        violations,
      );
      if (map_productAsset != null) {
        SearchCatalogDataSearchItemsProductAsset.fromWire(
          map_productAsset,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _productAsset = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, productAssetPointer),
          ),
        );
      }
    }
    final Object? raw_productVariantId = rawMap['productVariantId'];
    final String? _productVariantId = _boundaryAs<String>(
      raw_productVariantId,
      productVariantIdPointer,
      violations,
    );
    final Object? raw_productVariantName = rawMap['productVariantName'];
    final String? _productVariantName = _boundaryAs<String>(
      raw_productVariantName,
      productVariantNamePointer,
      violations,
    );
    final Object? raw_productVariantAsset = rawMap['productVariantAsset'];
    SearchCatalogDataSearchItemsProductVariantAsset? _productVariantAsset;
    if (raw_productVariantAsset != null) {
      final map_productVariantAsset = _boundaryObject(
        raw_productVariantAsset,
        productVariantAssetPointer,
        violations,
      );
      if (map_productVariantAsset != null) {
        SearchCatalogDataSearchItemsProductVariantAsset.fromWire(
          map_productVariantAsset,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _productVariantAsset = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, productVariantAssetPointer),
          ),
        );
      }
    }
    final Object? raw_price = rawMap['price'];
    SearchResultPrice? _price;
    final map_price = _boundaryObject(raw_price, pricePointer, violations);
    if (map_price != null) {
      SearchResultPriceGraphqlWire.fromWire(
        map_price,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _price = _boundaryAs<SearchResultPrice>(
            value,
            pricePointer,
            violations,
          );
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, pricePointer)),
      );
    }
    final Object? raw_priceWithTax = rawMap['priceWithTax'];
    SearchResultPrice? _priceWithTax;
    final map_priceWithTax = _boundaryObject(
      raw_priceWithTax,
      priceWithTaxPointer,
      violations,
    );
    if (map_priceWithTax != null) {
      SearchResultPriceGraphqlWire.fromWire(
        map_priceWithTax,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _priceWithTax = _boundaryAs<SearchResultPrice>(
            value,
            priceWithTaxPointer,
            violations,
          );
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, priceWithTaxPointer),
        ),
      );
    }
    final Object? raw_currencyCode = rawMap['currencyCode'];
    final CurrencyCode? _currencyCode = _boundaryEnumFromWire<CurrencyCode>(
      CurrencyCode.values,
      raw_currencyCode,
      (v) => CurrencyCode.fromWire(v),
      currencyCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_description = rawMap['description'];
    final String? _description = _boundaryAs<String>(
      raw_description,
      descriptionPointer,
      violations,
    );
    final Object? raw_facetIds = rawMap['facetIds'];
    List<String>? _facetIds;
    final list_facetIds = _boundaryList(
      raw_facetIds,
      facetIdsPointer,
      violations,
    );
    if (list_facetIds != null) {
      final decoded_facetIds = <String>[];
      for (var i = 0; i < list_facetIds.length; i++) {
        final path_facetIds = facetIdsPointer + '[$i]';
        final element_facetIds = _boundaryAs<String>(
          list_facetIds[i],
          path_facetIds,
          violations,
        );
        if (element_facetIds != null) {
          decoded_facetIds.add(element_facetIds);
        }
      }
      _facetIds = decoded_facetIds;
    }
    final Object? raw_facetValueIds = rawMap['facetValueIds'];
    List<String>? _facetValueIds;
    final list_facetValueIds = _boundaryList(
      raw_facetValueIds,
      facetValueIdsPointer,
      violations,
    );
    if (list_facetValueIds != null) {
      final decoded_facetValueIds = <String>[];
      for (var i = 0; i < list_facetValueIds.length; i++) {
        final path_facetValueIds = facetValueIdsPointer + '[$i]';
        final element_facetValueIds = _boundaryAs<String>(
          list_facetValueIds[i],
          path_facetValueIds,
          violations,
        );
        if (element_facetValueIds != null) {
          decoded_facetValueIds.add(element_facetValueIds);
        }
      }
      _facetValueIds = decoded_facetValueIds;
    }
    final Object? raw_collectionIds = rawMap['collectionIds'];
    List<String>? _collectionIds;
    final list_collectionIds = _boundaryList(
      raw_collectionIds,
      collectionIdsPointer,
      violations,
    );
    if (list_collectionIds != null) {
      final decoded_collectionIds = <String>[];
      for (var i = 0; i < list_collectionIds.length; i++) {
        final path_collectionIds = collectionIdsPointer + '[$i]';
        final element_collectionIds = _boundaryAs<String>(
          list_collectionIds[i],
          path_collectionIds,
          violations,
        );
        if (element_collectionIds != null) {
          decoded_collectionIds.add(element_collectionIds);
        }
      }
      _collectionIds = decoded_collectionIds;
    }
    final Object? raw_score = rawMap['score'];
    final double? _score = _boundaryDouble(raw_score, scorePointer, violations);
    final Object? raw_inStock = rawMap['inStock'];
    final bool? _inStock = _boundaryAs<bool>(
      raw_inStock,
      inStockPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchCatalogDataSearchItems>(
        targetType: 'SearchCatalogDataSearchItems',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogDataSearchItems>(
      SearchCatalogDataSearchItems.fromTrusted(
        sku: _sku!,
        slug: _slug!,
        productId: _productId!,
        productName: _productName!,
        productAsset: _productAsset,
        productVariantId: _productVariantId!,
        productVariantName: _productVariantName!,
        productVariantAsset: _productVariantAsset,
        price: _price!,
        priceWithTax: _priceWithTax!,
        currencyCode: _currencyCode!,
        description: _description!,
        facetIds: _facetIds!,
        facetValueIds: _facetValueIds!,
        collectionIds: _collectionIds!,
        score: _score!,
        inStock: _inStock!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchItems',
      );
    }
    final map = <String, Object?>{};
    map['sku'] = this.sku;
    map['slug'] = this.slug;
    map['productId'] = this.productId;
    map['productName'] = this.productName;
    final _productAsset = this.productAsset;
    if (_productAsset != null) {
      map['productAsset'] = _productAsset.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['productVariantId'] = this.productVariantId;
    map['productVariantName'] = this.productVariantName;
    final _productVariantAsset = this.productVariantAsset;
    if (_productVariantAsset != null) {
      map['productVariantAsset'] = _productVariantAsset.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['price'] = this.price.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['priceWithTax'] = this.priceWithTax.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['currencyCode'] = this.currencyCode.toWire();
    map['description'] = this.description;
    map['facetIds'] = this.facetIds;
    map['facetValueIds'] = this.facetValueIds;
    map['collectionIds'] = this.collectionIds;
    map['score'] = this.score;
    map['inStock'] = this.inStock;
    return map;
  }

  static ZorphyBoundaryResult<SearchCatalogDataSearchItems> fromJson(
    Map<String, dynamic> json,
  ) {
    return SearchCatalogDataSearchItems.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchItems].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchCatalogDataSearchItems, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/productAsset/')) {
        final nested = SearchCatalogDataSearchItemsProductAsset.resolvePath(
          remainder,
        );
        if (nested == null) return null;
        return ZorphyLens<SearchCatalogDataSearchItems, Object?>(
          path: productAssetPointer + nested.path,
          get: (root) {
            final productAsset = root.productAsset;
            return productAsset == null ? null : nested.get(productAsset);
          },
          set: (root, value) {
            final productAsset = root.productAsset;
            if (productAsset == null) return root;
            if (value == null) return root;
            return root.copyWith(productAsset: nested.set(productAsset, value));
          },
        );
      }
      if (pointer.startsWith('/productVariantAsset/')) {
        final nested =
            SearchCatalogDataSearchItemsProductVariantAsset.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<SearchCatalogDataSearchItems, Object?>(
          path: productVariantAssetPointer + nested.path,
          get: (root) {
            final productVariantAsset = root.productVariantAsset;
            return productVariantAsset == null
                ? null
                : nested.get(productVariantAsset);
          },
          set: (root, value) {
            final productVariantAsset = root.productVariantAsset;
            if (productVariantAsset == null) return root;
            if (value == null) return root;
            return root.copyWith(
              productVariantAsset: nested.set(productVariantAsset, value),
            );
          },
        );
      }
    }
    return switch (pointer) {
      skuPointer => ZorphyLens<SearchCatalogDataSearchItems, Object?>(
        path: skuPointer,
        get: (root) => root.sku,
        set: (root, value) => root.copyWith(sku: value as String),
      ),
      slugPointer => ZorphyLens<SearchCatalogDataSearchItems, Object?>(
        path: slugPointer,
        get: (root) => root.slug,
        set: (root, value) => root.copyWith(slug: value as String),
      ),
      productIdPointer => ZorphyLens<SearchCatalogDataSearchItems, Object?>(
        path: productIdPointer,
        get: (root) => root.productId,
        set: (root, value) => root.copyWith(productId: value as String),
      ),
      productNamePointer => ZorphyLens<SearchCatalogDataSearchItems, Object?>(
        path: productNamePointer,
        get: (root) => root.productName,
        set: (root, value) => root.copyWith(productName: value as String),
      ),
      productAssetPointer => ZorphyLens<SearchCatalogDataSearchItems, Object?>(
        path: productAssetPointer,
        get: (root) => root.productAsset,
        set: (root, value) => root.copyWith(
          productAsset: value as SearchCatalogDataSearchItemsProductAsset?,
        ),
      ),
      productVariantIdPointer =>
        ZorphyLens<SearchCatalogDataSearchItems, Object?>(
          path: productVariantIdPointer,
          get: (root) => root.productVariantId,
          set: (root, value) =>
              root.copyWith(productVariantId: value as String),
        ),
      productVariantNamePointer =>
        ZorphyLens<SearchCatalogDataSearchItems, Object?>(
          path: productVariantNamePointer,
          get: (root) => root.productVariantName,
          set: (root, value) =>
              root.copyWith(productVariantName: value as String),
        ),
      productVariantAssetPointer =>
        ZorphyLens<SearchCatalogDataSearchItems, Object?>(
          path: productVariantAssetPointer,
          get: (root) => root.productVariantAsset,
          set: (root, value) => root.copyWith(
            productVariantAsset:
                value as SearchCatalogDataSearchItemsProductVariantAsset?,
          ),
        ),
      pricePointer => ZorphyLens<SearchCatalogDataSearchItems, Object?>(
        path: pricePointer,
        get: (root) => root.price,
        set: (root, value) => root.copyWith(price: value as SearchResultPrice),
      ),
      priceWithTaxPointer => ZorphyLens<SearchCatalogDataSearchItems, Object?>(
        path: priceWithTaxPointer,
        get: (root) => root.priceWithTax,
        set: (root, value) =>
            root.copyWith(priceWithTax: value as SearchResultPrice),
      ),
      currencyCodePointer => ZorphyLens<SearchCatalogDataSearchItems, Object?>(
        path: currencyCodePointer,
        get: (root) => root.currencyCode,
        set: (root, value) =>
            root.copyWith(currencyCode: value as CurrencyCode),
      ),
      descriptionPointer => ZorphyLens<SearchCatalogDataSearchItems, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String),
      ),
      facetIdsPointer => ZorphyLens<SearchCatalogDataSearchItems, Object?>(
        path: facetIdsPointer,
        get: (root) => root.facetIds,
        set: (root, value) => root.copyWith(facetIds: value as List<String>),
      ),
      facetValueIdsPointer => ZorphyLens<SearchCatalogDataSearchItems, Object?>(
        path: facetValueIdsPointer,
        get: (root) => root.facetValueIds,
        set: (root, value) =>
            root.copyWith(facetValueIds: value as List<String>),
      ),
      collectionIdsPointer => ZorphyLens<SearchCatalogDataSearchItems, Object?>(
        path: collectionIdsPointer,
        get: (root) => root.collectionIds,
        set: (root, value) =>
            root.copyWith(collectionIds: value as List<String>),
      ),
      scorePointer => ZorphyLens<SearchCatalogDataSearchItems, Object?>(
        path: scorePointer,
        get: (root) => root.score,
        set: (root, value) => root.copyWith(score: value as double),
      ),
      inStockPointer => ZorphyLens<SearchCatalogDataSearchItems, Object?>(
        path: inStockPointer,
        get: (root) => root.inStock,
        set: (root, value) => root.copyWith(inStock: value as bool),
      ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchItemsCopyWith {
  SearchCatalogDataSearchItems call({
    String? sku,
    String? slug,
    String? productId,
    String? productName,
    Object? productAsset = _sentinel,
    String? productVariantId,
    String? productVariantName,
    Object? productVariantAsset = _sentinel,
    SearchResultPrice? price,
    SearchResultPrice? priceWithTax,
    CurrencyCode? currencyCode,
    String? description,
    List<String>? facetIds,
    List<String>? facetValueIds,
    List<String>? collectionIds,
    double? score,
    bool? inStock,
  });
}

final class _SearchCatalogDataSearchItemsCopyWith
    implements SearchCatalogDataSearchItemsCopyWith {
  const _SearchCatalogDataSearchItemsCopyWith(this._value);

  final SearchCatalogDataSearchItems _value;

  @override
  SearchCatalogDataSearchItems call({
    Object? sku,
    Object? slug,
    Object? productId,
    Object? productName,
    Object? productAsset = _sentinel,
    Object? productVariantId,
    Object? productVariantName,
    Object? productVariantAsset = _sentinel,
    Object? price,
    Object? priceWithTax,
    Object? currencyCode,
    Object? description,
    Object? facetIds,
    Object? facetValueIds,
    Object? collectionIds,
    Object? score,
    Object? inStock,
  }) {
    _value;
    return SearchCatalogDataSearchItems.fromTrusted(
      sku: sku == null ? _value.sku : sku as String,
      slug: slug == null ? _value.slug : slug as String,
      productId: productId == null ? _value.productId : productId as String,
      productName: productName == null
          ? _value.productName
          : productName as String,
      productAsset: _zorphyCopyWithIdentical(productAsset, _sentinel)
          ? _value.productAsset
          : productAsset as SearchCatalogDataSearchItemsProductAsset?,
      productVariantId: productVariantId == null
          ? _value.productVariantId
          : productVariantId as String,
      productVariantName: productVariantName == null
          ? _value.productVariantName
          : productVariantName as String,
      productVariantAsset:
          _zorphyCopyWithIdentical(productVariantAsset, _sentinel)
          ? _value.productVariantAsset
          : productVariantAsset
                as SearchCatalogDataSearchItemsProductVariantAsset?,
      price: price == null ? _value.price : price as SearchResultPrice,
      priceWithTax: priceWithTax == null
          ? _value.priceWithTax
          : priceWithTax as SearchResultPrice,
      currencyCode: currencyCode == null
          ? _value.currencyCode
          : currencyCode as CurrencyCode,
      description: description == null
          ? _value.description
          : description as String,
      facetIds: facetIds == null ? _value.facetIds : facetIds as List<String>,
      facetValueIds: facetValueIds == null
          ? _value.facetValueIds
          : facetValueIds as List<String>,
      collectionIds: collectionIds == null
          ? _value.collectionIds
          : collectionIds as List<String>,
      score: score == null ? _value.score : score as double,
      inStock: inStock == null ? _value.inStock : inStock as bool,
    );
  }
}

class SearchCatalogDataSearchItemsMockData {
  SearchCatalogDataSearchItemsMockData._();

  static SearchCatalogDataSearchItems single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SearchCatalogDataSearchItemsMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    throw UnsupportedError(
      'SearchCatalogDataSearchItemsMockData has no seedable value: price is SearchResultPrice, which this emitter cannot seed',
    );
  }

  static SearchCatalogDataSearchItems? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchItems> list({int count = 10}) {
    return List<SearchCatalogDataSearchItems>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchCatalogDataSearchItemsWireFixtures {
  SearchCatalogDataSearchItemsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchItemsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('sku'));
    maps.add(Map<String, Object?>.of(base)..['sku'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('slug'));
    maps.add(Map<String, Object?>.of(base)..['slug'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('productId'));
    maps.add(Map<String, Object?>.of(base)..['productId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('productName'));
    maps.add(Map<String, Object?>.of(base)..['productName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('productVariantId'));
    maps.add(Map<String, Object?>.of(base)..['productVariantId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('productVariantName'));
    maps.add(Map<String, Object?>.of(base)..['productVariantName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('price'));
    maps.add(Map<String, Object?>.of(base)..remove('priceWithTax'));
    maps.add(Map<String, Object?>.of(base)..remove('currencyCode'));
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('facetIds'));
    maps.add(Map<String, Object?>.of(base)..['facetIds'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('facetValueIds'));
    maps.add(Map<String, Object?>.of(base)..['facetValueIds'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('collectionIds'));
    maps.add(Map<String, Object?>.of(base)..['collectionIds'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('score'));
    maps.add(Map<String, Object?>.of(base)..['score'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('inStock'));
    maps.add(Map<String, Object?>.of(base)..['inStock'] = 'not-a-bool');
    return maps;
  }
}

final class SearchCatalogDataSearchItemsProductAsset
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchCatalogDataSearchItemsProductAsset.fromTrusted({
    required this.id,
    required this.preview,
    this.focalPoint,
  });

  final String id;

  final String preview;

  final SearchCatalogDataSearchItemsProductAssetFocalPoint? focalPoint;

  static const SearchCatalogDataSearchItemsProductAssetLenses lenses =
      SearchCatalogDataSearchItemsProductAssetLenses();

  static const ZorphyValueDescriptor<SearchCatalogDataSearchItemsProductAsset>
  descriptor = _SearchCatalogDataSearchItemsProductAssetDescriptor._();

  static const String idPointer = '/id';

  static const String previewPointer = '/preview';

  static const String focalPointPointer = '/focalPoint';

  SearchCatalogDataSearchItemsProductAssetCopyWith get copyWith =>
      _SearchCatalogDataSearchItemsProductAssetCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogDataSearchItemsProductAsset &&
        this.id == other.id &&
        this.preview == other.preview &&
        this.focalPoint == other.focalPoint;
  }

  @override
  int get hashCode => Object.hashAll([id, preview, focalPoint]);

  @override
  String toString() =>
      'SearchCatalogDataSearchItemsProductAsset(id: ${id}, preview: ${preview}, focalPoint: ${focalPoint})';

  static ZorphyBoundaryResult<SearchCatalogDataSearchItemsProductAsset>
  fromWire(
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
      return BoundaryErr<SearchCatalogDataSearchItemsProductAsset>(
        targetType: 'SearchCatalogDataSearchItemsProductAsset',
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
        if (!<String>{'id', 'preview', 'focalPoint'}.contains(key)) {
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_preview = rawMap['preview'];
    final String? _preview = _boundaryAs<String>(
      raw_preview,
      previewPointer,
      violations,
    );
    final Object? raw_focalPoint = rawMap['focalPoint'];
    SearchCatalogDataSearchItemsProductAssetFocalPoint? _focalPoint;
    if (raw_focalPoint != null) {
      final map_focalPoint = _boundaryObject(
        raw_focalPoint,
        focalPointPointer,
        violations,
      );
      if (map_focalPoint != null) {
        SearchCatalogDataSearchItemsProductAssetFocalPoint.fromWire(
          map_focalPoint,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _focalPoint = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, focalPointPointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchCatalogDataSearchItemsProductAsset>(
        targetType: 'SearchCatalogDataSearchItemsProductAsset',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogDataSearchItemsProductAsset>(
      SearchCatalogDataSearchItemsProductAsset.fromTrusted(
        id: _id!,
        preview: _preview!,
        focalPoint: _focalPoint,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchItemsProductAsset',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['preview'] = this.preview;
    final _focalPoint = this.focalPoint;
    if (_focalPoint != null) {
      map['focalPoint'] = _focalPoint.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    return map;
  }

  static ZorphyBoundaryResult<SearchCatalogDataSearchItemsProductAsset>
  fromJson(Map<String, dynamic> json) {
    return SearchCatalogDataSearchItemsProductAsset.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchItemsProductAsset].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchCatalogDataSearchItemsProductAsset, Object?>?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/focalPoint/')) {
        final nested =
            SearchCatalogDataSearchItemsProductAssetFocalPoint.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<SearchCatalogDataSearchItemsProductAsset, Object?>(
          path: focalPointPointer + nested.path,
          get: (root) {
            final focalPoint = root.focalPoint;
            return focalPoint == null ? null : nested.get(focalPoint);
          },
          set: (root, value) {
            final focalPoint = root.focalPoint;
            if (focalPoint == null) return root;
            if (value == null) return root;
            return root.copyWith(focalPoint: nested.set(focalPoint, value));
          },
        );
      }
    }
    return switch (pointer) {
      idPointer =>
        ZorphyLens<SearchCatalogDataSearchItemsProductAsset, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      previewPointer =>
        ZorphyLens<SearchCatalogDataSearchItemsProductAsset, Object?>(
          path: previewPointer,
          get: (root) => root.preview,
          set: (root, value) => root.copyWith(preview: value as String),
        ),
      focalPointPointer =>
        ZorphyLens<SearchCatalogDataSearchItemsProductAsset, Object?>(
          path: focalPointPointer,
          get: (root) => root.focalPoint,
          set: (root, value) => root.copyWith(
            focalPoint:
                value as SearchCatalogDataSearchItemsProductAssetFocalPoint?,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchItemsProductAssetCopyWith {
  SearchCatalogDataSearchItemsProductAsset call({
    String? id,
    String? preview,
    Object? focalPoint = _sentinel,
  });
}

final class _SearchCatalogDataSearchItemsProductAssetCopyWith
    implements SearchCatalogDataSearchItemsProductAssetCopyWith {
  const _SearchCatalogDataSearchItemsProductAssetCopyWith(this._value);

  final SearchCatalogDataSearchItemsProductAsset _value;

  @override
  SearchCatalogDataSearchItemsProductAsset call({
    Object? id,
    Object? preview,
    Object? focalPoint = _sentinel,
  }) {
    _value;
    return SearchCatalogDataSearchItemsProductAsset.fromTrusted(
      id: id == null ? _value.id : id as String,
      preview: preview == null ? _value.preview : preview as String,
      focalPoint: _zorphyCopyWithIdentical(focalPoint, _sentinel)
          ? _value.focalPoint
          : focalPoint as SearchCatalogDataSearchItemsProductAssetFocalPoint?,
    );
  }
}

class SearchCatalogDataSearchItemsProductAssetMockData {
  SearchCatalogDataSearchItemsProductAssetMockData._();

  static SearchCatalogDataSearchItemsProductAsset single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'SearchCatalogDataSearchItemsProductAssetMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SearchCatalogDataSearchItemsProductAsset.fromTrusted(
      id: 'id-${seed}',
      preview: 'preview-${seed}',
      focalPoint:
          SearchCatalogDataSearchItemsProductAssetFocalPointMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
    );
  }

  static SearchCatalogDataSearchItemsProductAsset? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchItemsProductAsset> list({int count = 10}) {
    return List<SearchCatalogDataSearchItemsProductAsset>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchCatalogDataSearchItemsProductAssetWireFixtures {
  SearchCatalogDataSearchItemsProductAssetWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchItemsProductAssetMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('preview'));
    maps.add(Map<String, Object?>.of(base)..['preview'] = 12345);
    return maps;
  }
}

final class SearchCatalogDataSearchItemsProductAssetFocalPoint
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchCatalogDataSearchItemsProductAssetFocalPoint.fromTrusted({
    required this.x,
    required this.y,
  });

  final double x;

  final double y;

  static const SearchCatalogDataSearchItemsProductAssetFocalPointLenses lenses =
      SearchCatalogDataSearchItemsProductAssetFocalPointLenses();

  static const ZorphyValueDescriptor<
    SearchCatalogDataSearchItemsProductAssetFocalPoint
  >
  descriptor =
      _SearchCatalogDataSearchItemsProductAssetFocalPointDescriptor._();

  static const String xPointer = '/x';

  static const String yPointer = '/y';

  SearchCatalogDataSearchItemsProductAssetFocalPointCopyWith get copyWith =>
      _SearchCatalogDataSearchItemsProductAssetFocalPointCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogDataSearchItemsProductAssetFocalPoint &&
        this.x == other.x &&
        this.y == other.y;
  }

  @override
  int get hashCode => Object.hashAll([x, y]);

  @override
  String toString() =>
      'SearchCatalogDataSearchItemsProductAssetFocalPoint(x: ${x}, y: ${y})';

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchItemsProductAssetFocalPoint
  >
  fromWire(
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
      return BoundaryErr<SearchCatalogDataSearchItemsProductAssetFocalPoint>(
        targetType: 'SearchCatalogDataSearchItemsProductAssetFocalPoint',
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
        if (!<String>{'x', 'y'}.contains(key)) {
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
    final Object? raw_x = rawMap['x'];
    final double? _x = _boundaryDouble(raw_x, xPointer, violations);
    final Object? raw_y = rawMap['y'];
    final double? _y = _boundaryDouble(raw_y, yPointer, violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchCatalogDataSearchItemsProductAssetFocalPoint>(
        targetType: 'SearchCatalogDataSearchItemsProductAssetFocalPoint',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogDataSearchItemsProductAssetFocalPoint>(
      SearchCatalogDataSearchItemsProductAssetFocalPoint.fromTrusted(
        x: _x!,
        y: _y!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchItemsProductAssetFocalPoint',
      );
    }
    final map = <String, Object?>{};
    map['x'] = this.x;
    map['y'] = this.y;
    return map;
  }

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchItemsProductAssetFocalPoint
  >
  fromJson(Map<String, dynamic> json) {
    return SearchCatalogDataSearchItemsProductAssetFocalPoint.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchItemsProductAssetFocalPoint].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    SearchCatalogDataSearchItemsProductAssetFocalPoint,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      xPointer =>
        ZorphyLens<SearchCatalogDataSearchItemsProductAssetFocalPoint, Object?>(
          path: xPointer,
          get: (root) => root.x,
          set: (root, value) => root.copyWith(x: value as double),
        ),
      yPointer =>
        ZorphyLens<SearchCatalogDataSearchItemsProductAssetFocalPoint, Object?>(
          path: yPointer,
          get: (root) => root.y,
          set: (root, value) => root.copyWith(y: value as double),
        ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchItemsProductAssetFocalPointCopyWith {
  SearchCatalogDataSearchItemsProductAssetFocalPoint call({
    double? x,
    double? y,
  });
}

final class _SearchCatalogDataSearchItemsProductAssetFocalPointCopyWith
    implements SearchCatalogDataSearchItemsProductAssetFocalPointCopyWith {
  const _SearchCatalogDataSearchItemsProductAssetFocalPointCopyWith(
    this._value,
  );

  final SearchCatalogDataSearchItemsProductAssetFocalPoint _value;

  @override
  SearchCatalogDataSearchItemsProductAssetFocalPoint call({
    Object? x,
    Object? y,
  }) {
    _value;
    return SearchCatalogDataSearchItemsProductAssetFocalPoint.fromTrusted(
      x: x == null ? _value.x : x as double,
      y: y == null ? _value.y : y as double,
    );
  }
}

class SearchCatalogDataSearchItemsProductAssetFocalPointMockData {
  SearchCatalogDataSearchItemsProductAssetFocalPointMockData._();

  static SearchCatalogDataSearchItemsProductAssetFocalPoint single({
    int seed = 0,
    int depth = 0,
  }) {
    return SearchCatalogDataSearchItemsProductAssetFocalPoint.fromTrusted(
      x: (seed % 97 + 120).toDouble() + 0.5,
      y: (seed % 97 + 121).toDouble() + 0.5,
    );
  }

  static SearchCatalogDataSearchItemsProductAssetFocalPoint? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchItemsProductAssetFocalPoint> list({
    int count = 10,
  }) {
    return List<SearchCatalogDataSearchItemsProductAssetFocalPoint>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchCatalogDataSearchItemsProductAssetFocalPointWireFixtures {
  SearchCatalogDataSearchItemsProductAssetFocalPointWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchItemsProductAssetFocalPointMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('x'));
    maps.add(Map<String, Object?>.of(base)..['x'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('y'));
    maps.add(Map<String, Object?>.of(base)..['y'] = 'not-a-number');
    return maps;
  }
}

final class SearchCatalogDataSearchItemsProductVariantAsset
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchCatalogDataSearchItemsProductVariantAsset.fromTrusted({
    required this.id,
    required this.preview,
    this.focalPoint,
  });

  final String id;

  final String preview;

  final SearchCatalogDataSearchItemsProductVariantAssetFocalPoint? focalPoint;

  static const SearchCatalogDataSearchItemsProductVariantAssetLenses lenses =
      SearchCatalogDataSearchItemsProductVariantAssetLenses();

  static const ZorphyValueDescriptor<
    SearchCatalogDataSearchItemsProductVariantAsset
  >
  descriptor = _SearchCatalogDataSearchItemsProductVariantAssetDescriptor._();

  static const String idPointer = '/id';

  static const String previewPointer = '/preview';

  static const String focalPointPointer = '/focalPoint';

  SearchCatalogDataSearchItemsProductVariantAssetCopyWith get copyWith =>
      _SearchCatalogDataSearchItemsProductVariantAssetCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogDataSearchItemsProductVariantAsset &&
        this.id == other.id &&
        this.preview == other.preview &&
        this.focalPoint == other.focalPoint;
  }

  @override
  int get hashCode => Object.hashAll([id, preview, focalPoint]);

  @override
  String toString() =>
      'SearchCatalogDataSearchItemsProductVariantAsset(id: ${id}, preview: ${preview}, focalPoint: ${focalPoint})';

  static ZorphyBoundaryResult<SearchCatalogDataSearchItemsProductVariantAsset>
  fromWire(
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
      return BoundaryErr<SearchCatalogDataSearchItemsProductVariantAsset>(
        targetType: 'SearchCatalogDataSearchItemsProductVariantAsset',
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
        if (!<String>{'id', 'preview', 'focalPoint'}.contains(key)) {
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_preview = rawMap['preview'];
    final String? _preview = _boundaryAs<String>(
      raw_preview,
      previewPointer,
      violations,
    );
    final Object? raw_focalPoint = rawMap['focalPoint'];
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint? _focalPoint;
    if (raw_focalPoint != null) {
      final map_focalPoint = _boundaryObject(
        raw_focalPoint,
        focalPointPointer,
        violations,
      );
      if (map_focalPoint != null) {
        SearchCatalogDataSearchItemsProductVariantAssetFocalPoint.fromWire(
          map_focalPoint,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _focalPoint = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, focalPointPointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchCatalogDataSearchItemsProductVariantAsset>(
        targetType: 'SearchCatalogDataSearchItemsProductVariantAsset',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogDataSearchItemsProductVariantAsset>(
      SearchCatalogDataSearchItemsProductVariantAsset.fromTrusted(
        id: _id!,
        preview: _preview!,
        focalPoint: _focalPoint,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchItemsProductVariantAsset',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['preview'] = this.preview;
    final _focalPoint = this.focalPoint;
    if (_focalPoint != null) {
      map['focalPoint'] = _focalPoint.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    return map;
  }

  static ZorphyBoundaryResult<SearchCatalogDataSearchItemsProductVariantAsset>
  fromJson(Map<String, dynamic> json) {
    return SearchCatalogDataSearchItemsProductVariantAsset.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchItemsProductVariantAsset].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchCatalogDataSearchItemsProductVariantAsset, Object?>?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/focalPoint/')) {
        final nested =
            SearchCatalogDataSearchItemsProductVariantAssetFocalPoint.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<
          SearchCatalogDataSearchItemsProductVariantAsset,
          Object?
        >(
          path: focalPointPointer + nested.path,
          get: (root) {
            final focalPoint = root.focalPoint;
            return focalPoint == null ? null : nested.get(focalPoint);
          },
          set: (root, value) {
            final focalPoint = root.focalPoint;
            if (focalPoint == null) return root;
            if (value == null) return root;
            return root.copyWith(focalPoint: nested.set(focalPoint, value));
          },
        );
      }
    }
    return switch (pointer) {
      idPointer =>
        ZorphyLens<SearchCatalogDataSearchItemsProductVariantAsset, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      previewPointer =>
        ZorphyLens<SearchCatalogDataSearchItemsProductVariantAsset, Object?>(
          path: previewPointer,
          get: (root) => root.preview,
          set: (root, value) => root.copyWith(preview: value as String),
        ),
      focalPointPointer =>
        ZorphyLens<SearchCatalogDataSearchItemsProductVariantAsset, Object?>(
          path: focalPointPointer,
          get: (root) => root.focalPoint,
          set: (root, value) => root.copyWith(
            focalPoint:
                value
                    as SearchCatalogDataSearchItemsProductVariantAssetFocalPoint?,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchItemsProductVariantAssetCopyWith {
  SearchCatalogDataSearchItemsProductVariantAsset call({
    String? id,
    String? preview,
    Object? focalPoint = _sentinel,
  });
}

final class _SearchCatalogDataSearchItemsProductVariantAssetCopyWith
    implements SearchCatalogDataSearchItemsProductVariantAssetCopyWith {
  const _SearchCatalogDataSearchItemsProductVariantAssetCopyWith(this._value);

  final SearchCatalogDataSearchItemsProductVariantAsset _value;

  @override
  SearchCatalogDataSearchItemsProductVariantAsset call({
    Object? id,
    Object? preview,
    Object? focalPoint = _sentinel,
  }) {
    _value;
    return SearchCatalogDataSearchItemsProductVariantAsset.fromTrusted(
      id: id == null ? _value.id : id as String,
      preview: preview == null ? _value.preview : preview as String,
      focalPoint: _zorphyCopyWithIdentical(focalPoint, _sentinel)
          ? _value.focalPoint
          : focalPoint
                as SearchCatalogDataSearchItemsProductVariantAssetFocalPoint?,
    );
  }
}

class SearchCatalogDataSearchItemsProductVariantAssetMockData {
  SearchCatalogDataSearchItemsProductVariantAssetMockData._();

  static SearchCatalogDataSearchItemsProductVariantAsset single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'SearchCatalogDataSearchItemsProductVariantAssetMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SearchCatalogDataSearchItemsProductVariantAsset.fromTrusted(
      id: 'id-${seed}',
      preview: 'preview-${seed}',
      focalPoint:
          SearchCatalogDataSearchItemsProductVariantAssetFocalPointMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
    );
  }

  static SearchCatalogDataSearchItemsProductVariantAsset? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchItemsProductVariantAsset> list({
    int count = 10,
  }) {
    return List<SearchCatalogDataSearchItemsProductVariantAsset>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchCatalogDataSearchItemsProductVariantAssetWireFixtures {
  SearchCatalogDataSearchItemsProductVariantAssetWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchItemsProductVariantAssetMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('preview'));
    maps.add(Map<String, Object?>.of(base)..['preview'] = 12345);
    return maps;
  }
}

final class SearchCatalogDataSearchItemsProductVariantAssetFocalPoint
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchCatalogDataSearchItemsProductVariantAssetFocalPoint.fromTrusted({
    required this.x,
    required this.y,
  });

  final double x;

  final double y;

  static const SearchCatalogDataSearchItemsProductVariantAssetFocalPointLenses
  lenses = SearchCatalogDataSearchItemsProductVariantAssetFocalPointLenses();

  static const ZorphyValueDescriptor<
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint
  >
  descriptor =
      _SearchCatalogDataSearchItemsProductVariantAssetFocalPointDescriptor._();

  static const String xPointer = '/x';

  static const String yPointer = '/y';

  SearchCatalogDataSearchItemsProductVariantAssetFocalPointCopyWith
  get copyWith =>
      _SearchCatalogDataSearchItemsProductVariantAssetFocalPointCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogDataSearchItemsProductVariantAssetFocalPoint &&
        this.x == other.x &&
        this.y == other.y;
  }

  @override
  int get hashCode => Object.hashAll([x, y]);

  @override
  String toString() =>
      'SearchCatalogDataSearchItemsProductVariantAssetFocalPoint(x: ${x}, y: ${y})';

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint
  >
  fromWire(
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
      return BoundaryErr<
        SearchCatalogDataSearchItemsProductVariantAssetFocalPoint
      >(
        targetType: 'SearchCatalogDataSearchItemsProductVariantAssetFocalPoint',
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
        if (!<String>{'x', 'y'}.contains(key)) {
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
    final Object? raw_x = rawMap['x'];
    final double? _x = _boundaryDouble(raw_x, xPointer, violations);
    final Object? raw_y = rawMap['y'];
    final double? _y = _boundaryDouble(raw_y, yPointer, violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<
        SearchCatalogDataSearchItemsProductVariantAssetFocalPoint
      >(
        targetType: 'SearchCatalogDataSearchItemsProductVariantAssetFocalPoint',
        violations: violations,
      );
    }
    return BoundaryOk<
      SearchCatalogDataSearchItemsProductVariantAssetFocalPoint
    >(
      SearchCatalogDataSearchItemsProductVariantAssetFocalPoint.fromTrusted(
        x: _x!,
        y: _y!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchItemsProductVariantAssetFocalPoint',
      );
    }
    final map = <String, Object?>{};
    map['x'] = this.x;
    map['y'] = this.y;
    return map;
  }

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint
  >
  fromJson(Map<String, dynamic> json) {
    return SearchCatalogDataSearchItemsProductVariantAssetFocalPoint.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchItemsProductVariantAssetFocalPoint].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      xPointer =>
        ZorphyLens<
          SearchCatalogDataSearchItemsProductVariantAssetFocalPoint,
          Object?
        >(
          path: xPointer,
          get: (root) => root.x,
          set: (root, value) => root.copyWith(x: value as double),
        ),
      yPointer =>
        ZorphyLens<
          SearchCatalogDataSearchItemsProductVariantAssetFocalPoint,
          Object?
        >(
          path: yPointer,
          get: (root) => root.y,
          set: (root, value) => root.copyWith(y: value as double),
        ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchItemsProductVariantAssetFocalPointCopyWith {
  SearchCatalogDataSearchItemsProductVariantAssetFocalPoint call({
    double? x,
    double? y,
  });
}

final class _SearchCatalogDataSearchItemsProductVariantAssetFocalPointCopyWith
    implements
        SearchCatalogDataSearchItemsProductVariantAssetFocalPointCopyWith {
  const _SearchCatalogDataSearchItemsProductVariantAssetFocalPointCopyWith(
    this._value,
  );

  final SearchCatalogDataSearchItemsProductVariantAssetFocalPoint _value;

  @override
  SearchCatalogDataSearchItemsProductVariantAssetFocalPoint call({
    Object? x,
    Object? y,
  }) {
    _value;
    return SearchCatalogDataSearchItemsProductVariantAssetFocalPoint.fromTrusted(
      x: x == null ? _value.x : x as double,
      y: y == null ? _value.y : y as double,
    );
  }
}

class SearchCatalogDataSearchItemsProductVariantAssetFocalPointMockData {
  SearchCatalogDataSearchItemsProductVariantAssetFocalPointMockData._();

  static SearchCatalogDataSearchItemsProductVariantAssetFocalPoint single({
    int seed = 0,
    int depth = 0,
  }) {
    return SearchCatalogDataSearchItemsProductVariantAssetFocalPoint.fromTrusted(
      x: (seed % 97 + 120).toDouble() + 0.5,
      y: (seed % 97 + 121).toDouble() + 0.5,
    );
  }

  static SearchCatalogDataSearchItemsProductVariantAssetFocalPoint?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchItemsProductVariantAssetFocalPoint> list({
    int count = 10,
  }) {
    return List<
      SearchCatalogDataSearchItemsProductVariantAssetFocalPoint
    >.generate(count, (index) => single(seed: index));
  }
}

class SearchCatalogDataSearchItemsProductVariantAssetFocalPointWireFixtures {
  SearchCatalogDataSearchItemsProductVariantAssetFocalPointWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchItemsProductVariantAssetFocalPointMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('x'));
    maps.add(Map<String, Object?>.of(base)..['x'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('y'));
    maps.add(Map<String, Object?>.of(base)..['y'] = 'not-a-number');
    return maps;
  }
}

final class SearchCatalogDataSearchFacetValues
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchCatalogDataSearchFacetValues.fromTrusted({
    required this.facetValue,
    required this.count,
  });

  final SearchCatalogDataSearchFacetValuesFacetValue facetValue;

  final int count;

  static const SearchCatalogDataSearchFacetValuesLenses lenses =
      SearchCatalogDataSearchFacetValuesLenses();

  static const ZorphyValueDescriptor<SearchCatalogDataSearchFacetValues>
  descriptor = _SearchCatalogDataSearchFacetValuesDescriptor._();

  static const String facetValuePointer = '/facetValue';

  static const String countPointer = '/count';

  SearchCatalogDataSearchFacetValuesCopyWith get copyWith =>
      _SearchCatalogDataSearchFacetValuesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogDataSearchFacetValues &&
        this.facetValue == other.facetValue &&
        this.count == other.count;
  }

  @override
  int get hashCode => Object.hashAll([facetValue, count]);

  @override
  String toString() =>
      'SearchCatalogDataSearchFacetValues(facetValue: ${facetValue}, count: ${count})';

  static ZorphyBoundaryResult<SearchCatalogDataSearchFacetValues> fromWire(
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
      return BoundaryErr<SearchCatalogDataSearchFacetValues>(
        targetType: 'SearchCatalogDataSearchFacetValues',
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
        if (!<String>{'facetValue', 'count'}.contains(key)) {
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
    final Object? raw_facetValue = rawMap['facetValue'];
    SearchCatalogDataSearchFacetValuesFacetValue? _facetValue;
    final map_facetValue = _boundaryObject(
      raw_facetValue,
      facetValuePointer,
      violations,
    );
    if (map_facetValue != null) {
      SearchCatalogDataSearchFacetValuesFacetValue.fromWire(
        map_facetValue,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _facetValue = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, facetValuePointer),
        ),
      );
    }
    final Object? raw_count = rawMap['count'];
    final int? _count = _boundaryAs<int>(raw_count, countPointer, violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchCatalogDataSearchFacetValues>(
        targetType: 'SearchCatalogDataSearchFacetValues',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogDataSearchFacetValues>(
      SearchCatalogDataSearchFacetValues.fromTrusted(
        facetValue: _facetValue!,
        count: _count!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchFacetValues',
      );
    }
    final map = <String, Object?>{};
    map['facetValue'] = this.facetValue.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['count'] = this.count;
    return map;
  }

  static ZorphyBoundaryResult<SearchCatalogDataSearchFacetValues> fromJson(
    Map<String, dynamic> json,
  ) {
    return SearchCatalogDataSearchFacetValues.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchFacetValues].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchCatalogDataSearchFacetValues, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/facetValue/')) {
        final nested = SearchCatalogDataSearchFacetValuesFacetValue.resolvePath(
          remainder,
        );
        if (nested == null) return null;
        return ZorphyLens<
              SearchCatalogDataSearchFacetValues,
              SearchCatalogDataSearchFacetValuesFacetValue
            >(
              path: facetValuePointer,
              get: (root) => root.facetValue,
              set: (root, value) => root.copyWith(facetValue: value),
            )
            .then(nested);
      }
    }
    return switch (pointer) {
      facetValuePointer =>
        ZorphyLens<SearchCatalogDataSearchFacetValues, Object?>(
          path: facetValuePointer,
          get: (root) => root.facetValue,
          set: (root, value) => root.copyWith(
            facetValue: value as SearchCatalogDataSearchFacetValuesFacetValue,
          ),
        ),
      countPointer => ZorphyLens<SearchCatalogDataSearchFacetValues, Object?>(
        path: countPointer,
        get: (root) => root.count,
        set: (root, value) => root.copyWith(count: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchFacetValuesCopyWith {
  SearchCatalogDataSearchFacetValues call({
    SearchCatalogDataSearchFacetValuesFacetValue? facetValue,
    int? count,
  });
}

final class _SearchCatalogDataSearchFacetValuesCopyWith
    implements SearchCatalogDataSearchFacetValuesCopyWith {
  const _SearchCatalogDataSearchFacetValuesCopyWith(this._value);

  final SearchCatalogDataSearchFacetValues _value;

  @override
  SearchCatalogDataSearchFacetValues call({Object? facetValue, Object? count}) {
    _value;
    return SearchCatalogDataSearchFacetValues.fromTrusted(
      facetValue: facetValue == null
          ? _value.facetValue
          : facetValue as SearchCatalogDataSearchFacetValuesFacetValue,
      count: count == null ? _value.count : count as int,
    );
  }
}

class SearchCatalogDataSearchFacetValuesMockData {
  SearchCatalogDataSearchFacetValuesMockData._();

  static SearchCatalogDataSearchFacetValues single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'SearchCatalogDataSearchFacetValuesMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SearchCatalogDataSearchFacetValues.fromTrusted(
      facetValue: SearchCatalogDataSearchFacetValuesFacetValueMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      count: seed % 97 + 343,
    );
  }

  static SearchCatalogDataSearchFacetValues? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchFacetValues> list({int count = 10}) {
    return List<SearchCatalogDataSearchFacetValues>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchCatalogDataSearchFacetValuesWireFixtures {
  SearchCatalogDataSearchFacetValuesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchFacetValuesMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('facetValue'));
    maps.add(Map<String, Object?>.of(base)..remove('count'));
    maps.add(Map<String, Object?>.of(base)..['count'] = 'not-an-int');
    return maps;
  }
}

final class SearchCatalogDataSearchFacetValuesFacetValue
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  SearchCatalogDataSearchFacetValuesFacetValue.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.languageCode,
    required this.facet,
    required this.facetId,
    required this.name,
    required this.code,
    required List<SearchCatalogDataSearchFacetValuesFacetValueTranslations>
    translations,
  }) : translations =
           List<
             SearchCatalogDataSearchFacetValuesFacetValueTranslations
           >.unmodifiable(translations);

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final LanguageCode languageCode;

  final SearchCatalogDataSearchFacetValuesFacetValueFacet facet;

  final String facetId;

  final String name;

  final String code;

  final List<SearchCatalogDataSearchFacetValuesFacetValueTranslations>
  translations;

  static const SearchCatalogDataSearchFacetValuesFacetValueLenses lenses =
      SearchCatalogDataSearchFacetValuesFacetValueLenses();

  static const ZorphyValueDescriptor<
    SearchCatalogDataSearchFacetValuesFacetValue
  >
  descriptor = _SearchCatalogDataSearchFacetValuesFacetValueDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String languageCodePointer = '/languageCode';

  static const String facetPointer = '/facet';

  static const String facetIdPointer = '/facetId';

  static const String namePointer = '/name';

  static const String codePointer = '/code';

  static const String translationsPointer = '/translations';

  SearchCatalogDataSearchFacetValuesFacetValueCopyWith get copyWith =>
      _SearchCatalogDataSearchFacetValuesFacetValueCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogDataSearchFacetValuesFacetValue &&
        this.id == other.id &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.languageCode == other.languageCode &&
        this.facet == other.facet &&
        this.facetId == other.facetId &&
        this.name == other.name &&
        this.code == other.code &&
        ZorphyCollections.equals(this.translations, other.translations);
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    languageCode,
    facet,
    facetId,
    name,
    code,
    ZorphyCollections.hash(translations),
  ]);

  @override
  String toString() =>
      'SearchCatalogDataSearchFacetValuesFacetValue(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, languageCode: ${languageCode}, facet: ${facet}, facetId: ${facetId}, name: ${name}, code: ${code}, translations: ${translations})';

  static ZorphyBoundaryResult<SearchCatalogDataSearchFacetValuesFacetValue>
  fromWire(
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
      return BoundaryErr<SearchCatalogDataSearchFacetValuesFacetValue>(
        targetType: 'SearchCatalogDataSearchFacetValuesFacetValue',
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
          'id',
          'createdAt',
          'updatedAt',
          'languageCode',
          'facet',
          'facetId',
          'name',
          'code',
          'translations',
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_facet = rawMap['facet'];
    SearchCatalogDataSearchFacetValuesFacetValueFacet? _facet;
    final map_facet = _boundaryObject(raw_facet, facetPointer, violations);
    if (map_facet != null) {
      SearchCatalogDataSearchFacetValuesFacetValueFacet.fromWire(
        map_facet,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _facet = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, facetPointer)),
      );
    }
    final Object? raw_facetId = rawMap['facetId'];
    final String? _facetId = _boundaryAs<String>(
      raw_facetId,
      facetIdPointer,
      violations,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    final Object? raw_translations = rawMap['translations'];
    List<SearchCatalogDataSearchFacetValuesFacetValueTranslations>?
    _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations =
          <SearchCatalogDataSearchFacetValuesFacetValueTranslations>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          SearchCatalogDataSearchFacetValuesFacetValueTranslations.fromWire(
            element_translations,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_translations.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_translations),
            ),
          );
        }
      }
      _translations = decoded_translations;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchCatalogDataSearchFacetValuesFacetValue>(
        targetType: 'SearchCatalogDataSearchFacetValuesFacetValue',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogDataSearchFacetValuesFacetValue>(
      SearchCatalogDataSearchFacetValuesFacetValue.fromTrusted(
        id: _id!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        languageCode: _languageCode!,
        facet: _facet!,
        facetId: _facetId!,
        name: _name!,
        code: _code!,
        translations: _translations!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchFacetValuesFacetValue',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['languageCode'] = this.languageCode.toWire();
    map['facet'] = this.facet.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['facetId'] = this.facetId;
    map['name'] = this.name;
    map['code'] = this.code;
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<SearchCatalogDataSearchFacetValuesFacetValue>
  fromJson(Map<String, dynamic> json) {
    return SearchCatalogDataSearchFacetValuesFacetValue.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchFacetValuesFacetValue].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, Object?>?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/facet/')) {
        final nested =
            SearchCatalogDataSearchFacetValuesFacetValueFacet.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<
              SearchCatalogDataSearchFacetValuesFacetValue,
              SearchCatalogDataSearchFacetValuesFacetValueFacet
            >(
              path: facetPointer,
              get: (root) => root.facet,
              set: (root, value) => root.copyWith(facet: value),
            )
            .then(nested);
      }
    }
    return switch (pointer) {
      idPointer =>
        ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      languageCodePointer =>
        ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, Object?>(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      facetPointer =>
        ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, Object?>(
          path: facetPointer,
          get: (root) => root.facet,
          set: (root, value) => root.copyWith(
            facet: value as SearchCatalogDataSearchFacetValuesFacetValueFacet,
          ),
        ),
      facetIdPointer =>
        ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, Object?>(
          path: facetIdPointer,
          get: (root) => root.facetId,
          set: (root, value) => root.copyWith(facetId: value as String),
        ),
      namePointer =>
        ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      codePointer =>
        ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, Object?>(
          path: codePointer,
          get: (root) => root.code,
          set: (root, value) => root.copyWith(code: value as String),
        ),
      translationsPointer =>
        ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, Object?>(
          path: translationsPointer,
          get: (root) => root.translations,
          set: (root, value) => root.copyWith(
            translations:
                value
                    as List<
                      SearchCatalogDataSearchFacetValuesFacetValueTranslations
                    >,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchFacetValuesFacetValueCopyWith {
  SearchCatalogDataSearchFacetValuesFacetValue call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    LanguageCode? languageCode,
    SearchCatalogDataSearchFacetValuesFacetValueFacet? facet,
    String? facetId,
    String? name,
    String? code,
    List<SearchCatalogDataSearchFacetValuesFacetValueTranslations>?
    translations,
  });
}

final class _SearchCatalogDataSearchFacetValuesFacetValueCopyWith
    implements SearchCatalogDataSearchFacetValuesFacetValueCopyWith {
  const _SearchCatalogDataSearchFacetValuesFacetValueCopyWith(this._value);

  final SearchCatalogDataSearchFacetValuesFacetValue _value;

  @override
  SearchCatalogDataSearchFacetValuesFacetValue call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? languageCode,
    Object? facet,
    Object? facetId,
    Object? name,
    Object? code,
    Object? translations,
  }) {
    _value;
    return SearchCatalogDataSearchFacetValuesFacetValue.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      facet: facet == null
          ? _value.facet
          : facet as SearchCatalogDataSearchFacetValuesFacetValueFacet,
      facetId: facetId == null ? _value.facetId : facetId as String,
      name: name == null ? _value.name : name as String,
      code: code == null ? _value.code : code as String,
      translations: translations == null
          ? _value.translations
          : translations
                as List<
                  SearchCatalogDataSearchFacetValuesFacetValueTranslations
                >,
    );
  }
}

class SearchCatalogDataSearchFacetValuesFacetValueMockData {
  SearchCatalogDataSearchFacetValuesFacetValueMockData._();

  static SearchCatalogDataSearchFacetValuesFacetValue single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'SearchCatalogDataSearchFacetValuesFacetValueMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SearchCatalogDataSearchFacetValuesFacetValue.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      facet: SearchCatalogDataSearchFacetValuesFacetValueFacetMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      facetId: 'facetid-${seed}',
      name: 'name-${seed}',
      code: 'code-${seed}',
      translations: [
        ?SearchCatalogDataSearchFacetValuesFacetValueTranslationsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static SearchCatalogDataSearchFacetValuesFacetValue? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchFacetValuesFacetValue> list({
    int count = 10,
  }) {
    return List<SearchCatalogDataSearchFacetValuesFacetValue>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchCatalogDataSearchFacetValuesFacetValueWireFixtures {
  SearchCatalogDataSearchFacetValuesFacetValueWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchFacetValuesFacetValueMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('facet'));
    maps.add(Map<String, Object?>.of(base)..remove('facetId'));
    maps.add(Map<String, Object?>.of(base)..['facetId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('translations'));
    maps.add(Map<String, Object?>.of(base)..['translations'] = 'not-a-list');
    return maps;
  }
}

final class SearchCatalogDataSearchFacetValuesFacetValueFacet
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchCatalogDataSearchFacetValuesFacetValueFacet.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.languageCode,
    required this.code,
    required this.name,
  });

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final LanguageCode languageCode;

  final String code;

  final String name;

  static const SearchCatalogDataSearchFacetValuesFacetValueFacetLenses lenses =
      SearchCatalogDataSearchFacetValuesFacetValueFacetLenses();

  static const ZorphyValueDescriptor<
    SearchCatalogDataSearchFacetValuesFacetValueFacet
  >
  descriptor = _SearchCatalogDataSearchFacetValuesFacetValueFacetDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String languageCodePointer = '/languageCode';

  static const String codePointer = '/code';

  static const String namePointer = '/name';

  SearchCatalogDataSearchFacetValuesFacetValueFacetCopyWith get copyWith =>
      _SearchCatalogDataSearchFacetValuesFacetValueFacetCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogDataSearchFacetValuesFacetValueFacet &&
        this.id == other.id &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.languageCode == other.languageCode &&
        this.code == other.code &&
        this.name == other.name;
  }

  @override
  int get hashCode =>
      Object.hashAll([id, createdAt, updatedAt, languageCode, code, name]);

  @override
  String toString() =>
      'SearchCatalogDataSearchFacetValuesFacetValueFacet(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, languageCode: ${languageCode}, code: ${code}, name: ${name})';

  static ZorphyBoundaryResult<SearchCatalogDataSearchFacetValuesFacetValueFacet>
  fromWire(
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
      return BoundaryErr<SearchCatalogDataSearchFacetValuesFacetValueFacet>(
        targetType: 'SearchCatalogDataSearchFacetValuesFacetValueFacet',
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
          'id',
          'createdAt',
          'updatedAt',
          'languageCode',
          'code',
          'name',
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchCatalogDataSearchFacetValuesFacetValueFacet>(
        targetType: 'SearchCatalogDataSearchFacetValuesFacetValueFacet',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogDataSearchFacetValuesFacetValueFacet>(
      SearchCatalogDataSearchFacetValuesFacetValueFacet.fromTrusted(
        id: _id!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        languageCode: _languageCode!,
        code: _code!,
        name: _name!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchFacetValuesFacetValueFacet',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['languageCode'] = this.languageCode.toWire();
    map['code'] = this.code;
    map['name'] = this.name;
    return map;
  }

  static ZorphyBoundaryResult<SearchCatalogDataSearchFacetValuesFacetValueFacet>
  fromJson(Map<String, dynamic> json) {
    return SearchCatalogDataSearchFacetValuesFacetValueFacet.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchFacetValuesFacetValueFacet].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValueFacet, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValueFacet, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValueFacet, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValueFacet, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      languageCodePointer =>
        ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValueFacet, Object?>(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      codePointer =>
        ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValueFacet, Object?>(
          path: codePointer,
          get: (root) => root.code,
          set: (root, value) => root.copyWith(code: value as String),
        ),
      namePointer =>
        ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValueFacet, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchFacetValuesFacetValueFacetCopyWith {
  SearchCatalogDataSearchFacetValuesFacetValueFacet call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    LanguageCode? languageCode,
    String? code,
    String? name,
  });
}

final class _SearchCatalogDataSearchFacetValuesFacetValueFacetCopyWith
    implements SearchCatalogDataSearchFacetValuesFacetValueFacetCopyWith {
  const _SearchCatalogDataSearchFacetValuesFacetValueFacetCopyWith(this._value);

  final SearchCatalogDataSearchFacetValuesFacetValueFacet _value;

  @override
  SearchCatalogDataSearchFacetValuesFacetValueFacet call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? languageCode,
    Object? code,
    Object? name,
  }) {
    _value;
    return SearchCatalogDataSearchFacetValuesFacetValueFacet.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      code: code == null ? _value.code : code as String,
      name: name == null ? _value.name : name as String,
    );
  }
}

class SearchCatalogDataSearchFacetValuesFacetValueFacetMockData {
  SearchCatalogDataSearchFacetValuesFacetValueFacetMockData._();

  static SearchCatalogDataSearchFacetValuesFacetValueFacet single({
    int seed = 0,
    int depth = 0,
  }) {
    return SearchCatalogDataSearchFacetValuesFacetValueFacet.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      code: 'code-${seed}',
      name: 'name-${seed}',
    );
  }

  static SearchCatalogDataSearchFacetValuesFacetValueFacet? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchFacetValuesFacetValueFacet> list({
    int count = 10,
  }) {
    return List<SearchCatalogDataSearchFacetValuesFacetValueFacet>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchCatalogDataSearchFacetValuesFacetValueFacetWireFixtures {
  SearchCatalogDataSearchFacetValuesFacetValueFacetWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchFacetValuesFacetValueFacetMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    return maps;
  }
}

final class SearchCatalogDataSearchFacetValuesFacetValueTranslations
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchCatalogDataSearchFacetValuesFacetValueTranslations.fromTrusted({
    required this.id,
    required this.languageCode,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  final LanguageCode languageCode;

  final String name;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const SearchCatalogDataSearchFacetValuesFacetValueTranslationsLenses
  lenses = SearchCatalogDataSearchFacetValuesFacetValueTranslationsLenses();

  static const ZorphyValueDescriptor<
    SearchCatalogDataSearchFacetValuesFacetValueTranslations
  >
  descriptor =
      _SearchCatalogDataSearchFacetValuesFacetValueTranslationsDescriptor._();

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  SearchCatalogDataSearchFacetValuesFacetValueTranslationsCopyWith
  get copyWith =>
      _SearchCatalogDataSearchFacetValuesFacetValueTranslationsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogDataSearchFacetValuesFacetValueTranslations &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode =>
      Object.hashAll([id, languageCode, name, createdAt, updatedAt]);

  @override
  String toString() =>
      'SearchCatalogDataSearchFacetValuesFacetValueTranslations(id: ${id}, languageCode: ${languageCode}, name: ${name}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchFacetValuesFacetValueTranslations
  >
  fromWire(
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
      return BoundaryErr<
        SearchCatalogDataSearchFacetValuesFacetValueTranslations
      >(
        targetType: 'SearchCatalogDataSearchFacetValuesFacetValueTranslations',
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
          'id',
          'languageCode',
          'name',
          'createdAt',
          'updatedAt',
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<
        SearchCatalogDataSearchFacetValuesFacetValueTranslations
      >(
        targetType: 'SearchCatalogDataSearchFacetValuesFacetValueTranslations',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogDataSearchFacetValuesFacetValueTranslations>(
      SearchCatalogDataSearchFacetValuesFacetValueTranslations.fromTrusted(
        id: _id!,
        languageCode: _languageCode!,
        name: _name!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchFacetValuesFacetValueTranslations',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['languageCode'] = this.languageCode.toWire();
    map['name'] = this.name;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchFacetValuesFacetValueTranslations
  >
  fromJson(Map<String, dynamic> json) {
    return SearchCatalogDataSearchFacetValuesFacetValueTranslations.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchFacetValuesFacetValueTranslations].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    SearchCatalogDataSearchFacetValuesFacetValueTranslations,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          SearchCatalogDataSearchFacetValuesFacetValueTranslations,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      languageCodePointer =>
        ZorphyLens<
          SearchCatalogDataSearchFacetValuesFacetValueTranslations,
          Object?
        >(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      namePointer =>
        ZorphyLens<
          SearchCatalogDataSearchFacetValuesFacetValueTranslations,
          Object?
        >(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<
          SearchCatalogDataSearchFacetValuesFacetValueTranslations,
          Object?
        >(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<
          SearchCatalogDataSearchFacetValuesFacetValueTranslations,
          Object?
        >(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchFacetValuesFacetValueTranslationsCopyWith {
  SearchCatalogDataSearchFacetValuesFacetValueTranslations call({
    String? id,
    LanguageCode? languageCode,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _SearchCatalogDataSearchFacetValuesFacetValueTranslationsCopyWith
    implements
        SearchCatalogDataSearchFacetValuesFacetValueTranslationsCopyWith {
  const _SearchCatalogDataSearchFacetValuesFacetValueTranslationsCopyWith(
    this._value,
  );

  final SearchCatalogDataSearchFacetValuesFacetValueTranslations _value;

  @override
  SearchCatalogDataSearchFacetValuesFacetValueTranslations call({
    Object? id,
    Object? languageCode,
    Object? name,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return SearchCatalogDataSearchFacetValuesFacetValueTranslations.fromTrusted(
      id: id == null ? _value.id : id as String,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      name: name == null ? _value.name : name as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

class SearchCatalogDataSearchFacetValuesFacetValueTranslationsMockData {
  SearchCatalogDataSearchFacetValuesFacetValueTranslationsMockData._();

  static SearchCatalogDataSearchFacetValuesFacetValueTranslations single({
    int seed = 0,
    int depth = 0,
  }) {
    return SearchCatalogDataSearchFacetValuesFacetValueTranslations.fromTrusted(
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static SearchCatalogDataSearchFacetValuesFacetValueTranslations? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchFacetValuesFacetValueTranslations> list({
    int count = 10,
  }) {
    return List<
      SearchCatalogDataSearchFacetValuesFacetValueTranslations
    >.generate(count, (index) => single(seed: index));
  }
}

class SearchCatalogDataSearchFacetValuesFacetValueTranslationsWireFixtures {
  SearchCatalogDataSearchFacetValuesFacetValueTranslationsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchFacetValuesFacetValueTranslationsMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    return maps;
  }
}

final class SearchCatalogDataSearchCollections
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchCatalogDataSearchCollections.fromTrusted({
    required this.collection,
    required this.count,
  });

  final SearchCatalogDataSearchCollectionsCollection collection;

  final int count;

  static const SearchCatalogDataSearchCollectionsLenses lenses =
      SearchCatalogDataSearchCollectionsLenses();

  static const ZorphyValueDescriptor<SearchCatalogDataSearchCollections>
  descriptor = _SearchCatalogDataSearchCollectionsDescriptor._();

  static const String collectionPointer = '/collection';

  static const String countPointer = '/count';

  SearchCatalogDataSearchCollectionsCopyWith get copyWith =>
      _SearchCatalogDataSearchCollectionsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogDataSearchCollections &&
        this.collection == other.collection &&
        this.count == other.count;
  }

  @override
  int get hashCode => Object.hashAll([collection, count]);

  @override
  String toString() =>
      'SearchCatalogDataSearchCollections(collection: ${collection}, count: ${count})';

  static ZorphyBoundaryResult<SearchCatalogDataSearchCollections> fromWire(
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
      return BoundaryErr<SearchCatalogDataSearchCollections>(
        targetType: 'SearchCatalogDataSearchCollections',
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
        if (!<String>{'collection', 'count'}.contains(key)) {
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
    final Object? raw_collection = rawMap['collection'];
    SearchCatalogDataSearchCollectionsCollection? _collection;
    final map_collection = _boundaryObject(
      raw_collection,
      collectionPointer,
      violations,
    );
    if (map_collection != null) {
      SearchCatalogDataSearchCollectionsCollection.fromWire(
        map_collection,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _collection = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, collectionPointer),
        ),
      );
    }
    final Object? raw_count = rawMap['count'];
    final int? _count = _boundaryAs<int>(raw_count, countPointer, violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchCatalogDataSearchCollections>(
        targetType: 'SearchCatalogDataSearchCollections',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogDataSearchCollections>(
      SearchCatalogDataSearchCollections.fromTrusted(
        collection: _collection!,
        count: _count!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchCollections',
      );
    }
    final map = <String, Object?>{};
    map['collection'] = this.collection.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['count'] = this.count;
    return map;
  }

  static ZorphyBoundaryResult<SearchCatalogDataSearchCollections> fromJson(
    Map<String, dynamic> json,
  ) {
    return SearchCatalogDataSearchCollections.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchCollections].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchCatalogDataSearchCollections, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/collection/')) {
        final nested = SearchCatalogDataSearchCollectionsCollection.resolvePath(
          remainder,
        );
        if (nested == null) return null;
        return ZorphyLens<
              SearchCatalogDataSearchCollections,
              SearchCatalogDataSearchCollectionsCollection
            >(
              path: collectionPointer,
              get: (root) => root.collection,
              set: (root, value) => root.copyWith(collection: value),
            )
            .then(nested);
      }
    }
    return switch (pointer) {
      collectionPointer =>
        ZorphyLens<SearchCatalogDataSearchCollections, Object?>(
          path: collectionPointer,
          get: (root) => root.collection,
          set: (root, value) => root.copyWith(
            collection: value as SearchCatalogDataSearchCollectionsCollection,
          ),
        ),
      countPointer => ZorphyLens<SearchCatalogDataSearchCollections, Object?>(
        path: countPointer,
        get: (root) => root.count,
        set: (root, value) => root.copyWith(count: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchCollectionsCopyWith {
  SearchCatalogDataSearchCollections call({
    SearchCatalogDataSearchCollectionsCollection? collection,
    int? count,
  });
}

final class _SearchCatalogDataSearchCollectionsCopyWith
    implements SearchCatalogDataSearchCollectionsCopyWith {
  const _SearchCatalogDataSearchCollectionsCopyWith(this._value);

  final SearchCatalogDataSearchCollections _value;

  @override
  SearchCatalogDataSearchCollections call({Object? collection, Object? count}) {
    _value;
    return SearchCatalogDataSearchCollections.fromTrusted(
      collection: collection == null
          ? _value.collection
          : collection as SearchCatalogDataSearchCollectionsCollection,
      count: count == null ? _value.count : count as int,
    );
  }
}

class SearchCatalogDataSearchCollectionsMockData {
  SearchCatalogDataSearchCollectionsMockData._();

  static SearchCatalogDataSearchCollections single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'SearchCatalogDataSearchCollectionsMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SearchCatalogDataSearchCollections.fromTrusted(
      collection: SearchCatalogDataSearchCollectionsCollectionMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      count: seed % 97 + 343,
    );
  }

  static SearchCatalogDataSearchCollections? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchCollections> list({int count = 10}) {
    return List<SearchCatalogDataSearchCollections>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchCatalogDataSearchCollectionsWireFixtures {
  SearchCatalogDataSearchCollectionsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchCollectionsMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('collection'));
    maps.add(Map<String, Object?>.of(base)..remove('count'));
    maps.add(Map<String, Object?>.of(base)..['count'] = 'not-an-int');
    return maps;
  }
}

final class SearchCatalogDataSearchCollectionsCollection
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  SearchCatalogDataSearchCollectionsCollection.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.languageCode,
    required this.name,
    required this.slug,
    required List<SearchCatalogDataSearchCollectionsCollectionBreadcrumbs>
    breadcrumbs,
    required this.position,
    required this.description,
    this.featuredAsset,
    required List<SearchCatalogDataSearchCollectionsCollectionAssets> assets,
    required this.parentId,
    required List<SearchCatalogDataSearchCollectionsCollectionFilters> filters,
    required List<SearchCatalogDataSearchCollectionsCollectionTranslations>
    translations,
  }) : breadcrumbs =
           List<
             SearchCatalogDataSearchCollectionsCollectionBreadcrumbs
           >.unmodifiable(breadcrumbs),
       assets =
           List<
             SearchCatalogDataSearchCollectionsCollectionAssets
           >.unmodifiable(assets),
       filters =
           List<
             SearchCatalogDataSearchCollectionsCollectionFilters
           >.unmodifiable(filters),
       translations =
           List<
             SearchCatalogDataSearchCollectionsCollectionTranslations
           >.unmodifiable(translations);

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final LanguageCode? languageCode;

  final String name;

  final String slug;

  final List<SearchCatalogDataSearchCollectionsCollectionBreadcrumbs>
  breadcrumbs;

  final int position;

  final String description;

  final SearchCatalogDataSearchCollectionsCollectionFeaturedAsset?
  featuredAsset;

  final List<SearchCatalogDataSearchCollectionsCollectionAssets> assets;

  final String parentId;

  final List<SearchCatalogDataSearchCollectionsCollectionFilters> filters;

  final List<SearchCatalogDataSearchCollectionsCollectionTranslations>
  translations;

  static const SearchCatalogDataSearchCollectionsCollectionLenses lenses =
      SearchCatalogDataSearchCollectionsCollectionLenses();

  static const ZorphyValueDescriptor<
    SearchCatalogDataSearchCollectionsCollection
  >
  descriptor = _SearchCatalogDataSearchCollectionsCollectionDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String slugPointer = '/slug';

  static const String breadcrumbsPointer = '/breadcrumbs';

  static const String positionPointer = '/position';

  static const String descriptionPointer = '/description';

  static const String featuredAssetPointer = '/featuredAsset';

  static const String assetsPointer = '/assets';

  static const String parentIdPointer = '/parentId';

  static const String filtersPointer = '/filters';

  static const String translationsPointer = '/translations';

  SearchCatalogDataSearchCollectionsCollectionCopyWith get copyWith =>
      _SearchCatalogDataSearchCollectionsCollectionCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogDataSearchCollectionsCollection &&
        this.id == other.id &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        this.slug == other.slug &&
        ZorphyCollections.equals(this.breadcrumbs, other.breadcrumbs) &&
        this.position == other.position &&
        this.description == other.description &&
        this.featuredAsset == other.featuredAsset &&
        ZorphyCollections.equals(this.assets, other.assets) &&
        this.parentId == other.parentId &&
        ZorphyCollections.equals(this.filters, other.filters) &&
        ZorphyCollections.equals(this.translations, other.translations);
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    languageCode,
    name,
    slug,
    ZorphyCollections.hash(breadcrumbs),
    position,
    description,
    featuredAsset,
    ZorphyCollections.hash(assets),
    parentId,
    ZorphyCollections.hash(filters),
    ZorphyCollections.hash(translations),
  ]);

  @override
  String toString() =>
      'SearchCatalogDataSearchCollectionsCollection(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, languageCode: ${languageCode}, name: ${name}, slug: ${slug}, breadcrumbs: ${breadcrumbs}, position: ${position}, description: ${description}, featuredAsset: ${featuredAsset}, assets: ${assets}, parentId: ${parentId}, filters: ${filters}, translations: ${translations})';

  static ZorphyBoundaryResult<SearchCatalogDataSearchCollectionsCollection>
  fromWire(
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
      return BoundaryErr<SearchCatalogDataSearchCollectionsCollection>(
        targetType: 'SearchCatalogDataSearchCollectionsCollection',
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
          'id',
          'createdAt',
          'updatedAt',
          'languageCode',
          'name',
          'slug',
          'breadcrumbs',
          'position',
          'description',
          'featuredAsset',
          'assets',
          'parentId',
          'filters',
          'translations',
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_languageCode = rawMap['languageCode'];
    LanguageCode? _languageCode;
    if (raw_languageCode != null) {
      _languageCode = _boundaryEnumFromWire<LanguageCode>(
        LanguageCode.values,
        raw_languageCode,
        (v) => LanguageCode.fromWire(v),
        languageCodePointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_slug = rawMap['slug'];
    final String? _slug = _boundaryAs<String>(
      raw_slug,
      slugPointer,
      violations,
    );
    final Object? raw_breadcrumbs = rawMap['breadcrumbs'];
    List<SearchCatalogDataSearchCollectionsCollectionBreadcrumbs>? _breadcrumbs;
    final list_breadcrumbs = _boundaryList(
      raw_breadcrumbs,
      breadcrumbsPointer,
      violations,
    );
    if (list_breadcrumbs != null) {
      final decoded_breadcrumbs =
          <SearchCatalogDataSearchCollectionsCollectionBreadcrumbs>[];
      for (var i = 0; i < list_breadcrumbs.length; i++) {
        final path_breadcrumbs = breadcrumbsPointer + '[$i]';
        final element_breadcrumbs = _boundaryObject(
          list_breadcrumbs[i],
          path_breadcrumbs,
          violations,
        );
        if (element_breadcrumbs != null) {
          SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.fromWire(
            element_breadcrumbs,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_breadcrumbs.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_breadcrumbs),
            ),
          );
        }
      }
      _breadcrumbs = decoded_breadcrumbs;
    }
    final Object? raw_position = rawMap['position'];
    final int? _position = _boundaryAs<int>(
      raw_position,
      positionPointer,
      violations,
    );
    final Object? raw_description = rawMap['description'];
    final String? _description = _boundaryAs<String>(
      raw_description,
      descriptionPointer,
      violations,
    );
    final Object? raw_featuredAsset = rawMap['featuredAsset'];
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset? _featuredAsset;
    if (raw_featuredAsset != null) {
      final map_featuredAsset = _boundaryObject(
        raw_featuredAsset,
        featuredAssetPointer,
        violations,
      );
      if (map_featuredAsset != null) {
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.fromWire(
          map_featuredAsset,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _featuredAsset = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, featuredAssetPointer),
          ),
        );
      }
    }
    final Object? raw_assets = rawMap['assets'];
    List<SearchCatalogDataSearchCollectionsCollectionAssets>? _assets;
    final list_assets = _boundaryList(raw_assets, assetsPointer, violations);
    if (list_assets != null) {
      final decoded_assets =
          <SearchCatalogDataSearchCollectionsCollectionAssets>[];
      for (var i = 0; i < list_assets.length; i++) {
        final path_assets = assetsPointer + '[$i]';
        final element_assets = _boundaryObject(
          list_assets[i],
          path_assets,
          violations,
        );
        if (element_assets != null) {
          SearchCatalogDataSearchCollectionsCollectionAssets.fromWire(
            element_assets,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_assets.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_assets),
            ),
          );
        }
      }
      _assets = decoded_assets;
    }
    final Object? raw_parentId = rawMap['parentId'];
    final String? _parentId = _boundaryAs<String>(
      raw_parentId,
      parentIdPointer,
      violations,
    );
    final Object? raw_filters = rawMap['filters'];
    List<SearchCatalogDataSearchCollectionsCollectionFilters>? _filters;
    final list_filters = _boundaryList(raw_filters, filtersPointer, violations);
    if (list_filters != null) {
      final decoded_filters =
          <SearchCatalogDataSearchCollectionsCollectionFilters>[];
      for (var i = 0; i < list_filters.length; i++) {
        final path_filters = filtersPointer + '[$i]';
        final element_filters = _boundaryObject(
          list_filters[i],
          path_filters,
          violations,
        );
        if (element_filters != null) {
          SearchCatalogDataSearchCollectionsCollectionFilters.fromWire(
            element_filters,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_filters.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_filters),
            ),
          );
        }
      }
      _filters = decoded_filters;
    }
    final Object? raw_translations = rawMap['translations'];
    List<SearchCatalogDataSearchCollectionsCollectionTranslations>?
    _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations =
          <SearchCatalogDataSearchCollectionsCollectionTranslations>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          SearchCatalogDataSearchCollectionsCollectionTranslations.fromWire(
            element_translations,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_translations.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_translations),
            ),
          );
        }
      }
      _translations = decoded_translations;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchCatalogDataSearchCollectionsCollection>(
        targetType: 'SearchCatalogDataSearchCollectionsCollection',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogDataSearchCollectionsCollection>(
      SearchCatalogDataSearchCollectionsCollection.fromTrusted(
        id: _id!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        languageCode: _languageCode,
        name: _name!,
        slug: _slug!,
        breadcrumbs: _breadcrumbs!,
        position: _position!,
        description: _description!,
        featuredAsset: _featuredAsset,
        assets: _assets!,
        parentId: _parentId!,
        filters: _filters!,
        translations: _translations!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchCollectionsCollection',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    final _languageCode = this.languageCode;
    if (_languageCode != null) {
      map['languageCode'] = _languageCode.toWire();
    }
    map['name'] = this.name;
    map['slug'] = this.slug;
    map['breadcrumbs'] = this.breadcrumbs
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['position'] = this.position;
    map['description'] = this.description;
    final _featuredAsset = this.featuredAsset;
    if (_featuredAsset != null) {
      map['featuredAsset'] = _featuredAsset.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['assets'] = this.assets
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['parentId'] = this.parentId;
    map['filters'] = this.filters
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<SearchCatalogDataSearchCollectionsCollection>
  fromJson(Map<String, dynamic> json) {
    return SearchCatalogDataSearchCollectionsCollection.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchCollectionsCollection].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchCatalogDataSearchCollectionsCollection, Object?>?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/featuredAsset/')) {
        final nested =
            SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<
          SearchCatalogDataSearchCollectionsCollection,
          Object?
        >(
          path: featuredAssetPointer + nested.path,
          get: (root) {
            final featuredAsset = root.featuredAsset;
            return featuredAsset == null ? null : nested.get(featuredAsset);
          },
          set: (root, value) {
            final featuredAsset = root.featuredAsset;
            if (featuredAsset == null) return root;
            if (value == null) return root;
            return root.copyWith(
              featuredAsset: nested.set(featuredAsset, value),
            );
          },
        );
      }
    }
    return switch (pointer) {
      idPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollection, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollection, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollection, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      languageCodePointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollection, Object?>(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode?),
        ),
      namePointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollection, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      slugPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollection, Object?>(
          path: slugPointer,
          get: (root) => root.slug,
          set: (root, value) => root.copyWith(slug: value as String),
        ),
      breadcrumbsPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollection, Object?>(
          path: breadcrumbsPointer,
          get: (root) => root.breadcrumbs,
          set: (root, value) => root.copyWith(
            breadcrumbs:
                value
                    as List<
                      SearchCatalogDataSearchCollectionsCollectionBreadcrumbs
                    >,
          ),
        ),
      positionPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollection, Object?>(
          path: positionPointer,
          get: (root) => root.position,
          set: (root, value) => root.copyWith(position: value as int),
        ),
      descriptionPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollection, Object?>(
          path: descriptionPointer,
          get: (root) => root.description,
          set: (root, value) => root.copyWith(description: value as String),
        ),
      featuredAssetPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollection, Object?>(
          path: featuredAssetPointer,
          get: (root) => root.featuredAsset,
          set: (root, value) => root.copyWith(
            featuredAsset:
                value
                    as SearchCatalogDataSearchCollectionsCollectionFeaturedAsset?,
          ),
        ),
      assetsPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollection, Object?>(
          path: assetsPointer,
          get: (root) => root.assets,
          set: (root, value) => root.copyWith(
            assets:
                value
                    as List<SearchCatalogDataSearchCollectionsCollectionAssets>,
          ),
        ),
      parentIdPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollection, Object?>(
          path: parentIdPointer,
          get: (root) => root.parentId,
          set: (root, value) => root.copyWith(parentId: value as String),
        ),
      filtersPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollection, Object?>(
          path: filtersPointer,
          get: (root) => root.filters,
          set: (root, value) => root.copyWith(
            filters:
                value
                    as List<
                      SearchCatalogDataSearchCollectionsCollectionFilters
                    >,
          ),
        ),
      translationsPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollection, Object?>(
          path: translationsPointer,
          get: (root) => root.translations,
          set: (root, value) => root.copyWith(
            translations:
                value
                    as List<
                      SearchCatalogDataSearchCollectionsCollectionTranslations
                    >,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchCollectionsCollectionCopyWith {
  SearchCatalogDataSearchCollectionsCollection call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? languageCode = _sentinel,
    String? name,
    String? slug,
    List<SearchCatalogDataSearchCollectionsCollectionBreadcrumbs>? breadcrumbs,
    int? position,
    String? description,
    Object? featuredAsset = _sentinel,
    List<SearchCatalogDataSearchCollectionsCollectionAssets>? assets,
    String? parentId,
    List<SearchCatalogDataSearchCollectionsCollectionFilters>? filters,
    List<SearchCatalogDataSearchCollectionsCollectionTranslations>?
    translations,
  });
}

final class _SearchCatalogDataSearchCollectionsCollectionCopyWith
    implements SearchCatalogDataSearchCollectionsCollectionCopyWith {
  const _SearchCatalogDataSearchCollectionsCollectionCopyWith(this._value);

  final SearchCatalogDataSearchCollectionsCollection _value;

  @override
  SearchCatalogDataSearchCollectionsCollection call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? languageCode = _sentinel,
    Object? name,
    Object? slug,
    Object? breadcrumbs,
    Object? position,
    Object? description,
    Object? featuredAsset = _sentinel,
    Object? assets,
    Object? parentId,
    Object? filters,
    Object? translations,
  }) {
    _value;
    return SearchCatalogDataSearchCollectionsCollection.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      languageCode: _zorphyCopyWithIdentical(languageCode, _sentinel)
          ? _value.languageCode
          : languageCode as LanguageCode?,
      name: name == null ? _value.name : name as String,
      slug: slug == null ? _value.slug : slug as String,
      breadcrumbs: breadcrumbs == null
          ? _value.breadcrumbs
          : breadcrumbs
                as List<
                  SearchCatalogDataSearchCollectionsCollectionBreadcrumbs
                >,
      position: position == null ? _value.position : position as int,
      description: description == null
          ? _value.description
          : description as String,
      featuredAsset: _zorphyCopyWithIdentical(featuredAsset, _sentinel)
          ? _value.featuredAsset
          : featuredAsset
                as SearchCatalogDataSearchCollectionsCollectionFeaturedAsset?,
      assets: assets == null
          ? _value.assets
          : assets as List<SearchCatalogDataSearchCollectionsCollectionAssets>,
      parentId: parentId == null ? _value.parentId : parentId as String,
      filters: filters == null
          ? _value.filters
          : filters
                as List<SearchCatalogDataSearchCollectionsCollectionFilters>,
      translations: translations == null
          ? _value.translations
          : translations
                as List<
                  SearchCatalogDataSearchCollectionsCollectionTranslations
                >,
    );
  }
}

class SearchCatalogDataSearchCollectionsCollectionMockData {
  SearchCatalogDataSearchCollectionsCollectionMockData._();

  static SearchCatalogDataSearchCollectionsCollection single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'SearchCatalogDataSearchCollectionsCollectionMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SearchCatalogDataSearchCollectionsCollection.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      slug: 'slug-${seed}',
      breadcrumbs: [
        ?SearchCatalogDataSearchCollectionsCollectionBreadcrumbsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      position: seed % 97 + 305,
      description: 'description-${seed}',
      featuredAsset:
          SearchCatalogDataSearchCollectionsCollectionFeaturedAssetMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      assets: [
        ?SearchCatalogDataSearchCollectionsCollectionAssetsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      parentId: 'parentid-${seed}',
      filters: [
        ?SearchCatalogDataSearchCollectionsCollectionFiltersMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      translations: [
        ?SearchCatalogDataSearchCollectionsCollectionTranslationsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static SearchCatalogDataSearchCollectionsCollection? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchCollectionsCollection> list({
    int count = 10,
  }) {
    return List<SearchCatalogDataSearchCollectionsCollection>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchCatalogDataSearchCollectionsCollectionWireFixtures {
  SearchCatalogDataSearchCollectionsCollectionWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchCollectionsCollectionMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('slug'));
    maps.add(Map<String, Object?>.of(base)..['slug'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('breadcrumbs'));
    maps.add(Map<String, Object?>.of(base)..['breadcrumbs'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('position'));
    maps.add(Map<String, Object?>.of(base)..['position'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('assets'));
    maps.add(Map<String, Object?>.of(base)..['assets'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('parentId'));
    maps.add(Map<String, Object?>.of(base)..['parentId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('filters'));
    maps.add(Map<String, Object?>.of(base)..['filters'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('translations'));
    maps.add(Map<String, Object?>.of(base)..['translations'] = 'not-a-list');
    return maps;
  }
}

final class SearchCatalogDataSearchCollectionsCollectionBreadcrumbs
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.fromTrusted({
    required this.id,
    required this.name,
    required this.slug,
  });

  final String id;

  final String name;

  final String slug;

  static const SearchCatalogDataSearchCollectionsCollectionBreadcrumbsLenses
  lenses = SearchCatalogDataSearchCollectionsCollectionBreadcrumbsLenses();

  static const ZorphyValueDescriptor<
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs
  >
  descriptor =
      _SearchCatalogDataSearchCollectionsCollectionBreadcrumbsDescriptor._();

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String slugPointer = '/slug';

  SearchCatalogDataSearchCollectionsCollectionBreadcrumbsCopyWith
  get copyWith =>
      _SearchCatalogDataSearchCollectionsCollectionBreadcrumbsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogDataSearchCollectionsCollectionBreadcrumbs &&
        this.id == other.id &&
        this.name == other.name &&
        this.slug == other.slug;
  }

  @override
  int get hashCode => Object.hashAll([id, name, slug]);

  @override
  String toString() =>
      'SearchCatalogDataSearchCollectionsCollectionBreadcrumbs(id: ${id}, name: ${name}, slug: ${slug})';

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs
  >
  fromWire(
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
      return BoundaryErr<
        SearchCatalogDataSearchCollectionsCollectionBreadcrumbs
      >(
        targetType: 'SearchCatalogDataSearchCollectionsCollectionBreadcrumbs',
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
        if (!<String>{'id', 'name', 'slug'}.contains(key)) {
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_slug = rawMap['slug'];
    final String? _slug = _boundaryAs<String>(
      raw_slug,
      slugPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<
        SearchCatalogDataSearchCollectionsCollectionBreadcrumbs
      >(
        targetType: 'SearchCatalogDataSearchCollectionsCollectionBreadcrumbs',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogDataSearchCollectionsCollectionBreadcrumbs>(
      SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.fromTrusted(
        id: _id!,
        name: _name!,
        slug: _slug!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchCollectionsCollectionBreadcrumbs',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['name'] = this.name;
    map['slug'] = this.slug;
    return map;
  }

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs
  >
  fromJson(Map<String, dynamic> json) {
    return SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchCollectionsCollectionBreadcrumbs].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      namePointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
          Object?
        >(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      slugPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
          Object?
        >(
          path: slugPointer,
          get: (root) => root.slug,
          set: (root, value) => root.copyWith(slug: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchCollectionsCollectionBreadcrumbsCopyWith {
  SearchCatalogDataSearchCollectionsCollectionBreadcrumbs call({
    String? id,
    String? name,
    String? slug,
  });
}

final class _SearchCatalogDataSearchCollectionsCollectionBreadcrumbsCopyWith
    implements SearchCatalogDataSearchCollectionsCollectionBreadcrumbsCopyWith {
  const _SearchCatalogDataSearchCollectionsCollectionBreadcrumbsCopyWith(
    this._value,
  );

  final SearchCatalogDataSearchCollectionsCollectionBreadcrumbs _value;

  @override
  SearchCatalogDataSearchCollectionsCollectionBreadcrumbs call({
    Object? id,
    Object? name,
    Object? slug,
  }) {
    _value;
    return SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.fromTrusted(
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
      slug: slug == null ? _value.slug : slug as String,
    );
  }
}

class SearchCatalogDataSearchCollectionsCollectionBreadcrumbsMockData {
  SearchCatalogDataSearchCollectionsCollectionBreadcrumbsMockData._();

  static SearchCatalogDataSearchCollectionsCollectionBreadcrumbs single({
    int seed = 0,
    int depth = 0,
  }) {
    return SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.fromTrusted(
      id: 'id-${seed}',
      name: 'name-${seed}',
      slug: 'slug-${seed}',
    );
  }

  static SearchCatalogDataSearchCollectionsCollectionBreadcrumbs? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchCollectionsCollectionBreadcrumbs> list({
    int count = 10,
  }) {
    return List<
      SearchCatalogDataSearchCollectionsCollectionBreadcrumbs
    >.generate(count, (index) => single(seed: index));
  }
}

class SearchCatalogDataSearchCollectionsCollectionBreadcrumbsWireFixtures {
  SearchCatalogDataSearchCollectionsCollectionBreadcrumbsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchCollectionsCollectionBreadcrumbsMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('slug'));
    maps.add(Map<String, Object?>.of(base)..['slug'] = 12345);
    return maps;
  }
}

final class SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.fromTrusted({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.name,
    required this.type,
    required this.fileSize,
    required this.mimeType,
    required this.width,
    required this.height,
    required this.source,
    required this.preview,
    this.focalPoint,
    required List<SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags>
    tags,
  }) : tags =
           List<
             SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
           >.unmodifiable(tags);

  final DateTime createdAt;

  final DateTime updatedAt;

  final String id;

  final String name;

  final AssetType type;

  final int fileSize;

  final String mimeType;

  final int width;

  final int height;

  final String source;

  final String preview;

  final SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint?
  focalPoint;

  final List<SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags>
  tags;

  static const SearchCatalogDataSearchCollectionsCollectionFeaturedAssetLenses
  lenses = SearchCatalogDataSearchCollectionsCollectionFeaturedAssetLenses();

  static const ZorphyValueDescriptor<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
  >
  descriptor =
      _SearchCatalogDataSearchCollectionsCollectionFeaturedAssetDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String typePointer = '/type';

  static const String fileSizePointer = '/fileSize';

  static const String mimeTypePointer = '/mimeType';

  static const String widthPointer = '/width';

  static const String heightPointer = '/height';

  static const String sourcePointer = '/source';

  static const String previewPointer = '/preview';

  static const String focalPointPointer = '/focalPoint';

  static const String tagsPointer = '/tags';

  SearchCatalogDataSearchCollectionsCollectionFeaturedAssetCopyWith
  get copyWith =>
      _SearchCatalogDataSearchCollectionsCollectionFeaturedAssetCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogDataSearchCollectionsCollectionFeaturedAsset &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.id == other.id &&
        this.name == other.name &&
        this.type == other.type &&
        this.fileSize == other.fileSize &&
        this.mimeType == other.mimeType &&
        this.width == other.width &&
        this.height == other.height &&
        this.source == other.source &&
        this.preview == other.preview &&
        this.focalPoint == other.focalPoint &&
        ZorphyCollections.equals(this.tags, other.tags);
  }

  @override
  int get hashCode => Object.hashAll([
    createdAt,
    updatedAt,
    id,
    name,
    type,
    fileSize,
    mimeType,
    width,
    height,
    source,
    preview,
    focalPoint,
    ZorphyCollections.hash(tags),
  ]);

  @override
  String toString() =>
      'SearchCatalogDataSearchCollectionsCollectionFeaturedAsset(createdAt: ${createdAt}, updatedAt: ${updatedAt}, id: ${id}, name: ${name}, type: ${type}, fileSize: ${fileSize}, mimeType: ${mimeType}, width: ${width}, height: ${height}, source: ${source}, preview: ${preview}, focalPoint: ${focalPoint}, tags: ${tags})';

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
  >
  fromWire(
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
      return BoundaryErr<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
      >(
        targetType: 'SearchCatalogDataSearchCollectionsCollectionFeaturedAsset',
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
          'createdAt',
          'updatedAt',
          'id',
          'name',
          'type',
          'fileSize',
          'mimeType',
          'width',
          'height',
          'source',
          'preview',
          'focalPoint',
          'tags',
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
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_type = rawMap['type'];
    final AssetType? _type = _boundaryEnumFromWire<AssetType>(
      AssetType.values,
      raw_type,
      (v) => AssetType.fromWire(v),
      typePointer,
      violations,
      mode: mode,
    );
    final Object? raw_fileSize = rawMap['fileSize'];
    final int? _fileSize = _boundaryAs<int>(
      raw_fileSize,
      fileSizePointer,
      violations,
    );
    final Object? raw_mimeType = rawMap['mimeType'];
    final String? _mimeType = _boundaryAs<String>(
      raw_mimeType,
      mimeTypePointer,
      violations,
    );
    final Object? raw_width = rawMap['width'];
    final int? _width = _boundaryAs<int>(raw_width, widthPointer, violations);
    final Object? raw_height = rawMap['height'];
    final int? _height = _boundaryAs<int>(
      raw_height,
      heightPointer,
      violations,
    );
    final Object? raw_source = rawMap['source'];
    final String? _source = _boundaryAs<String>(
      raw_source,
      sourcePointer,
      violations,
    );
    final Object? raw_preview = rawMap['preview'];
    final String? _preview = _boundaryAs<String>(
      raw_preview,
      previewPointer,
      violations,
    );
    final Object? raw_focalPoint = rawMap['focalPoint'];
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint?
    _focalPoint;
    if (raw_focalPoint != null) {
      final map_focalPoint = _boundaryObject(
        raw_focalPoint,
        focalPointPointer,
        violations,
      );
      if (map_focalPoint != null) {
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint.fromWire(
          map_focalPoint,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _focalPoint = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, focalPointPointer),
          ),
        );
      }
    }
    final Object? raw_tags = rawMap['tags'];
    List<SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags>? _tags;
    final list_tags = _boundaryList(raw_tags, tagsPointer, violations);
    if (list_tags != null) {
      final decoded_tags =
          <SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags>[];
      for (var i = 0; i < list_tags.length; i++) {
        final path_tags = tagsPointer + '[$i]';
        final element_tags = _boundaryObject(
          list_tags[i],
          path_tags,
          violations,
        );
        if (element_tags != null) {
          SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags.fromWire(
            element_tags,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_tags.add(value),
            (error) =>
                violations.addAll(_boundaryPrefix(error.violations, path_tags)),
          );
        }
      }
      _tags = decoded_tags;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
      >(
        targetType: 'SearchCatalogDataSearchCollectionsCollectionFeaturedAsset',
        violations: violations,
      );
    }
    return BoundaryOk<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
    >(
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.fromTrusted(
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        id: _id!,
        name: _name!,
        type: _type!,
        fileSize: _fileSize!,
        mimeType: _mimeType!,
        width: _width!,
        height: _height!,
        source: _source!,
        preview: _preview!,
        focalPoint: _focalPoint,
        tags: _tags!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchCollectionsCollectionFeaturedAsset',
      );
    }
    final map = <String, Object?>{};
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['id'] = this.id;
    map['name'] = this.name;
    map['type'] = this.type.toWire();
    map['fileSize'] = this.fileSize;
    map['mimeType'] = this.mimeType;
    map['width'] = this.width;
    map['height'] = this.height;
    map['source'] = this.source;
    map['preview'] = this.preview;
    final _focalPoint = this.focalPoint;
    if (_focalPoint != null) {
      map['focalPoint'] = _focalPoint.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['tags'] = this.tags
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
  >
  fromJson(Map<String, dynamic> json) {
    return SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchCollectionsCollectionFeaturedAsset].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    Object?
  >?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/focalPoint/')) {
        final nested =
            SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
          Object?
        >(
          path: focalPointPointer + nested.path,
          get: (root) {
            final focalPoint = root.focalPoint;
            return focalPoint == null ? null : nested.get(focalPoint);
          },
          set: (root, value) {
            final focalPoint = root.focalPoint;
            if (focalPoint == null) return root;
            if (value == null) return root;
            return root.copyWith(focalPoint: nested.set(focalPoint, value));
          },
        );
      }
    }
    return switch (pointer) {
      createdAtPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
          Object?
        >(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
          Object?
        >(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      idPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      namePointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
          Object?
        >(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      typePointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
          Object?
        >(
          path: typePointer,
          get: (root) => root.type,
          set: (root, value) => root.copyWith(type: value as AssetType),
        ),
      fileSizePointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
          Object?
        >(
          path: fileSizePointer,
          get: (root) => root.fileSize,
          set: (root, value) => root.copyWith(fileSize: value as int),
        ),
      mimeTypePointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
          Object?
        >(
          path: mimeTypePointer,
          get: (root) => root.mimeType,
          set: (root, value) => root.copyWith(mimeType: value as String),
        ),
      widthPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
          Object?
        >(
          path: widthPointer,
          get: (root) => root.width,
          set: (root, value) => root.copyWith(width: value as int),
        ),
      heightPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
          Object?
        >(
          path: heightPointer,
          get: (root) => root.height,
          set: (root, value) => root.copyWith(height: value as int),
        ),
      sourcePointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
          Object?
        >(
          path: sourcePointer,
          get: (root) => root.source,
          set: (root, value) => root.copyWith(source: value as String),
        ),
      previewPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
          Object?
        >(
          path: previewPointer,
          get: (root) => root.preview,
          set: (root, value) => root.copyWith(preview: value as String),
        ),
      focalPointPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
          Object?
        >(
          path: focalPointPointer,
          get: (root) => root.focalPoint,
          set: (root, value) => root.copyWith(
            focalPoint:
                value
                    as SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint?,
          ),
        ),
      tagsPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
          Object?
        >(
          path: tagsPointer,
          get: (root) => root.tags,
          set: (root, value) => root.copyWith(
            tags:
                value
                    as List<
                      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
                    >,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchCollectionsCollectionFeaturedAssetCopyWith {
  SearchCatalogDataSearchCollectionsCollectionFeaturedAsset call({
    DateTime? createdAt,
    DateTime? updatedAt,
    String? id,
    String? name,
    AssetType? type,
    int? fileSize,
    String? mimeType,
    int? width,
    int? height,
    String? source,
    String? preview,
    Object? focalPoint = _sentinel,
    List<SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags>? tags,
  });
}

final class _SearchCatalogDataSearchCollectionsCollectionFeaturedAssetCopyWith
    implements
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetCopyWith {
  const _SearchCatalogDataSearchCollectionsCollectionFeaturedAssetCopyWith(
    this._value,
  );

  final SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _value;

  @override
  SearchCatalogDataSearchCollectionsCollectionFeaturedAsset call({
    Object? createdAt,
    Object? updatedAt,
    Object? id,
    Object? name,
    Object? type,
    Object? fileSize,
    Object? mimeType,
    Object? width,
    Object? height,
    Object? source,
    Object? preview,
    Object? focalPoint = _sentinel,
    Object? tags,
  }) {
    _value;
    return SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.fromTrusted(
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
      type: type == null ? _value.type : type as AssetType,
      fileSize: fileSize == null ? _value.fileSize : fileSize as int,
      mimeType: mimeType == null ? _value.mimeType : mimeType as String,
      width: width == null ? _value.width : width as int,
      height: height == null ? _value.height : height as int,
      source: source == null ? _value.source : source as String,
      preview: preview == null ? _value.preview : preview as String,
      focalPoint: _zorphyCopyWithIdentical(focalPoint, _sentinel)
          ? _value.focalPoint
          : focalPoint
                as SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint?,
      tags: tags == null
          ? _value.tags
          : tags
                as List<
                  SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
                >,
    );
  }
}

class SearchCatalogDataSearchCollectionsCollectionFeaturedAssetMockData {
  SearchCatalogDataSearchCollectionsCollectionFeaturedAssetMockData._();

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'SearchCatalogDataSearchCollectionsCollectionFeaturedAssetMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.fromTrusted(
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      id: 'id-${seed}',
      name: 'name-${seed}',
      type: AssetType.values[seed % AssetType.values.length],
      fileSize: seed % 97 + 197,
      mimeType: 'mimetype-${seed}',
      width: seed % 97 + 854,
      height: seed % 97 + 703,
      source: 'source-${seed}',
      preview: 'preview-${seed}',
      focalPoint:
          SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      tags: [
        ?SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchCollectionsCollectionFeaturedAsset> list({
    int count = 10,
  }) {
    return List<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
    >.generate(count, (index) => single(seed: index));
  }
}

class SearchCatalogDataSearchCollectionsCollectionFeaturedAssetWireFixtures {
  SearchCatalogDataSearchCollectionsCollectionFeaturedAssetWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchCollectionsCollectionFeaturedAssetMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('type'));
    maps.add(Map<String, Object?>.of(base)..remove('fileSize'));
    maps.add(Map<String, Object?>.of(base)..['fileSize'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('mimeType'));
    maps.add(Map<String, Object?>.of(base)..['mimeType'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('width'));
    maps.add(Map<String, Object?>.of(base)..['width'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('height'));
    maps.add(Map<String, Object?>.of(base)..['height'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('source'));
    maps.add(Map<String, Object?>.of(base)..['source'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('preview'));
    maps.add(Map<String, Object?>.of(base)..['preview'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('tags'));
    maps.add(Map<String, Object?>.of(base)..['tags'] = 'not-a-list');
    return maps;
  }
}

final class SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint.fromTrusted({
    required this.x,
    required this.y,
  });

  final double x;

  final double y;

  static const SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointLenses
  lenses =
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointLenses();

  static const ZorphyValueDescriptor<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
  >
  descriptor =
      _SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointDescriptor._();

  static const String xPointer = '/x';

  static const String yPointer = '/y';

  SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointCopyWith
  get copyWith =>
      _SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointCopyWith(
        this,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other
            is SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint &&
        this.x == other.x &&
        this.y == other.y;
  }

  @override
  int get hashCode => Object.hashAll([x, y]);

  @override
  String toString() =>
      'SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint(x: ${x}, y: ${y})';

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
  >
  fromWire(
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
      return BoundaryErr<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
      >(
        targetType: 'SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint',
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
        if (!<String>{'x', 'y'}.contains(key)) {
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
    final Object? raw_x = rawMap['x'];
    final double? _x = _boundaryDouble(raw_x, xPointer, violations);
    final Object? raw_y = rawMap['y'];
    final double? _y = _boundaryDouble(raw_y, yPointer, violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
      >(
        targetType: 'SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint',
        violations: violations,
      );
    }
    return BoundaryOk<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
    >(
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint.fromTrusted(
        x: _x!,
        y: _y!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint',
      );
    }
    final map = <String, Object?>{};
    map['x'] = this.x;
    map['y'] = this.y;
    return map;
  }

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
  >
  fromJson(Map<String, dynamic> json) {
    return SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      xPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
          Object?
        >(
          path: xPointer,
          get: (root) => root.x,
          set: (root, value) => root.copyWith(x: value as double),
        ),
      yPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
          Object?
        >(
          path: yPointer,
          get: (root) => root.y,
          set: (root, value) => root.copyWith(y: value as double),
        ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointCopyWith {
  SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint call({
    double? x,
    double? y,
  });
}

final class _SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointCopyWith
    implements
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointCopyWith {
  const _SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointCopyWith(
    this._value,
  );

  final SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
  _value;

  @override
  SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint call({
    Object? x,
    Object? y,
  }) {
    _value;
    return SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint.fromTrusted(
      x: x == null ? _value.x : x as double,
      y: y == null ? _value.y : y as double,
    );
  }
}

class SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointMockData {
  SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointMockData._();

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
  single({int seed = 0, int depth = 0}) {
    return SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint.fromTrusted(
      x: (seed % 97 + 120).toDouble() + 0.5,
      y: (seed % 97 + 121).toDouble() + 0.5,
    );
  }

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
  >
  list({int count = 10}) {
    return List<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
    >.generate(count, (index) => single(seed: index));
  }
}

class SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointWireFixtures {
  SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('x'));
    maps.add(Map<String, Object?>.of(base)..['x'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('y'));
    maps.add(Map<String, Object?>.of(base)..['y'] = 'not-a-number');
    return maps;
  }
}

final class SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags.fromTrusted({
    required this.id,
    required this.value,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  final String value;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsLenses
  lenses =
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsLenses();

  static const ZorphyValueDescriptor<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
  >
  descriptor =
      _SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsDescriptor._();

  static const String idPointer = '/id';

  static const String valuePointer = '/value';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsCopyWith
  get copyWith =>
      _SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsCopyWith(
        this,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other
            is SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags &&
        this.id == other.id &&
        this.value == other.value &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([id, value, createdAt, updatedAt]);

  @override
  String toString() =>
      'SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags(id: ${id}, value: ${value}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
  >
  fromWire(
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
      return BoundaryErr<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
      >(
        targetType:
            'SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags',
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
        if (!<String>{'id', 'value', 'createdAt', 'updatedAt'}.contains(key)) {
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_value = rawMap['value'];
    final String? _value = _boundaryAs<String>(
      raw_value,
      valuePointer,
      violations,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
      >(
        targetType:
            'SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags',
        violations: violations,
      );
    }
    return BoundaryOk<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
    >(
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags.fromTrusted(
        id: _id!,
        value: _value!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['value'] = this.value;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
  >
  fromJson(Map<String, dynamic> json) {
    return SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      valuePointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
          Object?
        >(
          path: valuePointer,
          get: (root) => root.value,
          set: (root, value) => root.copyWith(value: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
          Object?
        >(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
          Object?
        >(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsCopyWith {
  SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags call({
    String? id,
    String? value,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsCopyWith
    implements
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsCopyWith {
  const _SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsCopyWith(
    this._value,
  );

  final SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags _value;

  @override
  SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags call({
    Object? id,
    Object? value,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags.fromTrusted(
      id: id == null ? _value.id : id as String,
      value: value == null ? _value.value : value as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

class SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsMockData {
  SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsMockData._();

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags single({
    int seed = 0,
    int depth = 0,
  }) {
    return SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags.fromTrusted(
      id: 'id-${seed}',
      value: 'value-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags>
  list({int count = 10}) {
    return List<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
    >.generate(count, (index) => single(seed: index));
  }
}

class SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsWireFixtures {
  SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('value'));
    maps.add(Map<String, Object?>.of(base)..['value'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    return maps;
  }
}

final class SearchCatalogDataSearchCollectionsCollectionAssets
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  SearchCatalogDataSearchCollectionsCollectionAssets.fromTrusted({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.name,
    required this.type,
    required this.fileSize,
    required this.mimeType,
    required this.width,
    required this.height,
    required this.source,
    required this.preview,
    this.focalPoint,
    required List<SearchCatalogDataSearchCollectionsCollectionAssetsTags> tags,
  }) : tags =
           List<
             SearchCatalogDataSearchCollectionsCollectionAssetsTags
           >.unmodifiable(tags);

  final DateTime createdAt;

  final DateTime updatedAt;

  final String id;

  final String name;

  final AssetType type;

  final int fileSize;

  final String mimeType;

  final int width;

  final int height;

  final String source;

  final String preview;

  final SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint?
  focalPoint;

  final List<SearchCatalogDataSearchCollectionsCollectionAssetsTags> tags;

  static const SearchCatalogDataSearchCollectionsCollectionAssetsLenses lenses =
      SearchCatalogDataSearchCollectionsCollectionAssetsLenses();

  static const ZorphyValueDescriptor<
    SearchCatalogDataSearchCollectionsCollectionAssets
  >
  descriptor =
      _SearchCatalogDataSearchCollectionsCollectionAssetsDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String typePointer = '/type';

  static const String fileSizePointer = '/fileSize';

  static const String mimeTypePointer = '/mimeType';

  static const String widthPointer = '/width';

  static const String heightPointer = '/height';

  static const String sourcePointer = '/source';

  static const String previewPointer = '/preview';

  static const String focalPointPointer = '/focalPoint';

  static const String tagsPointer = '/tags';

  SearchCatalogDataSearchCollectionsCollectionAssetsCopyWith get copyWith =>
      _SearchCatalogDataSearchCollectionsCollectionAssetsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogDataSearchCollectionsCollectionAssets &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.id == other.id &&
        this.name == other.name &&
        this.type == other.type &&
        this.fileSize == other.fileSize &&
        this.mimeType == other.mimeType &&
        this.width == other.width &&
        this.height == other.height &&
        this.source == other.source &&
        this.preview == other.preview &&
        this.focalPoint == other.focalPoint &&
        ZorphyCollections.equals(this.tags, other.tags);
  }

  @override
  int get hashCode => Object.hashAll([
    createdAt,
    updatedAt,
    id,
    name,
    type,
    fileSize,
    mimeType,
    width,
    height,
    source,
    preview,
    focalPoint,
    ZorphyCollections.hash(tags),
  ]);

  @override
  String toString() =>
      'SearchCatalogDataSearchCollectionsCollectionAssets(createdAt: ${createdAt}, updatedAt: ${updatedAt}, id: ${id}, name: ${name}, type: ${type}, fileSize: ${fileSize}, mimeType: ${mimeType}, width: ${width}, height: ${height}, source: ${source}, preview: ${preview}, focalPoint: ${focalPoint}, tags: ${tags})';

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionAssets
  >
  fromWire(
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
      return BoundaryErr<SearchCatalogDataSearchCollectionsCollectionAssets>(
        targetType: 'SearchCatalogDataSearchCollectionsCollectionAssets',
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
          'createdAt',
          'updatedAt',
          'id',
          'name',
          'type',
          'fileSize',
          'mimeType',
          'width',
          'height',
          'source',
          'preview',
          'focalPoint',
          'tags',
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
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_type = rawMap['type'];
    final AssetType? _type = _boundaryEnumFromWire<AssetType>(
      AssetType.values,
      raw_type,
      (v) => AssetType.fromWire(v),
      typePointer,
      violations,
      mode: mode,
    );
    final Object? raw_fileSize = rawMap['fileSize'];
    final int? _fileSize = _boundaryAs<int>(
      raw_fileSize,
      fileSizePointer,
      violations,
    );
    final Object? raw_mimeType = rawMap['mimeType'];
    final String? _mimeType = _boundaryAs<String>(
      raw_mimeType,
      mimeTypePointer,
      violations,
    );
    final Object? raw_width = rawMap['width'];
    final int? _width = _boundaryAs<int>(raw_width, widthPointer, violations);
    final Object? raw_height = rawMap['height'];
    final int? _height = _boundaryAs<int>(
      raw_height,
      heightPointer,
      violations,
    );
    final Object? raw_source = rawMap['source'];
    final String? _source = _boundaryAs<String>(
      raw_source,
      sourcePointer,
      violations,
    );
    final Object? raw_preview = rawMap['preview'];
    final String? _preview = _boundaryAs<String>(
      raw_preview,
      previewPointer,
      violations,
    );
    final Object? raw_focalPoint = rawMap['focalPoint'];
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint? _focalPoint;
    if (raw_focalPoint != null) {
      final map_focalPoint = _boundaryObject(
        raw_focalPoint,
        focalPointPointer,
        violations,
      );
      if (map_focalPoint != null) {
        SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint.fromWire(
          map_focalPoint,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _focalPoint = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, focalPointPointer),
          ),
        );
      }
    }
    final Object? raw_tags = rawMap['tags'];
    List<SearchCatalogDataSearchCollectionsCollectionAssetsTags>? _tags;
    final list_tags = _boundaryList(raw_tags, tagsPointer, violations);
    if (list_tags != null) {
      final decoded_tags =
          <SearchCatalogDataSearchCollectionsCollectionAssetsTags>[];
      for (var i = 0; i < list_tags.length; i++) {
        final path_tags = tagsPointer + '[$i]';
        final element_tags = _boundaryObject(
          list_tags[i],
          path_tags,
          violations,
        );
        if (element_tags != null) {
          SearchCatalogDataSearchCollectionsCollectionAssetsTags.fromWire(
            element_tags,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_tags.add(value),
            (error) =>
                violations.addAll(_boundaryPrefix(error.violations, path_tags)),
          );
        }
      }
      _tags = decoded_tags;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchCatalogDataSearchCollectionsCollectionAssets>(
        targetType: 'SearchCatalogDataSearchCollectionsCollectionAssets',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogDataSearchCollectionsCollectionAssets>(
      SearchCatalogDataSearchCollectionsCollectionAssets.fromTrusted(
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        id: _id!,
        name: _name!,
        type: _type!,
        fileSize: _fileSize!,
        mimeType: _mimeType!,
        width: _width!,
        height: _height!,
        source: _source!,
        preview: _preview!,
        focalPoint: _focalPoint,
        tags: _tags!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchCollectionsCollectionAssets',
      );
    }
    final map = <String, Object?>{};
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['id'] = this.id;
    map['name'] = this.name;
    map['type'] = this.type.toWire();
    map['fileSize'] = this.fileSize;
    map['mimeType'] = this.mimeType;
    map['width'] = this.width;
    map['height'] = this.height;
    map['source'] = this.source;
    map['preview'] = this.preview;
    final _focalPoint = this.focalPoint;
    if (_focalPoint != null) {
      map['focalPoint'] = _focalPoint.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['tags'] = this.tags
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionAssets
  >
  fromJson(Map<String, dynamic> json) {
    return SearchCatalogDataSearchCollectionsCollectionAssets.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchCollectionsCollectionAssets].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionAssets,
    Object?
  >?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/focalPoint/')) {
        final nested =
            SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionAssets,
          Object?
        >(
          path: focalPointPointer + nested.path,
          get: (root) {
            final focalPoint = root.focalPoint;
            return focalPoint == null ? null : nested.get(focalPoint);
          },
          set: (root, value) {
            final focalPoint = root.focalPoint;
            if (focalPoint == null) return root;
            if (value == null) return root;
            return root.copyWith(focalPoint: nested.set(focalPoint, value));
          },
        );
      }
    }
    return switch (pointer) {
      createdAtPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      idPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      namePointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      typePointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, Object?>(
          path: typePointer,
          get: (root) => root.type,
          set: (root, value) => root.copyWith(type: value as AssetType),
        ),
      fileSizePointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, Object?>(
          path: fileSizePointer,
          get: (root) => root.fileSize,
          set: (root, value) => root.copyWith(fileSize: value as int),
        ),
      mimeTypePointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, Object?>(
          path: mimeTypePointer,
          get: (root) => root.mimeType,
          set: (root, value) => root.copyWith(mimeType: value as String),
        ),
      widthPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, Object?>(
          path: widthPointer,
          get: (root) => root.width,
          set: (root, value) => root.copyWith(width: value as int),
        ),
      heightPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, Object?>(
          path: heightPointer,
          get: (root) => root.height,
          set: (root, value) => root.copyWith(height: value as int),
        ),
      sourcePointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, Object?>(
          path: sourcePointer,
          get: (root) => root.source,
          set: (root, value) => root.copyWith(source: value as String),
        ),
      previewPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, Object?>(
          path: previewPointer,
          get: (root) => root.preview,
          set: (root, value) => root.copyWith(preview: value as String),
        ),
      focalPointPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, Object?>(
          path: focalPointPointer,
          get: (root) => root.focalPoint,
          set: (root, value) => root.copyWith(
            focalPoint:
                value
                    as SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint?,
          ),
        ),
      tagsPointer =>
        ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, Object?>(
          path: tagsPointer,
          get: (root) => root.tags,
          set: (root, value) => root.copyWith(
            tags:
                value
                    as List<
                      SearchCatalogDataSearchCollectionsCollectionAssetsTags
                    >,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchCollectionsCollectionAssetsCopyWith {
  SearchCatalogDataSearchCollectionsCollectionAssets call({
    DateTime? createdAt,
    DateTime? updatedAt,
    String? id,
    String? name,
    AssetType? type,
    int? fileSize,
    String? mimeType,
    int? width,
    int? height,
    String? source,
    String? preview,
    Object? focalPoint = _sentinel,
    List<SearchCatalogDataSearchCollectionsCollectionAssetsTags>? tags,
  });
}

final class _SearchCatalogDataSearchCollectionsCollectionAssetsCopyWith
    implements SearchCatalogDataSearchCollectionsCollectionAssetsCopyWith {
  const _SearchCatalogDataSearchCollectionsCollectionAssetsCopyWith(
    this._value,
  );

  final SearchCatalogDataSearchCollectionsCollectionAssets _value;

  @override
  SearchCatalogDataSearchCollectionsCollectionAssets call({
    Object? createdAt,
    Object? updatedAt,
    Object? id,
    Object? name,
    Object? type,
    Object? fileSize,
    Object? mimeType,
    Object? width,
    Object? height,
    Object? source,
    Object? preview,
    Object? focalPoint = _sentinel,
    Object? tags,
  }) {
    _value;
    return SearchCatalogDataSearchCollectionsCollectionAssets.fromTrusted(
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
      type: type == null ? _value.type : type as AssetType,
      fileSize: fileSize == null ? _value.fileSize : fileSize as int,
      mimeType: mimeType == null ? _value.mimeType : mimeType as String,
      width: width == null ? _value.width : width as int,
      height: height == null ? _value.height : height as int,
      source: source == null ? _value.source : source as String,
      preview: preview == null ? _value.preview : preview as String,
      focalPoint: _zorphyCopyWithIdentical(focalPoint, _sentinel)
          ? _value.focalPoint
          : focalPoint
                as SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint?,
      tags: tags == null
          ? _value.tags
          : tags
                as List<SearchCatalogDataSearchCollectionsCollectionAssetsTags>,
    );
  }
}

class SearchCatalogDataSearchCollectionsCollectionAssetsMockData {
  SearchCatalogDataSearchCollectionsCollectionAssetsMockData._();

  static SearchCatalogDataSearchCollectionsCollectionAssets single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'SearchCatalogDataSearchCollectionsCollectionAssetsMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SearchCatalogDataSearchCollectionsCollectionAssets.fromTrusted(
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      id: 'id-${seed}',
      name: 'name-${seed}',
      type: AssetType.values[seed % AssetType.values.length],
      fileSize: seed % 97 + 197,
      mimeType: 'mimetype-${seed}',
      width: seed % 97 + 854,
      height: seed % 97 + 703,
      source: 'source-${seed}',
      preview: 'preview-${seed}',
      focalPoint:
          SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      tags: [
        ?SearchCatalogDataSearchCollectionsCollectionAssetsTagsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static SearchCatalogDataSearchCollectionsCollectionAssets? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchCollectionsCollectionAssets> list({
    int count = 10,
  }) {
    return List<SearchCatalogDataSearchCollectionsCollectionAssets>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchCatalogDataSearchCollectionsCollectionAssetsWireFixtures {
  SearchCatalogDataSearchCollectionsCollectionAssetsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchCollectionsCollectionAssetsMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('type'));
    maps.add(Map<String, Object?>.of(base)..remove('fileSize'));
    maps.add(Map<String, Object?>.of(base)..['fileSize'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('mimeType'));
    maps.add(Map<String, Object?>.of(base)..['mimeType'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('width'));
    maps.add(Map<String, Object?>.of(base)..['width'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('height'));
    maps.add(Map<String, Object?>.of(base)..['height'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('source'));
    maps.add(Map<String, Object?>.of(base)..['source'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('preview'));
    maps.add(Map<String, Object?>.of(base)..['preview'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('tags'));
    maps.add(Map<String, Object?>.of(base)..['tags'] = 'not-a-list');
    return maps;
  }
}

final class SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint.fromTrusted({
    required this.x,
    required this.y,
  });

  final double x;

  final double y;

  static const SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointLenses
  lenses = SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointLenses();

  static const ZorphyValueDescriptor<
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint
  >
  descriptor =
      _SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointDescriptor._();

  static const String xPointer = '/x';

  static const String yPointer = '/y';

  SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointCopyWith
  get copyWith =>
      _SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointCopyWith(
        this,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other
            is SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint &&
        this.x == other.x &&
        this.y == other.y;
  }

  @override
  int get hashCode => Object.hashAll([x, y]);

  @override
  String toString() =>
      'SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint(x: ${x}, y: ${y})';

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint
  >
  fromWire(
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
      return BoundaryErr<
        SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint
      >(
        targetType:
            'SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint',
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
        if (!<String>{'x', 'y'}.contains(key)) {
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
    final Object? raw_x = rawMap['x'];
    final double? _x = _boundaryDouble(raw_x, xPointer, violations);
    final Object? raw_y = rawMap['y'];
    final double? _y = _boundaryDouble(raw_y, yPointer, violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<
        SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint
      >(
        targetType:
            'SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint',
        violations: violations,
      );
    }
    return BoundaryOk<
      SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint
    >(
      SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint.fromTrusted(
        x: _x!,
        y: _y!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint',
      );
    }
    final map = <String, Object?>{};
    map['x'] = this.x;
    map['y'] = this.y;
    return map;
  }

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint
  >
  fromJson(Map<String, dynamic> json) {
    return SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      xPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
          Object?
        >(
          path: xPointer,
          get: (root) => root.x,
          set: (root, value) => root.copyWith(x: value as double),
        ),
      yPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
          Object?
        >(
          path: yPointer,
          get: (root) => root.y,
          set: (root, value) => root.copyWith(y: value as double),
        ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointCopyWith {
  SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint call({
    double? x,
    double? y,
  });
}

final class _SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointCopyWith
    implements
        SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointCopyWith {
  const _SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointCopyWith(
    this._value,
  );

  final SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint _value;

  @override
  SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint call({
    Object? x,
    Object? y,
  }) {
    _value;
    return SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint.fromTrusted(
      x: x == null ? _value.x : x as double,
      y: y == null ? _value.y : y as double,
    );
  }
}

class SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointMockData {
  SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointMockData._();

  static SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint single({
    int seed = 0,
    int depth = 0,
  }) {
    return SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint.fromTrusted(
      x: (seed % 97 + 120).toDouble() + 0.5,
      y: (seed % 97 + 121).toDouble() + 0.5,
    );
  }

  static SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint>
  list({int count = 10}) {
    return List<
      SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint
    >.generate(count, (index) => single(seed: index));
  }
}

class SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointWireFixtures {
  SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('x'));
    maps.add(Map<String, Object?>.of(base)..['x'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('y'));
    maps.add(Map<String, Object?>.of(base)..['y'] = 'not-a-number');
    return maps;
  }
}

final class SearchCatalogDataSearchCollectionsCollectionAssetsTags
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchCatalogDataSearchCollectionsCollectionAssetsTags.fromTrusted({
    required this.id,
    required this.value,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  final String value;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const SearchCatalogDataSearchCollectionsCollectionAssetsTagsLenses
  lenses = SearchCatalogDataSearchCollectionsCollectionAssetsTagsLenses();

  static const ZorphyValueDescriptor<
    SearchCatalogDataSearchCollectionsCollectionAssetsTags
  >
  descriptor =
      _SearchCatalogDataSearchCollectionsCollectionAssetsTagsDescriptor._();

  static const String idPointer = '/id';

  static const String valuePointer = '/value';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  SearchCatalogDataSearchCollectionsCollectionAssetsTagsCopyWith get copyWith =>
      _SearchCatalogDataSearchCollectionsCollectionAssetsTagsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogDataSearchCollectionsCollectionAssetsTags &&
        this.id == other.id &&
        this.value == other.value &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([id, value, createdAt, updatedAt]);

  @override
  String toString() =>
      'SearchCatalogDataSearchCollectionsCollectionAssetsTags(id: ${id}, value: ${value}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionAssetsTags
  >
  fromWire(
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
      return BoundaryErr<
        SearchCatalogDataSearchCollectionsCollectionAssetsTags
      >(
        targetType: 'SearchCatalogDataSearchCollectionsCollectionAssetsTags',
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
        if (!<String>{'id', 'value', 'createdAt', 'updatedAt'}.contains(key)) {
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_value = rawMap['value'];
    final String? _value = _boundaryAs<String>(
      raw_value,
      valuePointer,
      violations,
    );
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<
        SearchCatalogDataSearchCollectionsCollectionAssetsTags
      >(
        targetType: 'SearchCatalogDataSearchCollectionsCollectionAssetsTags',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogDataSearchCollectionsCollectionAssetsTags>(
      SearchCatalogDataSearchCollectionsCollectionAssetsTags.fromTrusted(
        id: _id!,
        value: _value!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchCollectionsCollectionAssetsTags',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['value'] = this.value;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionAssetsTags
  >
  fromJson(Map<String, dynamic> json) {
    return SearchCatalogDataSearchCollectionsCollectionAssetsTags.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchCollectionsCollectionAssetsTags].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionAssetsTags,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionAssetsTags,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      valuePointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionAssetsTags,
          Object?
        >(
          path: valuePointer,
          get: (root) => root.value,
          set: (root, value) => root.copyWith(value: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionAssetsTags,
          Object?
        >(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionAssetsTags,
          Object?
        >(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchCollectionsCollectionAssetsTagsCopyWith {
  SearchCatalogDataSearchCollectionsCollectionAssetsTags call({
    String? id,
    String? value,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _SearchCatalogDataSearchCollectionsCollectionAssetsTagsCopyWith
    implements SearchCatalogDataSearchCollectionsCollectionAssetsTagsCopyWith {
  const _SearchCatalogDataSearchCollectionsCollectionAssetsTagsCopyWith(
    this._value,
  );

  final SearchCatalogDataSearchCollectionsCollectionAssetsTags _value;

  @override
  SearchCatalogDataSearchCollectionsCollectionAssetsTags call({
    Object? id,
    Object? value,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return SearchCatalogDataSearchCollectionsCollectionAssetsTags.fromTrusted(
      id: id == null ? _value.id : id as String,
      value: value == null ? _value.value : value as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

class SearchCatalogDataSearchCollectionsCollectionAssetsTagsMockData {
  SearchCatalogDataSearchCollectionsCollectionAssetsTagsMockData._();

  static SearchCatalogDataSearchCollectionsCollectionAssetsTags single({
    int seed = 0,
    int depth = 0,
  }) {
    return SearchCatalogDataSearchCollectionsCollectionAssetsTags.fromTrusted(
      id: 'id-${seed}',
      value: 'value-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static SearchCatalogDataSearchCollectionsCollectionAssetsTags? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchCollectionsCollectionAssetsTags> list({
    int count = 10,
  }) {
    return List<
      SearchCatalogDataSearchCollectionsCollectionAssetsTags
    >.generate(count, (index) => single(seed: index));
  }
}

class SearchCatalogDataSearchCollectionsCollectionAssetsTagsWireFixtures {
  SearchCatalogDataSearchCollectionsCollectionAssetsTagsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchCollectionsCollectionAssetsTagsMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('value'));
    maps.add(Map<String, Object?>.of(base)..['value'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    return maps;
  }
}

final class SearchCatalogDataSearchCollectionsCollectionFilters
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  SearchCatalogDataSearchCollectionsCollectionFilters.fromTrusted({
    required this.code,
    required List<SearchCatalogDataSearchCollectionsCollectionFiltersArgs> args,
  }) : args =
           List<
             SearchCatalogDataSearchCollectionsCollectionFiltersArgs
           >.unmodifiable(args);

  final String code;

  final List<SearchCatalogDataSearchCollectionsCollectionFiltersArgs> args;

  static const SearchCatalogDataSearchCollectionsCollectionFiltersLenses
  lenses = SearchCatalogDataSearchCollectionsCollectionFiltersLenses();

  static const ZorphyValueDescriptor<
    SearchCatalogDataSearchCollectionsCollectionFilters
  >
  descriptor =
      _SearchCatalogDataSearchCollectionsCollectionFiltersDescriptor._();

  static const String codePointer = '/code';

  static const String argsPointer = '/args';

  SearchCatalogDataSearchCollectionsCollectionFiltersCopyWith get copyWith =>
      _SearchCatalogDataSearchCollectionsCollectionFiltersCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogDataSearchCollectionsCollectionFilters &&
        this.code == other.code &&
        ZorphyCollections.equals(this.args, other.args);
  }

  @override
  int get hashCode => Object.hashAll([code, ZorphyCollections.hash(args)]);

  @override
  String toString() =>
      'SearchCatalogDataSearchCollectionsCollectionFilters(code: ${code}, args: ${args})';

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionFilters
  >
  fromWire(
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
      return BoundaryErr<SearchCatalogDataSearchCollectionsCollectionFilters>(
        targetType: 'SearchCatalogDataSearchCollectionsCollectionFilters',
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
        if (!<String>{'code', 'args'}.contains(key)) {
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
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    final Object? raw_args = rawMap['args'];
    List<SearchCatalogDataSearchCollectionsCollectionFiltersArgs>? _args;
    final list_args = _boundaryList(raw_args, argsPointer, violations);
    if (list_args != null) {
      final decoded_args =
          <SearchCatalogDataSearchCollectionsCollectionFiltersArgs>[];
      for (var i = 0; i < list_args.length; i++) {
        final path_args = argsPointer + '[$i]';
        final element_args = _boundaryObject(
          list_args[i],
          path_args,
          violations,
        );
        if (element_args != null) {
          SearchCatalogDataSearchCollectionsCollectionFiltersArgs.fromWire(
            element_args,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_args.add(value),
            (error) =>
                violations.addAll(_boundaryPrefix(error.violations, path_args)),
          );
        }
      }
      _args = decoded_args;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchCatalogDataSearchCollectionsCollectionFilters>(
        targetType: 'SearchCatalogDataSearchCollectionsCollectionFilters',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogDataSearchCollectionsCollectionFilters>(
      SearchCatalogDataSearchCollectionsCollectionFilters.fromTrusted(
        code: _code!,
        args: _args!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchCollectionsCollectionFilters',
      );
    }
    final map = <String, Object?>{};
    map['code'] = this.code;
    map['args'] = this.args
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionFilters
  >
  fromJson(Map<String, dynamic> json) {
    return SearchCatalogDataSearchCollectionsCollectionFilters.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchCollectionsCollectionFilters].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionFilters,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      codePointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFilters,
          Object?
        >(
          path: codePointer,
          get: (root) => root.code,
          set: (root, value) => root.copyWith(code: value as String),
        ),
      argsPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFilters,
          Object?
        >(
          path: argsPointer,
          get: (root) => root.args,
          set: (root, value) => root.copyWith(
            args:
                value
                    as List<
                      SearchCatalogDataSearchCollectionsCollectionFiltersArgs
                    >,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchCollectionsCollectionFiltersCopyWith {
  SearchCatalogDataSearchCollectionsCollectionFilters call({
    String? code,
    List<SearchCatalogDataSearchCollectionsCollectionFiltersArgs>? args,
  });
}

final class _SearchCatalogDataSearchCollectionsCollectionFiltersCopyWith
    implements SearchCatalogDataSearchCollectionsCollectionFiltersCopyWith {
  const _SearchCatalogDataSearchCollectionsCollectionFiltersCopyWith(
    this._value,
  );

  final SearchCatalogDataSearchCollectionsCollectionFilters _value;

  @override
  SearchCatalogDataSearchCollectionsCollectionFilters call({
    Object? code,
    Object? args,
  }) {
    _value;
    return SearchCatalogDataSearchCollectionsCollectionFilters.fromTrusted(
      code: code == null ? _value.code : code as String,
      args: args == null
          ? _value.args
          : args
                as List<
                  SearchCatalogDataSearchCollectionsCollectionFiltersArgs
                >,
    );
  }
}

class SearchCatalogDataSearchCollectionsCollectionFiltersMockData {
  SearchCatalogDataSearchCollectionsCollectionFiltersMockData._();

  static SearchCatalogDataSearchCollectionsCollectionFilters single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'SearchCatalogDataSearchCollectionsCollectionFiltersMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SearchCatalogDataSearchCollectionsCollectionFilters.fromTrusted(
      code: 'code-${seed}',
      args: [
        ?SearchCatalogDataSearchCollectionsCollectionFiltersArgsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static SearchCatalogDataSearchCollectionsCollectionFilters? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchCollectionsCollectionFilters> list({
    int count = 10,
  }) {
    return List<SearchCatalogDataSearchCollectionsCollectionFilters>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchCatalogDataSearchCollectionsCollectionFiltersWireFixtures {
  SearchCatalogDataSearchCollectionsCollectionFiltersWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchCollectionsCollectionFiltersMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('args'));
    maps.add(Map<String, Object?>.of(base)..['args'] = 'not-a-list');
    return maps;
  }
}

final class SearchCatalogDataSearchCollectionsCollectionFiltersArgs
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchCatalogDataSearchCollectionsCollectionFiltersArgs.fromTrusted({
    required this.name,
    required this.value,
  });

  final String name;

  final String value;

  static const SearchCatalogDataSearchCollectionsCollectionFiltersArgsLenses
  lenses = SearchCatalogDataSearchCollectionsCollectionFiltersArgsLenses();

  static const ZorphyValueDescriptor<
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs
  >
  descriptor =
      _SearchCatalogDataSearchCollectionsCollectionFiltersArgsDescriptor._();

  static const String namePointer = '/name';

  static const String valuePointer = '/value';

  SearchCatalogDataSearchCollectionsCollectionFiltersArgsCopyWith
  get copyWith =>
      _SearchCatalogDataSearchCollectionsCollectionFiltersArgsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogDataSearchCollectionsCollectionFiltersArgs &&
        this.name == other.name &&
        this.value == other.value;
  }

  @override
  int get hashCode => Object.hashAll([name, value]);

  @override
  String toString() =>
      'SearchCatalogDataSearchCollectionsCollectionFiltersArgs(name: ${name}, value: ${value})';

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs
  >
  fromWire(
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
      return BoundaryErr<
        SearchCatalogDataSearchCollectionsCollectionFiltersArgs
      >(
        targetType: 'SearchCatalogDataSearchCollectionsCollectionFiltersArgs',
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
        if (!<String>{'name', 'value'}.contains(key)) {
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
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_value = rawMap['value'];
    final String? _value = _boundaryAs<String>(
      raw_value,
      valuePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<
        SearchCatalogDataSearchCollectionsCollectionFiltersArgs
      >(
        targetType: 'SearchCatalogDataSearchCollectionsCollectionFiltersArgs',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogDataSearchCollectionsCollectionFiltersArgs>(
      SearchCatalogDataSearchCollectionsCollectionFiltersArgs.fromTrusted(
        name: _name!,
        value: _value!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchCollectionsCollectionFiltersArgs',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    map['value'] = this.value;
    return map;
  }

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs
  >
  fromJson(Map<String, dynamic> json) {
    return SearchCatalogDataSearchCollectionsCollectionFiltersArgs.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchCollectionsCollectionFiltersArgs].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      namePointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFiltersArgs,
          Object?
        >(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      valuePointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionFiltersArgs,
          Object?
        >(
          path: valuePointer,
          get: (root) => root.value,
          set: (root, value) => root.copyWith(value: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchCollectionsCollectionFiltersArgsCopyWith {
  SearchCatalogDataSearchCollectionsCollectionFiltersArgs call({
    String? name,
    String? value,
  });
}

final class _SearchCatalogDataSearchCollectionsCollectionFiltersArgsCopyWith
    implements SearchCatalogDataSearchCollectionsCollectionFiltersArgsCopyWith {
  const _SearchCatalogDataSearchCollectionsCollectionFiltersArgsCopyWith(
    this._value,
  );

  final SearchCatalogDataSearchCollectionsCollectionFiltersArgs _value;

  @override
  SearchCatalogDataSearchCollectionsCollectionFiltersArgs call({
    Object? name,
    Object? value,
  }) {
    _value;
    return SearchCatalogDataSearchCollectionsCollectionFiltersArgs.fromTrusted(
      name: name == null ? _value.name : name as String,
      value: value == null ? _value.value : value as String,
    );
  }
}

class SearchCatalogDataSearchCollectionsCollectionFiltersArgsMockData {
  SearchCatalogDataSearchCollectionsCollectionFiltersArgsMockData._();

  static SearchCatalogDataSearchCollectionsCollectionFiltersArgs single({
    int seed = 0,
    int depth = 0,
  }) {
    return SearchCatalogDataSearchCollectionsCollectionFiltersArgs.fromTrusted(
      name: 'name-${seed}',
      value: 'value-${seed}',
    );
  }

  static SearchCatalogDataSearchCollectionsCollectionFiltersArgs? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchCollectionsCollectionFiltersArgs> list({
    int count = 10,
  }) {
    return List<
      SearchCatalogDataSearchCollectionsCollectionFiltersArgs
    >.generate(count, (index) => single(seed: index));
  }
}

class SearchCatalogDataSearchCollectionsCollectionFiltersArgsWireFixtures {
  SearchCatalogDataSearchCollectionsCollectionFiltersArgsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchCollectionsCollectionFiltersArgsMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('value'));
    maps.add(Map<String, Object?>.of(base)..['value'] = 12345);
    return maps;
  }
}

final class SearchCatalogDataSearchCollectionsCollectionTranslations
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchCatalogDataSearchCollectionsCollectionTranslations.fromTrusted({
    required this.createdAt,
    required this.updatedAt,
    required this.id,
    required this.languageCode,
    required this.name,
    required this.slug,
    required this.description,
  });

  final DateTime createdAt;

  final DateTime updatedAt;

  final String id;

  final LanguageCode languageCode;

  final String name;

  final String slug;

  final String description;

  static const SearchCatalogDataSearchCollectionsCollectionTranslationsLenses
  lenses = SearchCatalogDataSearchCollectionsCollectionTranslationsLenses();

  static const ZorphyValueDescriptor<
    SearchCatalogDataSearchCollectionsCollectionTranslations
  >
  descriptor =
      _SearchCatalogDataSearchCollectionsCollectionTranslationsDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String slugPointer = '/slug';

  static const String descriptionPointer = '/description';

  SearchCatalogDataSearchCollectionsCollectionTranslationsCopyWith
  get copyWith =>
      _SearchCatalogDataSearchCollectionsCollectionTranslationsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchCatalogDataSearchCollectionsCollectionTranslations &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        this.slug == other.slug &&
        this.description == other.description;
  }

  @override
  int get hashCode => Object.hashAll([
    createdAt,
    updatedAt,
    id,
    languageCode,
    name,
    slug,
    description,
  ]);

  @override
  String toString() =>
      'SearchCatalogDataSearchCollectionsCollectionTranslations(createdAt: ${createdAt}, updatedAt: ${updatedAt}, id: ${id}, languageCode: ${languageCode}, name: ${name}, slug: ${slug}, description: ${description})';

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionTranslations
  >
  fromWire(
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
      return BoundaryErr<
        SearchCatalogDataSearchCollectionsCollectionTranslations
      >(
        targetType: 'SearchCatalogDataSearchCollectionsCollectionTranslations',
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
          'createdAt',
          'updatedAt',
          'id',
          'languageCode',
          'name',
          'slug',
          'description',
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
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode = _boundaryEnumFromWire<LanguageCode>(
      LanguageCode.values,
      raw_languageCode,
      (v) => LanguageCode.fromWire(v),
      languageCodePointer,
      violations,
      mode: mode,
    );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_slug = rawMap['slug'];
    final String? _slug = _boundaryAs<String>(
      raw_slug,
      slugPointer,
      violations,
    );
    final Object? raw_description = rawMap['description'];
    final String? _description = _boundaryAs<String>(
      raw_description,
      descriptionPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<
        SearchCatalogDataSearchCollectionsCollectionTranslations
      >(
        targetType: 'SearchCatalogDataSearchCollectionsCollectionTranslations',
        violations: violations,
      );
    }
    return BoundaryOk<SearchCatalogDataSearchCollectionsCollectionTranslations>(
      SearchCatalogDataSearchCollectionsCollectionTranslations.fromTrusted(
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        id: _id!,
        languageCode: _languageCode!,
        name: _name!,
        slug: _slug!,
        description: _description!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchCatalogDataSearchCollectionsCollectionTranslations',
      );
    }
    final map = <String, Object?>{};
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['id'] = this.id;
    map['languageCode'] = this.languageCode.toWire();
    map['name'] = this.name;
    map['slug'] = this.slug;
    map['description'] = this.description;
    return map;
  }

  static ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionTranslations
  >
  fromJson(Map<String, dynamic> json) {
    return SearchCatalogDataSearchCollectionsCollectionTranslations.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchCatalogDataSearchCollectionsCollectionTranslations].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionTranslations,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      createdAtPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionTranslations,
          Object?
        >(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionTranslations,
          Object?
        >(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      idPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionTranslations,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      languageCodePointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionTranslations,
          Object?
        >(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      namePointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionTranslations,
          Object?
        >(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      slugPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionTranslations,
          Object?
        >(
          path: slugPointer,
          get: (root) => root.slug,
          set: (root, value) => root.copyWith(slug: value as String),
        ),
      descriptionPointer =>
        ZorphyLens<
          SearchCatalogDataSearchCollectionsCollectionTranslations,
          Object?
        >(
          path: descriptionPointer,
          get: (root) => root.description,
          set: (root, value) => root.copyWith(description: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class SearchCatalogDataSearchCollectionsCollectionTranslationsCopyWith {
  SearchCatalogDataSearchCollectionsCollectionTranslations call({
    DateTime? createdAt,
    DateTime? updatedAt,
    String? id,
    LanguageCode? languageCode,
    String? name,
    String? slug,
    String? description,
  });
}

final class _SearchCatalogDataSearchCollectionsCollectionTranslationsCopyWith
    implements
        SearchCatalogDataSearchCollectionsCollectionTranslationsCopyWith {
  const _SearchCatalogDataSearchCollectionsCollectionTranslationsCopyWith(
    this._value,
  );

  final SearchCatalogDataSearchCollectionsCollectionTranslations _value;

  @override
  SearchCatalogDataSearchCollectionsCollectionTranslations call({
    Object? createdAt,
    Object? updatedAt,
    Object? id,
    Object? languageCode,
    Object? name,
    Object? slug,
    Object? description,
  }) {
    _value;
    return SearchCatalogDataSearchCollectionsCollectionTranslations.fromTrusted(
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      id: id == null ? _value.id : id as String,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      name: name == null ? _value.name : name as String,
      slug: slug == null ? _value.slug : slug as String,
      description: description == null
          ? _value.description
          : description as String,
    );
  }
}

class SearchCatalogDataSearchCollectionsCollectionTranslationsMockData {
  SearchCatalogDataSearchCollectionsCollectionTranslationsMockData._();

  static SearchCatalogDataSearchCollectionsCollectionTranslations single({
    int seed = 0,
    int depth = 0,
  }) {
    return SearchCatalogDataSearchCollectionsCollectionTranslations.fromTrusted(
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      slug: 'slug-${seed}',
      description: 'description-${seed}',
    );
  }

  static SearchCatalogDataSearchCollectionsCollectionTranslations? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchCatalogDataSearchCollectionsCollectionTranslations> list({
    int count = 10,
  }) {
    return List<
      SearchCatalogDataSearchCollectionsCollectionTranslations
    >.generate(count, (index) => single(seed: index));
  }
}

class SearchCatalogDataSearchCollectionsCollectionTranslationsWireFixtures {
  SearchCatalogDataSearchCollectionsCollectionTranslationsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchCatalogDataSearchCollectionsCollectionTranslationsMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('slug'));
    maps.add(Map<String, Object?>.of(base)..['slug'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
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

double? _boundaryDouble(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'double',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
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

/// Typed lenses over [SearchCatalogVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogVariablesLenses {
  const SearchCatalogVariablesLenses();

  ZorphyLens<SearchCatalogVariables, SearchInput> get input =>
      const ZorphyLens<SearchCatalogVariables, SearchInput>(
        path: SearchCatalogVariables.inputPointer,
        get: _getInput,
        set: _setInput,
      );

  static SearchInput _getInput(SearchCatalogVariables root) => root.input;

  static SearchCatalogVariables _setInput(
    SearchCatalogVariables root,
    SearchInput value,
  ) => root.copyWith(input: value);
}

/// Typed lenses over [SearchCatalogData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataLenses {
  const SearchCatalogDataLenses();

  ZorphyLens<SearchCatalogData, SearchCatalogDataSearch> get search =>
      const ZorphyLens<SearchCatalogData, SearchCatalogDataSearch>(
        path: SearchCatalogData.searchPointer,
        get: _getSearch,
        set: _setSearch,
      );

  static SearchCatalogDataSearch _getSearch(SearchCatalogData root) =>
      root.search;

  static SearchCatalogData _setSearch(
    SearchCatalogData root,
    SearchCatalogDataSearch value,
  ) => root.copyWith(search: value);
}

/// Typed lenses over [SearchCatalogDataSearch] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearch.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchLenses {
  const SearchCatalogDataSearchLenses();

  ZorphyLens<SearchCatalogDataSearch, List<SearchCatalogDataSearchItems>>
  get items =>
      const ZorphyLens<
        SearchCatalogDataSearch,
        List<SearchCatalogDataSearchItems>
      >(
        path: SearchCatalogDataSearch.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static List<SearchCatalogDataSearchItems> _getItems(
    SearchCatalogDataSearch root,
  ) => root.items;

  static SearchCatalogDataSearch _setItems(
    SearchCatalogDataSearch root,
    List<SearchCatalogDataSearchItems> value,
  ) => root.copyWith(items: value);

  ZorphyLens<SearchCatalogDataSearch, int> get totalItems =>
      const ZorphyLens<SearchCatalogDataSearch, int>(
        path: SearchCatalogDataSearch.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static int _getTotalItems(SearchCatalogDataSearch root) => root.totalItems;

  static SearchCatalogDataSearch _setTotalItems(
    SearchCatalogDataSearch root,
    int value,
  ) => root.copyWith(totalItems: value);

  ZorphyLens<SearchCatalogDataSearch, List<SearchCatalogDataSearchFacetValues>>
  get facetValues =>
      const ZorphyLens<
        SearchCatalogDataSearch,
        List<SearchCatalogDataSearchFacetValues>
      >(
        path: SearchCatalogDataSearch.facetValuesPointer,
        get: _getFacetValues,
        set: _setFacetValues,
      );

  static List<SearchCatalogDataSearchFacetValues> _getFacetValues(
    SearchCatalogDataSearch root,
  ) => root.facetValues;

  static SearchCatalogDataSearch _setFacetValues(
    SearchCatalogDataSearch root,
    List<SearchCatalogDataSearchFacetValues> value,
  ) => root.copyWith(facetValues: value);

  ZorphyLens<SearchCatalogDataSearch, List<SearchCatalogDataSearchCollections>>
  get collections =>
      const ZorphyLens<
        SearchCatalogDataSearch,
        List<SearchCatalogDataSearchCollections>
      >(
        path: SearchCatalogDataSearch.collectionsPointer,
        get: _getCollections,
        set: _setCollections,
      );

  static List<SearchCatalogDataSearchCollections> _getCollections(
    SearchCatalogDataSearch root,
  ) => root.collections;

  static SearchCatalogDataSearch _setCollections(
    SearchCatalogDataSearch root,
    List<SearchCatalogDataSearchCollections> value,
  ) => root.copyWith(collections: value);
}

/// Typed lenses over [SearchCatalogDataSearchItems] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchItems.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchItemsLenses {
  const SearchCatalogDataSearchItemsLenses();

  ZorphyLens<SearchCatalogDataSearchItems, String> get sku =>
      const ZorphyLens<SearchCatalogDataSearchItems, String>(
        path: SearchCatalogDataSearchItems.skuPointer,
        get: _getSku,
        set: _setSku,
      );

  static String _getSku(SearchCatalogDataSearchItems root) => root.sku;

  static SearchCatalogDataSearchItems _setSku(
    SearchCatalogDataSearchItems root,
    String value,
  ) => root.copyWith(sku: value);

  ZorphyLens<SearchCatalogDataSearchItems, String> get slug =>
      const ZorphyLens<SearchCatalogDataSearchItems, String>(
        path: SearchCatalogDataSearchItems.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static String _getSlug(SearchCatalogDataSearchItems root) => root.slug;

  static SearchCatalogDataSearchItems _setSlug(
    SearchCatalogDataSearchItems root,
    String value,
  ) => root.copyWith(slug: value);

  ZorphyLens<SearchCatalogDataSearchItems, String> get productId =>
      const ZorphyLens<SearchCatalogDataSearchItems, String>(
        path: SearchCatalogDataSearchItems.productIdPointer,
        get: _getProductId,
        set: _setProductId,
      );

  static String _getProductId(SearchCatalogDataSearchItems root) =>
      root.productId;

  static SearchCatalogDataSearchItems _setProductId(
    SearchCatalogDataSearchItems root,
    String value,
  ) => root.copyWith(productId: value);

  ZorphyLens<SearchCatalogDataSearchItems, String> get productName =>
      const ZorphyLens<SearchCatalogDataSearchItems, String>(
        path: SearchCatalogDataSearchItems.productNamePointer,
        get: _getProductName,
        set: _setProductName,
      );

  static String _getProductName(SearchCatalogDataSearchItems root) =>
      root.productName;

  static SearchCatalogDataSearchItems _setProductName(
    SearchCatalogDataSearchItems root,
    String value,
  ) => root.copyWith(productName: value);

  ZorphyLens<
    SearchCatalogDataSearchItems,
    SearchCatalogDataSearchItemsProductAsset?
  >
  get productAsset =>
      const ZorphyLens<
        SearchCatalogDataSearchItems,
        SearchCatalogDataSearchItemsProductAsset?
      >(
        path: SearchCatalogDataSearchItems.productAssetPointer,
        get: _getProductAsset,
        set: _setProductAsset,
      );

  static SearchCatalogDataSearchItemsProductAsset? _getProductAsset(
    SearchCatalogDataSearchItems root,
  ) => root.productAsset;

  static SearchCatalogDataSearchItems _setProductAsset(
    SearchCatalogDataSearchItems root,
    SearchCatalogDataSearchItemsProductAsset? value,
  ) => root.copyWith(productAsset: value);

  ZorphyLens<SearchCatalogDataSearchItems, String> get productVariantId =>
      const ZorphyLens<SearchCatalogDataSearchItems, String>(
        path: SearchCatalogDataSearchItems.productVariantIdPointer,
        get: _getProductVariantId,
        set: _setProductVariantId,
      );

  static String _getProductVariantId(SearchCatalogDataSearchItems root) =>
      root.productVariantId;

  static SearchCatalogDataSearchItems _setProductVariantId(
    SearchCatalogDataSearchItems root,
    String value,
  ) => root.copyWith(productVariantId: value);

  ZorphyLens<SearchCatalogDataSearchItems, String> get productVariantName =>
      const ZorphyLens<SearchCatalogDataSearchItems, String>(
        path: SearchCatalogDataSearchItems.productVariantNamePointer,
        get: _getProductVariantName,
        set: _setProductVariantName,
      );

  static String _getProductVariantName(SearchCatalogDataSearchItems root) =>
      root.productVariantName;

  static SearchCatalogDataSearchItems _setProductVariantName(
    SearchCatalogDataSearchItems root,
    String value,
  ) => root.copyWith(productVariantName: value);

  ZorphyLens<
    SearchCatalogDataSearchItems,
    SearchCatalogDataSearchItemsProductVariantAsset?
  >
  get productVariantAsset =>
      const ZorphyLens<
        SearchCatalogDataSearchItems,
        SearchCatalogDataSearchItemsProductVariantAsset?
      >(
        path: SearchCatalogDataSearchItems.productVariantAssetPointer,
        get: _getProductVariantAsset,
        set: _setProductVariantAsset,
      );

  static SearchCatalogDataSearchItemsProductVariantAsset?
  _getProductVariantAsset(SearchCatalogDataSearchItems root) =>
      root.productVariantAsset;

  static SearchCatalogDataSearchItems _setProductVariantAsset(
    SearchCatalogDataSearchItems root,
    SearchCatalogDataSearchItemsProductVariantAsset? value,
  ) => root.copyWith(productVariantAsset: value);

  ZorphyLens<SearchCatalogDataSearchItems, SearchResultPrice> get price =>
      const ZorphyLens<SearchCatalogDataSearchItems, SearchResultPrice>(
        path: SearchCatalogDataSearchItems.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static SearchResultPrice _getPrice(SearchCatalogDataSearchItems root) =>
      root.price;

  static SearchCatalogDataSearchItems _setPrice(
    SearchCatalogDataSearchItems root,
    SearchResultPrice value,
  ) => root.copyWith(price: value);

  ZorphyLens<SearchCatalogDataSearchItems, SearchResultPrice>
  get priceWithTax =>
      const ZorphyLens<SearchCatalogDataSearchItems, SearchResultPrice>(
        path: SearchCatalogDataSearchItems.priceWithTaxPointer,
        get: _getPriceWithTax,
        set: _setPriceWithTax,
      );

  static SearchResultPrice _getPriceWithTax(
    SearchCatalogDataSearchItems root,
  ) => root.priceWithTax;

  static SearchCatalogDataSearchItems _setPriceWithTax(
    SearchCatalogDataSearchItems root,
    SearchResultPrice value,
  ) => root.copyWith(priceWithTax: value);

  ZorphyLens<SearchCatalogDataSearchItems, CurrencyCode> get currencyCode =>
      const ZorphyLens<SearchCatalogDataSearchItems, CurrencyCode>(
        path: SearchCatalogDataSearchItems.currencyCodePointer,
        get: _getCurrencyCode,
        set: _setCurrencyCode,
      );

  static CurrencyCode _getCurrencyCode(SearchCatalogDataSearchItems root) =>
      root.currencyCode;

  static SearchCatalogDataSearchItems _setCurrencyCode(
    SearchCatalogDataSearchItems root,
    CurrencyCode value,
  ) => root.copyWith(currencyCode: value);

  ZorphyLens<SearchCatalogDataSearchItems, String> get description =>
      const ZorphyLens<SearchCatalogDataSearchItems, String>(
        path: SearchCatalogDataSearchItems.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(SearchCatalogDataSearchItems root) =>
      root.description;

  static SearchCatalogDataSearchItems _setDescription(
    SearchCatalogDataSearchItems root,
    String value,
  ) => root.copyWith(description: value);

  ZorphyLens<SearchCatalogDataSearchItems, List<String>> get facetIds =>
      const ZorphyLens<SearchCatalogDataSearchItems, List<String>>(
        path: SearchCatalogDataSearchItems.facetIdsPointer,
        get: _getFacetIds,
        set: _setFacetIds,
      );

  static List<String> _getFacetIds(SearchCatalogDataSearchItems root) =>
      root.facetIds;

  static SearchCatalogDataSearchItems _setFacetIds(
    SearchCatalogDataSearchItems root,
    List<String> value,
  ) => root.copyWith(facetIds: value);

  ZorphyLens<SearchCatalogDataSearchItems, List<String>> get facetValueIds =>
      const ZorphyLens<SearchCatalogDataSearchItems, List<String>>(
        path: SearchCatalogDataSearchItems.facetValueIdsPointer,
        get: _getFacetValueIds,
        set: _setFacetValueIds,
      );

  static List<String> _getFacetValueIds(SearchCatalogDataSearchItems root) =>
      root.facetValueIds;

  static SearchCatalogDataSearchItems _setFacetValueIds(
    SearchCatalogDataSearchItems root,
    List<String> value,
  ) => root.copyWith(facetValueIds: value);

  ZorphyLens<SearchCatalogDataSearchItems, List<String>> get collectionIds =>
      const ZorphyLens<SearchCatalogDataSearchItems, List<String>>(
        path: SearchCatalogDataSearchItems.collectionIdsPointer,
        get: _getCollectionIds,
        set: _setCollectionIds,
      );

  static List<String> _getCollectionIds(SearchCatalogDataSearchItems root) =>
      root.collectionIds;

  static SearchCatalogDataSearchItems _setCollectionIds(
    SearchCatalogDataSearchItems root,
    List<String> value,
  ) => root.copyWith(collectionIds: value);

  ZorphyLens<SearchCatalogDataSearchItems, double> get score =>
      const ZorphyLens<SearchCatalogDataSearchItems, double>(
        path: SearchCatalogDataSearchItems.scorePointer,
        get: _getScore,
        set: _setScore,
      );

  static double _getScore(SearchCatalogDataSearchItems root) => root.score;

  static SearchCatalogDataSearchItems _setScore(
    SearchCatalogDataSearchItems root,
    double value,
  ) => root.copyWith(score: value);

  ZorphyLens<SearchCatalogDataSearchItems, bool> get inStock =>
      const ZorphyLens<SearchCatalogDataSearchItems, bool>(
        path: SearchCatalogDataSearchItems.inStockPointer,
        get: _getInStock,
        set: _setInStock,
      );

  static bool _getInStock(SearchCatalogDataSearchItems root) => root.inStock;

  static SearchCatalogDataSearchItems _setInStock(
    SearchCatalogDataSearchItems root,
    bool value,
  ) => root.copyWith(inStock: value);
}

/// Typed lenses over [SearchCatalogDataSearchItemsProductAsset] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchItemsProductAsset.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchItemsProductAssetLenses {
  const SearchCatalogDataSearchItemsProductAssetLenses();

  ZorphyLens<SearchCatalogDataSearchItemsProductAsset, String> get id =>
      const ZorphyLens<SearchCatalogDataSearchItemsProductAsset, String>(
        path: SearchCatalogDataSearchItemsProductAsset.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(SearchCatalogDataSearchItemsProductAsset root) =>
      root.id;

  static SearchCatalogDataSearchItemsProductAsset _setId(
    SearchCatalogDataSearchItemsProductAsset root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<SearchCatalogDataSearchItemsProductAsset, String> get preview =>
      const ZorphyLens<SearchCatalogDataSearchItemsProductAsset, String>(
        path: SearchCatalogDataSearchItemsProductAsset.previewPointer,
        get: _getPreview,
        set: _setPreview,
      );

  static String _getPreview(SearchCatalogDataSearchItemsProductAsset root) =>
      root.preview;

  static SearchCatalogDataSearchItemsProductAsset _setPreview(
    SearchCatalogDataSearchItemsProductAsset root,
    String value,
  ) => root.copyWith(preview: value);

  ZorphyLens<
    SearchCatalogDataSearchItemsProductAsset,
    SearchCatalogDataSearchItemsProductAssetFocalPoint?
  >
  get focalPoint =>
      const ZorphyLens<
        SearchCatalogDataSearchItemsProductAsset,
        SearchCatalogDataSearchItemsProductAssetFocalPoint?
      >(
        path: SearchCatalogDataSearchItemsProductAsset.focalPointPointer,
        get: _getFocalPoint,
        set: _setFocalPoint,
      );

  static SearchCatalogDataSearchItemsProductAssetFocalPoint? _getFocalPoint(
    SearchCatalogDataSearchItemsProductAsset root,
  ) => root.focalPoint;

  static SearchCatalogDataSearchItemsProductAsset _setFocalPoint(
    SearchCatalogDataSearchItemsProductAsset root,
    SearchCatalogDataSearchItemsProductAssetFocalPoint? value,
  ) => root.copyWith(focalPoint: value);
}

/// Typed lenses over [SearchCatalogDataSearchItemsProductAssetFocalPoint] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchItemsProductAssetFocalPoint.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchItemsProductAssetFocalPointLenses {
  const SearchCatalogDataSearchItemsProductAssetFocalPointLenses();

  ZorphyLens<SearchCatalogDataSearchItemsProductAssetFocalPoint, double>
  get x =>
      const ZorphyLens<
        SearchCatalogDataSearchItemsProductAssetFocalPoint,
        double
      >(
        path: SearchCatalogDataSearchItemsProductAssetFocalPoint.xPointer,
        get: _getX,
        set: _setX,
      );

  static double _getX(
    SearchCatalogDataSearchItemsProductAssetFocalPoint root,
  ) => root.x;

  static SearchCatalogDataSearchItemsProductAssetFocalPoint _setX(
    SearchCatalogDataSearchItemsProductAssetFocalPoint root,
    double value,
  ) => root.copyWith(x: value);

  ZorphyLens<SearchCatalogDataSearchItemsProductAssetFocalPoint, double>
  get y =>
      const ZorphyLens<
        SearchCatalogDataSearchItemsProductAssetFocalPoint,
        double
      >(
        path: SearchCatalogDataSearchItemsProductAssetFocalPoint.yPointer,
        get: _getY,
        set: _setY,
      );

  static double _getY(
    SearchCatalogDataSearchItemsProductAssetFocalPoint root,
  ) => root.y;

  static SearchCatalogDataSearchItemsProductAssetFocalPoint _setY(
    SearchCatalogDataSearchItemsProductAssetFocalPoint root,
    double value,
  ) => root.copyWith(y: value);
}

/// Typed lenses over [SearchCatalogDataSearchItemsProductVariantAsset] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchItemsProductVariantAsset.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchItemsProductVariantAssetLenses {
  const SearchCatalogDataSearchItemsProductVariantAssetLenses();

  ZorphyLens<SearchCatalogDataSearchItemsProductVariantAsset, String> get id =>
      const ZorphyLens<SearchCatalogDataSearchItemsProductVariantAsset, String>(
        path: SearchCatalogDataSearchItemsProductVariantAsset.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(SearchCatalogDataSearchItemsProductVariantAsset root) =>
      root.id;

  static SearchCatalogDataSearchItemsProductVariantAsset _setId(
    SearchCatalogDataSearchItemsProductVariantAsset root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<SearchCatalogDataSearchItemsProductVariantAsset, String>
  get preview =>
      const ZorphyLens<SearchCatalogDataSearchItemsProductVariantAsset, String>(
        path: SearchCatalogDataSearchItemsProductVariantAsset.previewPointer,
        get: _getPreview,
        set: _setPreview,
      );

  static String _getPreview(
    SearchCatalogDataSearchItemsProductVariantAsset root,
  ) => root.preview;

  static SearchCatalogDataSearchItemsProductVariantAsset _setPreview(
    SearchCatalogDataSearchItemsProductVariantAsset root,
    String value,
  ) => root.copyWith(preview: value);

  ZorphyLens<
    SearchCatalogDataSearchItemsProductVariantAsset,
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint?
  >
  get focalPoint =>
      const ZorphyLens<
        SearchCatalogDataSearchItemsProductVariantAsset,
        SearchCatalogDataSearchItemsProductVariantAssetFocalPoint?
      >(
        path: SearchCatalogDataSearchItemsProductVariantAsset.focalPointPointer,
        get: _getFocalPoint,
        set: _setFocalPoint,
      );

  static SearchCatalogDataSearchItemsProductVariantAssetFocalPoint?
  _getFocalPoint(SearchCatalogDataSearchItemsProductVariantAsset root) =>
      root.focalPoint;

  static SearchCatalogDataSearchItemsProductVariantAsset _setFocalPoint(
    SearchCatalogDataSearchItemsProductVariantAsset root,
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint? value,
  ) => root.copyWith(focalPoint: value);
}

/// Typed lenses over [SearchCatalogDataSearchItemsProductVariantAssetFocalPoint] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchItemsProductVariantAssetFocalPoint.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchItemsProductVariantAssetFocalPointLenses {
  const SearchCatalogDataSearchItemsProductVariantAssetFocalPointLenses();

  ZorphyLens<SearchCatalogDataSearchItemsProductVariantAssetFocalPoint, double>
  get x =>
      const ZorphyLens<
        SearchCatalogDataSearchItemsProductVariantAssetFocalPoint,
        double
      >(
        path:
            SearchCatalogDataSearchItemsProductVariantAssetFocalPoint.xPointer,
        get: _getX,
        set: _setX,
      );

  static double _getX(
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint root,
  ) => root.x;

  static SearchCatalogDataSearchItemsProductVariantAssetFocalPoint _setX(
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint root,
    double value,
  ) => root.copyWith(x: value);

  ZorphyLens<SearchCatalogDataSearchItemsProductVariantAssetFocalPoint, double>
  get y =>
      const ZorphyLens<
        SearchCatalogDataSearchItemsProductVariantAssetFocalPoint,
        double
      >(
        path:
            SearchCatalogDataSearchItemsProductVariantAssetFocalPoint.yPointer,
        get: _getY,
        set: _setY,
      );

  static double _getY(
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint root,
  ) => root.y;

  static SearchCatalogDataSearchItemsProductVariantAssetFocalPoint _setY(
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint root,
    double value,
  ) => root.copyWith(y: value);
}

/// Typed lenses over [SearchCatalogDataSearchFacetValues] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchFacetValues.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchFacetValuesLenses {
  const SearchCatalogDataSearchFacetValuesLenses();

  ZorphyLens<
    SearchCatalogDataSearchFacetValues,
    SearchCatalogDataSearchFacetValuesFacetValue
  >
  get facetValue =>
      const ZorphyLens<
        SearchCatalogDataSearchFacetValues,
        SearchCatalogDataSearchFacetValuesFacetValue
      >(
        path: SearchCatalogDataSearchFacetValues.facetValuePointer,
        get: _getFacetValue,
        set: _setFacetValue,
      );

  static SearchCatalogDataSearchFacetValuesFacetValue _getFacetValue(
    SearchCatalogDataSearchFacetValues root,
  ) => root.facetValue;

  static SearchCatalogDataSearchFacetValues _setFacetValue(
    SearchCatalogDataSearchFacetValues root,
    SearchCatalogDataSearchFacetValuesFacetValue value,
  ) => root.copyWith(facetValue: value);

  ZorphyLens<SearchCatalogDataSearchFacetValues, int> get count =>
      const ZorphyLens<SearchCatalogDataSearchFacetValues, int>(
        path: SearchCatalogDataSearchFacetValues.countPointer,
        get: _getCount,
        set: _setCount,
      );

  static int _getCount(SearchCatalogDataSearchFacetValues root) => root.count;

  static SearchCatalogDataSearchFacetValues _setCount(
    SearchCatalogDataSearchFacetValues root,
    int value,
  ) => root.copyWith(count: value);
}

/// Typed lenses over [SearchCatalogDataSearchFacetValuesFacetValue] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchFacetValuesFacetValue.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchFacetValuesFacetValueLenses {
  const SearchCatalogDataSearchFacetValuesFacetValueLenses();

  ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, String> get id =>
      const ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, String>(
        path: SearchCatalogDataSearchFacetValuesFacetValue.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(SearchCatalogDataSearchFacetValuesFacetValue root) =>
      root.id;

  static SearchCatalogDataSearchFacetValuesFacetValue _setId(
    SearchCatalogDataSearchFacetValuesFacetValue root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, DateTime>
  get createdAt =>
      const ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, DateTime>(
        path: SearchCatalogDataSearchFacetValuesFacetValue.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    SearchCatalogDataSearchFacetValuesFacetValue root,
  ) => root.createdAt;

  static SearchCatalogDataSearchFacetValuesFacetValue _setCreatedAt(
    SearchCatalogDataSearchFacetValuesFacetValue root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, DateTime>
  get updatedAt =>
      const ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, DateTime>(
        path: SearchCatalogDataSearchFacetValuesFacetValue.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    SearchCatalogDataSearchFacetValuesFacetValue root,
  ) => root.updatedAt;

  static SearchCatalogDataSearchFacetValuesFacetValue _setUpdatedAt(
    SearchCatalogDataSearchFacetValuesFacetValue root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, LanguageCode>
  get languageCode =>
      const ZorphyLens<
        SearchCatalogDataSearchFacetValuesFacetValue,
        LanguageCode
      >(
        path: SearchCatalogDataSearchFacetValuesFacetValue.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    SearchCatalogDataSearchFacetValuesFacetValue root,
  ) => root.languageCode;

  static SearchCatalogDataSearchFacetValuesFacetValue _setLanguageCode(
    SearchCatalogDataSearchFacetValuesFacetValue root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<
    SearchCatalogDataSearchFacetValuesFacetValue,
    SearchCatalogDataSearchFacetValuesFacetValueFacet
  >
  get facet =>
      const ZorphyLens<
        SearchCatalogDataSearchFacetValuesFacetValue,
        SearchCatalogDataSearchFacetValuesFacetValueFacet
      >(
        path: SearchCatalogDataSearchFacetValuesFacetValue.facetPointer,
        get: _getFacet,
        set: _setFacet,
      );

  static SearchCatalogDataSearchFacetValuesFacetValueFacet _getFacet(
    SearchCatalogDataSearchFacetValuesFacetValue root,
  ) => root.facet;

  static SearchCatalogDataSearchFacetValuesFacetValue _setFacet(
    SearchCatalogDataSearchFacetValuesFacetValue root,
    SearchCatalogDataSearchFacetValuesFacetValueFacet value,
  ) => root.copyWith(facet: value);

  ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, String>
  get facetId =>
      const ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, String>(
        path: SearchCatalogDataSearchFacetValuesFacetValue.facetIdPointer,
        get: _getFacetId,
        set: _setFacetId,
      );

  static String _getFacetId(
    SearchCatalogDataSearchFacetValuesFacetValue root,
  ) => root.facetId;

  static SearchCatalogDataSearchFacetValuesFacetValue _setFacetId(
    SearchCatalogDataSearchFacetValuesFacetValue root,
    String value,
  ) => root.copyWith(facetId: value);

  ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, String> get name =>
      const ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, String>(
        path: SearchCatalogDataSearchFacetValuesFacetValue.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(SearchCatalogDataSearchFacetValuesFacetValue root) =>
      root.name;

  static SearchCatalogDataSearchFacetValuesFacetValue _setName(
    SearchCatalogDataSearchFacetValuesFacetValue root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, String> get code =>
      const ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValue, String>(
        path: SearchCatalogDataSearchFacetValuesFacetValue.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(SearchCatalogDataSearchFacetValuesFacetValue root) =>
      root.code;

  static SearchCatalogDataSearchFacetValuesFacetValue _setCode(
    SearchCatalogDataSearchFacetValuesFacetValue root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<
    SearchCatalogDataSearchFacetValuesFacetValue,
    List<SearchCatalogDataSearchFacetValuesFacetValueTranslations>
  >
  get translations =>
      const ZorphyLens<
        SearchCatalogDataSearchFacetValuesFacetValue,
        List<SearchCatalogDataSearchFacetValuesFacetValueTranslations>
      >(
        path: SearchCatalogDataSearchFacetValuesFacetValue.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<SearchCatalogDataSearchFacetValuesFacetValueTranslations>
  _getTranslations(SearchCatalogDataSearchFacetValuesFacetValue root) =>
      root.translations;

  static SearchCatalogDataSearchFacetValuesFacetValue _setTranslations(
    SearchCatalogDataSearchFacetValuesFacetValue root,
    List<SearchCatalogDataSearchFacetValuesFacetValueTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed lenses over [SearchCatalogDataSearchFacetValuesFacetValueFacet] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchFacetValuesFacetValueFacet.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchFacetValuesFacetValueFacetLenses {
  const SearchCatalogDataSearchFacetValuesFacetValueFacetLenses();

  ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValueFacet, String>
  get id =>
      const ZorphyLens<
        SearchCatalogDataSearchFacetValuesFacetValueFacet,
        String
      >(
        path: SearchCatalogDataSearchFacetValuesFacetValueFacet.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
  ) => root.id;

  static SearchCatalogDataSearchFacetValuesFacetValueFacet _setId(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValueFacet, DateTime>
  get createdAt =>
      const ZorphyLens<
        SearchCatalogDataSearchFacetValuesFacetValueFacet,
        DateTime
      >(
        path:
            SearchCatalogDataSearchFacetValuesFacetValueFacet.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
  ) => root.createdAt;

  static SearchCatalogDataSearchFacetValuesFacetValueFacet _setCreatedAt(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValueFacet, DateTime>
  get updatedAt =>
      const ZorphyLens<
        SearchCatalogDataSearchFacetValuesFacetValueFacet,
        DateTime
      >(
        path:
            SearchCatalogDataSearchFacetValuesFacetValueFacet.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
  ) => root.updatedAt;

  static SearchCatalogDataSearchFacetValuesFacetValueFacet _setUpdatedAt(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValueFacet, LanguageCode>
  get languageCode =>
      const ZorphyLens<
        SearchCatalogDataSearchFacetValuesFacetValueFacet,
        LanguageCode
      >(
        path: SearchCatalogDataSearchFacetValuesFacetValueFacet
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
  ) => root.languageCode;

  static SearchCatalogDataSearchFacetValuesFacetValueFacet _setLanguageCode(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValueFacet, String>
  get code =>
      const ZorphyLens<
        SearchCatalogDataSearchFacetValuesFacetValueFacet,
        String
      >(
        path: SearchCatalogDataSearchFacetValuesFacetValueFacet.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
  ) => root.code;

  static SearchCatalogDataSearchFacetValuesFacetValueFacet _setCode(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValueFacet, String>
  get name =>
      const ZorphyLens<
        SearchCatalogDataSearchFacetValuesFacetValueFacet,
        String
      >(
        path: SearchCatalogDataSearchFacetValuesFacetValueFacet.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
  ) => root.name;

  static SearchCatalogDataSearchFacetValuesFacetValueFacet _setName(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed lenses over [SearchCatalogDataSearchFacetValuesFacetValueTranslations] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchFacetValuesFacetValueTranslations.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchFacetValuesFacetValueTranslationsLenses {
  const SearchCatalogDataSearchFacetValuesFacetValueTranslationsLenses();

  ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValueTranslations, String>
  get id =>
      const ZorphyLens<
        SearchCatalogDataSearchFacetValuesFacetValueTranslations,
        String
      >(
        path:
            SearchCatalogDataSearchFacetValuesFacetValueTranslations.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
  ) => root.id;

  static SearchCatalogDataSearchFacetValuesFacetValueTranslations _setId(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<
    SearchCatalogDataSearchFacetValuesFacetValueTranslations,
    LanguageCode
  >
  get languageCode =>
      const ZorphyLens<
        SearchCatalogDataSearchFacetValuesFacetValueTranslations,
        LanguageCode
      >(
        path: SearchCatalogDataSearchFacetValuesFacetValueTranslations
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
  ) => root.languageCode;

  static SearchCatalogDataSearchFacetValuesFacetValueTranslations
  _setLanguageCode(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValueTranslations, String>
  get name =>
      const ZorphyLens<
        SearchCatalogDataSearchFacetValuesFacetValueTranslations,
        String
      >(
        path: SearchCatalogDataSearchFacetValuesFacetValueTranslations
            .namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
  ) => root.name;

  static SearchCatalogDataSearchFacetValuesFacetValueTranslations _setName(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValueTranslations, DateTime>
  get createdAt =>
      const ZorphyLens<
        SearchCatalogDataSearchFacetValuesFacetValueTranslations,
        DateTime
      >(
        path: SearchCatalogDataSearchFacetValuesFacetValueTranslations
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
  ) => root.createdAt;

  static SearchCatalogDataSearchFacetValuesFacetValueTranslations _setCreatedAt(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<SearchCatalogDataSearchFacetValuesFacetValueTranslations, DateTime>
  get updatedAt =>
      const ZorphyLens<
        SearchCatalogDataSearchFacetValuesFacetValueTranslations,
        DateTime
      >(
        path: SearchCatalogDataSearchFacetValuesFacetValueTranslations
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
  ) => root.updatedAt;

  static SearchCatalogDataSearchFacetValuesFacetValueTranslations _setUpdatedAt(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed lenses over [SearchCatalogDataSearchCollections] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchCollections.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchCollectionsLenses {
  const SearchCatalogDataSearchCollectionsLenses();

  ZorphyLens<
    SearchCatalogDataSearchCollections,
    SearchCatalogDataSearchCollectionsCollection
  >
  get collection =>
      const ZorphyLens<
        SearchCatalogDataSearchCollections,
        SearchCatalogDataSearchCollectionsCollection
      >(
        path: SearchCatalogDataSearchCollections.collectionPointer,
        get: _getCollection,
        set: _setCollection,
      );

  static SearchCatalogDataSearchCollectionsCollection _getCollection(
    SearchCatalogDataSearchCollections root,
  ) => root.collection;

  static SearchCatalogDataSearchCollections _setCollection(
    SearchCatalogDataSearchCollections root,
    SearchCatalogDataSearchCollectionsCollection value,
  ) => root.copyWith(collection: value);

  ZorphyLens<SearchCatalogDataSearchCollections, int> get count =>
      const ZorphyLens<SearchCatalogDataSearchCollections, int>(
        path: SearchCatalogDataSearchCollections.countPointer,
        get: _getCount,
        set: _setCount,
      );

  static int _getCount(SearchCatalogDataSearchCollections root) => root.count;

  static SearchCatalogDataSearchCollections _setCount(
    SearchCatalogDataSearchCollections root,
    int value,
  ) => root.copyWith(count: value);
}

/// Typed lenses over [SearchCatalogDataSearchCollectionsCollection] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchCollectionsCollection.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchCollectionsCollectionLenses {
  const SearchCatalogDataSearchCollectionsCollectionLenses();

  ZorphyLens<SearchCatalogDataSearchCollectionsCollection, String> get id =>
      const ZorphyLens<SearchCatalogDataSearchCollectionsCollection, String>(
        path: SearchCatalogDataSearchCollectionsCollection.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(SearchCatalogDataSearchCollectionsCollection root) =>
      root.id;

  static SearchCatalogDataSearchCollectionsCollection _setId(
    SearchCatalogDataSearchCollectionsCollection root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollection, DateTime>
  get createdAt =>
      const ZorphyLens<SearchCatalogDataSearchCollectionsCollection, DateTime>(
        path: SearchCatalogDataSearchCollectionsCollection.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    SearchCatalogDataSearchCollectionsCollection root,
  ) => root.createdAt;

  static SearchCatalogDataSearchCollectionsCollection _setCreatedAt(
    SearchCatalogDataSearchCollectionsCollection root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollection, DateTime>
  get updatedAt =>
      const ZorphyLens<SearchCatalogDataSearchCollectionsCollection, DateTime>(
        path: SearchCatalogDataSearchCollectionsCollection.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    SearchCatalogDataSearchCollectionsCollection root,
  ) => root.updatedAt;

  static SearchCatalogDataSearchCollectionsCollection _setUpdatedAt(
    SearchCatalogDataSearchCollectionsCollection root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollection, LanguageCode?>
  get languageCode =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollection,
        LanguageCode?
      >(
        path: SearchCatalogDataSearchCollectionsCollection.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode? _getLanguageCode(
    SearchCatalogDataSearchCollectionsCollection root,
  ) => root.languageCode;

  static SearchCatalogDataSearchCollectionsCollection _setLanguageCode(
    SearchCatalogDataSearchCollectionsCollection root,
    LanguageCode? value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollection, String> get name =>
      const ZorphyLens<SearchCatalogDataSearchCollectionsCollection, String>(
        path: SearchCatalogDataSearchCollectionsCollection.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(SearchCatalogDataSearchCollectionsCollection root) =>
      root.name;

  static SearchCatalogDataSearchCollectionsCollection _setName(
    SearchCatalogDataSearchCollectionsCollection root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollection, String> get slug =>
      const ZorphyLens<SearchCatalogDataSearchCollectionsCollection, String>(
        path: SearchCatalogDataSearchCollectionsCollection.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static String _getSlug(SearchCatalogDataSearchCollectionsCollection root) =>
      root.slug;

  static SearchCatalogDataSearchCollectionsCollection _setSlug(
    SearchCatalogDataSearchCollectionsCollection root,
    String value,
  ) => root.copyWith(slug: value);

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollection,
    List<SearchCatalogDataSearchCollectionsCollectionBreadcrumbs>
  >
  get breadcrumbs =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollection,
        List<SearchCatalogDataSearchCollectionsCollectionBreadcrumbs>
      >(
        path: SearchCatalogDataSearchCollectionsCollection.breadcrumbsPointer,
        get: _getBreadcrumbs,
        set: _setBreadcrumbs,
      );

  static List<SearchCatalogDataSearchCollectionsCollectionBreadcrumbs>
  _getBreadcrumbs(SearchCatalogDataSearchCollectionsCollection root) =>
      root.breadcrumbs;

  static SearchCatalogDataSearchCollectionsCollection _setBreadcrumbs(
    SearchCatalogDataSearchCollectionsCollection root,
    List<SearchCatalogDataSearchCollectionsCollectionBreadcrumbs> value,
  ) => root.copyWith(breadcrumbs: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollection, int> get position =>
      const ZorphyLens<SearchCatalogDataSearchCollectionsCollection, int>(
        path: SearchCatalogDataSearchCollectionsCollection.positionPointer,
        get: _getPosition,
        set: _setPosition,
      );

  static int _getPosition(SearchCatalogDataSearchCollectionsCollection root) =>
      root.position;

  static SearchCatalogDataSearchCollectionsCollection _setPosition(
    SearchCatalogDataSearchCollectionsCollection root,
    int value,
  ) => root.copyWith(position: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollection, String>
  get description =>
      const ZorphyLens<SearchCatalogDataSearchCollectionsCollection, String>(
        path: SearchCatalogDataSearchCollectionsCollection.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(
    SearchCatalogDataSearchCollectionsCollection root,
  ) => root.description;

  static SearchCatalogDataSearchCollectionsCollection _setDescription(
    SearchCatalogDataSearchCollectionsCollection root,
    String value,
  ) => root.copyWith(description: value);

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollection,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset?
  >
  get featuredAsset =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollection,
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset?
      >(
        path: SearchCatalogDataSearchCollectionsCollection.featuredAssetPointer,
        get: _getFeaturedAsset,
        set: _setFeaturedAsset,
      );

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset?
  _getFeaturedAsset(SearchCatalogDataSearchCollectionsCollection root) =>
      root.featuredAsset;

  static SearchCatalogDataSearchCollectionsCollection _setFeaturedAsset(
    SearchCatalogDataSearchCollectionsCollection root,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset? value,
  ) => root.copyWith(featuredAsset: value);

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollection,
    List<SearchCatalogDataSearchCollectionsCollectionAssets>
  >
  get assets =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollection,
        List<SearchCatalogDataSearchCollectionsCollectionAssets>
      >(
        path: SearchCatalogDataSearchCollectionsCollection.assetsPointer,
        get: _getAssets,
        set: _setAssets,
      );

  static List<SearchCatalogDataSearchCollectionsCollectionAssets> _getAssets(
    SearchCatalogDataSearchCollectionsCollection root,
  ) => root.assets;

  static SearchCatalogDataSearchCollectionsCollection _setAssets(
    SearchCatalogDataSearchCollectionsCollection root,
    List<SearchCatalogDataSearchCollectionsCollectionAssets> value,
  ) => root.copyWith(assets: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollection, String>
  get parentId =>
      const ZorphyLens<SearchCatalogDataSearchCollectionsCollection, String>(
        path: SearchCatalogDataSearchCollectionsCollection.parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static String _getParentId(
    SearchCatalogDataSearchCollectionsCollection root,
  ) => root.parentId;

  static SearchCatalogDataSearchCollectionsCollection _setParentId(
    SearchCatalogDataSearchCollectionsCollection root,
    String value,
  ) => root.copyWith(parentId: value);

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollection,
    List<SearchCatalogDataSearchCollectionsCollectionFilters>
  >
  get filters =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollection,
        List<SearchCatalogDataSearchCollectionsCollectionFilters>
      >(
        path: SearchCatalogDataSearchCollectionsCollection.filtersPointer,
        get: _getFilters,
        set: _setFilters,
      );

  static List<SearchCatalogDataSearchCollectionsCollectionFilters> _getFilters(
    SearchCatalogDataSearchCollectionsCollection root,
  ) => root.filters;

  static SearchCatalogDataSearchCollectionsCollection _setFilters(
    SearchCatalogDataSearchCollectionsCollection root,
    List<SearchCatalogDataSearchCollectionsCollectionFilters> value,
  ) => root.copyWith(filters: value);

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollection,
    List<SearchCatalogDataSearchCollectionsCollectionTranslations>
  >
  get translations =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollection,
        List<SearchCatalogDataSearchCollectionsCollectionTranslations>
      >(
        path: SearchCatalogDataSearchCollectionsCollection.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<SearchCatalogDataSearchCollectionsCollectionTranslations>
  _getTranslations(SearchCatalogDataSearchCollectionsCollection root) =>
      root.translations;

  static SearchCatalogDataSearchCollectionsCollection _setTranslations(
    SearchCatalogDataSearchCollectionsCollection root,
    List<SearchCatalogDataSearchCollectionsCollectionTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed lenses over [SearchCatalogDataSearchCollectionsCollectionBreadcrumbs] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchCollectionsCollectionBreadcrumbsLenses {
  const SearchCatalogDataSearchCollectionsCollectionBreadcrumbsLenses();

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionBreadcrumbs, String>
  get id =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
        String
      >(
        path: SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs root,
  ) => root.id;

  static SearchCatalogDataSearchCollectionsCollectionBreadcrumbs _setId(
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionBreadcrumbs, String>
  get name =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
        String
      >(
        path:
            SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs root,
  ) => root.name;

  static SearchCatalogDataSearchCollectionsCollectionBreadcrumbs _setName(
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionBreadcrumbs, String>
  get slug =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
        String
      >(
        path:
            SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static String _getSlug(
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs root,
  ) => root.slug;

  static SearchCatalogDataSearchCollectionsCollectionBreadcrumbs _setSlug(
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs root,
    String value,
  ) => root.copyWith(slug: value);
}

/// Typed lenses over [SearchCatalogDataSearchCollectionsCollectionFeaturedAsset] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchCollectionsCollectionFeaturedAssetLenses {
  const SearchCatalogDataSearchCollectionsCollectionFeaturedAssetLenses();

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    DateTime
  >
  get createdAt =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        DateTime
      >(
        path: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.createdAt;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
  _setCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    DateTime
  >
  get updatedAt =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        DateTime
      >(
        path: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.updatedAt;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
  _setUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionFeaturedAsset, String>
  get id =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        String
      >(
        path:
            SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.id;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setId(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionFeaturedAsset, String>
  get name =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        String
      >(
        path: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.name;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setName(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    AssetType
  >
  get type =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        AssetType
      >(
        path: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .typePointer,
        get: _getType,
        set: _setType,
      );

  static AssetType _getType(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.type;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setType(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    AssetType value,
  ) => root.copyWith(type: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionFeaturedAsset, int>
  get fileSize =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        int
      >(
        path: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .fileSizePointer,
        get: _getFileSize,
        set: _setFileSize,
      );

  static int _getFileSize(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.fileSize;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setFileSize(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    int value,
  ) => root.copyWith(fileSize: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionFeaturedAsset, String>
  get mimeType =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        String
      >(
        path: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .mimeTypePointer,
        get: _getMimeType,
        set: _setMimeType,
      );

  static String _getMimeType(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.mimeType;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setMimeType(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    String value,
  ) => root.copyWith(mimeType: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionFeaturedAsset, int>
  get width =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        int
      >(
        path: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .widthPointer,
        get: _getWidth,
        set: _setWidth,
      );

  static int _getWidth(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.width;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setWidth(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    int value,
  ) => root.copyWith(width: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionFeaturedAsset, int>
  get height =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        int
      >(
        path: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .heightPointer,
        get: _getHeight,
        set: _setHeight,
      );

  static int _getHeight(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.height;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setHeight(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    int value,
  ) => root.copyWith(height: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionFeaturedAsset, String>
  get source =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        String
      >(
        path: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .sourcePointer,
        get: _getSource,
        set: _setSource,
      );

  static String _getSource(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.source;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setSource(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    String value,
  ) => root.copyWith(source: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionFeaturedAsset, String>
  get preview =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        String
      >(
        path: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .previewPointer,
        get: _getPreview,
        set: _setPreview,
      );

  static String _getPreview(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.preview;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setPreview(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    String value,
  ) => root.copyWith(preview: value);

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint?
  >
  get focalPoint =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint?
      >(
        path: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .focalPointPointer,
        get: _getFocalPoint,
        set: _setFocalPoint,
      );

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint?
  _getFocalPoint(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.focalPoint;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
  _setFocalPoint(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint? value,
  ) => root.copyWith(focalPoint: value);

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    List<SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags>
  >
  get tags =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        List<SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags>
      >(
        path: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .tagsPointer,
        get: _getTags,
        set: _setTags,
      );

  static List<SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags>
  _getTags(SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root) =>
      root.tags;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setTags(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    List<SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags> value,
  ) => root.copyWith(tags: value);
}

/// Typed lenses over [SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointLenses {
  const SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointLenses();

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
    double
  >
  get x =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
        double
      >(
        path:
            SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
                .xPointer,
        get: _getX,
        set: _setX,
      );

  static double _getX(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint root,
  ) => root.x;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
  _setX(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint root,
    double value,
  ) => root.copyWith(x: value);

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
    double
  >
  get y =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
        double
      >(
        path:
            SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
                .yPointer,
        get: _getY,
        set: _setY,
      );

  static double _getY(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint root,
  ) => root.y;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
  _setY(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint root,
    double value,
  ) => root.copyWith(y: value);
}

/// Typed lenses over [SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsLenses {
  const SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsLenses();

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
    String
  >
  get id =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
        String
      >(
        path: SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
            .idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags root,
  ) => root.id;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags _setId(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
    String
  >
  get value =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
        String
      >(
        path: SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
            .valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static String _getValue(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags root,
  ) => root.value;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
  _setValue(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags root,
    String value,
  ) => root.copyWith(value: value);

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
    DateTime
  >
  get createdAt =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
        DateTime
      >(
        path: SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags root,
  ) => root.createdAt;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
  _setCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
    DateTime
  >
  get updatedAt =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
        DateTime
      >(
        path: SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags root,
  ) => root.updatedAt;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
  _setUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed lenses over [SearchCatalogDataSearchCollectionsCollectionAssets] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchCollectionsCollectionAssets.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchCollectionsCollectionAssetsLenses {
  const SearchCatalogDataSearchCollectionsCollectionAssetsLenses();

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, DateTime>
  get createdAt =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        DateTime
      >(
        path:
            SearchCatalogDataSearchCollectionsCollectionAssets.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.createdAt;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, DateTime>
  get updatedAt =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        DateTime
      >(
        path:
            SearchCatalogDataSearchCollectionsCollectionAssets.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.updatedAt;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, String>
  get id =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        String
      >(
        path: SearchCatalogDataSearchCollectionsCollectionAssets.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.id;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setId(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, String>
  get name =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        String
      >(
        path: SearchCatalogDataSearchCollectionsCollectionAssets.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.name;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setName(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, AssetType>
  get type =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        AssetType
      >(
        path: SearchCatalogDataSearchCollectionsCollectionAssets.typePointer,
        get: _getType,
        set: _setType,
      );

  static AssetType _getType(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.type;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setType(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    AssetType value,
  ) => root.copyWith(type: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, int>
  get fileSize =>
      const ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, int>(
        path:
            SearchCatalogDataSearchCollectionsCollectionAssets.fileSizePointer,
        get: _getFileSize,
        set: _setFileSize,
      );

  static int _getFileSize(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.fileSize;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setFileSize(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    int value,
  ) => root.copyWith(fileSize: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, String>
  get mimeType =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        String
      >(
        path:
            SearchCatalogDataSearchCollectionsCollectionAssets.mimeTypePointer,
        get: _getMimeType,
        set: _setMimeType,
      );

  static String _getMimeType(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.mimeType;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setMimeType(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    String value,
  ) => root.copyWith(mimeType: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, int>
  get width =>
      const ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, int>(
        path: SearchCatalogDataSearchCollectionsCollectionAssets.widthPointer,
        get: _getWidth,
        set: _setWidth,
      );

  static int _getWidth(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.width;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setWidth(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    int value,
  ) => root.copyWith(width: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, int>
  get height =>
      const ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, int>(
        path: SearchCatalogDataSearchCollectionsCollectionAssets.heightPointer,
        get: _getHeight,
        set: _setHeight,
      );

  static int _getHeight(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.height;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setHeight(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    int value,
  ) => root.copyWith(height: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, String>
  get source =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        String
      >(
        path: SearchCatalogDataSearchCollectionsCollectionAssets.sourcePointer,
        get: _getSource,
        set: _setSource,
      );

  static String _getSource(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.source;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setSource(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    String value,
  ) => root.copyWith(source: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssets, String>
  get preview =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        String
      >(
        path: SearchCatalogDataSearchCollectionsCollectionAssets.previewPointer,
        get: _getPreview,
        set: _setPreview,
      );

  static String _getPreview(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.preview;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setPreview(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    String value,
  ) => root.copyWith(preview: value);

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionAssets,
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint?
  >
  get focalPoint =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint?
      >(
        path: SearchCatalogDataSearchCollectionsCollectionAssets
            .focalPointPointer,
        get: _getFocalPoint,
        set: _setFocalPoint,
      );

  static SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint?
  _getFocalPoint(SearchCatalogDataSearchCollectionsCollectionAssets root) =>
      root.focalPoint;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setFocalPoint(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint? value,
  ) => root.copyWith(focalPoint: value);

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionAssets,
    List<SearchCatalogDataSearchCollectionsCollectionAssetsTags>
  >
  get tags =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        List<SearchCatalogDataSearchCollectionsCollectionAssetsTags>
      >(
        path: SearchCatalogDataSearchCollectionsCollectionAssets.tagsPointer,
        get: _getTags,
        set: _setTags,
      );

  static List<SearchCatalogDataSearchCollectionsCollectionAssetsTags> _getTags(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.tags;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setTags(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    List<SearchCatalogDataSearchCollectionsCollectionAssetsTags> value,
  ) => root.copyWith(tags: value);
}

/// Typed lenses over [SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointLenses {
  const SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointLenses();

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
    double
  >
  get x =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
        double
      >(
        path: SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint
            .xPointer,
        get: _getX,
        set: _setX,
      );

  static double _getX(
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint root,
  ) => root.x;

  static SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint _setX(
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint root,
    double value,
  ) => root.copyWith(x: value);

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
    double
  >
  get y =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
        double
      >(
        path: SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint
            .yPointer,
        get: _getY,
        set: _setY,
      );

  static double _getY(
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint root,
  ) => root.y;

  static SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint _setY(
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint root,
    double value,
  ) => root.copyWith(y: value);
}

/// Typed lenses over [SearchCatalogDataSearchCollectionsCollectionAssetsTags] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchCollectionsCollectionAssetsTags.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchCollectionsCollectionAssetsTagsLenses {
  const SearchCatalogDataSearchCollectionsCollectionAssetsTagsLenses();

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssetsTags, String>
  get id =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionAssetsTags,
        String
      >(
        path: SearchCatalogDataSearchCollectionsCollectionAssetsTags.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    SearchCatalogDataSearchCollectionsCollectionAssetsTags root,
  ) => root.id;

  static SearchCatalogDataSearchCollectionsCollectionAssetsTags _setId(
    SearchCatalogDataSearchCollectionsCollectionAssetsTags root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssetsTags, String>
  get value =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionAssetsTags,
        String
      >(
        path:
            SearchCatalogDataSearchCollectionsCollectionAssetsTags.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static String _getValue(
    SearchCatalogDataSearchCollectionsCollectionAssetsTags root,
  ) => root.value;

  static SearchCatalogDataSearchCollectionsCollectionAssetsTags _setValue(
    SearchCatalogDataSearchCollectionsCollectionAssetsTags root,
    String value,
  ) => root.copyWith(value: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssetsTags, DateTime>
  get createdAt =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionAssetsTags,
        DateTime
      >(
        path: SearchCatalogDataSearchCollectionsCollectionAssetsTags
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionAssetsTags root,
  ) => root.createdAt;

  static SearchCatalogDataSearchCollectionsCollectionAssetsTags _setCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionAssetsTags root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionAssetsTags, DateTime>
  get updatedAt =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionAssetsTags,
        DateTime
      >(
        path: SearchCatalogDataSearchCollectionsCollectionAssetsTags
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionAssetsTags root,
  ) => root.updatedAt;

  static SearchCatalogDataSearchCollectionsCollectionAssetsTags _setUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionAssetsTags root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed lenses over [SearchCatalogDataSearchCollectionsCollectionFilters] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchCollectionsCollectionFilters.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchCollectionsCollectionFiltersLenses {
  const SearchCatalogDataSearchCollectionsCollectionFiltersLenses();

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionFilters, String>
  get code =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFilters,
        String
      >(
        path: SearchCatalogDataSearchCollectionsCollectionFilters.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(
    SearchCatalogDataSearchCollectionsCollectionFilters root,
  ) => root.code;

  static SearchCatalogDataSearchCollectionsCollectionFilters _setCode(
    SearchCatalogDataSearchCollectionsCollectionFilters root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionFilters,
    List<SearchCatalogDataSearchCollectionsCollectionFiltersArgs>
  >
  get args =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFilters,
        List<SearchCatalogDataSearchCollectionsCollectionFiltersArgs>
      >(
        path: SearchCatalogDataSearchCollectionsCollectionFilters.argsPointer,
        get: _getArgs,
        set: _setArgs,
      );

  static List<SearchCatalogDataSearchCollectionsCollectionFiltersArgs> _getArgs(
    SearchCatalogDataSearchCollectionsCollectionFilters root,
  ) => root.args;

  static SearchCatalogDataSearchCollectionsCollectionFilters _setArgs(
    SearchCatalogDataSearchCollectionsCollectionFilters root,
    List<SearchCatalogDataSearchCollectionsCollectionFiltersArgs> value,
  ) => root.copyWith(args: value);
}

/// Typed lenses over [SearchCatalogDataSearchCollectionsCollectionFiltersArgs] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchCollectionsCollectionFiltersArgs.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchCollectionsCollectionFiltersArgsLenses {
  const SearchCatalogDataSearchCollectionsCollectionFiltersArgsLenses();

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionFiltersArgs, String>
  get name =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFiltersArgs,
        String
      >(
        path:
            SearchCatalogDataSearchCollectionsCollectionFiltersArgs.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs root,
  ) => root.name;

  static SearchCatalogDataSearchCollectionsCollectionFiltersArgs _setName(
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionFiltersArgs, String>
  get value =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionFiltersArgs,
        String
      >(
        path: SearchCatalogDataSearchCollectionsCollectionFiltersArgs
            .valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static String _getValue(
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs root,
  ) => root.value;

  static SearchCatalogDataSearchCollectionsCollectionFiltersArgs _setValue(
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs root,
    String value,
  ) => root.copyWith(value: value);
}

/// Typed lenses over [SearchCatalogDataSearchCollectionsCollectionTranslations] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchCatalogDataSearchCollectionsCollectionTranslations.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchCatalogDataSearchCollectionsCollectionTranslationsLenses {
  const SearchCatalogDataSearchCollectionsCollectionTranslationsLenses();

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionTranslations, DateTime>
  get createdAt =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        DateTime
      >(
        path: SearchCatalogDataSearchCollectionsCollectionTranslations
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
  ) => root.createdAt;

  static SearchCatalogDataSearchCollectionsCollectionTranslations _setCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionTranslations, DateTime>
  get updatedAt =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        DateTime
      >(
        path: SearchCatalogDataSearchCollectionsCollectionTranslations
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
  ) => root.updatedAt;

  static SearchCatalogDataSearchCollectionsCollectionTranslations _setUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionTranslations, String>
  get id =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        String
      >(
        path:
            SearchCatalogDataSearchCollectionsCollectionTranslations.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
  ) => root.id;

  static SearchCatalogDataSearchCollectionsCollectionTranslations _setId(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<
    SearchCatalogDataSearchCollectionsCollectionTranslations,
    LanguageCode
  >
  get languageCode =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        LanguageCode
      >(
        path: SearchCatalogDataSearchCollectionsCollectionTranslations
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
  ) => root.languageCode;

  static SearchCatalogDataSearchCollectionsCollectionTranslations
  _setLanguageCode(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionTranslations, String>
  get name =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        String
      >(
        path: SearchCatalogDataSearchCollectionsCollectionTranslations
            .namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
  ) => root.name;

  static SearchCatalogDataSearchCollectionsCollectionTranslations _setName(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionTranslations, String>
  get slug =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        String
      >(
        path: SearchCatalogDataSearchCollectionsCollectionTranslations
            .slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static String _getSlug(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
  ) => root.slug;

  static SearchCatalogDataSearchCollectionsCollectionTranslations _setSlug(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
    String value,
  ) => root.copyWith(slug: value);

  ZorphyLens<SearchCatalogDataSearchCollectionsCollectionTranslations, String>
  get description =>
      const ZorphyLens<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        String
      >(
        path: SearchCatalogDataSearchCollectionsCollectionTranslations
            .descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
  ) => root.description;

  static SearchCatalogDataSearchCollectionsCollectionTranslations
  _setDescription(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
    String value,
  ) => root.copyWith(description: value);
}

/// Typed field descriptors over [SearchCatalogVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogVariablesFields.all`.
abstract final class SearchCatalogVariablesFields {
  static const ZorphyField<SearchCatalogVariables, SearchInput> input =
      ZorphyField<SearchCatalogVariables, SearchInput>(
        name: 'input',
        jsonKey: 'input',
        pointer: SearchCatalogVariables.inputPointer,
        get: _getInput,
        set: _setInput,
      );

  static final List<ZorphyField<SearchCatalogVariables, Object?>> all =
      List.unmodifiable([input.asObject]);

  static SearchInput _getInput(SearchCatalogVariables root) => root.input;

  static SearchCatalogVariables _setInput(
    SearchCatalogVariables root,
    SearchInput value,
  ) => root.copyWith(input: value);
}

/// Typed field descriptors over [SearchCatalogData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataFields.all`.
abstract final class SearchCatalogDataFields {
  static const ZorphyField<SearchCatalogData, SearchCatalogDataSearch> search =
      ZorphyField<SearchCatalogData, SearchCatalogDataSearch>(
        name: 'search',
        jsonKey: 'search',
        pointer: SearchCatalogData.searchPointer,
        get: _getSearch,
        set: _setSearch,
      );

  static final List<ZorphyField<SearchCatalogData, Object?>> all =
      List.unmodifiable([search.asObject]);

  static SearchCatalogDataSearch _getSearch(SearchCatalogData root) =>
      root.search;

  static SearchCatalogData _setSearch(
    SearchCatalogData root,
    SearchCatalogDataSearch value,
  ) => root.copyWith(search: value);
}

/// Typed field descriptors over [SearchCatalogDataSearch] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchFields.all`.
abstract final class SearchCatalogDataSearchFields {
  static const ZorphyField<
    SearchCatalogDataSearch,
    List<SearchCatalogDataSearchItems>
  >
  items =
      ZorphyField<SearchCatalogDataSearch, List<SearchCatalogDataSearchItems>>(
        name: 'items',
        jsonKey: 'items',
        pointer: SearchCatalogDataSearch.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static const ZorphyField<SearchCatalogDataSearch, int> totalItems =
      ZorphyField<SearchCatalogDataSearch, int>(
        name: 'totalItems',
        jsonKey: 'totalItems',
        pointer: SearchCatalogDataSearch.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static const ZorphyField<
    SearchCatalogDataSearch,
    List<SearchCatalogDataSearchFacetValues>
  >
  facetValues =
      ZorphyField<
        SearchCatalogDataSearch,
        List<SearchCatalogDataSearchFacetValues>
      >(
        name: 'facetValues',
        jsonKey: 'facetValues',
        pointer: SearchCatalogDataSearch.facetValuesPointer,
        get: _getFacetValues,
        set: _setFacetValues,
      );

  static const ZorphyField<
    SearchCatalogDataSearch,
    List<SearchCatalogDataSearchCollections>
  >
  collections =
      ZorphyField<
        SearchCatalogDataSearch,
        List<SearchCatalogDataSearchCollections>
      >(
        name: 'collections',
        jsonKey: 'collections',
        pointer: SearchCatalogDataSearch.collectionsPointer,
        get: _getCollections,
        set: _setCollections,
      );

  static final List<ZorphyField<SearchCatalogDataSearch, Object?>> all =
      List.unmodifiable([
        items.asObject,
        totalItems.asObject,
        facetValues.asObject,
        collections.asObject,
      ]);

  static List<SearchCatalogDataSearchItems> _getItems(
    SearchCatalogDataSearch root,
  ) => root.items;

  static SearchCatalogDataSearch _setItems(
    SearchCatalogDataSearch root,
    List<SearchCatalogDataSearchItems> value,
  ) => root.copyWith(items: value);

  static int _getTotalItems(SearchCatalogDataSearch root) => root.totalItems;

  static SearchCatalogDataSearch _setTotalItems(
    SearchCatalogDataSearch root,
    int value,
  ) => root.copyWith(totalItems: value);

  static List<SearchCatalogDataSearchFacetValues> _getFacetValues(
    SearchCatalogDataSearch root,
  ) => root.facetValues;

  static SearchCatalogDataSearch _setFacetValues(
    SearchCatalogDataSearch root,
    List<SearchCatalogDataSearchFacetValues> value,
  ) => root.copyWith(facetValues: value);

  static List<SearchCatalogDataSearchCollections> _getCollections(
    SearchCatalogDataSearch root,
  ) => root.collections;

  static SearchCatalogDataSearch _setCollections(
    SearchCatalogDataSearch root,
    List<SearchCatalogDataSearchCollections> value,
  ) => root.copyWith(collections: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchItems] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchItemsFields.all`.
abstract final class SearchCatalogDataSearchItemsFields {
  static const ZorphyField<SearchCatalogDataSearchItems, String> sku =
      ZorphyField<SearchCatalogDataSearchItems, String>(
        name: 'sku',
        jsonKey: 'sku',
        pointer: SearchCatalogDataSearchItems.skuPointer,
        get: _getSku,
        set: _setSku,
      );

  static const ZorphyField<SearchCatalogDataSearchItems, String> slug =
      ZorphyField<SearchCatalogDataSearchItems, String>(
        name: 'slug',
        jsonKey: 'slug',
        pointer: SearchCatalogDataSearchItems.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static const ZorphyField<SearchCatalogDataSearchItems, String> productId =
      ZorphyField<SearchCatalogDataSearchItems, String>(
        name: 'productId',
        jsonKey: 'productId',
        pointer: SearchCatalogDataSearchItems.productIdPointer,
        get: _getProductId,
        set: _setProductId,
      );

  static const ZorphyField<SearchCatalogDataSearchItems, String> productName =
      ZorphyField<SearchCatalogDataSearchItems, String>(
        name: 'productName',
        jsonKey: 'productName',
        pointer: SearchCatalogDataSearchItems.productNamePointer,
        get: _getProductName,
        set: _setProductName,
      );

  static const ZorphyField<
    SearchCatalogDataSearchItems,
    SearchCatalogDataSearchItemsProductAsset?
  >
  productAsset =
      ZorphyField<
        SearchCatalogDataSearchItems,
        SearchCatalogDataSearchItemsProductAsset?
      >(
        name: 'productAsset',
        jsonKey: 'productAsset',
        pointer: SearchCatalogDataSearchItems.productAssetPointer,
        get: _getProductAsset,
        set: _setProductAsset,
      );

  static const ZorphyField<SearchCatalogDataSearchItems, String>
  productVariantId = ZorphyField<SearchCatalogDataSearchItems, String>(
    name: 'productVariantId',
    jsonKey: 'productVariantId',
    pointer: SearchCatalogDataSearchItems.productVariantIdPointer,
    get: _getProductVariantId,
    set: _setProductVariantId,
  );

  static const ZorphyField<SearchCatalogDataSearchItems, String>
  productVariantName = ZorphyField<SearchCatalogDataSearchItems, String>(
    name: 'productVariantName',
    jsonKey: 'productVariantName',
    pointer: SearchCatalogDataSearchItems.productVariantNamePointer,
    get: _getProductVariantName,
    set: _setProductVariantName,
  );

  static const ZorphyField<
    SearchCatalogDataSearchItems,
    SearchCatalogDataSearchItemsProductVariantAsset?
  >
  productVariantAsset =
      ZorphyField<
        SearchCatalogDataSearchItems,
        SearchCatalogDataSearchItemsProductVariantAsset?
      >(
        name: 'productVariantAsset',
        jsonKey: 'productVariantAsset',
        pointer: SearchCatalogDataSearchItems.productVariantAssetPointer,
        get: _getProductVariantAsset,
        set: _setProductVariantAsset,
      );

  static const ZorphyField<SearchCatalogDataSearchItems, SearchResultPrice>
  price = ZorphyField<SearchCatalogDataSearchItems, SearchResultPrice>(
    name: 'price',
    jsonKey: 'price',
    pointer: SearchCatalogDataSearchItems.pricePointer,
    get: _getPrice,
    set: _setPrice,
  );

  static const ZorphyField<SearchCatalogDataSearchItems, SearchResultPrice>
  priceWithTax = ZorphyField<SearchCatalogDataSearchItems, SearchResultPrice>(
    name: 'priceWithTax',
    jsonKey: 'priceWithTax',
    pointer: SearchCatalogDataSearchItems.priceWithTaxPointer,
    get: _getPriceWithTax,
    set: _setPriceWithTax,
  );

  static const ZorphyField<SearchCatalogDataSearchItems, CurrencyCode>
  currencyCode = ZorphyField<SearchCatalogDataSearchItems, CurrencyCode>(
    name: 'currencyCode',
    jsonKey: 'currencyCode',
    pointer: SearchCatalogDataSearchItems.currencyCodePointer,
    get: _getCurrencyCode,
    set: _setCurrencyCode,
  );

  static const ZorphyField<SearchCatalogDataSearchItems, String> description =
      ZorphyField<SearchCatalogDataSearchItems, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: SearchCatalogDataSearchItems.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<SearchCatalogDataSearchItems, List<String>>
  facetIds = ZorphyField<SearchCatalogDataSearchItems, List<String>>(
    name: 'facetIds',
    jsonKey: 'facetIds',
    pointer: SearchCatalogDataSearchItems.facetIdsPointer,
    get: _getFacetIds,
    set: _setFacetIds,
  );

  static const ZorphyField<SearchCatalogDataSearchItems, List<String>>
  facetValueIds = ZorphyField<SearchCatalogDataSearchItems, List<String>>(
    name: 'facetValueIds',
    jsonKey: 'facetValueIds',
    pointer: SearchCatalogDataSearchItems.facetValueIdsPointer,
    get: _getFacetValueIds,
    set: _setFacetValueIds,
  );

  static const ZorphyField<SearchCatalogDataSearchItems, List<String>>
  collectionIds = ZorphyField<SearchCatalogDataSearchItems, List<String>>(
    name: 'collectionIds',
    jsonKey: 'collectionIds',
    pointer: SearchCatalogDataSearchItems.collectionIdsPointer,
    get: _getCollectionIds,
    set: _setCollectionIds,
  );

  static const ZorphyField<SearchCatalogDataSearchItems, double> score =
      ZorphyField<SearchCatalogDataSearchItems, double>(
        name: 'score',
        jsonKey: 'score',
        pointer: SearchCatalogDataSearchItems.scorePointer,
        get: _getScore,
        set: _setScore,
      );

  static const ZorphyField<SearchCatalogDataSearchItems, bool> inStock =
      ZorphyField<SearchCatalogDataSearchItems, bool>(
        name: 'inStock',
        jsonKey: 'inStock',
        pointer: SearchCatalogDataSearchItems.inStockPointer,
        get: _getInStock,
        set: _setInStock,
      );

  static final List<ZorphyField<SearchCatalogDataSearchItems, Object?>> all =
      List.unmodifiable([
        sku.asObject,
        slug.asObject,
        productId.asObject,
        productName.asObject,
        productAsset.asObject,
        productVariantId.asObject,
        productVariantName.asObject,
        productVariantAsset.asObject,
        price.asObject,
        priceWithTax.asObject,
        currencyCode.asObject,
        description.asObject,
        facetIds.asObject,
        facetValueIds.asObject,
        collectionIds.asObject,
        score.asObject,
        inStock.asObject,
      ]);

  static String _getSku(SearchCatalogDataSearchItems root) => root.sku;

  static SearchCatalogDataSearchItems _setSku(
    SearchCatalogDataSearchItems root,
    String value,
  ) => root.copyWith(sku: value);

  static String _getSlug(SearchCatalogDataSearchItems root) => root.slug;

  static SearchCatalogDataSearchItems _setSlug(
    SearchCatalogDataSearchItems root,
    String value,
  ) => root.copyWith(slug: value);

  static String _getProductId(SearchCatalogDataSearchItems root) =>
      root.productId;

  static SearchCatalogDataSearchItems _setProductId(
    SearchCatalogDataSearchItems root,
    String value,
  ) => root.copyWith(productId: value);

  static String _getProductName(SearchCatalogDataSearchItems root) =>
      root.productName;

  static SearchCatalogDataSearchItems _setProductName(
    SearchCatalogDataSearchItems root,
    String value,
  ) => root.copyWith(productName: value);

  static SearchCatalogDataSearchItemsProductAsset? _getProductAsset(
    SearchCatalogDataSearchItems root,
  ) => root.productAsset;

  static SearchCatalogDataSearchItems _setProductAsset(
    SearchCatalogDataSearchItems root,
    SearchCatalogDataSearchItemsProductAsset? value,
  ) => root.copyWith(productAsset: value);

  static String _getProductVariantId(SearchCatalogDataSearchItems root) =>
      root.productVariantId;

  static SearchCatalogDataSearchItems _setProductVariantId(
    SearchCatalogDataSearchItems root,
    String value,
  ) => root.copyWith(productVariantId: value);

  static String _getProductVariantName(SearchCatalogDataSearchItems root) =>
      root.productVariantName;

  static SearchCatalogDataSearchItems _setProductVariantName(
    SearchCatalogDataSearchItems root,
    String value,
  ) => root.copyWith(productVariantName: value);

  static SearchCatalogDataSearchItemsProductVariantAsset?
  _getProductVariantAsset(SearchCatalogDataSearchItems root) =>
      root.productVariantAsset;

  static SearchCatalogDataSearchItems _setProductVariantAsset(
    SearchCatalogDataSearchItems root,
    SearchCatalogDataSearchItemsProductVariantAsset? value,
  ) => root.copyWith(productVariantAsset: value);

  static SearchResultPrice _getPrice(SearchCatalogDataSearchItems root) =>
      root.price;

  static SearchCatalogDataSearchItems _setPrice(
    SearchCatalogDataSearchItems root,
    SearchResultPrice value,
  ) => root.copyWith(price: value);

  static SearchResultPrice _getPriceWithTax(
    SearchCatalogDataSearchItems root,
  ) => root.priceWithTax;

  static SearchCatalogDataSearchItems _setPriceWithTax(
    SearchCatalogDataSearchItems root,
    SearchResultPrice value,
  ) => root.copyWith(priceWithTax: value);

  static CurrencyCode _getCurrencyCode(SearchCatalogDataSearchItems root) =>
      root.currencyCode;

  static SearchCatalogDataSearchItems _setCurrencyCode(
    SearchCatalogDataSearchItems root,
    CurrencyCode value,
  ) => root.copyWith(currencyCode: value);

  static String _getDescription(SearchCatalogDataSearchItems root) =>
      root.description;

  static SearchCatalogDataSearchItems _setDescription(
    SearchCatalogDataSearchItems root,
    String value,
  ) => root.copyWith(description: value);

  static List<String> _getFacetIds(SearchCatalogDataSearchItems root) =>
      root.facetIds;

  static SearchCatalogDataSearchItems _setFacetIds(
    SearchCatalogDataSearchItems root,
    List<String> value,
  ) => root.copyWith(facetIds: value);

  static List<String> _getFacetValueIds(SearchCatalogDataSearchItems root) =>
      root.facetValueIds;

  static SearchCatalogDataSearchItems _setFacetValueIds(
    SearchCatalogDataSearchItems root,
    List<String> value,
  ) => root.copyWith(facetValueIds: value);

  static List<String> _getCollectionIds(SearchCatalogDataSearchItems root) =>
      root.collectionIds;

  static SearchCatalogDataSearchItems _setCollectionIds(
    SearchCatalogDataSearchItems root,
    List<String> value,
  ) => root.copyWith(collectionIds: value);

  static double _getScore(SearchCatalogDataSearchItems root) => root.score;

  static SearchCatalogDataSearchItems _setScore(
    SearchCatalogDataSearchItems root,
    double value,
  ) => root.copyWith(score: value);

  static bool _getInStock(SearchCatalogDataSearchItems root) => root.inStock;

  static SearchCatalogDataSearchItems _setInStock(
    SearchCatalogDataSearchItems root,
    bool value,
  ) => root.copyWith(inStock: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchItemsProductAsset] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchItemsProductAssetFields.all`.
abstract final class SearchCatalogDataSearchItemsProductAssetFields {
  static const ZorphyField<SearchCatalogDataSearchItemsProductAsset, String>
  id = ZorphyField<SearchCatalogDataSearchItemsProductAsset, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: SearchCatalogDataSearchItemsProductAsset.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<SearchCatalogDataSearchItemsProductAsset, String>
  preview = ZorphyField<SearchCatalogDataSearchItemsProductAsset, String>(
    name: 'preview',
    jsonKey: 'preview',
    pointer: SearchCatalogDataSearchItemsProductAsset.previewPointer,
    get: _getPreview,
    set: _setPreview,
  );

  static const ZorphyField<
    SearchCatalogDataSearchItemsProductAsset,
    SearchCatalogDataSearchItemsProductAssetFocalPoint?
  >
  focalPoint =
      ZorphyField<
        SearchCatalogDataSearchItemsProductAsset,
        SearchCatalogDataSearchItemsProductAssetFocalPoint?
      >(
        name: 'focalPoint',
        jsonKey: 'focalPoint',
        pointer: SearchCatalogDataSearchItemsProductAsset.focalPointPointer,
        get: _getFocalPoint,
        set: _setFocalPoint,
      );

  static final List<
    ZorphyField<SearchCatalogDataSearchItemsProductAsset, Object?>
  >
  all = List.unmodifiable([id.asObject, preview.asObject, focalPoint.asObject]);

  static String _getId(SearchCatalogDataSearchItemsProductAsset root) =>
      root.id;

  static SearchCatalogDataSearchItemsProductAsset _setId(
    SearchCatalogDataSearchItemsProductAsset root,
    String value,
  ) => root.copyWith(id: value);

  static String _getPreview(SearchCatalogDataSearchItemsProductAsset root) =>
      root.preview;

  static SearchCatalogDataSearchItemsProductAsset _setPreview(
    SearchCatalogDataSearchItemsProductAsset root,
    String value,
  ) => root.copyWith(preview: value);

  static SearchCatalogDataSearchItemsProductAssetFocalPoint? _getFocalPoint(
    SearchCatalogDataSearchItemsProductAsset root,
  ) => root.focalPoint;

  static SearchCatalogDataSearchItemsProductAsset _setFocalPoint(
    SearchCatalogDataSearchItemsProductAsset root,
    SearchCatalogDataSearchItemsProductAssetFocalPoint? value,
  ) => root.copyWith(focalPoint: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchItemsProductAssetFocalPoint] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchItemsProductAssetFocalPointFields.all`.
abstract final class SearchCatalogDataSearchItemsProductAssetFocalPointFields {
  static const ZorphyField<
    SearchCatalogDataSearchItemsProductAssetFocalPoint,
    double
  >
  x = ZorphyField<SearchCatalogDataSearchItemsProductAssetFocalPoint, double>(
    name: 'x',
    jsonKey: 'x',
    pointer: SearchCatalogDataSearchItemsProductAssetFocalPoint.xPointer,
    get: _getX,
    set: _setX,
  );

  static const ZorphyField<
    SearchCatalogDataSearchItemsProductAssetFocalPoint,
    double
  >
  y = ZorphyField<SearchCatalogDataSearchItemsProductAssetFocalPoint, double>(
    name: 'y',
    jsonKey: 'y',
    pointer: SearchCatalogDataSearchItemsProductAssetFocalPoint.yPointer,
    get: _getY,
    set: _setY,
  );

  static final List<
    ZorphyField<SearchCatalogDataSearchItemsProductAssetFocalPoint, Object?>
  >
  all = List.unmodifiable([x.asObject, y.asObject]);

  static double _getX(
    SearchCatalogDataSearchItemsProductAssetFocalPoint root,
  ) => root.x;

  static SearchCatalogDataSearchItemsProductAssetFocalPoint _setX(
    SearchCatalogDataSearchItemsProductAssetFocalPoint root,
    double value,
  ) => root.copyWith(x: value);

  static double _getY(
    SearchCatalogDataSearchItemsProductAssetFocalPoint root,
  ) => root.y;

  static SearchCatalogDataSearchItemsProductAssetFocalPoint _setY(
    SearchCatalogDataSearchItemsProductAssetFocalPoint root,
    double value,
  ) => root.copyWith(y: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchItemsProductVariantAsset] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchItemsProductVariantAssetFields.all`.
abstract final class SearchCatalogDataSearchItemsProductVariantAssetFields {
  static const ZorphyField<
    SearchCatalogDataSearchItemsProductVariantAsset,
    String
  >
  id = ZorphyField<SearchCatalogDataSearchItemsProductVariantAsset, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: SearchCatalogDataSearchItemsProductVariantAsset.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    SearchCatalogDataSearchItemsProductVariantAsset,
    String
  >
  preview =
      ZorphyField<SearchCatalogDataSearchItemsProductVariantAsset, String>(
        name: 'preview',
        jsonKey: 'preview',
        pointer: SearchCatalogDataSearchItemsProductVariantAsset.previewPointer,
        get: _getPreview,
        set: _setPreview,
      );

  static const ZorphyField<
    SearchCatalogDataSearchItemsProductVariantAsset,
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint?
  >
  focalPoint =
      ZorphyField<
        SearchCatalogDataSearchItemsProductVariantAsset,
        SearchCatalogDataSearchItemsProductVariantAssetFocalPoint?
      >(
        name: 'focalPoint',
        jsonKey: 'focalPoint',
        pointer:
            SearchCatalogDataSearchItemsProductVariantAsset.focalPointPointer,
        get: _getFocalPoint,
        set: _setFocalPoint,
      );

  static final List<
    ZorphyField<SearchCatalogDataSearchItemsProductVariantAsset, Object?>
  >
  all = List.unmodifiable([id.asObject, preview.asObject, focalPoint.asObject]);

  static String _getId(SearchCatalogDataSearchItemsProductVariantAsset root) =>
      root.id;

  static SearchCatalogDataSearchItemsProductVariantAsset _setId(
    SearchCatalogDataSearchItemsProductVariantAsset root,
    String value,
  ) => root.copyWith(id: value);

  static String _getPreview(
    SearchCatalogDataSearchItemsProductVariantAsset root,
  ) => root.preview;

  static SearchCatalogDataSearchItemsProductVariantAsset _setPreview(
    SearchCatalogDataSearchItemsProductVariantAsset root,
    String value,
  ) => root.copyWith(preview: value);

  static SearchCatalogDataSearchItemsProductVariantAssetFocalPoint?
  _getFocalPoint(SearchCatalogDataSearchItemsProductVariantAsset root) =>
      root.focalPoint;

  static SearchCatalogDataSearchItemsProductVariantAsset _setFocalPoint(
    SearchCatalogDataSearchItemsProductVariantAsset root,
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint? value,
  ) => root.copyWith(focalPoint: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchItemsProductVariantAssetFocalPoint] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchItemsProductVariantAssetFocalPointFields.all`.
abstract final class SearchCatalogDataSearchItemsProductVariantAssetFocalPointFields {
  static const ZorphyField<
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint,
    double
  >
  x =
      ZorphyField<
        SearchCatalogDataSearchItemsProductVariantAssetFocalPoint,
        double
      >(
        name: 'x',
        jsonKey: 'x',
        pointer:
            SearchCatalogDataSearchItemsProductVariantAssetFocalPoint.xPointer,
        get: _getX,
        set: _setX,
      );

  static const ZorphyField<
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint,
    double
  >
  y =
      ZorphyField<
        SearchCatalogDataSearchItemsProductVariantAssetFocalPoint,
        double
      >(
        name: 'y',
        jsonKey: 'y',
        pointer:
            SearchCatalogDataSearchItemsProductVariantAssetFocalPoint.yPointer,
        get: _getY,
        set: _setY,
      );

  static final List<
    ZorphyField<
      SearchCatalogDataSearchItemsProductVariantAssetFocalPoint,
      Object?
    >
  >
  all = List.unmodifiable([x.asObject, y.asObject]);

  static double _getX(
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint root,
  ) => root.x;

  static SearchCatalogDataSearchItemsProductVariantAssetFocalPoint _setX(
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint root,
    double value,
  ) => root.copyWith(x: value);

  static double _getY(
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint root,
  ) => root.y;

  static SearchCatalogDataSearchItemsProductVariantAssetFocalPoint _setY(
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint root,
    double value,
  ) => root.copyWith(y: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchFacetValues] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchFacetValuesFields.all`.
abstract final class SearchCatalogDataSearchFacetValuesFields {
  static const ZorphyField<
    SearchCatalogDataSearchFacetValues,
    SearchCatalogDataSearchFacetValuesFacetValue
  >
  facetValue =
      ZorphyField<
        SearchCatalogDataSearchFacetValues,
        SearchCatalogDataSearchFacetValuesFacetValue
      >(
        name: 'facetValue',
        jsonKey: 'facetValue',
        pointer: SearchCatalogDataSearchFacetValues.facetValuePointer,
        get: _getFacetValue,
        set: _setFacetValue,
      );

  static const ZorphyField<SearchCatalogDataSearchFacetValues, int> count =
      ZorphyField<SearchCatalogDataSearchFacetValues, int>(
        name: 'count',
        jsonKey: 'count',
        pointer: SearchCatalogDataSearchFacetValues.countPointer,
        get: _getCount,
        set: _setCount,
      );

  static final List<ZorphyField<SearchCatalogDataSearchFacetValues, Object?>>
  all = List.unmodifiable([facetValue.asObject, count.asObject]);

  static SearchCatalogDataSearchFacetValuesFacetValue _getFacetValue(
    SearchCatalogDataSearchFacetValues root,
  ) => root.facetValue;

  static SearchCatalogDataSearchFacetValues _setFacetValue(
    SearchCatalogDataSearchFacetValues root,
    SearchCatalogDataSearchFacetValuesFacetValue value,
  ) => root.copyWith(facetValue: value);

  static int _getCount(SearchCatalogDataSearchFacetValues root) => root.count;

  static SearchCatalogDataSearchFacetValues _setCount(
    SearchCatalogDataSearchFacetValues root,
    int value,
  ) => root.copyWith(count: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchFacetValuesFacetValue] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchFacetValuesFacetValueFields.all`.
abstract final class SearchCatalogDataSearchFacetValuesFacetValueFields {
  static const ZorphyField<SearchCatalogDataSearchFacetValuesFacetValue, String>
  id = ZorphyField<SearchCatalogDataSearchFacetValuesFacetValue, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: SearchCatalogDataSearchFacetValuesFacetValue.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    SearchCatalogDataSearchFacetValuesFacetValue,
    DateTime
  >
  createdAt =
      ZorphyField<SearchCatalogDataSearchFacetValuesFacetValue, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: SearchCatalogDataSearchFacetValuesFacetValue.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    SearchCatalogDataSearchFacetValuesFacetValue,
    DateTime
  >
  updatedAt =
      ZorphyField<SearchCatalogDataSearchFacetValuesFacetValue, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: SearchCatalogDataSearchFacetValuesFacetValue.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<
    SearchCatalogDataSearchFacetValuesFacetValue,
    LanguageCode
  >
  languageCode =
      ZorphyField<SearchCatalogDataSearchFacetValuesFacetValue, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer:
            SearchCatalogDataSearchFacetValuesFacetValue.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<
    SearchCatalogDataSearchFacetValuesFacetValue,
    SearchCatalogDataSearchFacetValuesFacetValueFacet
  >
  facet =
      ZorphyField<
        SearchCatalogDataSearchFacetValuesFacetValue,
        SearchCatalogDataSearchFacetValuesFacetValueFacet
      >(
        name: 'facet',
        jsonKey: 'facet',
        pointer: SearchCatalogDataSearchFacetValuesFacetValue.facetPointer,
        get: _getFacet,
        set: _setFacet,
      );

  static const ZorphyField<SearchCatalogDataSearchFacetValuesFacetValue, String>
  facetId = ZorphyField<SearchCatalogDataSearchFacetValuesFacetValue, String>(
    name: 'facetId',
    jsonKey: 'facetId',
    pointer: SearchCatalogDataSearchFacetValuesFacetValue.facetIdPointer,
    get: _getFacetId,
    set: _setFacetId,
  );

  static const ZorphyField<SearchCatalogDataSearchFacetValuesFacetValue, String>
  name = ZorphyField<SearchCatalogDataSearchFacetValuesFacetValue, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: SearchCatalogDataSearchFacetValuesFacetValue.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<SearchCatalogDataSearchFacetValuesFacetValue, String>
  code = ZorphyField<SearchCatalogDataSearchFacetValuesFacetValue, String>(
    name: 'code',
    jsonKey: 'code',
    pointer: SearchCatalogDataSearchFacetValuesFacetValue.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static const ZorphyField<
    SearchCatalogDataSearchFacetValuesFacetValue,
    List<SearchCatalogDataSearchFacetValuesFacetValueTranslations>
  >
  translations =
      ZorphyField<
        SearchCatalogDataSearchFacetValuesFacetValue,
        List<SearchCatalogDataSearchFacetValuesFacetValueTranslations>
      >(
        name: 'translations',
        jsonKey: 'translations',
        pointer:
            SearchCatalogDataSearchFacetValuesFacetValue.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static final List<
    ZorphyField<SearchCatalogDataSearchFacetValuesFacetValue, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    languageCode.asObject,
    facet.asObject,
    facetId.asObject,
    name.asObject,
    code.asObject,
    translations.asObject,
  ]);

  static String _getId(SearchCatalogDataSearchFacetValuesFacetValue root) =>
      root.id;

  static SearchCatalogDataSearchFacetValuesFacetValue _setId(
    SearchCatalogDataSearchFacetValuesFacetValue root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(
    SearchCatalogDataSearchFacetValuesFacetValue root,
  ) => root.createdAt;

  static SearchCatalogDataSearchFacetValuesFacetValue _setCreatedAt(
    SearchCatalogDataSearchFacetValuesFacetValue root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    SearchCatalogDataSearchFacetValuesFacetValue root,
  ) => root.updatedAt;

  static SearchCatalogDataSearchFacetValuesFacetValue _setUpdatedAt(
    SearchCatalogDataSearchFacetValuesFacetValue root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static LanguageCode _getLanguageCode(
    SearchCatalogDataSearchFacetValuesFacetValue root,
  ) => root.languageCode;

  static SearchCatalogDataSearchFacetValuesFacetValue _setLanguageCode(
    SearchCatalogDataSearchFacetValuesFacetValue root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static SearchCatalogDataSearchFacetValuesFacetValueFacet _getFacet(
    SearchCatalogDataSearchFacetValuesFacetValue root,
  ) => root.facet;

  static SearchCatalogDataSearchFacetValuesFacetValue _setFacet(
    SearchCatalogDataSearchFacetValuesFacetValue root,
    SearchCatalogDataSearchFacetValuesFacetValueFacet value,
  ) => root.copyWith(facet: value);

  static String _getFacetId(
    SearchCatalogDataSearchFacetValuesFacetValue root,
  ) => root.facetId;

  static SearchCatalogDataSearchFacetValuesFacetValue _setFacetId(
    SearchCatalogDataSearchFacetValuesFacetValue root,
    String value,
  ) => root.copyWith(facetId: value);

  static String _getName(SearchCatalogDataSearchFacetValuesFacetValue root) =>
      root.name;

  static SearchCatalogDataSearchFacetValuesFacetValue _setName(
    SearchCatalogDataSearchFacetValuesFacetValue root,
    String value,
  ) => root.copyWith(name: value);

  static String _getCode(SearchCatalogDataSearchFacetValuesFacetValue root) =>
      root.code;

  static SearchCatalogDataSearchFacetValuesFacetValue _setCode(
    SearchCatalogDataSearchFacetValuesFacetValue root,
    String value,
  ) => root.copyWith(code: value);

  static List<SearchCatalogDataSearchFacetValuesFacetValueTranslations>
  _getTranslations(SearchCatalogDataSearchFacetValuesFacetValue root) =>
      root.translations;

  static SearchCatalogDataSearchFacetValuesFacetValue _setTranslations(
    SearchCatalogDataSearchFacetValuesFacetValue root,
    List<SearchCatalogDataSearchFacetValuesFacetValueTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchFacetValuesFacetValueFacet] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchFacetValuesFacetValueFacetFields.all`.
abstract final class SearchCatalogDataSearchFacetValuesFacetValueFacetFields {
  static const ZorphyField<
    SearchCatalogDataSearchFacetValuesFacetValueFacet,
    String
  >
  id = ZorphyField<SearchCatalogDataSearchFacetValuesFacetValueFacet, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: SearchCatalogDataSearchFacetValuesFacetValueFacet.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    SearchCatalogDataSearchFacetValuesFacetValueFacet,
    DateTime
  >
  createdAt =
      ZorphyField<SearchCatalogDataSearchFacetValuesFacetValueFacet, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer:
            SearchCatalogDataSearchFacetValuesFacetValueFacet.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    SearchCatalogDataSearchFacetValuesFacetValueFacet,
    DateTime
  >
  updatedAt =
      ZorphyField<SearchCatalogDataSearchFacetValuesFacetValueFacet, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer:
            SearchCatalogDataSearchFacetValuesFacetValueFacet.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<
    SearchCatalogDataSearchFacetValuesFacetValueFacet,
    LanguageCode
  >
  languageCode =
      ZorphyField<
        SearchCatalogDataSearchFacetValuesFacetValueFacet,
        LanguageCode
      >(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: SearchCatalogDataSearchFacetValuesFacetValueFacet
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<
    SearchCatalogDataSearchFacetValuesFacetValueFacet,
    String
  >
  code = ZorphyField<SearchCatalogDataSearchFacetValuesFacetValueFacet, String>(
    name: 'code',
    jsonKey: 'code',
    pointer: SearchCatalogDataSearchFacetValuesFacetValueFacet.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static const ZorphyField<
    SearchCatalogDataSearchFacetValuesFacetValueFacet,
    String
  >
  name = ZorphyField<SearchCatalogDataSearchFacetValuesFacetValueFacet, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: SearchCatalogDataSearchFacetValuesFacetValueFacet.namePointer,
    get: _getName,
    set: _setName,
  );

  static final List<
    ZorphyField<SearchCatalogDataSearchFacetValuesFacetValueFacet, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    languageCode.asObject,
    code.asObject,
    name.asObject,
  ]);

  static String _getId(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
  ) => root.id;

  static SearchCatalogDataSearchFacetValuesFacetValueFacet _setId(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
  ) => root.createdAt;

  static SearchCatalogDataSearchFacetValuesFacetValueFacet _setCreatedAt(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
  ) => root.updatedAt;

  static SearchCatalogDataSearchFacetValuesFacetValueFacet _setUpdatedAt(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static LanguageCode _getLanguageCode(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
  ) => root.languageCode;

  static SearchCatalogDataSearchFacetValuesFacetValueFacet _setLanguageCode(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getCode(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
  ) => root.code;

  static SearchCatalogDataSearchFacetValuesFacetValueFacet _setCode(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
    String value,
  ) => root.copyWith(code: value);

  static String _getName(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
  ) => root.name;

  static SearchCatalogDataSearchFacetValuesFacetValueFacet _setName(
    SearchCatalogDataSearchFacetValuesFacetValueFacet root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchFacetValuesFacetValueTranslations] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchFacetValuesFacetValueTranslationsFields.all`.
abstract final class SearchCatalogDataSearchFacetValuesFacetValueTranslationsFields {
  static const ZorphyField<
    SearchCatalogDataSearchFacetValuesFacetValueTranslations,
    String
  >
  id =
      ZorphyField<
        SearchCatalogDataSearchFacetValuesFacetValueTranslations,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer:
            SearchCatalogDataSearchFacetValuesFacetValueTranslations.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    SearchCatalogDataSearchFacetValuesFacetValueTranslations,
    LanguageCode
  >
  languageCode =
      ZorphyField<
        SearchCatalogDataSearchFacetValuesFacetValueTranslations,
        LanguageCode
      >(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: SearchCatalogDataSearchFacetValuesFacetValueTranslations
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<
    SearchCatalogDataSearchFacetValuesFacetValueTranslations,
    String
  >
  name =
      ZorphyField<
        SearchCatalogDataSearchFacetValuesFacetValueTranslations,
        String
      >(
        name: 'name',
        jsonKey: 'name',
        pointer: SearchCatalogDataSearchFacetValuesFacetValueTranslations
            .namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<
    SearchCatalogDataSearchFacetValuesFacetValueTranslations,
    DateTime
  >
  createdAt =
      ZorphyField<
        SearchCatalogDataSearchFacetValuesFacetValueTranslations,
        DateTime
      >(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: SearchCatalogDataSearchFacetValuesFacetValueTranslations
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    SearchCatalogDataSearchFacetValuesFacetValueTranslations,
    DateTime
  >
  updatedAt =
      ZorphyField<
        SearchCatalogDataSearchFacetValuesFacetValueTranslations,
        DateTime
      >(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: SearchCatalogDataSearchFacetValuesFacetValueTranslations
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<
    ZorphyField<
      SearchCatalogDataSearchFacetValuesFacetValueTranslations,
      Object?
    >
  >
  all = List.unmodifiable([
    id.asObject,
    languageCode.asObject,
    name.asObject,
    createdAt.asObject,
    updatedAt.asObject,
  ]);

  static String _getId(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
  ) => root.id;

  static SearchCatalogDataSearchFacetValuesFacetValueTranslations _setId(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
    String value,
  ) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
  ) => root.languageCode;

  static SearchCatalogDataSearchFacetValuesFacetValueTranslations
  _setLanguageCode(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
  ) => root.name;

  static SearchCatalogDataSearchFacetValuesFacetValueTranslations _setName(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
    String value,
  ) => root.copyWith(name: value);

  static DateTime _getCreatedAt(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
  ) => root.createdAt;

  static SearchCatalogDataSearchFacetValuesFacetValueTranslations _setCreatedAt(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
  ) => root.updatedAt;

  static SearchCatalogDataSearchFacetValuesFacetValueTranslations _setUpdatedAt(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchCollections] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchCollectionsFields.all`.
abstract final class SearchCatalogDataSearchCollectionsFields {
  static const ZorphyField<
    SearchCatalogDataSearchCollections,
    SearchCatalogDataSearchCollectionsCollection
  >
  collection =
      ZorphyField<
        SearchCatalogDataSearchCollections,
        SearchCatalogDataSearchCollectionsCollection
      >(
        name: 'collection',
        jsonKey: 'collection',
        pointer: SearchCatalogDataSearchCollections.collectionPointer,
        get: _getCollection,
        set: _setCollection,
      );

  static const ZorphyField<SearchCatalogDataSearchCollections, int> count =
      ZorphyField<SearchCatalogDataSearchCollections, int>(
        name: 'count',
        jsonKey: 'count',
        pointer: SearchCatalogDataSearchCollections.countPointer,
        get: _getCount,
        set: _setCount,
      );

  static final List<ZorphyField<SearchCatalogDataSearchCollections, Object?>>
  all = List.unmodifiable([collection.asObject, count.asObject]);

  static SearchCatalogDataSearchCollectionsCollection _getCollection(
    SearchCatalogDataSearchCollections root,
  ) => root.collection;

  static SearchCatalogDataSearchCollections _setCollection(
    SearchCatalogDataSearchCollections root,
    SearchCatalogDataSearchCollectionsCollection value,
  ) => root.copyWith(collection: value);

  static int _getCount(SearchCatalogDataSearchCollections root) => root.count;

  static SearchCatalogDataSearchCollections _setCount(
    SearchCatalogDataSearchCollections root,
    int value,
  ) => root.copyWith(count: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchCollectionsCollection] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchCollectionsCollectionFields.all`.
abstract final class SearchCatalogDataSearchCollectionsCollectionFields {
  static const ZorphyField<SearchCatalogDataSearchCollectionsCollection, String>
  id = ZorphyField<SearchCatalogDataSearchCollectionsCollection, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: SearchCatalogDataSearchCollectionsCollection.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollection,
    DateTime
  >
  createdAt =
      ZorphyField<SearchCatalogDataSearchCollectionsCollection, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: SearchCatalogDataSearchCollectionsCollection.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollection,
    DateTime
  >
  updatedAt =
      ZorphyField<SearchCatalogDataSearchCollectionsCollection, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: SearchCatalogDataSearchCollectionsCollection.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollection,
    LanguageCode?
  >
  languageCode =
      ZorphyField<SearchCatalogDataSearchCollectionsCollection, LanguageCode?>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer:
            SearchCatalogDataSearchCollectionsCollection.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<SearchCatalogDataSearchCollectionsCollection, String>
  name = ZorphyField<SearchCatalogDataSearchCollectionsCollection, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: SearchCatalogDataSearchCollectionsCollection.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<SearchCatalogDataSearchCollectionsCollection, String>
  slug = ZorphyField<SearchCatalogDataSearchCollectionsCollection, String>(
    name: 'slug',
    jsonKey: 'slug',
    pointer: SearchCatalogDataSearchCollectionsCollection.slugPointer,
    get: _getSlug,
    set: _setSlug,
  );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollection,
    List<SearchCatalogDataSearchCollectionsCollectionBreadcrumbs>
  >
  breadcrumbs =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollection,
        List<SearchCatalogDataSearchCollectionsCollectionBreadcrumbs>
      >(
        name: 'breadcrumbs',
        jsonKey: 'breadcrumbs',
        pointer:
            SearchCatalogDataSearchCollectionsCollection.breadcrumbsPointer,
        get: _getBreadcrumbs,
        set: _setBreadcrumbs,
      );

  static const ZorphyField<SearchCatalogDataSearchCollectionsCollection, int>
  position = ZorphyField<SearchCatalogDataSearchCollectionsCollection, int>(
    name: 'position',
    jsonKey: 'position',
    pointer: SearchCatalogDataSearchCollectionsCollection.positionPointer,
    get: _getPosition,
    set: _setPosition,
  );

  static const ZorphyField<SearchCatalogDataSearchCollectionsCollection, String>
  description =
      ZorphyField<SearchCatalogDataSearchCollectionsCollection, String>(
        name: 'description',
        jsonKey: 'description',
        pointer:
            SearchCatalogDataSearchCollectionsCollection.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollection,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset?
  >
  featuredAsset =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollection,
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset?
      >(
        name: 'featuredAsset',
        jsonKey: 'featuredAsset',
        pointer:
            SearchCatalogDataSearchCollectionsCollection.featuredAssetPointer,
        get: _getFeaturedAsset,
        set: _setFeaturedAsset,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollection,
    List<SearchCatalogDataSearchCollectionsCollectionAssets>
  >
  assets =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollection,
        List<SearchCatalogDataSearchCollectionsCollectionAssets>
      >(
        name: 'assets',
        jsonKey: 'assets',
        pointer: SearchCatalogDataSearchCollectionsCollection.assetsPointer,
        get: _getAssets,
        set: _setAssets,
      );

  static const ZorphyField<SearchCatalogDataSearchCollectionsCollection, String>
  parentId = ZorphyField<SearchCatalogDataSearchCollectionsCollection, String>(
    name: 'parentId',
    jsonKey: 'parentId',
    pointer: SearchCatalogDataSearchCollectionsCollection.parentIdPointer,
    get: _getParentId,
    set: _setParentId,
  );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollection,
    List<SearchCatalogDataSearchCollectionsCollectionFilters>
  >
  filters =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollection,
        List<SearchCatalogDataSearchCollectionsCollectionFilters>
      >(
        name: 'filters',
        jsonKey: 'filters',
        pointer: SearchCatalogDataSearchCollectionsCollection.filtersPointer,
        get: _getFilters,
        set: _setFilters,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollection,
    List<SearchCatalogDataSearchCollectionsCollectionTranslations>
  >
  translations =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollection,
        List<SearchCatalogDataSearchCollectionsCollectionTranslations>
      >(
        name: 'translations',
        jsonKey: 'translations',
        pointer:
            SearchCatalogDataSearchCollectionsCollection.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static final List<
    ZorphyField<SearchCatalogDataSearchCollectionsCollection, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    languageCode.asObject,
    name.asObject,
    slug.asObject,
    breadcrumbs.asObject,
    position.asObject,
    description.asObject,
    featuredAsset.asObject,
    assets.asObject,
    parentId.asObject,
    filters.asObject,
    translations.asObject,
  ]);

  static String _getId(SearchCatalogDataSearchCollectionsCollection root) =>
      root.id;

  static SearchCatalogDataSearchCollectionsCollection _setId(
    SearchCatalogDataSearchCollectionsCollection root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(
    SearchCatalogDataSearchCollectionsCollection root,
  ) => root.createdAt;

  static SearchCatalogDataSearchCollectionsCollection _setCreatedAt(
    SearchCatalogDataSearchCollectionsCollection root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    SearchCatalogDataSearchCollectionsCollection root,
  ) => root.updatedAt;

  static SearchCatalogDataSearchCollectionsCollection _setUpdatedAt(
    SearchCatalogDataSearchCollectionsCollection root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static LanguageCode? _getLanguageCode(
    SearchCatalogDataSearchCollectionsCollection root,
  ) => root.languageCode;

  static SearchCatalogDataSearchCollectionsCollection _setLanguageCode(
    SearchCatalogDataSearchCollectionsCollection root,
    LanguageCode? value,
  ) => root.copyWith(languageCode: value);

  static String _getName(SearchCatalogDataSearchCollectionsCollection root) =>
      root.name;

  static SearchCatalogDataSearchCollectionsCollection _setName(
    SearchCatalogDataSearchCollectionsCollection root,
    String value,
  ) => root.copyWith(name: value);

  static String _getSlug(SearchCatalogDataSearchCollectionsCollection root) =>
      root.slug;

  static SearchCatalogDataSearchCollectionsCollection _setSlug(
    SearchCatalogDataSearchCollectionsCollection root,
    String value,
  ) => root.copyWith(slug: value);

  static List<SearchCatalogDataSearchCollectionsCollectionBreadcrumbs>
  _getBreadcrumbs(SearchCatalogDataSearchCollectionsCollection root) =>
      root.breadcrumbs;

  static SearchCatalogDataSearchCollectionsCollection _setBreadcrumbs(
    SearchCatalogDataSearchCollectionsCollection root,
    List<SearchCatalogDataSearchCollectionsCollectionBreadcrumbs> value,
  ) => root.copyWith(breadcrumbs: value);

  static int _getPosition(SearchCatalogDataSearchCollectionsCollection root) =>
      root.position;

  static SearchCatalogDataSearchCollectionsCollection _setPosition(
    SearchCatalogDataSearchCollectionsCollection root,
    int value,
  ) => root.copyWith(position: value);

  static String _getDescription(
    SearchCatalogDataSearchCollectionsCollection root,
  ) => root.description;

  static SearchCatalogDataSearchCollectionsCollection _setDescription(
    SearchCatalogDataSearchCollectionsCollection root,
    String value,
  ) => root.copyWith(description: value);

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset?
  _getFeaturedAsset(SearchCatalogDataSearchCollectionsCollection root) =>
      root.featuredAsset;

  static SearchCatalogDataSearchCollectionsCollection _setFeaturedAsset(
    SearchCatalogDataSearchCollectionsCollection root,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset? value,
  ) => root.copyWith(featuredAsset: value);

  static List<SearchCatalogDataSearchCollectionsCollectionAssets> _getAssets(
    SearchCatalogDataSearchCollectionsCollection root,
  ) => root.assets;

  static SearchCatalogDataSearchCollectionsCollection _setAssets(
    SearchCatalogDataSearchCollectionsCollection root,
    List<SearchCatalogDataSearchCollectionsCollectionAssets> value,
  ) => root.copyWith(assets: value);

  static String _getParentId(
    SearchCatalogDataSearchCollectionsCollection root,
  ) => root.parentId;

  static SearchCatalogDataSearchCollectionsCollection _setParentId(
    SearchCatalogDataSearchCollectionsCollection root,
    String value,
  ) => root.copyWith(parentId: value);

  static List<SearchCatalogDataSearchCollectionsCollectionFilters> _getFilters(
    SearchCatalogDataSearchCollectionsCollection root,
  ) => root.filters;

  static SearchCatalogDataSearchCollectionsCollection _setFilters(
    SearchCatalogDataSearchCollectionsCollection root,
    List<SearchCatalogDataSearchCollectionsCollectionFilters> value,
  ) => root.copyWith(filters: value);

  static List<SearchCatalogDataSearchCollectionsCollectionTranslations>
  _getTranslations(SearchCatalogDataSearchCollectionsCollection root) =>
      root.translations;

  static SearchCatalogDataSearchCollectionsCollection _setTranslations(
    SearchCatalogDataSearchCollectionsCollection root,
    List<SearchCatalogDataSearchCollectionsCollectionTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchCollectionsCollectionBreadcrumbs] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchCollectionsCollectionBreadcrumbsFields.all`.
abstract final class SearchCatalogDataSearchCollectionsCollectionBreadcrumbsFields {
  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
    String
  >
  id =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer:
            SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
    String
  >
  name =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
        String
      >(
        name: 'name',
        jsonKey: 'name',
        pointer:
            SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
    String
  >
  slug =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
        String
      >(
        name: 'slug',
        jsonKey: 'slug',
        pointer:
            SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static final List<
    ZorphyField<
      SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
      Object?
    >
  >
  all = List.unmodifiable([id.asObject, name.asObject, slug.asObject]);

  static String _getId(
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs root,
  ) => root.id;

  static SearchCatalogDataSearchCollectionsCollectionBreadcrumbs _setId(
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs root,
    String value,
  ) => root.copyWith(id: value);

  static String _getName(
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs root,
  ) => root.name;

  static SearchCatalogDataSearchCollectionsCollectionBreadcrumbs _setName(
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs root,
    String value,
  ) => root.copyWith(name: value);

  static String _getSlug(
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs root,
  ) => root.slug;

  static SearchCatalogDataSearchCollectionsCollectionBreadcrumbs _setSlug(
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs root,
    String value,
  ) => root.copyWith(slug: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchCollectionsCollectionFeaturedAsset] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFields.all`.
abstract final class SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFields {
  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    DateTime
  >
  createdAt =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        DateTime
      >(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    DateTime
  >
  updatedAt =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        DateTime
      >(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    String
  >
  id =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer:
            SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    String
  >
  name =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        String
      >(
        name: 'name',
        jsonKey: 'name',
        pointer: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    AssetType
  >
  type =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        AssetType
      >(
        name: 'type',
        jsonKey: 'type',
        pointer: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    int
  >
  fileSize =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        int
      >(
        name: 'fileSize',
        jsonKey: 'fileSize',
        pointer: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .fileSizePointer,
        get: _getFileSize,
        set: _setFileSize,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    String
  >
  mimeType =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        String
      >(
        name: 'mimeType',
        jsonKey: 'mimeType',
        pointer: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .mimeTypePointer,
        get: _getMimeType,
        set: _setMimeType,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    int
  >
  width =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        int
      >(
        name: 'width',
        jsonKey: 'width',
        pointer: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .widthPointer,
        get: _getWidth,
        set: _setWidth,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    int
  >
  height =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        int
      >(
        name: 'height',
        jsonKey: 'height',
        pointer: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .heightPointer,
        get: _getHeight,
        set: _setHeight,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    String
  >
  source =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        String
      >(
        name: 'source',
        jsonKey: 'source',
        pointer: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .sourcePointer,
        get: _getSource,
        set: _setSource,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    String
  >
  preview =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        String
      >(
        name: 'preview',
        jsonKey: 'preview',
        pointer: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .previewPointer,
        get: _getPreview,
        set: _setPreview,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint?
  >
  focalPoint =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint?
      >(
        name: 'focalPoint',
        jsonKey: 'focalPoint',
        pointer: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .focalPointPointer,
        get: _getFocalPoint,
        set: _setFocalPoint,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    List<SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags>
  >
  tags =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        List<SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags>
      >(
        name: 'tags',
        jsonKey: 'tags',
        pointer: SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
            .tagsPointer,
        get: _getTags,
        set: _setTags,
      );

  static final List<
    ZorphyField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
      Object?
    >
  >
  all = List.unmodifiable([
    createdAt.asObject,
    updatedAt.asObject,
    id.asObject,
    name.asObject,
    type.asObject,
    fileSize.asObject,
    mimeType.asObject,
    width.asObject,
    height.asObject,
    source.asObject,
    preview.asObject,
    focalPoint.asObject,
    tags.asObject,
  ]);

  static DateTime _getCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.createdAt;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
  _setCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.updatedAt;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
  _setUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static String _getId(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.id;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setId(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    String value,
  ) => root.copyWith(id: value);

  static String _getName(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.name;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setName(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    String value,
  ) => root.copyWith(name: value);

  static AssetType _getType(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.type;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setType(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    AssetType value,
  ) => root.copyWith(type: value);

  static int _getFileSize(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.fileSize;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setFileSize(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    int value,
  ) => root.copyWith(fileSize: value);

  static String _getMimeType(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.mimeType;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setMimeType(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    String value,
  ) => root.copyWith(mimeType: value);

  static int _getWidth(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.width;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setWidth(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    int value,
  ) => root.copyWith(width: value);

  static int _getHeight(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.height;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setHeight(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    int value,
  ) => root.copyWith(height: value);

  static String _getSource(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.source;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setSource(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    String value,
  ) => root.copyWith(source: value);

  static String _getPreview(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.preview;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setPreview(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    String value,
  ) => root.copyWith(preview: value);

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint?
  _getFocalPoint(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
  ) => root.focalPoint;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
  _setFocalPoint(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint? value,
  ) => root.copyWith(focalPoint: value);

  static List<SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags>
  _getTags(SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root) =>
      root.tags;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAsset _setTags(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset root,
    List<SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags> value,
  ) => root.copyWith(tags: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointFields.all`.
abstract final class SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointFields {
  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
    double
  >
  x =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
        double
      >(
        name: 'x',
        jsonKey: 'x',
        pointer:
            SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
                .xPointer,
        get: _getX,
        set: _setX,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
    double
  >
  y =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
        double
      >(
        name: 'y',
        jsonKey: 'y',
        pointer:
            SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
                .yPointer,
        get: _getY,
        set: _setY,
      );

  static final List<
    ZorphyField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
      Object?
    >
  >
  all = List.unmodifiable([x.asObject, y.asObject]);

  static double _getX(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint root,
  ) => root.x;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
  _setX(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint root,
    double value,
  ) => root.copyWith(x: value);

  static double _getY(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint root,
  ) => root.y;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
  _setY(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint root,
    double value,
  ) => root.copyWith(y: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsFields.all`.
abstract final class SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsFields {
  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
    String
  >
  id =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer: SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
            .idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
    String
  >
  value =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
        String
      >(
        name: 'value',
        jsonKey: 'value',
        pointer: SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
            .valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
    DateTime
  >
  createdAt =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
        DateTime
      >(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
    DateTime
  >
  updatedAt =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
        DateTime
      >(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<
    ZorphyField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
      Object?
    >
  >
  all = List.unmodifiable([
    id.asObject,
    value.asObject,
    createdAt.asObject,
    updatedAt.asObject,
  ]);

  static String _getId(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags root,
  ) => root.id;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags _setId(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags root,
    String value,
  ) => root.copyWith(id: value);

  static String _getValue(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags root,
  ) => root.value;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
  _setValue(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags root,
    String value,
  ) => root.copyWith(value: value);

  static DateTime _getCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags root,
  ) => root.createdAt;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
  _setCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags root,
  ) => root.updatedAt;

  static SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
  _setUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchCollectionsCollectionAssets] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchCollectionsCollectionAssetsFields.all`.
abstract final class SearchCatalogDataSearchCollectionsCollectionAssetsFields {
  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionAssets,
    DateTime
  >
  createdAt =
      ZorphyField<SearchCatalogDataSearchCollectionsCollectionAssets, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer:
            SearchCatalogDataSearchCollectionsCollectionAssets.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionAssets,
    DateTime
  >
  updatedAt =
      ZorphyField<SearchCatalogDataSearchCollectionsCollectionAssets, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer:
            SearchCatalogDataSearchCollectionsCollectionAssets.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionAssets,
    String
  >
  id = ZorphyField<SearchCatalogDataSearchCollectionsCollectionAssets, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: SearchCatalogDataSearchCollectionsCollectionAssets.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionAssets,
    String
  >
  name =
      ZorphyField<SearchCatalogDataSearchCollectionsCollectionAssets, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: SearchCatalogDataSearchCollectionsCollectionAssets.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionAssets,
    AssetType
  >
  type =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        AssetType
      >(
        name: 'type',
        jsonKey: 'type',
        pointer: SearchCatalogDataSearchCollectionsCollectionAssets.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionAssets,
    int
  >
  fileSize =
      ZorphyField<SearchCatalogDataSearchCollectionsCollectionAssets, int>(
        name: 'fileSize',
        jsonKey: 'fileSize',
        pointer:
            SearchCatalogDataSearchCollectionsCollectionAssets.fileSizePointer,
        get: _getFileSize,
        set: _setFileSize,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionAssets,
    String
  >
  mimeType =
      ZorphyField<SearchCatalogDataSearchCollectionsCollectionAssets, String>(
        name: 'mimeType',
        jsonKey: 'mimeType',
        pointer:
            SearchCatalogDataSearchCollectionsCollectionAssets.mimeTypePointer,
        get: _getMimeType,
        set: _setMimeType,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionAssets,
    int
  >
  width = ZorphyField<SearchCatalogDataSearchCollectionsCollectionAssets, int>(
    name: 'width',
    jsonKey: 'width',
    pointer: SearchCatalogDataSearchCollectionsCollectionAssets.widthPointer,
    get: _getWidth,
    set: _setWidth,
  );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionAssets,
    int
  >
  height = ZorphyField<SearchCatalogDataSearchCollectionsCollectionAssets, int>(
    name: 'height',
    jsonKey: 'height',
    pointer: SearchCatalogDataSearchCollectionsCollectionAssets.heightPointer,
    get: _getHeight,
    set: _setHeight,
  );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionAssets,
    String
  >
  source =
      ZorphyField<SearchCatalogDataSearchCollectionsCollectionAssets, String>(
        name: 'source',
        jsonKey: 'source',
        pointer:
            SearchCatalogDataSearchCollectionsCollectionAssets.sourcePointer,
        get: _getSource,
        set: _setSource,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionAssets,
    String
  >
  preview =
      ZorphyField<SearchCatalogDataSearchCollectionsCollectionAssets, String>(
        name: 'preview',
        jsonKey: 'preview',
        pointer:
            SearchCatalogDataSearchCollectionsCollectionAssets.previewPointer,
        get: _getPreview,
        set: _setPreview,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionAssets,
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint?
  >
  focalPoint =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint?
      >(
        name: 'focalPoint',
        jsonKey: 'focalPoint',
        pointer: SearchCatalogDataSearchCollectionsCollectionAssets
            .focalPointPointer,
        get: _getFocalPoint,
        set: _setFocalPoint,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionAssets,
    List<SearchCatalogDataSearchCollectionsCollectionAssetsTags>
  >
  tags =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        List<SearchCatalogDataSearchCollectionsCollectionAssetsTags>
      >(
        name: 'tags',
        jsonKey: 'tags',
        pointer: SearchCatalogDataSearchCollectionsCollectionAssets.tagsPointer,
        get: _getTags,
        set: _setTags,
      );

  static final List<
    ZorphyField<SearchCatalogDataSearchCollectionsCollectionAssets, Object?>
  >
  all = List.unmodifiable([
    createdAt.asObject,
    updatedAt.asObject,
    id.asObject,
    name.asObject,
    type.asObject,
    fileSize.asObject,
    mimeType.asObject,
    width.asObject,
    height.asObject,
    source.asObject,
    preview.asObject,
    focalPoint.asObject,
    tags.asObject,
  ]);

  static DateTime _getCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.createdAt;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.updatedAt;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static String _getId(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.id;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setId(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    String value,
  ) => root.copyWith(id: value);

  static String _getName(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.name;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setName(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    String value,
  ) => root.copyWith(name: value);

  static AssetType _getType(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.type;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setType(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    AssetType value,
  ) => root.copyWith(type: value);

  static int _getFileSize(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.fileSize;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setFileSize(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    int value,
  ) => root.copyWith(fileSize: value);

  static String _getMimeType(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.mimeType;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setMimeType(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    String value,
  ) => root.copyWith(mimeType: value);

  static int _getWidth(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.width;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setWidth(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    int value,
  ) => root.copyWith(width: value);

  static int _getHeight(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.height;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setHeight(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    int value,
  ) => root.copyWith(height: value);

  static String _getSource(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.source;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setSource(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    String value,
  ) => root.copyWith(source: value);

  static String _getPreview(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.preview;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setPreview(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    String value,
  ) => root.copyWith(preview: value);

  static SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint?
  _getFocalPoint(SearchCatalogDataSearchCollectionsCollectionAssets root) =>
      root.focalPoint;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setFocalPoint(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint? value,
  ) => root.copyWith(focalPoint: value);

  static List<SearchCatalogDataSearchCollectionsCollectionAssetsTags> _getTags(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
  ) => root.tags;

  static SearchCatalogDataSearchCollectionsCollectionAssets _setTags(
    SearchCatalogDataSearchCollectionsCollectionAssets root,
    List<SearchCatalogDataSearchCollectionsCollectionAssetsTags> value,
  ) => root.copyWith(tags: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointFields.all`.
abstract final class SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointFields {
  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
    double
  >
  x =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
        double
      >(
        name: 'x',
        jsonKey: 'x',
        pointer: SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint
            .xPointer,
        get: _getX,
        set: _setX,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
    double
  >
  y =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
        double
      >(
        name: 'y',
        jsonKey: 'y',
        pointer: SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint
            .yPointer,
        get: _getY,
        set: _setY,
      );

  static final List<
    ZorphyField<
      SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
      Object?
    >
  >
  all = List.unmodifiable([x.asObject, y.asObject]);

  static double _getX(
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint root,
  ) => root.x;

  static SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint _setX(
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint root,
    double value,
  ) => root.copyWith(x: value);

  static double _getY(
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint root,
  ) => root.y;

  static SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint _setY(
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint root,
    double value,
  ) => root.copyWith(y: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchCollectionsCollectionAssetsTags] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchCollectionsCollectionAssetsTagsFields.all`.
abstract final class SearchCatalogDataSearchCollectionsCollectionAssetsTagsFields {
  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionAssetsTags,
    String
  >
  id =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionAssetsTags,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer:
            SearchCatalogDataSearchCollectionsCollectionAssetsTags.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionAssetsTags,
    String
  >
  value =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionAssetsTags,
        String
      >(
        name: 'value',
        jsonKey: 'value',
        pointer:
            SearchCatalogDataSearchCollectionsCollectionAssetsTags.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionAssetsTags,
    DateTime
  >
  createdAt =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionAssetsTags,
        DateTime
      >(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: SearchCatalogDataSearchCollectionsCollectionAssetsTags
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionAssetsTags,
    DateTime
  >
  updatedAt =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionAssetsTags,
        DateTime
      >(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: SearchCatalogDataSearchCollectionsCollectionAssetsTags
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<
    ZorphyField<SearchCatalogDataSearchCollectionsCollectionAssetsTags, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    value.asObject,
    createdAt.asObject,
    updatedAt.asObject,
  ]);

  static String _getId(
    SearchCatalogDataSearchCollectionsCollectionAssetsTags root,
  ) => root.id;

  static SearchCatalogDataSearchCollectionsCollectionAssetsTags _setId(
    SearchCatalogDataSearchCollectionsCollectionAssetsTags root,
    String value,
  ) => root.copyWith(id: value);

  static String _getValue(
    SearchCatalogDataSearchCollectionsCollectionAssetsTags root,
  ) => root.value;

  static SearchCatalogDataSearchCollectionsCollectionAssetsTags _setValue(
    SearchCatalogDataSearchCollectionsCollectionAssetsTags root,
    String value,
  ) => root.copyWith(value: value);

  static DateTime _getCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionAssetsTags root,
  ) => root.createdAt;

  static SearchCatalogDataSearchCollectionsCollectionAssetsTags _setCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionAssetsTags root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionAssetsTags root,
  ) => root.updatedAt;

  static SearchCatalogDataSearchCollectionsCollectionAssetsTags _setUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionAssetsTags root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchCollectionsCollectionFilters] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchCollectionsCollectionFiltersFields.all`.
abstract final class SearchCatalogDataSearchCollectionsCollectionFiltersFields {
  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFilters,
    String
  >
  code =
      ZorphyField<SearchCatalogDataSearchCollectionsCollectionFilters, String>(
        name: 'code',
        jsonKey: 'code',
        pointer:
            SearchCatalogDataSearchCollectionsCollectionFilters.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFilters,
    List<SearchCatalogDataSearchCollectionsCollectionFiltersArgs>
  >
  args =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFilters,
        List<SearchCatalogDataSearchCollectionsCollectionFiltersArgs>
      >(
        name: 'args',
        jsonKey: 'args',
        pointer:
            SearchCatalogDataSearchCollectionsCollectionFilters.argsPointer,
        get: _getArgs,
        set: _setArgs,
      );

  static final List<
    ZorphyField<SearchCatalogDataSearchCollectionsCollectionFilters, Object?>
  >
  all = List.unmodifiable([code.asObject, args.asObject]);

  static String _getCode(
    SearchCatalogDataSearchCollectionsCollectionFilters root,
  ) => root.code;

  static SearchCatalogDataSearchCollectionsCollectionFilters _setCode(
    SearchCatalogDataSearchCollectionsCollectionFilters root,
    String value,
  ) => root.copyWith(code: value);

  static List<SearchCatalogDataSearchCollectionsCollectionFiltersArgs> _getArgs(
    SearchCatalogDataSearchCollectionsCollectionFilters root,
  ) => root.args;

  static SearchCatalogDataSearchCollectionsCollectionFilters _setArgs(
    SearchCatalogDataSearchCollectionsCollectionFilters root,
    List<SearchCatalogDataSearchCollectionsCollectionFiltersArgs> value,
  ) => root.copyWith(args: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchCollectionsCollectionFiltersArgs] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchCollectionsCollectionFiltersArgsFields.all`.
abstract final class SearchCatalogDataSearchCollectionsCollectionFiltersArgsFields {
  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs,
    String
  >
  name =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFiltersArgs,
        String
      >(
        name: 'name',
        jsonKey: 'name',
        pointer:
            SearchCatalogDataSearchCollectionsCollectionFiltersArgs.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs,
    String
  >
  value =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionFiltersArgs,
        String
      >(
        name: 'value',
        jsonKey: 'value',
        pointer: SearchCatalogDataSearchCollectionsCollectionFiltersArgs
            .valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static final List<
    ZorphyField<
      SearchCatalogDataSearchCollectionsCollectionFiltersArgs,
      Object?
    >
  >
  all = List.unmodifiable([name.asObject, value.asObject]);

  static String _getName(
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs root,
  ) => root.name;

  static SearchCatalogDataSearchCollectionsCollectionFiltersArgs _setName(
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs root,
    String value,
  ) => root.copyWith(name: value);

  static String _getValue(
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs root,
  ) => root.value;

  static SearchCatalogDataSearchCollectionsCollectionFiltersArgs _setValue(
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs root,
    String value,
  ) => root.copyWith(value: value);
}

/// Typed field descriptors over [SearchCatalogDataSearchCollectionsCollectionTranslations] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchCatalogDataSearchCollectionsCollectionTranslationsFields.all`.
abstract final class SearchCatalogDataSearchCollectionsCollectionTranslationsFields {
  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionTranslations,
    DateTime
  >
  createdAt =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        DateTime
      >(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: SearchCatalogDataSearchCollectionsCollectionTranslations
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionTranslations,
    DateTime
  >
  updatedAt =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        DateTime
      >(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: SearchCatalogDataSearchCollectionsCollectionTranslations
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionTranslations,
    String
  >
  id =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer:
            SearchCatalogDataSearchCollectionsCollectionTranslations.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionTranslations,
    LanguageCode
  >
  languageCode =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        LanguageCode
      >(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: SearchCatalogDataSearchCollectionsCollectionTranslations
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionTranslations,
    String
  >
  name =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        String
      >(
        name: 'name',
        jsonKey: 'name',
        pointer: SearchCatalogDataSearchCollectionsCollectionTranslations
            .namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionTranslations,
    String
  >
  slug =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        String
      >(
        name: 'slug',
        jsonKey: 'slug',
        pointer: SearchCatalogDataSearchCollectionsCollectionTranslations
            .slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static const ZorphyField<
    SearchCatalogDataSearchCollectionsCollectionTranslations,
    String
  >
  description =
      ZorphyField<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        String
      >(
        name: 'description',
        jsonKey: 'description',
        pointer: SearchCatalogDataSearchCollectionsCollectionTranslations
            .descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static final List<
    ZorphyField<
      SearchCatalogDataSearchCollectionsCollectionTranslations,
      Object?
    >
  >
  all = List.unmodifiable([
    createdAt.asObject,
    updatedAt.asObject,
    id.asObject,
    languageCode.asObject,
    name.asObject,
    slug.asObject,
    description.asObject,
  ]);

  static DateTime _getCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
  ) => root.createdAt;

  static SearchCatalogDataSearchCollectionsCollectionTranslations _setCreatedAt(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
  ) => root.updatedAt;

  static SearchCatalogDataSearchCollectionsCollectionTranslations _setUpdatedAt(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static String _getId(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
  ) => root.id;

  static SearchCatalogDataSearchCollectionsCollectionTranslations _setId(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
    String value,
  ) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
  ) => root.languageCode;

  static SearchCatalogDataSearchCollectionsCollectionTranslations
  _setLanguageCode(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
  ) => root.name;

  static SearchCatalogDataSearchCollectionsCollectionTranslations _setName(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
    String value,
  ) => root.copyWith(name: value);

  static String _getSlug(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
  ) => root.slug;

  static SearchCatalogDataSearchCollectionsCollectionTranslations _setSlug(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
    String value,
  ) => root.copyWith(slug: value);

  static String _getDescription(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
  ) => root.description;

  static SearchCatalogDataSearchCollectionsCollectionTranslations
  _setDescription(
    SearchCatalogDataSearchCollectionsCollectionTranslations root,
    String value,
  ) => root.copyWith(description: value);
}

/// The reflection-free value descriptor for [SearchCatalogVariables] (arrrrny/zorphy#1167).
final class _SearchCatalogVariablesDescriptor
    implements ZorphyValueDescriptor<SearchCatalogVariables> {
  const _SearchCatalogVariablesDescriptor._();

  static final List<ZorphyDescriptorField<SearchCatalogVariables, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SearchCatalogVariables, Object?>(
      'input',
      (entity) => entity.input,
      (entity, value) => entity.copyWith(input: value as SearchInput),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogVariables.inputPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogVariables.inputPointer,
  ];

  String get typeName {
    return 'SearchCatalogVariables';
  }

  List<ZorphyDescriptorField<SearchCatalogVariables, Object?>> get fields {
    return [
      ZorphyDescriptorField<SearchCatalogVariables, Object?>(
        'input',
        (entity) => entity.input,
        (entity, value) => entity.copyWith(input: value as SearchInput),
      ),
    ];
  }

  Map<String, Object?> toWire(SearchCatalogVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchCatalogVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SearchCatalogVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SearchCatalogVariables, Object?>?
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

/// The reflection-free value descriptor for [SearchCatalogData] (arrrrny/zorphy#1167).
final class _SearchCatalogDataDescriptor
    implements ZorphyValueDescriptor<SearchCatalogData> {
  const _SearchCatalogDataDescriptor._();

  static final List<ZorphyDescriptorField<SearchCatalogData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SearchCatalogData, Object?>(
      'items',
      (entity) => entity.search.items,
      (entity, value) => entity.copyWith(
        search: entity.search.copyWith(
          items: value as List<SearchCatalogDataSearchItems>,
        ),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogData, Object?>(
      'totalItems',
      (entity) => entity.search.totalItems,
      (entity, value) => entity.copyWith(
        search: entity.search.copyWith(totalItems: value as int),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogData, Object?>(
      'facetValues',
      (entity) => entity.search.facetValues,
      (entity, value) => entity.copyWith(
        search: entity.search.copyWith(
          facetValues: value as List<SearchCatalogDataSearchFacetValues>,
        ),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogData, Object?>(
      'collections',
      (entity) => entity.search.collections,
      (entity, value) => entity.copyWith(
        search: entity.search.copyWith(
          collections: value as List<SearchCatalogDataSearchCollections>,
        ),
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    '/search/items',
    '/search/totalItems',
    '/search/facetValues',
    '/search/collections',
  ];

  static final List<String> _descriptorWirePointers = [
    '/search/items',
    '/search/totalItems',
    '/search/facetValues',
    '/search/collections',
  ];

  String get typeName {
    return 'SearchCatalogData';
  }

  List<ZorphyDescriptorField<SearchCatalogData, Object?>> get fields {
    return [
      ZorphyDescriptorField<SearchCatalogData, Object?>(
        'search',
        (entity) => entity.search,
        (entity, value) =>
            entity.copyWith(search: value as SearchCatalogDataSearch),
      ),
    ];
  }

  Map<String, Object?> toWire(SearchCatalogData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchCatalogData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SearchCatalogData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SearchCatalogData, Object?>?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearch] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchDescriptor
    implements ZorphyValueDescriptor<SearchCatalogDataSearch> {
  const _SearchCatalogDataSearchDescriptor._();

  static final List<ZorphyDescriptorField<SearchCatalogDataSearch, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SearchCatalogDataSearch, Object?>(
      'items',
      (entity) => entity.items,
      (entity, value) =>
          entity.copyWith(items: value as List<SearchCatalogDataSearchItems>),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearch, Object?>(
      'totalItems',
      (entity) => entity.totalItems,
      (entity, value) => entity.copyWith(totalItems: value as int),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearch, Object?>(
      'facetValues',
      (entity) => entity.facetValues,
      (entity, value) => entity.copyWith(
        facetValues: value as List<SearchCatalogDataSearchFacetValues>,
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearch, Object?>(
      'collections',
      (entity) => entity.collections,
      (entity, value) => entity.copyWith(
        collections: value as List<SearchCatalogDataSearchCollections>,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearch.itemsPointer,
    SearchCatalogDataSearch.totalItemsPointer,
    SearchCatalogDataSearch.facetValuesPointer,
    SearchCatalogDataSearch.collectionsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearch.itemsPointer,
    SearchCatalogDataSearch.totalItemsPointer,
    SearchCatalogDataSearch.facetValuesPointer,
    SearchCatalogDataSearch.collectionsPointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearch';
  }

  List<ZorphyDescriptorField<SearchCatalogDataSearch, Object?>> get fields {
    return [
      ZorphyDescriptorField<SearchCatalogDataSearch, Object?>(
        'items',
        (entity) => entity.items,
        (entity, value) =>
            entity.copyWith(items: value as List<SearchCatalogDataSearchItems>),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearch, Object?>(
        'totalItems',
        (entity) => entity.totalItems,
        (entity, value) => entity.copyWith(totalItems: value as int),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearch, Object?>(
        'facetValues',
        (entity) => entity.facetValues,
        (entity, value) => entity.copyWith(
          facetValues: value as List<SearchCatalogDataSearchFacetValues>,
        ),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearch, Object?>(
        'collections',
        (entity) => entity.collections,
        (entity, value) => entity.copyWith(
          collections: value as List<SearchCatalogDataSearchCollections>,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(SearchCatalogDataSearch entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchCatalogDataSearch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearch.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SearchCatalogDataSearch, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SearchCatalogDataSearch, Object?>?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchItems] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchItemsDescriptor
    implements ZorphyValueDescriptor<SearchCatalogDataSearchItems> {
  const _SearchCatalogDataSearchItemsDescriptor._();

  static final List<
    ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'sku',
      (entity) => entity.sku,
      (entity, value) => entity.copyWith(sku: value as String),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'slug',
      (entity) => entity.slug,
      (entity, value) => entity.copyWith(slug: value as String),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'productId',
      (entity) => entity.productId,
      (entity, value) => entity.copyWith(productId: value as String),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'productName',
      (entity) => entity.productName,
      (entity, value) => entity.copyWith(productName: value as String),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'id',
      (entity) => entity.productAsset != null ? entity.productAsset!.id : null,
      (entity, value) => entity.productAsset != null
          ? entity.copyWith(
              productAsset: entity.productAsset!.copyWith(id: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'preview',
      (entity) =>
          entity.productAsset != null ? entity.productAsset!.preview : null,
      (entity, value) => entity.productAsset != null
          ? entity.copyWith(
              productAsset: entity.productAsset!.copyWith(
                preview: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'x',
      (entity) =>
          entity.productAsset != null && entity.productAsset!.focalPoint != null
          ? entity.productAsset!.focalPoint!.x
          : null,
      (entity, value) =>
          entity.productAsset != null && entity.productAsset!.focalPoint != null
          ? entity.copyWith(
              productAsset: entity.productAsset!.copyWith(
                focalPoint: entity.productAsset!.focalPoint!.copyWith(
                  x: value as double,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'y',
      (entity) =>
          entity.productAsset != null && entity.productAsset!.focalPoint != null
          ? entity.productAsset!.focalPoint!.y
          : null,
      (entity, value) =>
          entity.productAsset != null && entity.productAsset!.focalPoint != null
          ? entity.copyWith(
              productAsset: entity.productAsset!.copyWith(
                focalPoint: entity.productAsset!.focalPoint!.copyWith(
                  y: value as double,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'productVariantId',
      (entity) => entity.productVariantId,
      (entity, value) => entity.copyWith(productVariantId: value as String),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'productVariantName',
      (entity) => entity.productVariantName,
      (entity, value) => entity.copyWith(productVariantName: value as String),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'id',
      (entity) => entity.productVariantAsset != null
          ? entity.productVariantAsset!.id
          : null,
      (entity, value) => entity.productVariantAsset != null
          ? entity.copyWith(
              productVariantAsset: entity.productVariantAsset!.copyWith(
                id: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'preview',
      (entity) => entity.productVariantAsset != null
          ? entity.productVariantAsset!.preview
          : null,
      (entity, value) => entity.productVariantAsset != null
          ? entity.copyWith(
              productVariantAsset: entity.productVariantAsset!.copyWith(
                preview: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'x',
      (entity) =>
          entity.productVariantAsset != null &&
              entity.productVariantAsset!.focalPoint != null
          ? entity.productVariantAsset!.focalPoint!.x
          : null,
      (entity, value) =>
          entity.productVariantAsset != null &&
              entity.productVariantAsset!.focalPoint != null
          ? entity.copyWith(
              productVariantAsset: entity.productVariantAsset!.copyWith(
                focalPoint: entity.productVariantAsset!.focalPoint!.copyWith(
                  x: value as double,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'y',
      (entity) =>
          entity.productVariantAsset != null &&
              entity.productVariantAsset!.focalPoint != null
          ? entity.productVariantAsset!.focalPoint!.y
          : null,
      (entity, value) =>
          entity.productVariantAsset != null &&
              entity.productVariantAsset!.focalPoint != null
          ? entity.copyWith(
              productVariantAsset: entity.productVariantAsset!.copyWith(
                focalPoint: entity.productVariantAsset!.focalPoint!.copyWith(
                  y: value as double,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'price',
      (entity) => entity.price,
      (entity, value) => entity.copyWith(price: value as SearchResultPrice),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'priceWithTax',
      (entity) => entity.priceWithTax,
      (entity, value) =>
          entity.copyWith(priceWithTax: value as SearchResultPrice),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'currencyCode',
      (entity) => entity.currencyCode,
      (entity, value) => entity.copyWith(currencyCode: value as CurrencyCode),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'facetIds',
      (entity) => entity.facetIds,
      (entity, value) => entity.copyWith(facetIds: value as List<String>),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'facetValueIds',
      (entity) => entity.facetValueIds,
      (entity, value) => entity.copyWith(facetValueIds: value as List<String>),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'collectionIds',
      (entity) => entity.collectionIds,
      (entity, value) => entity.copyWith(collectionIds: value as List<String>),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'score',
      (entity) => entity.score,
      (entity, value) => entity.copyWith(score: value as double),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
      'inStock',
      (entity) => entity.inStock,
      (entity, value) => entity.copyWith(inStock: value as bool),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearchItems.skuPointer,
    SearchCatalogDataSearchItems.slugPointer,
    SearchCatalogDataSearchItems.productIdPointer,
    SearchCatalogDataSearchItems.productNamePointer,
    '/productAsset/id',
    '/productAsset/preview',
    '/productAsset/focalPoint/x',
    '/productAsset/focalPoint/y',
    SearchCatalogDataSearchItems.productVariantIdPointer,
    SearchCatalogDataSearchItems.productVariantNamePointer,
    '/productVariantAsset/id',
    '/productVariantAsset/preview',
    '/productVariantAsset/focalPoint/x',
    '/productVariantAsset/focalPoint/y',
    SearchCatalogDataSearchItems.pricePointer,
    SearchCatalogDataSearchItems.priceWithTaxPointer,
    SearchCatalogDataSearchItems.currencyCodePointer,
    SearchCatalogDataSearchItems.descriptionPointer,
    SearchCatalogDataSearchItems.facetIdsPointer,
    SearchCatalogDataSearchItems.facetValueIdsPointer,
    SearchCatalogDataSearchItems.collectionIdsPointer,
    SearchCatalogDataSearchItems.scorePointer,
    SearchCatalogDataSearchItems.inStockPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearchItems.skuPointer,
    SearchCatalogDataSearchItems.slugPointer,
    SearchCatalogDataSearchItems.productIdPointer,
    SearchCatalogDataSearchItems.productNamePointer,
    '/productAsset/id',
    '/productAsset/preview',
    '/productAsset/focalPoint/x',
    '/productAsset/focalPoint/y',
    SearchCatalogDataSearchItems.productVariantIdPointer,
    SearchCatalogDataSearchItems.productVariantNamePointer,
    '/productVariantAsset/id',
    '/productVariantAsset/preview',
    '/productVariantAsset/focalPoint/x',
    '/productVariantAsset/focalPoint/y',
    SearchCatalogDataSearchItems.pricePointer,
    SearchCatalogDataSearchItems.priceWithTaxPointer,
    SearchCatalogDataSearchItems.currencyCodePointer,
    SearchCatalogDataSearchItems.descriptionPointer,
    SearchCatalogDataSearchItems.facetIdsPointer,
    SearchCatalogDataSearchItems.facetValueIdsPointer,
    SearchCatalogDataSearchItems.collectionIdsPointer,
    SearchCatalogDataSearchItems.scorePointer,
    SearchCatalogDataSearchItems.inStockPointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearchItems';
  }

  List<ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
        'sku',
        (entity) => entity.sku,
        (entity, value) => entity.copyWith(sku: value as String),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as String),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
        'productId',
        (entity) => entity.productId,
        (entity, value) => entity.copyWith(productId: value as String),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
        'productName',
        (entity) => entity.productName,
        (entity, value) => entity.copyWith(productName: value as String),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
        'productAsset',
        (entity) => entity.productAsset,
        (entity, value) => entity.copyWith(
          productAsset: value as SearchCatalogDataSearchItemsProductAsset?,
        ),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
        'productVariantId',
        (entity) => entity.productVariantId,
        (entity, value) => entity.copyWith(productVariantId: value as String),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
        'productVariantName',
        (entity) => entity.productVariantName,
        (entity, value) => entity.copyWith(productVariantName: value as String),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
        'productVariantAsset',
        (entity) => entity.productVariantAsset,
        (entity, value) => entity.copyWith(
          productVariantAsset:
              value as SearchCatalogDataSearchItemsProductVariantAsset?,
        ),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
        'price',
        (entity) => entity.price,
        (entity, value) => entity.copyWith(price: value as SearchResultPrice),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
        'priceWithTax',
        (entity) => entity.priceWithTax,
        (entity, value) =>
            entity.copyWith(priceWithTax: value as SearchResultPrice),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
        'currencyCode',
        (entity) => entity.currencyCode,
        (entity, value) => entity.copyWith(currencyCode: value as CurrencyCode),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
        'facetIds',
        (entity) => entity.facetIds,
        (entity, value) => entity.copyWith(facetIds: value as List<String>),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
        'facetValueIds',
        (entity) => entity.facetValueIds,
        (entity, value) =>
            entity.copyWith(facetValueIds: value as List<String>),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
        'collectionIds',
        (entity) => entity.collectionIds,
        (entity, value) =>
            entity.copyWith(collectionIds: value as List<String>),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
        'score',
        (entity) => entity.score,
        (entity, value) => entity.copyWith(score: value as double),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>(
        'inStock',
        (entity) => entity.inStock,
        (entity, value) => entity.copyWith(inStock: value as bool),
      ),
    ];
  }

  Map<String, Object?> toWire(SearchCatalogDataSearchItems entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchCatalogDataSearchItems> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchItems.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SearchCatalogDataSearchItems, Object?>?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchItemsProductAsset] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchItemsProductAssetDescriptor
    implements ZorphyValueDescriptor<SearchCatalogDataSearchItemsProductAsset> {
  const _SearchCatalogDataSearchItemsProductAssetDescriptor._();

  static final List<
    ZorphyDescriptorField<SearchCatalogDataSearchItemsProductAsset, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<SearchCatalogDataSearchItemsProductAsset, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItemsProductAsset, Object?>(
      'preview',
      (entity) => entity.preview,
      (entity, value) => entity.copyWith(preview: value as String),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItemsProductAsset, Object?>(
      'x',
      (entity) => entity.focalPoint != null ? entity.focalPoint!.x : null,
      (entity, value) => entity.focalPoint != null
          ? entity.copyWith(
              focalPoint: entity.focalPoint!.copyWith(x: value as double),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchItemsProductAsset, Object?>(
      'y',
      (entity) => entity.focalPoint != null ? entity.focalPoint!.y : null,
      (entity, value) => entity.focalPoint != null
          ? entity.copyWith(
              focalPoint: entity.focalPoint!.copyWith(y: value as double),
            )
          : entity,
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearchItemsProductAsset.idPointer,
    SearchCatalogDataSearchItemsProductAsset.previewPointer,
    '/focalPoint/x',
    '/focalPoint/y',
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearchItemsProductAsset.idPointer,
    SearchCatalogDataSearchItemsProductAsset.previewPointer,
    '/focalPoint/x',
    '/focalPoint/y',
  ];

  String get typeName {
    return 'SearchCatalogDataSearchItemsProductAsset';
  }

  List<ZorphyDescriptorField<SearchCatalogDataSearchItemsProductAsset, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<SearchCatalogDataSearchItemsProductAsset, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchItemsProductAsset, Object?>(
        'preview',
        (entity) => entity.preview,
        (entity, value) => entity.copyWith(preview: value as String),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchItemsProductAsset, Object?>(
        'focalPoint',
        (entity) => entity.focalPoint,
        (entity, value) => entity.copyWith(
          focalPoint:
              value as SearchCatalogDataSearchItemsProductAssetFocalPoint?,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(SearchCatalogDataSearchItemsProductAsset entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchCatalogDataSearchItemsProductAsset> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchItemsProductAsset.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SearchCatalogDataSearchItemsProductAsset, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SearchCatalogDataSearchItemsProductAsset,
    Object?
  >?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchItemsProductAssetFocalPoint] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchItemsProductAssetFocalPointDescriptor
    implements
        ZorphyValueDescriptor<
          SearchCatalogDataSearchItemsProductAssetFocalPoint
        > {
  const _SearchCatalogDataSearchItemsProductAssetFocalPointDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchItemsProductAssetFocalPoint,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SearchCatalogDataSearchItemsProductAssetFocalPoint,
      Object?
    >(
      'x',
      (entity) => entity.x,
      (entity, value) => entity.copyWith(x: value as double),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchItemsProductAssetFocalPoint,
      Object?
    >(
      'y',
      (entity) => entity.y,
      (entity, value) => entity.copyWith(y: value as double),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearchItemsProductAssetFocalPoint.xPointer,
    SearchCatalogDataSearchItemsProductAssetFocalPoint.yPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearchItemsProductAssetFocalPoint.xPointer,
    SearchCatalogDataSearchItemsProductAssetFocalPoint.yPointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearchItemsProductAssetFocalPoint';
  }

  List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchItemsProductAssetFocalPoint,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SearchCatalogDataSearchItemsProductAssetFocalPoint,
        Object?
      >(
        'x',
        (entity) => entity.x,
        (entity, value) => entity.copyWith(x: value as double),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchItemsProductAssetFocalPoint,
        Object?
      >(
        'y',
        (entity) => entity.y,
        (entity, value) => entity.copyWith(y: value as double),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SearchCatalogDataSearchItemsProductAssetFocalPoint entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchCatalogDataSearchItemsProductAssetFocalPoint>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchItemsProductAssetFocalPoint.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    SearchCatalogDataSearchItemsProductAssetFocalPoint,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SearchCatalogDataSearchItemsProductAssetFocalPoint,
    Object?
  >?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchItemsProductVariantAsset] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchItemsProductVariantAssetDescriptor
    implements
        ZorphyValueDescriptor<SearchCatalogDataSearchItemsProductVariantAsset> {
  const _SearchCatalogDataSearchItemsProductVariantAssetDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchItemsProductVariantAsset,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SearchCatalogDataSearchItemsProductVariantAsset,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchItemsProductVariantAsset,
      Object?
    >(
      'preview',
      (entity) => entity.preview,
      (entity, value) => entity.copyWith(preview: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchItemsProductVariantAsset,
      Object?
    >(
      'x',
      (entity) => entity.focalPoint != null ? entity.focalPoint!.x : null,
      (entity, value) => entity.focalPoint != null
          ? entity.copyWith(
              focalPoint: entity.focalPoint!.copyWith(x: value as double),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchItemsProductVariantAsset,
      Object?
    >(
      'y',
      (entity) => entity.focalPoint != null ? entity.focalPoint!.y : null,
      (entity, value) => entity.focalPoint != null
          ? entity.copyWith(
              focalPoint: entity.focalPoint!.copyWith(y: value as double),
            )
          : entity,
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearchItemsProductVariantAsset.idPointer,
    SearchCatalogDataSearchItemsProductVariantAsset.previewPointer,
    '/focalPoint/x',
    '/focalPoint/y',
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearchItemsProductVariantAsset.idPointer,
    SearchCatalogDataSearchItemsProductVariantAsset.previewPointer,
    '/focalPoint/x',
    '/focalPoint/y',
  ];

  String get typeName {
    return 'SearchCatalogDataSearchItemsProductVariantAsset';
  }

  List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchItemsProductVariantAsset,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SearchCatalogDataSearchItemsProductVariantAsset,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchItemsProductVariantAsset,
        Object?
      >(
        'preview',
        (entity) => entity.preview,
        (entity, value) => entity.copyWith(preview: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchItemsProductVariantAsset,
        Object?
      >(
        'focalPoint',
        (entity) => entity.focalPoint,
        (entity, value) => entity.copyWith(
          focalPoint:
              value
                  as SearchCatalogDataSearchItemsProductVariantAssetFocalPoint?,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SearchCatalogDataSearchItemsProductVariantAsset entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchCatalogDataSearchItemsProductVariantAsset>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchItemsProductVariantAsset.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    SearchCatalogDataSearchItemsProductVariantAsset,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SearchCatalogDataSearchItemsProductVariantAsset,
    Object?
  >?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchItemsProductVariantAssetFocalPoint] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchItemsProductVariantAssetFocalPointDescriptor
    implements
        ZorphyValueDescriptor<
          SearchCatalogDataSearchItemsProductVariantAssetFocalPoint
        > {
  const _SearchCatalogDataSearchItemsProductVariantAssetFocalPointDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchItemsProductVariantAssetFocalPoint,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SearchCatalogDataSearchItemsProductVariantAssetFocalPoint,
      Object?
    >(
      'x',
      (entity) => entity.x,
      (entity, value) => entity.copyWith(x: value as double),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchItemsProductVariantAssetFocalPoint,
      Object?
    >(
      'y',
      (entity) => entity.y,
      (entity, value) => entity.copyWith(y: value as double),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint.xPointer,
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint.yPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint.xPointer,
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint.yPointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearchItemsProductVariantAssetFocalPoint';
  }

  List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchItemsProductVariantAssetFocalPoint,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SearchCatalogDataSearchItemsProductVariantAssetFocalPoint,
        Object?
      >(
        'x',
        (entity) => entity.x,
        (entity, value) => entity.copyWith(x: value as double),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchItemsProductVariantAssetFocalPoint,
        Object?
      >(
        'y',
        (entity) => entity.y,
        (entity, value) => entity.copyWith(y: value as double),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchItemsProductVariantAssetFocalPoint.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SearchCatalogDataSearchItemsProductVariantAssetFocalPoint,
    Object?
  >?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchFacetValues] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchFacetValuesDescriptor
    implements ZorphyValueDescriptor<SearchCatalogDataSearchFacetValues> {
  const _SearchCatalogDataSearchFacetValuesDescriptor._();

  static final List<
    ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>(
      'id',
      (entity) => entity.facetValue.id,
      (entity, value) => entity.copyWith(
        facetValue: entity.facetValue.copyWith(id: value as String),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>(
      'createdAt',
      (entity) => entity.facetValue.createdAt,
      (entity, value) => entity.copyWith(
        facetValue: entity.facetValue.copyWith(createdAt: value as DateTime),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>(
      'updatedAt',
      (entity) => entity.facetValue.updatedAt,
      (entity, value) => entity.copyWith(
        facetValue: entity.facetValue.copyWith(updatedAt: value as DateTime),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>(
      'languageCode',
      (entity) => entity.facetValue.languageCode,
      (entity, value) => entity.copyWith(
        facetValue: entity.facetValue.copyWith(
          languageCode: value as LanguageCode,
        ),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>(
      'id',
      (entity) => entity.facetValue.facet.id,
      (entity, value) => entity.copyWith(
        facetValue: entity.facetValue.copyWith(
          facet: entity.facetValue.facet.copyWith(id: value as String),
        ),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>(
      'createdAt',
      (entity) => entity.facetValue.facet.createdAt,
      (entity, value) => entity.copyWith(
        facetValue: entity.facetValue.copyWith(
          facet: entity.facetValue.facet.copyWith(createdAt: value as DateTime),
        ),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>(
      'updatedAt',
      (entity) => entity.facetValue.facet.updatedAt,
      (entity, value) => entity.copyWith(
        facetValue: entity.facetValue.copyWith(
          facet: entity.facetValue.facet.copyWith(updatedAt: value as DateTime),
        ),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>(
      'languageCode',
      (entity) => entity.facetValue.facet.languageCode,
      (entity, value) => entity.copyWith(
        facetValue: entity.facetValue.copyWith(
          facet: entity.facetValue.facet.copyWith(
            languageCode: value as LanguageCode,
          ),
        ),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>(
      'code',
      (entity) => entity.facetValue.facet.code,
      (entity, value) => entity.copyWith(
        facetValue: entity.facetValue.copyWith(
          facet: entity.facetValue.facet.copyWith(code: value as String),
        ),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>(
      'name',
      (entity) => entity.facetValue.facet.name,
      (entity, value) => entity.copyWith(
        facetValue: entity.facetValue.copyWith(
          facet: entity.facetValue.facet.copyWith(name: value as String),
        ),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>(
      'facetId',
      (entity) => entity.facetValue.facetId,
      (entity, value) => entity.copyWith(
        facetValue: entity.facetValue.copyWith(facetId: value as String),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>(
      'name',
      (entity) => entity.facetValue.name,
      (entity, value) => entity.copyWith(
        facetValue: entity.facetValue.copyWith(name: value as String),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>(
      'code',
      (entity) => entity.facetValue.code,
      (entity, value) => entity.copyWith(
        facetValue: entity.facetValue.copyWith(code: value as String),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>(
      'translations',
      (entity) => entity.facetValue.translations,
      (entity, value) => entity.copyWith(
        facetValue: entity.facetValue.copyWith(
          translations:
              value
                  as List<
                    SearchCatalogDataSearchFacetValuesFacetValueTranslations
                  >,
        ),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>(
      'count',
      (entity) => entity.count,
      (entity, value) => entity.copyWith(count: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    '/facetValue/id',
    '/facetValue/createdAt',
    '/facetValue/updatedAt',
    '/facetValue/languageCode',
    '/facetValue/facet/id',
    '/facetValue/facet/createdAt',
    '/facetValue/facet/updatedAt',
    '/facetValue/facet/languageCode',
    '/facetValue/facet/code',
    '/facetValue/facet/name',
    '/facetValue/facetId',
    '/facetValue/name',
    '/facetValue/code',
    '/facetValue/translations',
    SearchCatalogDataSearchFacetValues.countPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    '/facetValue/id',
    '/facetValue/createdAt',
    '/facetValue/updatedAt',
    '/facetValue/languageCode',
    '/facetValue/facet/id',
    '/facetValue/facet/createdAt',
    '/facetValue/facet/updatedAt',
    '/facetValue/facet/languageCode',
    '/facetValue/facet/code',
    '/facetValue/facet/name',
    '/facetValue/facetId',
    '/facetValue/name',
    '/facetValue/code',
    '/facetValue/translations',
    SearchCatalogDataSearchFacetValues.countPointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearchFacetValues';
  }

  List<ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>(
        'facetValue',
        (entity) => entity.facetValue,
        (entity, value) => entity.copyWith(
          facetValue: value as SearchCatalogDataSearchFacetValuesFacetValue,
        ),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>(
        'count',
        (entity) => entity.count,
        (entity, value) => entity.copyWith(count: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(SearchCatalogDataSearchFacetValues entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchCatalogDataSearchFacetValues> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchFacetValues.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SearchCatalogDataSearchFacetValues, Object?>?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchFacetValuesFacetValue] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchFacetValuesFacetValueDescriptor
    implements
        ZorphyValueDescriptor<SearchCatalogDataSearchFacetValuesFacetValue> {
  const _SearchCatalogDataSearchFacetValuesFacetValueDescriptor._();

  static final List<
    ZorphyDescriptorField<SearchCatalogDataSearchFacetValuesFacetValue, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValue,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValue,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValue,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValue,
      Object?
    >(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValue,
      Object?
    >(
      'id',
      (entity) => entity.facet.id,
      (entity, value) =>
          entity.copyWith(facet: entity.facet.copyWith(id: value as String)),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValue,
      Object?
    >(
      'createdAt',
      (entity) => entity.facet.createdAt,
      (entity, value) => entity.copyWith(
        facet: entity.facet.copyWith(createdAt: value as DateTime),
      ),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValue,
      Object?
    >(
      'updatedAt',
      (entity) => entity.facet.updatedAt,
      (entity, value) => entity.copyWith(
        facet: entity.facet.copyWith(updatedAt: value as DateTime),
      ),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValue,
      Object?
    >(
      'languageCode',
      (entity) => entity.facet.languageCode,
      (entity, value) => entity.copyWith(
        facet: entity.facet.copyWith(languageCode: value as LanguageCode),
      ),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValue,
      Object?
    >(
      'code',
      (entity) => entity.facet.code,
      (entity, value) =>
          entity.copyWith(facet: entity.facet.copyWith(code: value as String)),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValue,
      Object?
    >(
      'name',
      (entity) => entity.facet.name,
      (entity, value) =>
          entity.copyWith(facet: entity.facet.copyWith(name: value as String)),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValue,
      Object?
    >(
      'facetId',
      (entity) => entity.facetId,
      (entity, value) => entity.copyWith(facetId: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValue,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValue,
      Object?
    >(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValue,
      Object?
    >(
      'translations',
      (entity) => entity.translations,
      (entity, value) => entity.copyWith(
        translations:
            value
                as List<
                  SearchCatalogDataSearchFacetValuesFacetValueTranslations
                >,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearchFacetValuesFacetValue.idPointer,
    SearchCatalogDataSearchFacetValuesFacetValue.createdAtPointer,
    SearchCatalogDataSearchFacetValuesFacetValue.updatedAtPointer,
    SearchCatalogDataSearchFacetValuesFacetValue.languageCodePointer,
    '/facet/id',
    '/facet/createdAt',
    '/facet/updatedAt',
    '/facet/languageCode',
    '/facet/code',
    '/facet/name',
    SearchCatalogDataSearchFacetValuesFacetValue.facetIdPointer,
    SearchCatalogDataSearchFacetValuesFacetValue.namePointer,
    SearchCatalogDataSearchFacetValuesFacetValue.codePointer,
    SearchCatalogDataSearchFacetValuesFacetValue.translationsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearchFacetValuesFacetValue.idPointer,
    SearchCatalogDataSearchFacetValuesFacetValue.createdAtPointer,
    SearchCatalogDataSearchFacetValuesFacetValue.updatedAtPointer,
    SearchCatalogDataSearchFacetValuesFacetValue.languageCodePointer,
    '/facet/id',
    '/facet/createdAt',
    '/facet/updatedAt',
    '/facet/languageCode',
    '/facet/code',
    '/facet/name',
    SearchCatalogDataSearchFacetValuesFacetValue.facetIdPointer,
    SearchCatalogDataSearchFacetValuesFacetValue.namePointer,
    SearchCatalogDataSearchFacetValuesFacetValue.codePointer,
    SearchCatalogDataSearchFacetValuesFacetValue.translationsPointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearchFacetValuesFacetValue';
  }

  List<
    ZorphyDescriptorField<SearchCatalogDataSearchFacetValuesFacetValue, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValue,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValue,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValue,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValue,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValue,
        Object?
      >(
        'facet',
        (entity) => entity.facet,
        (entity, value) => entity.copyWith(
          facet: value as SearchCatalogDataSearchFacetValuesFacetValueFacet,
        ),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValue,
        Object?
      >(
        'facetId',
        (entity) => entity.facetId,
        (entity, value) => entity.copyWith(facetId: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValue,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValue,
        Object?
      >(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValue,
        Object?
      >(
        'translations',
        (entity) => entity.translations,
        (entity, value) => entity.copyWith(
          translations:
              value
                  as List<
                    SearchCatalogDataSearchFacetValuesFacetValueTranslations
                  >,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SearchCatalogDataSearchFacetValuesFacetValue entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchCatalogDataSearchFacetValuesFacetValue> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchFacetValuesFacetValue.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<SearchCatalogDataSearchFacetValuesFacetValue, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SearchCatalogDataSearchFacetValuesFacetValue,
    Object?
  >?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchFacetValuesFacetValueFacet] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchFacetValuesFacetValueFacetDescriptor
    implements
        ZorphyValueDescriptor<
          SearchCatalogDataSearchFacetValuesFacetValueFacet
        > {
  const _SearchCatalogDataSearchFacetValuesFacetValueFacetDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValueFacet,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValueFacet,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValueFacet,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValueFacet,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValueFacet,
      Object?
    >(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValueFacet,
      Object?
    >(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValueFacet,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearchFacetValuesFacetValueFacet.idPointer,
    SearchCatalogDataSearchFacetValuesFacetValueFacet.createdAtPointer,
    SearchCatalogDataSearchFacetValuesFacetValueFacet.updatedAtPointer,
    SearchCatalogDataSearchFacetValuesFacetValueFacet.languageCodePointer,
    SearchCatalogDataSearchFacetValuesFacetValueFacet.codePointer,
    SearchCatalogDataSearchFacetValuesFacetValueFacet.namePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearchFacetValuesFacetValueFacet.idPointer,
    SearchCatalogDataSearchFacetValuesFacetValueFacet.createdAtPointer,
    SearchCatalogDataSearchFacetValuesFacetValueFacet.updatedAtPointer,
    SearchCatalogDataSearchFacetValuesFacetValueFacet.languageCodePointer,
    SearchCatalogDataSearchFacetValuesFacetValueFacet.codePointer,
    SearchCatalogDataSearchFacetValuesFacetValueFacet.namePointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearchFacetValuesFacetValueFacet';
  }

  List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValueFacet,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValueFacet,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValueFacet,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValueFacet,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValueFacet,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValueFacet,
        Object?
      >(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValueFacet,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SearchCatalogDataSearchFacetValuesFacetValueFacet entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchCatalogDataSearchFacetValuesFacetValueFacet>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchFacetValuesFacetValueFacet.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    SearchCatalogDataSearchFacetValuesFacetValueFacet,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SearchCatalogDataSearchFacetValuesFacetValueFacet,
    Object?
  >?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchFacetValuesFacetValueTranslations] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchFacetValuesFacetValueTranslationsDescriptor
    implements
        ZorphyValueDescriptor<
          SearchCatalogDataSearchFacetValuesFacetValueTranslations
        > {
  const _SearchCatalogDataSearchFacetValuesFacetValueTranslationsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValueTranslations,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValueTranslations,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValueTranslations,
      Object?
    >(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValueTranslations,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValueTranslations,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValueTranslations,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearchFacetValuesFacetValueTranslations.idPointer,
    SearchCatalogDataSearchFacetValuesFacetValueTranslations
        .languageCodePointer,
    SearchCatalogDataSearchFacetValuesFacetValueTranslations.namePointer,
    SearchCatalogDataSearchFacetValuesFacetValueTranslations.createdAtPointer,
    SearchCatalogDataSearchFacetValuesFacetValueTranslations.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearchFacetValuesFacetValueTranslations.idPointer,
    SearchCatalogDataSearchFacetValuesFacetValueTranslations
        .languageCodePointer,
    SearchCatalogDataSearchFacetValuesFacetValueTranslations.namePointer,
    SearchCatalogDataSearchFacetValuesFacetValueTranslations.createdAtPointer,
    SearchCatalogDataSearchFacetValuesFacetValueTranslations.updatedAtPointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearchFacetValuesFacetValueTranslations';
  }

  List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchFacetValuesFacetValueTranslations,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValueTranslations,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValueTranslations,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValueTranslations,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValueTranslations,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchFacetValuesFacetValueTranslations,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SearchCatalogDataSearchFacetValuesFacetValueTranslations entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchCatalogDataSearchFacetValuesFacetValueTranslations>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchFacetValuesFacetValueTranslations.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    SearchCatalogDataSearchFacetValuesFacetValueTranslations,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SearchCatalogDataSearchFacetValuesFacetValueTranslations,
    Object?
  >?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchCollections] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchCollectionsDescriptor
    implements ZorphyValueDescriptor<SearchCatalogDataSearchCollections> {
  const _SearchCatalogDataSearchCollectionsDescriptor._();

  static final List<
    ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'id',
      (entity) => entity.collection.id,
      (entity, value) => entity.copyWith(
        collection: entity.collection.copyWith(id: value as String),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'createdAt',
      (entity) => entity.collection.createdAt,
      (entity, value) => entity.copyWith(
        collection: entity.collection.copyWith(createdAt: value as DateTime),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'updatedAt',
      (entity) => entity.collection.updatedAt,
      (entity, value) => entity.copyWith(
        collection: entity.collection.copyWith(updatedAt: value as DateTime),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'languageCode',
      (entity) => entity.collection.languageCode,
      (entity, value) => entity.copyWith(
        collection: entity.collection.copyWith(
          languageCode: value as LanguageCode?,
        ),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'name',
      (entity) => entity.collection.name,
      (entity, value) => entity.copyWith(
        collection: entity.collection.copyWith(name: value as String),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'slug',
      (entity) => entity.collection.slug,
      (entity, value) => entity.copyWith(
        collection: entity.collection.copyWith(slug: value as String),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'breadcrumbs',
      (entity) => entity.collection.breadcrumbs,
      (entity, value) => entity.copyWith(
        collection: entity.collection.copyWith(
          breadcrumbs:
              value
                  as List<
                    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs
                  >,
        ),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'position',
      (entity) => entity.collection.position,
      (entity, value) => entity.copyWith(
        collection: entity.collection.copyWith(position: value as int),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'description',
      (entity) => entity.collection.description,
      (entity, value) => entity.copyWith(
        collection: entity.collection.copyWith(description: value as String),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'createdAt',
      (entity) => entity.collection.featuredAsset != null
          ? entity.collection.featuredAsset!.createdAt
          : null,
      (entity, value) => entity.collection.featuredAsset != null
          ? entity.copyWith(
              collection: entity.collection.copyWith(
                featuredAsset: entity.collection.featuredAsset!.copyWith(
                  createdAt: value as DateTime,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'updatedAt',
      (entity) => entity.collection.featuredAsset != null
          ? entity.collection.featuredAsset!.updatedAt
          : null,
      (entity, value) => entity.collection.featuredAsset != null
          ? entity.copyWith(
              collection: entity.collection.copyWith(
                featuredAsset: entity.collection.featuredAsset!.copyWith(
                  updatedAt: value as DateTime,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'id',
      (entity) => entity.collection.featuredAsset != null
          ? entity.collection.featuredAsset!.id
          : null,
      (entity, value) => entity.collection.featuredAsset != null
          ? entity.copyWith(
              collection: entity.collection.copyWith(
                featuredAsset: entity.collection.featuredAsset!.copyWith(
                  id: value as String,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'name',
      (entity) => entity.collection.featuredAsset != null
          ? entity.collection.featuredAsset!.name
          : null,
      (entity, value) => entity.collection.featuredAsset != null
          ? entity.copyWith(
              collection: entity.collection.copyWith(
                featuredAsset: entity.collection.featuredAsset!.copyWith(
                  name: value as String,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'type',
      (entity) => entity.collection.featuredAsset != null
          ? entity.collection.featuredAsset!.type
          : null,
      (entity, value) => entity.collection.featuredAsset != null
          ? entity.copyWith(
              collection: entity.collection.copyWith(
                featuredAsset: entity.collection.featuredAsset!.copyWith(
                  type: value as AssetType,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'fileSize',
      (entity) => entity.collection.featuredAsset != null
          ? entity.collection.featuredAsset!.fileSize
          : null,
      (entity, value) => entity.collection.featuredAsset != null
          ? entity.copyWith(
              collection: entity.collection.copyWith(
                featuredAsset: entity.collection.featuredAsset!.copyWith(
                  fileSize: value as int,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'mimeType',
      (entity) => entity.collection.featuredAsset != null
          ? entity.collection.featuredAsset!.mimeType
          : null,
      (entity, value) => entity.collection.featuredAsset != null
          ? entity.copyWith(
              collection: entity.collection.copyWith(
                featuredAsset: entity.collection.featuredAsset!.copyWith(
                  mimeType: value as String,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'width',
      (entity) => entity.collection.featuredAsset != null
          ? entity.collection.featuredAsset!.width
          : null,
      (entity, value) => entity.collection.featuredAsset != null
          ? entity.copyWith(
              collection: entity.collection.copyWith(
                featuredAsset: entity.collection.featuredAsset!.copyWith(
                  width: value as int,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'height',
      (entity) => entity.collection.featuredAsset != null
          ? entity.collection.featuredAsset!.height
          : null,
      (entity, value) => entity.collection.featuredAsset != null
          ? entity.copyWith(
              collection: entity.collection.copyWith(
                featuredAsset: entity.collection.featuredAsset!.copyWith(
                  height: value as int,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'source',
      (entity) => entity.collection.featuredAsset != null
          ? entity.collection.featuredAsset!.source
          : null,
      (entity, value) => entity.collection.featuredAsset != null
          ? entity.copyWith(
              collection: entity.collection.copyWith(
                featuredAsset: entity.collection.featuredAsset!.copyWith(
                  source: value as String,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'preview',
      (entity) => entity.collection.featuredAsset != null
          ? entity.collection.featuredAsset!.preview
          : null,
      (entity, value) => entity.collection.featuredAsset != null
          ? entity.copyWith(
              collection: entity.collection.copyWith(
                featuredAsset: entity.collection.featuredAsset!.copyWith(
                  preview: value as String,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'x',
      (entity) =>
          entity.collection.featuredAsset != null &&
              entity.collection.featuredAsset!.focalPoint != null
          ? entity.collection.featuredAsset!.focalPoint!.x
          : null,
      (entity, value) =>
          entity.collection.featuredAsset != null &&
              entity.collection.featuredAsset!.focalPoint != null
          ? entity.copyWith(
              collection: entity.collection.copyWith(
                featuredAsset: entity.collection.featuredAsset!.copyWith(
                  focalPoint: entity.collection.featuredAsset!.focalPoint!
                      .copyWith(x: value as double),
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'y',
      (entity) =>
          entity.collection.featuredAsset != null &&
              entity.collection.featuredAsset!.focalPoint != null
          ? entity.collection.featuredAsset!.focalPoint!.y
          : null,
      (entity, value) =>
          entity.collection.featuredAsset != null &&
              entity.collection.featuredAsset!.focalPoint != null
          ? entity.copyWith(
              collection: entity.collection.copyWith(
                featuredAsset: entity.collection.featuredAsset!.copyWith(
                  focalPoint: entity.collection.featuredAsset!.focalPoint!
                      .copyWith(y: value as double),
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'tags',
      (entity) => entity.collection.featuredAsset != null
          ? entity.collection.featuredAsset!.tags
          : null,
      (entity, value) => entity.collection.featuredAsset != null
          ? entity.copyWith(
              collection: entity.collection.copyWith(
                featuredAsset: entity.collection.featuredAsset!.copyWith(
                  tags:
                      value
                          as List<
                            SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
                          >,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'assets',
      (entity) => entity.collection.assets,
      (entity, value) => entity.copyWith(
        collection: entity.collection.copyWith(
          assets:
              value as List<SearchCatalogDataSearchCollectionsCollectionAssets>,
        ),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'parentId',
      (entity) => entity.collection.parentId,
      (entity, value) => entity.copyWith(
        collection: entity.collection.copyWith(parentId: value as String),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'filters',
      (entity) => entity.collection.filters,
      (entity, value) => entity.copyWith(
        collection: entity.collection.copyWith(
          filters:
              value
                  as List<SearchCatalogDataSearchCollectionsCollectionFilters>,
        ),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'translations',
      (entity) => entity.collection.translations,
      (entity, value) => entity.copyWith(
        collection: entity.collection.copyWith(
          translations:
              value
                  as List<
                    SearchCatalogDataSearchCollectionsCollectionTranslations
                  >,
        ),
      ),
    )),
    (ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
      'count',
      (entity) => entity.count,
      (entity, value) => entity.copyWith(count: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    '/collection/id',
    '/collection/createdAt',
    '/collection/updatedAt',
    '/collection/languageCode',
    '/collection/name',
    '/collection/slug',
    '/collection/breadcrumbs',
    '/collection/position',
    '/collection/description',
    '/collection/featuredAsset/createdAt',
    '/collection/featuredAsset/updatedAt',
    '/collection/featuredAsset/id',
    '/collection/featuredAsset/name',
    '/collection/featuredAsset/type',
    '/collection/featuredAsset/fileSize',
    '/collection/featuredAsset/mimeType',
    '/collection/featuredAsset/width',
    '/collection/featuredAsset/height',
    '/collection/featuredAsset/source',
    '/collection/featuredAsset/preview',
    '/collection/featuredAsset/focalPoint/x',
    '/collection/featuredAsset/focalPoint/y',
    '/collection/featuredAsset/tags',
    '/collection/assets',
    '/collection/parentId',
    '/collection/filters',
    '/collection/translations',
    SearchCatalogDataSearchCollections.countPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    '/collection/id',
    '/collection/createdAt',
    '/collection/updatedAt',
    '/collection/languageCode',
    '/collection/name',
    '/collection/slug',
    '/collection/breadcrumbs',
    '/collection/position',
    '/collection/description',
    '/collection/featuredAsset/createdAt',
    '/collection/featuredAsset/updatedAt',
    '/collection/featuredAsset/id',
    '/collection/featuredAsset/name',
    '/collection/featuredAsset/type',
    '/collection/featuredAsset/fileSize',
    '/collection/featuredAsset/mimeType',
    '/collection/featuredAsset/width',
    '/collection/featuredAsset/height',
    '/collection/featuredAsset/source',
    '/collection/featuredAsset/preview',
    '/collection/featuredAsset/focalPoint/x',
    '/collection/featuredAsset/focalPoint/y',
    '/collection/featuredAsset/tags',
    '/collection/assets',
    '/collection/parentId',
    '/collection/filters',
    '/collection/translations',
    SearchCatalogDataSearchCollections.countPointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearchCollections';
  }

  List<ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
        'collection',
        (entity) => entity.collection,
        (entity, value) => entity.copyWith(
          collection: value as SearchCatalogDataSearchCollectionsCollection,
        ),
      ),
      ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>(
        'count',
        (entity) => entity.count,
        (entity, value) => entity.copyWith(count: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(SearchCatalogDataSearchCollections entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchCatalogDataSearchCollections> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchCollections.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SearchCatalogDataSearchCollections, Object?>?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchCollectionsCollection] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchCollectionsCollectionDescriptor
    implements
        ZorphyValueDescriptor<SearchCatalogDataSearchCollectionsCollection> {
  const _SearchCatalogDataSearchCollectionsCollectionDescriptor._();

  static final List<
    ZorphyDescriptorField<SearchCatalogDataSearchCollectionsCollection, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode?),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'slug',
      (entity) => entity.slug,
      (entity, value) => entity.copyWith(slug: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'breadcrumbs',
      (entity) => entity.breadcrumbs,
      (entity, value) => entity.copyWith(
        breadcrumbs:
            value
                as List<
                  SearchCatalogDataSearchCollectionsCollectionBreadcrumbs
                >,
      ),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'position',
      (entity) => entity.position,
      (entity, value) => entity.copyWith(position: value as int),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'createdAt',
      (entity) =>
          entity.featuredAsset != null ? entity.featuredAsset!.createdAt : null,
      (entity, value) => entity.featuredAsset != null
          ? entity.copyWith(
              featuredAsset: entity.featuredAsset!.copyWith(
                createdAt: value as DateTime,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'updatedAt',
      (entity) =>
          entity.featuredAsset != null ? entity.featuredAsset!.updatedAt : null,
      (entity, value) => entity.featuredAsset != null
          ? entity.copyWith(
              featuredAsset: entity.featuredAsset!.copyWith(
                updatedAt: value as DateTime,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'id',
      (entity) =>
          entity.featuredAsset != null ? entity.featuredAsset!.id : null,
      (entity, value) => entity.featuredAsset != null
          ? entity.copyWith(
              featuredAsset: entity.featuredAsset!.copyWith(
                id: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'name',
      (entity) =>
          entity.featuredAsset != null ? entity.featuredAsset!.name : null,
      (entity, value) => entity.featuredAsset != null
          ? entity.copyWith(
              featuredAsset: entity.featuredAsset!.copyWith(
                name: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'type',
      (entity) =>
          entity.featuredAsset != null ? entity.featuredAsset!.type : null,
      (entity, value) => entity.featuredAsset != null
          ? entity.copyWith(
              featuredAsset: entity.featuredAsset!.copyWith(
                type: value as AssetType,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'fileSize',
      (entity) =>
          entity.featuredAsset != null ? entity.featuredAsset!.fileSize : null,
      (entity, value) => entity.featuredAsset != null
          ? entity.copyWith(
              featuredAsset: entity.featuredAsset!.copyWith(
                fileSize: value as int,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'mimeType',
      (entity) =>
          entity.featuredAsset != null ? entity.featuredAsset!.mimeType : null,
      (entity, value) => entity.featuredAsset != null
          ? entity.copyWith(
              featuredAsset: entity.featuredAsset!.copyWith(
                mimeType: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'width',
      (entity) =>
          entity.featuredAsset != null ? entity.featuredAsset!.width : null,
      (entity, value) => entity.featuredAsset != null
          ? entity.copyWith(
              featuredAsset: entity.featuredAsset!.copyWith(
                width: value as int,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'height',
      (entity) =>
          entity.featuredAsset != null ? entity.featuredAsset!.height : null,
      (entity, value) => entity.featuredAsset != null
          ? entity.copyWith(
              featuredAsset: entity.featuredAsset!.copyWith(
                height: value as int,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'source',
      (entity) =>
          entity.featuredAsset != null ? entity.featuredAsset!.source : null,
      (entity, value) => entity.featuredAsset != null
          ? entity.copyWith(
              featuredAsset: entity.featuredAsset!.copyWith(
                source: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'preview',
      (entity) =>
          entity.featuredAsset != null ? entity.featuredAsset!.preview : null,
      (entity, value) => entity.featuredAsset != null
          ? entity.copyWith(
              featuredAsset: entity.featuredAsset!.copyWith(
                preview: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'x',
      (entity) =>
          entity.featuredAsset != null &&
              entity.featuredAsset!.focalPoint != null
          ? entity.featuredAsset!.focalPoint!.x
          : null,
      (entity, value) =>
          entity.featuredAsset != null &&
              entity.featuredAsset!.focalPoint != null
          ? entity.copyWith(
              featuredAsset: entity.featuredAsset!.copyWith(
                focalPoint: entity.featuredAsset!.focalPoint!.copyWith(
                  x: value as double,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'y',
      (entity) =>
          entity.featuredAsset != null &&
              entity.featuredAsset!.focalPoint != null
          ? entity.featuredAsset!.focalPoint!.y
          : null,
      (entity, value) =>
          entity.featuredAsset != null &&
              entity.featuredAsset!.focalPoint != null
          ? entity.copyWith(
              featuredAsset: entity.featuredAsset!.copyWith(
                focalPoint: entity.featuredAsset!.focalPoint!.copyWith(
                  y: value as double,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'tags',
      (entity) =>
          entity.featuredAsset != null ? entity.featuredAsset!.tags : null,
      (entity, value) => entity.featuredAsset != null
          ? entity.copyWith(
              featuredAsset: entity.featuredAsset!.copyWith(
                tags:
                    value
                        as List<
                          SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
                        >,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'assets',
      (entity) => entity.assets,
      (entity, value) => entity.copyWith(
        assets:
            value as List<SearchCatalogDataSearchCollectionsCollectionAssets>,
      ),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'parentId',
      (entity) => entity.parentId,
      (entity, value) => entity.copyWith(parentId: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'filters',
      (entity) => entity.filters,
      (entity, value) => entity.copyWith(
        filters:
            value as List<SearchCatalogDataSearchCollectionsCollectionFilters>,
      ),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollection,
      Object?
    >(
      'translations',
      (entity) => entity.translations,
      (entity, value) => entity.copyWith(
        translations:
            value
                as List<
                  SearchCatalogDataSearchCollectionsCollectionTranslations
                >,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearchCollectionsCollection.idPointer,
    SearchCatalogDataSearchCollectionsCollection.createdAtPointer,
    SearchCatalogDataSearchCollectionsCollection.updatedAtPointer,
    SearchCatalogDataSearchCollectionsCollection.languageCodePointer,
    SearchCatalogDataSearchCollectionsCollection.namePointer,
    SearchCatalogDataSearchCollectionsCollection.slugPointer,
    SearchCatalogDataSearchCollectionsCollection.breadcrumbsPointer,
    SearchCatalogDataSearchCollectionsCollection.positionPointer,
    SearchCatalogDataSearchCollectionsCollection.descriptionPointer,
    '/featuredAsset/createdAt',
    '/featuredAsset/updatedAt',
    '/featuredAsset/id',
    '/featuredAsset/name',
    '/featuredAsset/type',
    '/featuredAsset/fileSize',
    '/featuredAsset/mimeType',
    '/featuredAsset/width',
    '/featuredAsset/height',
    '/featuredAsset/source',
    '/featuredAsset/preview',
    '/featuredAsset/focalPoint/x',
    '/featuredAsset/focalPoint/y',
    '/featuredAsset/tags',
    SearchCatalogDataSearchCollectionsCollection.assetsPointer,
    SearchCatalogDataSearchCollectionsCollection.parentIdPointer,
    SearchCatalogDataSearchCollectionsCollection.filtersPointer,
    SearchCatalogDataSearchCollectionsCollection.translationsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearchCollectionsCollection.idPointer,
    SearchCatalogDataSearchCollectionsCollection.createdAtPointer,
    SearchCatalogDataSearchCollectionsCollection.updatedAtPointer,
    SearchCatalogDataSearchCollectionsCollection.languageCodePointer,
    SearchCatalogDataSearchCollectionsCollection.namePointer,
    SearchCatalogDataSearchCollectionsCollection.slugPointer,
    SearchCatalogDataSearchCollectionsCollection.breadcrumbsPointer,
    SearchCatalogDataSearchCollectionsCollection.positionPointer,
    SearchCatalogDataSearchCollectionsCollection.descriptionPointer,
    '/featuredAsset/createdAt',
    '/featuredAsset/updatedAt',
    '/featuredAsset/id',
    '/featuredAsset/name',
    '/featuredAsset/type',
    '/featuredAsset/fileSize',
    '/featuredAsset/mimeType',
    '/featuredAsset/width',
    '/featuredAsset/height',
    '/featuredAsset/source',
    '/featuredAsset/preview',
    '/featuredAsset/focalPoint/x',
    '/featuredAsset/focalPoint/y',
    '/featuredAsset/tags',
    SearchCatalogDataSearchCollectionsCollection.assetsPointer,
    SearchCatalogDataSearchCollectionsCollection.parentIdPointer,
    SearchCatalogDataSearchCollectionsCollection.filtersPointer,
    SearchCatalogDataSearchCollectionsCollection.translationsPointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearchCollectionsCollection';
  }

  List<
    ZorphyDescriptorField<SearchCatalogDataSearchCollectionsCollection, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollection,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollection,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollection,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollection,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) =>
            entity.copyWith(languageCode: value as LanguageCode?),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollection,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollection,
        Object?
      >(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollection,
        Object?
      >(
        'breadcrumbs',
        (entity) => entity.breadcrumbs,
        (entity, value) => entity.copyWith(
          breadcrumbs:
              value
                  as List<
                    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs
                  >,
        ),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollection,
        Object?
      >(
        'position',
        (entity) => entity.position,
        (entity, value) => entity.copyWith(position: value as int),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollection,
        Object?
      >(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollection,
        Object?
      >(
        'featuredAsset',
        (entity) => entity.featuredAsset,
        (entity, value) => entity.copyWith(
          featuredAsset:
              value
                  as SearchCatalogDataSearchCollectionsCollectionFeaturedAsset?,
        ),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollection,
        Object?
      >(
        'assets',
        (entity) => entity.assets,
        (entity, value) => entity.copyWith(
          assets:
              value as List<SearchCatalogDataSearchCollectionsCollectionAssets>,
        ),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollection,
        Object?
      >(
        'parentId',
        (entity) => entity.parentId,
        (entity, value) => entity.copyWith(parentId: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollection,
        Object?
      >(
        'filters',
        (entity) => entity.filters,
        (entity, value) => entity.copyWith(
          filters:
              value
                  as List<SearchCatalogDataSearchCollectionsCollectionFilters>,
        ),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollection,
        Object?
      >(
        'translations',
        (entity) => entity.translations,
        (entity, value) => entity.copyWith(
          translations:
              value
                  as List<
                    SearchCatalogDataSearchCollectionsCollectionTranslations
                  >,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SearchCatalogDataSearchCollectionsCollection entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchCatalogDataSearchCollectionsCollection> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchCollectionsCollection.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<SearchCatalogDataSearchCollectionsCollection, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollection,
    Object?
  >?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchCollectionsCollectionBreadcrumbs] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchCollectionsCollectionBreadcrumbsDescriptor
    implements
        ZorphyValueDescriptor<
          SearchCatalogDataSearchCollectionsCollectionBreadcrumbs
        > {
  const _SearchCatalogDataSearchCollectionsCollectionBreadcrumbsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
      Object?
    >(
      'slug',
      (entity) => entity.slug,
      (entity, value) => entity.copyWith(slug: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.idPointer,
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.namePointer,
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.slugPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.idPointer,
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.namePointer,
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.slugPointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearchCollectionsCollectionBreadcrumbs';
  }

  List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
        Object?
      >(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchCatalogDataSearchCollectionsCollectionBreadcrumbs>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchCollectionsCollectionBreadcrumbs.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionBreadcrumbs,
    Object?
  >?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchCollectionsCollectionFeaturedAsset] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchCollectionsCollectionFeaturedAssetDescriptor
    implements
        ZorphyValueDescriptor<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
        > {
  const _SearchCatalogDataSearchCollectionsCollectionFeaturedAssetDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
      Object?
    >(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as AssetType),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
      Object?
    >(
      'fileSize',
      (entity) => entity.fileSize,
      (entity, value) => entity.copyWith(fileSize: value as int),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
      Object?
    >(
      'mimeType',
      (entity) => entity.mimeType,
      (entity, value) => entity.copyWith(mimeType: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
      Object?
    >(
      'width',
      (entity) => entity.width,
      (entity, value) => entity.copyWith(width: value as int),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
      Object?
    >(
      'height',
      (entity) => entity.height,
      (entity, value) => entity.copyWith(height: value as int),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
      Object?
    >(
      'source',
      (entity) => entity.source,
      (entity, value) => entity.copyWith(source: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
      Object?
    >(
      'preview',
      (entity) => entity.preview,
      (entity, value) => entity.copyWith(preview: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
      Object?
    >(
      'x',
      (entity) => entity.focalPoint != null ? entity.focalPoint!.x : null,
      (entity, value) => entity.focalPoint != null
          ? entity.copyWith(
              focalPoint: entity.focalPoint!.copyWith(x: value as double),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
      Object?
    >(
      'y',
      (entity) => entity.focalPoint != null ? entity.focalPoint!.y : null,
      (entity, value) => entity.focalPoint != null
          ? entity.copyWith(
              focalPoint: entity.focalPoint!.copyWith(y: value as double),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
      Object?
    >(
      'tags',
      (entity) => entity.tags,
      (entity, value) => entity.copyWith(
        tags:
            value
                as List<
                  SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
                >,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.createdAtPointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.updatedAtPointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.idPointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.namePointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.typePointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.fileSizePointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.mimeTypePointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.widthPointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.heightPointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.sourcePointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.previewPointer,
    '/focalPoint/x',
    '/focalPoint/y',
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.tagsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.createdAtPointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.updatedAtPointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.idPointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.namePointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.typePointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.fileSizePointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.mimeTypePointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.widthPointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.heightPointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.sourcePointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.previewPointer,
    '/focalPoint/x',
    '/focalPoint/y',
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.tagsPointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearchCollectionsCollectionFeaturedAsset';
  }

  List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        Object?
      >(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as AssetType),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        Object?
      >(
        'fileSize',
        (entity) => entity.fileSize,
        (entity, value) => entity.copyWith(fileSize: value as int),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        Object?
      >(
        'mimeType',
        (entity) => entity.mimeType,
        (entity, value) => entity.copyWith(mimeType: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        Object?
      >(
        'width',
        (entity) => entity.width,
        (entity, value) => entity.copyWith(width: value as int),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        Object?
      >(
        'height',
        (entity) => entity.height,
        (entity, value) => entity.copyWith(height: value as int),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        Object?
      >(
        'source',
        (entity) => entity.source,
        (entity, value) => entity.copyWith(source: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        Object?
      >(
        'preview',
        (entity) => entity.preview,
        (entity, value) => entity.copyWith(preview: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        Object?
      >(
        'focalPoint',
        (entity) => entity.focalPoint,
        (entity, value) => entity.copyWith(
          focalPoint:
              value
                  as SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint?,
        ),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
        Object?
      >(
        'tags',
        (entity) => entity.tags,
        (entity, value) => entity.copyWith(
          tags:
              value
                  as List<
                    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
                  >,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchCollectionsCollectionFeaturedAsset.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAsset,
    Object?
  >?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointDescriptor
    implements
        ZorphyValueDescriptor<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
        > {
  const _SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPointDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
      Object?
    >(
      'x',
      (entity) => entity.x,
      (entity, value) => entity.copyWith(x: value as double),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
      Object?
    >(
      'y',
      (entity) => entity.y,
      (entity, value) => entity.copyWith(y: value as double),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
        .xPointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
        .yPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
        .xPointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
        .yPointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint';
  }

  List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
        Object?
      >(
        'x',
        (entity) => entity.x,
        (entity, value) => entity.copyWith(x: value as double),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
        Object?
      >(
        'y',
        (entity) => entity.y,
        (entity, value) => entity.copyWith(y: value as double),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetFocalPoint,
    Object?
  >?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsDescriptor
    implements
        ZorphyValueDescriptor<
          SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
        > {
  const _SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTagsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
      Object?
    >(
      'value',
      (entity) => entity.value,
      (entity, value) => entity.copyWith(value: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags.idPointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags.valuePointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
        .createdAtPointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
        .updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags.idPointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags.valuePointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
        .createdAtPointer,
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
        .updatedAtPointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags';
  }

  List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
        Object?
      >(
        'value',
        (entity) => entity.value,
        (entity, value) => entity.copyWith(value: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionFeaturedAssetTags,
    Object?
  >?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchCollectionsCollectionAssets] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchCollectionsCollectionAssetsDescriptor
    implements
        ZorphyValueDescriptor<
          SearchCatalogDataSearchCollectionsCollectionAssets
        > {
  const _SearchCatalogDataSearchCollectionsCollectionAssetsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssets,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssets,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssets,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssets,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssets,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssets,
      Object?
    >(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as AssetType),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssets,
      Object?
    >(
      'fileSize',
      (entity) => entity.fileSize,
      (entity, value) => entity.copyWith(fileSize: value as int),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssets,
      Object?
    >(
      'mimeType',
      (entity) => entity.mimeType,
      (entity, value) => entity.copyWith(mimeType: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssets,
      Object?
    >(
      'width',
      (entity) => entity.width,
      (entity, value) => entity.copyWith(width: value as int),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssets,
      Object?
    >(
      'height',
      (entity) => entity.height,
      (entity, value) => entity.copyWith(height: value as int),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssets,
      Object?
    >(
      'source',
      (entity) => entity.source,
      (entity, value) => entity.copyWith(source: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssets,
      Object?
    >(
      'preview',
      (entity) => entity.preview,
      (entity, value) => entity.copyWith(preview: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssets,
      Object?
    >(
      'x',
      (entity) => entity.focalPoint != null ? entity.focalPoint!.x : null,
      (entity, value) => entity.focalPoint != null
          ? entity.copyWith(
              focalPoint: entity.focalPoint!.copyWith(x: value as double),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssets,
      Object?
    >(
      'y',
      (entity) => entity.focalPoint != null ? entity.focalPoint!.y : null,
      (entity, value) => entity.focalPoint != null
          ? entity.copyWith(
              focalPoint: entity.focalPoint!.copyWith(y: value as double),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssets,
      Object?
    >(
      'tags',
      (entity) => entity.tags,
      (entity, value) => entity.copyWith(
        tags:
            value
                as List<SearchCatalogDataSearchCollectionsCollectionAssetsTags>,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearchCollectionsCollectionAssets.createdAtPointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.updatedAtPointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.idPointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.namePointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.typePointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.fileSizePointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.mimeTypePointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.widthPointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.heightPointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.sourcePointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.previewPointer,
    '/focalPoint/x',
    '/focalPoint/y',
    SearchCatalogDataSearchCollectionsCollectionAssets.tagsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearchCollectionsCollectionAssets.createdAtPointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.updatedAtPointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.idPointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.namePointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.typePointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.fileSizePointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.mimeTypePointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.widthPointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.heightPointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.sourcePointer,
    SearchCatalogDataSearchCollectionsCollectionAssets.previewPointer,
    '/focalPoint/x',
    '/focalPoint/y',
    SearchCatalogDataSearchCollectionsCollectionAssets.tagsPointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearchCollectionsCollectionAssets';
  }

  List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssets,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        Object?
      >(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as AssetType),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        Object?
      >(
        'fileSize',
        (entity) => entity.fileSize,
        (entity, value) => entity.copyWith(fileSize: value as int),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        Object?
      >(
        'mimeType',
        (entity) => entity.mimeType,
        (entity, value) => entity.copyWith(mimeType: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        Object?
      >(
        'width',
        (entity) => entity.width,
        (entity, value) => entity.copyWith(width: value as int),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        Object?
      >(
        'height',
        (entity) => entity.height,
        (entity, value) => entity.copyWith(height: value as int),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        Object?
      >(
        'source',
        (entity) => entity.source,
        (entity, value) => entity.copyWith(source: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        Object?
      >(
        'preview',
        (entity) => entity.preview,
        (entity, value) => entity.copyWith(preview: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        Object?
      >(
        'focalPoint',
        (entity) => entity.focalPoint,
        (entity, value) => entity.copyWith(
          focalPoint:
              value
                  as SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint?,
        ),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionAssets,
        Object?
      >(
        'tags',
        (entity) => entity.tags,
        (entity, value) => entity.copyWith(
          tags:
              value
                  as List<
                    SearchCatalogDataSearchCollectionsCollectionAssetsTags
                  >,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SearchCatalogDataSearchCollectionsCollectionAssets entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchCatalogDataSearchCollectionsCollectionAssets>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchCollectionsCollectionAssets.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionAssets,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionAssets,
    Object?
  >?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointDescriptor
    implements
        ZorphyValueDescriptor<
          SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint
        > {
  const _SearchCatalogDataSearchCollectionsCollectionAssetsFocalPointDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
      Object?
    >(
      'x',
      (entity) => entity.x,
      (entity, value) => entity.copyWith(x: value as double),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
      Object?
    >(
      'y',
      (entity) => entity.y,
      (entity, value) => entity.copyWith(y: value as double),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint.xPointer,
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint.yPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint.xPointer,
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint.yPointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint';
  }

  List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
        Object?
      >(
        'x',
        (entity) => entity.x,
        (entity, value) => entity.copyWith(x: value as double),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
        Object?
      >(
        'y',
        (entity) => entity.y,
        (entity, value) => entity.copyWith(y: value as double),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionAssetsFocalPoint,
    Object?
  >?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchCollectionsCollectionAssetsTags] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchCollectionsCollectionAssetsTagsDescriptor
    implements
        ZorphyValueDescriptor<
          SearchCatalogDataSearchCollectionsCollectionAssetsTags
        > {
  const _SearchCatalogDataSearchCollectionsCollectionAssetsTagsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssetsTags,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssetsTags,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssetsTags,
      Object?
    >(
      'value',
      (entity) => entity.value,
      (entity, value) => entity.copyWith(value: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssetsTags,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssetsTags,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearchCollectionsCollectionAssetsTags.idPointer,
    SearchCatalogDataSearchCollectionsCollectionAssetsTags.valuePointer,
    SearchCatalogDataSearchCollectionsCollectionAssetsTags.createdAtPointer,
    SearchCatalogDataSearchCollectionsCollectionAssetsTags.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearchCollectionsCollectionAssetsTags.idPointer,
    SearchCatalogDataSearchCollectionsCollectionAssetsTags.valuePointer,
    SearchCatalogDataSearchCollectionsCollectionAssetsTags.createdAtPointer,
    SearchCatalogDataSearchCollectionsCollectionAssetsTags.updatedAtPointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearchCollectionsCollectionAssetsTags';
  }

  List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionAssetsTags,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionAssetsTags,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionAssetsTags,
        Object?
      >(
        'value',
        (entity) => entity.value,
        (entity, value) => entity.copyWith(value: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionAssetsTags,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionAssetsTags,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SearchCatalogDataSearchCollectionsCollectionAssetsTags entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchCatalogDataSearchCollectionsCollectionAssetsTags>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchCollectionsCollectionAssetsTags.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionAssetsTags,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionAssetsTags,
    Object?
  >?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchCollectionsCollectionFilters] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchCollectionsCollectionFiltersDescriptor
    implements
        ZorphyValueDescriptor<
          SearchCatalogDataSearchCollectionsCollectionFilters
        > {
  const _SearchCatalogDataSearchCollectionsCollectionFiltersDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFilters,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFilters,
      Object?
    >(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFilters,
      Object?
    >(
      'args',
      (entity) => entity.args,
      (entity, value) => entity.copyWith(
        args:
            value
                as List<
                  SearchCatalogDataSearchCollectionsCollectionFiltersArgs
                >,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearchCollectionsCollectionFilters.codePointer,
    SearchCatalogDataSearchCollectionsCollectionFilters.argsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearchCollectionsCollectionFilters.codePointer,
    SearchCatalogDataSearchCollectionsCollectionFilters.argsPointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearchCollectionsCollectionFilters';
  }

  List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFilters,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFilters,
        Object?
      >(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFilters,
        Object?
      >(
        'args',
        (entity) => entity.args,
        (entity, value) => entity.copyWith(
          args:
              value
                  as List<
                    SearchCatalogDataSearchCollectionsCollectionFiltersArgs
                  >,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SearchCatalogDataSearchCollectionsCollectionFilters entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchCatalogDataSearchCollectionsCollectionFilters>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchCollectionsCollectionFilters.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionFilters,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionFilters,
    Object?
  >?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchCollectionsCollectionFiltersArgs] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchCollectionsCollectionFiltersArgsDescriptor
    implements
        ZorphyValueDescriptor<
          SearchCatalogDataSearchCollectionsCollectionFiltersArgs
        > {
  const _SearchCatalogDataSearchCollectionsCollectionFiltersArgsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFiltersArgs,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFiltersArgs,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFiltersArgs,
      Object?
    >(
      'value',
      (entity) => entity.value,
      (entity, value) => entity.copyWith(value: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs.namePointer,
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs.valuePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs.namePointer,
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs.valuePointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearchCollectionsCollectionFiltersArgs';
  }

  List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionFiltersArgs,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFiltersArgs,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionFiltersArgs,
        Object?
      >(
        'value',
        (entity) => entity.value,
        (entity, value) => entity.copyWith(value: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchCatalogDataSearchCollectionsCollectionFiltersArgs>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchCollectionsCollectionFiltersArgs.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionFiltersArgs,
    Object?
  >?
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

/// The reflection-free value descriptor for [SearchCatalogDataSearchCollectionsCollectionTranslations] (arrrrny/zorphy#1167).
final class _SearchCatalogDataSearchCollectionsCollectionTranslationsDescriptor
    implements
        ZorphyValueDescriptor<
          SearchCatalogDataSearchCollectionsCollectionTranslations
        > {
  const _SearchCatalogDataSearchCollectionsCollectionTranslationsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionTranslations,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionTranslations,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionTranslations,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionTranslations,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionTranslations,
      Object?
    >(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionTranslations,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionTranslations,
      Object?
    >(
      'slug',
      (entity) => entity.slug,
      (entity, value) => entity.copyWith(slug: value as String),
    )),
    (ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionTranslations,
      Object?
    >(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchCatalogDataSearchCollectionsCollectionTranslations.createdAtPointer,
    SearchCatalogDataSearchCollectionsCollectionTranslations.updatedAtPointer,
    SearchCatalogDataSearchCollectionsCollectionTranslations.idPointer,
    SearchCatalogDataSearchCollectionsCollectionTranslations
        .languageCodePointer,
    SearchCatalogDataSearchCollectionsCollectionTranslations.namePointer,
    SearchCatalogDataSearchCollectionsCollectionTranslations.slugPointer,
    SearchCatalogDataSearchCollectionsCollectionTranslations.descriptionPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchCatalogDataSearchCollectionsCollectionTranslations.createdAtPointer,
    SearchCatalogDataSearchCollectionsCollectionTranslations.updatedAtPointer,
    SearchCatalogDataSearchCollectionsCollectionTranslations.idPointer,
    SearchCatalogDataSearchCollectionsCollectionTranslations
        .languageCodePointer,
    SearchCatalogDataSearchCollectionsCollectionTranslations.namePointer,
    SearchCatalogDataSearchCollectionsCollectionTranslations.slugPointer,
    SearchCatalogDataSearchCollectionsCollectionTranslations.descriptionPointer,
  ];

  String get typeName {
    return 'SearchCatalogDataSearchCollectionsCollectionTranslations';
  }

  List<
    ZorphyDescriptorField<
      SearchCatalogDataSearchCollectionsCollectionTranslations,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        Object?
      >(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as String),
      ),
      ZorphyDescriptorField<
        SearchCatalogDataSearchCollectionsCollectionTranslations,
        Object?
      >(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(
    SearchCatalogDataSearchCollectionsCollectionTranslations entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchCatalogDataSearchCollectionsCollectionTranslations>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchCatalogDataSearchCollectionsCollectionTranslations.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionTranslations,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    SearchCatalogDataSearchCollectionsCollectionTranslations,
    Object?
  >?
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
