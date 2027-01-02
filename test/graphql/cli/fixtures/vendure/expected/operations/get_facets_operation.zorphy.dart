// dart format width=80
part of 'get_facets_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class GetFacetsVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetFacetsVariables.fromTrusted({this.options});

  final FacetListOptions? options;

  static const GetFacetsVariablesLenses lenses = GetFacetsVariablesLenses();

  static const ZorphyValueDescriptor<GetFacetsVariables> descriptor =
      _GetFacetsVariablesDescriptor._();

  static const String optionsPointer = '/options';

  GetFacetsVariablesCopyWith get copyWith => _GetFacetsVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetsVariables && this.options == other.options;
  }

  @override
  int get hashCode => Object.hashAll([options]);

  @override
  String toString() => 'GetFacetsVariables(options: ${options})';

  static ZorphyBoundaryResult<GetFacetsVariables> fromWire(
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
      return BoundaryErr<GetFacetsVariables>(
        targetType: 'GetFacetsVariables',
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
    FacetListOptions? _options;
    if (raw_options != null) {
      final map_options = _boundaryObject(
        raw_options,
        optionsPointer,
        violations,
      );
      if (map_options != null) {
        FacetListOptions.fromWire(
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
      return BoundaryErr<GetFacetsVariables>(
        targetType: 'GetFacetsVariables',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetsVariables>(
      GetFacetsVariables.fromTrusted(options: _options),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetsVariables',
      );
    }
    final map = <String, Object?>{};
    final _options = this.options;
    if (_options != null) {
      map['options'] = _options.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<GetFacetsVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetFacetsVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetsVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetsVariables, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      optionsPointer => ZorphyLens<GetFacetsVariables, Object?>(
        path: optionsPointer,
        get: (root) => root.options,
        set: (root, value) =>
            root.copyWith(options: value as FacetListOptions?),
      ),
      _ => null,
    };
  }
}

abstract interface class GetFacetsVariablesCopyWith {
  GetFacetsVariables call({Object? options = _sentinel});
}

final class _GetFacetsVariablesCopyWith implements GetFacetsVariablesCopyWith {
  const _GetFacetsVariablesCopyWith(this._value);

  final GetFacetsVariables _value;

  @override
  GetFacetsVariables call({Object? options = _sentinel}) {
    _value;
    return GetFacetsVariables.fromTrusted(
      options: _zorphyCopyWithIdentical(options, _sentinel)
          ? _value.options
          : options as FacetListOptions?,
    );
  }
}

class GetFacetsVariablesMockData {
  GetFacetsVariablesMockData._();

  static GetFacetsVariables single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetFacetsVariablesMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetFacetsVariables.fromTrusted(
      options: FacetListOptionsMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static GetFacetsVariables? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetsVariables> list({int count = 10}) {
    return List<GetFacetsVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetsVariablesWireFixtures {
  GetFacetsVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetsVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final maps = <Map<String, Object?>>[];
    return maps;
  }
}

final class GetFacetsData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetFacetsData.fromTrusted({required this.facets});

  final GetFacetsDataFacets facets;

  static const GetFacetsDataLenses lenses = GetFacetsDataLenses();

  static const ZorphyValueDescriptor<GetFacetsData> descriptor =
      _GetFacetsDataDescriptor._();

  static const String facetsPointer = '/facets';

  GetFacetsDataCopyWith get copyWith => _GetFacetsDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetsData && this.facets == other.facets;
  }

  @override
  int get hashCode => Object.hashAll([facets]);

  @override
  String toString() => 'GetFacetsData(facets: ${facets})';

  static ZorphyBoundaryResult<GetFacetsData> fromWire(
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
      return BoundaryErr<GetFacetsData>(
        targetType: 'GetFacetsData',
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
        if (!<String>{'facets'}.contains(key)) {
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
    final Object? raw_facets = rawMap['facets'];
    GetFacetsDataFacets? _facets;
    final map_facets = _boundaryObject(raw_facets, facetsPointer, violations);
    if (map_facets != null) {
      GetFacetsDataFacets.fromWire(
        map_facets,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _facets = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, facetsPointer)),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetFacetsData>(
        targetType: 'GetFacetsData',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetsData>(
      GetFacetsData.fromTrusted(facets: _facets!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetsData',
      );
    }
    final map = <String, Object?>{};
    map['facets'] = this.facets.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<GetFacetsData> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetFacetsData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetsData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetsData, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/facets/')) {
        final nested = GetFacetsDataFacets.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<GetFacetsData, GetFacetsDataFacets>(
          path: facetsPointer,
          get: (root) => root.facets,
          set: (root, value) => root.copyWith(facets: value),
        ).then(nested);
      }
    }
    return switch (pointer) {
      facetsPointer => ZorphyLens<GetFacetsData, Object?>(
        path: facetsPointer,
        get: (root) => root.facets,
        set: (root, value) =>
            root.copyWith(facets: value as GetFacetsDataFacets),
      ),
      _ => null,
    };
  }
}

abstract interface class GetFacetsDataCopyWith {
  GetFacetsData call({GetFacetsDataFacets? facets});
}

final class _GetFacetsDataCopyWith implements GetFacetsDataCopyWith {
  const _GetFacetsDataCopyWith(this._value);

  final GetFacetsData _value;

  @override
  GetFacetsData call({Object? facets}) {
    _value;
    return GetFacetsData.fromTrusted(
      facets: facets == null ? _value.facets : facets as GetFacetsDataFacets,
    );
  }
}

class GetFacetsDataMockData {
  GetFacetsDataMockData._();

  static GetFacetsData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetFacetsDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetFacetsData.fromTrusted(
      facets: GetFacetsDataFacetsMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static GetFacetsData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetsData> list({int count = 10}) {
    return List<GetFacetsData>.generate(count, (index) => single(seed: index));
  }
}

class GetFacetsDataWireFixtures {
  GetFacetsDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetsDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('facets'));
    return maps;
  }
}

final class GetFacetsDataFacets
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetFacetsDataFacets.fromTrusted({
    required List<GetFacetsDataFacetsItems> items,
    required this.totalItems,
  }) : items = List<GetFacetsDataFacetsItems>.unmodifiable(items);

  final List<GetFacetsDataFacetsItems> items;

  final int totalItems;

  static const GetFacetsDataFacetsLenses lenses = GetFacetsDataFacetsLenses();

  static const ZorphyValueDescriptor<GetFacetsDataFacets> descriptor =
      _GetFacetsDataFacetsDescriptor._();

  static const String itemsPointer = '/items';

  static const String totalItemsPointer = '/totalItems';

  GetFacetsDataFacetsCopyWith get copyWith =>
      _GetFacetsDataFacetsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetsDataFacets &&
        ZorphyCollections.equals(this.items, other.items) &&
        this.totalItems == other.totalItems;
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(items), totalItems]);

  @override
  String toString() =>
      'GetFacetsDataFacets(items: ${items}, totalItems: ${totalItems})';

  static ZorphyBoundaryResult<GetFacetsDataFacets> fromWire(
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
      return BoundaryErr<GetFacetsDataFacets>(
        targetType: 'GetFacetsDataFacets',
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
    List<GetFacetsDataFacetsItems>? _items;
    final list_items = _boundaryList(raw_items, itemsPointer, violations);
    if (list_items != null) {
      final decoded_items = <GetFacetsDataFacetsItems>[];
      for (var i = 0; i < list_items.length; i++) {
        final path_items = itemsPointer + '[$i]';
        final element_items = _boundaryObject(
          list_items[i],
          path_items,
          violations,
        );
        if (element_items != null) {
          GetFacetsDataFacetsItems.fromWire(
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
      return BoundaryErr<GetFacetsDataFacets>(
        targetType: 'GetFacetsDataFacets',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetsDataFacets>(
      GetFacetsDataFacets.fromTrusted(items: _items!, totalItems: _totalItems!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetsDataFacets',
      );
    }
    final map = <String, Object?>{};
    map['items'] = this.items
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['totalItems'] = this.totalItems;
    return map;
  }

  static ZorphyBoundaryResult<GetFacetsDataFacets> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetFacetsDataFacets.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetsDataFacets].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetsDataFacets, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      itemsPointer => ZorphyLens<GetFacetsDataFacets, Object?>(
        path: itemsPointer,
        get: (root) => root.items,
        set: (root, value) =>
            root.copyWith(items: value as List<GetFacetsDataFacetsItems>),
      ),
      totalItemsPointer => ZorphyLens<GetFacetsDataFacets, Object?>(
        path: totalItemsPointer,
        get: (root) => root.totalItems,
        set: (root, value) => root.copyWith(totalItems: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class GetFacetsDataFacetsCopyWith {
  GetFacetsDataFacets call({
    List<GetFacetsDataFacetsItems>? items,
    int? totalItems,
  });
}

final class _GetFacetsDataFacetsCopyWith
    implements GetFacetsDataFacetsCopyWith {
  const _GetFacetsDataFacetsCopyWith(this._value);

  final GetFacetsDataFacets _value;

  @override
  GetFacetsDataFacets call({Object? items, Object? totalItems}) {
    _value;
    return GetFacetsDataFacets.fromTrusted(
      items: items == null
          ? _value.items
          : items as List<GetFacetsDataFacetsItems>,
      totalItems: totalItems == null ? _value.totalItems : totalItems as int,
    );
  }
}

class GetFacetsDataFacetsMockData {
  GetFacetsDataFacetsMockData._();

  static GetFacetsDataFacets single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetFacetsDataFacetsMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetFacetsDataFacets.fromTrusted(
      items: [
        ?GetFacetsDataFacetsItemsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      totalItems: seed % 97 + 372,
    );
  }

  static GetFacetsDataFacets? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetsDataFacets> list({int count = 10}) {
    return List<GetFacetsDataFacets>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetsDataFacetsWireFixtures {
  GetFacetsDataFacetsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetsDataFacetsMockData.single(seed: seed).toWire();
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

final class GetFacetsDataFacetsItems
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetFacetsDataFacetsItems.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.languageCode,
    required this.code,
    required this.name,
    required List<GetFacetsDataFacetsItemsValues> values,
    this.valueList,
    required List<GetFacetsDataFacetsItemsTranslations> translations,
  }) : values = List<GetFacetsDataFacetsItemsValues>.unmodifiable(values),
       translations = List<GetFacetsDataFacetsItemsTranslations>.unmodifiable(
         translations,
       );

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final LanguageCode languageCode;

  final String code;

  final String name;

  final List<GetFacetsDataFacetsItemsValues> values;

  final GetFacetsDataFacetsItemsValueList? valueList;

  final List<GetFacetsDataFacetsItemsTranslations> translations;

  static const GetFacetsDataFacetsItemsLenses lenses =
      GetFacetsDataFacetsItemsLenses();

  static const ZorphyValueDescriptor<GetFacetsDataFacetsItems> descriptor =
      _GetFacetsDataFacetsItemsDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String languageCodePointer = '/languageCode';

  static const String codePointer = '/code';

  static const String namePointer = '/name';

  static const String valuesPointer = '/values';

  static const String valueListPointer = '/valueList';

  static const String translationsPointer = '/translations';

  GetFacetsDataFacetsItemsCopyWith get copyWith =>
      _GetFacetsDataFacetsItemsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetsDataFacetsItems &&
        this.id == other.id &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.languageCode == other.languageCode &&
        this.code == other.code &&
        this.name == other.name &&
        ZorphyCollections.equals(this.values, other.values) &&
        this.valueList == other.valueList &&
        ZorphyCollections.equals(this.translations, other.translations);
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    languageCode,
    code,
    name,
    ZorphyCollections.hash(values),
    valueList,
    ZorphyCollections.hash(translations),
  ]);

  @override
  String toString() =>
      'GetFacetsDataFacetsItems(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, languageCode: ${languageCode}, code: ${code}, name: ${name}, values: ${values}, valueList: ${valueList}, translations: ${translations})';

  static ZorphyBoundaryResult<GetFacetsDataFacetsItems> fromWire(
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
      return BoundaryErr<GetFacetsDataFacetsItems>(
        targetType: 'GetFacetsDataFacetsItems',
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
          'values',
          'valueList',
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
    final Object? raw_values = rawMap['values'];
    List<GetFacetsDataFacetsItemsValues>? _values;
    final list_values = _boundaryList(raw_values, valuesPointer, violations);
    if (list_values != null) {
      final decoded_values = <GetFacetsDataFacetsItemsValues>[];
      for (var i = 0; i < list_values.length; i++) {
        final path_values = valuesPointer + '[$i]';
        final element_values = _boundaryObject(
          list_values[i],
          path_values,
          violations,
        );
        if (element_values != null) {
          GetFacetsDataFacetsItemsValues.fromWire(
            element_values,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_values.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_values),
            ),
          );
        }
      }
      _values = decoded_values;
    }
    final Object? raw_valueList = rawMap['valueList'];
    GetFacetsDataFacetsItemsValueList? _valueList;
    if (raw_valueList != null) {
      final map_valueList = _boundaryObject(
        raw_valueList,
        valueListPointer,
        violations,
      );
      if (map_valueList != null) {
        GetFacetsDataFacetsItemsValueList.fromWire(
          map_valueList,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _valueList = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, valueListPointer),
          ),
        );
      }
    }
    final Object? raw_translations = rawMap['translations'];
    List<GetFacetsDataFacetsItemsTranslations>? _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations = <GetFacetsDataFacetsItemsTranslations>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          GetFacetsDataFacetsItemsTranslations.fromWire(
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
      return BoundaryErr<GetFacetsDataFacetsItems>(
        targetType: 'GetFacetsDataFacetsItems',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetsDataFacetsItems>(
      GetFacetsDataFacetsItems.fromTrusted(
        id: _id!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        languageCode: _languageCode!,
        code: _code!,
        name: _name!,
        values: _values!,
        valueList: _valueList,
        translations: _translations!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetsDataFacetsItems',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['languageCode'] = this.languageCode.toWire();
    map['code'] = this.code;
    map['name'] = this.name;
    map['values'] = this.values
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _valueList = this.valueList;
    if (_valueList != null) {
      map['valueList'] = _valueList.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<GetFacetsDataFacetsItems> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetFacetsDataFacetsItems.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetsDataFacetsItems].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetsDataFacetsItems, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/valueList/')) {
        final nested = GetFacetsDataFacetsItemsValueList.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<GetFacetsDataFacetsItems, Object?>(
          path: valueListPointer + nested.path,
          get: (root) {
            final valueList = root.valueList;
            return valueList == null ? null : nested.get(valueList);
          },
          set: (root, value) {
            final valueList = root.valueList;
            if (valueList == null) return root;
            if (value == null) return root;
            return root.copyWith(valueList: nested.set(valueList, value));
          },
        );
      }
    }
    return switch (pointer) {
      idPointer => ZorphyLens<GetFacetsDataFacetsItems, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      createdAtPointer => ZorphyLens<GetFacetsDataFacetsItems, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      updatedAtPointer => ZorphyLens<GetFacetsDataFacetsItems, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      languageCodePointer => ZorphyLens<GetFacetsDataFacetsItems, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      codePointer => ZorphyLens<GetFacetsDataFacetsItems, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      namePointer => ZorphyLens<GetFacetsDataFacetsItems, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      valuesPointer => ZorphyLens<GetFacetsDataFacetsItems, Object?>(
        path: valuesPointer,
        get: (root) => root.values,
        set: (root, value) => root.copyWith(
          values: value as List<GetFacetsDataFacetsItemsValues>,
        ),
      ),
      valueListPointer => ZorphyLens<GetFacetsDataFacetsItems, Object?>(
        path: valueListPointer,
        get: (root) => root.valueList,
        set: (root, value) => root.copyWith(
          valueList: value as GetFacetsDataFacetsItemsValueList?,
        ),
      ),
      translationsPointer => ZorphyLens<GetFacetsDataFacetsItems, Object?>(
        path: translationsPointer,
        get: (root) => root.translations,
        set: (root, value) => root.copyWith(
          translations: value as List<GetFacetsDataFacetsItemsTranslations>,
        ),
      ),
      _ => null,
    };
  }
}

abstract interface class GetFacetsDataFacetsItemsCopyWith {
  GetFacetsDataFacetsItems call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    LanguageCode? languageCode,
    String? code,
    String? name,
    List<GetFacetsDataFacetsItemsValues>? values,
    Object? valueList = _sentinel,
    List<GetFacetsDataFacetsItemsTranslations>? translations,
  });
}

final class _GetFacetsDataFacetsItemsCopyWith
    implements GetFacetsDataFacetsItemsCopyWith {
  const _GetFacetsDataFacetsItemsCopyWith(this._value);

  final GetFacetsDataFacetsItems _value;

  @override
  GetFacetsDataFacetsItems call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? languageCode,
    Object? code,
    Object? name,
    Object? values,
    Object? valueList = _sentinel,
    Object? translations,
  }) {
    _value;
    return GetFacetsDataFacetsItems.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      code: code == null ? _value.code : code as String,
      name: name == null ? _value.name : name as String,
      values: values == null
          ? _value.values
          : values as List<GetFacetsDataFacetsItemsValues>,
      valueList: _zorphyCopyWithIdentical(valueList, _sentinel)
          ? _value.valueList
          : valueList as GetFacetsDataFacetsItemsValueList?,
      translations: translations == null
          ? _value.translations
          : translations as List<GetFacetsDataFacetsItemsTranslations>,
    );
  }
}

class GetFacetsDataFacetsItemsMockData {
  GetFacetsDataFacetsItemsMockData._();

  static GetFacetsDataFacetsItems single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetFacetsDataFacetsItemsMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetFacetsDataFacetsItems.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      code: 'code-${seed}',
      name: 'name-${seed}',
      values: [
        ?GetFacetsDataFacetsItemsValuesMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      valueList: GetFacetsDataFacetsItemsValueListMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      translations: [
        ?GetFacetsDataFacetsItemsTranslationsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetFacetsDataFacetsItems? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetsDataFacetsItems> list({int count = 10}) {
    return List<GetFacetsDataFacetsItems>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetsDataFacetsItemsWireFixtures {
  GetFacetsDataFacetsItemsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetsDataFacetsItemsMockData.single(seed: seed).toWire();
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
    maps.add(Map<String, Object?>.of(base)..remove('values'));
    maps.add(Map<String, Object?>.of(base)..['values'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('translations'));
    maps.add(Map<String, Object?>.of(base)..['translations'] = 'not-a-list');
    return maps;
  }
}

final class GetFacetsDataFacetsItemsValues
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetFacetsDataFacetsItemsValues.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.languageCode,
    required this.facet,
    required this.facetId,
    required this.name,
    required this.code,
    required List<GetFacetsDataFacetsItemsValuesTranslations> translations,
  }) : translations =
           List<GetFacetsDataFacetsItemsValuesTranslations>.unmodifiable(
             translations,
           );

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final LanguageCode languageCode;

  final GetFacetsDataFacetsItemsValuesFacet facet;

  final String facetId;

  final String name;

  final String code;

  final List<GetFacetsDataFacetsItemsValuesTranslations> translations;

  static const GetFacetsDataFacetsItemsValuesLenses lenses =
      GetFacetsDataFacetsItemsValuesLenses();

  static const ZorphyValueDescriptor<GetFacetsDataFacetsItemsValues>
  descriptor = _GetFacetsDataFacetsItemsValuesDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String languageCodePointer = '/languageCode';

  static const String facetPointer = '/facet';

  static const String facetIdPointer = '/facetId';

  static const String namePointer = '/name';

  static const String codePointer = '/code';

  static const String translationsPointer = '/translations';

  GetFacetsDataFacetsItemsValuesCopyWith get copyWith =>
      _GetFacetsDataFacetsItemsValuesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetsDataFacetsItemsValues &&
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
      'GetFacetsDataFacetsItemsValues(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, languageCode: ${languageCode}, facet: ${facet}, facetId: ${facetId}, name: ${name}, code: ${code}, translations: ${translations})';

  static ZorphyBoundaryResult<GetFacetsDataFacetsItemsValues> fromWire(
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
      return BoundaryErr<GetFacetsDataFacetsItemsValues>(
        targetType: 'GetFacetsDataFacetsItemsValues',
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
    GetFacetsDataFacetsItemsValuesFacet? _facet;
    final map_facet = _boundaryObject(raw_facet, facetPointer, violations);
    if (map_facet != null) {
      GetFacetsDataFacetsItemsValuesFacet.fromWire(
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
    List<GetFacetsDataFacetsItemsValuesTranslations>? _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations =
          <GetFacetsDataFacetsItemsValuesTranslations>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          GetFacetsDataFacetsItemsValuesTranslations.fromWire(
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
      return BoundaryErr<GetFacetsDataFacetsItemsValues>(
        targetType: 'GetFacetsDataFacetsItemsValues',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetsDataFacetsItemsValues>(
      GetFacetsDataFacetsItemsValues.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetsDataFacetsItemsValues',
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

  static ZorphyBoundaryResult<GetFacetsDataFacetsItemsValues> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetFacetsDataFacetsItemsValues.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetsDataFacetsItemsValues].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetsDataFacetsItemsValues, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/facet/')) {
        final nested = GetFacetsDataFacetsItemsValuesFacet.resolvePath(
          remainder,
        );
        if (nested == null) return null;
        return ZorphyLens<
              GetFacetsDataFacetsItemsValues,
              GetFacetsDataFacetsItemsValuesFacet
            >(
              path: facetPointer,
              get: (root) => root.facet,
              set: (root, value) => root.copyWith(facet: value),
            )
            .then(nested);
      }
    }
    return switch (pointer) {
      idPointer => ZorphyLens<GetFacetsDataFacetsItemsValues, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      createdAtPointer => ZorphyLens<GetFacetsDataFacetsItemsValues, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      updatedAtPointer => ZorphyLens<GetFacetsDataFacetsItemsValues, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      languageCodePointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValues, Object?>(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      facetPointer => ZorphyLens<GetFacetsDataFacetsItemsValues, Object?>(
        path: facetPointer,
        get: (root) => root.facet,
        set: (root, value) =>
            root.copyWith(facet: value as GetFacetsDataFacetsItemsValuesFacet),
      ),
      facetIdPointer => ZorphyLens<GetFacetsDataFacetsItemsValues, Object?>(
        path: facetIdPointer,
        get: (root) => root.facetId,
        set: (root, value) => root.copyWith(facetId: value as String),
      ),
      namePointer => ZorphyLens<GetFacetsDataFacetsItemsValues, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      codePointer => ZorphyLens<GetFacetsDataFacetsItemsValues, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      translationsPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValues, Object?>(
          path: translationsPointer,
          get: (root) => root.translations,
          set: (root, value) => root.copyWith(
            translations:
                value as List<GetFacetsDataFacetsItemsValuesTranslations>,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class GetFacetsDataFacetsItemsValuesCopyWith {
  GetFacetsDataFacetsItemsValues call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    LanguageCode? languageCode,
    GetFacetsDataFacetsItemsValuesFacet? facet,
    String? facetId,
    String? name,
    String? code,
    List<GetFacetsDataFacetsItemsValuesTranslations>? translations,
  });
}

final class _GetFacetsDataFacetsItemsValuesCopyWith
    implements GetFacetsDataFacetsItemsValuesCopyWith {
  const _GetFacetsDataFacetsItemsValuesCopyWith(this._value);

  final GetFacetsDataFacetsItemsValues _value;

  @override
  GetFacetsDataFacetsItemsValues call({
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
    return GetFacetsDataFacetsItemsValues.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      facet: facet == null
          ? _value.facet
          : facet as GetFacetsDataFacetsItemsValuesFacet,
      facetId: facetId == null ? _value.facetId : facetId as String,
      name: name == null ? _value.name : name as String,
      code: code == null ? _value.code : code as String,
      translations: translations == null
          ? _value.translations
          : translations as List<GetFacetsDataFacetsItemsValuesTranslations>,
    );
  }
}

class GetFacetsDataFacetsItemsValuesMockData {
  GetFacetsDataFacetsItemsValuesMockData._();

  static GetFacetsDataFacetsItemsValues single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetFacetsDataFacetsItemsValuesMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetFacetsDataFacetsItemsValues.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      facet: GetFacetsDataFacetsItemsValuesFacetMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      facetId: 'facetid-${seed}',
      name: 'name-${seed}',
      code: 'code-${seed}',
      translations: [
        ?GetFacetsDataFacetsItemsValuesTranslationsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetFacetsDataFacetsItemsValues? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetsDataFacetsItemsValues> list({int count = 10}) {
    return List<GetFacetsDataFacetsItemsValues>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetsDataFacetsItemsValuesWireFixtures {
  GetFacetsDataFacetsItemsValuesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetsDataFacetsItemsValuesMockData.single(seed: seed).toWire();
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

final class GetFacetsDataFacetsItemsValuesFacet
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetFacetsDataFacetsItemsValuesFacet.fromTrusted({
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

  static const GetFacetsDataFacetsItemsValuesFacetLenses lenses =
      GetFacetsDataFacetsItemsValuesFacetLenses();

  static const ZorphyValueDescriptor<GetFacetsDataFacetsItemsValuesFacet>
  descriptor = _GetFacetsDataFacetsItemsValuesFacetDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String languageCodePointer = '/languageCode';

  static const String codePointer = '/code';

  static const String namePointer = '/name';

  GetFacetsDataFacetsItemsValuesFacetCopyWith get copyWith =>
      _GetFacetsDataFacetsItemsValuesFacetCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetsDataFacetsItemsValuesFacet &&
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
      'GetFacetsDataFacetsItemsValuesFacet(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, languageCode: ${languageCode}, code: ${code}, name: ${name})';

  static ZorphyBoundaryResult<GetFacetsDataFacetsItemsValuesFacet> fromWire(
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
      return BoundaryErr<GetFacetsDataFacetsItemsValuesFacet>(
        targetType: 'GetFacetsDataFacetsItemsValuesFacet',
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
      return BoundaryErr<GetFacetsDataFacetsItemsValuesFacet>(
        targetType: 'GetFacetsDataFacetsItemsValuesFacet',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetsDataFacetsItemsValuesFacet>(
      GetFacetsDataFacetsItemsValuesFacet.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetsDataFacetsItemsValuesFacet',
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

  static ZorphyBoundaryResult<GetFacetsDataFacetsItemsValuesFacet> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetFacetsDataFacetsItemsValuesFacet.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetsDataFacetsItemsValuesFacet].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetsDataFacetsItemsValuesFacet, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      idPointer => ZorphyLens<GetFacetsDataFacetsItemsValuesFacet, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      createdAtPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValuesFacet, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValuesFacet, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      languageCodePointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValuesFacet, Object?>(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      codePointer => ZorphyLens<GetFacetsDataFacetsItemsValuesFacet, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) => root.copyWith(code: value as String),
      ),
      namePointer => ZorphyLens<GetFacetsDataFacetsItemsValuesFacet, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class GetFacetsDataFacetsItemsValuesFacetCopyWith {
  GetFacetsDataFacetsItemsValuesFacet call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    LanguageCode? languageCode,
    String? code,
    String? name,
  });
}

final class _GetFacetsDataFacetsItemsValuesFacetCopyWith
    implements GetFacetsDataFacetsItemsValuesFacetCopyWith {
  const _GetFacetsDataFacetsItemsValuesFacetCopyWith(this._value);

  final GetFacetsDataFacetsItemsValuesFacet _value;

  @override
  GetFacetsDataFacetsItemsValuesFacet call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? languageCode,
    Object? code,
    Object? name,
  }) {
    _value;
    return GetFacetsDataFacetsItemsValuesFacet.fromTrusted(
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

class GetFacetsDataFacetsItemsValuesFacetMockData {
  GetFacetsDataFacetsItemsValuesFacetMockData._();

  static GetFacetsDataFacetsItemsValuesFacet single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetFacetsDataFacetsItemsValuesFacet.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      code: 'code-${seed}',
      name: 'name-${seed}',
    );
  }

  static GetFacetsDataFacetsItemsValuesFacet? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetsDataFacetsItemsValuesFacet> list({int count = 10}) {
    return List<GetFacetsDataFacetsItemsValuesFacet>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetsDataFacetsItemsValuesFacetWireFixtures {
  GetFacetsDataFacetsItemsValuesFacetWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetsDataFacetsItemsValuesFacetMockData.single(seed: seed)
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
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    return maps;
  }
}

final class GetFacetsDataFacetsItemsValuesTranslations
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetFacetsDataFacetsItemsValuesTranslations.fromTrusted({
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

  static const GetFacetsDataFacetsItemsValuesTranslationsLenses lenses =
      GetFacetsDataFacetsItemsValuesTranslationsLenses();

  static const ZorphyValueDescriptor<GetFacetsDataFacetsItemsValuesTranslations>
  descriptor = _GetFacetsDataFacetsItemsValuesTranslationsDescriptor._();

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  GetFacetsDataFacetsItemsValuesTranslationsCopyWith get copyWith =>
      _GetFacetsDataFacetsItemsValuesTranslationsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetsDataFacetsItemsValuesTranslations &&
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
      'GetFacetsDataFacetsItemsValuesTranslations(id: ${id}, languageCode: ${languageCode}, name: ${name}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<GetFacetsDataFacetsItemsValuesTranslations>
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
      return BoundaryErr<GetFacetsDataFacetsItemsValuesTranslations>(
        targetType: 'GetFacetsDataFacetsItemsValuesTranslations',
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
      return BoundaryErr<GetFacetsDataFacetsItemsValuesTranslations>(
        targetType: 'GetFacetsDataFacetsItemsValuesTranslations',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetsDataFacetsItemsValuesTranslations>(
      GetFacetsDataFacetsItemsValuesTranslations.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetsDataFacetsItemsValuesTranslations',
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

  static ZorphyBoundaryResult<GetFacetsDataFacetsItemsValuesTranslations>
  fromJson(Map<String, dynamic> json) {
    return GetFacetsDataFacetsItemsValuesTranslations.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetsDataFacetsItemsValuesTranslations].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetsDataFacetsItemsValuesTranslations, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValuesTranslations, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      languageCodePointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValuesTranslations, Object?>(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      namePointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValuesTranslations, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValuesTranslations, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValuesTranslations, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      _ => null,
    };
  }
}

abstract interface class GetFacetsDataFacetsItemsValuesTranslationsCopyWith {
  GetFacetsDataFacetsItemsValuesTranslations call({
    String? id,
    LanguageCode? languageCode,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _GetFacetsDataFacetsItemsValuesTranslationsCopyWith
    implements GetFacetsDataFacetsItemsValuesTranslationsCopyWith {
  const _GetFacetsDataFacetsItemsValuesTranslationsCopyWith(this._value);

  final GetFacetsDataFacetsItemsValuesTranslations _value;

  @override
  GetFacetsDataFacetsItemsValuesTranslations call({
    Object? id,
    Object? languageCode,
    Object? name,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return GetFacetsDataFacetsItemsValuesTranslations.fromTrusted(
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

class GetFacetsDataFacetsItemsValuesTranslationsMockData {
  GetFacetsDataFacetsItemsValuesTranslationsMockData._();

  static GetFacetsDataFacetsItemsValuesTranslations single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetFacetsDataFacetsItemsValuesTranslations.fromTrusted(
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static GetFacetsDataFacetsItemsValuesTranslations? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetsDataFacetsItemsValuesTranslations> list({
    int count = 10,
  }) {
    return List<GetFacetsDataFacetsItemsValuesTranslations>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetsDataFacetsItemsValuesTranslationsWireFixtures {
  GetFacetsDataFacetsItemsValuesTranslationsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetsDataFacetsItemsValuesTranslationsMockData.single(seed: seed)
        .toWire();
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

final class GetFacetsDataFacetsItemsValueList
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetFacetsDataFacetsItemsValueList.fromTrusted({
    required List<GetFacetsDataFacetsItemsValueListItems> items,
    required this.totalItems,
  }) : items = List<GetFacetsDataFacetsItemsValueListItems>.unmodifiable(items);

  final List<GetFacetsDataFacetsItemsValueListItems> items;

  final int totalItems;

  static const GetFacetsDataFacetsItemsValueListLenses lenses =
      GetFacetsDataFacetsItemsValueListLenses();

  static const ZorphyValueDescriptor<GetFacetsDataFacetsItemsValueList>
  descriptor = _GetFacetsDataFacetsItemsValueListDescriptor._();

  static const String itemsPointer = '/items';

  static const String totalItemsPointer = '/totalItems';

  GetFacetsDataFacetsItemsValueListCopyWith get copyWith =>
      _GetFacetsDataFacetsItemsValueListCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetsDataFacetsItemsValueList &&
        ZorphyCollections.equals(this.items, other.items) &&
        this.totalItems == other.totalItems;
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(items), totalItems]);

  @override
  String toString() =>
      'GetFacetsDataFacetsItemsValueList(items: ${items}, totalItems: ${totalItems})';

  static ZorphyBoundaryResult<GetFacetsDataFacetsItemsValueList> fromWire(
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
      return BoundaryErr<GetFacetsDataFacetsItemsValueList>(
        targetType: 'GetFacetsDataFacetsItemsValueList',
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
    List<GetFacetsDataFacetsItemsValueListItems>? _items;
    final list_items = _boundaryList(raw_items, itemsPointer, violations);
    if (list_items != null) {
      final decoded_items = <GetFacetsDataFacetsItemsValueListItems>[];
      for (var i = 0; i < list_items.length; i++) {
        final path_items = itemsPointer + '[$i]';
        final element_items = _boundaryObject(
          list_items[i],
          path_items,
          violations,
        );
        if (element_items != null) {
          GetFacetsDataFacetsItemsValueListItems.fromWire(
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
      return BoundaryErr<GetFacetsDataFacetsItemsValueList>(
        targetType: 'GetFacetsDataFacetsItemsValueList',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetsDataFacetsItemsValueList>(
      GetFacetsDataFacetsItemsValueList.fromTrusted(
        items: _items!,
        totalItems: _totalItems!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetsDataFacetsItemsValueList',
      );
    }
    final map = <String, Object?>{};
    map['items'] = this.items
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['totalItems'] = this.totalItems;
    return map;
  }

  static ZorphyBoundaryResult<GetFacetsDataFacetsItemsValueList> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetFacetsDataFacetsItemsValueList.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetsDataFacetsItemsValueList].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetsDataFacetsItemsValueList, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      itemsPointer => ZorphyLens<GetFacetsDataFacetsItemsValueList, Object?>(
        path: itemsPointer,
        get: (root) => root.items,
        set: (root, value) => root.copyWith(
          items: value as List<GetFacetsDataFacetsItemsValueListItems>,
        ),
      ),
      totalItemsPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueList, Object?>(
          path: totalItemsPointer,
          get: (root) => root.totalItems,
          set: (root, value) => root.copyWith(totalItems: value as int),
        ),
      _ => null,
    };
  }
}

abstract interface class GetFacetsDataFacetsItemsValueListCopyWith {
  GetFacetsDataFacetsItemsValueList call({
    List<GetFacetsDataFacetsItemsValueListItems>? items,
    int? totalItems,
  });
}

final class _GetFacetsDataFacetsItemsValueListCopyWith
    implements GetFacetsDataFacetsItemsValueListCopyWith {
  const _GetFacetsDataFacetsItemsValueListCopyWith(this._value);

  final GetFacetsDataFacetsItemsValueList _value;

  @override
  GetFacetsDataFacetsItemsValueList call({Object? items, Object? totalItems}) {
    _value;
    return GetFacetsDataFacetsItemsValueList.fromTrusted(
      items: items == null
          ? _value.items
          : items as List<GetFacetsDataFacetsItemsValueListItems>,
      totalItems: totalItems == null ? _value.totalItems : totalItems as int,
    );
  }
}

class GetFacetsDataFacetsItemsValueListMockData {
  GetFacetsDataFacetsItemsValueListMockData._();

  static GetFacetsDataFacetsItemsValueList single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetFacetsDataFacetsItemsValueListMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetFacetsDataFacetsItemsValueList.fromTrusted(
      items: [
        ?GetFacetsDataFacetsItemsValueListItemsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      totalItems: seed % 97 + 372,
    );
  }

  static GetFacetsDataFacetsItemsValueList? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetsDataFacetsItemsValueList> list({int count = 10}) {
    return List<GetFacetsDataFacetsItemsValueList>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetsDataFacetsItemsValueListWireFixtures {
  GetFacetsDataFacetsItemsValueListWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetsDataFacetsItemsValueListMockData.single(seed: seed)
        .toWire();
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

final class GetFacetsDataFacetsItemsValueListItems
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetFacetsDataFacetsItemsValueListItems.fromTrusted({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.languageCode,
    required this.facet,
    required this.facetId,
    required this.name,
    required this.code,
    required List<GetFacetsDataFacetsItemsValueListItemsTranslations>
    translations,
  }) : translations =
           List<
             GetFacetsDataFacetsItemsValueListItemsTranslations
           >.unmodifiable(translations);

  final String id;

  final DateTime createdAt;

  final DateTime updatedAt;

  final LanguageCode languageCode;

  final GetFacetsDataFacetsItemsValueListItemsFacet facet;

  final String facetId;

  final String name;

  final String code;

  final List<GetFacetsDataFacetsItemsValueListItemsTranslations> translations;

  static const GetFacetsDataFacetsItemsValueListItemsLenses lenses =
      GetFacetsDataFacetsItemsValueListItemsLenses();

  static const ZorphyValueDescriptor<GetFacetsDataFacetsItemsValueListItems>
  descriptor = _GetFacetsDataFacetsItemsValueListItemsDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String languageCodePointer = '/languageCode';

  static const String facetPointer = '/facet';

  static const String facetIdPointer = '/facetId';

  static const String namePointer = '/name';

  static const String codePointer = '/code';

  static const String translationsPointer = '/translations';

  GetFacetsDataFacetsItemsValueListItemsCopyWith get copyWith =>
      _GetFacetsDataFacetsItemsValueListItemsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetsDataFacetsItemsValueListItems &&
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
      'GetFacetsDataFacetsItemsValueListItems(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, languageCode: ${languageCode}, facet: ${facet}, facetId: ${facetId}, name: ${name}, code: ${code}, translations: ${translations})';

  static ZorphyBoundaryResult<GetFacetsDataFacetsItemsValueListItems> fromWire(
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
      return BoundaryErr<GetFacetsDataFacetsItemsValueListItems>(
        targetType: 'GetFacetsDataFacetsItemsValueListItems',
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
    GetFacetsDataFacetsItemsValueListItemsFacet? _facet;
    final map_facet = _boundaryObject(raw_facet, facetPointer, violations);
    if (map_facet != null) {
      GetFacetsDataFacetsItemsValueListItemsFacet.fromWire(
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
    List<GetFacetsDataFacetsItemsValueListItemsTranslations>? _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations =
          <GetFacetsDataFacetsItemsValueListItemsTranslations>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          GetFacetsDataFacetsItemsValueListItemsTranslations.fromWire(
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
      return BoundaryErr<GetFacetsDataFacetsItemsValueListItems>(
        targetType: 'GetFacetsDataFacetsItemsValueListItems',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetsDataFacetsItemsValueListItems>(
      GetFacetsDataFacetsItemsValueListItems.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetsDataFacetsItemsValueListItems',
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

  static ZorphyBoundaryResult<GetFacetsDataFacetsItemsValueListItems> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetFacetsDataFacetsItemsValueListItems.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetsDataFacetsItemsValueListItems].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetsDataFacetsItemsValueListItems, Object?>?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/facet/')) {
        final nested = GetFacetsDataFacetsItemsValueListItemsFacet.resolvePath(
          remainder,
        );
        if (nested == null) return null;
        return ZorphyLens<
              GetFacetsDataFacetsItemsValueListItems,
              GetFacetsDataFacetsItemsValueListItemsFacet
            >(
              path: facetPointer,
              get: (root) => root.facet,
              set: (root, value) => root.copyWith(facet: value),
            )
            .then(nested);
      }
    }
    return switch (pointer) {
      idPointer => ZorphyLens<GetFacetsDataFacetsItemsValueListItems, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      createdAtPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueListItems, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueListItems, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      languageCodePointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueListItems, Object?>(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      facetPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueListItems, Object?>(
          path: facetPointer,
          get: (root) => root.facet,
          set: (root, value) => root.copyWith(
            facet: value as GetFacetsDataFacetsItemsValueListItemsFacet,
          ),
        ),
      facetIdPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueListItems, Object?>(
          path: facetIdPointer,
          get: (root) => root.facetId,
          set: (root, value) => root.copyWith(facetId: value as String),
        ),
      namePointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueListItems, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      codePointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueListItems, Object?>(
          path: codePointer,
          get: (root) => root.code,
          set: (root, value) => root.copyWith(code: value as String),
        ),
      translationsPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueListItems, Object?>(
          path: translationsPointer,
          get: (root) => root.translations,
          set: (root, value) => root.copyWith(
            translations:
                value
                    as List<GetFacetsDataFacetsItemsValueListItemsTranslations>,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class GetFacetsDataFacetsItemsValueListItemsCopyWith {
  GetFacetsDataFacetsItemsValueListItems call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    LanguageCode? languageCode,
    GetFacetsDataFacetsItemsValueListItemsFacet? facet,
    String? facetId,
    String? name,
    String? code,
    List<GetFacetsDataFacetsItemsValueListItemsTranslations>? translations,
  });
}

final class _GetFacetsDataFacetsItemsValueListItemsCopyWith
    implements GetFacetsDataFacetsItemsValueListItemsCopyWith {
  const _GetFacetsDataFacetsItemsValueListItemsCopyWith(this._value);

  final GetFacetsDataFacetsItemsValueListItems _value;

  @override
  GetFacetsDataFacetsItemsValueListItems call({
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
    return GetFacetsDataFacetsItemsValueListItems.fromTrusted(
      id: id == null ? _value.id : id as String,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      facet: facet == null
          ? _value.facet
          : facet as GetFacetsDataFacetsItemsValueListItemsFacet,
      facetId: facetId == null ? _value.facetId : facetId as String,
      name: name == null ? _value.name : name as String,
      code: code == null ? _value.code : code as String,
      translations: translations == null
          ? _value.translations
          : translations
                as List<GetFacetsDataFacetsItemsValueListItemsTranslations>,
    );
  }
}

class GetFacetsDataFacetsItemsValueListItemsMockData {
  GetFacetsDataFacetsItemsValueListItemsMockData._();

  static GetFacetsDataFacetsItemsValueListItems single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetFacetsDataFacetsItemsValueListItemsMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetFacetsDataFacetsItemsValueListItems.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      facet: GetFacetsDataFacetsItemsValueListItemsFacetMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      facetId: 'facetid-${seed}',
      name: 'name-${seed}',
      code: 'code-${seed}',
      translations: [
        ?GetFacetsDataFacetsItemsValueListItemsTranslationsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetFacetsDataFacetsItemsValueListItems? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetsDataFacetsItemsValueListItems> list({int count = 10}) {
    return List<GetFacetsDataFacetsItemsValueListItems>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetsDataFacetsItemsValueListItemsWireFixtures {
  GetFacetsDataFacetsItemsValueListItemsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetsDataFacetsItemsValueListItemsMockData.single(seed: seed)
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

final class GetFacetsDataFacetsItemsValueListItemsFacet
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetFacetsDataFacetsItemsValueListItemsFacet.fromTrusted({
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

  static const GetFacetsDataFacetsItemsValueListItemsFacetLenses lenses =
      GetFacetsDataFacetsItemsValueListItemsFacetLenses();

  static const ZorphyValueDescriptor<
    GetFacetsDataFacetsItemsValueListItemsFacet
  >
  descriptor = _GetFacetsDataFacetsItemsValueListItemsFacetDescriptor._();

  static const String idPointer = '/id';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String languageCodePointer = '/languageCode';

  static const String codePointer = '/code';

  static const String namePointer = '/name';

  GetFacetsDataFacetsItemsValueListItemsFacetCopyWith get copyWith =>
      _GetFacetsDataFacetsItemsValueListItemsFacetCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetsDataFacetsItemsValueListItemsFacet &&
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
      'GetFacetsDataFacetsItemsValueListItemsFacet(id: ${id}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, languageCode: ${languageCode}, code: ${code}, name: ${name})';

  static ZorphyBoundaryResult<GetFacetsDataFacetsItemsValueListItemsFacet>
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
      return BoundaryErr<GetFacetsDataFacetsItemsValueListItemsFacet>(
        targetType: 'GetFacetsDataFacetsItemsValueListItemsFacet',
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
      return BoundaryErr<GetFacetsDataFacetsItemsValueListItemsFacet>(
        targetType: 'GetFacetsDataFacetsItemsValueListItemsFacet',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetsDataFacetsItemsValueListItemsFacet>(
      GetFacetsDataFacetsItemsValueListItemsFacet.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetsDataFacetsItemsValueListItemsFacet',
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

  static ZorphyBoundaryResult<GetFacetsDataFacetsItemsValueListItemsFacet>
  fromJson(Map<String, dynamic> json) {
    return GetFacetsDataFacetsItemsValueListItemsFacet.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetsDataFacetsItemsValueListItemsFacet].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetsDataFacetsItemsValueListItemsFacet, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueListItemsFacet, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueListItemsFacet, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueListItemsFacet, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      languageCodePointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueListItemsFacet, Object?>(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      codePointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueListItemsFacet, Object?>(
          path: codePointer,
          get: (root) => root.code,
          set: (root, value) => root.copyWith(code: value as String),
        ),
      namePointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueListItemsFacet, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class GetFacetsDataFacetsItemsValueListItemsFacetCopyWith {
  GetFacetsDataFacetsItemsValueListItemsFacet call({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    LanguageCode? languageCode,
    String? code,
    String? name,
  });
}

final class _GetFacetsDataFacetsItemsValueListItemsFacetCopyWith
    implements GetFacetsDataFacetsItemsValueListItemsFacetCopyWith {
  const _GetFacetsDataFacetsItemsValueListItemsFacetCopyWith(this._value);

  final GetFacetsDataFacetsItemsValueListItemsFacet _value;

  @override
  GetFacetsDataFacetsItemsValueListItemsFacet call({
    Object? id,
    Object? createdAt,
    Object? updatedAt,
    Object? languageCode,
    Object? code,
    Object? name,
  }) {
    _value;
    return GetFacetsDataFacetsItemsValueListItemsFacet.fromTrusted(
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

class GetFacetsDataFacetsItemsValueListItemsFacetMockData {
  GetFacetsDataFacetsItemsValueListItemsFacetMockData._();

  static GetFacetsDataFacetsItemsValueListItemsFacet single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetFacetsDataFacetsItemsValueListItemsFacet.fromTrusted(
      id: 'id-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      code: 'code-${seed}',
      name: 'name-${seed}',
    );
  }

  static GetFacetsDataFacetsItemsValueListItemsFacet? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetsDataFacetsItemsValueListItemsFacet> list({
    int count = 10,
  }) {
    return List<GetFacetsDataFacetsItemsValueListItemsFacet>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetsDataFacetsItemsValueListItemsFacetWireFixtures {
  GetFacetsDataFacetsItemsValueListItemsFacetWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetsDataFacetsItemsValueListItemsFacetMockData.single(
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

final class GetFacetsDataFacetsItemsValueListItemsTranslations
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetFacetsDataFacetsItemsValueListItemsTranslations.fromTrusted({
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

  static const GetFacetsDataFacetsItemsValueListItemsTranslationsLenses lenses =
      GetFacetsDataFacetsItemsValueListItemsTranslationsLenses();

  static const ZorphyValueDescriptor<
    GetFacetsDataFacetsItemsValueListItemsTranslations
  >
  descriptor =
      _GetFacetsDataFacetsItemsValueListItemsTranslationsDescriptor._();

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  GetFacetsDataFacetsItemsValueListItemsTranslationsCopyWith get copyWith =>
      _GetFacetsDataFacetsItemsValueListItemsTranslationsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetsDataFacetsItemsValueListItemsTranslations &&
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
      'GetFacetsDataFacetsItemsValueListItemsTranslations(id: ${id}, languageCode: ${languageCode}, name: ${name}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<
    GetFacetsDataFacetsItemsValueListItemsTranslations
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
      return BoundaryErr<GetFacetsDataFacetsItemsValueListItemsTranslations>(
        targetType: 'GetFacetsDataFacetsItemsValueListItemsTranslations',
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
      return BoundaryErr<GetFacetsDataFacetsItemsValueListItemsTranslations>(
        targetType: 'GetFacetsDataFacetsItemsValueListItemsTranslations',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetsDataFacetsItemsValueListItemsTranslations>(
      GetFacetsDataFacetsItemsValueListItemsTranslations.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetsDataFacetsItemsValueListItemsTranslations',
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
    GetFacetsDataFacetsItemsValueListItemsTranslations
  >
  fromJson(Map<String, dynamic> json) {
    return GetFacetsDataFacetsItemsValueListItemsTranslations.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetsDataFacetsItemsValueListItemsTranslations].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    GetFacetsDataFacetsItemsValueListItemsTranslations,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueListItemsTranslations, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      languageCodePointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueListItemsTranslations, Object?>(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      namePointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueListItemsTranslations, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      createdAtPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueListItemsTranslations, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsValueListItemsTranslations, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      _ => null,
    };
  }
}

abstract interface class GetFacetsDataFacetsItemsValueListItemsTranslationsCopyWith {
  GetFacetsDataFacetsItemsValueListItemsTranslations call({
    String? id,
    LanguageCode? languageCode,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _GetFacetsDataFacetsItemsValueListItemsTranslationsCopyWith
    implements GetFacetsDataFacetsItemsValueListItemsTranslationsCopyWith {
  const _GetFacetsDataFacetsItemsValueListItemsTranslationsCopyWith(
    this._value,
  );

  final GetFacetsDataFacetsItemsValueListItemsTranslations _value;

  @override
  GetFacetsDataFacetsItemsValueListItemsTranslations call({
    Object? id,
    Object? languageCode,
    Object? name,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return GetFacetsDataFacetsItemsValueListItemsTranslations.fromTrusted(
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

class GetFacetsDataFacetsItemsValueListItemsTranslationsMockData {
  GetFacetsDataFacetsItemsValueListItemsTranslationsMockData._();

  static GetFacetsDataFacetsItemsValueListItemsTranslations single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetFacetsDataFacetsItemsValueListItemsTranslations.fromTrusted(
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static GetFacetsDataFacetsItemsValueListItemsTranslations? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetsDataFacetsItemsValueListItemsTranslations> list({
    int count = 10,
  }) {
    return List<GetFacetsDataFacetsItemsValueListItemsTranslations>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetsDataFacetsItemsValueListItemsTranslationsWireFixtures {
  GetFacetsDataFacetsItemsValueListItemsTranslationsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetsDataFacetsItemsValueListItemsTranslationsMockData.single(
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

final class GetFacetsDataFacetsItemsTranslations
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetFacetsDataFacetsItemsTranslations.fromTrusted({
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

  static const GetFacetsDataFacetsItemsTranslationsLenses lenses =
      GetFacetsDataFacetsItemsTranslationsLenses();

  static const ZorphyValueDescriptor<GetFacetsDataFacetsItemsTranslations>
  descriptor = _GetFacetsDataFacetsItemsTranslationsDescriptor._();

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  GetFacetsDataFacetsItemsTranslationsCopyWith get copyWith =>
      _GetFacetsDataFacetsItemsTranslationsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetFacetsDataFacetsItemsTranslations &&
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
      'GetFacetsDataFacetsItemsTranslations(id: ${id}, languageCode: ${languageCode}, name: ${name}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<GetFacetsDataFacetsItemsTranslations> fromWire(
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
      return BoundaryErr<GetFacetsDataFacetsItemsTranslations>(
        targetType: 'GetFacetsDataFacetsItemsTranslations',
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
      return BoundaryErr<GetFacetsDataFacetsItemsTranslations>(
        targetType: 'GetFacetsDataFacetsItemsTranslations',
        violations: violations,
      );
    }
    return BoundaryOk<GetFacetsDataFacetsItemsTranslations>(
      GetFacetsDataFacetsItemsTranslations.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetFacetsDataFacetsItemsTranslations',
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

  static ZorphyBoundaryResult<GetFacetsDataFacetsItemsTranslations> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetFacetsDataFacetsItemsTranslations.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetFacetsDataFacetsItemsTranslations].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetFacetsDataFacetsItemsTranslations, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      idPointer => ZorphyLens<GetFacetsDataFacetsItemsTranslations, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      languageCodePointer =>
        ZorphyLens<GetFacetsDataFacetsItemsTranslations, Object?>(
          path: languageCodePointer,
          get: (root) => root.languageCode,
          set: (root, value) =>
              root.copyWith(languageCode: value as LanguageCode),
        ),
      namePointer => ZorphyLens<GetFacetsDataFacetsItemsTranslations, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      createdAtPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsTranslations, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetFacetsDataFacetsItemsTranslations, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      _ => null,
    };
  }
}

abstract interface class GetFacetsDataFacetsItemsTranslationsCopyWith {
  GetFacetsDataFacetsItemsTranslations call({
    String? id,
    LanguageCode? languageCode,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _GetFacetsDataFacetsItemsTranslationsCopyWith
    implements GetFacetsDataFacetsItemsTranslationsCopyWith {
  const _GetFacetsDataFacetsItemsTranslationsCopyWith(this._value);

  final GetFacetsDataFacetsItemsTranslations _value;

  @override
  GetFacetsDataFacetsItemsTranslations call({
    Object? id,
    Object? languageCode,
    Object? name,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return GetFacetsDataFacetsItemsTranslations.fromTrusted(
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

class GetFacetsDataFacetsItemsTranslationsMockData {
  GetFacetsDataFacetsItemsTranslationsMockData._();

  static GetFacetsDataFacetsItemsTranslations single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetFacetsDataFacetsItemsTranslations.fromTrusted(
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static GetFacetsDataFacetsItemsTranslations? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetFacetsDataFacetsItemsTranslations> list({int count = 10}) {
    return List<GetFacetsDataFacetsItemsTranslations>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetFacetsDataFacetsItemsTranslationsWireFixtures {
  GetFacetsDataFacetsItemsTranslationsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetFacetsDataFacetsItemsTranslationsMockData.single(seed: seed)
        .toWire();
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

/// Typed lenses over [GetFacetsVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetsVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetsVariablesLenses {
  const GetFacetsVariablesLenses();

  ZorphyLens<GetFacetsVariables, FacetListOptions?> get options =>
      const ZorphyLens<GetFacetsVariables, FacetListOptions?>(
        path: GetFacetsVariables.optionsPointer,
        get: _getOptions,
        set: _setOptions,
      );

  static FacetListOptions? _getOptions(GetFacetsVariables root) => root.options;

  static GetFacetsVariables _setOptions(
    GetFacetsVariables root,
    FacetListOptions? value,
  ) => root.copyWith(options: value);
}

/// Typed lenses over [GetFacetsData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetsData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetsDataLenses {
  const GetFacetsDataLenses();

  ZorphyLens<GetFacetsData, GetFacetsDataFacets> get facets =>
      const ZorphyLens<GetFacetsData, GetFacetsDataFacets>(
        path: GetFacetsData.facetsPointer,
        get: _getFacets,
        set: _setFacets,
      );

  static GetFacetsDataFacets _getFacets(GetFacetsData root) => root.facets;

  static GetFacetsData _setFacets(
    GetFacetsData root,
    GetFacetsDataFacets value,
  ) => root.copyWith(facets: value);
}

/// Typed lenses over [GetFacetsDataFacets] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetsDataFacets.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetsDataFacetsLenses {
  const GetFacetsDataFacetsLenses();

  ZorphyLens<GetFacetsDataFacets, List<GetFacetsDataFacetsItems>> get items =>
      const ZorphyLens<GetFacetsDataFacets, List<GetFacetsDataFacetsItems>>(
        path: GetFacetsDataFacets.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static List<GetFacetsDataFacetsItems> _getItems(GetFacetsDataFacets root) =>
      root.items;

  static GetFacetsDataFacets _setItems(
    GetFacetsDataFacets root,
    List<GetFacetsDataFacetsItems> value,
  ) => root.copyWith(items: value);

  ZorphyLens<GetFacetsDataFacets, int> get totalItems =>
      const ZorphyLens<GetFacetsDataFacets, int>(
        path: GetFacetsDataFacets.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static int _getTotalItems(GetFacetsDataFacets root) => root.totalItems;

  static GetFacetsDataFacets _setTotalItems(
    GetFacetsDataFacets root,
    int value,
  ) => root.copyWith(totalItems: value);
}

/// Typed lenses over [GetFacetsDataFacetsItems] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetsDataFacetsItems.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetsDataFacetsItemsLenses {
  const GetFacetsDataFacetsItemsLenses();

  ZorphyLens<GetFacetsDataFacetsItems, String> get id =>
      const ZorphyLens<GetFacetsDataFacetsItems, String>(
        path: GetFacetsDataFacetsItems.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetFacetsDataFacetsItems root) => root.id;

  static GetFacetsDataFacetsItems _setId(
    GetFacetsDataFacetsItems root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetFacetsDataFacetsItems, DateTime> get createdAt =>
      const ZorphyLens<GetFacetsDataFacetsItems, DateTime>(
        path: GetFacetsDataFacetsItems.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(GetFacetsDataFacetsItems root) =>
      root.createdAt;

  static GetFacetsDataFacetsItems _setCreatedAt(
    GetFacetsDataFacetsItems root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetFacetsDataFacetsItems, DateTime> get updatedAt =>
      const ZorphyLens<GetFacetsDataFacetsItems, DateTime>(
        path: GetFacetsDataFacetsItems.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(GetFacetsDataFacetsItems root) =>
      root.updatedAt;

  static GetFacetsDataFacetsItems _setUpdatedAt(
    GetFacetsDataFacetsItems root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetFacetsDataFacetsItems, LanguageCode> get languageCode =>
      const ZorphyLens<GetFacetsDataFacetsItems, LanguageCode>(
        path: GetFacetsDataFacetsItems.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(GetFacetsDataFacetsItems root) =>
      root.languageCode;

  static GetFacetsDataFacetsItems _setLanguageCode(
    GetFacetsDataFacetsItems root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<GetFacetsDataFacetsItems, String> get code =>
      const ZorphyLens<GetFacetsDataFacetsItems, String>(
        path: GetFacetsDataFacetsItems.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetFacetsDataFacetsItems root) => root.code;

  static GetFacetsDataFacetsItems _setCode(
    GetFacetsDataFacetsItems root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<GetFacetsDataFacetsItems, String> get name =>
      const ZorphyLens<GetFacetsDataFacetsItems, String>(
        path: GetFacetsDataFacetsItems.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetFacetsDataFacetsItems root) => root.name;

  static GetFacetsDataFacetsItems _setName(
    GetFacetsDataFacetsItems root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetFacetsDataFacetsItems, List<GetFacetsDataFacetsItemsValues>>
  get values =>
      const ZorphyLens<
        GetFacetsDataFacetsItems,
        List<GetFacetsDataFacetsItemsValues>
      >(
        path: GetFacetsDataFacetsItems.valuesPointer,
        get: _getValues,
        set: _setValues,
      );

  static List<GetFacetsDataFacetsItemsValues> _getValues(
    GetFacetsDataFacetsItems root,
  ) => root.values;

  static GetFacetsDataFacetsItems _setValues(
    GetFacetsDataFacetsItems root,
    List<GetFacetsDataFacetsItemsValues> value,
  ) => root.copyWith(values: value);

  ZorphyLens<GetFacetsDataFacetsItems, GetFacetsDataFacetsItemsValueList?>
  get valueList =>
      const ZorphyLens<
        GetFacetsDataFacetsItems,
        GetFacetsDataFacetsItemsValueList?
      >(
        path: GetFacetsDataFacetsItems.valueListPointer,
        get: _getValueList,
        set: _setValueList,
      );

  static GetFacetsDataFacetsItemsValueList? _getValueList(
    GetFacetsDataFacetsItems root,
  ) => root.valueList;

  static GetFacetsDataFacetsItems _setValueList(
    GetFacetsDataFacetsItems root,
    GetFacetsDataFacetsItemsValueList? value,
  ) => root.copyWith(valueList: value);

  ZorphyLens<
    GetFacetsDataFacetsItems,
    List<GetFacetsDataFacetsItemsTranslations>
  >
  get translations =>
      const ZorphyLens<
        GetFacetsDataFacetsItems,
        List<GetFacetsDataFacetsItemsTranslations>
      >(
        path: GetFacetsDataFacetsItems.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<GetFacetsDataFacetsItemsTranslations> _getTranslations(
    GetFacetsDataFacetsItems root,
  ) => root.translations;

  static GetFacetsDataFacetsItems _setTranslations(
    GetFacetsDataFacetsItems root,
    List<GetFacetsDataFacetsItemsTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed lenses over [GetFacetsDataFacetsItemsValues] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetsDataFacetsItemsValues.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetsDataFacetsItemsValuesLenses {
  const GetFacetsDataFacetsItemsValuesLenses();

  ZorphyLens<GetFacetsDataFacetsItemsValues, String> get id =>
      const ZorphyLens<GetFacetsDataFacetsItemsValues, String>(
        path: GetFacetsDataFacetsItemsValues.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetFacetsDataFacetsItemsValues root) => root.id;

  static GetFacetsDataFacetsItemsValues _setId(
    GetFacetsDataFacetsItemsValues root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetFacetsDataFacetsItemsValues, DateTime> get createdAt =>
      const ZorphyLens<GetFacetsDataFacetsItemsValues, DateTime>(
        path: GetFacetsDataFacetsItemsValues.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(GetFacetsDataFacetsItemsValues root) =>
      root.createdAt;

  static GetFacetsDataFacetsItemsValues _setCreatedAt(
    GetFacetsDataFacetsItemsValues root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetFacetsDataFacetsItemsValues, DateTime> get updatedAt =>
      const ZorphyLens<GetFacetsDataFacetsItemsValues, DateTime>(
        path: GetFacetsDataFacetsItemsValues.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(GetFacetsDataFacetsItemsValues root) =>
      root.updatedAt;

  static GetFacetsDataFacetsItemsValues _setUpdatedAt(
    GetFacetsDataFacetsItemsValues root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetFacetsDataFacetsItemsValues, LanguageCode> get languageCode =>
      const ZorphyLens<GetFacetsDataFacetsItemsValues, LanguageCode>(
        path: GetFacetsDataFacetsItemsValues.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(GetFacetsDataFacetsItemsValues root) =>
      root.languageCode;

  static GetFacetsDataFacetsItemsValues _setLanguageCode(
    GetFacetsDataFacetsItemsValues root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<
    GetFacetsDataFacetsItemsValues,
    GetFacetsDataFacetsItemsValuesFacet
  >
  get facet =>
      const ZorphyLens<
        GetFacetsDataFacetsItemsValues,
        GetFacetsDataFacetsItemsValuesFacet
      >(
        path: GetFacetsDataFacetsItemsValues.facetPointer,
        get: _getFacet,
        set: _setFacet,
      );

  static GetFacetsDataFacetsItemsValuesFacet _getFacet(
    GetFacetsDataFacetsItemsValues root,
  ) => root.facet;

  static GetFacetsDataFacetsItemsValues _setFacet(
    GetFacetsDataFacetsItemsValues root,
    GetFacetsDataFacetsItemsValuesFacet value,
  ) => root.copyWith(facet: value);

  ZorphyLens<GetFacetsDataFacetsItemsValues, String> get facetId =>
      const ZorphyLens<GetFacetsDataFacetsItemsValues, String>(
        path: GetFacetsDataFacetsItemsValues.facetIdPointer,
        get: _getFacetId,
        set: _setFacetId,
      );

  static String _getFacetId(GetFacetsDataFacetsItemsValues root) =>
      root.facetId;

  static GetFacetsDataFacetsItemsValues _setFacetId(
    GetFacetsDataFacetsItemsValues root,
    String value,
  ) => root.copyWith(facetId: value);

  ZorphyLens<GetFacetsDataFacetsItemsValues, String> get name =>
      const ZorphyLens<GetFacetsDataFacetsItemsValues, String>(
        path: GetFacetsDataFacetsItemsValues.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetFacetsDataFacetsItemsValues root) => root.name;

  static GetFacetsDataFacetsItemsValues _setName(
    GetFacetsDataFacetsItemsValues root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetFacetsDataFacetsItemsValues, String> get code =>
      const ZorphyLens<GetFacetsDataFacetsItemsValues, String>(
        path: GetFacetsDataFacetsItemsValues.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetFacetsDataFacetsItemsValues root) => root.code;

  static GetFacetsDataFacetsItemsValues _setCode(
    GetFacetsDataFacetsItemsValues root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<
    GetFacetsDataFacetsItemsValues,
    List<GetFacetsDataFacetsItemsValuesTranslations>
  >
  get translations =>
      const ZorphyLens<
        GetFacetsDataFacetsItemsValues,
        List<GetFacetsDataFacetsItemsValuesTranslations>
      >(
        path: GetFacetsDataFacetsItemsValues.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<GetFacetsDataFacetsItemsValuesTranslations> _getTranslations(
    GetFacetsDataFacetsItemsValues root,
  ) => root.translations;

  static GetFacetsDataFacetsItemsValues _setTranslations(
    GetFacetsDataFacetsItemsValues root,
    List<GetFacetsDataFacetsItemsValuesTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed lenses over [GetFacetsDataFacetsItemsValuesFacet] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetsDataFacetsItemsValuesFacet.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetsDataFacetsItemsValuesFacetLenses {
  const GetFacetsDataFacetsItemsValuesFacetLenses();

  ZorphyLens<GetFacetsDataFacetsItemsValuesFacet, String> get id =>
      const ZorphyLens<GetFacetsDataFacetsItemsValuesFacet, String>(
        path: GetFacetsDataFacetsItemsValuesFacet.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetFacetsDataFacetsItemsValuesFacet root) => root.id;

  static GetFacetsDataFacetsItemsValuesFacet _setId(
    GetFacetsDataFacetsItemsValuesFacet root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetFacetsDataFacetsItemsValuesFacet, DateTime> get createdAt =>
      const ZorphyLens<GetFacetsDataFacetsItemsValuesFacet, DateTime>(
        path: GetFacetsDataFacetsItemsValuesFacet.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(GetFacetsDataFacetsItemsValuesFacet root) =>
      root.createdAt;

  static GetFacetsDataFacetsItemsValuesFacet _setCreatedAt(
    GetFacetsDataFacetsItemsValuesFacet root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetFacetsDataFacetsItemsValuesFacet, DateTime> get updatedAt =>
      const ZorphyLens<GetFacetsDataFacetsItemsValuesFacet, DateTime>(
        path: GetFacetsDataFacetsItemsValuesFacet.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(GetFacetsDataFacetsItemsValuesFacet root) =>
      root.updatedAt;

  static GetFacetsDataFacetsItemsValuesFacet _setUpdatedAt(
    GetFacetsDataFacetsItemsValuesFacet root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetFacetsDataFacetsItemsValuesFacet, LanguageCode>
  get languageCode =>
      const ZorphyLens<GetFacetsDataFacetsItemsValuesFacet, LanguageCode>(
        path: GetFacetsDataFacetsItemsValuesFacet.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    GetFacetsDataFacetsItemsValuesFacet root,
  ) => root.languageCode;

  static GetFacetsDataFacetsItemsValuesFacet _setLanguageCode(
    GetFacetsDataFacetsItemsValuesFacet root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<GetFacetsDataFacetsItemsValuesFacet, String> get code =>
      const ZorphyLens<GetFacetsDataFacetsItemsValuesFacet, String>(
        path: GetFacetsDataFacetsItemsValuesFacet.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetFacetsDataFacetsItemsValuesFacet root) => root.code;

  static GetFacetsDataFacetsItemsValuesFacet _setCode(
    GetFacetsDataFacetsItemsValuesFacet root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<GetFacetsDataFacetsItemsValuesFacet, String> get name =>
      const ZorphyLens<GetFacetsDataFacetsItemsValuesFacet, String>(
        path: GetFacetsDataFacetsItemsValuesFacet.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetFacetsDataFacetsItemsValuesFacet root) => root.name;

  static GetFacetsDataFacetsItemsValuesFacet _setName(
    GetFacetsDataFacetsItemsValuesFacet root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed lenses over [GetFacetsDataFacetsItemsValuesTranslations] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetsDataFacetsItemsValuesTranslations.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetsDataFacetsItemsValuesTranslationsLenses {
  const GetFacetsDataFacetsItemsValuesTranslationsLenses();

  ZorphyLens<GetFacetsDataFacetsItemsValuesTranslations, String> get id =>
      const ZorphyLens<GetFacetsDataFacetsItemsValuesTranslations, String>(
        path: GetFacetsDataFacetsItemsValuesTranslations.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetFacetsDataFacetsItemsValuesTranslations root) =>
      root.id;

  static GetFacetsDataFacetsItemsValuesTranslations _setId(
    GetFacetsDataFacetsItemsValuesTranslations root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetFacetsDataFacetsItemsValuesTranslations, LanguageCode>
  get languageCode =>
      const ZorphyLens<
        GetFacetsDataFacetsItemsValuesTranslations,
        LanguageCode
      >(
        path: GetFacetsDataFacetsItemsValuesTranslations.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    GetFacetsDataFacetsItemsValuesTranslations root,
  ) => root.languageCode;

  static GetFacetsDataFacetsItemsValuesTranslations _setLanguageCode(
    GetFacetsDataFacetsItemsValuesTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<GetFacetsDataFacetsItemsValuesTranslations, String> get name =>
      const ZorphyLens<GetFacetsDataFacetsItemsValuesTranslations, String>(
        path: GetFacetsDataFacetsItemsValuesTranslations.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetFacetsDataFacetsItemsValuesTranslations root) =>
      root.name;

  static GetFacetsDataFacetsItemsValuesTranslations _setName(
    GetFacetsDataFacetsItemsValuesTranslations root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetFacetsDataFacetsItemsValuesTranslations, DateTime>
  get createdAt =>
      const ZorphyLens<GetFacetsDataFacetsItemsValuesTranslations, DateTime>(
        path: GetFacetsDataFacetsItemsValuesTranslations.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetFacetsDataFacetsItemsValuesTranslations root,
  ) => root.createdAt;

  static GetFacetsDataFacetsItemsValuesTranslations _setCreatedAt(
    GetFacetsDataFacetsItemsValuesTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetFacetsDataFacetsItemsValuesTranslations, DateTime>
  get updatedAt =>
      const ZorphyLens<GetFacetsDataFacetsItemsValuesTranslations, DateTime>(
        path: GetFacetsDataFacetsItemsValuesTranslations.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetFacetsDataFacetsItemsValuesTranslations root,
  ) => root.updatedAt;

  static GetFacetsDataFacetsItemsValuesTranslations _setUpdatedAt(
    GetFacetsDataFacetsItemsValuesTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed lenses over [GetFacetsDataFacetsItemsValueList] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetsDataFacetsItemsValueList.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetsDataFacetsItemsValueListLenses {
  const GetFacetsDataFacetsItemsValueListLenses();

  ZorphyLens<
    GetFacetsDataFacetsItemsValueList,
    List<GetFacetsDataFacetsItemsValueListItems>
  >
  get items =>
      const ZorphyLens<
        GetFacetsDataFacetsItemsValueList,
        List<GetFacetsDataFacetsItemsValueListItems>
      >(
        path: GetFacetsDataFacetsItemsValueList.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static List<GetFacetsDataFacetsItemsValueListItems> _getItems(
    GetFacetsDataFacetsItemsValueList root,
  ) => root.items;

  static GetFacetsDataFacetsItemsValueList _setItems(
    GetFacetsDataFacetsItemsValueList root,
    List<GetFacetsDataFacetsItemsValueListItems> value,
  ) => root.copyWith(items: value);

  ZorphyLens<GetFacetsDataFacetsItemsValueList, int> get totalItems =>
      const ZorphyLens<GetFacetsDataFacetsItemsValueList, int>(
        path: GetFacetsDataFacetsItemsValueList.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static int _getTotalItems(GetFacetsDataFacetsItemsValueList root) =>
      root.totalItems;

  static GetFacetsDataFacetsItemsValueList _setTotalItems(
    GetFacetsDataFacetsItemsValueList root,
    int value,
  ) => root.copyWith(totalItems: value);
}

/// Typed lenses over [GetFacetsDataFacetsItemsValueListItems] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetsDataFacetsItemsValueListItems.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetsDataFacetsItemsValueListItemsLenses {
  const GetFacetsDataFacetsItemsValueListItemsLenses();

  ZorphyLens<GetFacetsDataFacetsItemsValueListItems, String> get id =>
      const ZorphyLens<GetFacetsDataFacetsItemsValueListItems, String>(
        path: GetFacetsDataFacetsItemsValueListItems.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetFacetsDataFacetsItemsValueListItems root) => root.id;

  static GetFacetsDataFacetsItemsValueListItems _setId(
    GetFacetsDataFacetsItemsValueListItems root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetFacetsDataFacetsItemsValueListItems, DateTime> get createdAt =>
      const ZorphyLens<GetFacetsDataFacetsItemsValueListItems, DateTime>(
        path: GetFacetsDataFacetsItemsValueListItems.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(GetFacetsDataFacetsItemsValueListItems root) =>
      root.createdAt;

  static GetFacetsDataFacetsItemsValueListItems _setCreatedAt(
    GetFacetsDataFacetsItemsValueListItems root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetFacetsDataFacetsItemsValueListItems, DateTime> get updatedAt =>
      const ZorphyLens<GetFacetsDataFacetsItemsValueListItems, DateTime>(
        path: GetFacetsDataFacetsItemsValueListItems.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(GetFacetsDataFacetsItemsValueListItems root) =>
      root.updatedAt;

  static GetFacetsDataFacetsItemsValueListItems _setUpdatedAt(
    GetFacetsDataFacetsItemsValueListItems root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetFacetsDataFacetsItemsValueListItems, LanguageCode>
  get languageCode =>
      const ZorphyLens<GetFacetsDataFacetsItemsValueListItems, LanguageCode>(
        path: GetFacetsDataFacetsItemsValueListItems.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    GetFacetsDataFacetsItemsValueListItems root,
  ) => root.languageCode;

  static GetFacetsDataFacetsItemsValueListItems _setLanguageCode(
    GetFacetsDataFacetsItemsValueListItems root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<
    GetFacetsDataFacetsItemsValueListItems,
    GetFacetsDataFacetsItemsValueListItemsFacet
  >
  get facet =>
      const ZorphyLens<
        GetFacetsDataFacetsItemsValueListItems,
        GetFacetsDataFacetsItemsValueListItemsFacet
      >(
        path: GetFacetsDataFacetsItemsValueListItems.facetPointer,
        get: _getFacet,
        set: _setFacet,
      );

  static GetFacetsDataFacetsItemsValueListItemsFacet _getFacet(
    GetFacetsDataFacetsItemsValueListItems root,
  ) => root.facet;

  static GetFacetsDataFacetsItemsValueListItems _setFacet(
    GetFacetsDataFacetsItemsValueListItems root,
    GetFacetsDataFacetsItemsValueListItemsFacet value,
  ) => root.copyWith(facet: value);

  ZorphyLens<GetFacetsDataFacetsItemsValueListItems, String> get facetId =>
      const ZorphyLens<GetFacetsDataFacetsItemsValueListItems, String>(
        path: GetFacetsDataFacetsItemsValueListItems.facetIdPointer,
        get: _getFacetId,
        set: _setFacetId,
      );

  static String _getFacetId(GetFacetsDataFacetsItemsValueListItems root) =>
      root.facetId;

  static GetFacetsDataFacetsItemsValueListItems _setFacetId(
    GetFacetsDataFacetsItemsValueListItems root,
    String value,
  ) => root.copyWith(facetId: value);

  ZorphyLens<GetFacetsDataFacetsItemsValueListItems, String> get name =>
      const ZorphyLens<GetFacetsDataFacetsItemsValueListItems, String>(
        path: GetFacetsDataFacetsItemsValueListItems.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetFacetsDataFacetsItemsValueListItems root) =>
      root.name;

  static GetFacetsDataFacetsItemsValueListItems _setName(
    GetFacetsDataFacetsItemsValueListItems root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetFacetsDataFacetsItemsValueListItems, String> get code =>
      const ZorphyLens<GetFacetsDataFacetsItemsValueListItems, String>(
        path: GetFacetsDataFacetsItemsValueListItems.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetFacetsDataFacetsItemsValueListItems root) =>
      root.code;

  static GetFacetsDataFacetsItemsValueListItems _setCode(
    GetFacetsDataFacetsItemsValueListItems root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<
    GetFacetsDataFacetsItemsValueListItems,
    List<GetFacetsDataFacetsItemsValueListItemsTranslations>
  >
  get translations =>
      const ZorphyLens<
        GetFacetsDataFacetsItemsValueListItems,
        List<GetFacetsDataFacetsItemsValueListItemsTranslations>
      >(
        path: GetFacetsDataFacetsItemsValueListItems.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<GetFacetsDataFacetsItemsValueListItemsTranslations>
  _getTranslations(GetFacetsDataFacetsItemsValueListItems root) =>
      root.translations;

  static GetFacetsDataFacetsItemsValueListItems _setTranslations(
    GetFacetsDataFacetsItemsValueListItems root,
    List<GetFacetsDataFacetsItemsValueListItemsTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed lenses over [GetFacetsDataFacetsItemsValueListItemsFacet] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetsDataFacetsItemsValueListItemsFacet.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetsDataFacetsItemsValueListItemsFacetLenses {
  const GetFacetsDataFacetsItemsValueListItemsFacetLenses();

  ZorphyLens<GetFacetsDataFacetsItemsValueListItemsFacet, String> get id =>
      const ZorphyLens<GetFacetsDataFacetsItemsValueListItemsFacet, String>(
        path: GetFacetsDataFacetsItemsValueListItemsFacet.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetFacetsDataFacetsItemsValueListItemsFacet root) =>
      root.id;

  static GetFacetsDataFacetsItemsValueListItemsFacet _setId(
    GetFacetsDataFacetsItemsValueListItemsFacet root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetFacetsDataFacetsItemsValueListItemsFacet, DateTime>
  get createdAt =>
      const ZorphyLens<GetFacetsDataFacetsItemsValueListItemsFacet, DateTime>(
        path: GetFacetsDataFacetsItemsValueListItemsFacet.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetFacetsDataFacetsItemsValueListItemsFacet root,
  ) => root.createdAt;

  static GetFacetsDataFacetsItemsValueListItemsFacet _setCreatedAt(
    GetFacetsDataFacetsItemsValueListItemsFacet root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetFacetsDataFacetsItemsValueListItemsFacet, DateTime>
  get updatedAt =>
      const ZorphyLens<GetFacetsDataFacetsItemsValueListItemsFacet, DateTime>(
        path: GetFacetsDataFacetsItemsValueListItemsFacet.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetFacetsDataFacetsItemsValueListItemsFacet root,
  ) => root.updatedAt;

  static GetFacetsDataFacetsItemsValueListItemsFacet _setUpdatedAt(
    GetFacetsDataFacetsItemsValueListItemsFacet root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<GetFacetsDataFacetsItemsValueListItemsFacet, LanguageCode>
  get languageCode =>
      const ZorphyLens<
        GetFacetsDataFacetsItemsValueListItemsFacet,
        LanguageCode
      >(
        path: GetFacetsDataFacetsItemsValueListItemsFacet.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    GetFacetsDataFacetsItemsValueListItemsFacet root,
  ) => root.languageCode;

  static GetFacetsDataFacetsItemsValueListItemsFacet _setLanguageCode(
    GetFacetsDataFacetsItemsValueListItemsFacet root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<GetFacetsDataFacetsItemsValueListItemsFacet, String> get code =>
      const ZorphyLens<GetFacetsDataFacetsItemsValueListItemsFacet, String>(
        path: GetFacetsDataFacetsItemsValueListItemsFacet.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetFacetsDataFacetsItemsValueListItemsFacet root) =>
      root.code;

  static GetFacetsDataFacetsItemsValueListItemsFacet _setCode(
    GetFacetsDataFacetsItemsValueListItemsFacet root,
    String value,
  ) => root.copyWith(code: value);

  ZorphyLens<GetFacetsDataFacetsItemsValueListItemsFacet, String> get name =>
      const ZorphyLens<GetFacetsDataFacetsItemsValueListItemsFacet, String>(
        path: GetFacetsDataFacetsItemsValueListItemsFacet.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetFacetsDataFacetsItemsValueListItemsFacet root) =>
      root.name;

  static GetFacetsDataFacetsItemsValueListItemsFacet _setName(
    GetFacetsDataFacetsItemsValueListItemsFacet root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed lenses over [GetFacetsDataFacetsItemsValueListItemsTranslations] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetsDataFacetsItemsValueListItemsTranslations.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetsDataFacetsItemsValueListItemsTranslationsLenses {
  const GetFacetsDataFacetsItemsValueListItemsTranslationsLenses();

  ZorphyLens<GetFacetsDataFacetsItemsValueListItemsTranslations, String>
  get id =>
      const ZorphyLens<
        GetFacetsDataFacetsItemsValueListItemsTranslations,
        String
      >(
        path: GetFacetsDataFacetsItemsValueListItemsTranslations.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
  ) => root.id;

  static GetFacetsDataFacetsItemsValueListItemsTranslations _setId(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetFacetsDataFacetsItemsValueListItemsTranslations, LanguageCode>
  get languageCode =>
      const ZorphyLens<
        GetFacetsDataFacetsItemsValueListItemsTranslations,
        LanguageCode
      >(
        path: GetFacetsDataFacetsItemsValueListItemsTranslations
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
  ) => root.languageCode;

  static GetFacetsDataFacetsItemsValueListItemsTranslations _setLanguageCode(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<GetFacetsDataFacetsItemsValueListItemsTranslations, String>
  get name =>
      const ZorphyLens<
        GetFacetsDataFacetsItemsValueListItemsTranslations,
        String
      >(
        path: GetFacetsDataFacetsItemsValueListItemsTranslations.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
  ) => root.name;

  static GetFacetsDataFacetsItemsValueListItemsTranslations _setName(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetFacetsDataFacetsItemsValueListItemsTranslations, DateTime>
  get createdAt =>
      const ZorphyLens<
        GetFacetsDataFacetsItemsValueListItemsTranslations,
        DateTime
      >(
        path:
            GetFacetsDataFacetsItemsValueListItemsTranslations.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
  ) => root.createdAt;

  static GetFacetsDataFacetsItemsValueListItemsTranslations _setCreatedAt(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetFacetsDataFacetsItemsValueListItemsTranslations, DateTime>
  get updatedAt =>
      const ZorphyLens<
        GetFacetsDataFacetsItemsValueListItemsTranslations,
        DateTime
      >(
        path:
            GetFacetsDataFacetsItemsValueListItemsTranslations.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
  ) => root.updatedAt;

  static GetFacetsDataFacetsItemsValueListItemsTranslations _setUpdatedAt(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed lenses over [GetFacetsDataFacetsItemsTranslations] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetFacetsDataFacetsItemsTranslations.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetFacetsDataFacetsItemsTranslationsLenses {
  const GetFacetsDataFacetsItemsTranslationsLenses();

  ZorphyLens<GetFacetsDataFacetsItemsTranslations, String> get id =>
      const ZorphyLens<GetFacetsDataFacetsItemsTranslations, String>(
        path: GetFacetsDataFacetsItemsTranslations.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetFacetsDataFacetsItemsTranslations root) => root.id;

  static GetFacetsDataFacetsItemsTranslations _setId(
    GetFacetsDataFacetsItemsTranslations root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetFacetsDataFacetsItemsTranslations, LanguageCode>
  get languageCode =>
      const ZorphyLens<GetFacetsDataFacetsItemsTranslations, LanguageCode>(
        path: GetFacetsDataFacetsItemsTranslations.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(
    GetFacetsDataFacetsItemsTranslations root,
  ) => root.languageCode;

  static GetFacetsDataFacetsItemsTranslations _setLanguageCode(
    GetFacetsDataFacetsItemsTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<GetFacetsDataFacetsItemsTranslations, String> get name =>
      const ZorphyLens<GetFacetsDataFacetsItemsTranslations, String>(
        path: GetFacetsDataFacetsItemsTranslations.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetFacetsDataFacetsItemsTranslations root) =>
      root.name;

  static GetFacetsDataFacetsItemsTranslations _setName(
    GetFacetsDataFacetsItemsTranslations root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetFacetsDataFacetsItemsTranslations, DateTime> get createdAt =>
      const ZorphyLens<GetFacetsDataFacetsItemsTranslations, DateTime>(
        path: GetFacetsDataFacetsItemsTranslations.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(GetFacetsDataFacetsItemsTranslations root) =>
      root.createdAt;

  static GetFacetsDataFacetsItemsTranslations _setCreatedAt(
    GetFacetsDataFacetsItemsTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetFacetsDataFacetsItemsTranslations, DateTime> get updatedAt =>
      const ZorphyLens<GetFacetsDataFacetsItemsTranslations, DateTime>(
        path: GetFacetsDataFacetsItemsTranslations.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(GetFacetsDataFacetsItemsTranslations root) =>
      root.updatedAt;

  static GetFacetsDataFacetsItemsTranslations _setUpdatedAt(
    GetFacetsDataFacetsItemsTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [GetFacetsVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetsVariablesFields.all`.
abstract final class GetFacetsVariablesFields {
  static const ZorphyField<GetFacetsVariables, FacetListOptions?> options =
      ZorphyField<GetFacetsVariables, FacetListOptions?>(
        name: 'options',
        jsonKey: 'options',
        pointer: GetFacetsVariables.optionsPointer,
        get: _getOptions,
        set: _setOptions,
      );

  static final List<ZorphyField<GetFacetsVariables, Object?>> all =
      List.unmodifiable([options.asObject]);

  static FacetListOptions? _getOptions(GetFacetsVariables root) => root.options;

  static GetFacetsVariables _setOptions(
    GetFacetsVariables root,
    FacetListOptions? value,
  ) => root.copyWith(options: value);
}

/// Typed field descriptors over [GetFacetsData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetsDataFields.all`.
abstract final class GetFacetsDataFields {
  static const ZorphyField<GetFacetsData, GetFacetsDataFacets> facets =
      ZorphyField<GetFacetsData, GetFacetsDataFacets>(
        name: 'facets',
        jsonKey: 'facets',
        pointer: GetFacetsData.facetsPointer,
        get: _getFacets,
        set: _setFacets,
      );

  static final List<ZorphyField<GetFacetsData, Object?>> all =
      List.unmodifiable([facets.asObject]);

  static GetFacetsDataFacets _getFacets(GetFacetsData root) => root.facets;

  static GetFacetsData _setFacets(
    GetFacetsData root,
    GetFacetsDataFacets value,
  ) => root.copyWith(facets: value);
}

/// Typed field descriptors over [GetFacetsDataFacets] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetsDataFacetsFields.all`.
abstract final class GetFacetsDataFacetsFields {
  static const ZorphyField<GetFacetsDataFacets, List<GetFacetsDataFacetsItems>>
  items = ZorphyField<GetFacetsDataFacets, List<GetFacetsDataFacetsItems>>(
    name: 'items',
    jsonKey: 'items',
    pointer: GetFacetsDataFacets.itemsPointer,
    get: _getItems,
    set: _setItems,
  );

  static const ZorphyField<GetFacetsDataFacets, int> totalItems =
      ZorphyField<GetFacetsDataFacets, int>(
        name: 'totalItems',
        jsonKey: 'totalItems',
        pointer: GetFacetsDataFacets.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static final List<ZorphyField<GetFacetsDataFacets, Object?>> all =
      List.unmodifiable([items.asObject, totalItems.asObject]);

  static List<GetFacetsDataFacetsItems> _getItems(GetFacetsDataFacets root) =>
      root.items;

  static GetFacetsDataFacets _setItems(
    GetFacetsDataFacets root,
    List<GetFacetsDataFacetsItems> value,
  ) => root.copyWith(items: value);

  static int _getTotalItems(GetFacetsDataFacets root) => root.totalItems;

  static GetFacetsDataFacets _setTotalItems(
    GetFacetsDataFacets root,
    int value,
  ) => root.copyWith(totalItems: value);
}

/// Typed field descriptors over [GetFacetsDataFacetsItems] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetsDataFacetsItemsFields.all`.
abstract final class GetFacetsDataFacetsItemsFields {
  static const ZorphyField<GetFacetsDataFacetsItems, String> id =
      ZorphyField<GetFacetsDataFacetsItems, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetFacetsDataFacetsItems.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetFacetsDataFacetsItems, DateTime> createdAt =
      ZorphyField<GetFacetsDataFacetsItems, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: GetFacetsDataFacetsItems.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<GetFacetsDataFacetsItems, DateTime> updatedAt =
      ZorphyField<GetFacetsDataFacetsItems, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: GetFacetsDataFacetsItems.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<GetFacetsDataFacetsItems, LanguageCode>
  languageCode = ZorphyField<GetFacetsDataFacetsItems, LanguageCode>(
    name: 'languageCode',
    jsonKey: 'languageCode',
    pointer: GetFacetsDataFacetsItems.languageCodePointer,
    get: _getLanguageCode,
    set: _setLanguageCode,
  );

  static const ZorphyField<GetFacetsDataFacetsItems, String> code =
      ZorphyField<GetFacetsDataFacetsItems, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: GetFacetsDataFacetsItems.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<GetFacetsDataFacetsItems, String> name =
      ZorphyField<GetFacetsDataFacetsItems, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: GetFacetsDataFacetsItems.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<
    GetFacetsDataFacetsItems,
    List<GetFacetsDataFacetsItemsValues>
  >
  values =
      ZorphyField<
        GetFacetsDataFacetsItems,
        List<GetFacetsDataFacetsItemsValues>
      >(
        name: 'values',
        jsonKey: 'values',
        pointer: GetFacetsDataFacetsItems.valuesPointer,
        get: _getValues,
        set: _setValues,
      );

  static const ZorphyField<
    GetFacetsDataFacetsItems,
    GetFacetsDataFacetsItemsValueList?
  >
  valueList =
      ZorphyField<GetFacetsDataFacetsItems, GetFacetsDataFacetsItemsValueList?>(
        name: 'valueList',
        jsonKey: 'valueList',
        pointer: GetFacetsDataFacetsItems.valueListPointer,
        get: _getValueList,
        set: _setValueList,
      );

  static const ZorphyField<
    GetFacetsDataFacetsItems,
    List<GetFacetsDataFacetsItemsTranslations>
  >
  translations =
      ZorphyField<
        GetFacetsDataFacetsItems,
        List<GetFacetsDataFacetsItemsTranslations>
      >(
        name: 'translations',
        jsonKey: 'translations',
        pointer: GetFacetsDataFacetsItems.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static final List<ZorphyField<GetFacetsDataFacetsItems, Object?>> all =
      List.unmodifiable([
        id.asObject,
        createdAt.asObject,
        updatedAt.asObject,
        languageCode.asObject,
        code.asObject,
        name.asObject,
        values.asObject,
        valueList.asObject,
        translations.asObject,
      ]);

  static String _getId(GetFacetsDataFacetsItems root) => root.id;

  static GetFacetsDataFacetsItems _setId(
    GetFacetsDataFacetsItems root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(GetFacetsDataFacetsItems root) =>
      root.createdAt;

  static GetFacetsDataFacetsItems _setCreatedAt(
    GetFacetsDataFacetsItems root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(GetFacetsDataFacetsItems root) =>
      root.updatedAt;

  static GetFacetsDataFacetsItems _setUpdatedAt(
    GetFacetsDataFacetsItems root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static LanguageCode _getLanguageCode(GetFacetsDataFacetsItems root) =>
      root.languageCode;

  static GetFacetsDataFacetsItems _setLanguageCode(
    GetFacetsDataFacetsItems root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getCode(GetFacetsDataFacetsItems root) => root.code;

  static GetFacetsDataFacetsItems _setCode(
    GetFacetsDataFacetsItems root,
    String value,
  ) => root.copyWith(code: value);

  static String _getName(GetFacetsDataFacetsItems root) => root.name;

  static GetFacetsDataFacetsItems _setName(
    GetFacetsDataFacetsItems root,
    String value,
  ) => root.copyWith(name: value);

  static List<GetFacetsDataFacetsItemsValues> _getValues(
    GetFacetsDataFacetsItems root,
  ) => root.values;

  static GetFacetsDataFacetsItems _setValues(
    GetFacetsDataFacetsItems root,
    List<GetFacetsDataFacetsItemsValues> value,
  ) => root.copyWith(values: value);

  static GetFacetsDataFacetsItemsValueList? _getValueList(
    GetFacetsDataFacetsItems root,
  ) => root.valueList;

  static GetFacetsDataFacetsItems _setValueList(
    GetFacetsDataFacetsItems root,
    GetFacetsDataFacetsItemsValueList? value,
  ) => root.copyWith(valueList: value);

  static List<GetFacetsDataFacetsItemsTranslations> _getTranslations(
    GetFacetsDataFacetsItems root,
  ) => root.translations;

  static GetFacetsDataFacetsItems _setTranslations(
    GetFacetsDataFacetsItems root,
    List<GetFacetsDataFacetsItemsTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed field descriptors over [GetFacetsDataFacetsItemsValues] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetsDataFacetsItemsValuesFields.all`.
abstract final class GetFacetsDataFacetsItemsValuesFields {
  static const ZorphyField<GetFacetsDataFacetsItemsValues, String> id =
      ZorphyField<GetFacetsDataFacetsItemsValues, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetFacetsDataFacetsItemsValues.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetFacetsDataFacetsItemsValues, DateTime> createdAt =
      ZorphyField<GetFacetsDataFacetsItemsValues, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: GetFacetsDataFacetsItemsValues.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<GetFacetsDataFacetsItemsValues, DateTime> updatedAt =
      ZorphyField<GetFacetsDataFacetsItemsValues, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: GetFacetsDataFacetsItemsValues.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<GetFacetsDataFacetsItemsValues, LanguageCode>
  languageCode = ZorphyField<GetFacetsDataFacetsItemsValues, LanguageCode>(
    name: 'languageCode',
    jsonKey: 'languageCode',
    pointer: GetFacetsDataFacetsItemsValues.languageCodePointer,
    get: _getLanguageCode,
    set: _setLanguageCode,
  );

  static const ZorphyField<
    GetFacetsDataFacetsItemsValues,
    GetFacetsDataFacetsItemsValuesFacet
  >
  facet =
      ZorphyField<
        GetFacetsDataFacetsItemsValues,
        GetFacetsDataFacetsItemsValuesFacet
      >(
        name: 'facet',
        jsonKey: 'facet',
        pointer: GetFacetsDataFacetsItemsValues.facetPointer,
        get: _getFacet,
        set: _setFacet,
      );

  static const ZorphyField<GetFacetsDataFacetsItemsValues, String> facetId =
      ZorphyField<GetFacetsDataFacetsItemsValues, String>(
        name: 'facetId',
        jsonKey: 'facetId',
        pointer: GetFacetsDataFacetsItemsValues.facetIdPointer,
        get: _getFacetId,
        set: _setFacetId,
      );

  static const ZorphyField<GetFacetsDataFacetsItemsValues, String> name =
      ZorphyField<GetFacetsDataFacetsItemsValues, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: GetFacetsDataFacetsItemsValues.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<GetFacetsDataFacetsItemsValues, String> code =
      ZorphyField<GetFacetsDataFacetsItemsValues, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: GetFacetsDataFacetsItemsValues.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<
    GetFacetsDataFacetsItemsValues,
    List<GetFacetsDataFacetsItemsValuesTranslations>
  >
  translations =
      ZorphyField<
        GetFacetsDataFacetsItemsValues,
        List<GetFacetsDataFacetsItemsValuesTranslations>
      >(
        name: 'translations',
        jsonKey: 'translations',
        pointer: GetFacetsDataFacetsItemsValues.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static final List<ZorphyField<GetFacetsDataFacetsItemsValues, Object?>> all =
      List.unmodifiable([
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

  static String _getId(GetFacetsDataFacetsItemsValues root) => root.id;

  static GetFacetsDataFacetsItemsValues _setId(
    GetFacetsDataFacetsItemsValues root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(GetFacetsDataFacetsItemsValues root) =>
      root.createdAt;

  static GetFacetsDataFacetsItemsValues _setCreatedAt(
    GetFacetsDataFacetsItemsValues root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(GetFacetsDataFacetsItemsValues root) =>
      root.updatedAt;

  static GetFacetsDataFacetsItemsValues _setUpdatedAt(
    GetFacetsDataFacetsItemsValues root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static LanguageCode _getLanguageCode(GetFacetsDataFacetsItemsValues root) =>
      root.languageCode;

  static GetFacetsDataFacetsItemsValues _setLanguageCode(
    GetFacetsDataFacetsItemsValues root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static GetFacetsDataFacetsItemsValuesFacet _getFacet(
    GetFacetsDataFacetsItemsValues root,
  ) => root.facet;

  static GetFacetsDataFacetsItemsValues _setFacet(
    GetFacetsDataFacetsItemsValues root,
    GetFacetsDataFacetsItemsValuesFacet value,
  ) => root.copyWith(facet: value);

  static String _getFacetId(GetFacetsDataFacetsItemsValues root) =>
      root.facetId;

  static GetFacetsDataFacetsItemsValues _setFacetId(
    GetFacetsDataFacetsItemsValues root,
    String value,
  ) => root.copyWith(facetId: value);

  static String _getName(GetFacetsDataFacetsItemsValues root) => root.name;

  static GetFacetsDataFacetsItemsValues _setName(
    GetFacetsDataFacetsItemsValues root,
    String value,
  ) => root.copyWith(name: value);

  static String _getCode(GetFacetsDataFacetsItemsValues root) => root.code;

  static GetFacetsDataFacetsItemsValues _setCode(
    GetFacetsDataFacetsItemsValues root,
    String value,
  ) => root.copyWith(code: value);

  static List<GetFacetsDataFacetsItemsValuesTranslations> _getTranslations(
    GetFacetsDataFacetsItemsValues root,
  ) => root.translations;

  static GetFacetsDataFacetsItemsValues _setTranslations(
    GetFacetsDataFacetsItemsValues root,
    List<GetFacetsDataFacetsItemsValuesTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed field descriptors over [GetFacetsDataFacetsItemsValuesFacet] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetsDataFacetsItemsValuesFacetFields.all`.
abstract final class GetFacetsDataFacetsItemsValuesFacetFields {
  static const ZorphyField<GetFacetsDataFacetsItemsValuesFacet, String> id =
      ZorphyField<GetFacetsDataFacetsItemsValuesFacet, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetFacetsDataFacetsItemsValuesFacet.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetFacetsDataFacetsItemsValuesFacet, DateTime>
  createdAt = ZorphyField<GetFacetsDataFacetsItemsValuesFacet, DateTime>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: GetFacetsDataFacetsItemsValuesFacet.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<GetFacetsDataFacetsItemsValuesFacet, DateTime>
  updatedAt = ZorphyField<GetFacetsDataFacetsItemsValuesFacet, DateTime>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: GetFacetsDataFacetsItemsValuesFacet.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static const ZorphyField<GetFacetsDataFacetsItemsValuesFacet, LanguageCode>
  languageCode = ZorphyField<GetFacetsDataFacetsItemsValuesFacet, LanguageCode>(
    name: 'languageCode',
    jsonKey: 'languageCode',
    pointer: GetFacetsDataFacetsItemsValuesFacet.languageCodePointer,
    get: _getLanguageCode,
    set: _setLanguageCode,
  );

  static const ZorphyField<GetFacetsDataFacetsItemsValuesFacet, String> code =
      ZorphyField<GetFacetsDataFacetsItemsValuesFacet, String>(
        name: 'code',
        jsonKey: 'code',
        pointer: GetFacetsDataFacetsItemsValuesFacet.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static const ZorphyField<GetFacetsDataFacetsItemsValuesFacet, String> name =
      ZorphyField<GetFacetsDataFacetsItemsValuesFacet, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: GetFacetsDataFacetsItemsValuesFacet.namePointer,
        get: _getName,
        set: _setName,
      );

  static final List<ZorphyField<GetFacetsDataFacetsItemsValuesFacet, Object?>>
  all = List.unmodifiable([
    id.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    languageCode.asObject,
    code.asObject,
    name.asObject,
  ]);

  static String _getId(GetFacetsDataFacetsItemsValuesFacet root) => root.id;

  static GetFacetsDataFacetsItemsValuesFacet _setId(
    GetFacetsDataFacetsItemsValuesFacet root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(GetFacetsDataFacetsItemsValuesFacet root) =>
      root.createdAt;

  static GetFacetsDataFacetsItemsValuesFacet _setCreatedAt(
    GetFacetsDataFacetsItemsValuesFacet root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(GetFacetsDataFacetsItemsValuesFacet root) =>
      root.updatedAt;

  static GetFacetsDataFacetsItemsValuesFacet _setUpdatedAt(
    GetFacetsDataFacetsItemsValuesFacet root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static LanguageCode _getLanguageCode(
    GetFacetsDataFacetsItemsValuesFacet root,
  ) => root.languageCode;

  static GetFacetsDataFacetsItemsValuesFacet _setLanguageCode(
    GetFacetsDataFacetsItemsValuesFacet root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getCode(GetFacetsDataFacetsItemsValuesFacet root) => root.code;

  static GetFacetsDataFacetsItemsValuesFacet _setCode(
    GetFacetsDataFacetsItemsValuesFacet root,
    String value,
  ) => root.copyWith(code: value);

  static String _getName(GetFacetsDataFacetsItemsValuesFacet root) => root.name;

  static GetFacetsDataFacetsItemsValuesFacet _setName(
    GetFacetsDataFacetsItemsValuesFacet root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed field descriptors over [GetFacetsDataFacetsItemsValuesTranslations] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetsDataFacetsItemsValuesTranslationsFields.all`.
abstract final class GetFacetsDataFacetsItemsValuesTranslationsFields {
  static const ZorphyField<GetFacetsDataFacetsItemsValuesTranslations, String>
  id = ZorphyField<GetFacetsDataFacetsItemsValuesTranslations, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetFacetsDataFacetsItemsValuesTranslations.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    GetFacetsDataFacetsItemsValuesTranslations,
    LanguageCode
  >
  languageCode =
      ZorphyField<GetFacetsDataFacetsItemsValuesTranslations, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: GetFacetsDataFacetsItemsValuesTranslations.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<GetFacetsDataFacetsItemsValuesTranslations, String>
  name = ZorphyField<GetFacetsDataFacetsItemsValuesTranslations, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: GetFacetsDataFacetsItemsValuesTranslations.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<GetFacetsDataFacetsItemsValuesTranslations, DateTime>
  createdAt = ZorphyField<GetFacetsDataFacetsItemsValuesTranslations, DateTime>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: GetFacetsDataFacetsItemsValuesTranslations.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<GetFacetsDataFacetsItemsValuesTranslations, DateTime>
  updatedAt = ZorphyField<GetFacetsDataFacetsItemsValuesTranslations, DateTime>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: GetFacetsDataFacetsItemsValuesTranslations.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static final List<
    ZorphyField<GetFacetsDataFacetsItemsValuesTranslations, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    languageCode.asObject,
    name.asObject,
    createdAt.asObject,
    updatedAt.asObject,
  ]);

  static String _getId(GetFacetsDataFacetsItemsValuesTranslations root) =>
      root.id;

  static GetFacetsDataFacetsItemsValuesTranslations _setId(
    GetFacetsDataFacetsItemsValuesTranslations root,
    String value,
  ) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(
    GetFacetsDataFacetsItemsValuesTranslations root,
  ) => root.languageCode;

  static GetFacetsDataFacetsItemsValuesTranslations _setLanguageCode(
    GetFacetsDataFacetsItemsValuesTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(GetFacetsDataFacetsItemsValuesTranslations root) =>
      root.name;

  static GetFacetsDataFacetsItemsValuesTranslations _setName(
    GetFacetsDataFacetsItemsValuesTranslations root,
    String value,
  ) => root.copyWith(name: value);

  static DateTime _getCreatedAt(
    GetFacetsDataFacetsItemsValuesTranslations root,
  ) => root.createdAt;

  static GetFacetsDataFacetsItemsValuesTranslations _setCreatedAt(
    GetFacetsDataFacetsItemsValuesTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetFacetsDataFacetsItemsValuesTranslations root,
  ) => root.updatedAt;

  static GetFacetsDataFacetsItemsValuesTranslations _setUpdatedAt(
    GetFacetsDataFacetsItemsValuesTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [GetFacetsDataFacetsItemsValueList] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetsDataFacetsItemsValueListFields.all`.
abstract final class GetFacetsDataFacetsItemsValueListFields {
  static const ZorphyField<
    GetFacetsDataFacetsItemsValueList,
    List<GetFacetsDataFacetsItemsValueListItems>
  >
  items =
      ZorphyField<
        GetFacetsDataFacetsItemsValueList,
        List<GetFacetsDataFacetsItemsValueListItems>
      >(
        name: 'items',
        jsonKey: 'items',
        pointer: GetFacetsDataFacetsItemsValueList.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static const ZorphyField<GetFacetsDataFacetsItemsValueList, int> totalItems =
      ZorphyField<GetFacetsDataFacetsItemsValueList, int>(
        name: 'totalItems',
        jsonKey: 'totalItems',
        pointer: GetFacetsDataFacetsItemsValueList.totalItemsPointer,
        get: _getTotalItems,
        set: _setTotalItems,
      );

  static final List<ZorphyField<GetFacetsDataFacetsItemsValueList, Object?>>
  all = List.unmodifiable([items.asObject, totalItems.asObject]);

  static List<GetFacetsDataFacetsItemsValueListItems> _getItems(
    GetFacetsDataFacetsItemsValueList root,
  ) => root.items;

  static GetFacetsDataFacetsItemsValueList _setItems(
    GetFacetsDataFacetsItemsValueList root,
    List<GetFacetsDataFacetsItemsValueListItems> value,
  ) => root.copyWith(items: value);

  static int _getTotalItems(GetFacetsDataFacetsItemsValueList root) =>
      root.totalItems;

  static GetFacetsDataFacetsItemsValueList _setTotalItems(
    GetFacetsDataFacetsItemsValueList root,
    int value,
  ) => root.copyWith(totalItems: value);
}

/// Typed field descriptors over [GetFacetsDataFacetsItemsValueListItems] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetsDataFacetsItemsValueListItemsFields.all`.
abstract final class GetFacetsDataFacetsItemsValueListItemsFields {
  static const ZorphyField<GetFacetsDataFacetsItemsValueListItems, String> id =
      ZorphyField<GetFacetsDataFacetsItemsValueListItems, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetFacetsDataFacetsItemsValueListItems.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetFacetsDataFacetsItemsValueListItems, DateTime>
  createdAt = ZorphyField<GetFacetsDataFacetsItemsValueListItems, DateTime>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: GetFacetsDataFacetsItemsValueListItems.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<GetFacetsDataFacetsItemsValueListItems, DateTime>
  updatedAt = ZorphyField<GetFacetsDataFacetsItemsValueListItems, DateTime>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: GetFacetsDataFacetsItemsValueListItems.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static const ZorphyField<GetFacetsDataFacetsItemsValueListItems, LanguageCode>
  languageCode =
      ZorphyField<GetFacetsDataFacetsItemsValueListItems, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: GetFacetsDataFacetsItemsValueListItems.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<
    GetFacetsDataFacetsItemsValueListItems,
    GetFacetsDataFacetsItemsValueListItemsFacet
  >
  facet =
      ZorphyField<
        GetFacetsDataFacetsItemsValueListItems,
        GetFacetsDataFacetsItemsValueListItemsFacet
      >(
        name: 'facet',
        jsonKey: 'facet',
        pointer: GetFacetsDataFacetsItemsValueListItems.facetPointer,
        get: _getFacet,
        set: _setFacet,
      );

  static const ZorphyField<GetFacetsDataFacetsItemsValueListItems, String>
  facetId = ZorphyField<GetFacetsDataFacetsItemsValueListItems, String>(
    name: 'facetId',
    jsonKey: 'facetId',
    pointer: GetFacetsDataFacetsItemsValueListItems.facetIdPointer,
    get: _getFacetId,
    set: _setFacetId,
  );

  static const ZorphyField<GetFacetsDataFacetsItemsValueListItems, String>
  name = ZorphyField<GetFacetsDataFacetsItemsValueListItems, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: GetFacetsDataFacetsItemsValueListItems.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<GetFacetsDataFacetsItemsValueListItems, String>
  code = ZorphyField<GetFacetsDataFacetsItemsValueListItems, String>(
    name: 'code',
    jsonKey: 'code',
    pointer: GetFacetsDataFacetsItemsValueListItems.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static const ZorphyField<
    GetFacetsDataFacetsItemsValueListItems,
    List<GetFacetsDataFacetsItemsValueListItemsTranslations>
  >
  translations =
      ZorphyField<
        GetFacetsDataFacetsItemsValueListItems,
        List<GetFacetsDataFacetsItemsValueListItemsTranslations>
      >(
        name: 'translations',
        jsonKey: 'translations',
        pointer: GetFacetsDataFacetsItemsValueListItems.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static final List<
    ZorphyField<GetFacetsDataFacetsItemsValueListItems, Object?>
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

  static String _getId(GetFacetsDataFacetsItemsValueListItems root) => root.id;

  static GetFacetsDataFacetsItemsValueListItems _setId(
    GetFacetsDataFacetsItemsValueListItems root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(GetFacetsDataFacetsItemsValueListItems root) =>
      root.createdAt;

  static GetFacetsDataFacetsItemsValueListItems _setCreatedAt(
    GetFacetsDataFacetsItemsValueListItems root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(GetFacetsDataFacetsItemsValueListItems root) =>
      root.updatedAt;

  static GetFacetsDataFacetsItemsValueListItems _setUpdatedAt(
    GetFacetsDataFacetsItemsValueListItems root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static LanguageCode _getLanguageCode(
    GetFacetsDataFacetsItemsValueListItems root,
  ) => root.languageCode;

  static GetFacetsDataFacetsItemsValueListItems _setLanguageCode(
    GetFacetsDataFacetsItemsValueListItems root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static GetFacetsDataFacetsItemsValueListItemsFacet _getFacet(
    GetFacetsDataFacetsItemsValueListItems root,
  ) => root.facet;

  static GetFacetsDataFacetsItemsValueListItems _setFacet(
    GetFacetsDataFacetsItemsValueListItems root,
    GetFacetsDataFacetsItemsValueListItemsFacet value,
  ) => root.copyWith(facet: value);

  static String _getFacetId(GetFacetsDataFacetsItemsValueListItems root) =>
      root.facetId;

  static GetFacetsDataFacetsItemsValueListItems _setFacetId(
    GetFacetsDataFacetsItemsValueListItems root,
    String value,
  ) => root.copyWith(facetId: value);

  static String _getName(GetFacetsDataFacetsItemsValueListItems root) =>
      root.name;

  static GetFacetsDataFacetsItemsValueListItems _setName(
    GetFacetsDataFacetsItemsValueListItems root,
    String value,
  ) => root.copyWith(name: value);

  static String _getCode(GetFacetsDataFacetsItemsValueListItems root) =>
      root.code;

  static GetFacetsDataFacetsItemsValueListItems _setCode(
    GetFacetsDataFacetsItemsValueListItems root,
    String value,
  ) => root.copyWith(code: value);

  static List<GetFacetsDataFacetsItemsValueListItemsTranslations>
  _getTranslations(GetFacetsDataFacetsItemsValueListItems root) =>
      root.translations;

  static GetFacetsDataFacetsItemsValueListItems _setTranslations(
    GetFacetsDataFacetsItemsValueListItems root,
    List<GetFacetsDataFacetsItemsValueListItemsTranslations> value,
  ) => root.copyWith(translations: value);
}

/// Typed field descriptors over [GetFacetsDataFacetsItemsValueListItemsFacet] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetsDataFacetsItemsValueListItemsFacetFields.all`.
abstract final class GetFacetsDataFacetsItemsValueListItemsFacetFields {
  static const ZorphyField<GetFacetsDataFacetsItemsValueListItemsFacet, String>
  id = ZorphyField<GetFacetsDataFacetsItemsValueListItemsFacet, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetFacetsDataFacetsItemsValueListItemsFacet.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    GetFacetsDataFacetsItemsValueListItemsFacet,
    DateTime
  >
  createdAt =
      ZorphyField<GetFacetsDataFacetsItemsValueListItemsFacet, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: GetFacetsDataFacetsItemsValueListItemsFacet.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    GetFacetsDataFacetsItemsValueListItemsFacet,
    DateTime
  >
  updatedAt =
      ZorphyField<GetFacetsDataFacetsItemsValueListItemsFacet, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: GetFacetsDataFacetsItemsValueListItemsFacet.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<
    GetFacetsDataFacetsItemsValueListItemsFacet,
    LanguageCode
  >
  languageCode =
      ZorphyField<GetFacetsDataFacetsItemsValueListItemsFacet, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer:
            GetFacetsDataFacetsItemsValueListItemsFacet.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<GetFacetsDataFacetsItemsValueListItemsFacet, String>
  code = ZorphyField<GetFacetsDataFacetsItemsValueListItemsFacet, String>(
    name: 'code',
    jsonKey: 'code',
    pointer: GetFacetsDataFacetsItemsValueListItemsFacet.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static const ZorphyField<GetFacetsDataFacetsItemsValueListItemsFacet, String>
  name = ZorphyField<GetFacetsDataFacetsItemsValueListItemsFacet, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: GetFacetsDataFacetsItemsValueListItemsFacet.namePointer,
    get: _getName,
    set: _setName,
  );

  static final List<
    ZorphyField<GetFacetsDataFacetsItemsValueListItemsFacet, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    languageCode.asObject,
    code.asObject,
    name.asObject,
  ]);

  static String _getId(GetFacetsDataFacetsItemsValueListItemsFacet root) =>
      root.id;

  static GetFacetsDataFacetsItemsValueListItemsFacet _setId(
    GetFacetsDataFacetsItemsValueListItemsFacet root,
    String value,
  ) => root.copyWith(id: value);

  static DateTime _getCreatedAt(
    GetFacetsDataFacetsItemsValueListItemsFacet root,
  ) => root.createdAt;

  static GetFacetsDataFacetsItemsValueListItemsFacet _setCreatedAt(
    GetFacetsDataFacetsItemsValueListItemsFacet root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetFacetsDataFacetsItemsValueListItemsFacet root,
  ) => root.updatedAt;

  static GetFacetsDataFacetsItemsValueListItemsFacet _setUpdatedAt(
    GetFacetsDataFacetsItemsValueListItemsFacet root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static LanguageCode _getLanguageCode(
    GetFacetsDataFacetsItemsValueListItemsFacet root,
  ) => root.languageCode;

  static GetFacetsDataFacetsItemsValueListItemsFacet _setLanguageCode(
    GetFacetsDataFacetsItemsValueListItemsFacet root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getCode(GetFacetsDataFacetsItemsValueListItemsFacet root) =>
      root.code;

  static GetFacetsDataFacetsItemsValueListItemsFacet _setCode(
    GetFacetsDataFacetsItemsValueListItemsFacet root,
    String value,
  ) => root.copyWith(code: value);

  static String _getName(GetFacetsDataFacetsItemsValueListItemsFacet root) =>
      root.name;

  static GetFacetsDataFacetsItemsValueListItemsFacet _setName(
    GetFacetsDataFacetsItemsValueListItemsFacet root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed field descriptors over [GetFacetsDataFacetsItemsValueListItemsTranslations] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetsDataFacetsItemsValueListItemsTranslationsFields.all`.
abstract final class GetFacetsDataFacetsItemsValueListItemsTranslationsFields {
  static const ZorphyField<
    GetFacetsDataFacetsItemsValueListItemsTranslations,
    String
  >
  id = ZorphyField<GetFacetsDataFacetsItemsValueListItemsTranslations, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetFacetsDataFacetsItemsValueListItemsTranslations.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    GetFacetsDataFacetsItemsValueListItemsTranslations,
    LanguageCode
  >
  languageCode =
      ZorphyField<
        GetFacetsDataFacetsItemsValueListItemsTranslations,
        LanguageCode
      >(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: GetFacetsDataFacetsItemsValueListItemsTranslations
            .languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<
    GetFacetsDataFacetsItemsValueListItemsTranslations,
    String
  >
  name =
      ZorphyField<GetFacetsDataFacetsItemsValueListItemsTranslations, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: GetFacetsDataFacetsItemsValueListItemsTranslations.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<
    GetFacetsDataFacetsItemsValueListItemsTranslations,
    DateTime
  >
  createdAt =
      ZorphyField<GetFacetsDataFacetsItemsValueListItemsTranslations, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer:
            GetFacetsDataFacetsItemsValueListItemsTranslations.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<
    GetFacetsDataFacetsItemsValueListItemsTranslations,
    DateTime
  >
  updatedAt =
      ZorphyField<GetFacetsDataFacetsItemsValueListItemsTranslations, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer:
            GetFacetsDataFacetsItemsValueListItemsTranslations.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<
    ZorphyField<GetFacetsDataFacetsItemsValueListItemsTranslations, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    languageCode.asObject,
    name.asObject,
    createdAt.asObject,
    updatedAt.asObject,
  ]);

  static String _getId(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
  ) => root.id;

  static GetFacetsDataFacetsItemsValueListItemsTranslations _setId(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
    String value,
  ) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
  ) => root.languageCode;

  static GetFacetsDataFacetsItemsValueListItemsTranslations _setLanguageCode(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
  ) => root.name;

  static GetFacetsDataFacetsItemsValueListItemsTranslations _setName(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
    String value,
  ) => root.copyWith(name: value);

  static DateTime _getCreatedAt(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
  ) => root.createdAt;

  static GetFacetsDataFacetsItemsValueListItemsTranslations _setCreatedAt(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
  ) => root.updatedAt;

  static GetFacetsDataFacetsItemsValueListItemsTranslations _setUpdatedAt(
    GetFacetsDataFacetsItemsValueListItemsTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [GetFacetsDataFacetsItemsTranslations] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetFacetsDataFacetsItemsTranslationsFields.all`.
abstract final class GetFacetsDataFacetsItemsTranslationsFields {
  static const ZorphyField<GetFacetsDataFacetsItemsTranslations, String> id =
      ZorphyField<GetFacetsDataFacetsItemsTranslations, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetFacetsDataFacetsItemsTranslations.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetFacetsDataFacetsItemsTranslations, LanguageCode>
  languageCode =
      ZorphyField<GetFacetsDataFacetsItemsTranslations, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: GetFacetsDataFacetsItemsTranslations.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<GetFacetsDataFacetsItemsTranslations, String> name =
      ZorphyField<GetFacetsDataFacetsItemsTranslations, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: GetFacetsDataFacetsItemsTranslations.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<GetFacetsDataFacetsItemsTranslations, DateTime>
  createdAt = ZorphyField<GetFacetsDataFacetsItemsTranslations, DateTime>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: GetFacetsDataFacetsItemsTranslations.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<GetFacetsDataFacetsItemsTranslations, DateTime>
  updatedAt = ZorphyField<GetFacetsDataFacetsItemsTranslations, DateTime>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: GetFacetsDataFacetsItemsTranslations.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static final List<ZorphyField<GetFacetsDataFacetsItemsTranslations, Object?>>
  all = List.unmodifiable([
    id.asObject,
    languageCode.asObject,
    name.asObject,
    createdAt.asObject,
    updatedAt.asObject,
  ]);

  static String _getId(GetFacetsDataFacetsItemsTranslations root) => root.id;

  static GetFacetsDataFacetsItemsTranslations _setId(
    GetFacetsDataFacetsItemsTranslations root,
    String value,
  ) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(
    GetFacetsDataFacetsItemsTranslations root,
  ) => root.languageCode;

  static GetFacetsDataFacetsItemsTranslations _setLanguageCode(
    GetFacetsDataFacetsItemsTranslations root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(GetFacetsDataFacetsItemsTranslations root) =>
      root.name;

  static GetFacetsDataFacetsItemsTranslations _setName(
    GetFacetsDataFacetsItemsTranslations root,
    String value,
  ) => root.copyWith(name: value);

  static DateTime _getCreatedAt(GetFacetsDataFacetsItemsTranslations root) =>
      root.createdAt;

  static GetFacetsDataFacetsItemsTranslations _setCreatedAt(
    GetFacetsDataFacetsItemsTranslations root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(GetFacetsDataFacetsItemsTranslations root) =>
      root.updatedAt;

  static GetFacetsDataFacetsItemsTranslations _setUpdatedAt(
    GetFacetsDataFacetsItemsTranslations root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// The reflection-free value descriptor for [GetFacetsVariables] (arrrrny/zorphy#1167).
final class _GetFacetsVariablesDescriptor
    implements ZorphyValueDescriptor<GetFacetsVariables> {
  const _GetFacetsVariablesDescriptor._();

  static final List<ZorphyDescriptorField<GetFacetsVariables, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetsVariables, Object?>(
      'options',
      (entity) => entity.options,
      (entity, value) => entity.copyWith(options: value as FacetListOptions?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetsVariables.optionsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetsVariables.optionsPointer,
  ];

  String get typeName {
    return 'GetFacetsVariables';
  }

  List<ZorphyDescriptorField<GetFacetsVariables, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetFacetsVariables, Object?>(
        'options',
        (entity) => entity.options,
        (entity, value) => entity.copyWith(options: value as FacetListOptions?),
      ),
    ];
  }

  Map<String, Object?> toWire(GetFacetsVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetsVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetsVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetsVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetFacetsVariables, Object?>?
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

/// The reflection-free value descriptor for [GetFacetsData] (arrrrny/zorphy#1167).
final class _GetFacetsDataDescriptor
    implements ZorphyValueDescriptor<GetFacetsData> {
  const _GetFacetsDataDescriptor._();

  static final List<ZorphyDescriptorField<GetFacetsData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetsData, Object?>(
      'items',
      (entity) => entity.facets.items,
      (entity, value) => entity.copyWith(
        facets: entity.facets.copyWith(
          items: value as List<GetFacetsDataFacetsItems>,
        ),
      ),
    )),
    (ZorphyDescriptorField<GetFacetsData, Object?>(
      'totalItems',
      (entity) => entity.facets.totalItems,
      (entity, value) => entity.copyWith(
        facets: entity.facets.copyWith(totalItems: value as int),
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    '/facets/items',
    '/facets/totalItems',
  ];

  static final List<String> _descriptorWirePointers = [
    '/facets/items',
    '/facets/totalItems',
  ];

  String get typeName {
    return 'GetFacetsData';
  }

  List<ZorphyDescriptorField<GetFacetsData, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetFacetsData, Object?>(
        'facets',
        (entity) => entity.facets,
        (entity, value) =>
            entity.copyWith(facets: value as GetFacetsDataFacets),
      ),
    ];
  }

  Map<String, Object?> toWire(GetFacetsData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetsData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetsData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetsData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetFacetsData, Object?>? _descriptorByPointer(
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

/// The reflection-free value descriptor for [GetFacetsDataFacets] (arrrrny/zorphy#1167).
final class _GetFacetsDataFacetsDescriptor
    implements ZorphyValueDescriptor<GetFacetsDataFacets> {
  const _GetFacetsDataFacetsDescriptor._();

  static final List<ZorphyDescriptorField<GetFacetsDataFacets, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetsDataFacets, Object?>(
      'items',
      (entity) => entity.items,
      (entity, value) =>
          entity.copyWith(items: value as List<GetFacetsDataFacetsItems>),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacets, Object?>(
      'totalItems',
      (entity) => entity.totalItems,
      (entity, value) => entity.copyWith(totalItems: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetsDataFacets.itemsPointer,
    GetFacetsDataFacets.totalItemsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetsDataFacets.itemsPointer,
    GetFacetsDataFacets.totalItemsPointer,
  ];

  String get typeName {
    return 'GetFacetsDataFacets';
  }

  List<ZorphyDescriptorField<GetFacetsDataFacets, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetFacetsDataFacets, Object?>(
        'items',
        (entity) => entity.items,
        (entity, value) =>
            entity.copyWith(items: value as List<GetFacetsDataFacetsItems>),
      ),
      ZorphyDescriptorField<GetFacetsDataFacets, Object?>(
        'totalItems',
        (entity) => entity.totalItems,
        (entity, value) => entity.copyWith(totalItems: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(GetFacetsDataFacets entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetsDataFacets> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetsDataFacets.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetsDataFacets, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetFacetsDataFacets, Object?>?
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

/// The reflection-free value descriptor for [GetFacetsDataFacetsItems] (arrrrny/zorphy#1167).
final class _GetFacetsDataFacetsItemsDescriptor
    implements ZorphyValueDescriptor<GetFacetsDataFacetsItems> {
  const _GetFacetsDataFacetsItemsDescriptor._();

  static final List<ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>(
      'values',
      (entity) => entity.values,
      (entity, value) => entity.copyWith(
        values: value as List<GetFacetsDataFacetsItemsValues>,
      ),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>(
      'items',
      (entity) => entity.valueList != null ? entity.valueList!.items : null,
      (entity, value) => entity.valueList != null
          ? entity.copyWith(
              valueList: entity.valueList!.copyWith(
                items: value as List<GetFacetsDataFacetsItemsValueListItems>,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>(
      'totalItems',
      (entity) =>
          entity.valueList != null ? entity.valueList!.totalItems : null,
      (entity, value) => entity.valueList != null
          ? entity.copyWith(
              valueList: entity.valueList!.copyWith(totalItems: value as int),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>(
      'translations',
      (entity) => entity.translations,
      (entity, value) => entity.copyWith(
        translations: value as List<GetFacetsDataFacetsItemsTranslations>,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetsDataFacetsItems.idPointer,
    GetFacetsDataFacetsItems.createdAtPointer,
    GetFacetsDataFacetsItems.updatedAtPointer,
    GetFacetsDataFacetsItems.languageCodePointer,
    GetFacetsDataFacetsItems.codePointer,
    GetFacetsDataFacetsItems.namePointer,
    GetFacetsDataFacetsItems.valuesPointer,
    '/valueList/items',
    '/valueList/totalItems',
    GetFacetsDataFacetsItems.translationsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetsDataFacetsItems.idPointer,
    GetFacetsDataFacetsItems.createdAtPointer,
    GetFacetsDataFacetsItems.updatedAtPointer,
    GetFacetsDataFacetsItems.languageCodePointer,
    GetFacetsDataFacetsItems.codePointer,
    GetFacetsDataFacetsItems.namePointer,
    GetFacetsDataFacetsItems.valuesPointer,
    '/valueList/items',
    '/valueList/totalItems',
    GetFacetsDataFacetsItems.translationsPointer,
  ];

  String get typeName {
    return 'GetFacetsDataFacetsItems';
  }

  List<ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>(
        'values',
        (entity) => entity.values,
        (entity, value) => entity.copyWith(
          values: value as List<GetFacetsDataFacetsItemsValues>,
        ),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>(
        'valueList',
        (entity) => entity.valueList,
        (entity, value) => entity.copyWith(
          valueList: value as GetFacetsDataFacetsItemsValueList?,
        ),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>(
        'translations',
        (entity) => entity.translations,
        (entity, value) => entity.copyWith(
          translations: value as List<GetFacetsDataFacetsItemsTranslations>,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetFacetsDataFacetsItems entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetsDataFacetsItems> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetsDataFacetsItems.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetFacetsDataFacetsItems, Object?>?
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

/// The reflection-free value descriptor for [GetFacetsDataFacetsItemsValues] (arrrrny/zorphy#1167).
final class _GetFacetsDataFacetsItemsValuesDescriptor
    implements ZorphyValueDescriptor<GetFacetsDataFacetsItemsValues> {
  const _GetFacetsDataFacetsItemsValuesDescriptor._();

  static final List<
    ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
      'id',
      (entity) => entity.facet.id,
      (entity, value) =>
          entity.copyWith(facet: entity.facet.copyWith(id: value as String)),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
      'createdAt',
      (entity) => entity.facet.createdAt,
      (entity, value) => entity.copyWith(
        facet: entity.facet.copyWith(createdAt: value as DateTime),
      ),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
      'updatedAt',
      (entity) => entity.facet.updatedAt,
      (entity, value) => entity.copyWith(
        facet: entity.facet.copyWith(updatedAt: value as DateTime),
      ),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
      'languageCode',
      (entity) => entity.facet.languageCode,
      (entity, value) => entity.copyWith(
        facet: entity.facet.copyWith(languageCode: value as LanguageCode),
      ),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
      'code',
      (entity) => entity.facet.code,
      (entity, value) =>
          entity.copyWith(facet: entity.facet.copyWith(code: value as String)),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
      'name',
      (entity) => entity.facet.name,
      (entity, value) =>
          entity.copyWith(facet: entity.facet.copyWith(name: value as String)),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
      'facetId',
      (entity) => entity.facetId,
      (entity, value) => entity.copyWith(facetId: value as String),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
      'translations',
      (entity) => entity.translations,
      (entity, value) => entity.copyWith(
        translations: value as List<GetFacetsDataFacetsItemsValuesTranslations>,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetsDataFacetsItemsValues.idPointer,
    GetFacetsDataFacetsItemsValues.createdAtPointer,
    GetFacetsDataFacetsItemsValues.updatedAtPointer,
    GetFacetsDataFacetsItemsValues.languageCodePointer,
    '/facet/id',
    '/facet/createdAt',
    '/facet/updatedAt',
    '/facet/languageCode',
    '/facet/code',
    '/facet/name',
    GetFacetsDataFacetsItemsValues.facetIdPointer,
    GetFacetsDataFacetsItemsValues.namePointer,
    GetFacetsDataFacetsItemsValues.codePointer,
    GetFacetsDataFacetsItemsValues.translationsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetsDataFacetsItemsValues.idPointer,
    GetFacetsDataFacetsItemsValues.createdAtPointer,
    GetFacetsDataFacetsItemsValues.updatedAtPointer,
    GetFacetsDataFacetsItemsValues.languageCodePointer,
    '/facet/id',
    '/facet/createdAt',
    '/facet/updatedAt',
    '/facet/languageCode',
    '/facet/code',
    '/facet/name',
    GetFacetsDataFacetsItemsValues.facetIdPointer,
    GetFacetsDataFacetsItemsValues.namePointer,
    GetFacetsDataFacetsItemsValues.codePointer,
    GetFacetsDataFacetsItemsValues.translationsPointer,
  ];

  String get typeName {
    return 'GetFacetsDataFacetsItemsValues';
  }

  List<ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
        'facet',
        (entity) => entity.facet,
        (entity, value) => entity.copyWith(
          facet: value as GetFacetsDataFacetsItemsValuesFacet,
        ),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
        'facetId',
        (entity) => entity.facetId,
        (entity, value) => entity.copyWith(facetId: value as String),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>(
        'translations',
        (entity) => entity.translations,
        (entity, value) => entity.copyWith(
          translations:
              value as List<GetFacetsDataFacetsItemsValuesTranslations>,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetFacetsDataFacetsItemsValues entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetsDataFacetsItemsValues> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetsDataFacetsItemsValues.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetFacetsDataFacetsItemsValues, Object?>?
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

/// The reflection-free value descriptor for [GetFacetsDataFacetsItemsValuesFacet] (arrrrny/zorphy#1167).
final class _GetFacetsDataFacetsItemsValuesFacetDescriptor
    implements ZorphyValueDescriptor<GetFacetsDataFacetsItemsValuesFacet> {
  const _GetFacetsDataFacetsItemsValuesFacetDescriptor._();

  static final List<
    ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesFacet, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesFacet, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesFacet, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesFacet, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesFacet, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesFacet, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesFacet, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetsDataFacetsItemsValuesFacet.idPointer,
    GetFacetsDataFacetsItemsValuesFacet.createdAtPointer,
    GetFacetsDataFacetsItemsValuesFacet.updatedAtPointer,
    GetFacetsDataFacetsItemsValuesFacet.languageCodePointer,
    GetFacetsDataFacetsItemsValuesFacet.codePointer,
    GetFacetsDataFacetsItemsValuesFacet.namePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetsDataFacetsItemsValuesFacet.idPointer,
    GetFacetsDataFacetsItemsValuesFacet.createdAtPointer,
    GetFacetsDataFacetsItemsValuesFacet.updatedAtPointer,
    GetFacetsDataFacetsItemsValuesFacet.languageCodePointer,
    GetFacetsDataFacetsItemsValuesFacet.codePointer,
    GetFacetsDataFacetsItemsValuesFacet.namePointer,
  ];

  String get typeName {
    return 'GetFacetsDataFacetsItemsValuesFacet';
  }

  List<ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesFacet, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesFacet, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesFacet, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesFacet, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesFacet, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesFacet, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesFacet, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(GetFacetsDataFacetsItemsValuesFacet entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetsDataFacetsItemsValuesFacet> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetsDataFacetsItemsValuesFacet.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesFacet, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesFacet, Object?>?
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

/// The reflection-free value descriptor for [GetFacetsDataFacetsItemsValuesTranslations] (arrrrny/zorphy#1167).
final class _GetFacetsDataFacetsItemsValuesTranslationsDescriptor
    implements
        ZorphyValueDescriptor<GetFacetsDataFacetsItemsValuesTranslations> {
  const _GetFacetsDataFacetsItemsValuesTranslationsDescriptor._();

  static final List<
    ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesTranslations, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesTranslations, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesTranslations, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesTranslations, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesTranslations, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesTranslations, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetsDataFacetsItemsValuesTranslations.idPointer,
    GetFacetsDataFacetsItemsValuesTranslations.languageCodePointer,
    GetFacetsDataFacetsItemsValuesTranslations.namePointer,
    GetFacetsDataFacetsItemsValuesTranslations.createdAtPointer,
    GetFacetsDataFacetsItemsValuesTranslations.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetsDataFacetsItemsValuesTranslations.idPointer,
    GetFacetsDataFacetsItemsValuesTranslations.languageCodePointer,
    GetFacetsDataFacetsItemsValuesTranslations.namePointer,
    GetFacetsDataFacetsItemsValuesTranslations.createdAtPointer,
    GetFacetsDataFacetsItemsValuesTranslations.updatedAtPointer,
  ];

  String get typeName {
    return 'GetFacetsDataFacetsItemsValuesTranslations';
  }

  List<
    ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesTranslations, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetFacetsDataFacetsItemsValuesTranslations,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetFacetsDataFacetsItemsValuesTranslations,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<
        GetFacetsDataFacetsItemsValuesTranslations,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        GetFacetsDataFacetsItemsValuesTranslations,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetFacetsDataFacetsItemsValuesTranslations,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetFacetsDataFacetsItemsValuesTranslations entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetsDataFacetsItemsValuesTranslations> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetsDataFacetsItemsValuesTranslations.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetsDataFacetsItemsValuesTranslations, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetFacetsDataFacetsItemsValuesTranslations,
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

/// The reflection-free value descriptor for [GetFacetsDataFacetsItemsValueList] (arrrrny/zorphy#1167).
final class _GetFacetsDataFacetsItemsValueListDescriptor
    implements ZorphyValueDescriptor<GetFacetsDataFacetsItemsValueList> {
  const _GetFacetsDataFacetsItemsValueListDescriptor._();

  static final List<
    ZorphyDescriptorField<GetFacetsDataFacetsItemsValueList, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValueList, Object?>(
      'items',
      (entity) => entity.items,
      (entity, value) => entity.copyWith(
        items: value as List<GetFacetsDataFacetsItemsValueListItems>,
      ),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValueList, Object?>(
      'totalItems',
      (entity) => entity.totalItems,
      (entity, value) => entity.copyWith(totalItems: value as int),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetsDataFacetsItemsValueList.itemsPointer,
    GetFacetsDataFacetsItemsValueList.totalItemsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetsDataFacetsItemsValueList.itemsPointer,
    GetFacetsDataFacetsItemsValueList.totalItemsPointer,
  ];

  String get typeName {
    return 'GetFacetsDataFacetsItemsValueList';
  }

  List<ZorphyDescriptorField<GetFacetsDataFacetsItemsValueList, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValueList, Object?>(
        'items',
        (entity) => entity.items,
        (entity, value) => entity.copyWith(
          items: value as List<GetFacetsDataFacetsItemsValueListItems>,
        ),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValueList, Object?>(
        'totalItems',
        (entity) => entity.totalItems,
        (entity, value) => entity.copyWith(totalItems: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(GetFacetsDataFacetsItemsValueList entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetsDataFacetsItemsValueList> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetsDataFacetsItemsValueList.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetsDataFacetsItemsValueList, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetFacetsDataFacetsItemsValueList, Object?>?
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

/// The reflection-free value descriptor for [GetFacetsDataFacetsItemsValueListItems] (arrrrny/zorphy#1167).
final class _GetFacetsDataFacetsItemsValueListItemsDescriptor
    implements ZorphyValueDescriptor<GetFacetsDataFacetsItemsValueListItems> {
  const _GetFacetsDataFacetsItemsValueListItemsDescriptor._();

  static final List<
    ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
      'id',
      (entity) => entity.facet.id,
      (entity, value) =>
          entity.copyWith(facet: entity.facet.copyWith(id: value as String)),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
      'createdAt',
      (entity) => entity.facet.createdAt,
      (entity, value) => entity.copyWith(
        facet: entity.facet.copyWith(createdAt: value as DateTime),
      ),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
      'updatedAt',
      (entity) => entity.facet.updatedAt,
      (entity, value) => entity.copyWith(
        facet: entity.facet.copyWith(updatedAt: value as DateTime),
      ),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
      'languageCode',
      (entity) => entity.facet.languageCode,
      (entity, value) => entity.copyWith(
        facet: entity.facet.copyWith(languageCode: value as LanguageCode),
      ),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
      'code',
      (entity) => entity.facet.code,
      (entity, value) =>
          entity.copyWith(facet: entity.facet.copyWith(code: value as String)),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
      'name',
      (entity) => entity.facet.name,
      (entity, value) =>
          entity.copyWith(facet: entity.facet.copyWith(name: value as String)),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
      'facetId',
      (entity) => entity.facetId,
      (entity, value) => entity.copyWith(facetId: value as String),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
      'translations',
      (entity) => entity.translations,
      (entity, value) => entity.copyWith(
        translations:
            value as List<GetFacetsDataFacetsItemsValueListItemsTranslations>,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetsDataFacetsItemsValueListItems.idPointer,
    GetFacetsDataFacetsItemsValueListItems.createdAtPointer,
    GetFacetsDataFacetsItemsValueListItems.updatedAtPointer,
    GetFacetsDataFacetsItemsValueListItems.languageCodePointer,
    '/facet/id',
    '/facet/createdAt',
    '/facet/updatedAt',
    '/facet/languageCode',
    '/facet/code',
    '/facet/name',
    GetFacetsDataFacetsItemsValueListItems.facetIdPointer,
    GetFacetsDataFacetsItemsValueListItems.namePointer,
    GetFacetsDataFacetsItemsValueListItems.codePointer,
    GetFacetsDataFacetsItemsValueListItems.translationsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetsDataFacetsItemsValueListItems.idPointer,
    GetFacetsDataFacetsItemsValueListItems.createdAtPointer,
    GetFacetsDataFacetsItemsValueListItems.updatedAtPointer,
    GetFacetsDataFacetsItemsValueListItems.languageCodePointer,
    '/facet/id',
    '/facet/createdAt',
    '/facet/updatedAt',
    '/facet/languageCode',
    '/facet/code',
    '/facet/name',
    GetFacetsDataFacetsItemsValueListItems.facetIdPointer,
    GetFacetsDataFacetsItemsValueListItems.namePointer,
    GetFacetsDataFacetsItemsValueListItems.codePointer,
    GetFacetsDataFacetsItemsValueListItems.translationsPointer,
  ];

  String get typeName {
    return 'GetFacetsDataFacetsItemsValueListItems';
  }

  List<ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
        'facet',
        (entity) => entity.facet,
        (entity, value) => entity.copyWith(
          facet: value as GetFacetsDataFacetsItemsValueListItemsFacet,
        ),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
        'facetId',
        (entity) => entity.facetId,
        (entity, value) => entity.copyWith(facetId: value as String),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>(
        'translations',
        (entity) => entity.translations,
        (entity, value) => entity.copyWith(
          translations:
              value as List<GetFacetsDataFacetsItemsValueListItemsTranslations>,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetFacetsDataFacetsItemsValueListItems entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetsDataFacetsItemsValueListItems> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetsDataFacetsItemsValueListItems.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItems, Object?>?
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

/// The reflection-free value descriptor for [GetFacetsDataFacetsItemsValueListItemsFacet] (arrrrny/zorphy#1167).
final class _GetFacetsDataFacetsItemsValueListItemsFacetDescriptor
    implements
        ZorphyValueDescriptor<GetFacetsDataFacetsItemsValueListItemsFacet> {
  const _GetFacetsDataFacetsItemsValueListItemsFacetDescriptor._();

  static final List<
    ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItemsFacet, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetFacetsDataFacetsItemsValueListItemsFacet,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetFacetsDataFacetsItemsValueListItemsFacet,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetFacetsDataFacetsItemsValueListItemsFacet,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetFacetsDataFacetsItemsValueListItemsFacet,
      Object?
    >(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<
      GetFacetsDataFacetsItemsValueListItemsFacet,
      Object?
    >(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
    (ZorphyDescriptorField<
      GetFacetsDataFacetsItemsValueListItemsFacet,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetsDataFacetsItemsValueListItemsFacet.idPointer,
    GetFacetsDataFacetsItemsValueListItemsFacet.createdAtPointer,
    GetFacetsDataFacetsItemsValueListItemsFacet.updatedAtPointer,
    GetFacetsDataFacetsItemsValueListItemsFacet.languageCodePointer,
    GetFacetsDataFacetsItemsValueListItemsFacet.codePointer,
    GetFacetsDataFacetsItemsValueListItemsFacet.namePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetsDataFacetsItemsValueListItemsFacet.idPointer,
    GetFacetsDataFacetsItemsValueListItemsFacet.createdAtPointer,
    GetFacetsDataFacetsItemsValueListItemsFacet.updatedAtPointer,
    GetFacetsDataFacetsItemsValueListItemsFacet.languageCodePointer,
    GetFacetsDataFacetsItemsValueListItemsFacet.codePointer,
    GetFacetsDataFacetsItemsValueListItemsFacet.namePointer,
  ];

  String get typeName {
    return 'GetFacetsDataFacetsItemsValueListItemsFacet';
  }

  List<
    ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItemsFacet, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetFacetsDataFacetsItemsValueListItemsFacet,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetFacetsDataFacetsItemsValueListItemsFacet,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetFacetsDataFacetsItemsValueListItemsFacet,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetFacetsDataFacetsItemsValueListItemsFacet,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<
        GetFacetsDataFacetsItemsValueListItemsFacet,
        Object?
      >(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
      ZorphyDescriptorField<
        GetFacetsDataFacetsItemsValueListItemsFacet,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetFacetsDataFacetsItemsValueListItemsFacet entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetsDataFacetsItemsValueListItemsFacet> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetsDataFacetsItemsValueListItemsFacet.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<GetFacetsDataFacetsItemsValueListItemsFacet, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetFacetsDataFacetsItemsValueListItemsFacet,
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

/// The reflection-free value descriptor for [GetFacetsDataFacetsItemsValueListItemsTranslations] (arrrrny/zorphy#1167).
final class _GetFacetsDataFacetsItemsValueListItemsTranslationsDescriptor
    implements
        ZorphyValueDescriptor<
          GetFacetsDataFacetsItemsValueListItemsTranslations
        > {
  const _GetFacetsDataFacetsItemsValueListItemsTranslationsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetFacetsDataFacetsItemsValueListItemsTranslations,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetFacetsDataFacetsItemsValueListItemsTranslations,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetFacetsDataFacetsItemsValueListItemsTranslations,
      Object?
    >(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<
      GetFacetsDataFacetsItemsValueListItemsTranslations,
      Object?
    >(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<
      GetFacetsDataFacetsItemsValueListItemsTranslations,
      Object?
    >(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<
      GetFacetsDataFacetsItemsValueListItemsTranslations,
      Object?
    >(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetsDataFacetsItemsValueListItemsTranslations.idPointer,
    GetFacetsDataFacetsItemsValueListItemsTranslations.languageCodePointer,
    GetFacetsDataFacetsItemsValueListItemsTranslations.namePointer,
    GetFacetsDataFacetsItemsValueListItemsTranslations.createdAtPointer,
    GetFacetsDataFacetsItemsValueListItemsTranslations.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetsDataFacetsItemsValueListItemsTranslations.idPointer,
    GetFacetsDataFacetsItemsValueListItemsTranslations.languageCodePointer,
    GetFacetsDataFacetsItemsValueListItemsTranslations.namePointer,
    GetFacetsDataFacetsItemsValueListItemsTranslations.createdAtPointer,
    GetFacetsDataFacetsItemsValueListItemsTranslations.updatedAtPointer,
  ];

  String get typeName {
    return 'GetFacetsDataFacetsItemsValueListItemsTranslations';
  }

  List<
    ZorphyDescriptorField<
      GetFacetsDataFacetsItemsValueListItemsTranslations,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetFacetsDataFacetsItemsValueListItemsTranslations,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetFacetsDataFacetsItemsValueListItemsTranslations,
        Object?
      >(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<
        GetFacetsDataFacetsItemsValueListItemsTranslations,
        Object?
      >(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<
        GetFacetsDataFacetsItemsValueListItemsTranslations,
        Object?
      >(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<
        GetFacetsDataFacetsItemsValueListItemsTranslations,
        Object?
      >(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetFacetsDataFacetsItemsValueListItemsTranslations entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetsDataFacetsItemsValueListItemsTranslations>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetsDataFacetsItemsValueListItemsTranslations.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetFacetsDataFacetsItemsValueListItemsTranslations,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetFacetsDataFacetsItemsValueListItemsTranslations,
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

/// The reflection-free value descriptor for [GetFacetsDataFacetsItemsTranslations] (arrrrny/zorphy#1167).
final class _GetFacetsDataFacetsItemsTranslationsDescriptor
    implements ZorphyValueDescriptor<GetFacetsDataFacetsItemsTranslations> {
  const _GetFacetsDataFacetsItemsTranslationsDescriptor._();

  static final List<
    ZorphyDescriptorField<GetFacetsDataFacetsItemsTranslations, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsTranslations, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsTranslations, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsTranslations, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsTranslations, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetFacetsDataFacetsItemsTranslations, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetFacetsDataFacetsItemsTranslations.idPointer,
    GetFacetsDataFacetsItemsTranslations.languageCodePointer,
    GetFacetsDataFacetsItemsTranslations.namePointer,
    GetFacetsDataFacetsItemsTranslations.createdAtPointer,
    GetFacetsDataFacetsItemsTranslations.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetFacetsDataFacetsItemsTranslations.idPointer,
    GetFacetsDataFacetsItemsTranslations.languageCodePointer,
    GetFacetsDataFacetsItemsTranslations.namePointer,
    GetFacetsDataFacetsItemsTranslations.createdAtPointer,
    GetFacetsDataFacetsItemsTranslations.updatedAtPointer,
  ];

  String get typeName {
    return 'GetFacetsDataFacetsItemsTranslations';
  }

  List<ZorphyDescriptorField<GetFacetsDataFacetsItemsTranslations, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetFacetsDataFacetsItemsTranslations, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsTranslations, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsTranslations, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsTranslations, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetFacetsDataFacetsItemsTranslations, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(GetFacetsDataFacetsItemsTranslations entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetFacetsDataFacetsItemsTranslations> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetFacetsDataFacetsItemsTranslations.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetFacetsDataFacetsItemsTranslations, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetFacetsDataFacetsItemsTranslations, Object?>?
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
