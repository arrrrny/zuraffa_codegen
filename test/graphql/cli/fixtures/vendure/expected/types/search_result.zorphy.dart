// dart format width=80
part of 'search_result.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class SearchResult
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  SearchResult.fromTrusted({
    required this.inStock,
    required List<String> collectionIds,
    required this.currencyCode,
    required this.description,
    required List<String> facetIds,
    required List<String> facetValueIds,
    required this.price,
    required this.priceWithTax,
    this.productAsset,
    required this.productId,
    required this.productName,
    this.productVariantAsset,
    required this.productVariantId,
    required this.productVariantName,
    required this.score,
    required this.sku,
    required this.slug,
  }) : collectionIds = List<String>.unmodifiable(collectionIds),
       facetIds = List<String>.unmodifiable(facetIds),
       facetValueIds = List<String>.unmodifiable(facetValueIds);

  final bool inStock;

  final List<String> collectionIds;

  final CurrencyCode currencyCode;

  final String description;

  final List<String> facetIds;

  final List<String> facetValueIds;

  final SearchResultPrice price;

  final SearchResultPrice priceWithTax;

  final SearchResultAsset? productAsset;

  final String productId;

  final String productName;

  final SearchResultAsset? productVariantAsset;

  final String productVariantId;

  final String productVariantName;

  final double score;

  final String sku;

  final String slug;

  static const SearchResultLenses lenses = SearchResultLenses();

  static const ZorphyValueDescriptor<SearchResult> descriptor =
      _SearchResultDescriptor._();

  static const String inStockPointer = '/inStock';

  static const String collectionIdsPointer = '/collectionIds';

  static const String currencyCodePointer = '/currencyCode';

  static const String descriptionPointer = '/description';

  static const String facetIdsPointer = '/facetIds';

  static const String facetValueIdsPointer = '/facetValueIds';

  static const String pricePointer = '/price';

  static const String priceWithTaxPointer = '/priceWithTax';

  static const String productAssetPointer = '/productAsset';

  static const String productIdPointer = '/productId';

  static const String productNamePointer = '/productName';

  static const String productVariantAssetPointer = '/productVariantAsset';

  static const String productVariantIdPointer = '/productVariantId';

  static const String productVariantNamePointer = '/productVariantName';

  static const String scorePointer = '/score';

  static const String skuPointer = '/sku';

  static const String slugPointer = '/slug';

  SearchResultCopyWith get copyWith => _SearchResultCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchResult &&
        this.inStock == other.inStock &&
        ZorphyCollections.equals(this.collectionIds, other.collectionIds) &&
        this.currencyCode == other.currencyCode &&
        this.description == other.description &&
        ZorphyCollections.equals(this.facetIds, other.facetIds) &&
        ZorphyCollections.equals(this.facetValueIds, other.facetValueIds) &&
        this.price == other.price &&
        this.priceWithTax == other.priceWithTax &&
        this.productAsset == other.productAsset &&
        this.productId == other.productId &&
        this.productName == other.productName &&
        this.productVariantAsset == other.productVariantAsset &&
        this.productVariantId == other.productVariantId &&
        this.productVariantName == other.productVariantName &&
        this.score == other.score &&
        this.sku == other.sku &&
        this.slug == other.slug;
  }

  @override
  int get hashCode => Object.hashAll([
    inStock,
    ZorphyCollections.hash(collectionIds),
    currencyCode,
    description,
    ZorphyCollections.hash(facetIds),
    ZorphyCollections.hash(facetValueIds),
    price,
    priceWithTax,
    productAsset,
    productId,
    productName,
    productVariantAsset,
    productVariantId,
    productVariantName,
    score,
    sku,
    slug,
  ]);

  @override
  String toString() =>
      'SearchResult(inStock: ${inStock}, collectionIds: ${collectionIds}, currencyCode: ${currencyCode}, description: ${description}, facetIds: ${facetIds}, facetValueIds: ${facetValueIds}, price: ${price}, priceWithTax: ${priceWithTax}, productAsset: ${productAsset}, productId: ${productId}, productName: ${productName}, productVariantAsset: ${productVariantAsset}, productVariantId: ${productVariantId}, productVariantName: ${productVariantName}, score: ${score}, sku: ${sku}, slug: ${slug})';

  static ZorphyBoundaryResult<SearchResult> fromWire(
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
      return BoundaryErr<SearchResult>(
        targetType: 'SearchResult',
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
          'inStock',
          'collectionIds',
          'currencyCode',
          'description',
          'facetIds',
          'facetValueIds',
          'price',
          'priceWithTax',
          'productAsset',
          'productId',
          'productName',
          'productVariantAsset',
          'productVariantId',
          'productVariantName',
          'score',
          'sku',
          'slug',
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
    final Object? raw_inStock = rawMap['inStock'];
    final bool? _inStock = _boundaryAs<bool>(
      raw_inStock,
      inStockPointer,
      violations,
    );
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
    final Object? raw_productAsset = rawMap['productAsset'];
    SearchResultAsset? _productAsset;
    if (raw_productAsset != null) {
      final map_productAsset = _boundaryObject(
        raw_productAsset,
        productAssetPointer,
        violations,
      );
      if (map_productAsset != null) {
        SearchResultAsset.fromWire(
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
    final Object? raw_productVariantAsset = rawMap['productVariantAsset'];
    SearchResultAsset? _productVariantAsset;
    if (raw_productVariantAsset != null) {
      final map_productVariantAsset = _boundaryObject(
        raw_productVariantAsset,
        productVariantAssetPointer,
        violations,
      );
      if (map_productVariantAsset != null) {
        SearchResultAsset.fromWire(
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
    final Object? raw_score = rawMap['score'];
    final double? _score = _boundaryDouble(raw_score, scorePointer, violations);
    final Object? raw_sku = rawMap['sku'];
    final String? _sku = _boundaryAs<String>(raw_sku, skuPointer, violations);
    final Object? raw_slug = rawMap['slug'];
    final String? _slug = _boundaryAs<String>(
      raw_slug,
      slugPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<SearchResult>(
        targetType: 'SearchResult',
        violations: violations,
      );
    }
    return BoundaryOk<SearchResult>(
      SearchResult.fromTrusted(
        inStock: _inStock!,
        collectionIds: _collectionIds!,
        currencyCode: _currencyCode!,
        description: _description!,
        facetIds: _facetIds!,
        facetValueIds: _facetValueIds!,
        price: _price!,
        priceWithTax: _priceWithTax!,
        productAsset: _productAsset,
        productId: _productId!,
        productName: _productName!,
        productVariantAsset: _productVariantAsset,
        productVariantId: _productVariantId!,
        productVariantName: _productVariantName!,
        score: _score!,
        sku: _sku!,
        slug: _slug!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SearchResult',
      );
    }
    final map = <String, Object?>{};
    map['inStock'] = this.inStock;
    map['collectionIds'] = this.collectionIds;
    map['currencyCode'] = this.currencyCode.toWire();
    map['description'] = this.description;
    map['facetIds'] = this.facetIds;
    map['facetValueIds'] = this.facetValueIds;
    map['price'] = this.price.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['priceWithTax'] = this.priceWithTax.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    final _productAsset = this.productAsset;
    if (_productAsset != null) {
      map['productAsset'] = _productAsset.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['productId'] = this.productId;
    map['productName'] = this.productName;
    final _productVariantAsset = this.productVariantAsset;
    if (_productVariantAsset != null) {
      map['productVariantAsset'] = _productVariantAsset.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['productVariantId'] = this.productVariantId;
    map['productVariantName'] = this.productVariantName;
    map['score'] = this.score;
    map['sku'] = this.sku;
    map['slug'] = this.slug;
    return map;
  }

  static ZorphyBoundaryResult<SearchResult> fromJson(
    Map<String, dynamic> json,
  ) {
    return SearchResult.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SearchResult].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SearchResult, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      inStockPointer => ZorphyLens<SearchResult, Object?>(
        path: inStockPointer,
        get: (root) => root.inStock,
        set: (root, value) => root.copyWith(inStock: value as bool),
      ),
      collectionIdsPointer => ZorphyLens<SearchResult, Object?>(
        path: collectionIdsPointer,
        get: (root) => root.collectionIds,
        set: (root, value) =>
            root.copyWith(collectionIds: value as List<String>),
      ),
      currencyCodePointer => ZorphyLens<SearchResult, Object?>(
        path: currencyCodePointer,
        get: (root) => root.currencyCode,
        set: (root, value) =>
            root.copyWith(currencyCode: value as CurrencyCode),
      ),
      descriptionPointer => ZorphyLens<SearchResult, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String),
      ),
      facetIdsPointer => ZorphyLens<SearchResult, Object?>(
        path: facetIdsPointer,
        get: (root) => root.facetIds,
        set: (root, value) => root.copyWith(facetIds: value as List<String>),
      ),
      facetValueIdsPointer => ZorphyLens<SearchResult, Object?>(
        path: facetValueIdsPointer,
        get: (root) => root.facetValueIds,
        set: (root, value) =>
            root.copyWith(facetValueIds: value as List<String>),
      ),
      pricePointer => ZorphyLens<SearchResult, Object?>(
        path: pricePointer,
        get: (root) => root.price,
        set: (root, value) => root.copyWith(price: value as SearchResultPrice),
      ),
      priceWithTaxPointer => ZorphyLens<SearchResult, Object?>(
        path: priceWithTaxPointer,
        get: (root) => root.priceWithTax,
        set: (root, value) =>
            root.copyWith(priceWithTax: value as SearchResultPrice),
      ),
      productAssetPointer => ZorphyLens<SearchResult, Object?>(
        path: productAssetPointer,
        get: (root) => root.productAsset,
        set: (root, value) =>
            root.copyWith(productAsset: value as SearchResultAsset?),
      ),
      productIdPointer => ZorphyLens<SearchResult, Object?>(
        path: productIdPointer,
        get: (root) => root.productId,
        set: (root, value) => root.copyWith(productId: value as String),
      ),
      productNamePointer => ZorphyLens<SearchResult, Object?>(
        path: productNamePointer,
        get: (root) => root.productName,
        set: (root, value) => root.copyWith(productName: value as String),
      ),
      productVariantAssetPointer => ZorphyLens<SearchResult, Object?>(
        path: productVariantAssetPointer,
        get: (root) => root.productVariantAsset,
        set: (root, value) =>
            root.copyWith(productVariantAsset: value as SearchResultAsset?),
      ),
      productVariantIdPointer => ZorphyLens<SearchResult, Object?>(
        path: productVariantIdPointer,
        get: (root) => root.productVariantId,
        set: (root, value) => root.copyWith(productVariantId: value as String),
      ),
      productVariantNamePointer => ZorphyLens<SearchResult, Object?>(
        path: productVariantNamePointer,
        get: (root) => root.productVariantName,
        set: (root, value) =>
            root.copyWith(productVariantName: value as String),
      ),
      scorePointer => ZorphyLens<SearchResult, Object?>(
        path: scorePointer,
        get: (root) => root.score,
        set: (root, value) => root.copyWith(score: value as double),
      ),
      skuPointer => ZorphyLens<SearchResult, Object?>(
        path: skuPointer,
        get: (root) => root.sku,
        set: (root, value) => root.copyWith(sku: value as String),
      ),
      slugPointer => ZorphyLens<SearchResult, Object?>(
        path: slugPointer,
        get: (root) => root.slug,
        set: (root, value) => root.copyWith(slug: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class SearchResultCopyWith {
  SearchResult call({
    bool? inStock,
    List<String>? collectionIds,
    CurrencyCode? currencyCode,
    String? description,
    List<String>? facetIds,
    List<String>? facetValueIds,
    SearchResultPrice? price,
    SearchResultPrice? priceWithTax,
    Object? productAsset = _sentinel,
    String? productId,
    String? productName,
    Object? productVariantAsset = _sentinel,
    String? productVariantId,
    String? productVariantName,
    double? score,
    String? sku,
    String? slug,
  });
}

final class _SearchResultCopyWith implements SearchResultCopyWith {
  const _SearchResultCopyWith(this._value);

  final SearchResult _value;

  @override
  SearchResult call({
    Object? inStock,
    Object? collectionIds,
    Object? currencyCode,
    Object? description,
    Object? facetIds,
    Object? facetValueIds,
    Object? price,
    Object? priceWithTax,
    Object? productAsset = _sentinel,
    Object? productId,
    Object? productName,
    Object? productVariantAsset = _sentinel,
    Object? productVariantId,
    Object? productVariantName,
    Object? score,
    Object? sku,
    Object? slug,
  }) {
    _value;
    return SearchResult.fromTrusted(
      inStock: inStock == null ? _value.inStock : inStock as bool,
      collectionIds: collectionIds == null
          ? _value.collectionIds
          : collectionIds as List<String>,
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
      price: price == null ? _value.price : price as SearchResultPrice,
      priceWithTax: priceWithTax == null
          ? _value.priceWithTax
          : priceWithTax as SearchResultPrice,
      productAsset: _zorphyCopyWithIdentical(productAsset, _sentinel)
          ? _value.productAsset
          : productAsset as SearchResultAsset?,
      productId: productId == null ? _value.productId : productId as String,
      productName: productName == null
          ? _value.productName
          : productName as String,
      productVariantAsset:
          _zorphyCopyWithIdentical(productVariantAsset, _sentinel)
          ? _value.productVariantAsset
          : productVariantAsset as SearchResultAsset?,
      productVariantId: productVariantId == null
          ? _value.productVariantId
          : productVariantId as String,
      productVariantName: productVariantName == null
          ? _value.productVariantName
          : productVariantName as String,
      score: score == null ? _value.score : score as double,
      sku: sku == null ? _value.sku : sku as String,
      slug: slug == null ? _value.slug : slug as String,
    );
  }
}

class SearchResultMockData {
  SearchResultMockData._();

  static SearchResult single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SearchResultMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    throw UnsupportedError(
      'SearchResultMockData has no seedable value: price is SearchResultPrice, which this emitter cannot seed',
    );
  }

  static SearchResult? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SearchResult> list({int count = 10}) {
    return List<SearchResult>.generate(count, (index) => single(seed: index));
  }
}

class SearchResultWireFixtures {
  SearchResultWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SearchResultMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('inStock'));
    maps.add(Map<String, Object?>.of(base)..['inStock'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('collectionIds'));
    maps.add(Map<String, Object?>.of(base)..['collectionIds'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('currencyCode'));
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('facetIds'));
    maps.add(Map<String, Object?>.of(base)..['facetIds'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('facetValueIds'));
    maps.add(Map<String, Object?>.of(base)..['facetValueIds'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('price'));
    maps.add(Map<String, Object?>.of(base)..remove('priceWithTax'));
    maps.add(Map<String, Object?>.of(base)..remove('productId'));
    maps.add(Map<String, Object?>.of(base)..['productId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('productName'));
    maps.add(Map<String, Object?>.of(base)..['productName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('productVariantId'));
    maps.add(Map<String, Object?>.of(base)..['productVariantId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('productVariantName'));
    maps.add(Map<String, Object?>.of(base)..['productVariantName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('score'));
    maps.add(Map<String, Object?>.of(base)..['score'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..remove('sku'));
    maps.add(Map<String, Object?>.of(base)..['sku'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('slug'));
    maps.add(Map<String, Object?>.of(base)..['slug'] = 12345);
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

/// Typed lenses over [SearchResult] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SearchResult.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SearchResultLenses {
  const SearchResultLenses();

  ZorphyLens<SearchResult, bool> get inStock =>
      const ZorphyLens<SearchResult, bool>(
        path: SearchResult.inStockPointer,
        get: _getInStock,
        set: _setInStock,
      );

  static bool _getInStock(SearchResult root) => root.inStock;

  static SearchResult _setInStock(SearchResult root, bool value) =>
      root.copyWith(inStock: value);

  ZorphyLens<SearchResult, List<String>> get collectionIds =>
      const ZorphyLens<SearchResult, List<String>>(
        path: SearchResult.collectionIdsPointer,
        get: _getCollectionIds,
        set: _setCollectionIds,
      );

  static List<String> _getCollectionIds(SearchResult root) =>
      root.collectionIds;

  static SearchResult _setCollectionIds(
    SearchResult root,
    List<String> value,
  ) => root.copyWith(collectionIds: value);

  ZorphyLens<SearchResult, CurrencyCode> get currencyCode =>
      const ZorphyLens<SearchResult, CurrencyCode>(
        path: SearchResult.currencyCodePointer,
        get: _getCurrencyCode,
        set: _setCurrencyCode,
      );

  static CurrencyCode _getCurrencyCode(SearchResult root) => root.currencyCode;

  static SearchResult _setCurrencyCode(SearchResult root, CurrencyCode value) =>
      root.copyWith(currencyCode: value);

  ZorphyLens<SearchResult, String> get description =>
      const ZorphyLens<SearchResult, String>(
        path: SearchResult.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(SearchResult root) => root.description;

  static SearchResult _setDescription(SearchResult root, String value) =>
      root.copyWith(description: value);

  ZorphyLens<SearchResult, List<String>> get facetIds =>
      const ZorphyLens<SearchResult, List<String>>(
        path: SearchResult.facetIdsPointer,
        get: _getFacetIds,
        set: _setFacetIds,
      );

  static List<String> _getFacetIds(SearchResult root) => root.facetIds;

  static SearchResult _setFacetIds(SearchResult root, List<String> value) =>
      root.copyWith(facetIds: value);

  ZorphyLens<SearchResult, List<String>> get facetValueIds =>
      const ZorphyLens<SearchResult, List<String>>(
        path: SearchResult.facetValueIdsPointer,
        get: _getFacetValueIds,
        set: _setFacetValueIds,
      );

  static List<String> _getFacetValueIds(SearchResult root) =>
      root.facetValueIds;

  static SearchResult _setFacetValueIds(
    SearchResult root,
    List<String> value,
  ) => root.copyWith(facetValueIds: value);

  ZorphyLens<SearchResult, SearchResultPrice> get price =>
      const ZorphyLens<SearchResult, SearchResultPrice>(
        path: SearchResult.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static SearchResultPrice _getPrice(SearchResult root) => root.price;

  static SearchResult _setPrice(SearchResult root, SearchResultPrice value) =>
      root.copyWith(price: value);

  ZorphyLens<SearchResult, SearchResultPrice> get priceWithTax =>
      const ZorphyLens<SearchResult, SearchResultPrice>(
        path: SearchResult.priceWithTaxPointer,
        get: _getPriceWithTax,
        set: _setPriceWithTax,
      );

  static SearchResultPrice _getPriceWithTax(SearchResult root) =>
      root.priceWithTax;

  static SearchResult _setPriceWithTax(
    SearchResult root,
    SearchResultPrice value,
  ) => root.copyWith(priceWithTax: value);

  ZorphyLens<SearchResult, SearchResultAsset?> get productAsset =>
      const ZorphyLens<SearchResult, SearchResultAsset?>(
        path: SearchResult.productAssetPointer,
        get: _getProductAsset,
        set: _setProductAsset,
      );

  static SearchResultAsset? _getProductAsset(SearchResult root) =>
      root.productAsset;

  static SearchResult _setProductAsset(
    SearchResult root,
    SearchResultAsset? value,
  ) => root.copyWith(productAsset: value);

  ZorphyLens<SearchResult, String> get productId =>
      const ZorphyLens<SearchResult, String>(
        path: SearchResult.productIdPointer,
        get: _getProductId,
        set: _setProductId,
      );

  static String _getProductId(SearchResult root) => root.productId;

  static SearchResult _setProductId(SearchResult root, String value) =>
      root.copyWith(productId: value);

  ZorphyLens<SearchResult, String> get productName =>
      const ZorphyLens<SearchResult, String>(
        path: SearchResult.productNamePointer,
        get: _getProductName,
        set: _setProductName,
      );

  static String _getProductName(SearchResult root) => root.productName;

  static SearchResult _setProductName(SearchResult root, String value) =>
      root.copyWith(productName: value);

  ZorphyLens<SearchResult, SearchResultAsset?> get productVariantAsset =>
      const ZorphyLens<SearchResult, SearchResultAsset?>(
        path: SearchResult.productVariantAssetPointer,
        get: _getProductVariantAsset,
        set: _setProductVariantAsset,
      );

  static SearchResultAsset? _getProductVariantAsset(SearchResult root) =>
      root.productVariantAsset;

  static SearchResult _setProductVariantAsset(
    SearchResult root,
    SearchResultAsset? value,
  ) => root.copyWith(productVariantAsset: value);

  ZorphyLens<SearchResult, String> get productVariantId =>
      const ZorphyLens<SearchResult, String>(
        path: SearchResult.productVariantIdPointer,
        get: _getProductVariantId,
        set: _setProductVariantId,
      );

  static String _getProductVariantId(SearchResult root) =>
      root.productVariantId;

  static SearchResult _setProductVariantId(SearchResult root, String value) =>
      root.copyWith(productVariantId: value);

  ZorphyLens<SearchResult, String> get productVariantName =>
      const ZorphyLens<SearchResult, String>(
        path: SearchResult.productVariantNamePointer,
        get: _getProductVariantName,
        set: _setProductVariantName,
      );

  static String _getProductVariantName(SearchResult root) =>
      root.productVariantName;

  static SearchResult _setProductVariantName(SearchResult root, String value) =>
      root.copyWith(productVariantName: value);

  ZorphyLens<SearchResult, double> get score =>
      const ZorphyLens<SearchResult, double>(
        path: SearchResult.scorePointer,
        get: _getScore,
        set: _setScore,
      );

  static double _getScore(SearchResult root) => root.score;

  static SearchResult _setScore(SearchResult root, double value) =>
      root.copyWith(score: value);

  ZorphyLens<SearchResult, String> get sku =>
      const ZorphyLens<SearchResult, String>(
        path: SearchResult.skuPointer,
        get: _getSku,
        set: _setSku,
      );

  static String _getSku(SearchResult root) => root.sku;

  static SearchResult _setSku(SearchResult root, String value) =>
      root.copyWith(sku: value);

  ZorphyLens<SearchResult, String> get slug =>
      const ZorphyLens<SearchResult, String>(
        path: SearchResult.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static String _getSlug(SearchResult root) => root.slug;

  static SearchResult _setSlug(SearchResult root, String value) =>
      root.copyWith(slug: value);
}

/// Typed field descriptors over [SearchResult] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SearchResultFields.all`.
abstract final class SearchResultFields {
  static const ZorphyField<SearchResult, bool> inStock =
      ZorphyField<SearchResult, bool>(
        name: 'inStock',
        jsonKey: 'inStock',
        pointer: SearchResult.inStockPointer,
        get: _getInStock,
        set: _setInStock,
      );

  static const ZorphyField<SearchResult, List<String>> collectionIds =
      ZorphyField<SearchResult, List<String>>(
        name: 'collectionIds',
        jsonKey: 'collectionIds',
        pointer: SearchResult.collectionIdsPointer,
        get: _getCollectionIds,
        set: _setCollectionIds,
      );

  static const ZorphyField<SearchResult, CurrencyCode> currencyCode =
      ZorphyField<SearchResult, CurrencyCode>(
        name: 'currencyCode',
        jsonKey: 'currencyCode',
        pointer: SearchResult.currencyCodePointer,
        get: _getCurrencyCode,
        set: _setCurrencyCode,
      );

  static const ZorphyField<SearchResult, String> description =
      ZorphyField<SearchResult, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: SearchResult.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<SearchResult, List<String>> facetIds =
      ZorphyField<SearchResult, List<String>>(
        name: 'facetIds',
        jsonKey: 'facetIds',
        pointer: SearchResult.facetIdsPointer,
        get: _getFacetIds,
        set: _setFacetIds,
      );

  static const ZorphyField<SearchResult, List<String>> facetValueIds =
      ZorphyField<SearchResult, List<String>>(
        name: 'facetValueIds',
        jsonKey: 'facetValueIds',
        pointer: SearchResult.facetValueIdsPointer,
        get: _getFacetValueIds,
        set: _setFacetValueIds,
      );

  static const ZorphyField<SearchResult, SearchResultPrice> price =
      ZorphyField<SearchResult, SearchResultPrice>(
        name: 'price',
        jsonKey: 'price',
        pointer: SearchResult.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static const ZorphyField<SearchResult, SearchResultPrice> priceWithTax =
      ZorphyField<SearchResult, SearchResultPrice>(
        name: 'priceWithTax',
        jsonKey: 'priceWithTax',
        pointer: SearchResult.priceWithTaxPointer,
        get: _getPriceWithTax,
        set: _setPriceWithTax,
      );

  static const ZorphyField<SearchResult, SearchResultAsset?> productAsset =
      ZorphyField<SearchResult, SearchResultAsset?>(
        name: 'productAsset',
        jsonKey: 'productAsset',
        pointer: SearchResult.productAssetPointer,
        get: _getProductAsset,
        set: _setProductAsset,
      );

  static const ZorphyField<SearchResult, String> productId =
      ZorphyField<SearchResult, String>(
        name: 'productId',
        jsonKey: 'productId',
        pointer: SearchResult.productIdPointer,
        get: _getProductId,
        set: _setProductId,
      );

  static const ZorphyField<SearchResult, String> productName =
      ZorphyField<SearchResult, String>(
        name: 'productName',
        jsonKey: 'productName',
        pointer: SearchResult.productNamePointer,
        get: _getProductName,
        set: _setProductName,
      );

  static const ZorphyField<SearchResult, SearchResultAsset?>
  productVariantAsset = ZorphyField<SearchResult, SearchResultAsset?>(
    name: 'productVariantAsset',
    jsonKey: 'productVariantAsset',
    pointer: SearchResult.productVariantAssetPointer,
    get: _getProductVariantAsset,
    set: _setProductVariantAsset,
  );

  static const ZorphyField<SearchResult, String> productVariantId =
      ZorphyField<SearchResult, String>(
        name: 'productVariantId',
        jsonKey: 'productVariantId',
        pointer: SearchResult.productVariantIdPointer,
        get: _getProductVariantId,
        set: _setProductVariantId,
      );

  static const ZorphyField<SearchResult, String> productVariantName =
      ZorphyField<SearchResult, String>(
        name: 'productVariantName',
        jsonKey: 'productVariantName',
        pointer: SearchResult.productVariantNamePointer,
        get: _getProductVariantName,
        set: _setProductVariantName,
      );

  static const ZorphyField<SearchResult, double> score =
      ZorphyField<SearchResult, double>(
        name: 'score',
        jsonKey: 'score',
        pointer: SearchResult.scorePointer,
        get: _getScore,
        set: _setScore,
      );

  static const ZorphyField<SearchResult, String> sku =
      ZorphyField<SearchResult, String>(
        name: 'sku',
        jsonKey: 'sku',
        pointer: SearchResult.skuPointer,
        get: _getSku,
        set: _setSku,
      );

  static const ZorphyField<SearchResult, String> slug =
      ZorphyField<SearchResult, String>(
        name: 'slug',
        jsonKey: 'slug',
        pointer: SearchResult.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static final List<ZorphyField<SearchResult, Object?>> all = List.unmodifiable(
    [
      inStock.asObject,
      collectionIds.asObject,
      currencyCode.asObject,
      description.asObject,
      facetIds.asObject,
      facetValueIds.asObject,
      price.asObject,
      priceWithTax.asObject,
      productAsset.asObject,
      productId.asObject,
      productName.asObject,
      productVariantAsset.asObject,
      productVariantId.asObject,
      productVariantName.asObject,
      score.asObject,
      sku.asObject,
      slug.asObject,
    ],
  );

  static bool _getInStock(SearchResult root) => root.inStock;

  static SearchResult _setInStock(SearchResult root, bool value) =>
      root.copyWith(inStock: value);

  static List<String> _getCollectionIds(SearchResult root) =>
      root.collectionIds;

  static SearchResult _setCollectionIds(
    SearchResult root,
    List<String> value,
  ) => root.copyWith(collectionIds: value);

  static CurrencyCode _getCurrencyCode(SearchResult root) => root.currencyCode;

  static SearchResult _setCurrencyCode(SearchResult root, CurrencyCode value) =>
      root.copyWith(currencyCode: value);

  static String _getDescription(SearchResult root) => root.description;

  static SearchResult _setDescription(SearchResult root, String value) =>
      root.copyWith(description: value);

  static List<String> _getFacetIds(SearchResult root) => root.facetIds;

  static SearchResult _setFacetIds(SearchResult root, List<String> value) =>
      root.copyWith(facetIds: value);

  static List<String> _getFacetValueIds(SearchResult root) =>
      root.facetValueIds;

  static SearchResult _setFacetValueIds(
    SearchResult root,
    List<String> value,
  ) => root.copyWith(facetValueIds: value);

  static SearchResultPrice _getPrice(SearchResult root) => root.price;

  static SearchResult _setPrice(SearchResult root, SearchResultPrice value) =>
      root.copyWith(price: value);

  static SearchResultPrice _getPriceWithTax(SearchResult root) =>
      root.priceWithTax;

  static SearchResult _setPriceWithTax(
    SearchResult root,
    SearchResultPrice value,
  ) => root.copyWith(priceWithTax: value);

  static SearchResultAsset? _getProductAsset(SearchResult root) =>
      root.productAsset;

  static SearchResult _setProductAsset(
    SearchResult root,
    SearchResultAsset? value,
  ) => root.copyWith(productAsset: value);

  static String _getProductId(SearchResult root) => root.productId;

  static SearchResult _setProductId(SearchResult root, String value) =>
      root.copyWith(productId: value);

  static String _getProductName(SearchResult root) => root.productName;

  static SearchResult _setProductName(SearchResult root, String value) =>
      root.copyWith(productName: value);

  static SearchResultAsset? _getProductVariantAsset(SearchResult root) =>
      root.productVariantAsset;

  static SearchResult _setProductVariantAsset(
    SearchResult root,
    SearchResultAsset? value,
  ) => root.copyWith(productVariantAsset: value);

  static String _getProductVariantId(SearchResult root) =>
      root.productVariantId;

  static SearchResult _setProductVariantId(SearchResult root, String value) =>
      root.copyWith(productVariantId: value);

  static String _getProductVariantName(SearchResult root) =>
      root.productVariantName;

  static SearchResult _setProductVariantName(SearchResult root, String value) =>
      root.copyWith(productVariantName: value);

  static double _getScore(SearchResult root) => root.score;

  static SearchResult _setScore(SearchResult root, double value) =>
      root.copyWith(score: value);

  static String _getSku(SearchResult root) => root.sku;

  static SearchResult _setSku(SearchResult root, String value) =>
      root.copyWith(sku: value);

  static String _getSlug(SearchResult root) => root.slug;

  static SearchResult _setSlug(SearchResult root, String value) =>
      root.copyWith(slug: value);
}

/// The reflection-free value descriptor for [SearchResult] (arrrrny/zorphy#1167).
final class _SearchResultDescriptor
    implements ZorphyValueDescriptor<SearchResult> {
  const _SearchResultDescriptor._();

  static final List<ZorphyDescriptorField<SearchResult, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SearchResult, Object?>(
      'inStock',
      (entity) => entity.inStock,
      (entity, value) => entity.copyWith(inStock: value as bool),
    )),
    (ZorphyDescriptorField<SearchResult, Object?>(
      'collectionIds',
      (entity) => entity.collectionIds,
      (entity, value) => entity.copyWith(collectionIds: value as List<String>),
    )),
    (ZorphyDescriptorField<SearchResult, Object?>(
      'currencyCode',
      (entity) => entity.currencyCode,
      (entity, value) => entity.copyWith(currencyCode: value as CurrencyCode),
    )),
    (ZorphyDescriptorField<SearchResult, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<SearchResult, Object?>(
      'facetIds',
      (entity) => entity.facetIds,
      (entity, value) => entity.copyWith(facetIds: value as List<String>),
    )),
    (ZorphyDescriptorField<SearchResult, Object?>(
      'facetValueIds',
      (entity) => entity.facetValueIds,
      (entity, value) => entity.copyWith(facetValueIds: value as List<String>),
    )),
    (ZorphyDescriptorField<SearchResult, Object?>(
      'price',
      (entity) => entity.price,
      (entity, value) => entity.copyWith(price: value as SearchResultPrice),
    )),
    (ZorphyDescriptorField<SearchResult, Object?>(
      'priceWithTax',
      (entity) => entity.priceWithTax,
      (entity, value) =>
          entity.copyWith(priceWithTax: value as SearchResultPrice),
    )),
    (ZorphyDescriptorField<SearchResult, Object?>(
      'productAsset',
      (entity) => entity.productAsset,
      (entity, value) =>
          entity.copyWith(productAsset: value as SearchResultAsset?),
    )),
    (ZorphyDescriptorField<SearchResult, Object?>(
      'productId',
      (entity) => entity.productId,
      (entity, value) => entity.copyWith(productId: value as String),
    )),
    (ZorphyDescriptorField<SearchResult, Object?>(
      'productName',
      (entity) => entity.productName,
      (entity, value) => entity.copyWith(productName: value as String),
    )),
    (ZorphyDescriptorField<SearchResult, Object?>(
      'productVariantAsset',
      (entity) => entity.productVariantAsset,
      (entity, value) =>
          entity.copyWith(productVariantAsset: value as SearchResultAsset?),
    )),
    (ZorphyDescriptorField<SearchResult, Object?>(
      'productVariantId',
      (entity) => entity.productVariantId,
      (entity, value) => entity.copyWith(productVariantId: value as String),
    )),
    (ZorphyDescriptorField<SearchResult, Object?>(
      'productVariantName',
      (entity) => entity.productVariantName,
      (entity, value) => entity.copyWith(productVariantName: value as String),
    )),
    (ZorphyDescriptorField<SearchResult, Object?>(
      'score',
      (entity) => entity.score,
      (entity, value) => entity.copyWith(score: value as double),
    )),
    (ZorphyDescriptorField<SearchResult, Object?>(
      'sku',
      (entity) => entity.sku,
      (entity, value) => entity.copyWith(sku: value as String),
    )),
    (ZorphyDescriptorField<SearchResult, Object?>(
      'slug',
      (entity) => entity.slug,
      (entity, value) => entity.copyWith(slug: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SearchResult.inStockPointer,
    SearchResult.collectionIdsPointer,
    SearchResult.currencyCodePointer,
    SearchResult.descriptionPointer,
    SearchResult.facetIdsPointer,
    SearchResult.facetValueIdsPointer,
    SearchResult.pricePointer,
    SearchResult.priceWithTaxPointer,
    SearchResult.productAssetPointer,
    SearchResult.productIdPointer,
    SearchResult.productNamePointer,
    SearchResult.productVariantAssetPointer,
    SearchResult.productVariantIdPointer,
    SearchResult.productVariantNamePointer,
    SearchResult.scorePointer,
    SearchResult.skuPointer,
    SearchResult.slugPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SearchResult.inStockPointer,
    SearchResult.collectionIdsPointer,
    SearchResult.currencyCodePointer,
    SearchResult.descriptionPointer,
    SearchResult.facetIdsPointer,
    SearchResult.facetValueIdsPointer,
    SearchResult.pricePointer,
    SearchResult.priceWithTaxPointer,
    SearchResult.productAssetPointer,
    SearchResult.productIdPointer,
    SearchResult.productNamePointer,
    SearchResult.productVariantAssetPointer,
    SearchResult.productVariantIdPointer,
    SearchResult.productVariantNamePointer,
    SearchResult.scorePointer,
    SearchResult.skuPointer,
    SearchResult.slugPointer,
  ];

  String get typeName {
    return 'SearchResult';
  }

  List<ZorphyDescriptorField<SearchResult, Object?>> get fields {
    return [
      ZorphyDescriptorField<SearchResult, Object?>(
        'inStock',
        (entity) => entity.inStock,
        (entity, value) => entity.copyWith(inStock: value as bool),
      ),
      ZorphyDescriptorField<SearchResult, Object?>(
        'collectionIds',
        (entity) => entity.collectionIds,
        (entity, value) =>
            entity.copyWith(collectionIds: value as List<String>),
      ),
      ZorphyDescriptorField<SearchResult, Object?>(
        'currencyCode',
        (entity) => entity.currencyCode,
        (entity, value) => entity.copyWith(currencyCode: value as CurrencyCode),
      ),
      ZorphyDescriptorField<SearchResult, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<SearchResult, Object?>(
        'facetIds',
        (entity) => entity.facetIds,
        (entity, value) => entity.copyWith(facetIds: value as List<String>),
      ),
      ZorphyDescriptorField<SearchResult, Object?>(
        'facetValueIds',
        (entity) => entity.facetValueIds,
        (entity, value) =>
            entity.copyWith(facetValueIds: value as List<String>),
      ),
      ZorphyDescriptorField<SearchResult, Object?>(
        'price',
        (entity) => entity.price,
        (entity, value) => entity.copyWith(price: value as SearchResultPrice),
      ),
      ZorphyDescriptorField<SearchResult, Object?>(
        'priceWithTax',
        (entity) => entity.priceWithTax,
        (entity, value) =>
            entity.copyWith(priceWithTax: value as SearchResultPrice),
      ),
      ZorphyDescriptorField<SearchResult, Object?>(
        'productAsset',
        (entity) => entity.productAsset,
        (entity, value) =>
            entity.copyWith(productAsset: value as SearchResultAsset?),
      ),
      ZorphyDescriptorField<SearchResult, Object?>(
        'productId',
        (entity) => entity.productId,
        (entity, value) => entity.copyWith(productId: value as String),
      ),
      ZorphyDescriptorField<SearchResult, Object?>(
        'productName',
        (entity) => entity.productName,
        (entity, value) => entity.copyWith(productName: value as String),
      ),
      ZorphyDescriptorField<SearchResult, Object?>(
        'productVariantAsset',
        (entity) => entity.productVariantAsset,
        (entity, value) =>
            entity.copyWith(productVariantAsset: value as SearchResultAsset?),
      ),
      ZorphyDescriptorField<SearchResult, Object?>(
        'productVariantId',
        (entity) => entity.productVariantId,
        (entity, value) => entity.copyWith(productVariantId: value as String),
      ),
      ZorphyDescriptorField<SearchResult, Object?>(
        'productVariantName',
        (entity) => entity.productVariantName,
        (entity, value) => entity.copyWith(productVariantName: value as String),
      ),
      ZorphyDescriptorField<SearchResult, Object?>(
        'score',
        (entity) => entity.score,
        (entity, value) => entity.copyWith(score: value as double),
      ),
      ZorphyDescriptorField<SearchResult, Object?>(
        'sku',
        (entity) => entity.sku,
        (entity, value) => entity.copyWith(sku: value as String),
      ),
      ZorphyDescriptorField<SearchResult, Object?>(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(SearchResult entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SearchResult> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SearchResult.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<SearchResult, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SearchResult, Object?>? _descriptorByPointer(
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
