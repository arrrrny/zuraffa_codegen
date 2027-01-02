// dart format width=80
part of 'search_response.dart';

// ignore_for_file: type=lint
final class SearchResponse
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  SearchResponse.fromTrusted({
    required List<CollectionResult> collections,
    required List<FacetValueResult> facetValues,
    required List<SearchResult> items,
    required this.totalItems,
  }) : collections = List<CollectionResult>.unmodifiable(collections),
       facetValues = List<FacetValueResult>.unmodifiable(facetValues),
       items = List<SearchResult>.unmodifiable(items);

  final List<CollectionResult> collections;

  final List<FacetValueResult> facetValues;

  final List<SearchResult> items;

  final int totalItems;

  static const SearchResponseLenses lenses = SearchResponseLenses();

  static const ZorphyValueDescriptor<SearchResponse> descriptor =
      _SearchResponseDescriptor._();

  static const String collectionsPointer = '/collections';

  static const String facetValuesPointer = '/facetValues';

  static const String itemsPointer = '/items';

  static const String totalItemsPointer = '/totalItems';

  SearchResponseCopyWith get copyWith => _SearchResponseCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchResponse &&
        ZorphyCollections.equals(this.collections, other.collections) &&
        ZorphyCollections.equals(this.facetValues, other.facetValues) &&
        ZorphyCollections.equals(this.items, other.items) &&
        this.totalItems == other.totalItems;
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(collections),
    ZorphyCollections.hash(facetValues),
    ZorphyCollections.hash(items),
    totalItems,
  ]);

  @override
  String toString() =>
      'SearchResponse(collections: ${collections}, facetValues: ${facetValues}, items: ${items}, totalItems: ${totalItems})';

  static ZorphyBoundaryResult<SearchResponse> fromWire(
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
      return BoundaryErr<SearchResponse>(
        targetType: 'SearchResponse',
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
          'collections',
          'facetValues',
          'items',
          'totalItems',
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
    final Object? raw_collections = rawMap['collections'];
    List<CollectionResult>? _collections;
    final list_collections = _boundaryList(
      raw_collections,
      collectionsPointer,
      violations,
    );
    if (list_collections != null) {
      final decoded_collections = <CollectionResult>[];
      for (var i = 0; i < list_collections.length; i++) {
        final path_collections = collectionsPointer + '[$i]';
        final element_collections = _boundaryObject(
          list_collections[i],
          path_collections,
          violations,
        );
        if (element_collections != null) {
          CollectionResult.fromWire(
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
    final Object? raw_facetValues = rawMap['facetValues'];
    List<FacetValueResult>? _facetValues;
    final list_facetValues = _boundaryList(
      raw_facetValues,
      facetValuesPointer,
      violations,
    );
    if (list_facetValues != null) {
      final decoded_facetValues = <FacetValueResult>[];
      for (var i = 0; i < list_facetValues.length; i++) {
        final path_facetValues = facetValuesPointer + '[$i]';
        final element_facetValues = _boundaryObject(
          list_facetValues[i],
          path_facetValues,
          violations,
        );
        if (element_facetValues != null) {
          FacetValueResult.fromWire(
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
    final Object? raw_items = rawMap['items'];
    List<SearchResult>? _items;
    final list_items = _boundaryList(raw_items, itemsPointer, violations);
    if (list_items != null) {
      final decoded_items = <SearchResult>[];
      for (var i = 0; i < list_items.length; i++) {
        final path_items = itemsPointer + '[$i]';
        final element_items = _boundaryObject(
          list_items[i],
          path_items,
          violations,
        );
        if (element_items != null) {
          SearchResult.fromWire(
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
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchResponse>(
        targetType: 'SearchResponse',
        violations: violations,
      );
    }
    return BoundaryOk<SearchResponse>(
      SearchResponse.fromTrusted(
        collections: _collections!,
        facetValues: _facetValues!,
        items: _items!,
        totalItems: _totalItems!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchResponse',
      );
    }
    final map = <String, Object?>{};
    map['collections'] = this.collections
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['facetValues'] = this.facetValues
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['items'] = this.items
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['totalItems'] = this.totalItems;
    return map;
  }

  static ZorphyBoundaryResult<SearchResponse> fromJson(
    Map<String, dynamic> json,
  ) {
    return SearchResponse.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchResponse].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchResponse, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      collectionsPointer => ZorphyLens<SearchResponse, Object?>(
        path: collectionsPointer,
        get: (root) => root.collections,
        set: (root, value) =>
            root.copyWith(collections: value as List<CollectionResult>),
      ),
      facetValuesPointer => ZorphyLens<SearchResponse, Object?>(
        path: facetValuesPointer,
        get: (root) => root.facetValues,
        set: (root, value) =>
            root.copyWith(facetValues: value as List<FacetValueResult>),
      ),
      itemsPointer => ZorphyLens<SearchResponse, Object?>(
        path: itemsPointer,
        get: (root) => root.items,
        set: (root, value) => root.copyWith(items: value as List<SearchResult>),
      ),
      totalItemsPointer => ZorphyLens<SearchResponse, Object?>(
        path: totalItemsPointer,
        get: (root) => root.totalItems,
        set: (root, value) => root.copyWith(totalItems: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class SearchResponseCopyWith {
  SearchResponse call({
    List<CollectionResult>? collections,
    List<FacetValueResult>? facetValues,
    List<SearchResult>? items,
    int? totalItems,
  });
}

final class _SearchResponseCopyWith implements SearchResponseCopyWith {
  const _SearchResponseCopyWith(this._value);

  final SearchResponse _value;

  @override
  SearchResponse call({
    Object? collections,
    Object? facetValues,
    Object? items,
    Object? totalItems,
  }) {
    _value;
    return SearchResponse.fromTrusted(
      collections: collections == null
          ? _value.collections
          : collections as List<CollectionResult>,
      facetValues: facetValues == null
          ? _value.facetValues
          : facetValues as List<FacetValueResult>,
      items: items == null ? _value.items : items as List<SearchResult>,
      totalItems: totalItems == null ? _value.totalItems : totalItems as int,
    );
  }
}

class SearchResponseMockData {
  SearchResponseMockData._();

  static SearchResponse single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SearchResponseMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SearchResponse.fromTrusted(
      collections: [
        ?CollectionResultMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      facetValues: [
        ?FacetValueResultMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      items: [?SearchResultMockData.maybeSingle(seed: seed, depth: depth + 1)],
      totalItems: seed % 97 + 372,
    );
  }

  static SearchResponse? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchResponse> list({int count = 10}) {
    return List<SearchResponse>.generate(count, (index) => single(seed: index));
  }
}

class SearchResponseWireFixtures {
  SearchResponseWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchResponseMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('collections'));
    maps.add(Map<String, Object?>.of(base)..['collections'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('facetValues'));
    maps.add(Map<String, Object?>.of(base)..['facetValues'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('items'));
    maps.add(Map<String, Object?>.of(base)..['items'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('totalItems'));
    maps.add(Map<String, Object?>.of(base)..['totalItems'] = 'not-an-int');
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

/// Typed lenses over [SearchResponse] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchResponse.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchResponseLenses {
  const SearchResponseLenses();

  ZorphyLens<SearchResponse, List<CollectionResult>> get collections =>
      const ZorphyLens<SearchResponse, List<CollectionResult>>(
        path: SearchResponse.collectionsPointer,
        get: _getCollections,
        set: _setCollections,
      );

  static List<CollectionResult> _getCollections(SearchResponse root) =>
      root.collections;

  static SearchResponse _setCollections(
    SearchResponse root,
    List<CollectionResult> value,
  ) => root.copyWith(collections: value);

  ZorphyLens<SearchResponse, List<FacetValueResult>> get facetValues =>
      const ZorphyLens<SearchResponse, List<FacetValueResult>>(
        path: SearchResponse.facetValuesPointer,
        get: _getFacetValues,
        set: _setFacetValues,
      );

  static List<FacetValueResult> _getFacetValues(SearchResponse root) =>
      root.facetValues;

  static SearchResponse _setFacetValues(
    SearchResponse root,
    List<FacetValueResult> value,
  ) => root.copyWith(facetValues: value);

  ZorphyLens<SearchResponse, List<SearchResult>> get items =>
      const ZorphyLens<SearchResponse, List<SearchResult>>(
        path: SearchResponse.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static List<SearchResult> _getItems(SearchResponse root) => root.items;

  static SearchResponse _setItems(
    SearchResponse root,
    List<SearchResult> value,
  ) => root.copyWith(items: value);

  ZorphyLens<SearchResponse, int> get totalItems =>
      const ZorphyLens<SearchResponse, int>(
        path: SearchResponse.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static int _getTotalItems(SearchResponse root) => root.totalItems;

  static SearchResponse _setTotalItems(SearchResponse root, int value) =>
      root.copyWith(totalItems: value);
}

/// Typed field descriptors over [SearchResponse] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchResponseFields.all`.
abstract final class SearchResponseFields {
  static const ZorphyField<SearchResponse, List<CollectionResult>> collections =
      ZorphyField<SearchResponse, List<CollectionResult>>(
        name: 'collections',
        jsonKey: 'collections',
        pointer: SearchResponse.collectionsPointer,
        get: _getCollections,
        set: _setCollections,
      );

  static const ZorphyField<SearchResponse, List<FacetValueResult>> facetValues =
      ZorphyField<SearchResponse, List<FacetValueResult>>(
        name: 'facetValues',
        jsonKey: 'facetValues',
        pointer: SearchResponse.facetValuesPointer,
        get: _getFacetValues,
        set: _setFacetValues,
      );

  static const ZorphyField<SearchResponse, List<SearchResult>> items =
      ZorphyField<SearchResponse, List<SearchResult>>(
        name: 'items',
        jsonKey: 'items',
        pointer: SearchResponse.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static const ZorphyField<SearchResponse, int> totalItems =
      ZorphyField<SearchResponse, int>(
        name: 'totalItems',
        jsonKey: 'totalItems',
        pointer: SearchResponse.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static final List<ZorphyField<SearchResponse, Object?>> all =
      List.unmodifiable([
        collections.asObject,
        facetValues.asObject,
        items.asObject,
        totalItems.asObject,
      ]);

  static List<CollectionResult> _getCollections(SearchResponse root) =>
      root.collections;

  static SearchResponse _setCollections(
    SearchResponse root,
    List<CollectionResult> value,
  ) => root.copyWith(collections: value);

  static List<FacetValueResult> _getFacetValues(SearchResponse root) =>
      root.facetValues;

  static SearchResponse _setFacetValues(
    SearchResponse root,
    List<FacetValueResult> value,
  ) => root.copyWith(facetValues: value);

  static List<SearchResult> _getItems(SearchResponse root) => root.items;

  static SearchResponse _setItems(
    SearchResponse root,
    List<SearchResult> value,
  ) => root.copyWith(items: value);

  static int _getTotalItems(SearchResponse root) => root.totalItems;

  static SearchResponse _setTotalItems(SearchResponse root, int value) =>
      root.copyWith(totalItems: value);
}

/// The reflection-free value descriptor for [SearchResponse] (arrrrny/zorphy#1167).
final class _SearchResponseDescriptor
    implements ZorphyValueDescriptor<SearchResponse> {
  const _SearchResponseDescriptor._();

  static final List<ZorphyDescriptorField<SearchResponse, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SearchResponse, Object?>(
      'collections',
      (entity) => entity.collections,
      (entity, value) =>
          entity.copyWith(collections: value as List<CollectionResult>),
    )),
    (ZorphyDescriptorField<SearchResponse, Object?>(
      'facetValues',
      (entity) => entity.facetValues,
      (entity, value) =>
          entity.copyWith(facetValues: value as List<FacetValueResult>),
    )),
    (ZorphyDescriptorField<SearchResponse, Object?>(
      'items',
      (entity) => entity.items,
      (entity, value) => entity.copyWith(items: value as List<SearchResult>),
    )),
    (ZorphyDescriptorField<SearchResponse, Object?>(
      'totalItems',
      (entity) => entity.totalItems,
      (entity, value) => entity.copyWith(totalItems: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchResponse.collectionsPointer,
    SearchResponse.facetValuesPointer,
    SearchResponse.itemsPointer,
    SearchResponse.totalItemsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchResponse.collectionsPointer,
    SearchResponse.facetValuesPointer,
    SearchResponse.itemsPointer,
    SearchResponse.totalItemsPointer,
  ];

  String get typeName {
    return 'SearchResponse';
  }

  List<ZorphyDescriptorField<SearchResponse, Object?>> get fields {
    return [
      ZorphyDescriptorField<SearchResponse, Object?>(
        'collections',
        (entity) => entity.collections,
        (entity, value) =>
            entity.copyWith(collections: value as List<CollectionResult>),
      ),
      ZorphyDescriptorField<SearchResponse, Object?>(
        'facetValues',
        (entity) => entity.facetValues,
        (entity, value) =>
            entity.copyWith(facetValues: value as List<FacetValueResult>),
      ),
      ZorphyDescriptorField<SearchResponse, Object?>(
        'items',
        (entity) => entity.items,
        (entity, value) => entity.copyWith(items: value as List<SearchResult>),
      ),
      ZorphyDescriptorField<SearchResponse, Object?>(
        'totalItems',
        (entity) => entity.totalItems,
        (entity, value) => entity.copyWith(totalItems: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(SearchResponse entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchResponse> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchResponse.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SearchResponse, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SearchResponse, Object?>? _descriptorByPointer(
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
