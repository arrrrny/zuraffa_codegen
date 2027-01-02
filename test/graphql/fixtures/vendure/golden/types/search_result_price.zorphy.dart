// dart format width=80
part of 'search_result_price.dart';

// ignore_for_file: type=lint
sealed class SearchResultPrice
    implements
        ZorphyUnionBase,
        ZorphyBoundedWireEncodable,
        SearchResultPriceGraphqlWire {
  const SearchResultPrice();

  static const ZorphyValueDescriptor<SearchResultPrice> descriptor =
      _SearchResultPriceDescriptor._();

  static const String priceRangePointer = '/priceRange';

  static const String singlePricePointer = '/singlePrice';

  static ZorphyBoundaryResult<SearchResultPrice> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'search_result_price_price_range':
          return SearchResultPricePriceRange.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<SearchResultPrice>>(
            (value) => BoundaryOk<SearchResultPrice>(value),
            (error) => BoundaryErr<SearchResultPrice>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'search_result_price_single_price':
          return SearchResultPriceSinglePrice.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<SearchResultPrice>>(
            (value) => BoundaryOk<SearchResultPrice>(value),
            (error) => BoundaryErr<SearchResultPrice>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<SearchResultPrice>(
      targetType: 'SearchResultPrice',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: search_result_price_price_range, search_result_price_single_price)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<SearchResultPrice> fromJson(
    Map<String, dynamic> json,
  ) {
    return SearchResultPrice.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchResultPrice].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchResultPrice, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      priceRangePointer => ZorphyLens<SearchResultPrice, Object?>(
        path: priceRangePointer,
        get: (root) => switch (root) {
          SearchResultPricePriceRange _node => _node.priceRange,
          _ => null,
        },
        set: (root, value) => switch (root) {
          SearchResultPricePriceRange _node => _node.copyWith(
            priceRange: value as PriceRange,
          ),
          _ => root,
        },
      ),
      singlePricePointer => ZorphyLens<SearchResultPrice, Object?>(
        path: singlePricePointer,
        get: (root) => switch (root) {
          SearchResultPriceSinglePrice _node => _node.singlePrice,
          _ => null,
        },
        set: (root, value) => switch (root) {
          SearchResultPriceSinglePrice _node => _node.copyWith(
            singlePrice: value as SinglePrice,
          ),
          _ => root,
        },
      ),
      _ => null,
    };
  }
}

final class SearchResultPricePriceRange extends SearchResultPrice
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchResultPricePriceRange.fromTrusted({required this.priceRange});

  final PriceRange priceRange;

  static const SearchResultPricePriceRangeLenses lenses =
      SearchResultPricePriceRangeLenses();

  static const ZorphyValueDescriptor<SearchResultPricePriceRange> descriptor =
      _SearchResultPricePriceRangeDescriptor._();

  static const String priceRangePointer = '/priceRange';

  SearchResultPricePriceRangeCopyWith get copyWith =>
      _SearchResultPricePriceRangeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchResultPricePriceRange &&
        this.priceRange == other.priceRange;
  }

  @override
  int get hashCode => Object.hashAll([priceRange]);

  @override
  String toString() => 'SearchResultPricePriceRange(priceRange: ${priceRange})';

  static ZorphyBoundaryResult<SearchResultPricePriceRange> fromWire(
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
      return BoundaryErr<SearchResultPricePriceRange>(
        targetType: 'SearchResultPricePriceRange',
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
        if (!<String>{'priceRange', 'kind'}.contains(key)) {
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
    final Object? raw_priceRange = rawMap['priceRange'];
    PriceRange? _priceRange;
    final map_priceRange = _boundaryObject(
      raw_priceRange,
      priceRangePointer,
      violations,
    );
    if (map_priceRange != null) {
      PriceRange.fromWire(
        map_priceRange,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _priceRange = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, priceRangePointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchResultPricePriceRange>(
        targetType: 'SearchResultPricePriceRange',
        violations: violations,
      );
    }
    return BoundaryOk<SearchResultPricePriceRange>(
      SearchResultPricePriceRange.fromTrusted(priceRange: _priceRange!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchResultPricePriceRange',
      );
    }
    final map = <String, Object?>{'kind': 'search_result_price_price_range'};
    map['priceRange'] = this.priceRange.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<SearchResultPricePriceRange> fromJson(
    Map<String, dynamic> json,
  ) {
    return SearchResultPricePriceRange.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchResultPricePriceRange].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchResultPricePriceRange, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      priceRangePointer => ZorphyLens<SearchResultPricePriceRange, Object?>(
        path: priceRangePointer,
        get: (root) => root.priceRange,
        set: (root, value) => root.copyWith(priceRange: value as PriceRange),
      ),
      _ => null,
    };
  }
}

abstract interface class SearchResultPricePriceRangeCopyWith {
  SearchResultPricePriceRange call({PriceRange? priceRange});
}

final class _SearchResultPricePriceRangeCopyWith
    implements SearchResultPricePriceRangeCopyWith {
  const _SearchResultPricePriceRangeCopyWith(this._value);

  final SearchResultPricePriceRange _value;

  @override
  SearchResultPricePriceRange call({Object? priceRange}) {
    _value;
    return SearchResultPricePriceRange.fromTrusted(
      priceRange: priceRange == null
          ? _value.priceRange
          : priceRange as PriceRange,
    );
  }
}

final class SearchResultPriceSinglePrice extends SearchResultPrice
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const SearchResultPriceSinglePrice.fromTrusted({required this.singlePrice});

  final SinglePrice singlePrice;

  static const SearchResultPriceSinglePriceLenses lenses =
      SearchResultPriceSinglePriceLenses();

  static const ZorphyValueDescriptor<SearchResultPriceSinglePrice> descriptor =
      _SearchResultPriceSinglePriceDescriptor._();

  static const String singlePricePointer = '/singlePrice';

  SearchResultPriceSinglePriceCopyWith get copyWith =>
      _SearchResultPriceSinglePriceCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchResultPriceSinglePrice &&
        this.singlePrice == other.singlePrice;
  }

  @override
  int get hashCode => Object.hashAll([singlePrice]);

  @override
  String toString() =>
      'SearchResultPriceSinglePrice(singlePrice: ${singlePrice})';

  static ZorphyBoundaryResult<SearchResultPriceSinglePrice> fromWire(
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
      return BoundaryErr<SearchResultPriceSinglePrice>(
        targetType: 'SearchResultPriceSinglePrice',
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
        if (!<String>{'singlePrice', 'kind'}.contains(key)) {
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
    final Object? raw_singlePrice = rawMap['singlePrice'];
    SinglePrice? _singlePrice;
    final map_singlePrice = _boundaryObject(
      raw_singlePrice,
      singlePricePointer,
      violations,
    );
    if (map_singlePrice != null) {
      SinglePrice.fromWire(
        map_singlePrice,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _singlePrice = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, singlePricePointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchResultPriceSinglePrice>(
        targetType: 'SearchResultPriceSinglePrice',
        violations: violations,
      );
    }
    return BoundaryOk<SearchResultPriceSinglePrice>(
      SearchResultPriceSinglePrice.fromTrusted(singlePrice: _singlePrice!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchResultPriceSinglePrice',
      );
    }
    final map = <String, Object?>{'kind': 'search_result_price_single_price'};
    map['singlePrice'] = this.singlePrice.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<SearchResultPriceSinglePrice> fromJson(
    Map<String, dynamic> json,
  ) {
    return SearchResultPriceSinglePrice.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchResultPriceSinglePrice].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchResultPriceSinglePrice, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      singlePricePointer => ZorphyLens<SearchResultPriceSinglePrice, Object?>(
        path: singlePricePointer,
        get: (root) => root.singlePrice,
        set: (root, value) => root.copyWith(singlePrice: value as SinglePrice),
      ),
      _ => null,
    };
  }
}

abstract interface class SearchResultPriceSinglePriceCopyWith {
  SearchResultPriceSinglePrice call({SinglePrice? singlePrice});
}

final class _SearchResultPriceSinglePriceCopyWith
    implements SearchResultPriceSinglePriceCopyWith {
  const _SearchResultPriceSinglePriceCopyWith(this._value);

  final SearchResultPriceSinglePrice _value;

  @override
  SearchResultPriceSinglePrice call({Object? singlePrice}) {
    _value;
    return SearchResultPriceSinglePrice.fromTrusted(
      singlePrice: singlePrice == null
          ? _value.singlePrice
          : singlePrice as SinglePrice,
    );
  }
}

class SearchResultPriceMockData {
  SearchResultPriceMockData._();

  static SearchResultPrice single({int seed = 0, int depth = 0}) {
    return switch (seed % 2) {
      0 => SearchResultPricePriceRangeMockData.single(seed: seed, depth: depth),
      1 => SearchResultPriceSinglePriceMockData.single(
        seed: seed,
        depth: depth,
      ),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static SearchResultPrice? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchResultPrice> list({int count = 10}) {
    return List<SearchResultPrice>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchResultPriceWireFixtures {
  SearchResultPriceWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchResultPriceMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(
      Map<String, Object?>.of(base)..remove('kind'),
    ); // missing discriminator
    maps.add(
      Map<String, Object?>.of(base)..['kind'] = '__unknown_discriminator__',
    ); // unknown discriminator
    maps.add(Map<String, Object?>.of(base)..remove('priceRange'));
    final base1 = validMap(seed: 1);
    maps.add(Map<String, Object?>.of(base1)..remove('singlePrice'));
    return maps;
  }
}

class SearchResultPricePriceRangeMockData {
  SearchResultPricePriceRangeMockData._();

  static SearchResultPricePriceRange single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SearchResultPricePriceRangeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SearchResultPricePriceRange.fromTrusted(
      priceRange: PriceRangeMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static SearchResultPricePriceRange? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchResultPricePriceRange> list({int count = 10}) {
    return List<SearchResultPricePriceRange>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchResultPricePriceRangeWireFixtures {
  SearchResultPricePriceRangeWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchResultPricePriceRangeMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('priceRange'));
    return maps;
  }
}

class SearchResultPriceSinglePriceMockData {
  SearchResultPriceSinglePriceMockData._();

  static SearchResultPriceSinglePrice single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SearchResultPriceSinglePriceMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SearchResultPriceSinglePrice.fromTrusted(
      singlePrice: SinglePriceMockData.single(seed: seed, depth: depth + 1),
    );
  }

  static SearchResultPriceSinglePrice? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchResultPriceSinglePrice> list({int count = 10}) {
    return List<SearchResultPriceSinglePrice>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SearchResultPriceSinglePriceWireFixtures {
  SearchResultPriceSinglePriceWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchResultPriceSinglePriceMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('singlePrice'));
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

/// Typed lenses over [SearchResultPricePriceRange] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchResultPricePriceRange.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchResultPricePriceRangeLenses {
  const SearchResultPricePriceRangeLenses();

  ZorphyLens<SearchResultPricePriceRange, PriceRange> get priceRange =>
      const ZorphyLens<SearchResultPricePriceRange, PriceRange>(
        path: SearchResultPricePriceRange.priceRangePointer,
        get: _getPriceRange,
        set: _setPriceRange,
      );

  static PriceRange _getPriceRange(SearchResultPricePriceRange root) =>
      root.priceRange;

  static SearchResultPricePriceRange _setPriceRange(
    SearchResultPricePriceRange root,
    PriceRange value,
  ) => root.copyWith(priceRange: value);
}

/// Typed lenses over [SearchResultPriceSinglePrice] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchResultPriceSinglePrice.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchResultPriceSinglePriceLenses {
  const SearchResultPriceSinglePriceLenses();

  ZorphyLens<SearchResultPriceSinglePrice, SinglePrice> get singlePrice =>
      const ZorphyLens<SearchResultPriceSinglePrice, SinglePrice>(
        path: SearchResultPriceSinglePrice.singlePricePointer,
        get: _getSinglePrice,
        set: _setSinglePrice,
      );

  static SinglePrice _getSinglePrice(SearchResultPriceSinglePrice root) =>
      root.singlePrice;

  static SearchResultPriceSinglePrice _setSinglePrice(
    SearchResultPriceSinglePrice root,
    SinglePrice value,
  ) => root.copyWith(singlePrice: value);
}

/// Typed field descriptors over [SearchResultPricePriceRange] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchResultPricePriceRangeFields.all`.
abstract final class SearchResultPricePriceRangeFields {
  static const ZorphyField<SearchResultPricePriceRange, PriceRange> priceRange =
      ZorphyField<SearchResultPricePriceRange, PriceRange>(
        name: 'priceRange',
        jsonKey: 'priceRange',
        pointer: SearchResultPricePriceRange.priceRangePointer,
        get: _getPriceRange,
        set: _setPriceRange,
      );

  static final List<ZorphyField<SearchResultPricePriceRange, Object?>> all =
      List.unmodifiable([priceRange.asObject]);

  static PriceRange _getPriceRange(SearchResultPricePriceRange root) =>
      root.priceRange;

  static SearchResultPricePriceRange _setPriceRange(
    SearchResultPricePriceRange root,
    PriceRange value,
  ) => root.copyWith(priceRange: value);
}

/// Typed field descriptors over [SearchResultPriceSinglePrice] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchResultPriceSinglePriceFields.all`.
abstract final class SearchResultPriceSinglePriceFields {
  static const ZorphyField<SearchResultPriceSinglePrice, SinglePrice>
  singlePrice = ZorphyField<SearchResultPriceSinglePrice, SinglePrice>(
    name: 'singlePrice',
    jsonKey: 'singlePrice',
    pointer: SearchResultPriceSinglePrice.singlePricePointer,
    get: _getSinglePrice,
    set: _setSinglePrice,
  );

  static final List<ZorphyField<SearchResultPriceSinglePrice, Object?>> all =
      List.unmodifiable([singlePrice.asObject]);

  static SinglePrice _getSinglePrice(SearchResultPriceSinglePrice root) =>
      root.singlePrice;

  static SearchResultPriceSinglePrice _setSinglePrice(
    SearchResultPriceSinglePrice root,
    SinglePrice value,
  ) => root.copyWith(singlePrice: value);
}

/// The reflection-free value descriptor for [SearchResultPricePriceRange] (arrrrny/zorphy#1167).
final class _SearchResultPricePriceRangeDescriptor
    implements ZorphyValueDescriptor<SearchResultPricePriceRange> {
  const _SearchResultPricePriceRangeDescriptor._();

  static final List<ZorphyDescriptorField<SearchResultPricePriceRange, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SearchResultPricePriceRange, Object?>(
      'priceRange',
      (entity) => entity.priceRange,
      (entity, value) => entity.copyWith(priceRange: value as PriceRange),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchResultPricePriceRange.priceRangePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchResultPricePriceRange.priceRangePointer,
  ];

  String get typeName {
    return 'SearchResultPricePriceRange';
  }

  List<ZorphyDescriptorField<SearchResultPricePriceRange, Object?>> get fields {
    return [
      ZorphyDescriptorField<SearchResultPricePriceRange, Object?>(
        'priceRange',
        (entity) => entity.priceRange,
        (entity, value) => entity.copyWith(priceRange: value as PriceRange),
      ),
    ];
  }

  Map<String, Object?> toWire(SearchResultPricePriceRange entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchResultPricePriceRange> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchResultPricePriceRange.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SearchResultPricePriceRange, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SearchResultPricePriceRange, Object?>?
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

/// The reflection-free value descriptor for [SearchResultPriceSinglePrice] (arrrrny/zorphy#1167).
final class _SearchResultPriceSinglePriceDescriptor
    implements ZorphyValueDescriptor<SearchResultPriceSinglePrice> {
  const _SearchResultPriceSinglePriceDescriptor._();

  static final List<
    ZorphyDescriptorField<SearchResultPriceSinglePrice, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<SearchResultPriceSinglePrice, Object?>(
      'singlePrice',
      (entity) => entity.singlePrice,
      (entity, value) => entity.copyWith(singlePrice: value as SinglePrice),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchResultPriceSinglePrice.singlePricePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchResultPriceSinglePrice.singlePricePointer,
  ];

  String get typeName {
    return 'SearchResultPriceSinglePrice';
  }

  List<ZorphyDescriptorField<SearchResultPriceSinglePrice, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<SearchResultPriceSinglePrice, Object?>(
        'singlePrice',
        (entity) => entity.singlePrice,
        (entity, value) => entity.copyWith(singlePrice: value as SinglePrice),
      ),
    ];
  }

  Map<String, Object?> toWire(SearchResultPriceSinglePrice entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchResultPriceSinglePrice> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchResultPriceSinglePrice.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SearchResultPriceSinglePrice, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SearchResultPriceSinglePrice, Object?>?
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

/// The reflection-free value descriptor for [SearchResultPrice] (arrrrny/zorphy#1167).
final class _SearchResultPriceDescriptor
    implements ZorphyValueDescriptor<SearchResultPrice> {
  const _SearchResultPriceDescriptor._();

  static final List<ZorphyDescriptorField<SearchResultPrice, Object?>>
  _descriptorAllFields = [];

  static final List<String> _descriptorPointers = [];

  static final List<String> _descriptorWirePointers = [];

  String get typeName {
    return 'SearchResultPrice';
  }

  List<ZorphyDescriptorField<SearchResultPrice, Object?>> get fields {
    return [];
  }

  Map<String, Object?> toWire(SearchResultPrice entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchResultPrice> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchResultPrice.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SearchResultPrice, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SearchResultPrice, Object?>?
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

extension SearchResultPriceWhenE on SearchResultPrice {
  T when<T>({
    required T Function(SearchResultPricePriceRange)
    searchResultPricePriceRange,
    required T Function(SearchResultPriceSinglePrice)
    searchResultPriceSinglePrice,
  }) {
    return switch (this) {
      SearchResultPricePriceRange value => searchResultPricePriceRange(value),
      SearchResultPriceSinglePrice value => searchResultPriceSinglePrice(value),
    };
  }

  T maybeWhen<T>({
    T Function(SearchResultPricePriceRange)? searchResultPricePriceRange,
    T Function(SearchResultPriceSinglePrice)? searchResultPriceSinglePrice,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is SearchResultPricePriceRange) {
      final callback = searchResultPricePriceRange;
      return callback == null ? orElse() : callback(self);
    }
    if (self is SearchResultPriceSinglePrice) {
      final callback = searchResultPriceSinglePrice;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension SearchResultPricePriceRangeMorphing on SearchResultPricePriceRange {
  SearchResultPriceSinglePrice changeToSearchResultPriceSinglePrice({
    required SinglePrice singlePrice,
  }) {
    return SearchResultPriceSinglePrice.fromTrusted(singlePrice: singlePrice);
  }
}

extension SearchResultPriceSinglePriceMorphing on SearchResultPriceSinglePrice {
  SearchResultPricePriceRange changeToSearchResultPricePriceRange({
    required PriceRange priceRange,
  }) {
    return SearchResultPricePriceRange.fromTrusted(priceRange: priceRange);
  }
}

final class SearchResultPriceWireCodecs {
  SearchResultPriceWireCodecs._();

  static final ZorphyWireCodecTable<SearchResultPrice> table =
      ZorphyWireCodecTable<SearchResultPrice>(
        <ZorphyWireCodecEntry<SearchResultPrice>>[
          ZorphyWireCodecEntry<SearchResultPrice>(
            typeName: 'search_result_price_price_range',
            matches: (Object? value) => value is SearchResultPricePriceRange,
            encode: (SearchResultPrice value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                SearchResultPricePriceRange.fromWire(wire).valueOrNull,
            decodeResult:
                (
                  Map<String, Object?> wire, {
                  ZorphyWireMode? mode,
                  int? maxDepth,
                }) => SearchResultPricePriceRange.fromWire(
                  wire,
                  mode: mode ?? ZorphyWireMode.tolerant,
                  maxDepth: maxDepth ?? 64,
                ),
          ),
          ZorphyWireCodecEntry<SearchResultPrice>(
            typeName: 'search_result_price_single_price',
            matches: (Object? value) => value is SearchResultPriceSinglePrice,
            encode: (SearchResultPrice value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                SearchResultPriceSinglePrice.fromWire(wire).valueOrNull,
            decodeResult:
                (
                  Map<String, Object?> wire, {
                  ZorphyWireMode? mode,
                  int? maxDepth,
                }) => SearchResultPriceSinglePrice.fromWire(
                  wire,
                  mode: mode ?? ZorphyWireMode.tolerant,
                  maxDepth: maxDepth ?? 64,
                ),
          ),
        ],
      );
}
