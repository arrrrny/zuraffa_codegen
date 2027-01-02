// dart format width=80
part of 'get_collections_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class GetCollectionsVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetCollectionsVariables.fromTrusted({this.options});

  final CollectionListOptions? options;

  static const GetCollectionsVariablesLenses lenses =
      GetCollectionsVariablesLenses();

  static const ZorphyValueDescriptor<GetCollectionsVariables> descriptor =
      _GetCollectionsVariablesDescriptor._();

  static const String optionsPointer = '/options';

  GetCollectionsVariablesCopyWith get copyWith =>
      _GetCollectionsVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetCollectionsVariables && this.options == other.options;
  }

  @override
  int get hashCode => Object.hashAll([options]);

  @override
  String toString() => 'GetCollectionsVariables(options: ${options})';

  static ZorphyBoundaryResult<GetCollectionsVariables> fromWire(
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
      return BoundaryErr<GetCollectionsVariables>(
        targetType: 'GetCollectionsVariables',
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
        if (!<String>{'options'}.contains(key)) {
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
    final Object? raw_options = rawMap['options'];
    CollectionListOptions? _options;
    if (raw_options != null) {
      final map_options = _boundaryObject(
        raw_options,
        optionsPointer,
        violations,
      );
      if (map_options != null) {
        CollectionListOptions.fromWire(
          map_options,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _options = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, optionsPointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetCollectionsVariables>(
        targetType: 'GetCollectionsVariables',
        violations: violations,
      );
    }
    return BoundaryOk<GetCollectionsVariables>(
      GetCollectionsVariables.fromTrusted(options: _options),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetCollectionsVariables',
      );
    }
    final map = <String, Object?>{};
    final _options = this.options;
    if (_options != null) {
      map['options'] = _options.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<GetCollectionsVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetCollectionsVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetCollectionsVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetCollectionsVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      optionsPointer => ZorphyLens<GetCollectionsVariables, Object?>(
        path: optionsPointer,
        get: (root) => root.options,
        set: (root, value) =>
            root.copyWith(options: value as CollectionListOptions?),
      ),
      _ => null,
    };
  }
}

abstract interface class GetCollectionsVariablesCopyWith {
  GetCollectionsVariables call({Object? options = _sentinel});
}

final class _GetCollectionsVariablesCopyWith
    implements GetCollectionsVariablesCopyWith {
  const _GetCollectionsVariablesCopyWith(this._value);

  final GetCollectionsVariables _value;

  @override
  GetCollectionsVariables call({Object? options = _sentinel}) {
    _value;
    return GetCollectionsVariables.fromTrusted(
      options: _zorphyCopyWithIdentical(options, _sentinel)
          ? _value.options
          : options as CollectionListOptions?,
    );
  }
}

class GetCollectionsVariablesMockData {
  GetCollectionsVariablesMockData._();

  static GetCollectionsVariables single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetCollectionsVariablesMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetCollectionsVariables.fromTrusted(
      options: CollectionListOptionsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static GetCollectionsVariables? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetCollectionsVariables> list({int count = 10}) {
    return List<GetCollectionsVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetCollectionsVariablesWireFixtures {
  GetCollectionsVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetCollectionsVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final maps = <Map<String, Object?>>[];
    return maps;
  }
}

final class GetCollectionsData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetCollectionsData.fromTrusted({required this.collections});

  final GetCollectionsDataCollections collections;

  static const GetCollectionsDataLenses lenses = GetCollectionsDataLenses();

  static const ZorphyValueDescriptor<GetCollectionsData> descriptor =
      _GetCollectionsDataDescriptor._();

  static const String collectionsPointer = '/collections';

  GetCollectionsDataCopyWith get copyWith => _GetCollectionsDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetCollectionsData && this.collections == other.collections;
  }

  @override
  int get hashCode => Object.hashAll([collections]);

  @override
  String toString() => 'GetCollectionsData(collections: ${collections})';

  static ZorphyBoundaryResult<GetCollectionsData> fromWire(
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
      return BoundaryErr<GetCollectionsData>(
        targetType: 'GetCollectionsData',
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
        if (!<String>{'collections'}.contains(key)) {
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
    GetCollectionsDataCollections? _collections;
    final map_collections = _boundaryObject(
      raw_collections,
      collectionsPointer,
      violations,
    );
    if (map_collections != null) {
      GetCollectionsDataCollections.fromWire(
        map_collections,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _collections = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, collectionsPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetCollectionsData>(
        targetType: 'GetCollectionsData',
        violations: violations,
      );
    }
    return BoundaryOk<GetCollectionsData>(
      GetCollectionsData.fromTrusted(collections: _collections!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetCollectionsData',
      );
    }
    final map = <String, Object?>{};
    map['collections'] = this.collections.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<GetCollectionsData> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetCollectionsData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetCollectionsData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetCollectionsData, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/collections/')) {
        final nested = GetCollectionsDataCollections.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<GetCollectionsData, GetCollectionsDataCollections>(
          path: collectionsPointer,
          get: (root) => root.collections,
          set: (root, value) => root.copyWith(collections: value),
        ).then(nested);
      }
    }
    return switch (pointer) {
      collectionsPointer => ZorphyLens<GetCollectionsData, Object?>(
        path: collectionsPointer,
        get: (root) => root.collections,
        set: (root, value) =>
            root.copyWith(collections: value as GetCollectionsDataCollections),
      ),
      _ => null,
    };
  }
}

abstract interface class GetCollectionsDataCopyWith {
  GetCollectionsData call({GetCollectionsDataCollections? collections});
}

final class _GetCollectionsDataCopyWith implements GetCollectionsDataCopyWith {
  const _GetCollectionsDataCopyWith(this._value);

  final GetCollectionsData _value;

  @override
  GetCollectionsData call({Object? collections}) {
    _value;
    return GetCollectionsData.fromTrusted(
      collections: collections == null
          ? _value.collections
          : collections as GetCollectionsDataCollections,
    );
  }
}

class GetCollectionsDataMockData {
  GetCollectionsDataMockData._();

  static GetCollectionsData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetCollectionsDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetCollectionsData.fromTrusted(
      collections: GetCollectionsDataCollectionsMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static GetCollectionsData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetCollectionsData> list({int count = 10}) {
    return List<GetCollectionsData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetCollectionsDataWireFixtures {
  GetCollectionsDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetCollectionsDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('collections'));
    return maps;
  }
}

final class GetCollectionsDataCollections
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetCollectionsDataCollections.fromTrusted({
    required List<GetCollectionsDataCollectionsItems> items,
    required this.totalItems,
  }) : items = List<GetCollectionsDataCollectionsItems>.unmodifiable(items);

  final List<GetCollectionsDataCollectionsItems> items;

  final int totalItems;

  static const GetCollectionsDataCollectionsLenses lenses =
      GetCollectionsDataCollectionsLenses();

  static const ZorphyValueDescriptor<GetCollectionsDataCollections> descriptor =
      _GetCollectionsDataCollectionsDescriptor._();

  static const String itemsPointer = '/items';

  static const String totalItemsPointer = '/totalItems';

  GetCollectionsDataCollectionsCopyWith get copyWith =>
      _GetCollectionsDataCollectionsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetCollectionsDataCollections &&
        ZorphyCollections.equals(this.items, other.items) &&
        this.totalItems == other.totalItems;
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(items), totalItems]);

  @override
  String toString() =>
      'GetCollectionsDataCollections(items: ${items}, totalItems: ${totalItems})';

  static ZorphyBoundaryResult<GetCollectionsDataCollections> fromWire(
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
      return BoundaryErr<GetCollectionsDataCollections>(
        targetType: 'GetCollectionsDataCollections',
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
        if (!<String>{'items', 'totalItems'}.contains(key)) {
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
    List<GetCollectionsDataCollectionsItems>? _items;
    final list_items = _boundaryList(raw_items, itemsPointer, violations);
    if (list_items != null) {
      final decoded_items = <GetCollectionsDataCollectionsItems>[];
      for (var i = 0; i < list_items.length; i++) {
        final path_items = itemsPointer + '[$i]';
        final element_items = _boundaryObject(
          list_items[i],
          path_items,
          violations,
        );
        if (element_items != null) {
          GetCollectionsDataCollectionsItems.fromWire(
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
      return BoundaryErr<GetCollectionsDataCollections>(
        targetType: 'GetCollectionsDataCollections',
        violations: violations,
      );
    }
    return BoundaryOk<GetCollectionsDataCollections>(
      GetCollectionsDataCollections.fromTrusted(
        items: _items!,
        totalItems: _totalItems!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetCollectionsDataCollections',
      );
    }
    final map = <String, Object?>{};
    map['items'] = this.items
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['totalItems'] = this.totalItems;
    return map;
  }

  static ZorphyBoundaryResult<GetCollectionsDataCollections> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetCollectionsDataCollections.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetCollectionsDataCollections].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetCollectionsDataCollections, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      itemsPointer => ZorphyLens<GetCollectionsDataCollections, Object?>(
        path: itemsPointer,
        get: (root) => root.items,
        set: (root, value) => root.copyWith(
          items: value as List<GetCollectionsDataCollectionsItems>,
        ),
      ),
      totalItemsPointer => ZorphyLens<GetCollectionsDataCollections, Object?>(
        path: totalItemsPointer,
        get: (root) => root.totalItems,
        set: (root, value) => root.copyWith(totalItems: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class GetCollectionsDataCollectionsCopyWith {
  GetCollectionsDataCollections call({
    List<GetCollectionsDataCollectionsItems>? items,
    int? totalItems,
  });
}

final class _GetCollectionsDataCollectionsCopyWith
    implements GetCollectionsDataCollectionsCopyWith {
  const _GetCollectionsDataCollectionsCopyWith(this._value);

  final GetCollectionsDataCollections _value;

  @override
  GetCollectionsDataCollections call({Object? items, Object? totalItems}) {
    _value;
    return GetCollectionsDataCollections.fromTrusted(
      items: items == null
          ? _value.items
          : items as List<GetCollectionsDataCollectionsItems>,
      totalItems: totalItems == null ? _value.totalItems : totalItems as int,
    );
  }
}

class GetCollectionsDataCollectionsMockData {
  GetCollectionsDataCollectionsMockData._();

  static GetCollectionsDataCollections single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetCollectionsDataCollectionsMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetCollectionsDataCollections.fromTrusted(
      items: [
        ?GetCollectionsDataCollectionsItemsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      totalItems: seed % 97 + 372,
    );
  }

  static GetCollectionsDataCollections? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetCollectionsDataCollections> list({int count = 10}) {
    return List<GetCollectionsDataCollections>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetCollectionsDataCollectionsWireFixtures {
  GetCollectionsDataCollectionsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetCollectionsDataCollectionsMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('items'));
    maps.add(Map<String, Object?>.of(base)..['items'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('totalItems'));
    maps.add(Map<String, Object?>.of(base)..['totalItems'] = 'not-an-int');
    return maps;
  }
}

final class GetCollectionsDataCollectionsItems
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetCollectionsDataCollectionsItems.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.languageCode,
    required this.name,
    required this.slug,
    required List<GetCollectionsDataCollectionsItemsBreadcrumbs> breadcrumbs,
    required this.position,
    required this.description,
    this.featuredAsset,
    required List<GetCollectionsDataCollectionsItemsAssets> assets,
    required this.parentId,
    required List<GetCollectionsDataCollectionsItemsFilters> filters,
    required List<GetCollectionsDataCollectionsItemsTranslations> translations,
  }) : breadcrumbs =
           List<GetCollectionsDataCollectionsItemsBreadcrumbs>.unmodifiable(
             breadcrumbs,
           ),
       assets = List<GetCollectionsDataCollectionsItemsAssets>.unmodifiable(
         assets,
       ),
       filters = List<GetCollectionsDataCollectionsItemsFilters>.unmodifiable(
         filters,
       ),
       translations =
           List<GetCollectionsDataCollectionsItemsTranslations>.unmodifiable(
             translations,
           );

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final LanguageCode? languageCode;

  final String name;

  final String slug;

  final List<GetCollectionsDataCollectionsItemsBreadcrumbs> breadcrumbs;

  final int position;

  final String description;

  final GetCollectionsDataCollectionsItemsFeaturedAsset? featuredAsset;

  final List<GetCollectionsDataCollectionsItemsAssets> assets;

  final String parentId;

  final List<GetCollectionsDataCollectionsItemsFilters> filters;

  final List<GetCollectionsDataCollectionsItemsTranslations> translations;

  static const GetCollectionsDataCollectionsItemsLenses lenses =
      GetCollectionsDataCollectionsItemsLenses();

  static const ZorphyValueDescriptor<GetCollectionsDataCollectionsItems>
  descriptor = _GetCollectionsDataCollectionsItemsDescriptor._();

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

  GetCollectionsDataCollectionsItemsCopyWith get copyWith =>
      _GetCollectionsDataCollectionsItemsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetCollectionsDataCollectionsItems &&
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
      'GetCollectionsDataCollectionsItems(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, languageCode: ${languageCode}, name: ${name}, slug: ${slug}, breadcrumbs: ${breadcrumbs}, position: ${position}, description: ${description}, featuredAsset: ${featuredAsset}, assets: ${assets}, parentId: ${parentId}, filters: ${filters}, translations: ${translations})';

  static ZorphyBoundaryResult<GetCollectionsDataCollectionsItems> fromWire(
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
      return BoundaryErr<GetCollectionsDataCollectionsItems>(
        targetType: 'GetCollectionsDataCollectionsItems',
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
    List<GetCollectionsDataCollectionsItemsBreadcrumbs>? _breadcrumbs;
    final list_breadcrumbs = _boundaryList(
      raw_breadcrumbs,
      breadcrumbsPointer,
      violations,
    );
    if (list_breadcrumbs != null) {
      final decoded_breadcrumbs =
          <GetCollectionsDataCollectionsItemsBreadcrumbs>[];
      for (var i = 0; i < list_breadcrumbs.length; i++) {
        final path_breadcrumbs = breadcrumbsPointer + '[$i]';
        final element_breadcrumbs = _boundaryObject(
          list_breadcrumbs[i],
          path_breadcrumbs,
          violations,
        );
        if (element_breadcrumbs != null) {
          GetCollectionsDataCollectionsItemsBreadcrumbs.fromWire(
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
    GetCollectionsDataCollectionsItemsFeaturedAsset? _featuredAsset;
    if (raw_featuredAsset != null) {
      final map_featuredAsset = _boundaryObject(
        raw_featuredAsset,
        featuredAssetPointer,
        violations,
      );
      if (map_featuredAsset != null) {
        GetCollectionsDataCollectionsItemsFeaturedAsset.fromWire(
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
    List<GetCollectionsDataCollectionsItemsAssets>? _assets;
    final list_assets = _boundaryList(raw_assets, assetsPointer, violations);
    if (list_assets != null) {
      final decoded_assets = <GetCollectionsDataCollectionsItemsAssets>[];
      for (var i = 0; i < list_assets.length; i++) {
        final path_assets = assetsPointer + '[$i]';
        final element_assets = _boundaryObject(
          list_assets[i],
          path_assets,
          violations,
        );
        if (element_assets != null) {
          GetCollectionsDataCollectionsItemsAssets.fromWire(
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
    List<GetCollectionsDataCollectionsItemsFilters>? _filters;
    final list_filters = _boundaryList(raw_filters, filtersPointer, violations);
    if (list_filters != null) {
      final decoded_filters = <GetCollectionsDataCollectionsItemsFilters>[];
      for (var i = 0; i < list_filters.length; i++) {
        final path_filters = filtersPointer + '[$i]';
        final element_filters = _boundaryObject(
          list_filters[i],
          path_filters,
          violations,
        );
        if (element_filters != null) {
          GetCollectionsDataCollectionsItemsFilters.fromWire(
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
    List<GetCollectionsDataCollectionsItemsTranslations>? _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations =
          <GetCollectionsDataCollectionsItemsTranslations>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          GetCollectionsDataCollectionsItemsTranslations.fromWire(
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
      return BoundaryErr<GetCollectionsDataCollectionsItems>(
        targetType: 'GetCollectionsDataCollectionsItems',
        violations: violations,
      );
    }
    return BoundaryOk<GetCollectionsDataCollectionsItems>(
      GetCollectionsDataCollectionsItems.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetCollectionsDataCollectionsItems',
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

  static ZorphyBoundaryResult<GetCollectionsDataCollectionsItems> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetCollectionsDataCollectionsItems.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetCollectionsDataCollectionsItems].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetCollectionsDataCollectionsItems, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/featuredAsset/')) {
        final nested =
            GetCollectionsDataCollectionsItemsFeaturedAsset.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<GetCollectionsDataCollectionsItems, Object?>(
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
      idPointer => ZorphyLens<GetCollectionsDataCollectionsItems, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      createdAtPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItems, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItems, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      languageCodePointer =>
        ZorphyLens<GetCollectionsDataCollectionsItems, Object?>(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode?),
        ),
      namePointer => ZorphyLens<GetCollectionsDataCollectionsItems, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      slugPointer => ZorphyLens<GetCollectionsDataCollectionsItems, Object?>(
        path: slugPointer,
        get: (root) => root.slug,
        set: (root, value) => root.copyWith(slug: value as String),
      ),
      breadcrumbsPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItems, Object?>(
          path: breadcrumbsPointer,
          get: (root) => root.breadcrumbs,
          set: (root, value) => root.copyWith(
            breadcrumbs:
                value as List<GetCollectionsDataCollectionsItemsBreadcrumbs>,
          ),
        ),
      positionPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItems, Object?>(
          path: positionPointer,
          get: (root) => root.position,
          set: (root, value) => root.copyWith(position: value as int),
        ),
      descriptionPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItems, Object?>(
          path: descriptionPointer,
          get: (root) => root.description,
          set: (root, value) => root.copyWith(description: value as String),
        ),
      featuredAssetPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItems, Object?>(
          path: featuredAssetPointer,
          get: (root) => root.featuredAsset,
          set: (root, value) => root.copyWith(
            featuredAsset:
                value as GetCollectionsDataCollectionsItemsFeaturedAsset?,
          ),
        ),
      assetsPointer => ZorphyLens<GetCollectionsDataCollectionsItems, Object?>(
        path: assetsPointer,
        get: (root) => root.assets,
        set: (root, value) => root.copyWith(
          assets: value as List<GetCollectionsDataCollectionsItemsAssets>,
        ),
      ),
      parentIdPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItems, Object?>(
          path: parentIdPointer,
          get: (root) => root.parentId,
          set: (root, value) => root.copyWith(parentId: value as String),
        ),
      filtersPointer => ZorphyLens<GetCollectionsDataCollectionsItems, Object?>(
        path: filtersPointer,
        get: (root) => root.filters,
        set: (root, value) => root.copyWith(
          filters: value as List<GetCollectionsDataCollectionsItemsFilters>,
        ),
      ),
      translationsPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItems, Object?>(
          path: translationsPointer,
          get: (root) => root.translations,
          set: (root, value) => root.copyWith(
            translations:
                value as List<GetCollectionsDataCollectionsItemsTranslations>,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class GetCollectionsDataCollectionsItemsCopyWith {
  GetCollectionsDataCollectionsItems call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? languageCode = _sentinel,
    String? name,
    String? slug,
    List<GetCollectionsDataCollectionsItemsBreadcrumbs>? breadcrumbs,
    int? position,
    String? description,
    Object? featuredAsset = _sentinel,
    List<GetCollectionsDataCollectionsItemsAssets>? assets,
    String? parentId,
    List<GetCollectionsDataCollectionsItemsFilters>? filters,
    List<GetCollectionsDataCollectionsItemsTranslations>? translations,
  });
}

final class _GetCollectionsDataCollectionsItemsCopyWith
    implements GetCollectionsDataCollectionsItemsCopyWith {
  const _GetCollectionsDataCollectionsItemsCopyWith(this._value);

  final GetCollectionsDataCollectionsItems _value;

  @override
  GetCollectionsDataCollectionsItems call({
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
    return GetCollectionsDataCollectionsItems.fromTrusted(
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
          : breadcrumbs as List<GetCollectionsDataCollectionsItemsBreadcrumbs>,
      position: position == null ? _value.position : position as int,
      description: description == null
          ? _value.description
          : description as String,
      featuredAsset: _zorphyCopyWithIdentical(featuredAsset, _sentinel)
          ? _value.featuredAsset
          : featuredAsset as GetCollectionsDataCollectionsItemsFeaturedAsset?,
      assets: assets == null
          ? _value.assets
          : assets as List<GetCollectionsDataCollectionsItemsAssets>,
      parentId: parentId == null ? _value.parentId : parentId as String,
      filters: filters == null
          ? _value.filters
          : filters as List<GetCollectionsDataCollectionsItemsFilters>,
      translations: translations == null
          ? _value.translations
          : translations
                as List<GetCollectionsDataCollectionsItemsTranslations>,
    );
  }
}

class GetCollectionsDataCollectionsItemsMockData {
  GetCollectionsDataCollectionsItemsMockData._();

  static GetCollectionsDataCollectionsItems single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetCollectionsDataCollectionsItemsMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetCollectionsDataCollectionsItems.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      slug: 'slug-${seed}',
      breadcrumbs: [
        ?GetCollectionsDataCollectionsItemsBreadcrumbsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      position: seed % 97 + 305,
      description: 'description-${seed}',
      featuredAsset:
          GetCollectionsDataCollectionsItemsFeaturedAssetMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      assets: [
        ?GetCollectionsDataCollectionsItemsAssetsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      parentId: 'parentid-${seed}',
      filters: [
        ?GetCollectionsDataCollectionsItemsFiltersMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      translations: [
        ?GetCollectionsDataCollectionsItemsTranslationsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetCollectionsDataCollectionsItems? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetCollectionsDataCollectionsItems> list({int count = 10}) {
    return List<GetCollectionsDataCollectionsItems>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetCollectionsDataCollectionsItemsWireFixtures {
  GetCollectionsDataCollectionsItemsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetCollectionsDataCollectionsItemsMockData.single(seed: seed)
        .toWire();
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

final class GetCollectionsDataCollectionsItemsBreadcrumbs
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetCollectionsDataCollectionsItemsBreadcrumbs.fromTrusted({
    required this.id,
    required this.name,
    required this.slug,
  });

  final String id;

  final String name;

  final String slug;

  static const GetCollectionsDataCollectionsItemsBreadcrumbsLenses lenses =
      GetCollectionsDataCollectionsItemsBreadcrumbsLenses();

  static const ZorphyValueDescriptor<
    GetCollectionsDataCollectionsItemsBreadcrumbs
  >
  descriptor = _GetCollectionsDataCollectionsItemsBreadcrumbsDescriptor._();

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String slugPointer = '/slug';

  GetCollectionsDataCollectionsItemsBreadcrumbsCopyWith get copyWith =>
      _GetCollectionsDataCollectionsItemsBreadcrumbsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetCollectionsDataCollectionsItemsBreadcrumbs &&
        this.id == other.id &&
        this.name == other.name &&
        this.slug == other.slug;
  }

  @override
  int get hashCode => Object.hashAll([id, name, slug]);

  @override
  String toString() =>
      'GetCollectionsDataCollectionsItemsBreadcrumbs(id: ${id}, name: ${name}, slug: ${slug})';

  static ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsBreadcrumbs>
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
      return BoundaryErr<GetCollectionsDataCollectionsItemsBreadcrumbs>(
        targetType: 'GetCollectionsDataCollectionsItemsBreadcrumbs',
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
      return BoundaryErr<GetCollectionsDataCollectionsItemsBreadcrumbs>(
        targetType: 'GetCollectionsDataCollectionsItemsBreadcrumbs',
        violations: violations,
      );
    }
    return BoundaryOk<GetCollectionsDataCollectionsItemsBreadcrumbs>(
      GetCollectionsDataCollectionsItemsBreadcrumbs.fromTrusted(
        id: _id!,
        name: _name!,
        slug: _slug!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetCollectionsDataCollectionsItemsBreadcrumbs',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['name'] = this.name;
    map['slug'] = this.slug;
    return map;
  }

  static ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsBreadcrumbs>
  fromJson(Map<String, dynamic> json) {
    return GetCollectionsDataCollectionsItemsBreadcrumbs.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetCollectionsDataCollectionsItemsBreadcrumbs].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetCollectionsDataCollectionsItemsBreadcrumbs, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsBreadcrumbs, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      namePointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsBreadcrumbs, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      slugPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsBreadcrumbs, Object?>(
          path: slugPointer,
          get: (root) => root.slug,
          set: (root, value) => root.copyWith(slug: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class GetCollectionsDataCollectionsItemsBreadcrumbsCopyWith {
  GetCollectionsDataCollectionsItemsBreadcrumbs call({
    String? id,
    String? name,
    String? slug,
  });
}

final class _GetCollectionsDataCollectionsItemsBreadcrumbsCopyWith
    implements GetCollectionsDataCollectionsItemsBreadcrumbsCopyWith {
  const _GetCollectionsDataCollectionsItemsBreadcrumbsCopyWith(this._value);

  final GetCollectionsDataCollectionsItemsBreadcrumbs _value;

  @override
  GetCollectionsDataCollectionsItemsBreadcrumbs call({
    Object? id,
    Object? name,
    Object? slug,
  }) {
    _value;
    return GetCollectionsDataCollectionsItemsBreadcrumbs.fromTrusted(
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
      slug: slug == null ? _value.slug : slug as String,
    );
  }
}

class GetCollectionsDataCollectionsItemsBreadcrumbsMockData {
  GetCollectionsDataCollectionsItemsBreadcrumbsMockData._();

  static GetCollectionsDataCollectionsItemsBreadcrumbs single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetCollectionsDataCollectionsItemsBreadcrumbs.fromTrusted(
      id: 'id-${seed}',
      name: 'name-${seed}',
      slug: 'slug-${seed}',
    );
  }

  static GetCollectionsDataCollectionsItemsBreadcrumbs? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetCollectionsDataCollectionsItemsBreadcrumbs> list({
    int count = 10,
  }) {
    return List<GetCollectionsDataCollectionsItemsBreadcrumbs>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetCollectionsDataCollectionsItemsBreadcrumbsWireFixtures {
  GetCollectionsDataCollectionsItemsBreadcrumbsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetCollectionsDataCollectionsItemsBreadcrumbsMockData.single(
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

final class GetCollectionsDataCollectionsItemsFeaturedAsset
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetCollectionsDataCollectionsItemsFeaturedAsset.fromTrusted({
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
    required List<GetCollectionsDataCollectionsItemsFeaturedAssetTags> tags,
  }) : tags =
           List<
             GetCollectionsDataCollectionsItemsFeaturedAssetTags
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

  final GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint? focalPoint;

  final List<GetCollectionsDataCollectionsItemsFeaturedAssetTags> tags;

  static const GetCollectionsDataCollectionsItemsFeaturedAssetLenses lenses =
      GetCollectionsDataCollectionsItemsFeaturedAssetLenses();

  static const ZorphyValueDescriptor<
    GetCollectionsDataCollectionsItemsFeaturedAsset
  >
  descriptor = _GetCollectionsDataCollectionsItemsFeaturedAssetDescriptor._();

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

  GetCollectionsDataCollectionsItemsFeaturedAssetCopyWith get copyWith =>
      _GetCollectionsDataCollectionsItemsFeaturedAssetCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetCollectionsDataCollectionsItemsFeaturedAsset &&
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
      'GetCollectionsDataCollectionsItemsFeaturedAsset(createdAt: ${createdAt}, updatedAt: ${updatedAt}, id: ${id}, name: ${name}, type: ${type}, fileSize: ${fileSize}, mimeType: ${mimeType}, width: ${width}, height: ${height}, source: ${source}, preview: ${preview}, focalPoint: ${focalPoint}, tags: ${tags})';

  static ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsFeaturedAsset>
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
      return BoundaryErr<GetCollectionsDataCollectionsItemsFeaturedAsset>(
        targetType: 'GetCollectionsDataCollectionsItemsFeaturedAsset',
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
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint? _focalPoint;
    if (raw_focalPoint != null) {
      final map_focalPoint = _boundaryObject(
        raw_focalPoint,
        focalPointPointer,
        violations,
      );
      if (map_focalPoint != null) {
        GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint.fromWire(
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
    List<GetCollectionsDataCollectionsItemsFeaturedAssetTags>? _tags;
    final list_tags = _boundaryList(raw_tags, tagsPointer, violations);
    if (list_tags != null) {
      final decoded_tags =
          <GetCollectionsDataCollectionsItemsFeaturedAssetTags>[];
      for (var i = 0; i < list_tags.length; i++) {
        final path_tags = tagsPointer + '[$i]';
        final element_tags = _boundaryObject(
          list_tags[i],
          path_tags,
          violations,
        );
        if (element_tags != null) {
          GetCollectionsDataCollectionsItemsFeaturedAssetTags.fromWire(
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
      return BoundaryErr<GetCollectionsDataCollectionsItemsFeaturedAsset>(
        targetType: 'GetCollectionsDataCollectionsItemsFeaturedAsset',
        violations: violations,
      );
    }
    return BoundaryOk<GetCollectionsDataCollectionsItemsFeaturedAsset>(
      GetCollectionsDataCollectionsItemsFeaturedAsset.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetCollectionsDataCollectionsItemsFeaturedAsset',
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

  static ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsFeaturedAsset>
  fromJson(Map<String, dynamic> json) {
    return GetCollectionsDataCollectionsItemsFeaturedAsset.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetCollectionsDataCollectionsItemsFeaturedAsset].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, Object?>?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/focalPoint/')) {
        final nested =
            GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<
          GetCollectionsDataCollectionsItemsFeaturedAsset,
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
        ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      idPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      namePointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      typePointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, Object?>(
          path: typePointer,
          get: (root) => root.type,
          set: (root, value) => root.copyWith(type: value as AssetType),
        ),
      fileSizePointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, Object?>(
          path: fileSizePointer,
          get: (root) => root.fileSize,
          set: (root, value) => root.copyWith(fileSize: value as int),
        ),
      mimeTypePointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, Object?>(
          path: mimeTypePointer,
          get: (root) => root.mimeType,
          set: (root, value) => root.copyWith(mimeType: value as String),
        ),
      widthPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, Object?>(
          path: widthPointer,
          get: (root) => root.width,
          set: (root, value) => root.copyWith(width: value as int),
        ),
      heightPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, Object?>(
          path: heightPointer,
          get: (root) => root.height,
          set: (root, value) => root.copyWith(height: value as int),
        ),
      sourcePointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, Object?>(
          path: sourcePointer,
          get: (root) => root.source,
          set: (root, value) => root.copyWith(source: value as String),
        ),
      previewPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, Object?>(
          path: previewPointer,
          get: (root) => root.preview,
          set: (root, value) => root.copyWith(preview: value as String),
        ),
      focalPointPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, Object?>(
          path: focalPointPointer,
          get: (root) => root.focalPoint,
          set: (root, value) => root.copyWith(
            focalPoint:
                value
                    as GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint?,
          ),
        ),
      tagsPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, Object?>(
          path: tagsPointer,
          get: (root) => root.tags,
          set: (root, value) => root.copyWith(
            tags:
                value
                    as List<
                      GetCollectionsDataCollectionsItemsFeaturedAssetTags
                    >,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class GetCollectionsDataCollectionsItemsFeaturedAssetCopyWith {
  GetCollectionsDataCollectionsItemsFeaturedAsset call({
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
    List<GetCollectionsDataCollectionsItemsFeaturedAssetTags>? tags,
  });
}

final class _GetCollectionsDataCollectionsItemsFeaturedAssetCopyWith
    implements GetCollectionsDataCollectionsItemsFeaturedAssetCopyWith {
  const _GetCollectionsDataCollectionsItemsFeaturedAssetCopyWith(this._value);

  final GetCollectionsDataCollectionsItemsFeaturedAsset _value;

  @override
  GetCollectionsDataCollectionsItemsFeaturedAsset call({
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
    return GetCollectionsDataCollectionsItemsFeaturedAsset.fromTrusted(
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
                as GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint?,
      tags: tags == null
          ? _value.tags
          : tags as List<GetCollectionsDataCollectionsItemsFeaturedAssetTags>,
    );
  }
}

class GetCollectionsDataCollectionsItemsFeaturedAssetMockData {
  GetCollectionsDataCollectionsItemsFeaturedAssetMockData._();

  static GetCollectionsDataCollectionsItemsFeaturedAsset single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetCollectionsDataCollectionsItemsFeaturedAssetMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetCollectionsDataCollectionsItemsFeaturedAsset.fromTrusted(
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
          GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      tags: [
        ?GetCollectionsDataCollectionsItemsFeaturedAssetTagsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetCollectionsDataCollectionsItemsFeaturedAsset? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetCollectionsDataCollectionsItemsFeaturedAsset> list({
    int count = 10,
  }) {
    return List<GetCollectionsDataCollectionsItemsFeaturedAsset>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetCollectionsDataCollectionsItemsFeaturedAssetWireFixtures {
  GetCollectionsDataCollectionsItemsFeaturedAssetWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetCollectionsDataCollectionsItemsFeaturedAssetMockData.single(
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

final class GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint.fromTrusted({
    required this.x,
    required this.y,
  });

  final double x;

  final double y;

  static const GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointLenses
  lenses = GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointLenses();

  static const ZorphyValueDescriptor<
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint
  >
  descriptor =
      _GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointDescriptor._();

  static const String xPointer = '/x';

  static const String yPointer = '/y';

  GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointCopyWith
  get copyWith =>
      _GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint &&
        this.x == other.x &&
        this.y == other.y;
  }

  @override
  int get hashCode => Object.hashAll([x, y]);

  @override
  String toString() =>
      'GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint(x: ${x}, y: ${y})';

  static ZorphyBoundaryResult<
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint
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
        GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint
      >(
        targetType: 'GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint',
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
        GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint
      >(
        targetType: 'GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint',
        violations: violations,
      );
    }
    return BoundaryOk<
      GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint
    >(
      GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint.fromTrusted(
        x: _x!,
        y: _y!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint',
      );
    }
    final map = <String, Object?>{};
    map['x'] = this.x;
    map['y'] = this.y;
    return map;
  }

  static ZorphyBoundaryResult<
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint
  >
  fromJson(Map<String, dynamic> json) {
    return GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      xPointer =>
        ZorphyLens<
          GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint,
          Object?
        >(
          path: xPointer,
          get: (root) => root.x,
          set: (root, value) => root.copyWith(x: value as double),
        ),
      yPointer =>
        ZorphyLens<
          GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint,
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

abstract interface class GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointCopyWith {
  GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint call({
    double? x,
    double? y,
  });
}

final class _GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointCopyWith
    implements
        GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointCopyWith {
  const _GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointCopyWith(
    this._value,
  );

  final GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint _value;

  @override
  GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint call({
    Object? x,
    Object? y,
  }) {
    _value;
    return GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint.fromTrusted(
      x: x == null ? _value.x : x as double,
      y: y == null ? _value.y : y as double,
    );
  }
}

class GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointMockData {
  GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointMockData._();

  static GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint.fromTrusted(
      x: (seed % 97 + 120).toDouble() + 0.5,
      y: (seed % 97 + 121).toDouble() + 0.5,
    );
  }

  static GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint> list({
    int count = 10,
  }) {
    return List<
      GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint
    >.generate(count, (index) => single(seed: index));
  }
}

class GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointWireFixtures {
  GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointMockData.single(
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

final class GetCollectionsDataCollectionsItemsFeaturedAssetTags
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetCollectionsDataCollectionsItemsFeaturedAssetTags.fromTrusted({
    required this.id,
    required this.value,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  final String value;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const GetCollectionsDataCollectionsItemsFeaturedAssetTagsLenses
  lenses = GetCollectionsDataCollectionsItemsFeaturedAssetTagsLenses();

  static const ZorphyValueDescriptor<
    GetCollectionsDataCollectionsItemsFeaturedAssetTags
  >
  descriptor =
      _GetCollectionsDataCollectionsItemsFeaturedAssetTagsDescriptor._();

  static const String idPointer = '/id';

  static const String valuePointer = '/value';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  GetCollectionsDataCollectionsItemsFeaturedAssetTagsCopyWith get copyWith =>
      _GetCollectionsDataCollectionsItemsFeaturedAssetTagsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetCollectionsDataCollectionsItemsFeaturedAssetTags &&
        this.id == other.id &&
        this.value == other.value &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([id, value, createdAt, updatedAt]);

  @override
  String toString() =>
      'GetCollectionsDataCollectionsItemsFeaturedAssetTags(id: ${id}, value: ${value}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<
    GetCollectionsDataCollectionsItemsFeaturedAssetTags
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
      return BoundaryErr<GetCollectionsDataCollectionsItemsFeaturedAssetTags>(
        targetType: 'GetCollectionsDataCollectionsItemsFeaturedAssetTags',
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
      return BoundaryErr<GetCollectionsDataCollectionsItemsFeaturedAssetTags>(
        targetType: 'GetCollectionsDataCollectionsItemsFeaturedAssetTags',
        violations: violations,
      );
    }
    return BoundaryOk<GetCollectionsDataCollectionsItemsFeaturedAssetTags>(
      GetCollectionsDataCollectionsItemsFeaturedAssetTags.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetCollectionsDataCollectionsItemsFeaturedAssetTags',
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
    GetCollectionsDataCollectionsItemsFeaturedAssetTags
  >
  fromJson(Map<String, dynamic> json) {
    return GetCollectionsDataCollectionsItemsFeaturedAssetTags.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetCollectionsDataCollectionsItemsFeaturedAssetTags].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    GetCollectionsDataCollectionsItemsFeaturedAssetTags,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          GetCollectionsDataCollectionsItemsFeaturedAssetTags,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      valuePointer =>
        ZorphyLens<
          GetCollectionsDataCollectionsItemsFeaturedAssetTags,
          Object?
        >(
          path: valuePointer,
          get: (root) => root.value,
          set: (root, value) => root.copyWith(value: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<
          GetCollectionsDataCollectionsItemsFeaturedAssetTags,
          Object?
        >(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<
          GetCollectionsDataCollectionsItemsFeaturedAssetTags,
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

abstract interface class GetCollectionsDataCollectionsItemsFeaturedAssetTagsCopyWith {
  GetCollectionsDataCollectionsItemsFeaturedAssetTags call({
    String? id,
    String? value,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _GetCollectionsDataCollectionsItemsFeaturedAssetTagsCopyWith
    implements GetCollectionsDataCollectionsItemsFeaturedAssetTagsCopyWith {
  const _GetCollectionsDataCollectionsItemsFeaturedAssetTagsCopyWith(
    this._value,
  );

  final GetCollectionsDataCollectionsItemsFeaturedAssetTags _value;

  @override
  GetCollectionsDataCollectionsItemsFeaturedAssetTags call({
    Object? id,
    Object? value,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return GetCollectionsDataCollectionsItemsFeaturedAssetTags.fromTrusted(
      id: id == null ? _value.id : id as String,
      value: value == null ? _value.value : value as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

class GetCollectionsDataCollectionsItemsFeaturedAssetTagsMockData {
  GetCollectionsDataCollectionsItemsFeaturedAssetTagsMockData._();

  static GetCollectionsDataCollectionsItemsFeaturedAssetTags single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetCollectionsDataCollectionsItemsFeaturedAssetTags.fromTrusted(
      id: 'id-${seed}',
      value: 'value-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static GetCollectionsDataCollectionsItemsFeaturedAssetTags? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetCollectionsDataCollectionsItemsFeaturedAssetTags> list({
    int count = 10,
  }) {
    return List<GetCollectionsDataCollectionsItemsFeaturedAssetTags>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetCollectionsDataCollectionsItemsFeaturedAssetTagsWireFixtures {
  GetCollectionsDataCollectionsItemsFeaturedAssetTagsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetCollectionsDataCollectionsItemsFeaturedAssetTagsMockData.single(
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

final class GetCollectionsDataCollectionsItemsAssets
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetCollectionsDataCollectionsItemsAssets.fromTrusted({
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
    required List<GetCollectionsDataCollectionsItemsAssetsTags> tags,
  }) : tags = List<GetCollectionsDataCollectionsItemsAssetsTags>.unmodifiable(
         tags,
       );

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

  final GetCollectionsDataCollectionsItemsAssetsFocalPoint? focalPoint;

  final List<GetCollectionsDataCollectionsItemsAssetsTags> tags;

  static const GetCollectionsDataCollectionsItemsAssetsLenses lenses =
      GetCollectionsDataCollectionsItemsAssetsLenses();

  static const ZorphyValueDescriptor<GetCollectionsDataCollectionsItemsAssets>
  descriptor = _GetCollectionsDataCollectionsItemsAssetsDescriptor._();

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

  GetCollectionsDataCollectionsItemsAssetsCopyWith get copyWith =>
      _GetCollectionsDataCollectionsItemsAssetsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetCollectionsDataCollectionsItemsAssets &&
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
      'GetCollectionsDataCollectionsItemsAssets(createdAt: ${createdAt}, updatedAt: ${updatedAt}, id: ${id}, name: ${name}, type: ${type}, fileSize: ${fileSize}, mimeType: ${mimeType}, width: ${width}, height: ${height}, source: ${source}, preview: ${preview}, focalPoint: ${focalPoint}, tags: ${tags})';

  static ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsAssets>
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
      return BoundaryErr<GetCollectionsDataCollectionsItemsAssets>(
        targetType: 'GetCollectionsDataCollectionsItemsAssets',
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
    GetCollectionsDataCollectionsItemsAssetsFocalPoint? _focalPoint;
    if (raw_focalPoint != null) {
      final map_focalPoint = _boundaryObject(
        raw_focalPoint,
        focalPointPointer,
        violations,
      );
      if (map_focalPoint != null) {
        GetCollectionsDataCollectionsItemsAssetsFocalPoint.fromWire(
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
    List<GetCollectionsDataCollectionsItemsAssetsTags>? _tags;
    final list_tags = _boundaryList(raw_tags, tagsPointer, violations);
    if (list_tags != null) {
      final decoded_tags = <GetCollectionsDataCollectionsItemsAssetsTags>[];
      for (var i = 0; i < list_tags.length; i++) {
        final path_tags = tagsPointer + '[$i]';
        final element_tags = _boundaryObject(
          list_tags[i],
          path_tags,
          violations,
        );
        if (element_tags != null) {
          GetCollectionsDataCollectionsItemsAssetsTags.fromWire(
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
      return BoundaryErr<GetCollectionsDataCollectionsItemsAssets>(
        targetType: 'GetCollectionsDataCollectionsItemsAssets',
        violations: violations,
      );
    }
    return BoundaryOk<GetCollectionsDataCollectionsItemsAssets>(
      GetCollectionsDataCollectionsItemsAssets.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetCollectionsDataCollectionsItemsAssets',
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

  static ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsAssets>
  fromJson(Map<String, dynamic> json) {
    return GetCollectionsDataCollectionsItemsAssets.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetCollectionsDataCollectionsItemsAssets].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetCollectionsDataCollectionsItemsAssets, Object?>?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/focalPoint/')) {
        final nested =
            GetCollectionsDataCollectionsItemsAssetsFocalPoint.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<GetCollectionsDataCollectionsItemsAssets, Object?>(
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
        ZorphyLens<GetCollectionsDataCollectionsItemsAssets, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsAssets, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      idPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsAssets, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      namePointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsAssets, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      typePointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsAssets, Object?>(
          path: typePointer,
          get: (root) => root.type,
          set: (root, value) => root.copyWith(type: value as AssetType),
        ),
      fileSizePointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsAssets, Object?>(
          path: fileSizePointer,
          get: (root) => root.fileSize,
          set: (root, value) => root.copyWith(fileSize: value as int),
        ),
      mimeTypePointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsAssets, Object?>(
          path: mimeTypePointer,
          get: (root) => root.mimeType,
          set: (root, value) => root.copyWith(mimeType: value as String),
        ),
      widthPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsAssets, Object?>(
          path: widthPointer,
          get: (root) => root.width,
          set: (root, value) => root.copyWith(width: value as int),
        ),
      heightPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsAssets, Object?>(
          path: heightPointer,
          get: (root) => root.height,
          set: (root, value) => root.copyWith(height: value as int),
        ),
      sourcePointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsAssets, Object?>(
          path: sourcePointer,
          get: (root) => root.source,
          set: (root, value) => root.copyWith(source: value as String),
        ),
      previewPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsAssets, Object?>(
          path: previewPointer,
          get: (root) => root.preview,
          set: (root, value) => root.copyWith(preview: value as String),
        ),
      focalPointPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsAssets, Object?>(
          path: focalPointPointer,
          get: (root) => root.focalPoint,
          set: (root, value) => root.copyWith(
            focalPoint:
                value as GetCollectionsDataCollectionsItemsAssetsFocalPoint?,
          ),
        ),
      tagsPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsAssets, Object?>(
          path: tagsPointer,
          get: (root) => root.tags,
          set: (root, value) => root.copyWith(
            tags: value as List<GetCollectionsDataCollectionsItemsAssetsTags>,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class GetCollectionsDataCollectionsItemsAssetsCopyWith {
  GetCollectionsDataCollectionsItemsAssets call({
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
    List<GetCollectionsDataCollectionsItemsAssetsTags>? tags,
  });
}

final class _GetCollectionsDataCollectionsItemsAssetsCopyWith
    implements GetCollectionsDataCollectionsItemsAssetsCopyWith {
  const _GetCollectionsDataCollectionsItemsAssetsCopyWith(this._value);

  final GetCollectionsDataCollectionsItemsAssets _value;

  @override
  GetCollectionsDataCollectionsItemsAssets call({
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
    return GetCollectionsDataCollectionsItemsAssets.fromTrusted(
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
          : focalPoint as GetCollectionsDataCollectionsItemsAssetsFocalPoint?,
      tags: tags == null
          ? _value.tags
          : tags as List<GetCollectionsDataCollectionsItemsAssetsTags>,
    );
  }
}

class GetCollectionsDataCollectionsItemsAssetsMockData {
  GetCollectionsDataCollectionsItemsAssetsMockData._();

  static GetCollectionsDataCollectionsItemsAssets single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetCollectionsDataCollectionsItemsAssetsMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetCollectionsDataCollectionsItemsAssets.fromTrusted(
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
          GetCollectionsDataCollectionsItemsAssetsFocalPointMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      tags: [
        ?GetCollectionsDataCollectionsItemsAssetsTagsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetCollectionsDataCollectionsItemsAssets? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetCollectionsDataCollectionsItemsAssets> list({int count = 10}) {
    return List<GetCollectionsDataCollectionsItemsAssets>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetCollectionsDataCollectionsItemsAssetsWireFixtures {
  GetCollectionsDataCollectionsItemsAssetsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetCollectionsDataCollectionsItemsAssetsMockData.single(seed: seed)
        .toWire();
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

final class GetCollectionsDataCollectionsItemsAssetsFocalPoint
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetCollectionsDataCollectionsItemsAssetsFocalPoint.fromTrusted({
    required this.x,
    required this.y,
  });

  final double x;

  final double y;

  static const GetCollectionsDataCollectionsItemsAssetsFocalPointLenses lenses =
      GetCollectionsDataCollectionsItemsAssetsFocalPointLenses();

  static const ZorphyValueDescriptor<
    GetCollectionsDataCollectionsItemsAssetsFocalPoint
  >
  descriptor =
      _GetCollectionsDataCollectionsItemsAssetsFocalPointDescriptor._();

  static const String xPointer = '/x';

  static const String yPointer = '/y';

  GetCollectionsDataCollectionsItemsAssetsFocalPointCopyWith get copyWith =>
      _GetCollectionsDataCollectionsItemsAssetsFocalPointCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetCollectionsDataCollectionsItemsAssetsFocalPoint &&
        this.x == other.x &&
        this.y == other.y;
  }

  @override
  int get hashCode => Object.hashAll([x, y]);

  @override
  String toString() =>
      'GetCollectionsDataCollectionsItemsAssetsFocalPoint(x: ${x}, y: ${y})';

  static ZorphyBoundaryResult<
    GetCollectionsDataCollectionsItemsAssetsFocalPoint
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
      return BoundaryErr<GetCollectionsDataCollectionsItemsAssetsFocalPoint>(
        targetType: 'GetCollectionsDataCollectionsItemsAssetsFocalPoint',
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
      return BoundaryErr<GetCollectionsDataCollectionsItemsAssetsFocalPoint>(
        targetType: 'GetCollectionsDataCollectionsItemsAssetsFocalPoint',
        violations: violations,
      );
    }
    return BoundaryOk<GetCollectionsDataCollectionsItemsAssetsFocalPoint>(
      GetCollectionsDataCollectionsItemsAssetsFocalPoint.fromTrusted(
        x: _x!,
        y: _y!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetCollectionsDataCollectionsItemsAssetsFocalPoint',
      );
    }
    final map = <String, Object?>{};
    map['x'] = this.x;
    map['y'] = this.y;
    return map;
  }

  static ZorphyBoundaryResult<
    GetCollectionsDataCollectionsItemsAssetsFocalPoint
  >
  fromJson(Map<String, dynamic> json) {
    return GetCollectionsDataCollectionsItemsAssetsFocalPoint.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetCollectionsDataCollectionsItemsAssetsFocalPoint].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    GetCollectionsDataCollectionsItemsAssetsFocalPoint,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      xPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsAssetsFocalPoint, Object?>(
          path: xPointer,
          get: (root) => root.x,
          set: (root, value) => root.copyWith(x: value as double),
        ),
      yPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsAssetsFocalPoint, Object?>(
          path: yPointer,
          get: (root) => root.y,
          set: (root, value) => root.copyWith(y: value as double),
        ),
      _ => null,
    };
  }
}

abstract interface class GetCollectionsDataCollectionsItemsAssetsFocalPointCopyWith {
  GetCollectionsDataCollectionsItemsAssetsFocalPoint call({
    double? x,
    double? y,
  });
}

final class _GetCollectionsDataCollectionsItemsAssetsFocalPointCopyWith
    implements GetCollectionsDataCollectionsItemsAssetsFocalPointCopyWith {
  const _GetCollectionsDataCollectionsItemsAssetsFocalPointCopyWith(
    this._value,
  );

  final GetCollectionsDataCollectionsItemsAssetsFocalPoint _value;

  @override
  GetCollectionsDataCollectionsItemsAssetsFocalPoint call({
    Object? x,
    Object? y,
  }) {
    _value;
    return GetCollectionsDataCollectionsItemsAssetsFocalPoint.fromTrusted(
      x: x == null ? _value.x : x as double,
      y: y == null ? _value.y : y as double,
    );
  }
}

class GetCollectionsDataCollectionsItemsAssetsFocalPointMockData {
  GetCollectionsDataCollectionsItemsAssetsFocalPointMockData._();

  static GetCollectionsDataCollectionsItemsAssetsFocalPoint single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetCollectionsDataCollectionsItemsAssetsFocalPoint.fromTrusted(
      x: (seed % 97 + 120).toDouble() + 0.5,
      y: (seed % 97 + 121).toDouble() + 0.5,
    );
  }

  static GetCollectionsDataCollectionsItemsAssetsFocalPoint? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetCollectionsDataCollectionsItemsAssetsFocalPoint> list({
    int count = 10,
  }) {
    return List<GetCollectionsDataCollectionsItemsAssetsFocalPoint>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetCollectionsDataCollectionsItemsAssetsFocalPointWireFixtures {
  GetCollectionsDataCollectionsItemsAssetsFocalPointWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetCollectionsDataCollectionsItemsAssetsFocalPointMockData.single(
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

final class GetCollectionsDataCollectionsItemsAssetsTags
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetCollectionsDataCollectionsItemsAssetsTags.fromTrusted({
    required this.id,
    required this.value,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  final String value;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const GetCollectionsDataCollectionsItemsAssetsTagsLenses lenses =
      GetCollectionsDataCollectionsItemsAssetsTagsLenses();

  static const ZorphyValueDescriptor<
    GetCollectionsDataCollectionsItemsAssetsTags
  >
  descriptor = _GetCollectionsDataCollectionsItemsAssetsTagsDescriptor._();

  static const String idPointer = '/id';

  static const String valuePointer = '/value';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  GetCollectionsDataCollectionsItemsAssetsTagsCopyWith get copyWith =>
      _GetCollectionsDataCollectionsItemsAssetsTagsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetCollectionsDataCollectionsItemsAssetsTags &&
        this.id == other.id &&
        this.value == other.value &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([id, value, createdAt, updatedAt]);

  @override
  String toString() =>
      'GetCollectionsDataCollectionsItemsAssetsTags(id: ${id}, value: ${value}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsAssetsTags>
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
      return BoundaryErr<GetCollectionsDataCollectionsItemsAssetsTags>(
        targetType: 'GetCollectionsDataCollectionsItemsAssetsTags',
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
      return BoundaryErr<GetCollectionsDataCollectionsItemsAssetsTags>(
        targetType: 'GetCollectionsDataCollectionsItemsAssetsTags',
        violations: violations,
      );
    }
    return BoundaryOk<GetCollectionsDataCollectionsItemsAssetsTags>(
      GetCollectionsDataCollectionsItemsAssetsTags.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetCollectionsDataCollectionsItemsAssetsTags',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['value'] = this.value;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsAssetsTags>
  fromJson(Map<String, dynamic> json) {
    return GetCollectionsDataCollectionsItemsAssetsTags.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetCollectionsDataCollectionsItemsAssetsTags].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetCollectionsDataCollectionsItemsAssetsTags, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsAssetsTags, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      valuePointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsAssetsTags, Object?>(
          path: valuePointer,
          get: (root) => root.value,
          set: (root, value) => root.copyWith(value: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsAssetsTags, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsAssetsTags, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      _ => null,
    };
  }
}

abstract interface class GetCollectionsDataCollectionsItemsAssetsTagsCopyWith {
  GetCollectionsDataCollectionsItemsAssetsTags call({
    String? id,
    String? value,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _GetCollectionsDataCollectionsItemsAssetsTagsCopyWith
    implements GetCollectionsDataCollectionsItemsAssetsTagsCopyWith {
  const _GetCollectionsDataCollectionsItemsAssetsTagsCopyWith(this._value);

  final GetCollectionsDataCollectionsItemsAssetsTags _value;

  @override
  GetCollectionsDataCollectionsItemsAssetsTags call({
    Object? id,
    Object? value,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return GetCollectionsDataCollectionsItemsAssetsTags.fromTrusted(
      id: id == null ? _value.id : id as String,
      value: value == null ? _value.value : value as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

class GetCollectionsDataCollectionsItemsAssetsTagsMockData {
  GetCollectionsDataCollectionsItemsAssetsTagsMockData._();

  static GetCollectionsDataCollectionsItemsAssetsTags single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetCollectionsDataCollectionsItemsAssetsTags.fromTrusted(
      id: 'id-${seed}',
      value: 'value-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static GetCollectionsDataCollectionsItemsAssetsTags? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetCollectionsDataCollectionsItemsAssetsTags> list({
    int count = 10,
  }) {
    return List<GetCollectionsDataCollectionsItemsAssetsTags>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetCollectionsDataCollectionsItemsAssetsTagsWireFixtures {
  GetCollectionsDataCollectionsItemsAssetsTagsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetCollectionsDataCollectionsItemsAssetsTagsMockData.single(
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

final class GetCollectionsDataCollectionsItemsFilters
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetCollectionsDataCollectionsItemsFilters.fromTrusted({
    required this.code,
    required List<GetCollectionsDataCollectionsItemsFiltersArgs> args,
  }) : args = List<GetCollectionsDataCollectionsItemsFiltersArgs>.unmodifiable(
         args,
       );

  final String code;

  final List<GetCollectionsDataCollectionsItemsFiltersArgs> args;

  static const GetCollectionsDataCollectionsItemsFiltersLenses lenses =
      GetCollectionsDataCollectionsItemsFiltersLenses();

  static const ZorphyValueDescriptor<GetCollectionsDataCollectionsItemsFilters>
  descriptor = _GetCollectionsDataCollectionsItemsFiltersDescriptor._();

  static const String codePointer = '/code';

  static const String argsPointer = '/args';

  GetCollectionsDataCollectionsItemsFiltersCopyWith get copyWith =>
      _GetCollectionsDataCollectionsItemsFiltersCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetCollectionsDataCollectionsItemsFilters &&
        this.code == other.code &&
        ZorphyCollections.equals(this.args, other.args);
  }

  @override
  int get hashCode => Object.hashAll([code, ZorphyCollections.hash(args)]);

  @override
  String toString() =>
      'GetCollectionsDataCollectionsItemsFilters(code: ${code}, args: ${args})';

  static ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsFilters>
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
      return BoundaryErr<GetCollectionsDataCollectionsItemsFilters>(
        targetType: 'GetCollectionsDataCollectionsItemsFilters',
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
    List<GetCollectionsDataCollectionsItemsFiltersArgs>? _args;
    final list_args = _boundaryList(raw_args, argsPointer, violations);
    if (list_args != null) {
      final decoded_args = <GetCollectionsDataCollectionsItemsFiltersArgs>[];
      for (var i = 0; i < list_args.length; i++) {
        final path_args = argsPointer + '[$i]';
        final element_args = _boundaryObject(
          list_args[i],
          path_args,
          violations,
        );
        if (element_args != null) {
          GetCollectionsDataCollectionsItemsFiltersArgs.fromWire(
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
      return BoundaryErr<GetCollectionsDataCollectionsItemsFilters>(
        targetType: 'GetCollectionsDataCollectionsItemsFilters',
        violations: violations,
      );
    }
    return BoundaryOk<GetCollectionsDataCollectionsItemsFilters>(
      GetCollectionsDataCollectionsItemsFilters.fromTrusted(
        code: _code!,
        args: _args!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetCollectionsDataCollectionsItemsFilters',
      );
    }
    final map = <String, Object?>{};
    map['code'] = this.code;
    map['args'] = this.args
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsFilters>
  fromJson(Map<String, dynamic> json) {
    return GetCollectionsDataCollectionsItemsFilters.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetCollectionsDataCollectionsItemsFilters].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetCollectionsDataCollectionsItemsFilters, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      codePointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsFilters, Object?>(
          path: codePointer,
          get: (root) => root.code,
          set: (root, value) => root.copyWith(code: value as String),
        ),
      argsPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsFilters, Object?>(
          path: argsPointer,
          get: (root) => root.args,
          set: (root, value) => root.copyWith(
            args: value as List<GetCollectionsDataCollectionsItemsFiltersArgs>,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class GetCollectionsDataCollectionsItemsFiltersCopyWith {
  GetCollectionsDataCollectionsItemsFilters call({
    String? code,
    List<GetCollectionsDataCollectionsItemsFiltersArgs>? args,
  });
}

final class _GetCollectionsDataCollectionsItemsFiltersCopyWith
    implements GetCollectionsDataCollectionsItemsFiltersCopyWith {
  const _GetCollectionsDataCollectionsItemsFiltersCopyWith(this._value);

  final GetCollectionsDataCollectionsItemsFilters _value;

  @override
  GetCollectionsDataCollectionsItemsFilters call({Object? code, Object? args}) {
    _value;
    return GetCollectionsDataCollectionsItemsFilters.fromTrusted(
      code: code == null ? _value.code : code as String,
      args: args == null
          ? _value.args
          : args as List<GetCollectionsDataCollectionsItemsFiltersArgs>,
    );
  }
}

class GetCollectionsDataCollectionsItemsFiltersMockData {
  GetCollectionsDataCollectionsItemsFiltersMockData._();

  static GetCollectionsDataCollectionsItemsFilters single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetCollectionsDataCollectionsItemsFiltersMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetCollectionsDataCollectionsItemsFilters.fromTrusted(
      code: 'code-${seed}',
      args: [
        ?GetCollectionsDataCollectionsItemsFiltersArgsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetCollectionsDataCollectionsItemsFilters? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetCollectionsDataCollectionsItemsFilters> list({
    int count = 10,
  }) {
    return List<GetCollectionsDataCollectionsItemsFilters>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetCollectionsDataCollectionsItemsFiltersWireFixtures {
  GetCollectionsDataCollectionsItemsFiltersWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetCollectionsDataCollectionsItemsFiltersMockData.single(seed: seed)
        .toWire();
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

final class GetCollectionsDataCollectionsItemsFiltersArgs
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetCollectionsDataCollectionsItemsFiltersArgs.fromTrusted({
    required this.name,
    required this.value,
  });

  final String name;

  final String value;

  static const GetCollectionsDataCollectionsItemsFiltersArgsLenses lenses =
      GetCollectionsDataCollectionsItemsFiltersArgsLenses();

  static const ZorphyValueDescriptor<
    GetCollectionsDataCollectionsItemsFiltersArgs
  >
  descriptor = _GetCollectionsDataCollectionsItemsFiltersArgsDescriptor._();

  static const String namePointer = '/name';

  static const String valuePointer = '/value';

  GetCollectionsDataCollectionsItemsFiltersArgsCopyWith get copyWith =>
      _GetCollectionsDataCollectionsItemsFiltersArgsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetCollectionsDataCollectionsItemsFiltersArgs &&
        this.name == other.name &&
        this.value == other.value;
  }

  @override
  int get hashCode => Object.hashAll([name, value]);

  @override
  String toString() =>
      'GetCollectionsDataCollectionsItemsFiltersArgs(name: ${name}, value: ${value})';

  static ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsFiltersArgs>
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
      return BoundaryErr<GetCollectionsDataCollectionsItemsFiltersArgs>(
        targetType: 'GetCollectionsDataCollectionsItemsFiltersArgs',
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
      return BoundaryErr<GetCollectionsDataCollectionsItemsFiltersArgs>(
        targetType: 'GetCollectionsDataCollectionsItemsFiltersArgs',
        violations: violations,
      );
    }
    return BoundaryOk<GetCollectionsDataCollectionsItemsFiltersArgs>(
      GetCollectionsDataCollectionsItemsFiltersArgs.fromTrusted(
        name: _name!,
        value: _value!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetCollectionsDataCollectionsItemsFiltersArgs',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    map['value'] = this.value;
    return map;
  }

  static ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsFiltersArgs>
  fromJson(Map<String, dynamic> json) {
    return GetCollectionsDataCollectionsItemsFiltersArgs.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetCollectionsDataCollectionsItemsFiltersArgs].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetCollectionsDataCollectionsItemsFiltersArgs, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      namePointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsFiltersArgs, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      valuePointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsFiltersArgs, Object?>(
          path: valuePointer,
          get: (root) => root.value,
          set: (root, value) => root.copyWith(value: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class GetCollectionsDataCollectionsItemsFiltersArgsCopyWith {
  GetCollectionsDataCollectionsItemsFiltersArgs call({
    String? name,
    String? value,
  });
}

final class _GetCollectionsDataCollectionsItemsFiltersArgsCopyWith
    implements GetCollectionsDataCollectionsItemsFiltersArgsCopyWith {
  const _GetCollectionsDataCollectionsItemsFiltersArgsCopyWith(this._value);

  final GetCollectionsDataCollectionsItemsFiltersArgs _value;

  @override
  GetCollectionsDataCollectionsItemsFiltersArgs call({
    Object? name,
    Object? value,
  }) {
    _value;
    return GetCollectionsDataCollectionsItemsFiltersArgs.fromTrusted(
      name: name == null ? _value.name : name as String,
      value: value == null ? _value.value : value as String,
    );
  }
}

class GetCollectionsDataCollectionsItemsFiltersArgsMockData {
  GetCollectionsDataCollectionsItemsFiltersArgsMockData._();

  static GetCollectionsDataCollectionsItemsFiltersArgs single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetCollectionsDataCollectionsItemsFiltersArgs.fromTrusted(
      name: 'name-${seed}',
      value: 'value-${seed}',
    );
  }

  static GetCollectionsDataCollectionsItemsFiltersArgs? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetCollectionsDataCollectionsItemsFiltersArgs> list({
    int count = 10,
  }) {
    return List<GetCollectionsDataCollectionsItemsFiltersArgs>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetCollectionsDataCollectionsItemsFiltersArgsWireFixtures {
  GetCollectionsDataCollectionsItemsFiltersArgsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetCollectionsDataCollectionsItemsFiltersArgsMockData.single(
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

final class GetCollectionsDataCollectionsItemsTranslations
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetCollectionsDataCollectionsItemsTranslations.fromTrusted({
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

  static const GetCollectionsDataCollectionsItemsTranslationsLenses lenses =
      GetCollectionsDataCollectionsItemsTranslationsLenses();

  static const ZorphyValueDescriptor<
    GetCollectionsDataCollectionsItemsTranslations
  >
  descriptor = _GetCollectionsDataCollectionsItemsTranslationsDescriptor._();

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String slugPointer = '/slug';

  static const String descriptionPointer = '/description';

  GetCollectionsDataCollectionsItemsTranslationsCopyWith get copyWith =>
      _GetCollectionsDataCollectionsItemsTranslationsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetCollectionsDataCollectionsItemsTranslations &&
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
      'GetCollectionsDataCollectionsItemsTranslations(createdAt: ${createdAt}, updatedAt: ${updatedAt}, id: ${id}, languageCode: ${languageCode}, name: ${name}, slug: ${slug}, description: ${description})';

  static ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsTranslations>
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
      return BoundaryErr<GetCollectionsDataCollectionsItemsTranslations>(
        targetType: 'GetCollectionsDataCollectionsItemsTranslations',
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
      return BoundaryErr<GetCollectionsDataCollectionsItemsTranslations>(
        targetType: 'GetCollectionsDataCollectionsItemsTranslations',
        violations: violations,
      );
    }
    return BoundaryOk<GetCollectionsDataCollectionsItemsTranslations>(
      GetCollectionsDataCollectionsItemsTranslations.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetCollectionsDataCollectionsItemsTranslations',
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

  static ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsTranslations>
  fromJson(Map<String, dynamic> json) {
    return GetCollectionsDataCollectionsItemsTranslations.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetCollectionsDataCollectionsItemsTranslations].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetCollectionsDataCollectionsItemsTranslations, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      createdAtPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsTranslations, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsTranslations, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      idPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsTranslations, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      languageCodePointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsTranslations, Object?>(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      namePointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsTranslations, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      slugPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsTranslations, Object?>(
          path: slugPointer,
          get: (root) => root.slug,
          set: (root, value) => root.copyWith(slug: value as String),
        ),
      descriptionPointer =>
        ZorphyLens<GetCollectionsDataCollectionsItemsTranslations, Object?>(
          path: descriptionPointer,
          get: (root) => root.description,
          set: (root, value) => root.copyWith(description: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class GetCollectionsDataCollectionsItemsTranslationsCopyWith {
  GetCollectionsDataCollectionsItemsTranslations call({
    DateTime? createdAt,
    DateTime? updatedAt,
    String? id,
    LanguageCode? languageCode,
    String? name,
    String? slug,
    String? description,
  });
}

final class _GetCollectionsDataCollectionsItemsTranslationsCopyWith
    implements GetCollectionsDataCollectionsItemsTranslationsCopyWith {
  const _GetCollectionsDataCollectionsItemsTranslationsCopyWith(this._value);

  final GetCollectionsDataCollectionsItemsTranslations _value;

  @override
  GetCollectionsDataCollectionsItemsTranslations call({
    Object? createdAt,
    Object? updatedAt,
    Object? id,
    Object? languageCode,
    Object? name,
    Object? slug,
    Object? description,
  }) {
    _value;
    return GetCollectionsDataCollectionsItemsTranslations.fromTrusted(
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

class GetCollectionsDataCollectionsItemsTranslationsMockData {
  GetCollectionsDataCollectionsItemsTranslationsMockData._();

  static GetCollectionsDataCollectionsItemsTranslations single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetCollectionsDataCollectionsItemsTranslations.fromTrusted(
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      slug: 'slug-${seed}',
      description: 'description-${seed}',
    );
  }

  static GetCollectionsDataCollectionsItemsTranslations? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetCollectionsDataCollectionsItemsTranslations> list({
    int count = 10,
  }) {
    return List<GetCollectionsDataCollectionsItemsTranslations>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetCollectionsDataCollectionsItemsTranslationsWireFixtures {
  GetCollectionsDataCollectionsItemsTranslationsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetCollectionsDataCollectionsItemsTranslationsMockData.single(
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

/// Typed lenses over [GetCollectionsVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetCollectionsVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetCollectionsVariablesLenses {
  const GetCollectionsVariablesLenses();

  ZorphyLens<GetCollectionsVariables, CollectionListOptions?> get options =>
      const ZorphyLens<GetCollectionsVariables, CollectionListOptions?>(
        path: GetCollectionsVariables.optionsPointer,
        get: _getOptions,
        set: _setOptions,
      );

  static CollectionListOptions? _getOptions(GetCollectionsVariables root) =>
      root.options;

  static GetCollectionsVariables _setOptions(
    GetCollectionsVariables root,
    CollectionListOptions? value,
  ) => root.copyWith(options: value);
}

/// Typed lenses over [GetCollectionsData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetCollectionsData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetCollectionsDataLenses {
  const GetCollectionsDataLenses();

  ZorphyLens<GetCollectionsData, GetCollectionsDataCollections>
  get collections =>
      const ZorphyLens<GetCollectionsData, GetCollectionsDataCollections>(
        path: GetCollectionsData.collectionsPointer,
        get: _getCollections,
        set: _setCollections,
      );

  static GetCollectionsDataCollections _getCollections(
    GetCollectionsData root,
  ) => root.collections;

  static GetCollectionsData _setCollections(
    GetCollectionsData root,
    GetCollectionsDataCollections value,
  ) => root.copyWith(collections: value);
}

/// Typed lenses over [GetCollectionsDataCollections] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetCollectionsDataCollections.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetCollectionsDataCollectionsLenses {
  const GetCollectionsDataCollectionsLenses();

  ZorphyLens<
    GetCollectionsDataCollections,
    List<GetCollectionsDataCollectionsItems>
  >
  get items =>
      const ZorphyLens<
        GetCollectionsDataCollections,
        List<GetCollectionsDataCollectionsItems>
      >(
        path: GetCollectionsDataCollections.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static List<GetCollectionsDataCollectionsItems> _getItems(
    GetCollectionsDataCollections root,
  ) => root.items;

  static GetCollectionsDataCollections _setItems(
    GetCollectionsDataCollections root,
    List<GetCollectionsDataCollectionsItems> value,
  ) => root.copyWith(items: value);

  ZorphyLens<GetCollectionsDataCollections, int> get totalItems =>
      const ZorphyLens<GetCollectionsDataCollections, int>(
        path: GetCollectionsDataCollections.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static int _getTotalItems(GetCollectionsDataCollections root) =>
      root.totalItems;

  static GetCollectionsDataCollections _setTotalItems(
    GetCollectionsDataCollections root,
    int value,
  ) => root.copyWith(totalItems: value);
}

/// Typed lenses over [GetCollectionsDataCollectionsItems] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetCollectionsDataCollectionsItems.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetCollectionsDataCollectionsItemsLenses {
  const GetCollectionsDataCollectionsItemsLenses();

  ZorphyLens<GetCollectionsDataCollectionsItems, String> get id =>
      const ZorphyLens<GetCollectionsDataCollectionsItems, String>(
        path: GetCollectionsDataCollectionsItems.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetCollectionsDataCollectionsItems root) => root.id;

  static GetCollectionsDataCollectionsItems _setId(
    GetCollectionsDataCollectionsItems root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetCollectionsDataCollectionsItems, DateTime> get createdAt =>
      const ZorphyLens<GetCollectionsDataCollectionsItems, DateTime>(
        path: GetCollectionsDataCollectionsItems.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(GetCollectionsDataCollectionsItems root) =>
      root.createdAt;

  static GetCollectionsDataCollectionsItems _setCreatedAt(
    GetCollectionsDataCollectionsItems root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetCollectionsDataCollectionsItems, DateTime> get updatedAt =>
      const ZorphyLens<GetCollectionsDataCollectionsItems, DateTime>(
        path: GetCollectionsDataCollectionsItems.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(GetCollectionsDataCollectionsItems root) =>
      root.updatedAt;

  static GetCollectionsDataCollectionsItems _setUpdatedAt(
    GetCollectionsDataCollectionsItems root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetCollectionsDataCollectionsItems, LanguageCode?>
  get languageCode =>
      const ZorphyLens<GetCollectionsDataCollectionsItems, LanguageCode?>(
        path: GetCollectionsDataCollectionsItems.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode? _getLanguageCode(
    GetCollectionsDataCollectionsItems root,
  ) => root.languageCode;

  static GetCollectionsDataCollectionsItems _setLanguageCode(
    GetCollectionsDataCollectionsItems root,
    LanguageCode? value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<GetCollectionsDataCollectionsItems, String> get name =>
      const ZorphyLens<GetCollectionsDataCollectionsItems, String>(
        path: GetCollectionsDataCollectionsItems.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetCollectionsDataCollectionsItems root) => root.name;

  static GetCollectionsDataCollectionsItems _setName(
    GetCollectionsDataCollectionsItems root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetCollectionsDataCollectionsItems, String> get slug =>
      const ZorphyLens<GetCollectionsDataCollectionsItems, String>(
        path: GetCollectionsDataCollectionsItems.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static String _getSlug(GetCollectionsDataCollectionsItems root) => root.slug;

  static GetCollectionsDataCollectionsItems _setSlug(
    GetCollectionsDataCollectionsItems root,
    String value,
  ) => root.copyWith(slug: value);

  ZorphyLens<
    GetCollectionsDataCollectionsItems,
    List<GetCollectionsDataCollectionsItemsBreadcrumbs>
  >
  get breadcrumbs =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItems,
        List<GetCollectionsDataCollectionsItemsBreadcrumbs>
      >(
        path: GetCollectionsDataCollectionsItems.breadcrumbsPointer,
        get: _getBreadcrumbs,
        set: _setBreadcrumbs,
      );

  static List<GetCollectionsDataCollectionsItemsBreadcrumbs> _getBreadcrumbs(
    GetCollectionsDataCollectionsItems root,
  ) => root.breadcrumbs;

  static GetCollectionsDataCollectionsItems _setBreadcrumbs(
    GetCollectionsDataCollectionsItems root,
    List<GetCollectionsDataCollectionsItemsBreadcrumbs> value,
  ) => root.copyWith(breadcrumbs: value);

  ZorphyLens<GetCollectionsDataCollectionsItems, int> get position =>
      const ZorphyLens<GetCollectionsDataCollectionsItems, int>(
        path: GetCollectionsDataCollectionsItems.positionPointer,
        get: _getPosition,
        set: _setPosition,
      );

  static int _getPosition(GetCollectionsDataCollectionsItems root) =>
      root.position;

  static GetCollectionsDataCollectionsItems _setPosition(
    GetCollectionsDataCollectionsItems root,
    int value,
  ) => root.copyWith(position: value);

  ZorphyLens<GetCollectionsDataCollectionsItems, String> get description =>
      const ZorphyLens<GetCollectionsDataCollectionsItems, String>(
        path: GetCollectionsDataCollectionsItems.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(GetCollectionsDataCollectionsItems root) =>
      root.description;

  static GetCollectionsDataCollectionsItems _setDescription(
    GetCollectionsDataCollectionsItems root,
    String value,
  ) => root.copyWith(description: value);

  ZorphyLens<
    GetCollectionsDataCollectionsItems,
    GetCollectionsDataCollectionsItemsFeaturedAsset?
  >
  get featuredAsset =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItems,
        GetCollectionsDataCollectionsItemsFeaturedAsset?
      >(
        path: GetCollectionsDataCollectionsItems.featuredAssetPointer,
        get: _getFeaturedAsset,
        set: _setFeaturedAsset,
      );

  static GetCollectionsDataCollectionsItemsFeaturedAsset? _getFeaturedAsset(
    GetCollectionsDataCollectionsItems root,
  ) => root.featuredAsset;

  static GetCollectionsDataCollectionsItems _setFeaturedAsset(
    GetCollectionsDataCollectionsItems root,
    GetCollectionsDataCollectionsItemsFeaturedAsset? value,
  ) => root.copyWith(featuredAsset: value);

  ZorphyLens<
    GetCollectionsDataCollectionsItems,
    List<GetCollectionsDataCollectionsItemsAssets>
  >
  get assets =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItems,
        List<GetCollectionsDataCollectionsItemsAssets>
      >(
        path: GetCollectionsDataCollectionsItems.assetsPointer,
        get: _getAssets,
        set: _setAssets,
      );

  static List<GetCollectionsDataCollectionsItemsAssets> _getAssets(
    GetCollectionsDataCollectionsItems root,
  ) => root.assets;

  static GetCollectionsDataCollectionsItems _setAssets(
    GetCollectionsDataCollectionsItems root,
    List<GetCollectionsDataCollectionsItemsAssets> value,
  ) => root.copyWith(assets: value);

  ZorphyLens<GetCollectionsDataCollectionsItems, String> get parentId =>
      const ZorphyLens<GetCollectionsDataCollectionsItems, String>(
        path: GetCollectionsDataCollectionsItems.parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static String _getParentId(GetCollectionsDataCollectionsItems root) =>
      root.parentId;

  static GetCollectionsDataCollectionsItems _setParentId(
    GetCollectionsDataCollectionsItems root,
    String value,
  ) => root.copyWith(parentId: value);

  ZorphyLens<
    GetCollectionsDataCollectionsItems,
    List<GetCollectionsDataCollectionsItemsFilters>
  >
  get filters =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItems,
        List<GetCollectionsDataCollectionsItemsFilters>
      >(
        path: GetCollectionsDataCollectionsItems.filtersPointer,
        get: _getFilters,
        set: _setFilters,
      );

  static List<GetCollectionsDataCollectionsItemsFilters> _getFilters(
    GetCollectionsDataCollectionsItems root,
  ) => root.filters;

  static GetCollectionsDataCollectionsItems _setFilters(
    GetCollectionsDataCollectionsItems root,
    List<GetCollectionsDataCollectionsItemsFilters> value,
  ) => root.copyWith(filters: value);

  ZorphyLens<
    GetCollectionsDataCollectionsItems,
    List<GetCollectionsDataCollectionsItemsTranslations>
  >
  get translations =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItems,
        List<GetCollectionsDataCollectionsItemsTranslations>
      >(
        path: GetCollectionsDataCollectionsItems.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<GetCollectionsDataCollectionsItemsTranslations> _getTranslations(
    GetCollectionsDataCollectionsItems root,
  ) => root.translations;

  static GetCollectionsDataCollectionsItems _setTranslations(
    GetCollectionsDataCollectionsItems root,
    List<GetCollectionsDataCollectionsItemsTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed lenses over [GetCollectionsDataCollectionsItemsBreadcrumbs] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetCollectionsDataCollectionsItemsBreadcrumbs.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetCollectionsDataCollectionsItemsBreadcrumbsLenses {
  const GetCollectionsDataCollectionsItemsBreadcrumbsLenses();

  ZorphyLens<GetCollectionsDataCollectionsItemsBreadcrumbs, String> get id =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsBreadcrumbs, String>(
        path: GetCollectionsDataCollectionsItemsBreadcrumbs.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetCollectionsDataCollectionsItemsBreadcrumbs root) =>
      root.id;

  static GetCollectionsDataCollectionsItemsBreadcrumbs _setId(
    GetCollectionsDataCollectionsItemsBreadcrumbs root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsBreadcrumbs, String> get name =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsBreadcrumbs, String>(
        path: GetCollectionsDataCollectionsItemsBreadcrumbs.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetCollectionsDataCollectionsItemsBreadcrumbs root) =>
      root.name;

  static GetCollectionsDataCollectionsItemsBreadcrumbs _setName(
    GetCollectionsDataCollectionsItemsBreadcrumbs root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsBreadcrumbs, String> get slug =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsBreadcrumbs, String>(
        path: GetCollectionsDataCollectionsItemsBreadcrumbs.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static String _getSlug(GetCollectionsDataCollectionsItemsBreadcrumbs root) =>
      root.slug;

  static GetCollectionsDataCollectionsItemsBreadcrumbs _setSlug(
    GetCollectionsDataCollectionsItemsBreadcrumbs root,
    String value,
  ) => root.copyWith(slug: value);
}

/// Typed lenses over [GetCollectionsDataCollectionsItemsFeaturedAsset] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetCollectionsDataCollectionsItemsFeaturedAsset.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetCollectionsDataCollectionsItemsFeaturedAssetLenses {
  const GetCollectionsDataCollectionsItemsFeaturedAssetLenses();

  ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, DateTime>
  get createdAt =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        DateTime
      >(
        path: GetCollectionsDataCollectionsItemsFeaturedAsset.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
  ) => root.createdAt;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setCreatedAt(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, DateTime>
  get updatedAt =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        DateTime
      >(
        path: GetCollectionsDataCollectionsItemsFeaturedAsset.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
  ) => root.updatedAt;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setUpdatedAt(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, String> get id =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, String>(
        path: GetCollectionsDataCollectionsItemsFeaturedAsset.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetCollectionsDataCollectionsItemsFeaturedAsset root) =>
      root.id;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setId(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, String>
  get name =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, String>(
        path: GetCollectionsDataCollectionsItemsFeaturedAsset.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
  ) => root.name;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setName(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, AssetType>
  get type =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        AssetType
      >(
        path: GetCollectionsDataCollectionsItemsFeaturedAsset.typePointer,
        get: _getType,
        set: _setType,
      );

  static AssetType _getType(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
  ) => root.type;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setType(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    AssetType value,
  ) => root.copyWith(type: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, int>
  get fileSize =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, int>(
        path: GetCollectionsDataCollectionsItemsFeaturedAsset.fileSizePointer,
        get: _getFileSize,
        set: _setFileSize,
      );

  static int _getFileSize(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
  ) => root.fileSize;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setFileSize(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    int value,
  ) => root.copyWith(fileSize: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, String>
  get mimeType =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, String>(
        path: GetCollectionsDataCollectionsItemsFeaturedAsset.mimeTypePointer,
        get: _getMimeType,
        set: _setMimeType,
      );

  static String _getMimeType(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
  ) => root.mimeType;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setMimeType(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    String value,
  ) => root.copyWith(mimeType: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, int> get width =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, int>(
        path: GetCollectionsDataCollectionsItemsFeaturedAsset.widthPointer,
        get: _getWidth,
        set: _setWidth,
      );

  static int _getWidth(GetCollectionsDataCollectionsItemsFeaturedAsset root) =>
      root.width;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setWidth(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    int value,
  ) => root.copyWith(width: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, int> get height =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, int>(
        path: GetCollectionsDataCollectionsItemsFeaturedAsset.heightPointer,
        get: _getHeight,
        set: _setHeight,
      );

  static int _getHeight(GetCollectionsDataCollectionsItemsFeaturedAsset root) =>
      root.height;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setHeight(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    int value,
  ) => root.copyWith(height: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, String>
  get source =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, String>(
        path: GetCollectionsDataCollectionsItemsFeaturedAsset.sourcePointer,
        get: _getSource,
        set: _setSource,
      );

  static String _getSource(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
  ) => root.source;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setSource(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    String value,
  ) => root.copyWith(source: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, String>
  get preview =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAsset, String>(
        path: GetCollectionsDataCollectionsItemsFeaturedAsset.previewPointer,
        get: _getPreview,
        set: _setPreview,
      );

  static String _getPreview(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
  ) => root.preview;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setPreview(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    String value,
  ) => root.copyWith(preview: value);

  ZorphyLens<
    GetCollectionsDataCollectionsItemsFeaturedAsset,
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint?
  >
  get focalPoint =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint?
      >(
        path: GetCollectionsDataCollectionsItemsFeaturedAsset.focalPointPointer,
        get: _getFocalPoint,
        set: _setFocalPoint,
      );

  static GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint?
  _getFocalPoint(GetCollectionsDataCollectionsItemsFeaturedAsset root) =>
      root.focalPoint;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setFocalPoint(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint? value,
  ) => root.copyWith(focalPoint: value);

  ZorphyLens<
    GetCollectionsDataCollectionsItemsFeaturedAsset,
    List<GetCollectionsDataCollectionsItemsFeaturedAssetTags>
  >
  get tags =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        List<GetCollectionsDataCollectionsItemsFeaturedAssetTags>
      >(
        path: GetCollectionsDataCollectionsItemsFeaturedAsset.tagsPointer,
        get: _getTags,
        set: _setTags,
      );

  static List<GetCollectionsDataCollectionsItemsFeaturedAssetTags> _getTags(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
  ) => root.tags;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setTags(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    List<GetCollectionsDataCollectionsItemsFeaturedAssetTags> value,
  ) => root.copyWith(tags: value);
}

/// Typed lenses over [GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointLenses {
  const GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointLenses();

  ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint, double>
  get x =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint,
        double
      >(
        path:
            GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint.xPointer,
        get: _getX,
        set: _setX,
      );

  static double _getX(
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint root,
  ) => root.x;

  static GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint _setX(
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint root,
    double value,
  ) => root.copyWith(x: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint, double>
  get y =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint,
        double
      >(
        path:
            GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint.yPointer,
        get: _getY,
        set: _setY,
      );

  static double _getY(
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint root,
  ) => root.y;

  static GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint _setY(
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint root,
    double value,
  ) => root.copyWith(y: value);
}

/// Typed lenses over [GetCollectionsDataCollectionsItemsFeaturedAssetTags] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetCollectionsDataCollectionsItemsFeaturedAssetTags.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetCollectionsDataCollectionsItemsFeaturedAssetTagsLenses {
  const GetCollectionsDataCollectionsItemsFeaturedAssetTagsLenses();

  ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAssetTags, String>
  get id =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItemsFeaturedAssetTags,
        String
      >(
        path: GetCollectionsDataCollectionsItemsFeaturedAssetTags.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    GetCollectionsDataCollectionsItemsFeaturedAssetTags root,
  ) => root.id;

  static GetCollectionsDataCollectionsItemsFeaturedAssetTags _setId(
    GetCollectionsDataCollectionsItemsFeaturedAssetTags root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAssetTags, String>
  get value =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItemsFeaturedAssetTags,
        String
      >(
        path: GetCollectionsDataCollectionsItemsFeaturedAssetTags.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static String _getValue(
    GetCollectionsDataCollectionsItemsFeaturedAssetTags root,
  ) => root.value;

  static GetCollectionsDataCollectionsItemsFeaturedAssetTags _setValue(
    GetCollectionsDataCollectionsItemsFeaturedAssetTags root,
    String value,
  ) => root.copyWith(value: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAssetTags, DateTime>
  get createdAt =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItemsFeaturedAssetTags,
        DateTime
      >(
        path: GetCollectionsDataCollectionsItemsFeaturedAssetTags
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetCollectionsDataCollectionsItemsFeaturedAssetTags root,
  ) => root.createdAt;

  static GetCollectionsDataCollectionsItemsFeaturedAssetTags _setCreatedAt(
    GetCollectionsDataCollectionsItemsFeaturedAssetTags root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsFeaturedAssetTags, DateTime>
  get updatedAt =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItemsFeaturedAssetTags,
        DateTime
      >(
        path: GetCollectionsDataCollectionsItemsFeaturedAssetTags
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetCollectionsDataCollectionsItemsFeaturedAssetTags root,
  ) => root.updatedAt;

  static GetCollectionsDataCollectionsItemsFeaturedAssetTags _setUpdatedAt(
    GetCollectionsDataCollectionsItemsFeaturedAssetTags root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed lenses over [GetCollectionsDataCollectionsItemsAssets] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetCollectionsDataCollectionsItemsAssets.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetCollectionsDataCollectionsItemsAssetsLenses {
  const GetCollectionsDataCollectionsItemsAssetsLenses();

  ZorphyLens<GetCollectionsDataCollectionsItemsAssets, DateTime>
  get createdAt =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsAssets, DateTime>(
        path: GetCollectionsDataCollectionsItemsAssets.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetCollectionsDataCollectionsItemsAssets root,
  ) => root.createdAt;

  static GetCollectionsDataCollectionsItemsAssets _setCreatedAt(
    GetCollectionsDataCollectionsItemsAssets root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsAssets, DateTime>
  get updatedAt =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsAssets, DateTime>(
        path: GetCollectionsDataCollectionsItemsAssets.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetCollectionsDataCollectionsItemsAssets root,
  ) => root.updatedAt;

  static GetCollectionsDataCollectionsItemsAssets _setUpdatedAt(
    GetCollectionsDataCollectionsItemsAssets root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsAssets, String> get id =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsAssets, String>(
        path: GetCollectionsDataCollectionsItemsAssets.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetCollectionsDataCollectionsItemsAssets root) =>
      root.id;

  static GetCollectionsDataCollectionsItemsAssets _setId(
    GetCollectionsDataCollectionsItemsAssets root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsAssets, String> get name =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsAssets, String>(
        path: GetCollectionsDataCollectionsItemsAssets.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetCollectionsDataCollectionsItemsAssets root) =>
      root.name;

  static GetCollectionsDataCollectionsItemsAssets _setName(
    GetCollectionsDataCollectionsItemsAssets root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsAssets, AssetType> get type =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsAssets, AssetType>(
        path: GetCollectionsDataCollectionsItemsAssets.typePointer,
        get: _getType,
        set: _setType,
      );

  static AssetType _getType(GetCollectionsDataCollectionsItemsAssets root) =>
      root.type;

  static GetCollectionsDataCollectionsItemsAssets _setType(
    GetCollectionsDataCollectionsItemsAssets root,
    AssetType value,
  ) => root.copyWith(type: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsAssets, int> get fileSize =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsAssets, int>(
        path: GetCollectionsDataCollectionsItemsAssets.fileSizePointer,
        get: _getFileSize,
        set: _setFileSize,
      );

  static int _getFileSize(GetCollectionsDataCollectionsItemsAssets root) =>
      root.fileSize;

  static GetCollectionsDataCollectionsItemsAssets _setFileSize(
    GetCollectionsDataCollectionsItemsAssets root,
    int value,
  ) => root.copyWith(fileSize: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsAssets, String> get mimeType =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsAssets, String>(
        path: GetCollectionsDataCollectionsItemsAssets.mimeTypePointer,
        get: _getMimeType,
        set: _setMimeType,
      );

  static String _getMimeType(GetCollectionsDataCollectionsItemsAssets root) =>
      root.mimeType;

  static GetCollectionsDataCollectionsItemsAssets _setMimeType(
    GetCollectionsDataCollectionsItemsAssets root,
    String value,
  ) => root.copyWith(mimeType: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsAssets, int> get width =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsAssets, int>(
        path: GetCollectionsDataCollectionsItemsAssets.widthPointer,
        get: _getWidth,
        set: _setWidth,
      );

  static int _getWidth(GetCollectionsDataCollectionsItemsAssets root) =>
      root.width;

  static GetCollectionsDataCollectionsItemsAssets _setWidth(
    GetCollectionsDataCollectionsItemsAssets root,
    int value,
  ) => root.copyWith(width: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsAssets, int> get height =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsAssets, int>(
        path: GetCollectionsDataCollectionsItemsAssets.heightPointer,
        get: _getHeight,
        set: _setHeight,
      );

  static int _getHeight(GetCollectionsDataCollectionsItemsAssets root) =>
      root.height;

  static GetCollectionsDataCollectionsItemsAssets _setHeight(
    GetCollectionsDataCollectionsItemsAssets root,
    int value,
  ) => root.copyWith(height: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsAssets, String> get source =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsAssets, String>(
        path: GetCollectionsDataCollectionsItemsAssets.sourcePointer,
        get: _getSource,
        set: _setSource,
      );

  static String _getSource(GetCollectionsDataCollectionsItemsAssets root) =>
      root.source;

  static GetCollectionsDataCollectionsItemsAssets _setSource(
    GetCollectionsDataCollectionsItemsAssets root,
    String value,
  ) => root.copyWith(source: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsAssets, String> get preview =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsAssets, String>(
        path: GetCollectionsDataCollectionsItemsAssets.previewPointer,
        get: _getPreview,
        set: _setPreview,
      );

  static String _getPreview(GetCollectionsDataCollectionsItemsAssets root) =>
      root.preview;

  static GetCollectionsDataCollectionsItemsAssets _setPreview(
    GetCollectionsDataCollectionsItemsAssets root,
    String value,
  ) => root.copyWith(preview: value);

  ZorphyLens<
    GetCollectionsDataCollectionsItemsAssets,
    GetCollectionsDataCollectionsItemsAssetsFocalPoint?
  >
  get focalPoint =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItemsAssets,
        GetCollectionsDataCollectionsItemsAssetsFocalPoint?
      >(
        path: GetCollectionsDataCollectionsItemsAssets.focalPointPointer,
        get: _getFocalPoint,
        set: _setFocalPoint,
      );

  static GetCollectionsDataCollectionsItemsAssetsFocalPoint? _getFocalPoint(
    GetCollectionsDataCollectionsItemsAssets root,
  ) => root.focalPoint;

  static GetCollectionsDataCollectionsItemsAssets _setFocalPoint(
    GetCollectionsDataCollectionsItemsAssets root,
    GetCollectionsDataCollectionsItemsAssetsFocalPoint? value,
  ) => root.copyWith(focalPoint: value);

  ZorphyLens<
    GetCollectionsDataCollectionsItemsAssets,
    List<GetCollectionsDataCollectionsItemsAssetsTags>
  >
  get tags =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItemsAssets,
        List<GetCollectionsDataCollectionsItemsAssetsTags>
      >(
        path: GetCollectionsDataCollectionsItemsAssets.tagsPointer,
        get: _getTags,
        set: _setTags,
      );

  static List<GetCollectionsDataCollectionsItemsAssetsTags> _getTags(
    GetCollectionsDataCollectionsItemsAssets root,
  ) => root.tags;

  static GetCollectionsDataCollectionsItemsAssets _setTags(
    GetCollectionsDataCollectionsItemsAssets root,
    List<GetCollectionsDataCollectionsItemsAssetsTags> value,
  ) => root.copyWith(tags: value);
}

/// Typed lenses over [GetCollectionsDataCollectionsItemsAssetsFocalPoint] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetCollectionsDataCollectionsItemsAssetsFocalPoint.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetCollectionsDataCollectionsItemsAssetsFocalPointLenses {
  const GetCollectionsDataCollectionsItemsAssetsFocalPointLenses();

  ZorphyLens<GetCollectionsDataCollectionsItemsAssetsFocalPoint, double>
  get x =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItemsAssetsFocalPoint,
        double
      >(
        path: GetCollectionsDataCollectionsItemsAssetsFocalPoint.xPointer,
        get: _getX,
        set: _setX,
      );

  static double _getX(
    GetCollectionsDataCollectionsItemsAssetsFocalPoint root,
  ) => root.x;

  static GetCollectionsDataCollectionsItemsAssetsFocalPoint _setX(
    GetCollectionsDataCollectionsItemsAssetsFocalPoint root,
    double value,
  ) => root.copyWith(x: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsAssetsFocalPoint, double>
  get y =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItemsAssetsFocalPoint,
        double
      >(
        path: GetCollectionsDataCollectionsItemsAssetsFocalPoint.yPointer,
        get: _getY,
        set: _setY,
      );

  static double _getY(
    GetCollectionsDataCollectionsItemsAssetsFocalPoint root,
  ) => root.y;

  static GetCollectionsDataCollectionsItemsAssetsFocalPoint _setY(
    GetCollectionsDataCollectionsItemsAssetsFocalPoint root,
    double value,
  ) => root.copyWith(y: value);
}

/// Typed lenses over [GetCollectionsDataCollectionsItemsAssetsTags] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetCollectionsDataCollectionsItemsAssetsTags.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetCollectionsDataCollectionsItemsAssetsTagsLenses {
  const GetCollectionsDataCollectionsItemsAssetsTagsLenses();

  ZorphyLens<GetCollectionsDataCollectionsItemsAssetsTags, String> get id =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsAssetsTags, String>(
        path: GetCollectionsDataCollectionsItemsAssetsTags.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetCollectionsDataCollectionsItemsAssetsTags root) =>
      root.id;

  static GetCollectionsDataCollectionsItemsAssetsTags _setId(
    GetCollectionsDataCollectionsItemsAssetsTags root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsAssetsTags, String> get value =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsAssetsTags, String>(
        path: GetCollectionsDataCollectionsItemsAssetsTags.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static String _getValue(GetCollectionsDataCollectionsItemsAssetsTags root) =>
      root.value;

  static GetCollectionsDataCollectionsItemsAssetsTags _setValue(
    GetCollectionsDataCollectionsItemsAssetsTags root,
    String value,
  ) => root.copyWith(value: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsAssetsTags, DateTime>
  get createdAt =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsAssetsTags, DateTime>(
        path: GetCollectionsDataCollectionsItemsAssetsTags.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetCollectionsDataCollectionsItemsAssetsTags root,
  ) => root.createdAt;

  static GetCollectionsDataCollectionsItemsAssetsTags _setCreatedAt(
    GetCollectionsDataCollectionsItemsAssetsTags root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsAssetsTags, DateTime>
  get updatedAt =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsAssetsTags, DateTime>(
        path: GetCollectionsDataCollectionsItemsAssetsTags.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetCollectionsDataCollectionsItemsAssetsTags root,
  ) => root.updatedAt;

  static GetCollectionsDataCollectionsItemsAssetsTags _setUpdatedAt(
    GetCollectionsDataCollectionsItemsAssetsTags root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed lenses over [GetCollectionsDataCollectionsItemsFilters] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetCollectionsDataCollectionsItemsFilters.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetCollectionsDataCollectionsItemsFiltersLenses {
  const GetCollectionsDataCollectionsItemsFiltersLenses();

  ZorphyLens<GetCollectionsDataCollectionsItemsFilters, String> get code =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsFilters, String>(
        path: GetCollectionsDataCollectionsItemsFilters.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetCollectionsDataCollectionsItemsFilters root) =>
      root.code;

  static GetCollectionsDataCollectionsItemsFilters _setCode(
    GetCollectionsDataCollectionsItemsFilters root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<
    GetCollectionsDataCollectionsItemsFilters,
    List<GetCollectionsDataCollectionsItemsFiltersArgs>
  >
  get args =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItemsFilters,
        List<GetCollectionsDataCollectionsItemsFiltersArgs>
      >(
        path: GetCollectionsDataCollectionsItemsFilters.argsPointer,
        get: _getArgs,
        set: _setArgs,
      );

  static List<GetCollectionsDataCollectionsItemsFiltersArgs> _getArgs(
    GetCollectionsDataCollectionsItemsFilters root,
  ) => root.args;

  static GetCollectionsDataCollectionsItemsFilters _setArgs(
    GetCollectionsDataCollectionsItemsFilters root,
    List<GetCollectionsDataCollectionsItemsFiltersArgs> value,
  ) => root.copyWith(args: value);
}

/// Typed lenses over [GetCollectionsDataCollectionsItemsFiltersArgs] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetCollectionsDataCollectionsItemsFiltersArgs.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetCollectionsDataCollectionsItemsFiltersArgsLenses {
  const GetCollectionsDataCollectionsItemsFiltersArgsLenses();

  ZorphyLens<GetCollectionsDataCollectionsItemsFiltersArgs, String> get name =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsFiltersArgs, String>(
        path: GetCollectionsDataCollectionsItemsFiltersArgs.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetCollectionsDataCollectionsItemsFiltersArgs root) =>
      root.name;

  static GetCollectionsDataCollectionsItemsFiltersArgs _setName(
    GetCollectionsDataCollectionsItemsFiltersArgs root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsFiltersArgs, String> get value =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsFiltersArgs, String>(
        path: GetCollectionsDataCollectionsItemsFiltersArgs.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static String _getValue(GetCollectionsDataCollectionsItemsFiltersArgs root) =>
      root.value;

  static GetCollectionsDataCollectionsItemsFiltersArgs _setValue(
    GetCollectionsDataCollectionsItemsFiltersArgs root,
    String value,
  ) => root.copyWith(value: value);
}

/// Typed lenses over [GetCollectionsDataCollectionsItemsTranslations] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetCollectionsDataCollectionsItemsTranslations.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetCollectionsDataCollectionsItemsTranslationsLenses {
  const GetCollectionsDataCollectionsItemsTranslationsLenses();

  ZorphyLens<GetCollectionsDataCollectionsItemsTranslations, DateTime>
  get createdAt =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItemsTranslations,
        DateTime
      >(
        path: GetCollectionsDataCollectionsItemsTranslations.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetCollectionsDataCollectionsItemsTranslations root,
  ) => root.createdAt;

  static GetCollectionsDataCollectionsItemsTranslations _setCreatedAt(
    GetCollectionsDataCollectionsItemsTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsTranslations, DateTime>
  get updatedAt =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItemsTranslations,
        DateTime
      >(
        path: GetCollectionsDataCollectionsItemsTranslations.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetCollectionsDataCollectionsItemsTranslations root,
  ) => root.updatedAt;

  static GetCollectionsDataCollectionsItemsTranslations _setUpdatedAt(
    GetCollectionsDataCollectionsItemsTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsTranslations, String> get id =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsTranslations, String>(
        path: GetCollectionsDataCollectionsItemsTranslations.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetCollectionsDataCollectionsItemsTranslations root) =>
      root.id;

  static GetCollectionsDataCollectionsItemsTranslations _setId(
    GetCollectionsDataCollectionsItemsTranslations root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsTranslations, LanguageCode>
  get languageCode =>
      const ZorphyLens<
        GetCollectionsDataCollectionsItemsTranslations,
        LanguageCode
      >(
        path:
            GetCollectionsDataCollectionsItemsTranslations.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    GetCollectionsDataCollectionsItemsTranslations root,
  ) => root.languageCode;

  static GetCollectionsDataCollectionsItemsTranslations _setLanguageCode(
    GetCollectionsDataCollectionsItemsTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsTranslations, String> get name =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsTranslations, String>(
        path: GetCollectionsDataCollectionsItemsTranslations.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetCollectionsDataCollectionsItemsTranslations root) =>
      root.name;

  static GetCollectionsDataCollectionsItemsTranslations _setName(
    GetCollectionsDataCollectionsItemsTranslations root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsTranslations, String> get slug =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsTranslations, String>(
        path: GetCollectionsDataCollectionsItemsTranslations.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static String _getSlug(GetCollectionsDataCollectionsItemsTranslations root) =>
      root.slug;

  static GetCollectionsDataCollectionsItemsTranslations _setSlug(
    GetCollectionsDataCollectionsItemsTranslations root,
    String value,
  ) => root.copyWith(slug: value);

  ZorphyLens<GetCollectionsDataCollectionsItemsTranslations, String>
  get description =>
      const ZorphyLens<GetCollectionsDataCollectionsItemsTranslations, String>(
        path: GetCollectionsDataCollectionsItemsTranslations.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(
    GetCollectionsDataCollectionsItemsTranslations root,
  ) => root.description;

  static GetCollectionsDataCollectionsItemsTranslations _setDescription(
    GetCollectionsDataCollectionsItemsTranslations root,
    String value,
  ) => root.copyWith(description: value);
}

/// Typed field descriptors over [GetCollectionsVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetCollectionsVariablesFields.all`.
abstract final class GetCollectionsVariablesFields {
  static const ZorphyField<GetCollectionsVariables, CollectionListOptions?>
  options = ZorphyField<GetCollectionsVariables, CollectionListOptions?>(
    name: 'options',
    jsonKey: 'options',
    pointer: GetCollectionsVariables.optionsPointer,
    get: _getOptions,
    set: _setOptions,
  );

  static final List<ZorphyField<GetCollectionsVariables, Object?>> all =
      List.unmodifiable([options.asObject]);

  static CollectionListOptions? _getOptions(GetCollectionsVariables root) =>
      root.options;

  static GetCollectionsVariables _setOptions(
    GetCollectionsVariables root,
    CollectionListOptions? value,
  ) => root.copyWith(options: value);
}

/// Typed field descriptors over [GetCollectionsData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetCollectionsDataFields.all`.
abstract final class GetCollectionsDataFields {
  static const ZorphyField<GetCollectionsData, GetCollectionsDataCollections>
  collections = ZorphyField<GetCollectionsData, GetCollectionsDataCollections>(
    name: 'collections',
    jsonKey: 'collections',
    pointer: GetCollectionsData.collectionsPointer,
    get: _getCollections,
    set: _setCollections,
  );

  static final List<ZorphyField<GetCollectionsData, Object?>> all =
      List.unmodifiable([collections.asObject]);

  static GetCollectionsDataCollections _getCollections(
    GetCollectionsData root,
  ) => root.collections;

  static GetCollectionsData _setCollections(
    GetCollectionsData root,
    GetCollectionsDataCollections value,
  ) => root.copyWith(collections: value);
}

/// Typed field descriptors over [GetCollectionsDataCollections] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetCollectionsDataCollectionsFields.all`.
abstract final class GetCollectionsDataCollectionsFields {
  static const ZorphyField<
    GetCollectionsDataCollections,
    List<GetCollectionsDataCollectionsItems>
  >
  items =
      ZorphyField<
        GetCollectionsDataCollections,
        List<GetCollectionsDataCollectionsItems>
      >(
        name: 'items',
        jsonKey: 'items',
        pointer: GetCollectionsDataCollections.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static const ZorphyField<GetCollectionsDataCollections, int> totalItems =
      ZorphyField<GetCollectionsDataCollections, int>(
        name: 'totalItems',
        jsonKey: 'totalItems',
        pointer: GetCollectionsDataCollections.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static final List<ZorphyField<GetCollectionsDataCollections, Object?>> all =
      List.unmodifiable([items.asObject, totalItems.asObject]);

  static List<GetCollectionsDataCollectionsItems> _getItems(
    GetCollectionsDataCollections root,
  ) => root.items;

  static GetCollectionsDataCollections _setItems(
    GetCollectionsDataCollections root,
    List<GetCollectionsDataCollectionsItems> value,
  ) => root.copyWith(items: value);

  static int _getTotalItems(GetCollectionsDataCollections root) =>
      root.totalItems;

  static GetCollectionsDataCollections _setTotalItems(
    GetCollectionsDataCollections root,
    int value,
  ) => root.copyWith(totalItems: value);
}

/// Typed field descriptors over [GetCollectionsDataCollectionsItems] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetCollectionsDataCollectionsItemsFields.all`.
abstract final class GetCollectionsDataCollectionsItemsFields {
  static const ZorphyField<GetCollectionsDataCollectionsItems, String> id =
      ZorphyField<GetCollectionsDataCollectionsItems, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetCollectionsDataCollectionsItems.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetCollectionsDataCollectionsItems, DateTime>
  createdAt = ZorphyField<GetCollectionsDataCollectionsItems, DateTime>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: GetCollectionsDataCollectionsItems.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<GetCollectionsDataCollectionsItems, DateTime>
  updatedAt = ZorphyField<GetCollectionsDataCollectionsItems, DateTime>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: GetCollectionsDataCollectionsItems.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static const ZorphyField<GetCollectionsDataCollectionsItems, LanguageCode?>
  languageCode = ZorphyField<GetCollectionsDataCollectionsItems, LanguageCode?>(
    name: 'languageCode',
    jsonKey: 'languageCode',
    pointer: GetCollectionsDataCollectionsItems.languageCodePointer,
    get: _getLanguageCode,
    set: _setLanguageCode,
  );

  static const ZorphyField<GetCollectionsDataCollectionsItems, String> name =
      ZorphyField<GetCollectionsDataCollectionsItems, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: GetCollectionsDataCollectionsItems.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<GetCollectionsDataCollectionsItems, String> slug =
      ZorphyField<GetCollectionsDataCollectionsItems, String>(
        name: 'slug',
        jsonKey: 'slug',
        pointer: GetCollectionsDataCollectionsItems.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static const ZorphyField<
    GetCollectionsDataCollectionsItems,
    List<GetCollectionsDataCollectionsItemsBreadcrumbs>
  >
  breadcrumbs =
      ZorphyField<
        GetCollectionsDataCollectionsItems,
        List<GetCollectionsDataCollectionsItemsBreadcrumbs>
      >(
        name: 'breadcrumbs',
        jsonKey: 'breadcrumbs',
        pointer: GetCollectionsDataCollectionsItems.breadcrumbsPointer,
        get: _getBreadcrumbs,
        set: _setBreadcrumbs,
      );

  static const ZorphyField<GetCollectionsDataCollectionsItems, int> position =
      ZorphyField<GetCollectionsDataCollectionsItems, int>(
        name: 'position',
        jsonKey: 'position',
        pointer: GetCollectionsDataCollectionsItems.positionPointer,
        get: _getPosition,
        set: _setPosition,
      );

  static const ZorphyField<GetCollectionsDataCollectionsItems, String>
  description = ZorphyField<GetCollectionsDataCollectionsItems, String>(
    name: 'description',
    jsonKey: 'description',
    pointer: GetCollectionsDataCollectionsItems.descriptionPointer,
    get: _getDescription,
    set: _setDescription,
  );

  static const ZorphyField<
    GetCollectionsDataCollectionsItems,
    GetCollectionsDataCollectionsItemsFeaturedAsset?
  >
  featuredAsset =
      ZorphyField<
        GetCollectionsDataCollectionsItems,
        GetCollectionsDataCollectionsItemsFeaturedAsset?
      >(
        name: 'featuredAsset',
        jsonKey: 'featuredAsset',
        pointer: GetCollectionsDataCollectionsItems.featuredAssetPointer,
        get: _getFeaturedAsset,
        set: _setFeaturedAsset,
      );

  static const ZorphyField<
    GetCollectionsDataCollectionsItems,
    List<GetCollectionsDataCollectionsItemsAssets>
  >
  assets =
      ZorphyField<
        GetCollectionsDataCollectionsItems,
        List<GetCollectionsDataCollectionsItemsAssets>
      >(
        name: 'assets',
        jsonKey: 'assets',
        pointer: GetCollectionsDataCollectionsItems.assetsPointer,
        get: _getAssets,
        set: _setAssets,
      );

  static const ZorphyField<GetCollectionsDataCollectionsItems, String>
  parentId = ZorphyField<GetCollectionsDataCollectionsItems, String>(
    name: 'parentId',
    jsonKey: 'parentId',
    pointer: GetCollectionsDataCollectionsItems.parentIdPointer,
    get: _getParentId,
    set: _setParentId,
  );

  static const ZorphyField<
    GetCollectionsDataCollectionsItems,
    List<GetCollectionsDataCollectionsItemsFilters>
  >
  filters =
      ZorphyField<
        GetCollectionsDataCollectionsItems,
        List<GetCollectionsDataCollectionsItemsFilters>
      >(
        name: 'filters',
        jsonKey: 'filters',
        pointer: GetCollectionsDataCollectionsItems.filtersPointer,
        get: _getFilters,
        set: _setFilters,
      );

  static const ZorphyField<
    GetCollectionsDataCollectionsItems,
    List<GetCollectionsDataCollectionsItemsTranslations>
  >
  translations =
      ZorphyField<
        GetCollectionsDataCollectionsItems,
        List<GetCollectionsDataCollectionsItemsTranslations>
      >(
        name: 'translations',
        jsonKey: 'translations',
        pointer: GetCollectionsDataCollectionsItems.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static final List<ZorphyField<GetCollectionsDataCollectionsItems, Object?>>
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

  static String _getId(GetCollectionsDataCollectionsItems root) => root.id;

  static GetCollectionsDataCollectionsItems _setId(
    GetCollectionsDataCollectionsItems root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(GetCollectionsDataCollectionsItems root) =>
      root.createdAt;

  static GetCollectionsDataCollectionsItems _setCreatedAt(
    GetCollectionsDataCollectionsItems root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(GetCollectionsDataCollectionsItems root) =>
      root.updatedAt;

  static GetCollectionsDataCollectionsItems _setUpdatedAt(
    GetCollectionsDataCollectionsItems root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static LanguageCode? _getLanguageCode(
    GetCollectionsDataCollectionsItems root,
  ) => root.languageCode;

  static GetCollectionsDataCollectionsItems _setLanguageCode(
    GetCollectionsDataCollectionsItems root,
    LanguageCode? value,
  ) => root.copyWith(languageCode: value);

  static String _getName(GetCollectionsDataCollectionsItems root) => root.name;

  static GetCollectionsDataCollectionsItems _setName(
    GetCollectionsDataCollectionsItems root,
    String value,
  ) => root.copyWith(name: value);

  static String _getSlug(GetCollectionsDataCollectionsItems root) => root.slug;

  static GetCollectionsDataCollectionsItems _setSlug(
    GetCollectionsDataCollectionsItems root,
    String value,
  ) => root.copyWith(slug: value);

  static List<GetCollectionsDataCollectionsItemsBreadcrumbs> _getBreadcrumbs(
    GetCollectionsDataCollectionsItems root,
  ) => root.breadcrumbs;

  static GetCollectionsDataCollectionsItems _setBreadcrumbs(
    GetCollectionsDataCollectionsItems root,
    List<GetCollectionsDataCollectionsItemsBreadcrumbs> value,
  ) => root.copyWith(breadcrumbs: value);

  static int _getPosition(GetCollectionsDataCollectionsItems root) =>
      root.position;

  static GetCollectionsDataCollectionsItems _setPosition(
    GetCollectionsDataCollectionsItems root,
    int value,
  ) => root.copyWith(position: value);

  static String _getDescription(GetCollectionsDataCollectionsItems root) =>
      root.description;

  static GetCollectionsDataCollectionsItems _setDescription(
    GetCollectionsDataCollectionsItems root,
    String value,
  ) => root.copyWith(description: value);

  static GetCollectionsDataCollectionsItemsFeaturedAsset? _getFeaturedAsset(
    GetCollectionsDataCollectionsItems root,
  ) => root.featuredAsset;

  static GetCollectionsDataCollectionsItems _setFeaturedAsset(
    GetCollectionsDataCollectionsItems root,
    GetCollectionsDataCollectionsItemsFeaturedAsset? value,
  ) => root.copyWith(featuredAsset: value);

  static List<GetCollectionsDataCollectionsItemsAssets> _getAssets(
    GetCollectionsDataCollectionsItems root,
  ) => root.assets;

  static GetCollectionsDataCollectionsItems _setAssets(
    GetCollectionsDataCollectionsItems root,
    List<GetCollectionsDataCollectionsItemsAssets> value,
  ) => root.copyWith(assets: value);

  static String _getParentId(GetCollectionsDataCollectionsItems root) =>
      root.parentId;

  static GetCollectionsDataCollectionsItems _setParentId(
    GetCollectionsDataCollectionsItems root,
    String value,
  ) => root.copyWith(parentId: value);

  static List<GetCollectionsDataCollectionsItemsFilters> _getFilters(
    GetCollectionsDataCollectionsItems root,
  ) => root.filters;

  static GetCollectionsDataCollectionsItems _setFilters(
    GetCollectionsDataCollectionsItems root,
    List<GetCollectionsDataCollectionsItemsFilters> value,
  ) => root.copyWith(filters: value);

  static List<GetCollectionsDataCollectionsItemsTranslations> _getTranslations(
    GetCollectionsDataCollectionsItems root,
  ) => root.translations;

  static GetCollectionsDataCollectionsItems _setTranslations(
    GetCollectionsDataCollectionsItems root,
    List<GetCollectionsDataCollectionsItemsTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed field descriptors over [GetCollectionsDataCollectionsItemsBreadcrumbs] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetCollectionsDataCollectionsItemsBreadcrumbsFields.all`.
abstract final class GetCollectionsDataCollectionsItemsBreadcrumbsFields {
  static const ZorphyField<
    GetCollectionsDataCollectionsItemsBreadcrumbs,
    String
  >
  id = ZorphyField<GetCollectionsDataCollectionsItemsBreadcrumbs, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetCollectionsDataCollectionsItemsBreadcrumbs.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsBreadcrumbs,
    String
  >
  name = ZorphyField<GetCollectionsDataCollectionsItemsBreadcrumbs, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: GetCollectionsDataCollectionsItemsBreadcrumbs.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsBreadcrumbs,
    String
  >
  slug = ZorphyField<GetCollectionsDataCollectionsItemsBreadcrumbs, String>(
    name: 'slug',
    jsonKey: 'slug',
    pointer: GetCollectionsDataCollectionsItemsBreadcrumbs.slugPointer,
    get: _getSlug,
    set: _setSlug,
  );

  static final List<
    ZorphyField<GetCollectionsDataCollectionsItemsBreadcrumbs, Object?>
  >
  all = List.unmodifiable([id.asObject, name.asObject, slug.asObject]);

  static String _getId(GetCollectionsDataCollectionsItemsBreadcrumbs root) =>
      root.id;

  static GetCollectionsDataCollectionsItemsBreadcrumbs _setId(
    GetCollectionsDataCollectionsItemsBreadcrumbs root,
    String value,
  ) => root.copyWith(id: value);

  static String _getName(GetCollectionsDataCollectionsItemsBreadcrumbs root) =>
      root.name;

  static GetCollectionsDataCollectionsItemsBreadcrumbs _setName(
    GetCollectionsDataCollectionsItemsBreadcrumbs root,
    String value,
  ) => root.copyWith(name: value);

  static String _getSlug(GetCollectionsDataCollectionsItemsBreadcrumbs root) =>
      root.slug;

  static GetCollectionsDataCollectionsItemsBreadcrumbs _setSlug(
    GetCollectionsDataCollectionsItemsBreadcrumbs root,
    String value,
  ) => root.copyWith(slug: value);
}

/// Typed field descriptors over [GetCollectionsDataCollectionsItemsFeaturedAsset] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetCollectionsDataCollectionsItemsFeaturedAssetFields.all`.
abstract final class GetCollectionsDataCollectionsItemsFeaturedAssetFields {
  static const ZorphyField<
    GetCollectionsDataCollectionsItemsFeaturedAsset,
    DateTime
  >
  createdAt =
      ZorphyField<GetCollectionsDataCollectionsItemsFeaturedAsset, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer:
            GetCollectionsDataCollectionsItemsFeaturedAsset.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsFeaturedAsset,
    DateTime
  >
  updatedAt =
      ZorphyField<GetCollectionsDataCollectionsItemsFeaturedAsset, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer:
            GetCollectionsDataCollectionsItemsFeaturedAsset.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsFeaturedAsset,
    String
  >
  id = ZorphyField<GetCollectionsDataCollectionsItemsFeaturedAsset, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetCollectionsDataCollectionsItemsFeaturedAsset.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsFeaturedAsset,
    String
  >
  name = ZorphyField<GetCollectionsDataCollectionsItemsFeaturedAsset, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: GetCollectionsDataCollectionsItemsFeaturedAsset.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsFeaturedAsset,
    AssetType
  >
  type =
      ZorphyField<GetCollectionsDataCollectionsItemsFeaturedAsset, AssetType>(
        name: 'type',
        jsonKey: 'type',
        pointer: GetCollectionsDataCollectionsItemsFeaturedAsset.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<GetCollectionsDataCollectionsItemsFeaturedAsset, int>
  fileSize = ZorphyField<GetCollectionsDataCollectionsItemsFeaturedAsset, int>(
    name: 'fileSize',
    jsonKey: 'fileSize',
    pointer: GetCollectionsDataCollectionsItemsFeaturedAsset.fileSizePointer,
    get: _getFileSize,
    set: _setFileSize,
  );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsFeaturedAsset,
    String
  >
  mimeType =
      ZorphyField<GetCollectionsDataCollectionsItemsFeaturedAsset, String>(
        name: 'mimeType',
        jsonKey: 'mimeType',
        pointer:
            GetCollectionsDataCollectionsItemsFeaturedAsset.mimeTypePointer,
        get: _getMimeType,
        set: _setMimeType,
      );

  static const ZorphyField<GetCollectionsDataCollectionsItemsFeaturedAsset, int>
  width = ZorphyField<GetCollectionsDataCollectionsItemsFeaturedAsset, int>(
    name: 'width',
    jsonKey: 'width',
    pointer: GetCollectionsDataCollectionsItemsFeaturedAsset.widthPointer,
    get: _getWidth,
    set: _setWidth,
  );

  static const ZorphyField<GetCollectionsDataCollectionsItemsFeaturedAsset, int>
  height = ZorphyField<GetCollectionsDataCollectionsItemsFeaturedAsset, int>(
    name: 'height',
    jsonKey: 'height',
    pointer: GetCollectionsDataCollectionsItemsFeaturedAsset.heightPointer,
    get: _getHeight,
    set: _setHeight,
  );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsFeaturedAsset,
    String
  >
  source = ZorphyField<GetCollectionsDataCollectionsItemsFeaturedAsset, String>(
    name: 'source',
    jsonKey: 'source',
    pointer: GetCollectionsDataCollectionsItemsFeaturedAsset.sourcePointer,
    get: _getSource,
    set: _setSource,
  );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsFeaturedAsset,
    String
  >
  preview =
      ZorphyField<GetCollectionsDataCollectionsItemsFeaturedAsset, String>(
        name: 'preview',
        jsonKey: 'preview',
        pointer: GetCollectionsDataCollectionsItemsFeaturedAsset.previewPointer,
        get: _getPreview,
        set: _setPreview,
      );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsFeaturedAsset,
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint?
  >
  focalPoint =
      ZorphyField<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint?
      >(
        name: 'focalPoint',
        jsonKey: 'focalPoint',
        pointer:
            GetCollectionsDataCollectionsItemsFeaturedAsset.focalPointPointer,
        get: _getFocalPoint,
        set: _setFocalPoint,
      );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsFeaturedAsset,
    List<GetCollectionsDataCollectionsItemsFeaturedAssetTags>
  >
  tags =
      ZorphyField<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        List<GetCollectionsDataCollectionsItemsFeaturedAssetTags>
      >(
        name: 'tags',
        jsonKey: 'tags',
        pointer: GetCollectionsDataCollectionsItemsFeaturedAsset.tagsPointer,
        get: _getTags,
        set: _setTags,
      );

  static final List<
    ZorphyField<GetCollectionsDataCollectionsItemsFeaturedAsset, Object?>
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
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
  ) => root.createdAt;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setCreatedAt(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
  ) => root.updatedAt;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setUpdatedAt(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static String _getId(GetCollectionsDataCollectionsItemsFeaturedAsset root) =>
      root.id;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setId(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    String value,
  ) => root.copyWith(id: value);

  static String _getName(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
  ) => root.name;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setName(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    String value,
  ) => root.copyWith(name: value);

  static AssetType _getType(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
  ) => root.type;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setType(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    AssetType value,
  ) => root.copyWith(type: value);

  static int _getFileSize(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
  ) => root.fileSize;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setFileSize(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    int value,
  ) => root.copyWith(fileSize: value);

  static String _getMimeType(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
  ) => root.mimeType;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setMimeType(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    String value,
  ) => root.copyWith(mimeType: value);

  static int _getWidth(GetCollectionsDataCollectionsItemsFeaturedAsset root) =>
      root.width;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setWidth(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    int value,
  ) => root.copyWith(width: value);

  static int _getHeight(GetCollectionsDataCollectionsItemsFeaturedAsset root) =>
      root.height;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setHeight(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    int value,
  ) => root.copyWith(height: value);

  static String _getSource(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
  ) => root.source;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setSource(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    String value,
  ) => root.copyWith(source: value);

  static String _getPreview(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
  ) => root.preview;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setPreview(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    String value,
  ) => root.copyWith(preview: value);

  static GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint?
  _getFocalPoint(GetCollectionsDataCollectionsItemsFeaturedAsset root) =>
      root.focalPoint;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setFocalPoint(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint? value,
  ) => root.copyWith(focalPoint: value);

  static List<GetCollectionsDataCollectionsItemsFeaturedAssetTags> _getTags(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
  ) => root.tags;

  static GetCollectionsDataCollectionsItemsFeaturedAsset _setTags(
    GetCollectionsDataCollectionsItemsFeaturedAsset root,
    List<GetCollectionsDataCollectionsItemsFeaturedAssetTags> value,
  ) => root.copyWith(tags: value);
}

/// Typed field descriptors over [GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointFields.all`.
abstract final class GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointFields {
  static const ZorphyField<
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint,
    double
  >
  x =
      ZorphyField<
        GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint,
        double
      >(
        name: 'x',
        jsonKey: 'x',
        pointer:
            GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint.xPointer,
        get: _getX,
        set: _setX,
      );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint,
    double
  >
  y =
      ZorphyField<
        GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint,
        double
      >(
        name: 'y',
        jsonKey: 'y',
        pointer:
            GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint.yPointer,
        get: _getY,
        set: _setY,
      );

  static final List<
    ZorphyField<
      GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint,
      Object?
    >
  >
  all = List.unmodifiable([x.asObject, y.asObject]);

  static double _getX(
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint root,
  ) => root.x;

  static GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint _setX(
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint root,
    double value,
  ) => root.copyWith(x: value);

  static double _getY(
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint root,
  ) => root.y;

  static GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint _setY(
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint root,
    double value,
  ) => root.copyWith(y: value);
}

/// Typed field descriptors over [GetCollectionsDataCollectionsItemsFeaturedAssetTags] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetCollectionsDataCollectionsItemsFeaturedAssetTagsFields.all`.
abstract final class GetCollectionsDataCollectionsItemsFeaturedAssetTagsFields {
  static const ZorphyField<
    GetCollectionsDataCollectionsItemsFeaturedAssetTags,
    String
  >
  id = ZorphyField<GetCollectionsDataCollectionsItemsFeaturedAssetTags, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetCollectionsDataCollectionsItemsFeaturedAssetTags.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsFeaturedAssetTags,
    String
  >
  value =
      ZorphyField<GetCollectionsDataCollectionsItemsFeaturedAssetTags, String>(
        name: 'value',
        jsonKey: 'value',
        pointer:
            GetCollectionsDataCollectionsItemsFeaturedAssetTags.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsFeaturedAssetTags,
    DateTime
  >
  createdAt =
      ZorphyField<
        GetCollectionsDataCollectionsItemsFeaturedAssetTags,
        DateTime
      >(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: GetCollectionsDataCollectionsItemsFeaturedAssetTags
            .createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsFeaturedAssetTags,
    DateTime
  >
  updatedAt =
      ZorphyField<
        GetCollectionsDataCollectionsItemsFeaturedAssetTags,
        DateTime
      >(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: GetCollectionsDataCollectionsItemsFeaturedAssetTags
            .updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<
    ZorphyField<GetCollectionsDataCollectionsItemsFeaturedAssetTags, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    value.asObject,
    createdAt.asObject,
    updatedAt.asObject,
  ]);

  static String _getId(
    GetCollectionsDataCollectionsItemsFeaturedAssetTags root,
  ) => root.id;

  static GetCollectionsDataCollectionsItemsFeaturedAssetTags _setId(
    GetCollectionsDataCollectionsItemsFeaturedAssetTags root,
    String value,
  ) => root.copyWith(id: value);

  static String _getValue(
    GetCollectionsDataCollectionsItemsFeaturedAssetTags root,
  ) => root.value;

  static GetCollectionsDataCollectionsItemsFeaturedAssetTags _setValue(
    GetCollectionsDataCollectionsItemsFeaturedAssetTags root,
    String value,
  ) => root.copyWith(value: value);

  static DateTime _getCreatedAt(
    GetCollectionsDataCollectionsItemsFeaturedAssetTags root,
  ) => root.createdAt;

  static GetCollectionsDataCollectionsItemsFeaturedAssetTags _setCreatedAt(
    GetCollectionsDataCollectionsItemsFeaturedAssetTags root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetCollectionsDataCollectionsItemsFeaturedAssetTags root,
  ) => root.updatedAt;

  static GetCollectionsDataCollectionsItemsFeaturedAssetTags _setUpdatedAt(
    GetCollectionsDataCollectionsItemsFeaturedAssetTags root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [GetCollectionsDataCollectionsItemsAssets] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetCollectionsDataCollectionsItemsAssetsFields.all`.
abstract final class GetCollectionsDataCollectionsItemsAssetsFields {
  static const ZorphyField<GetCollectionsDataCollectionsItemsAssets, DateTime>
  createdAt = ZorphyField<GetCollectionsDataCollectionsItemsAssets, DateTime>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: GetCollectionsDataCollectionsItemsAssets.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<GetCollectionsDataCollectionsItemsAssets, DateTime>
  updatedAt = ZorphyField<GetCollectionsDataCollectionsItemsAssets, DateTime>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: GetCollectionsDataCollectionsItemsAssets.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static const ZorphyField<GetCollectionsDataCollectionsItemsAssets, String>
  id = ZorphyField<GetCollectionsDataCollectionsItemsAssets, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetCollectionsDataCollectionsItemsAssets.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<GetCollectionsDataCollectionsItemsAssets, String>
  name = ZorphyField<GetCollectionsDataCollectionsItemsAssets, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: GetCollectionsDataCollectionsItemsAssets.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<GetCollectionsDataCollectionsItemsAssets, AssetType>
  type = ZorphyField<GetCollectionsDataCollectionsItemsAssets, AssetType>(
    name: 'type',
    jsonKey: 'type',
    pointer: GetCollectionsDataCollectionsItemsAssets.typePointer,
    get: _getType,
    set: _setType,
  );

  static const ZorphyField<GetCollectionsDataCollectionsItemsAssets, int>
  fileSize = ZorphyField<GetCollectionsDataCollectionsItemsAssets, int>(
    name: 'fileSize',
    jsonKey: 'fileSize',
    pointer: GetCollectionsDataCollectionsItemsAssets.fileSizePointer,
    get: _getFileSize,
    set: _setFileSize,
  );

  static const ZorphyField<GetCollectionsDataCollectionsItemsAssets, String>
  mimeType = ZorphyField<GetCollectionsDataCollectionsItemsAssets, String>(
    name: 'mimeType',
    jsonKey: 'mimeType',
    pointer: GetCollectionsDataCollectionsItemsAssets.mimeTypePointer,
    get: _getMimeType,
    set: _setMimeType,
  );

  static const ZorphyField<GetCollectionsDataCollectionsItemsAssets, int>
  width = ZorphyField<GetCollectionsDataCollectionsItemsAssets, int>(
    name: 'width',
    jsonKey: 'width',
    pointer: GetCollectionsDataCollectionsItemsAssets.widthPointer,
    get: _getWidth,
    set: _setWidth,
  );

  static const ZorphyField<GetCollectionsDataCollectionsItemsAssets, int>
  height = ZorphyField<GetCollectionsDataCollectionsItemsAssets, int>(
    name: 'height',
    jsonKey: 'height',
    pointer: GetCollectionsDataCollectionsItemsAssets.heightPointer,
    get: _getHeight,
    set: _setHeight,
  );

  static const ZorphyField<GetCollectionsDataCollectionsItemsAssets, String>
  source = ZorphyField<GetCollectionsDataCollectionsItemsAssets, String>(
    name: 'source',
    jsonKey: 'source',
    pointer: GetCollectionsDataCollectionsItemsAssets.sourcePointer,
    get: _getSource,
    set: _setSource,
  );

  static const ZorphyField<GetCollectionsDataCollectionsItemsAssets, String>
  preview = ZorphyField<GetCollectionsDataCollectionsItemsAssets, String>(
    name: 'preview',
    jsonKey: 'preview',
    pointer: GetCollectionsDataCollectionsItemsAssets.previewPointer,
    get: _getPreview,
    set: _setPreview,
  );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsAssets,
    GetCollectionsDataCollectionsItemsAssetsFocalPoint?
  >
  focalPoint =
      ZorphyField<
        GetCollectionsDataCollectionsItemsAssets,
        GetCollectionsDataCollectionsItemsAssetsFocalPoint?
      >(
        name: 'focalPoint',
        jsonKey: 'focalPoint',
        pointer: GetCollectionsDataCollectionsItemsAssets.focalPointPointer,
        get: _getFocalPoint,
        set: _setFocalPoint,
      );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsAssets,
    List<GetCollectionsDataCollectionsItemsAssetsTags>
  >
  tags =
      ZorphyField<
        GetCollectionsDataCollectionsItemsAssets,
        List<GetCollectionsDataCollectionsItemsAssetsTags>
      >(
        name: 'tags',
        jsonKey: 'tags',
        pointer: GetCollectionsDataCollectionsItemsAssets.tagsPointer,
        get: _getTags,
        set: _setTags,
      );

  static final List<
    ZorphyField<GetCollectionsDataCollectionsItemsAssets, Object?>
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
    GetCollectionsDataCollectionsItemsAssets root,
  ) => root.createdAt;

  static GetCollectionsDataCollectionsItemsAssets _setCreatedAt(
    GetCollectionsDataCollectionsItemsAssets root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetCollectionsDataCollectionsItemsAssets root,
  ) => root.updatedAt;

  static GetCollectionsDataCollectionsItemsAssets _setUpdatedAt(
    GetCollectionsDataCollectionsItemsAssets root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static String _getId(GetCollectionsDataCollectionsItemsAssets root) =>
      root.id;

  static GetCollectionsDataCollectionsItemsAssets _setId(
    GetCollectionsDataCollectionsItemsAssets root,
    String value,
  ) => root.copyWith(id: value);

  static String _getName(GetCollectionsDataCollectionsItemsAssets root) =>
      root.name;

  static GetCollectionsDataCollectionsItemsAssets _setName(
    GetCollectionsDataCollectionsItemsAssets root,
    String value,
  ) => root.copyWith(name: value);

  static AssetType _getType(GetCollectionsDataCollectionsItemsAssets root) =>
      root.type;

  static GetCollectionsDataCollectionsItemsAssets _setType(
    GetCollectionsDataCollectionsItemsAssets root,
    AssetType value,
  ) => root.copyWith(type: value);

  static int _getFileSize(GetCollectionsDataCollectionsItemsAssets root) =>
      root.fileSize;

  static GetCollectionsDataCollectionsItemsAssets _setFileSize(
    GetCollectionsDataCollectionsItemsAssets root,
    int value,
  ) => root.copyWith(fileSize: value);

  static String _getMimeType(GetCollectionsDataCollectionsItemsAssets root) =>
      root.mimeType;

  static GetCollectionsDataCollectionsItemsAssets _setMimeType(
    GetCollectionsDataCollectionsItemsAssets root,
    String value,
  ) => root.copyWith(mimeType: value);

  static int _getWidth(GetCollectionsDataCollectionsItemsAssets root) =>
      root.width;

  static GetCollectionsDataCollectionsItemsAssets _setWidth(
    GetCollectionsDataCollectionsItemsAssets root,
    int value,
  ) => root.copyWith(width: value);

  static int _getHeight(GetCollectionsDataCollectionsItemsAssets root) =>
      root.height;

  static GetCollectionsDataCollectionsItemsAssets _setHeight(
    GetCollectionsDataCollectionsItemsAssets root,
    int value,
  ) => root.copyWith(height: value);

  static String _getSource(GetCollectionsDataCollectionsItemsAssets root) =>
      root.source;

  static GetCollectionsDataCollectionsItemsAssets _setSource(
    GetCollectionsDataCollectionsItemsAssets root,
    String value,
  ) => root.copyWith(source: value);

  static String _getPreview(GetCollectionsDataCollectionsItemsAssets root) =>
      root.preview;

  static GetCollectionsDataCollectionsItemsAssets _setPreview(
    GetCollectionsDataCollectionsItemsAssets root,
    String value,
  ) => root.copyWith(preview: value);

  static GetCollectionsDataCollectionsItemsAssetsFocalPoint? _getFocalPoint(
    GetCollectionsDataCollectionsItemsAssets root,
  ) => root.focalPoint;

  static GetCollectionsDataCollectionsItemsAssets _setFocalPoint(
    GetCollectionsDataCollectionsItemsAssets root,
    GetCollectionsDataCollectionsItemsAssetsFocalPoint? value,
  ) => root.copyWith(focalPoint: value);

  static List<GetCollectionsDataCollectionsItemsAssetsTags> _getTags(
    GetCollectionsDataCollectionsItemsAssets root,
  ) => root.tags;

  static GetCollectionsDataCollectionsItemsAssets _setTags(
    GetCollectionsDataCollectionsItemsAssets root,
    List<GetCollectionsDataCollectionsItemsAssetsTags> value,
  ) => root.copyWith(tags: value);
}

/// Typed field descriptors over [GetCollectionsDataCollectionsItemsAssetsFocalPoint] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetCollectionsDataCollectionsItemsAssetsFocalPointFields.all`.
abstract final class GetCollectionsDataCollectionsItemsAssetsFocalPointFields {
  static const ZorphyField<
    GetCollectionsDataCollectionsItemsAssetsFocalPoint,
    double
  >
  x = ZorphyField<GetCollectionsDataCollectionsItemsAssetsFocalPoint, double>(
    name: 'x',
    jsonKey: 'x',
    pointer: GetCollectionsDataCollectionsItemsAssetsFocalPoint.xPointer,
    get: _getX,
    set: _setX,
  );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsAssetsFocalPoint,
    double
  >
  y = ZorphyField<GetCollectionsDataCollectionsItemsAssetsFocalPoint, double>(
    name: 'y',
    jsonKey: 'y',
    pointer: GetCollectionsDataCollectionsItemsAssetsFocalPoint.yPointer,
    get: _getY,
    set: _setY,
  );

  static final List<
    ZorphyField<GetCollectionsDataCollectionsItemsAssetsFocalPoint, Object?>
  >
  all = List.unmodifiable([x.asObject, y.asObject]);

  static double _getX(
    GetCollectionsDataCollectionsItemsAssetsFocalPoint root,
  ) => root.x;

  static GetCollectionsDataCollectionsItemsAssetsFocalPoint _setX(
    GetCollectionsDataCollectionsItemsAssetsFocalPoint root,
    double value,
  ) => root.copyWith(x: value);

  static double _getY(
    GetCollectionsDataCollectionsItemsAssetsFocalPoint root,
  ) => root.y;

  static GetCollectionsDataCollectionsItemsAssetsFocalPoint _setY(
    GetCollectionsDataCollectionsItemsAssetsFocalPoint root,
    double value,
  ) => root.copyWith(y: value);
}

/// Typed field descriptors over [GetCollectionsDataCollectionsItemsAssetsTags] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetCollectionsDataCollectionsItemsAssetsTagsFields.all`.
abstract final class GetCollectionsDataCollectionsItemsAssetsTagsFields {
  static const ZorphyField<GetCollectionsDataCollectionsItemsAssetsTags, String>
  id = ZorphyField<GetCollectionsDataCollectionsItemsAssetsTags, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetCollectionsDataCollectionsItemsAssetsTags.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<GetCollectionsDataCollectionsItemsAssetsTags, String>
  value = ZorphyField<GetCollectionsDataCollectionsItemsAssetsTags, String>(
    name: 'value',
    jsonKey: 'value',
    pointer: GetCollectionsDataCollectionsItemsAssetsTags.valuePointer,
    get: _getValue,
    set: _setValue,
  );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsAssetsTags,
    DateTime
  >
  createdAt =
      ZorphyField<GetCollectionsDataCollectionsItemsAssetsTags, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: GetCollectionsDataCollectionsItemsAssetsTags.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsAssetsTags,
    DateTime
  >
  updatedAt =
      ZorphyField<GetCollectionsDataCollectionsItemsAssetsTags, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: GetCollectionsDataCollectionsItemsAssetsTags.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<
    ZorphyField<GetCollectionsDataCollectionsItemsAssetsTags, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    value.asObject,
    createdAt.asObject,
    updatedAt.asObject,
  ]);

  static String _getId(GetCollectionsDataCollectionsItemsAssetsTags root) =>
      root.id;

  static GetCollectionsDataCollectionsItemsAssetsTags _setId(
    GetCollectionsDataCollectionsItemsAssetsTags root,
    String value,
  ) => root.copyWith(id: value);

  static String _getValue(GetCollectionsDataCollectionsItemsAssetsTags root) =>
      root.value;

  static GetCollectionsDataCollectionsItemsAssetsTags _setValue(
    GetCollectionsDataCollectionsItemsAssetsTags root,
    String value,
  ) => root.copyWith(value: value);

  static DateTime _getCreatedAt(
    GetCollectionsDataCollectionsItemsAssetsTags root,
  ) => root.createdAt;

  static GetCollectionsDataCollectionsItemsAssetsTags _setCreatedAt(
    GetCollectionsDataCollectionsItemsAssetsTags root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetCollectionsDataCollectionsItemsAssetsTags root,
  ) => root.updatedAt;

  static GetCollectionsDataCollectionsItemsAssetsTags _setUpdatedAt(
    GetCollectionsDataCollectionsItemsAssetsTags root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [GetCollectionsDataCollectionsItemsFilters] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetCollectionsDataCollectionsItemsFiltersFields.all`.
abstract final class GetCollectionsDataCollectionsItemsFiltersFields {
  static const ZorphyField<GetCollectionsDataCollectionsItemsFilters, String>
  code = ZorphyField<GetCollectionsDataCollectionsItemsFilters, String>(
    name: 'code',
    jsonKey: 'code',
    pointer: GetCollectionsDataCollectionsItemsFilters.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsFilters,
    List<GetCollectionsDataCollectionsItemsFiltersArgs>
  >
  args =
      ZorphyField<
        GetCollectionsDataCollectionsItemsFilters,
        List<GetCollectionsDataCollectionsItemsFiltersArgs>
      >(
        name: 'args',
        jsonKey: 'args',
        pointer: GetCollectionsDataCollectionsItemsFilters.argsPointer,
        get: _getArgs,
        set: _setArgs,
      );

  static final List<
    ZorphyField<GetCollectionsDataCollectionsItemsFilters, Object?>
  >
  all = List.unmodifiable([code.asObject, args.asObject]);

  static String _getCode(GetCollectionsDataCollectionsItemsFilters root) =>
      root.code;

  static GetCollectionsDataCollectionsItemsFilters _setCode(
    GetCollectionsDataCollectionsItemsFilters root,
    String value,
  ) => root.copyWith(code: value);

  static List<GetCollectionsDataCollectionsItemsFiltersArgs> _getArgs(
    GetCollectionsDataCollectionsItemsFilters root,
  ) => root.args;

  static GetCollectionsDataCollectionsItemsFilters _setArgs(
    GetCollectionsDataCollectionsItemsFilters root,
    List<GetCollectionsDataCollectionsItemsFiltersArgs> value,
  ) => root.copyWith(args: value);
}

/// Typed field descriptors over [GetCollectionsDataCollectionsItemsFiltersArgs] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetCollectionsDataCollectionsItemsFiltersArgsFields.all`.
abstract final class GetCollectionsDataCollectionsItemsFiltersArgsFields {
  static const ZorphyField<
    GetCollectionsDataCollectionsItemsFiltersArgs,
    String
  >
  name = ZorphyField<GetCollectionsDataCollectionsItemsFiltersArgs, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: GetCollectionsDataCollectionsItemsFiltersArgs.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsFiltersArgs,
    String
  >
  value = ZorphyField<GetCollectionsDataCollectionsItemsFiltersArgs, String>(
    name: 'value',
    jsonKey: 'value',
    pointer: GetCollectionsDataCollectionsItemsFiltersArgs.valuePointer,
    get: _getValue,
    set: _setValue,
  );

  static final List<
    ZorphyField<GetCollectionsDataCollectionsItemsFiltersArgs, Object?>
  >
  all = List.unmodifiable([name.asObject, value.asObject]);

  static String _getName(GetCollectionsDataCollectionsItemsFiltersArgs root) =>
      root.name;

  static GetCollectionsDataCollectionsItemsFiltersArgs _setName(
    GetCollectionsDataCollectionsItemsFiltersArgs root,
    String value,
  ) => root.copyWith(name: value);

  static String _getValue(GetCollectionsDataCollectionsItemsFiltersArgs root) =>
      root.value;

  static GetCollectionsDataCollectionsItemsFiltersArgs _setValue(
    GetCollectionsDataCollectionsItemsFiltersArgs root,
    String value,
  ) => root.copyWith(value: value);
}

/// Typed field descriptors over [GetCollectionsDataCollectionsItemsTranslations] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetCollectionsDataCollectionsItemsTranslationsFields.all`.
abstract final class GetCollectionsDataCollectionsItemsTranslationsFields {
  static const ZorphyField<
    GetCollectionsDataCollectionsItemsTranslations,
    DateTime
  >
  createdAt =
      ZorphyField<GetCollectionsDataCollectionsItemsTranslations, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer:
            GetCollectionsDataCollectionsItemsTranslations.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsTranslations,
    DateTime
  >
  updatedAt =
      ZorphyField<GetCollectionsDataCollectionsItemsTranslations, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer:
            GetCollectionsDataCollectionsItemsTranslations.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsTranslations,
    String
  >
  id = ZorphyField<GetCollectionsDataCollectionsItemsTranslations, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetCollectionsDataCollectionsItemsTranslations.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsTranslations,
    LanguageCode
  >
  languageCode =
      ZorphyField<GetCollectionsDataCollectionsItemsTranslations, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer:
            GetCollectionsDataCollectionsItemsTranslations.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsTranslations,
    String
  >
  name = ZorphyField<GetCollectionsDataCollectionsItemsTranslations, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: GetCollectionsDataCollectionsItemsTranslations.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsTranslations,
    String
  >
  slug = ZorphyField<GetCollectionsDataCollectionsItemsTranslations, String>(
    name: 'slug',
    jsonKey: 'slug',
    pointer: GetCollectionsDataCollectionsItemsTranslations.slugPointer,
    get: _getSlug,
    set: _setSlug,
  );

  static const ZorphyField<
    GetCollectionsDataCollectionsItemsTranslations,
    String
  >
  description =
      ZorphyField<GetCollectionsDataCollectionsItemsTranslations, String>(
        name: 'description',
        jsonKey: 'description',
        pointer:
            GetCollectionsDataCollectionsItemsTranslations.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static final List<
    ZorphyField<GetCollectionsDataCollectionsItemsTranslations, Object?>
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
    GetCollectionsDataCollectionsItemsTranslations root,
  ) => root.createdAt;

  static GetCollectionsDataCollectionsItemsTranslations _setCreatedAt(
    GetCollectionsDataCollectionsItemsTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetCollectionsDataCollectionsItemsTranslations root,
  ) => root.updatedAt;

  static GetCollectionsDataCollectionsItemsTranslations _setUpdatedAt(
    GetCollectionsDataCollectionsItemsTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static String _getId(GetCollectionsDataCollectionsItemsTranslations root) =>
      root.id;

  static GetCollectionsDataCollectionsItemsTranslations _setId(
    GetCollectionsDataCollectionsItemsTranslations root,
    String value,
  ) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(
    GetCollectionsDataCollectionsItemsTranslations root,
  ) => root.languageCode;

  static GetCollectionsDataCollectionsItemsTranslations _setLanguageCode(
    GetCollectionsDataCollectionsItemsTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(GetCollectionsDataCollectionsItemsTranslations root) =>
      root.name;

  static GetCollectionsDataCollectionsItemsTranslations _setName(
    GetCollectionsDataCollectionsItemsTranslations root,
    String value,
  ) => root.copyWith(name: value);

  static String _getSlug(GetCollectionsDataCollectionsItemsTranslations root) =>
      root.slug;

  static GetCollectionsDataCollectionsItemsTranslations _setSlug(
    GetCollectionsDataCollectionsItemsTranslations root,
    String value,
  ) => root.copyWith(slug: value);

  static String _getDescription(
    GetCollectionsDataCollectionsItemsTranslations root,
  ) => root.description;

  static GetCollectionsDataCollectionsItemsTranslations _setDescription(
    GetCollectionsDataCollectionsItemsTranslations root,
    String value,
  ) => root.copyWith(description: value);
}

/// The reflection-free value descriptor for [GetCollectionsVariables] (arrrrny/zorphy#1167).
final class _GetCollectionsVariablesDescriptor
    implements ZorphyValueDescriptor<GetCollectionsVariables> {
  const _GetCollectionsVariablesDescriptor._();

  static final List<ZorphyDescriptorField<GetCollectionsVariables, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetCollectionsVariables, Object?>(
      'options',
      (entity) => entity.options,
      (entity, value) =>
          entity.copyWith(options: value as CollectionListOptions?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetCollectionsVariables.optionsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetCollectionsVariables.optionsPointer,
  ];

  String get typeName {
    return 'GetCollectionsVariables';
  }

  List<ZorphyDescriptorField<GetCollectionsVariables, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetCollectionsVariables, Object?>(
        'options',
        (entity) => entity.options,
        (entity, value) =>
            entity.copyWith(options: value as CollectionListOptions?),
      ),
    ];
  }

  Map<String, Object?> toWire(GetCollectionsVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetCollectionsVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetCollectionsVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetCollectionsVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetCollectionsVariables, Object?>?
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

/// The reflection-free value descriptor for [GetCollectionsData] (arrrrny/zorphy#1167).
final class _GetCollectionsDataDescriptor
    implements ZorphyValueDescriptor<GetCollectionsData> {
  const _GetCollectionsDataDescriptor._();

  static final List<ZorphyDescriptorField<GetCollectionsData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetCollectionsData, Object?>(
      'items',
      (entity) => entity.collections.items,
      (entity, value) => entity.copyWith(
        collections: entity.collections.copyWith(
          items: value as List<GetCollectionsDataCollectionsItems>,
        ),
      ),
    )),
    (ZorphyDescriptorField<GetCollectionsData, Object?>(
      'totalItems',
      (entity) => entity.collections.totalItems,
      (entity, value) => entity.copyWith(
        collections: entity.collections.copyWith(totalItems: value as int),
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    '/collections/items',
    '/collections/totalItems',
  ];

  static final List<String> _descriptorWirePointers = [
    '/collections/items',
    '/collections/totalItems',
  ];

  String get typeName {
    return 'GetCollectionsData';
  }

  List<ZorphyDescriptorField<GetCollectionsData, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetCollectionsData, Object?>(
        'collections',
        (entity) => entity.collections,
        (entity, value) => entity.copyWith(
          collections: value as GetCollectionsDataCollections,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetCollectionsData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetCollectionsData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetCollectionsData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetCollectionsData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetCollectionsData, Object?>?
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

/// The reflection-free value descriptor for [GetCollectionsDataCollections] (arrrrny/zorphy#1167).
final class _GetCollectionsDataCollectionsDescriptor
    implements ZorphyValueDescriptor<GetCollectionsDataCollections> {
  const _GetCollectionsDataCollectionsDescriptor._();

  static final List<
    ZorphyDescriptorField<GetCollectionsDataCollections, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetCollectionsDataCollections, Object?>(
      'items',
      (entity) => entity.items,
      (entity, value) => entity.copyWith(
        items: value as List<GetCollectionsDataCollectionsItems>,
      ),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollections, Object?>(
      'totalItems',
      (entity) => entity.totalItems,
      (entity, value) => entity.copyWith(totalItems: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetCollectionsDataCollections.itemsPointer,
    GetCollectionsDataCollections.totalItemsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetCollectionsDataCollections.itemsPointer,
    GetCollectionsDataCollections.totalItemsPointer,
  ];

  String get typeName {
    return 'GetCollectionsDataCollections';
  }

  List<ZorphyDescriptorField<GetCollectionsDataCollections, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetCollectionsDataCollections, Object?>(
        'items',
        (entity) => entity.items,
        (entity, value) => entity.copyWith(
          items: value as List<GetCollectionsDataCollectionsItems>,
        ),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollections, Object?>(
        'totalItems',
        (entity) => entity.totalItems,
        (entity, value) => entity.copyWith(totalItems: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(GetCollectionsDataCollections entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetCollectionsDataCollections> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetCollectionsDataCollections.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetCollectionsDataCollections, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetCollectionsDataCollections, Object?>?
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

/// The reflection-free value descriptor for [GetCollectionsDataCollectionsItems] (arrrrny/zorphy#1167).
final class _GetCollectionsDataCollectionsItemsDescriptor
    implements ZorphyValueDescriptor<GetCollectionsDataCollectionsItems> {
  const _GetCollectionsDataCollectionsItemsDescriptor._();

  static final List<
    ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode?),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
      'slug',
      (entity) => entity.slug,
      (entity, value) => entity.copyWith(slug: value as String),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
      'breadcrumbs',
      (entity) => entity.breadcrumbs,
      (entity, value) => entity.copyWith(
        breadcrumbs:
            value as List<GetCollectionsDataCollectionsItemsBreadcrumbs>,
      ),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
      'position',
      (entity) => entity.position,
      (entity, value) => entity.copyWith(position: value as int),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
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
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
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
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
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
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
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
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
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
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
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
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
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
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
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
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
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
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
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
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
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
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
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
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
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
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
      'tags',
      (entity) =>
          entity.featuredAsset != null ? entity.featuredAsset!.tags : null,
      (entity, value) => entity.featuredAsset != null
          ? entity.copyWith(
              featuredAsset: entity.featuredAsset!.copyWith(
                tags:
                    value
                        as List<
                          GetCollectionsDataCollectionsItemsFeaturedAssetTags
                        >,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
      'assets',
      (entity) => entity.assets,
      (entity, value) => entity.copyWith(
        assets: value as List<GetCollectionsDataCollectionsItemsAssets>,
      ),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
      'parentId',
      (entity) => entity.parentId,
      (entity, value) => entity.copyWith(parentId: value as String),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
      'filters',
      (entity) => entity.filters,
      (entity, value) => entity.copyWith(
        filters: value as List<GetCollectionsDataCollectionsItemsFilters>,
      ),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
      'translations',
      (entity) => entity.translations,
      (entity, value) => entity.copyWith(
        translations:
            value as List<GetCollectionsDataCollectionsItemsTranslations>,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetCollectionsDataCollectionsItems.idPointer,
    GetCollectionsDataCollectionsItems.createdAtPointer,
    GetCollectionsDataCollectionsItems.updatedAtPointer,
    GetCollectionsDataCollectionsItems.languageCodePointer,
    GetCollectionsDataCollectionsItems.namePointer,
    GetCollectionsDataCollectionsItems.slugPointer,
    GetCollectionsDataCollectionsItems.breadcrumbsPointer,
    GetCollectionsDataCollectionsItems.positionPointer,
    GetCollectionsDataCollectionsItems.descriptionPointer,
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
    GetCollectionsDataCollectionsItems.assetsPointer,
    GetCollectionsDataCollectionsItems.parentIdPointer,
    GetCollectionsDataCollectionsItems.filtersPointer,
    GetCollectionsDataCollectionsItems.translationsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetCollectionsDataCollectionsItems.idPointer,
    GetCollectionsDataCollectionsItems.createdAtPointer,
    GetCollectionsDataCollectionsItems.updatedAtPointer,
    GetCollectionsDataCollectionsItems.languageCodePointer,
    GetCollectionsDataCollectionsItems.namePointer,
    GetCollectionsDataCollectionsItems.slugPointer,
    GetCollectionsDataCollectionsItems.breadcrumbsPointer,
    GetCollectionsDataCollectionsItems.positionPointer,
    GetCollectionsDataCollectionsItems.descriptionPointer,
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
    GetCollectionsDataCollectionsItems.assetsPointer,
    GetCollectionsDataCollectionsItems.parentIdPointer,
    GetCollectionsDataCollectionsItems.filtersPointer,
    GetCollectionsDataCollectionsItems.translationsPointer,
  ];

  String get typeName {
    return 'GetCollectionsDataCollectionsItems';
  }

  List<ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) =>
            entity.copyWith(languageCode: value as LanguageCode?),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as String),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
        'breadcrumbs',
        (entity) => entity.breadcrumbs,
        (entity, value) => entity.copyWith(
          breadcrumbs:
              value as List<GetCollectionsDataCollectionsItemsBreadcrumbs>,
        ),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
        'position',
        (entity) => entity.position,
        (entity, value) => entity.copyWith(position: value as int),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
        'featuredAsset',
        (entity) => entity.featuredAsset,
        (entity, value) => entity.copyWith(
          featuredAsset:
              value as GetCollectionsDataCollectionsItemsFeaturedAsset?,
        ),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
        'assets',
        (entity) => entity.assets,
        (entity, value) => entity.copyWith(
          assets: value as List<GetCollectionsDataCollectionsItemsAssets>,
        ),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
        'parentId',
        (entity) => entity.parentId,
        (entity, value) => entity.copyWith(parentId: value as String),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
        'filters',
        (entity) => entity.filters,
        (entity, value) => entity.copyWith(
          filters: value as List<GetCollectionsDataCollectionsItemsFilters>,
        ),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>(
        'translations',
        (entity) => entity.translations,
        (entity, value) => entity.copyWith(
          translations:
              value as List<GetCollectionsDataCollectionsItemsTranslations>,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetCollectionsDataCollectionsItems entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetCollectionsDataCollectionsItems> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetCollectionsDataCollectionsItems.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetCollectionsDataCollectionsItems, Object?>?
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

/// The reflection-free value descriptor for [GetCollectionsDataCollectionsItemsBreadcrumbs] (arrrrny/zorphy#1167).
final class _GetCollectionsDataCollectionsItemsBreadcrumbsDescriptor
    implements
        ZorphyValueDescriptor<GetCollectionsDataCollectionsItemsBreadcrumbs> {
  const _GetCollectionsDataCollectionsItemsBreadcrumbsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsBreadcrumbs,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsBreadcrumbs,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsBreadcrumbs,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsBreadcrumbs,
      Object?
    >(
      'slug',
      (entity) => entity.slug,
      (entity, value) => entity.copyWith(slug: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetCollectionsDataCollectionsItemsBreadcrumbs.idPointer,
    GetCollectionsDataCollectionsItemsBreadcrumbs.namePointer,
    GetCollectionsDataCollectionsItemsBreadcrumbs.slugPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetCollectionsDataCollectionsItemsBreadcrumbs.idPointer,
    GetCollectionsDataCollectionsItemsBreadcrumbs.namePointer,
    GetCollectionsDataCollectionsItemsBreadcrumbs.slugPointer,
  ];

  String get typeName {
    return 'GetCollectionsDataCollectionsItemsBreadcrumbs';
  }

  List<
    ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsBreadcrumbs,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsBreadcrumbs,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsBreadcrumbs,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsBreadcrumbs,
        Object?
      >(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetCollectionsDataCollectionsItemsBreadcrumbs entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsBreadcrumbs> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetCollectionsDataCollectionsItemsBreadcrumbs.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<GetCollectionsDataCollectionsItemsBreadcrumbs, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetCollectionsDataCollectionsItemsBreadcrumbs,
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

/// The reflection-free value descriptor for [GetCollectionsDataCollectionsItemsFeaturedAsset] (arrrrny/zorphy#1167).
final class _GetCollectionsDataCollectionsItemsFeaturedAssetDescriptor
    implements
        ZorphyValueDescriptor<GetCollectionsDataCollectionsItemsFeaturedAsset> {
  const _GetCollectionsDataCollectionsItemsFeaturedAssetDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAsset,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAsset,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAsset,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAsset,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAsset,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAsset,
      Object?
    >(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as AssetType),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAsset,
      Object?
    >(
      'fileSize',
      (entity) => entity.fileSize,
      (entity, value) => entity.copyWith(fileSize: value as int),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAsset,
      Object?
    >(
      'mimeType',
      (entity) => entity.mimeType,
      (entity, value) => entity.copyWith(mimeType: value as String),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAsset,
      Object?
    >(
      'width',
      (entity) => entity.width,
      (entity, value) => entity.copyWith(width: value as int),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAsset,
      Object?
    >(
      'height',
      (entity) => entity.height,
      (entity, value) => entity.copyWith(height: value as int),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAsset,
      Object?
    >(
      'source',
      (entity) => entity.source,
      (entity, value) => entity.copyWith(source: value as String),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAsset,
      Object?
    >(
      'preview',
      (entity) => entity.preview,
      (entity, value) => entity.copyWith(preview: value as String),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAsset,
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
      GetCollectionsDataCollectionsItemsFeaturedAsset,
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
      GetCollectionsDataCollectionsItemsFeaturedAsset,
      Object?
    >(
      'tags',
      (entity) => entity.tags,
      (entity, value) => entity.copyWith(
        tags:
            value as List<GetCollectionsDataCollectionsItemsFeaturedAssetTags>,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetCollectionsDataCollectionsItemsFeaturedAsset.createdAtPointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.updatedAtPointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.idPointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.namePointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.typePointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.fileSizePointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.mimeTypePointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.widthPointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.heightPointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.sourcePointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.previewPointer,
    '/focalPoint/x',
    '/focalPoint/y',
    GetCollectionsDataCollectionsItemsFeaturedAsset.tagsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetCollectionsDataCollectionsItemsFeaturedAsset.createdAtPointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.updatedAtPointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.idPointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.namePointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.typePointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.fileSizePointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.mimeTypePointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.widthPointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.heightPointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.sourcePointer,
    GetCollectionsDataCollectionsItemsFeaturedAsset.previewPointer,
    '/focalPoint/x',
    '/focalPoint/y',
    GetCollectionsDataCollectionsItemsFeaturedAsset.tagsPointer,
  ];

  String get typeName {
    return 'GetCollectionsDataCollectionsItemsFeaturedAsset';
  }

  List<
    ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAsset,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        Object?
      >(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as AssetType),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        Object?
      >(
        'fileSize',
        (entity) => entity.fileSize,
        (entity, value) => entity.copyWith(fileSize: value as int),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        Object?
      >(
        'mimeType',
        (entity) => entity.mimeType,
        (entity, value) => entity.copyWith(mimeType: value as String),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        Object?
      >(
        'width',
        (entity) => entity.width,
        (entity, value) => entity.copyWith(width: value as int),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        Object?
      >(
        'height',
        (entity) => entity.height,
        (entity, value) => entity.copyWith(height: value as int),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        Object?
      >(
        'source',
        (entity) => entity.source,
        (entity, value) => entity.copyWith(source: value as String),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        Object?
      >(
        'preview',
        (entity) => entity.preview,
        (entity, value) => entity.copyWith(preview: value as String),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        Object?
      >(
        'focalPoint',
        (entity) => entity.focalPoint,
        (entity, value) => entity.copyWith(
          focalPoint:
              value
                  as GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint?,
        ),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFeaturedAsset,
        Object?
      >(
        'tags',
        (entity) => entity.tags,
        (entity, value) => entity.copyWith(
          tags:
              value
                  as List<GetCollectionsDataCollectionsItemsFeaturedAssetTags>,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetCollectionsDataCollectionsItemsFeaturedAsset entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsFeaturedAsset>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetCollectionsDataCollectionsItemsFeaturedAsset.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetCollectionsDataCollectionsItemsFeaturedAsset,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetCollectionsDataCollectionsItemsFeaturedAsset,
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

/// The reflection-free value descriptor for [GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint] (arrrrny/zorphy#1167).
final class _GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointDescriptor
    implements
        ZorphyValueDescriptor<
          GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint
        > {
  const _GetCollectionsDataCollectionsItemsFeaturedAssetFocalPointDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint,
      Object?
    >(
      'x',
      (entity) => entity.x,
      (entity, value) => entity.copyWith(x: value as double),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint,
      Object?
    >(
      'y',
      (entity) => entity.y,
      (entity, value) => entity.copyWith(y: value as double),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint.xPointer,
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint.yPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint.xPointer,
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint.yPointer,
  ];

  String get typeName {
    return 'GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint';
  }

  List<
    ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint,
        Object?
      >(
        'x',
        (entity) => entity.x,
        (entity, value) => entity.copyWith(x: value as double),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint,
        Object?
      >(
        'y',
        (entity) => entity.y,
        (entity, value) => entity.copyWith(y: value as double),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetCollectionsDataCollectionsItemsFeaturedAssetFocalPoint,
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

/// The reflection-free value descriptor for [GetCollectionsDataCollectionsItemsFeaturedAssetTags] (arrrrny/zorphy#1167).
final class _GetCollectionsDataCollectionsItemsFeaturedAssetTagsDescriptor
    implements
        ZorphyValueDescriptor<
          GetCollectionsDataCollectionsItemsFeaturedAssetTags
        > {
  const _GetCollectionsDataCollectionsItemsFeaturedAssetTagsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAssetTags,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAssetTags,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAssetTags,
      Object?
    >(
      'value',
      (entity) => entity.value,
      (entity, value) => entity.copyWith(value: value as String),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAssetTags,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAssetTags,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetCollectionsDataCollectionsItemsFeaturedAssetTags.idPointer,
    GetCollectionsDataCollectionsItemsFeaturedAssetTags.valuePointer,
    GetCollectionsDataCollectionsItemsFeaturedAssetTags.createdAtPointer,
    GetCollectionsDataCollectionsItemsFeaturedAssetTags.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetCollectionsDataCollectionsItemsFeaturedAssetTags.idPointer,
    GetCollectionsDataCollectionsItemsFeaturedAssetTags.valuePointer,
    GetCollectionsDataCollectionsItemsFeaturedAssetTags.createdAtPointer,
    GetCollectionsDataCollectionsItemsFeaturedAssetTags.updatedAtPointer,
  ];

  String get typeName {
    return 'GetCollectionsDataCollectionsItemsFeaturedAssetTags';
  }

  List<
    ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFeaturedAssetTags,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFeaturedAssetTags,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFeaturedAssetTags,
        Object?
      >(
        'value',
        (entity) => entity.value,
        (entity, value) => entity.copyWith(value: value as String),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFeaturedAssetTags,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFeaturedAssetTags,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetCollectionsDataCollectionsItemsFeaturedAssetTags entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsFeaturedAssetTags>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetCollectionsDataCollectionsItemsFeaturedAssetTags.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetCollectionsDataCollectionsItemsFeaturedAssetTags,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetCollectionsDataCollectionsItemsFeaturedAssetTags,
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

/// The reflection-free value descriptor for [GetCollectionsDataCollectionsItemsAssets] (arrrrny/zorphy#1167).
final class _GetCollectionsDataCollectionsItemsAssetsDescriptor
    implements ZorphyValueDescriptor<GetCollectionsDataCollectionsItemsAssets> {
  const _GetCollectionsDataCollectionsItemsAssetsDescriptor._();

  static final List<
    ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as AssetType),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
      'fileSize',
      (entity) => entity.fileSize,
      (entity, value) => entity.copyWith(fileSize: value as int),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
      'mimeType',
      (entity) => entity.mimeType,
      (entity, value) => entity.copyWith(mimeType: value as String),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
      'width',
      (entity) => entity.width,
      (entity, value) => entity.copyWith(width: value as int),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
      'height',
      (entity) => entity.height,
      (entity, value) => entity.copyWith(height: value as int),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
      'source',
      (entity) => entity.source,
      (entity, value) => entity.copyWith(source: value as String),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
      'preview',
      (entity) => entity.preview,
      (entity, value) => entity.copyWith(preview: value as String),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
      'x',
      (entity) => entity.focalPoint != null ? entity.focalPoint!.x : null,
      (entity, value) => entity.focalPoint != null
          ? entity.copyWith(
              focalPoint: entity.focalPoint!.copyWith(x: value as double),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
      'y',
      (entity) => entity.focalPoint != null ? entity.focalPoint!.y : null,
      (entity, value) => entity.focalPoint != null
          ? entity.copyWith(
              focalPoint: entity.focalPoint!.copyWith(y: value as double),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
      'tags',
      (entity) => entity.tags,
      (entity, value) => entity.copyWith(
        tags: value as List<GetCollectionsDataCollectionsItemsAssetsTags>,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetCollectionsDataCollectionsItemsAssets.createdAtPointer,
    GetCollectionsDataCollectionsItemsAssets.updatedAtPointer,
    GetCollectionsDataCollectionsItemsAssets.idPointer,
    GetCollectionsDataCollectionsItemsAssets.namePointer,
    GetCollectionsDataCollectionsItemsAssets.typePointer,
    GetCollectionsDataCollectionsItemsAssets.fileSizePointer,
    GetCollectionsDataCollectionsItemsAssets.mimeTypePointer,
    GetCollectionsDataCollectionsItemsAssets.widthPointer,
    GetCollectionsDataCollectionsItemsAssets.heightPointer,
    GetCollectionsDataCollectionsItemsAssets.sourcePointer,
    GetCollectionsDataCollectionsItemsAssets.previewPointer,
    '/focalPoint/x',
    '/focalPoint/y',
    GetCollectionsDataCollectionsItemsAssets.tagsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetCollectionsDataCollectionsItemsAssets.createdAtPointer,
    GetCollectionsDataCollectionsItemsAssets.updatedAtPointer,
    GetCollectionsDataCollectionsItemsAssets.idPointer,
    GetCollectionsDataCollectionsItemsAssets.namePointer,
    GetCollectionsDataCollectionsItemsAssets.typePointer,
    GetCollectionsDataCollectionsItemsAssets.fileSizePointer,
    GetCollectionsDataCollectionsItemsAssets.mimeTypePointer,
    GetCollectionsDataCollectionsItemsAssets.widthPointer,
    GetCollectionsDataCollectionsItemsAssets.heightPointer,
    GetCollectionsDataCollectionsItemsAssets.sourcePointer,
    GetCollectionsDataCollectionsItemsAssets.previewPointer,
    '/focalPoint/x',
    '/focalPoint/y',
    GetCollectionsDataCollectionsItemsAssets.tagsPointer,
  ];

  String get typeName {
    return 'GetCollectionsDataCollectionsItemsAssets';
  }

  List<ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as AssetType),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
        'fileSize',
        (entity) => entity.fileSize,
        (entity, value) => entity.copyWith(fileSize: value as int),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
        'mimeType',
        (entity) => entity.mimeType,
        (entity, value) => entity.copyWith(mimeType: value as String),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
        'width',
        (entity) => entity.width,
        (entity, value) => entity.copyWith(width: value as int),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
        'height',
        (entity) => entity.height,
        (entity, value) => entity.copyWith(height: value as int),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
        'source',
        (entity) => entity.source,
        (entity, value) => entity.copyWith(source: value as String),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
        'preview',
        (entity) => entity.preview,
        (entity, value) => entity.copyWith(preview: value as String),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
        'focalPoint',
        (entity) => entity.focalPoint,
        (entity, value) => entity.copyWith(
          focalPoint:
              value as GetCollectionsDataCollectionsItemsAssetsFocalPoint?,
        ),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>(
        'tags',
        (entity) => entity.tags,
        (entity, value) => entity.copyWith(
          tags: value as List<GetCollectionsDataCollectionsItemsAssetsTags>,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetCollectionsDataCollectionsItemsAssets entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsAssets> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetCollectionsDataCollectionsItemsAssets.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssets, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetCollectionsDataCollectionsItemsAssets,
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

/// The reflection-free value descriptor for [GetCollectionsDataCollectionsItemsAssetsFocalPoint] (arrrrny/zorphy#1167).
final class _GetCollectionsDataCollectionsItemsAssetsFocalPointDescriptor
    implements
        ZorphyValueDescriptor<
          GetCollectionsDataCollectionsItemsAssetsFocalPoint
        > {
  const _GetCollectionsDataCollectionsItemsAssetsFocalPointDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsAssetsFocalPoint,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsAssetsFocalPoint,
      Object?
    >(
      'x',
      (entity) => entity.x,
      (entity, value) => entity.copyWith(x: value as double),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsAssetsFocalPoint,
      Object?
    >(
      'y',
      (entity) => entity.y,
      (entity, value) => entity.copyWith(y: value as double),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetCollectionsDataCollectionsItemsAssetsFocalPoint.xPointer,
    GetCollectionsDataCollectionsItemsAssetsFocalPoint.yPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetCollectionsDataCollectionsItemsAssetsFocalPoint.xPointer,
    GetCollectionsDataCollectionsItemsAssetsFocalPoint.yPointer,
  ];

  String get typeName {
    return 'GetCollectionsDataCollectionsItemsAssetsFocalPoint';
  }

  List<
    ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsAssetsFocalPoint,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsAssetsFocalPoint,
        Object?
      >(
        'x',
        (entity) => entity.x,
        (entity, value) => entity.copyWith(x: value as double),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsAssetsFocalPoint,
        Object?
      >(
        'y',
        (entity) => entity.y,
        (entity, value) => entity.copyWith(y: value as double),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetCollectionsDataCollectionsItemsAssetsFocalPoint entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsAssetsFocalPoint>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetCollectionsDataCollectionsItemsAssetsFocalPoint.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetCollectionsDataCollectionsItemsAssetsFocalPoint,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetCollectionsDataCollectionsItemsAssetsFocalPoint,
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

/// The reflection-free value descriptor for [GetCollectionsDataCollectionsItemsAssetsTags] (arrrrny/zorphy#1167).
final class _GetCollectionsDataCollectionsItemsAssetsTagsDescriptor
    implements
        ZorphyValueDescriptor<GetCollectionsDataCollectionsItemsAssetsTags> {
  const _GetCollectionsDataCollectionsItemsAssetsTagsDescriptor._();

  static final List<
    ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssetsTags, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsAssetsTags,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsAssetsTags,
      Object?
    >(
      'value',
      (entity) => entity.value,
      (entity, value) => entity.copyWith(value: value as String),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsAssetsTags,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsAssetsTags,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetCollectionsDataCollectionsItemsAssetsTags.idPointer,
    GetCollectionsDataCollectionsItemsAssetsTags.valuePointer,
    GetCollectionsDataCollectionsItemsAssetsTags.createdAtPointer,
    GetCollectionsDataCollectionsItemsAssetsTags.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetCollectionsDataCollectionsItemsAssetsTags.idPointer,
    GetCollectionsDataCollectionsItemsAssetsTags.valuePointer,
    GetCollectionsDataCollectionsItemsAssetsTags.createdAtPointer,
    GetCollectionsDataCollectionsItemsAssetsTags.updatedAtPointer,
  ];

  String get typeName {
    return 'GetCollectionsDataCollectionsItemsAssetsTags';
  }

  List<
    ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssetsTags, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsAssetsTags,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsAssetsTags,
        Object?
      >(
        'value',
        (entity) => entity.value,
        (entity, value) => entity.copyWith(value: value as String),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsAssetsTags,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsAssetsTags,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetCollectionsDataCollectionsItemsAssetsTags entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsAssetsTags> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetCollectionsDataCollectionsItemsAssetsTags.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<GetCollectionsDataCollectionsItemsAssetsTags, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetCollectionsDataCollectionsItemsAssetsTags,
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

/// The reflection-free value descriptor for [GetCollectionsDataCollectionsItemsFilters] (arrrrny/zorphy#1167).
final class _GetCollectionsDataCollectionsItemsFiltersDescriptor
    implements
        ZorphyValueDescriptor<GetCollectionsDataCollectionsItemsFilters> {
  const _GetCollectionsDataCollectionsItemsFiltersDescriptor._();

  static final List<
    ZorphyDescriptorField<GetCollectionsDataCollectionsItemsFilters, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItemsFilters, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<GetCollectionsDataCollectionsItemsFilters, Object?>(
      'args',
      (entity) => entity.args,
      (entity, value) => entity.copyWith(
        args: value as List<GetCollectionsDataCollectionsItemsFiltersArgs>,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetCollectionsDataCollectionsItemsFilters.codePointer,
    GetCollectionsDataCollectionsItemsFilters.argsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetCollectionsDataCollectionsItemsFilters.codePointer,
    GetCollectionsDataCollectionsItemsFilters.argsPointer,
  ];

  String get typeName {
    return 'GetCollectionsDataCollectionsItemsFilters';
  }

  List<
    ZorphyDescriptorField<GetCollectionsDataCollectionsItemsFilters, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<GetCollectionsDataCollectionsItemsFilters, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<GetCollectionsDataCollectionsItemsFilters, Object?>(
        'args',
        (entity) => entity.args,
        (entity, value) => entity.copyWith(
          args: value as List<GetCollectionsDataCollectionsItemsFiltersArgs>,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetCollectionsDataCollectionsItemsFilters entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsFilters> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetCollectionsDataCollectionsItemsFilters.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetCollectionsDataCollectionsItemsFilters, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetCollectionsDataCollectionsItemsFilters,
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

/// The reflection-free value descriptor for [GetCollectionsDataCollectionsItemsFiltersArgs] (arrrrny/zorphy#1167).
final class _GetCollectionsDataCollectionsItemsFiltersArgsDescriptor
    implements
        ZorphyValueDescriptor<GetCollectionsDataCollectionsItemsFiltersArgs> {
  const _GetCollectionsDataCollectionsItemsFiltersArgsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFiltersArgs,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFiltersArgs,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFiltersArgs,
      Object?
    >(
      'value',
      (entity) => entity.value,
      (entity, value) => entity.copyWith(value: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetCollectionsDataCollectionsItemsFiltersArgs.namePointer,
    GetCollectionsDataCollectionsItemsFiltersArgs.valuePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetCollectionsDataCollectionsItemsFiltersArgs.namePointer,
    GetCollectionsDataCollectionsItemsFiltersArgs.valuePointer,
  ];

  String get typeName {
    return 'GetCollectionsDataCollectionsItemsFiltersArgs';
  }

  List<
    ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsFiltersArgs,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFiltersArgs,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsFiltersArgs,
        Object?
      >(
        'value',
        (entity) => entity.value,
        (entity, value) => entity.copyWith(value: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetCollectionsDataCollectionsItemsFiltersArgs entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsFiltersArgs> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetCollectionsDataCollectionsItemsFiltersArgs.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<GetCollectionsDataCollectionsItemsFiltersArgs, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetCollectionsDataCollectionsItemsFiltersArgs,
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

/// The reflection-free value descriptor for [GetCollectionsDataCollectionsItemsTranslations] (arrrrny/zorphy#1167).
final class _GetCollectionsDataCollectionsItemsTranslationsDescriptor
    implements
        ZorphyValueDescriptor<GetCollectionsDataCollectionsItemsTranslations> {
  const _GetCollectionsDataCollectionsItemsTranslationsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsTranslations,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsTranslations,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsTranslations,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsTranslations,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsTranslations,
      Object?
    >(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsTranslations,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsTranslations,
      Object?
    >(
      'slug',
      (entity) => entity.slug,
      (entity, value) => entity.copyWith(slug: value as String),
    )),
    (ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsTranslations,
      Object?
    >(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetCollectionsDataCollectionsItemsTranslations.createdAtPointer,
    GetCollectionsDataCollectionsItemsTranslations.updatedAtPointer,
    GetCollectionsDataCollectionsItemsTranslations.idPointer,
    GetCollectionsDataCollectionsItemsTranslations.languageCodePointer,
    GetCollectionsDataCollectionsItemsTranslations.namePointer,
    GetCollectionsDataCollectionsItemsTranslations.slugPointer,
    GetCollectionsDataCollectionsItemsTranslations.descriptionPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetCollectionsDataCollectionsItemsTranslations.createdAtPointer,
    GetCollectionsDataCollectionsItemsTranslations.updatedAtPointer,
    GetCollectionsDataCollectionsItemsTranslations.idPointer,
    GetCollectionsDataCollectionsItemsTranslations.languageCodePointer,
    GetCollectionsDataCollectionsItemsTranslations.namePointer,
    GetCollectionsDataCollectionsItemsTranslations.slugPointer,
    GetCollectionsDataCollectionsItemsTranslations.descriptionPointer,
  ];

  String get typeName {
    return 'GetCollectionsDataCollectionsItemsTranslations';
  }

  List<
    ZorphyDescriptorField<
      GetCollectionsDataCollectionsItemsTranslations,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsTranslations,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsTranslations,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsTranslations,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsTranslations,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsTranslations,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsTranslations,
        Object?
      >(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as String),
      ),
      ZorphyDescriptorField<
        GetCollectionsDataCollectionsItemsTranslations,
        Object?
      >(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetCollectionsDataCollectionsItemsTranslations entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetCollectionsDataCollectionsItemsTranslations> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetCollectionsDataCollectionsItemsTranslations.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetCollectionsDataCollectionsItemsTranslations,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetCollectionsDataCollectionsItemsTranslations,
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
