// dart format width=80
part of 'product_variant.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ProductVariant
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  ProductVariant.fromTrusted({
    required List<Asset> assets,
    required this.createdAt,
    required this.currencyCode,
    this.customFields,
    required List<FacetValue> facetValues,
    this.featuredAsset,
    required this.id,
    required this.languageCode,
    required this.name,
    required List<ProductOption> options,
    required this.price,
    required this.priceWithTax,
    required this.product,
    required this.productId,
    required this.sku,
    required this.stockLevel,
    required this.taxCategory,
    required this.taxRateApplied,
    required List<ProductVariantTranslation> translations,
    required this.updatedAt,
  }) : assets = List<Asset>.unmodifiable(assets),
       facetValues = List<FacetValue>.unmodifiable(facetValues),
       options = List<ProductOption>.unmodifiable(options),
       translations = List<ProductVariantTranslation>.unmodifiable(
         translations,
       );

  final List<Asset> assets;

  final DateTime createdAt;

  final CurrencyCode currencyCode;

  final Object? customFields;

  final List<FacetValue> facetValues;

  final Asset? featuredAsset;

  final String id;

  final LanguageCode languageCode;

  final String name;

  final List<ProductOption> options;

  final ZfaMoney price;

  final ZfaMoney priceWithTax;

  final Product product;

  final String productId;

  final String sku;

  final String stockLevel;

  final TaxCategory taxCategory;

  final TaxRate taxRateApplied;

  final List<ProductVariantTranslation> translations;

  final DateTime updatedAt;

  static const ProductVariantLenses lenses = ProductVariantLenses();

  static const ZorphySingleKeyDescriptor<ProductVariant> descriptor =
      _ProductVariantDescriptor._();

  static const String assetsPointer = '/assets';

  static const String createdAtPointer = '/createdAt';

  static const String currencyCodePointer = '/currencyCode';

  static const String customFieldsPointer = '/customFields';

  static const String facetValuesPointer = '/facetValues';

  static const String featuredAssetPointer = '/featuredAsset';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String optionsPointer = '/options';

  static const String pricePointer = '/price';

  static const String priceWithTaxPointer = '/priceWithTax';

  static const String productPointer = '/product';

  static const String productIdPointer = '/productId';

  static const String skuPointer = '/sku';

  static const String stockLevelPointer = '/stockLevel';

  static const String taxCategoryPointer = '/taxCategory';

  static const String taxRateAppliedPointer = '/taxRateApplied';

  static const String translationsPointer = '/translations';

  static const String updatedAtPointer = '/updatedAt';

  ProductVariantCopyWith get copyWith => _ProductVariantCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductVariant &&
        ZorphyCollections.equals(this.assets, other.assets) &&
        this.createdAt == other.createdAt &&
        this.currencyCode == other.currencyCode &&
        this.customFields == other.customFields &&
        ZorphyCollections.equals(this.facetValues, other.facetValues) &&
        this.featuredAsset == other.featuredAsset &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        ZorphyCollections.equals(this.options, other.options) &&
        this.price == other.price &&
        this.priceWithTax == other.priceWithTax &&
        this.product == other.product &&
        this.productId == other.productId &&
        this.sku == other.sku &&
        this.stockLevel == other.stockLevel &&
        this.taxCategory == other.taxCategory &&
        this.taxRateApplied == other.taxRateApplied &&
        ZorphyCollections.equals(this.translations, other.translations) &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(assets),
    createdAt,
    currencyCode,
    customFields,
    ZorphyCollections.hash(facetValues),
    featuredAsset,
    id,
    languageCode,
    name,
    ZorphyCollections.hash(options),
    price,
    priceWithTax,
    product,
    productId,
    sku,
    stockLevel,
    taxCategory,
    taxRateApplied,
    ZorphyCollections.hash(translations),
    updatedAt,
  ]);

  @override
  String toString() =>
      'ProductVariant(assets: ${assets}, createdAt: ${createdAt}, currencyCode: ${currencyCode}, customFields: ${customFields}, facetValues: ${facetValues}, featuredAsset: ${featuredAsset}, id: ${id}, languageCode: ${languageCode}, name: ${name}, options: ${options}, price: ${price}, priceWithTax: ${priceWithTax}, product: ${product}, productId: ${productId}, sku: ${sku}, stockLevel: ${stockLevel}, taxCategory: ${taxCategory}, taxRateApplied: ${taxRateApplied}, translations: ${translations}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<ProductVariant> fromWire(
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
      return BoundaryErr<ProductVariant>(
        targetType: 'ProductVariant',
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
          'assets',
          'createdAt',
          'currencyCode',
          'customFields',
          'facetValues',
          'featuredAsset',
          'id',
          'languageCode',
          'name',
          'options',
          'price',
          'priceWithTax',
          'product',
          'productId',
          'sku',
          'stockLevel',
          'taxCategory',
          'taxRateApplied',
          'translations',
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
    final Object? raw_assets = rawMap['assets'];
    List<Asset>? _assets;
    final list_assets = _boundaryList(raw_assets, assetsPointer, violations);
    if (list_assets != null) {
      final decoded_assets = <Asset>[];
      for (var i = 0; i < list_assets.length; i++) {
        final path_assets = assetsPointer + '[$i]';
        final element_assets = _boundaryObject(
          list_assets[i],
          path_assets,
          violations,
        );
        if (element_assets != null) {
          Asset.fromWire(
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
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
      violations,
    );
    final Object? raw_currencyCode = rawMap['currencyCode'];
    final CurrencyCode? _currencyCode =
        ZorphyPatchWire.enumByName<CurrencyCode>(
          CurrencyCode.values,
          raw_currencyCode,
          currencyCodePointer,
          violations,
        );
    final Object? raw_customFields = rawMap['customFields'];
    Object? _customFields;
    if (raw_customFields != null) {
      _customFields = _boundaryAs<Object>(
        raw_customFields,
        customFieldsPointer,
        violations,
      );
    }
    final Object? raw_facetValues = rawMap['facetValues'];
    List<FacetValue>? _facetValues;
    final list_facetValues = _boundaryList(
      raw_facetValues,
      facetValuesPointer,
      violations,
    );
    if (list_facetValues != null) {
      final decoded_facetValues = <FacetValue>[];
      for (var i = 0; i < list_facetValues.length; i++) {
        final path_facetValues = facetValuesPointer + '[$i]';
        final element_facetValues = _boundaryObject(
          list_facetValues[i],
          path_facetValues,
          violations,
        );
        if (element_facetValues != null) {
          FacetValue.fromWire(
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
    final Object? raw_featuredAsset = rawMap['featuredAsset'];
    Asset? _featuredAsset;
    if (raw_featuredAsset != null) {
      final map_featuredAsset = _boundaryObject(
        raw_featuredAsset,
        featuredAssetPointer,
        violations,
      );
      if (map_featuredAsset != null) {
        Asset.fromWire(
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_languageCode = rawMap['languageCode'];
    final LanguageCode? _languageCode =
        ZorphyPatchWire.enumByName<LanguageCode>(
          LanguageCode.values,
          raw_languageCode,
          languageCodePointer,
          violations,
        );
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_options = rawMap['options'];
    List<ProductOption>? _options;
    final list_options = _boundaryList(raw_options, optionsPointer, violations);
    if (list_options != null) {
      final decoded_options = <ProductOption>[];
      for (var i = 0; i < list_options.length; i++) {
        final path_options = optionsPointer + '[$i]';
        final element_options = _boundaryObject(
          list_options[i],
          path_options,
          violations,
        );
        if (element_options != null) {
          ProductOption.fromWire(
            element_options,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_options.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_options),
            ),
          );
        }
      }
      _options = decoded_options;
    }
    final Object? raw_price = rawMap['price'];
    ZfaMoney? _price;
    final map_price = _boundaryObject(raw_price, pricePointer, violations);
    if (map_price != null) {
      ZfaMoney.fromWire(
        map_price,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _price = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, pricePointer)),
      );
    }
    final Object? raw_priceWithTax = rawMap['priceWithTax'];
    ZfaMoney? _priceWithTax;
    final map_priceWithTax = _boundaryObject(
      raw_priceWithTax,
      priceWithTaxPointer,
      violations,
    );
    if (map_priceWithTax != null) {
      ZfaMoney.fromWire(
        map_priceWithTax,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _priceWithTax = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, priceWithTaxPointer),
        ),
      );
    }
    final Object? raw_product = rawMap['product'];
    Product? _product;
    final map_product = _boundaryObject(
      raw_product,
      productPointer,
      violations,
    );
    if (map_product != null) {
      Product.fromWire(
        map_product,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _product = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, productPointer),
        ),
      );
    }
    final Object? raw_productId = rawMap['productId'];
    final String? _productId = _boundaryAs<String>(
      raw_productId,
      productIdPointer,
      violations,
    );
    final Object? raw_sku = rawMap['sku'];
    final String? _sku = _boundaryAs<String>(raw_sku, skuPointer, violations);
    final Object? raw_stockLevel = rawMap['stockLevel'];
    final String? _stockLevel = _boundaryAs<String>(
      raw_stockLevel,
      stockLevelPointer,
      violations,
    );
    final Object? raw_taxCategory = rawMap['taxCategory'];
    TaxCategory? _taxCategory;
    final map_taxCategory = _boundaryObject(
      raw_taxCategory,
      taxCategoryPointer,
      violations,
    );
    if (map_taxCategory != null) {
      TaxCategory.fromWire(
        map_taxCategory,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _taxCategory = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, taxCategoryPointer),
        ),
      );
    }
    final Object? raw_taxRateApplied = rawMap['taxRateApplied'];
    TaxRate? _taxRateApplied;
    final map_taxRateApplied = _boundaryObject(
      raw_taxRateApplied,
      taxRateAppliedPointer,
      violations,
    );
    if (map_taxRateApplied != null) {
      TaxRate.fromWire(
        map_taxRateApplied,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _taxRateApplied = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, taxRateAppliedPointer),
        ),
      );
    }
    final Object? raw_translations = rawMap['translations'];
    List<ProductVariantTranslation>? _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations = <ProductVariantTranslation>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          ProductVariantTranslation.fromWire(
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
    final Object? raw_updatedAt = rawMap['updatedAt'];
    final DateTime? _updatedAt = _boundaryDateTime(
      raw_updatedAt,
      updatedAtPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ProductVariant>(
        targetType: 'ProductVariant',
        violations: violations,
      );
    }
    return BoundaryOk<ProductVariant>(
      ProductVariant.fromTrusted(
        assets: _assets!,
        createdAt: _createdAt!,
        currencyCode: _currencyCode!,
        customFields: _customFields,
        facetValues: _facetValues!,
        featuredAsset: _featuredAsset,
        id: _id!,
        languageCode: _languageCode!,
        name: _name!,
        options: _options!,
        price: _price!,
        priceWithTax: _priceWithTax!,
        product: _product!,
        productId: _productId!,
        sku: _sku!,
        stockLevel: _stockLevel!,
        taxCategory: _taxCategory!,
        taxRateApplied: _taxRateApplied!,
        translations: _translations!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ProductVariant',
      );
    }
    final map = <String, Object?>{};
    map['assets'] = this.assets
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['createdAt'] = this.createdAt.toIso8601String();
    map['currencyCode'] = this.currencyCode.name;
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['facetValues'] = this.facetValues
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _featuredAsset = this.featuredAsset;
    if (_featuredAsset != null) {
      map['featuredAsset'] = _featuredAsset.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['id'] = this.id;
    map['languageCode'] = this.languageCode.name;
    map['name'] = this.name;
    map['options'] = this.options
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['price'] = this.price.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['priceWithTax'] = this.priceWithTax.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['product'] = this.product.toWire(depth: depth + 1, maxDepth: maxDepth);
    map['productId'] = this.productId;
    map['sku'] = this.sku;
    map['stockLevel'] = this.stockLevel;
    map['taxCategory'] = this.taxCategory.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['taxRateApplied'] = this.taxRateApplied.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<ProductVariant> fromJson(
    Map<String, dynamic> json,
  ) {
    return ProductVariant.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProductVariant].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProductVariant, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/product/')) {
        final nested = Product.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<ProductVariant, Product>(
          path: productPointer,
          get: (root) => root.product,
          set: (root, value) => root.copyWith(product: value),
        ).then(nested);
      }
      if (pointer.startsWith('/taxCategory/')) {
        final nested = TaxCategory.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<ProductVariant, TaxCategory>(
          path: taxCategoryPointer,
          get: (root) => root.taxCategory,
          set: (root, value) => root.copyWith(taxCategory: value),
        ).then(nested);
      }
      if (pointer.startsWith('/taxRateApplied/')) {
        final nested = TaxRate.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<ProductVariant, TaxRate>(
          path: taxRateAppliedPointer,
          get: (root) => root.taxRateApplied,
          set: (root, value) => root.copyWith(taxRateApplied: value),
        ).then(nested);
      }
    }
    return switch (pointer) {
      assetsPointer => ZorphyLens<ProductVariant, Object?>(
        path: assetsPointer,
        get: (root) => root.assets,
        set: (root, value) => root.copyWith(assets: value as List<Asset>),
      ),
      createdAtPointer => ZorphyLens<ProductVariant, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      currencyCodePointer => ZorphyLens<ProductVariant, Object?>(
        path: currencyCodePointer,
        get: (root) => root.currencyCode,
        set: (root, value) =>
            root.copyWith(currencyCode: value as CurrencyCode),
      ),
      customFieldsPointer => ZorphyLens<ProductVariant, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      facetValuesPointer => ZorphyLens<ProductVariant, Object?>(
        path: facetValuesPointer,
        get: (root) => root.facetValues,
        set: (root, value) =>
            root.copyWith(facetValues: value as List<FacetValue>),
      ),
      featuredAssetPointer => ZorphyLens<ProductVariant, Object?>(
        path: featuredAssetPointer,
        get: (root) => root.featuredAsset,
        set: (root, value) => root.copyWith(featuredAsset: value as Asset?),
      ),
      idPointer => ZorphyLens<ProductVariant, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      languageCodePointer => ZorphyLens<ProductVariant, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      namePointer => ZorphyLens<ProductVariant, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      optionsPointer => ZorphyLens<ProductVariant, Object?>(
        path: optionsPointer,
        get: (root) => root.options,
        set: (root, value) =>
            root.copyWith(options: value as List<ProductOption>),
      ),
      pricePointer => ZorphyLens<ProductVariant, Object?>(
        path: pricePointer,
        get: (root) => root.price,
        set: (root, value) => root.copyWith(price: value as ZfaMoney),
      ),
      priceWithTaxPointer => ZorphyLens<ProductVariant, Object?>(
        path: priceWithTaxPointer,
        get: (root) => root.priceWithTax,
        set: (root, value) => root.copyWith(priceWithTax: value as ZfaMoney),
      ),
      productPointer => ZorphyLens<ProductVariant, Object?>(
        path: productPointer,
        get: (root) => root.product,
        set: (root, value) => root.copyWith(product: value as Product),
      ),
      productIdPointer => ZorphyLens<ProductVariant, Object?>(
        path: productIdPointer,
        get: (root) => root.productId,
        set: (root, value) => root.copyWith(productId: value as String),
      ),
      skuPointer => ZorphyLens<ProductVariant, Object?>(
        path: skuPointer,
        get: (root) => root.sku,
        set: (root, value) => root.copyWith(sku: value as String),
      ),
      stockLevelPointer => ZorphyLens<ProductVariant, Object?>(
        path: stockLevelPointer,
        get: (root) => root.stockLevel,
        set: (root, value) => root.copyWith(stockLevel: value as String),
      ),
      taxCategoryPointer => ZorphyLens<ProductVariant, Object?>(
        path: taxCategoryPointer,
        get: (root) => root.taxCategory,
        set: (root, value) => root.copyWith(taxCategory: value as TaxCategory),
      ),
      taxRateAppliedPointer => ZorphyLens<ProductVariant, Object?>(
        path: taxRateAppliedPointer,
        get: (root) => root.taxRateApplied,
        set: (root, value) => root.copyWith(taxRateApplied: value as TaxRate),
      ),
      translationsPointer => ZorphyLens<ProductVariant, Object?>(
        path: translationsPointer,
        get: (root) => root.translations,
        set: (root, value) => root.copyWith(
          translations: value as List<ProductVariantTranslation>,
        ),
      ),
      updatedAtPointer => ZorphyLens<ProductVariant, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class ProductVariantCopyWith {
  ProductVariant call({
    List<Asset>? assets,
    DateTime? createdAt,
    CurrencyCode? currencyCode,
    Object? customFields = _sentinel,
    List<FacetValue>? facetValues,
    Object? featuredAsset = _sentinel,
    String? id,
    LanguageCode? languageCode,
    String? name,
    List<ProductOption>? options,
    ZfaMoney? price,
    ZfaMoney? priceWithTax,
    Product? product,
    String? productId,
    String? sku,
    String? stockLevel,
    TaxCategory? taxCategory,
    TaxRate? taxRateApplied,
    List<ProductVariantTranslation>? translations,
    DateTime? updatedAt,
  });
}

final class _ProductVariantCopyWith implements ProductVariantCopyWith {
  const _ProductVariantCopyWith(this._value);

  final ProductVariant _value;

  @override
  ProductVariant call({
    Object? assets,
    Object? createdAt,
    Object? currencyCode,
    Object? customFields = _sentinel,
    Object? facetValues,
    Object? featuredAsset = _sentinel,
    Object? id,
    Object? languageCode,
    Object? name,
    Object? options,
    Object? price,
    Object? priceWithTax,
    Object? product,
    Object? productId,
    Object? sku,
    Object? stockLevel,
    Object? taxCategory,
    Object? taxRateApplied,
    Object? translations,
    Object? updatedAt,
  }) {
    _value;
    return ProductVariant.fromTrusted(
      assets: assets == null ? _value.assets : assets as List<Asset>,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      currencyCode: currencyCode == null
          ? _value.currencyCode
          : currencyCode as CurrencyCode,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      facetValues: facetValues == null
          ? _value.facetValues
          : facetValues as List<FacetValue>,
      featuredAsset: _zorphyCopyWithIdentical(featuredAsset, _sentinel)
          ? _value.featuredAsset
          : featuredAsset as Asset?,
      id: id == null ? _value.id : id as String,
      languageCode: languageCode == null
          ? _value.languageCode
          : languageCode as LanguageCode,
      name: name == null ? _value.name : name as String,
      options: options == null
          ? _value.options
          : options as List<ProductOption>,
      price: price == null ? _value.price : price as ZfaMoney,
      priceWithTax: priceWithTax == null
          ? _value.priceWithTax
          : priceWithTax as ZfaMoney,
      product: product == null ? _value.product : product as Product,
      productId: productId == null ? _value.productId : productId as String,
      sku: sku == null ? _value.sku : sku as String,
      stockLevel: stockLevel == null ? _value.stockLevel : stockLevel as String,
      taxCategory: taxCategory == null
          ? _value.taxCategory
          : taxCategory as TaxCategory,
      taxRateApplied: taxRateApplied == null
          ? _value.taxRateApplied
          : taxRateApplied as TaxRate,
      translations: translations == null
          ? _value.translations
          : translations as List<ProductVariantTranslation>,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class ProductVariantPatch implements ZorphyPatch<ProductVariant> {
  ProductVariantPatch({
    PatchValue<List<Asset>> assets = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<CurrencyCode> currencyCode = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<List<FacetValue>> facetValues = const PatchValue.unchanged(),
    PatchValue<Asset?> featuredAsset = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<LanguageCode> languageCode = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<List<ProductOption>> options = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> price = const PatchValue.unchanged(),
    PatchValue<ZfaMoney> priceWithTax = const PatchValue.unchanged(),
    PatchValue<Product> product = const PatchValue.unchanged(),
    PatchValue<String> productId = const PatchValue.unchanged(),
    PatchValue<String> sku = const PatchValue.unchanged(),
    PatchValue<String> stockLevel = const PatchValue.unchanged(),
    PatchValue<TaxCategory> taxCategory = const PatchValue.unchanged(),
    PatchValue<TaxRate> taxRateApplied = const PatchValue.unchanged(),
    PatchValue<List<ProductVariantTranslation>> translations =
        const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : assets = assets,
       createdAt = createdAt,
       currencyCode = currencyCode,
       customFields = customFields,
       facetValues = facetValues,
       featuredAsset = featuredAsset,
       id = id,
       languageCode = languageCode,
       name = name,
       options = options,
       price = price,
       priceWithTax = priceWithTax,
       product = product,
       productId = productId,
       sku = sku,
       stockLevel = stockLevel,
       taxCategory = taxCategory,
       taxRateApplied = taxRateApplied,
       translations = translations,
       updatedAt = updatedAt;

  final PatchValue<List<Asset>> assets;

  final PatchValue<DateTime> createdAt;

  final PatchValue<CurrencyCode> currencyCode;

  final PatchValue<Object?> customFields;

  final PatchValue<List<FacetValue>> facetValues;

  final PatchValue<Asset?> featuredAsset;

  final PatchValue<String> id;

  final PatchValue<LanguageCode> languageCode;

  final PatchValue<String> name;

  final PatchValue<List<ProductOption>> options;

  final PatchValue<ZfaMoney> price;

  final PatchValue<ZfaMoney> priceWithTax;

  final PatchValue<Product> product;

  final PatchValue<String> productId;

  final PatchValue<String> sku;

  final PatchValue<String> stockLevel;

  final PatchValue<TaxCategory> taxCategory;

  final PatchValue<TaxRate> taxRateApplied;

  final PatchValue<List<ProductVariantTranslation>> translations;

  final PatchValue<DateTime> updatedAt;

  ProductVariantPatch withAssets(List<Asset> value) {
    return ProductVariantPatch(
      assets: PatchValue.set(value),
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      price: this.price,
      priceWithTax: this.priceWithTax,
      product: this.product,
      productId: this.productId,
      sku: this.sku,
      stockLevel: this.stockLevel,
      taxCategory: this.taxCategory,
      taxRateApplied: this.taxRateApplied,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductVariantPatch withCreatedAt(DateTime value) {
    return ProductVariantPatch(
      assets: this.assets,
      createdAt: PatchValue.set(value),
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      price: this.price,
      priceWithTax: this.priceWithTax,
      product: this.product,
      productId: this.productId,
      sku: this.sku,
      stockLevel: this.stockLevel,
      taxCategory: this.taxCategory,
      taxRateApplied: this.taxRateApplied,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductVariantPatch withCurrencyCode(CurrencyCode value) {
    return ProductVariantPatch(
      assets: this.assets,
      createdAt: this.createdAt,
      currencyCode: PatchValue.set(value),
      customFields: this.customFields,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      price: this.price,
      priceWithTax: this.priceWithTax,
      product: this.product,
      productId: this.productId,
      sku: this.sku,
      stockLevel: this.stockLevel,
      taxCategory: this.taxCategory,
      taxRateApplied: this.taxRateApplied,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductVariantPatch withCustomFields(Object? value) {
    return ProductVariantPatch(
      assets: this.assets,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: PatchValue.set(value),
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      price: this.price,
      priceWithTax: this.priceWithTax,
      product: this.product,
      productId: this.productId,
      sku: this.sku,
      stockLevel: this.stockLevel,
      taxCategory: this.taxCategory,
      taxRateApplied: this.taxRateApplied,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductVariantPatch withFacetValues(List<FacetValue> value) {
    return ProductVariantPatch(
      assets: this.assets,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      facetValues: PatchValue.set(value),
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      price: this.price,
      priceWithTax: this.priceWithTax,
      product: this.product,
      productId: this.productId,
      sku: this.sku,
      stockLevel: this.stockLevel,
      taxCategory: this.taxCategory,
      taxRateApplied: this.taxRateApplied,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductVariantPatch withFeaturedAsset(Asset? value) {
    return ProductVariantPatch(
      assets: this.assets,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      facetValues: this.facetValues,
      featuredAsset: PatchValue.set(value),
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      price: this.price,
      priceWithTax: this.priceWithTax,
      product: this.product,
      productId: this.productId,
      sku: this.sku,
      stockLevel: this.stockLevel,
      taxCategory: this.taxCategory,
      taxRateApplied: this.taxRateApplied,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductVariantPatch withId(String value) {
    return ProductVariantPatch(
      assets: this.assets,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: PatchValue.set(value),
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      price: this.price,
      priceWithTax: this.priceWithTax,
      product: this.product,
      productId: this.productId,
      sku: this.sku,
      stockLevel: this.stockLevel,
      taxCategory: this.taxCategory,
      taxRateApplied: this.taxRateApplied,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductVariantPatch withLanguageCode(LanguageCode value) {
    return ProductVariantPatch(
      assets: this.assets,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: PatchValue.set(value),
      name: this.name,
      options: this.options,
      price: this.price,
      priceWithTax: this.priceWithTax,
      product: this.product,
      productId: this.productId,
      sku: this.sku,
      stockLevel: this.stockLevel,
      taxCategory: this.taxCategory,
      taxRateApplied: this.taxRateApplied,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductVariantPatch withName(String value) {
    return ProductVariantPatch(
      assets: this.assets,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: PatchValue.set(value),
      options: this.options,
      price: this.price,
      priceWithTax: this.priceWithTax,
      product: this.product,
      productId: this.productId,
      sku: this.sku,
      stockLevel: this.stockLevel,
      taxCategory: this.taxCategory,
      taxRateApplied: this.taxRateApplied,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductVariantPatch withOptions(List<ProductOption> value) {
    return ProductVariantPatch(
      assets: this.assets,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: PatchValue.set(value),
      price: this.price,
      priceWithTax: this.priceWithTax,
      product: this.product,
      productId: this.productId,
      sku: this.sku,
      stockLevel: this.stockLevel,
      taxCategory: this.taxCategory,
      taxRateApplied: this.taxRateApplied,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductVariantPatch withPrice(ZfaMoney value) {
    return ProductVariantPatch(
      assets: this.assets,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      price: PatchValue.set(value),
      priceWithTax: this.priceWithTax,
      product: this.product,
      productId: this.productId,
      sku: this.sku,
      stockLevel: this.stockLevel,
      taxCategory: this.taxCategory,
      taxRateApplied: this.taxRateApplied,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductVariantPatch withPriceWithTax(ZfaMoney value) {
    return ProductVariantPatch(
      assets: this.assets,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      price: this.price,
      priceWithTax: PatchValue.set(value),
      product: this.product,
      productId: this.productId,
      sku: this.sku,
      stockLevel: this.stockLevel,
      taxCategory: this.taxCategory,
      taxRateApplied: this.taxRateApplied,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductVariantPatch withProduct(Product value) {
    return ProductVariantPatch(
      assets: this.assets,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      price: this.price,
      priceWithTax: this.priceWithTax,
      product: PatchValue.set(value),
      productId: this.productId,
      sku: this.sku,
      stockLevel: this.stockLevel,
      taxCategory: this.taxCategory,
      taxRateApplied: this.taxRateApplied,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductVariantPatch withProductId(String value) {
    return ProductVariantPatch(
      assets: this.assets,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      price: this.price,
      priceWithTax: this.priceWithTax,
      product: this.product,
      productId: PatchValue.set(value),
      sku: this.sku,
      stockLevel: this.stockLevel,
      taxCategory: this.taxCategory,
      taxRateApplied: this.taxRateApplied,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductVariantPatch withSku(String value) {
    return ProductVariantPatch(
      assets: this.assets,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      price: this.price,
      priceWithTax: this.priceWithTax,
      product: this.product,
      productId: this.productId,
      sku: PatchValue.set(value),
      stockLevel: this.stockLevel,
      taxCategory: this.taxCategory,
      taxRateApplied: this.taxRateApplied,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductVariantPatch withStockLevel(String value) {
    return ProductVariantPatch(
      assets: this.assets,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      price: this.price,
      priceWithTax: this.priceWithTax,
      product: this.product,
      productId: this.productId,
      sku: this.sku,
      stockLevel: PatchValue.set(value),
      taxCategory: this.taxCategory,
      taxRateApplied: this.taxRateApplied,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductVariantPatch withTaxCategory(TaxCategory value) {
    return ProductVariantPatch(
      assets: this.assets,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      price: this.price,
      priceWithTax: this.priceWithTax,
      product: this.product,
      productId: this.productId,
      sku: this.sku,
      stockLevel: this.stockLevel,
      taxCategory: PatchValue.set(value),
      taxRateApplied: this.taxRateApplied,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductVariantPatch withTaxRateApplied(TaxRate value) {
    return ProductVariantPatch(
      assets: this.assets,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      price: this.price,
      priceWithTax: this.priceWithTax,
      product: this.product,
      productId: this.productId,
      sku: this.sku,
      stockLevel: this.stockLevel,
      taxCategory: this.taxCategory,
      taxRateApplied: PatchValue.set(value),
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  ProductVariantPatch withTranslations(List<ProductVariantTranslation> value) {
    return ProductVariantPatch(
      assets: this.assets,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      price: this.price,
      priceWithTax: this.priceWithTax,
      product: this.product,
      productId: this.productId,
      sku: this.sku,
      stockLevel: this.stockLevel,
      taxCategory: this.taxCategory,
      taxRateApplied: this.taxRateApplied,
      translations: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  ProductVariantPatch withUpdatedAt(DateTime value) {
    return ProductVariantPatch(
      assets: this.assets,
      createdAt: this.createdAt,
      currencyCode: this.currencyCode,
      customFields: this.customFields,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      options: this.options,
      price: this.price,
      priceWithTax: this.priceWithTax,
      product: this.product,
      productId: this.productId,
      sku: this.sku,
      stockLevel: this.stockLevel,
      taxCategory: this.taxCategory,
      taxRateApplied: this.taxRateApplied,
      translations: this.translations,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return assets.isUnchanged &&
        createdAt.isUnchanged &&
        currencyCode.isUnchanged &&
        customFields.isUnchanged &&
        facetValues.isUnchanged &&
        featuredAsset.isUnchanged &&
        id.isUnchanged &&
        languageCode.isUnchanged &&
        name.isUnchanged &&
        options.isUnchanged &&
        price.isUnchanged &&
        priceWithTax.isUnchanged &&
        product.isUnchanged &&
        productId.isUnchanged &&
        sku.isUnchanged &&
        stockLevel.isUnchanged &&
        taxCategory.isUnchanged &&
        taxRateApplied.isUnchanged &&
        translations.isUnchanged &&
        updatedAt.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.assets.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.assetsPointer
            : '${ProductVariant.assetsPointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.createdAtPointer
            : '${ProductVariant.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.currencyCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.currencyCodePointer
            : '${ProductVariant.currencyCodePointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.customFieldsPointer
            : '${ProductVariant.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.facetValues.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.facetValuesPointer
            : '${ProductVariant.facetValuesPointer}$pointer',
      );
    }
    for (final pointer in this.featuredAsset.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.featuredAssetPointer
            : '${ProductVariant.featuredAssetPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.idPointer
            : '${ProductVariant.idPointer}$pointer',
      );
    }
    for (final pointer in this.languageCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.languageCodePointer
            : '${ProductVariant.languageCodePointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.namePointer
            : '${ProductVariant.namePointer}$pointer',
      );
    }
    for (final pointer in this.options.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.optionsPointer
            : '${ProductVariant.optionsPointer}$pointer',
      );
    }
    for (final pointer in this.price.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.pricePointer
            : '${ProductVariant.pricePointer}$pointer',
      );
    }
    for (final pointer in this.priceWithTax.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.priceWithTaxPointer
            : '${ProductVariant.priceWithTaxPointer}$pointer',
      );
    }
    for (final pointer in this.product.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.productPointer
            : '${ProductVariant.productPointer}$pointer',
      );
    }
    for (final pointer in this.productId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.productIdPointer
            : '${ProductVariant.productIdPointer}$pointer',
      );
    }
    for (final pointer in this.sku.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.skuPointer
            : '${ProductVariant.skuPointer}$pointer',
      );
    }
    for (final pointer in this.stockLevel.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.stockLevelPointer
            : '${ProductVariant.stockLevelPointer}$pointer',
      );
    }
    for (final pointer in this.taxCategory.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.taxCategoryPointer
            : '${ProductVariant.taxCategoryPointer}$pointer',
      );
    }
    for (final pointer in this.taxRateApplied.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.taxRateAppliedPointer
            : '${ProductVariant.taxRateAppliedPointer}$pointer',
      );
    }
    for (final pointer in this.translations.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.translationsPointer
            : '${ProductVariant.translationsPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductVariant.updatedAtPointer
            : '${ProductVariant.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  ProductVariant apply(covariant ProductVariant target) {
    if (isEmpty) return target;
    return target.copyWith(
      assets: this.assets.isUnchanged
          ? target.assets
          : this.assets.isDelta
          ? this.assets.deltaOrNull!.apply(target.assets)
          : this.assets.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      currencyCode: this.currencyCode.isUnchanged
          ? target.currencyCode
          : this.currencyCode.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      facetValues: this.facetValues.isUnchanged
          ? target.facetValues
          : this.facetValues.isDelta
          ? this.facetValues.deltaOrNull!.apply(target.facetValues)
          : this.facetValues.valueOrNull,
      featuredAsset: this.featuredAsset.isUnchanged
          ? target.featuredAsset
          : this.featuredAsset.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      languageCode: this.languageCode.isUnchanged
          ? target.languageCode
          : this.languageCode.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      options: this.options.isUnchanged
          ? target.options
          : this.options.isDelta
          ? this.options.deltaOrNull!.apply(target.options)
          : this.options.valueOrNull,
      price: this.price.isUnchanged ? target.price : this.price.valueOrNull,
      priceWithTax: this.priceWithTax.isUnchanged
          ? target.priceWithTax
          : this.priceWithTax.valueOrNull,
      product: this.product.isUnchanged
          ? target.product
          : this.product.valueOrNull,
      productId: this.productId.isUnchanged
          ? target.productId
          : this.productId.valueOrNull,
      sku: this.sku.isUnchanged ? target.sku : this.sku.valueOrNull,
      stockLevel: this.stockLevel.isUnchanged
          ? target.stockLevel
          : this.stockLevel.valueOrNull,
      taxCategory: this.taxCategory.isUnchanged
          ? target.taxCategory
          : this.taxCategory.valueOrNull,
      taxRateApplied: this.taxRateApplied.isUnchanged
          ? target.taxRateApplied
          : this.taxRateApplied.valueOrNull,
      translations: this.translations.isUnchanged
          ? target.translations
          : this.translations.isDelta
          ? this.translations.deltaOrNull!.apply(target.translations)
          : this.translations.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  ProductVariantPatch compose(ZorphyPatch<ProductVariant> next) {
    if (next.isEmpty) return this;
    if (next is! ProductVariantPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ProductVariantPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ProductVariantPatch(
      assets: next.assets.isUnchanged
          ? this.assets
          : next.assets.isSet
          ? next.assets
          : this.assets.isUnchanged
          ? next.assets
          : this.assets.isDelta
          ? PatchValue.delta(
              this.assets.deltaOrNull!.compose(next.assets.deltaOrNull!),
            )
          : PatchValue.set(
              next.assets.deltaOrNull!.apply(this.assets.valueOrNull!),
            ),
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      currencyCode: next.currencyCode.isUnchanged
          ? this.currencyCode
          : next.currencyCode,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      facetValues: next.facetValues.isUnchanged
          ? this.facetValues
          : next.facetValues.isSet
          ? next.facetValues
          : this.facetValues.isUnchanged
          ? next.facetValues
          : this.facetValues.isDelta
          ? PatchValue.delta(
              this.facetValues.deltaOrNull!.compose(
                next.facetValues.deltaOrNull!,
              ),
            )
          : PatchValue.set(
              next.facetValues.deltaOrNull!.apply(
                this.facetValues.valueOrNull!,
              ),
            ),
      featuredAsset: next.featuredAsset.isUnchanged
          ? this.featuredAsset
          : next.featuredAsset,
      id: next.id.isUnchanged ? this.id : next.id,
      languageCode: next.languageCode.isUnchanged
          ? this.languageCode
          : next.languageCode,
      name: next.name.isUnchanged ? this.name : next.name,
      options: next.options.isUnchanged
          ? this.options
          : next.options.isSet
          ? next.options
          : this.options.isUnchanged
          ? next.options
          : this.options.isDelta
          ? PatchValue.delta(
              this.options.deltaOrNull!.compose(next.options.deltaOrNull!),
            )
          : PatchValue.set(
              next.options.deltaOrNull!.apply(this.options.valueOrNull!),
            ),
      price: next.price.isUnchanged ? this.price : next.price,
      priceWithTax: next.priceWithTax.isUnchanged
          ? this.priceWithTax
          : next.priceWithTax,
      product: next.product.isUnchanged ? this.product : next.product,
      productId: next.productId.isUnchanged ? this.productId : next.productId,
      sku: next.sku.isUnchanged ? this.sku : next.sku,
      stockLevel: next.stockLevel.isUnchanged
          ? this.stockLevel
          : next.stockLevel,
      taxCategory: next.taxCategory.isUnchanged
          ? this.taxCategory
          : next.taxCategory,
      taxRateApplied: next.taxRateApplied.isUnchanged
          ? this.taxRateApplied
          : next.taxRateApplied,
      translations: next.translations.isUnchanged
          ? this.translations
          : next.translations.isSet
          ? next.translations
          : this.translations.isUnchanged
          ? next.translations
          : this.translations.isDelta
          ? PatchValue.delta(
              this.translations.deltaOrNull!.compose(
                next.translations.deltaOrNull!,
              ),
            )
          : PatchValue.set(
              next.translations.deltaOrNull!.apply(
                this.translations.valueOrNull!,
              ),
            ),
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  ProductVariantPatch invert(ProductVariant before) {
    return ProductVariantPatch(
      assets: this.assets.isUnchanged
          ? const PatchValue.unchanged()
          : this.assets.isDelta
          ? PatchValue.delta(this.assets.deltaOrNull!.invert(before.assets))
          : PatchValue.set(before.assets),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      currencyCode: this.currencyCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.currencyCode),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      facetValues: this.facetValues.isUnchanged
          ? const PatchValue.unchanged()
          : this.facetValues.isDelta
          ? PatchValue.delta(
              this.facetValues.deltaOrNull!.invert(before.facetValues),
            )
          : PatchValue.set(before.facetValues),
      featuredAsset: this.featuredAsset.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.featuredAsset),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      languageCode: this.languageCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.languageCode),
      name: this.name.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.name),
      options: this.options.isUnchanged
          ? const PatchValue.unchanged()
          : this.options.isDelta
          ? PatchValue.delta(this.options.deltaOrNull!.invert(before.options))
          : PatchValue.set(before.options),
      price: this.price.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.price),
      priceWithTax: this.priceWithTax.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.priceWithTax),
      product: this.product.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.product),
      productId: this.productId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.productId),
      sku: this.sku.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.sku),
      stockLevel: this.stockLevel.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.stockLevel),
      taxCategory: this.taxCategory.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.taxCategory),
      taxRateApplied: this.taxRateApplied.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.taxRateApplied),
      translations: this.translations.isUnchanged
          ? const PatchValue.unchanged()
          : this.translations.isDelta
          ? PatchValue.delta(
              this.translations.deltaOrNull!.invert(before.translations),
            )
          : PatchValue.set(before.translations),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.assets.isSet)
      wire['assets'] = this.assets.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.assets.isDelta)
      wire['assets'] = (this.assets.deltaOrNull! as ListPatchDelta<Asset>)
          .mapElements((element) => element.toWire())
          .toWire();
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.currencyCode.isSet)
      wire['currencyCode'] = this.currencyCode.valueOrNull == null
          ? null
          : EnumName(this.currencyCode.valueOrNull!).name;
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.facetValues.isSet)
      wire['facetValues'] = this.facetValues.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.facetValues.isDelta)
      wire['facetValues'] =
          (this.facetValues.deltaOrNull! as ListPatchDelta<FacetValue>)
              .mapElements((element) => element.toWire())
              .toWire();
    if (this.featuredAsset.isSet)
      wire['featuredAsset'] = this.featuredAsset.valueOrNull?.toWire();
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.languageCode.isSet)
      wire['languageCode'] = this.languageCode.valueOrNull == null
          ? null
          : EnumName(this.languageCode.valueOrNull!).name;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.options.isSet)
      wire['options'] = this.options.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.options.isDelta)
      wire['options'] =
          (this.options.deltaOrNull! as ListPatchDelta<ProductOption>)
              .mapElements((element) => element.toWire())
              .toWire();
    if (this.price.isSet) wire['price'] = this.price.valueOrNull?.toWire();
    if (this.priceWithTax.isSet)
      wire['priceWithTax'] = this.priceWithTax.valueOrNull?.toWire();
    if (this.product.isSet)
      wire['product'] = this.product.valueOrNull?.toWire();
    if (this.productId.isSet) wire['productId'] = this.productId.valueOrNull;
    if (this.sku.isSet) wire['sku'] = this.sku.valueOrNull;
    if (this.stockLevel.isSet) wire['stockLevel'] = this.stockLevel.valueOrNull;
    if (this.taxCategory.isSet)
      wire['taxCategory'] = this.taxCategory.valueOrNull?.toWire();
    if (this.taxRateApplied.isSet)
      wire['taxRateApplied'] = this.taxRateApplied.valueOrNull?.toWire();
    if (this.translations.isSet)
      wire['translations'] = this.translations.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.translations.isDelta)
      wire['translations'] =
          (this.translations.deltaOrNull!
                  as ListPatchDelta<ProductVariantTranslation>)
              .mapElements((element) => element.toWire())
              .toWire();
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'ProductVariant',
      'patchKind': 'ProductVariant',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ProductVariantPatch diff(
    ProductVariant previous,
    ProductVariant next,
  ) {
    if (identical(previous, next)) return ProductVariantPatch();
    final patch_assets = !zorphyCollectionEquals(previous.assets, next.assets)
        ? PatchValue<List<Asset>>.delta(
            ListPatchDelta.diffKeyed(
              previous.assets,
              next.assets,
              keyOf: (element) => element.principalKey,
            ),
          )
        : const PatchValue<List<Asset>>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_currencyCode = previous.currencyCode != next.currencyCode
        ? PatchValue<CurrencyCode>.set(next.currencyCode)
        : const PatchValue<CurrencyCode>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_facetValues =
        !zorphyCollectionEquals(previous.facetValues, next.facetValues)
        ? PatchValue<List<FacetValue>>.delta(
            ListPatchDelta.diffKeyed(
              previous.facetValues,
              next.facetValues,
              keyOf: (element) => element.principalKey,
            ),
          )
        : const PatchValue<List<FacetValue>>.unchanged();
    final patch_featuredAsset = previous.featuredAsset != next.featuredAsset
        ? PatchValue<Asset?>.set(next.featuredAsset)
        : const PatchValue<Asset?>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_languageCode = previous.languageCode != next.languageCode
        ? PatchValue<LanguageCode>.set(next.languageCode)
        : const PatchValue<LanguageCode>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_options =
        !zorphyCollectionEquals(previous.options, next.options)
        ? PatchValue<List<ProductOption>>.delta(
            ListPatchDelta.diffKeyed(
              previous.options,
              next.options,
              keyOf: (element) => element.principalKey,
            ),
          )
        : const PatchValue<List<ProductOption>>.unchanged();
    final patch_price = previous.price != next.price
        ? PatchValue<ZfaMoney>.set(next.price)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_priceWithTax = previous.priceWithTax != next.priceWithTax
        ? PatchValue<ZfaMoney>.set(next.priceWithTax)
        : const PatchValue<ZfaMoney>.unchanged();
    final patch_product = previous.product != next.product
        ? PatchValue<Product>.set(next.product)
        : const PatchValue<Product>.unchanged();
    final patch_productId = previous.productId != next.productId
        ? PatchValue<String>.set(next.productId)
        : const PatchValue<String>.unchanged();
    final patch_sku = previous.sku != next.sku
        ? PatchValue<String>.set(next.sku)
        : const PatchValue<String>.unchanged();
    final patch_stockLevel = previous.stockLevel != next.stockLevel
        ? PatchValue<String>.set(next.stockLevel)
        : const PatchValue<String>.unchanged();
    final patch_taxCategory = previous.taxCategory != next.taxCategory
        ? PatchValue<TaxCategory>.set(next.taxCategory)
        : const PatchValue<TaxCategory>.unchanged();
    final patch_taxRateApplied = previous.taxRateApplied != next.taxRateApplied
        ? PatchValue<TaxRate>.set(next.taxRateApplied)
        : const PatchValue<TaxRate>.unchanged();
    final patch_translations =
        !zorphyCollectionEquals(previous.translations, next.translations)
        ? PatchValue<List<ProductVariantTranslation>>.delta(
            ListPatchDelta.diffKeyed(
              previous.translations,
              next.translations,
              keyOf: (element) => element.principalKey,
            ),
          )
        : const PatchValue<List<ProductVariantTranslation>>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return ProductVariantPatch(
      assets: patch_assets,
      createdAt: patch_createdAt,
      currencyCode: patch_currencyCode,
      customFields: patch_customFields,
      facetValues: patch_facetValues,
      featuredAsset: patch_featuredAsset,
      id: patch_id,
      languageCode: patch_languageCode,
      name: patch_name,
      options: patch_options,
      price: patch_price,
      priceWithTax: patch_priceWithTax,
      product: patch_product,
      productId: patch_productId,
      sku: patch_sku,
      stockLevel: patch_stockLevel,
      taxCategory: patch_taxCategory,
      taxRateApplied: patch_taxRateApplied,
      translations: patch_translations,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<ProductVariantPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<List<Asset>>? assetsValue;
    if (ops != null && ops.containsKey('assets')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['assets'],
        '$prefix/assets',
        violations,
      );
      assetsValue = (() {
        if (rawValue is List) {
          final decoded = ZorphyPatchWire.listValue<Asset>(
            rawValue,
            '$prefix/assets',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : Asset.fromWire(map).fold<Asset?>((decoded) => decoded, (
                      error,
                    ) {
                      violations.addAll(
                        ZorphyPatchWire.prefix(error.violations, elementPath),
                      );
                      return null;
                    });
            })(),
          );
          return decoded == null ? null : PatchValue<List<Asset>>.set(decoded);
        }
        if (rawValue is Map) {
          final decoded = ZorphyPatchWire.listDelta<Asset>(
            rawValue,
            '$prefix/assets',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : Asset.fromWire(map).fold<Asset?>((decoded) => decoded, (
                      error,
                    ) {
                      violations.addAll(
                        ZorphyPatchWire.prefix(error.violations, elementPath),
                      );
                      return null;
                    });
            })(),
          );
          return decoded == null
              ? null
              : PatchValue<List<Asset>>.delta(decoded);
        }
        violations.add(
          FieldViolation(
            path: '$prefix/assets',
            expected: 'List<Object?> or a list delta',
            actual: ZorphyPatchWire.describe(rawValue),
          ),
        );
        return null;
      })();
    }
    PatchValue<DateTime>? createdAtValue;
    if (ops != null && ops.containsKey('createdAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['createdAt'],
        '$prefix/createdAt',
        violations,
      );
      createdAtValue = (() {
        final createdAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/createdAt',
          violations,
        );
        return createdAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(createdAtDecoded);
      })();
    }
    PatchValue<CurrencyCode>? currencyCodeValue;
    if (ops != null && ops.containsKey('currencyCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['currencyCode'],
        '$prefix/currencyCode',
        violations,
      );
      currencyCodeValue = (() {
        final currencyCodeDecoded = ZorphyPatchWire.enumByName<CurrencyCode>(
          CurrencyCode.values,
          rawValue,
          '$prefix/currencyCode',
          violations,
        );
        return currencyCodeDecoded == null
            ? null
            : PatchValue<CurrencyCode>.set(currencyCodeDecoded);
      })();
    }
    PatchValue<Object?>? customFieldsValue;
    if (ops != null && ops.containsKey('customFields')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['customFields'],
        '$prefix/customFields',
        violations,
      );
      customFieldsValue = (() {
        if (rawValue == null) return PatchValue<Object?>.set(null);
        final customFieldsDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/customFields',
          violations,
        );
        return customFieldsDecoded == null
            ? null
            : PatchValue<Object?>.set(customFieldsDecoded);
      })();
    }
    PatchValue<List<FacetValue>>? facetValuesValue;
    if (ops != null && ops.containsKey('facetValues')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['facetValues'],
        '$prefix/facetValues',
        violations,
      );
      facetValuesValue = (() {
        if (rawValue is List) {
          final decoded = ZorphyPatchWire.listValue<FacetValue>(
            rawValue,
            '$prefix/facetValues',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : FacetValue.fromWire(map).fold<FacetValue?>(
                      (decoded) => decoded,
                      (error) {
                        violations.addAll(
                          ZorphyPatchWire.prefix(error.violations, elementPath),
                        );
                        return null;
                      },
                    );
            })(),
          );
          return decoded == null
              ? null
              : PatchValue<List<FacetValue>>.set(decoded);
        }
        if (rawValue is Map) {
          final decoded = ZorphyPatchWire.listDelta<FacetValue>(
            rawValue,
            '$prefix/facetValues',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : FacetValue.fromWire(map).fold<FacetValue?>(
                      (decoded) => decoded,
                      (error) {
                        violations.addAll(
                          ZorphyPatchWire.prefix(error.violations, elementPath),
                        );
                        return null;
                      },
                    );
            })(),
          );
          return decoded == null
              ? null
              : PatchValue<List<FacetValue>>.delta(decoded);
        }
        violations.add(
          FieldViolation(
            path: '$prefix/facetValues',
            expected: 'List<Object?> or a list delta',
            actual: ZorphyPatchWire.describe(rawValue),
          ),
        );
        return null;
      })();
    }
    PatchValue<Asset?>? featuredAssetValue;
    if (ops != null && ops.containsKey('featuredAsset')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['featuredAsset'],
        '$prefix/featuredAsset',
        violations,
      );
      featuredAssetValue = (() {
        if (rawValue == null) return PatchValue<Asset?>.set(null);
        final featuredAssetDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/featuredAsset',
            violations,
          );
          return map == null
              ? null
              : Asset.fromWire(map).fold<Asset?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/featuredAsset',
                    ),
                  );
                  return null;
                });
        })();
        return featuredAssetDecoded == null
            ? null
            : PatchValue<Asset?>.set(featuredAssetDecoded);
      })();
    }
    PatchValue<String>? idValue;
    if (ops != null && ops.containsKey('id')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['id'],
        '$prefix/id',
        violations,
      );
      idValue = (() {
        final idDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/id',
          violations,
        );
        return idDecoded == null ? null : PatchValue<String>.set(idDecoded);
      })();
    }
    PatchValue<LanguageCode>? languageCodeValue;
    if (ops != null && ops.containsKey('languageCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['languageCode'],
        '$prefix/languageCode',
        violations,
      );
      languageCodeValue = (() {
        final languageCodeDecoded = ZorphyPatchWire.enumByName<LanguageCode>(
          LanguageCode.values,
          rawValue,
          '$prefix/languageCode',
          violations,
        );
        return languageCodeDecoded == null
            ? null
            : PatchValue<LanguageCode>.set(languageCodeDecoded);
      })();
    }
    PatchValue<String>? nameValue;
    if (ops != null && ops.containsKey('name')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['name'],
        '$prefix/name',
        violations,
      );
      nameValue = (() {
        final nameDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/name',
          violations,
        );
        return nameDecoded == null ? null : PatchValue<String>.set(nameDecoded);
      })();
    }
    PatchValue<List<ProductOption>>? optionsValue;
    if (ops != null && ops.containsKey('options')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['options'],
        '$prefix/options',
        violations,
      );
      optionsValue = (() {
        if (rawValue is List) {
          final decoded = ZorphyPatchWire.listValue<ProductOption>(
            rawValue,
            '$prefix/options',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : ProductOption.fromWire(map).fold<ProductOption?>(
                      (decoded) => decoded,
                      (error) {
                        violations.addAll(
                          ZorphyPatchWire.prefix(error.violations, elementPath),
                        );
                        return null;
                      },
                    );
            })(),
          );
          return decoded == null
              ? null
              : PatchValue<List<ProductOption>>.set(decoded);
        }
        if (rawValue is Map) {
          final decoded = ZorphyPatchWire.listDelta<ProductOption>(
            rawValue,
            '$prefix/options',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : ProductOption.fromWire(map).fold<ProductOption?>(
                      (decoded) => decoded,
                      (error) {
                        violations.addAll(
                          ZorphyPatchWire.prefix(error.violations, elementPath),
                        );
                        return null;
                      },
                    );
            })(),
          );
          return decoded == null
              ? null
              : PatchValue<List<ProductOption>>.delta(decoded);
        }
        violations.add(
          FieldViolation(
            path: '$prefix/options',
            expected: 'List<Object?> or a list delta',
            actual: ZorphyPatchWire.describe(rawValue),
          ),
        );
        return null;
      })();
    }
    PatchValue<ZfaMoney>? priceValue;
    if (ops != null && ops.containsKey('price')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['price'],
        '$prefix/price',
        violations,
      );
      priceValue = (() {
        final priceDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/price',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(map).fold<ZfaMoney?>((decoded) => decoded, (
                  error,
                ) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/price'),
                  );
                  return null;
                });
        })();
        return priceDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(priceDecoded);
      })();
    }
    PatchValue<ZfaMoney>? priceWithTaxValue;
    if (ops != null && ops.containsKey('priceWithTax')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['priceWithTax'],
        '$prefix/priceWithTax',
        violations,
      );
      priceWithTaxValue = (() {
        final priceWithTaxDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/priceWithTax',
            violations,
          );
          return map == null
              ? null
              : ZfaMoney.fromWire(map)
                    .fold<ZfaMoney?>((decoded) => decoded, (error) {
                      violations.addAll(
                        ZorphyPatchWire.prefix(
                          error.violations,
                          '$prefix/priceWithTax',
                        ),
                      );
                      return null;
                    });
        })();
        return priceWithTaxDecoded == null
            ? null
            : PatchValue<ZfaMoney>.set(priceWithTaxDecoded);
      })();
    }
    PatchValue<Product>? productValue;
    if (ops != null && ops.containsKey('product')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['product'],
        '$prefix/product',
        violations,
      );
      productValue = (() {
        final productDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/product',
            violations,
          );
          return map == null
              ? null
              : Product.fromWire(map).fold<Product?>((decoded) => decoded, (
                  error,
                ) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/product'),
                  );
                  return null;
                });
        })();
        return productDecoded == null
            ? null
            : PatchValue<Product>.set(productDecoded);
      })();
    }
    PatchValue<String>? productIdValue;
    if (ops != null && ops.containsKey('productId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['productId'],
        '$prefix/productId',
        violations,
      );
      productIdValue = (() {
        final productIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/productId',
          violations,
        );
        return productIdDecoded == null
            ? null
            : PatchValue<String>.set(productIdDecoded);
      })();
    }
    PatchValue<String>? skuValue;
    if (ops != null && ops.containsKey('sku')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['sku'],
        '$prefix/sku',
        violations,
      );
      skuValue = (() {
        final skuDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/sku',
          violations,
        );
        return skuDecoded == null ? null : PatchValue<String>.set(skuDecoded);
      })();
    }
    PatchValue<String>? stockLevelValue;
    if (ops != null && ops.containsKey('stockLevel')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['stockLevel'],
        '$prefix/stockLevel',
        violations,
      );
      stockLevelValue = (() {
        final stockLevelDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/stockLevel',
          violations,
        );
        return stockLevelDecoded == null
            ? null
            : PatchValue<String>.set(stockLevelDecoded);
      })();
    }
    PatchValue<TaxCategory>? taxCategoryValue;
    if (ops != null && ops.containsKey('taxCategory')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['taxCategory'],
        '$prefix/taxCategory',
        violations,
      );
      taxCategoryValue = (() {
        final taxCategoryDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/taxCategory',
            violations,
          );
          return map == null
              ? null
              : TaxCategory.fromWire(map)
                    .fold<TaxCategory?>((decoded) => decoded, (error) {
                      violations.addAll(
                        ZorphyPatchWire.prefix(
                          error.violations,
                          '$prefix/taxCategory',
                        ),
                      );
                      return null;
                    });
        })();
        return taxCategoryDecoded == null
            ? null
            : PatchValue<TaxCategory>.set(taxCategoryDecoded);
      })();
    }
    PatchValue<TaxRate>? taxRateAppliedValue;
    if (ops != null && ops.containsKey('taxRateApplied')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['taxRateApplied'],
        '$prefix/taxRateApplied',
        violations,
      );
      taxRateAppliedValue = (() {
        final taxRateAppliedDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/taxRateApplied',
            violations,
          );
          return map == null
              ? null
              : TaxRate.fromWire(map)
                    .fold<TaxRate?>((decoded) => decoded, (error) {
                      violations.addAll(
                        ZorphyPatchWire.prefix(
                          error.violations,
                          '$prefix/taxRateApplied',
                        ),
                      );
                      return null;
                    });
        })();
        return taxRateAppliedDecoded == null
            ? null
            : PatchValue<TaxRate>.set(taxRateAppliedDecoded);
      })();
    }
    PatchValue<List<ProductVariantTranslation>>? translationsValue;
    if (ops != null && ops.containsKey('translations')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['translations'],
        '$prefix/translations',
        violations,
      );
      translationsValue = (() {
        if (rawValue is List) {
          final decoded = ZorphyPatchWire.listValue<ProductVariantTranslation>(
            rawValue,
            '$prefix/translations',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : ProductVariantTranslation.fromWire(
                      map,
                    ).fold<ProductVariantTranslation?>((decoded) => decoded, (
                      error,
                    ) {
                      violations.addAll(
                        ZorphyPatchWire.prefix(error.violations, elementPath),
                      );
                      return null;
                    });
            })(),
          );
          return decoded == null
              ? null
              : PatchValue<List<ProductVariantTranslation>>.set(decoded);
        }
        if (rawValue is Map) {
          final decoded = ZorphyPatchWire.listDelta<ProductVariantTranslation>(
            rawValue,
            '$prefix/translations',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : ProductVariantTranslation.fromWire(
                      map,
                    ).fold<ProductVariantTranslation?>((decoded) => decoded, (
                      error,
                    ) {
                      violations.addAll(
                        ZorphyPatchWire.prefix(error.violations, elementPath),
                      );
                      return null;
                    });
            })(),
          );
          return decoded == null
              ? null
              : PatchValue<List<ProductVariantTranslation>>.delta(decoded);
        }
        violations.add(
          FieldViolation(
            path: '$prefix/translations',
            expected: 'List<Object?> or a list delta',
            actual: ZorphyPatchWire.describe(rawValue),
          ),
        );
        return null;
      })();
    }
    PatchValue<DateTime>? updatedAtValue;
    if (ops != null && ops.containsKey('updatedAt')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['updatedAt'],
        '$prefix/updatedAt',
        violations,
      );
      updatedAtValue = (() {
        final updatedAtDecoded = ZorphyPatchWire.asDateTime(
          rawValue,
          '$prefix/updatedAt',
          violations,
        );
        return updatedAtDecoded == null
            ? null
            : PatchValue<DateTime>.set(updatedAtDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ProductVariantPatch>(
        targetType: 'ProductVariantPatch',
        violations: violations,
      );
    }
    return BoundaryOk<ProductVariantPatch>(
      ProductVariantPatch(
        assets: assetsValue ?? const PatchValue<List<Asset>>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        currencyCode:
            currencyCodeValue ?? const PatchValue<CurrencyCode>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        facetValues:
            facetValuesValue ?? const PatchValue<List<FacetValue>>.unchanged(),
        featuredAsset:
            featuredAssetValue ?? const PatchValue<Asset?>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        languageCode:
            languageCodeValue ?? const PatchValue<LanguageCode>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        options:
            optionsValue ?? const PatchValue<List<ProductOption>>.unchanged(),
        price: priceValue ?? const PatchValue<ZfaMoney>.unchanged(),
        priceWithTax:
            priceWithTaxValue ?? const PatchValue<ZfaMoney>.unchanged(),
        product: productValue ?? const PatchValue<Product>.unchanged(),
        productId: productIdValue ?? const PatchValue<String>.unchanged(),
        sku: skuValue ?? const PatchValue<String>.unchanged(),
        stockLevel: stockLevelValue ?? const PatchValue<String>.unchanged(),
        taxCategory:
            taxCategoryValue ?? const PatchValue<TaxCategory>.unchanged(),
        taxRateApplied:
            taxRateAppliedValue ?? const PatchValue<TaxRate>.unchanged(),
        translations:
            translationsValue ??
            const PatchValue<List<ProductVariantTranslation>>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class ProductVariantMockData {
  ProductVariantMockData._();

  static ProductVariant single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ProductVariantMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ProductVariant.fromTrusted(
      assets: [?AssetMockData.maybeSingle(seed: seed, depth: depth + 1)],
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      currencyCode: CurrencyCode.values[seed % CurrencyCode.values.length],
      facetValues: [
        ?FacetValueMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      featuredAsset: AssetMockData.maybeSingle(seed: seed, depth: depth + 1),
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      options: [
        ?ProductOptionMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      price: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      priceWithTax: ZfaMoneyMockData.single(seed: seed, depth: depth + 1),
      product: ProductMockData.single(seed: seed, depth: depth + 1),
      productId: 'productid-${seed}',
      sku: 'sku-${seed}',
      stockLevel: 'stocklevel-${seed}',
      taxCategory: TaxCategoryMockData.single(seed: seed, depth: depth + 1),
      taxRateApplied: TaxRateMockData.single(seed: seed, depth: depth + 1),
      translations: [
        ?ProductVariantTranslationMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static ProductVariant? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ProductVariant> list({int count = 10}) {
    return List<ProductVariant>.generate(count, (index) => single(seed: index));
  }

  static ProductVariantPatch samplePatch() {
    var patch = ProductVariantPatch();
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withCurrencyCode(
      CurrencyCode.values[0 % CurrencyCode.values.length],
    );
    patch = patch.withId('id-${0}');
    patch = patch.withLanguageCode(
      LanguageCode.values[0 % LanguageCode.values.length],
    );
    patch = patch.withName('name-${0}');
    patch = patch.withPrice(ZfaMoneyMockData.single(seed: 0, depth: 1));
    patch = patch.withPriceWithTax(ZfaMoneyMockData.single(seed: 0, depth: 1));
    patch = patch.withProductId('productid-${0}');
    patch = patch.withSku('sku-${0}');
    patch = patch.withStockLevel('stocklevel-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class ProductVariantWireFixtures {
  ProductVariantWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProductVariantMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('assets'));
    maps.add(Map<String, Object?>.of(base)..['assets'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('currencyCode'));
    maps.add(Map<String, Object?>.of(base)..remove('facetValues'));
    maps.add(Map<String, Object?>.of(base)..['facetValues'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('options'));
    maps.add(Map<String, Object?>.of(base)..['options'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('price'));
    maps.add(Map<String, Object?>.of(base)..remove('priceWithTax'));
    maps.add(Map<String, Object?>.of(base)..remove('product'));
    maps.add(Map<String, Object?>.of(base)..remove('productId'));
    maps.add(Map<String, Object?>.of(base)..['productId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('sku'));
    maps.add(Map<String, Object?>.of(base)..['sku'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('stockLevel'));
    maps.add(Map<String, Object?>.of(base)..['stockLevel'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('taxCategory'));
    maps.add(Map<String, Object?>.of(base)..remove('taxRateApplied'));
    maps.add(Map<String, Object?>.of(base)..remove('translations'));
    maps.add(Map<String, Object?>.of(base)..['translations'] = 'not-a-list');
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

/// Typed lenses over [ProductVariant] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProductVariant.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProductVariantLenses {
  const ProductVariantLenses();

  ZorphyLens<ProductVariant, List<Asset>> get assets =>
      const ZorphyLens<ProductVariant, List<Asset>>(
        path: ProductVariant.assetsPointer,
        get: _getAssets,
        set: _setAssets,
      );

  static List<Asset> _getAssets(ProductVariant root) => root.assets;

  static ProductVariant _setAssets(ProductVariant root, List<Asset> value) =>
      root.copyWith(assets: value);

  ZorphyLens<ProductVariant, DateTime> get createdAt =>
      const ZorphyLens<ProductVariant, DateTime>(
        path: ProductVariant.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(ProductVariant root) => root.createdAt;

  static ProductVariant _setCreatedAt(ProductVariant root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<ProductVariant, CurrencyCode> get currencyCode =>
      const ZorphyLens<ProductVariant, CurrencyCode>(
        path: ProductVariant.currencyCodePointer,
        get: _getCurrencyCode,
        set: _setCurrencyCode,
      );

  static CurrencyCode _getCurrencyCode(ProductVariant root) =>
      root.currencyCode;

  static ProductVariant _setCurrencyCode(
    ProductVariant root,
    CurrencyCode value,
  ) => root.copyWith(currencyCode: value);

  ZorphyLens<ProductVariant, Object?> get customFields =>
      const ZorphyLens<ProductVariant, Object?>(
        path: ProductVariant.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(ProductVariant root) => root.customFields;

  static ProductVariant _setCustomFields(ProductVariant root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<ProductVariant, List<FacetValue>> get facetValues =>
      const ZorphyLens<ProductVariant, List<FacetValue>>(
        path: ProductVariant.facetValuesPointer,
        get: _getFacetValues,
        set: _setFacetValues,
      );

  static List<FacetValue> _getFacetValues(ProductVariant root) =>
      root.facetValues;

  static ProductVariant _setFacetValues(
    ProductVariant root,
    List<FacetValue> value,
  ) => root.copyWith(facetValues: value);

  ZorphyLens<ProductVariant, Asset?> get featuredAsset =>
      const ZorphyLens<ProductVariant, Asset?>(
        path: ProductVariant.featuredAssetPointer,
        get: _getFeaturedAsset,
        set: _setFeaturedAsset,
      );

  static Asset? _getFeaturedAsset(ProductVariant root) => root.featuredAsset;

  static ProductVariant _setFeaturedAsset(ProductVariant root, Asset? value) =>
      root.copyWith(featuredAsset: value);

  ZorphyLens<ProductVariant, String> get id =>
      const ZorphyLens<ProductVariant, String>(
        path: ProductVariant.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(ProductVariant root) => root.id;

  static ProductVariant _setId(ProductVariant root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<ProductVariant, LanguageCode> get languageCode =>
      const ZorphyLens<ProductVariant, LanguageCode>(
        path: ProductVariant.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(ProductVariant root) =>
      root.languageCode;

  static ProductVariant _setLanguageCode(
    ProductVariant root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  ZorphyLens<ProductVariant, String> get name =>
      const ZorphyLens<ProductVariant, String>(
        path: ProductVariant.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(ProductVariant root) => root.name;

  static ProductVariant _setName(ProductVariant root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<ProductVariant, List<ProductOption>> get options =>
      const ZorphyLens<ProductVariant, List<ProductOption>>(
        path: ProductVariant.optionsPointer,
        get: _getOptions,
        set: _setOptions,
      );

  static List<ProductOption> _getOptions(ProductVariant root) => root.options;

  static ProductVariant _setOptions(
    ProductVariant root,
    List<ProductOption> value,
  ) => root.copyWith(options: value);

  ZorphyLens<ProductVariant, ZfaMoney> get price =>
      const ZorphyLens<ProductVariant, ZfaMoney>(
        path: ProductVariant.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static ZfaMoney _getPrice(ProductVariant root) => root.price;

  static ProductVariant _setPrice(ProductVariant root, ZfaMoney value) =>
      root.copyWith(price: value);

  ZorphyLens<ProductVariant, ZfaMoney> get priceWithTax =>
      const ZorphyLens<ProductVariant, ZfaMoney>(
        path: ProductVariant.priceWithTaxPointer,
        get: _getPriceWithTax,
        set: _setPriceWithTax,
      );

  static ZfaMoney _getPriceWithTax(ProductVariant root) => root.priceWithTax;

  static ProductVariant _setPriceWithTax(ProductVariant root, ZfaMoney value) =>
      root.copyWith(priceWithTax: value);

  ZorphyLens<ProductVariant, Product> get product =>
      const ZorphyLens<ProductVariant, Product>(
        path: ProductVariant.productPointer,
        get: _getProduct,
        set: _setProduct,
      );

  static Product _getProduct(ProductVariant root) => root.product;

  static ProductVariant _setProduct(ProductVariant root, Product value) =>
      root.copyWith(product: value);

  ZorphyLens<ProductVariant, String> get productId =>
      const ZorphyLens<ProductVariant, String>(
        path: ProductVariant.productIdPointer,
        get: _getProductId,
        set: _setProductId,
      );

  static String _getProductId(ProductVariant root) => root.productId;

  static ProductVariant _setProductId(ProductVariant root, String value) =>
      root.copyWith(productId: value);

  ZorphyLens<ProductVariant, String> get sku =>
      const ZorphyLens<ProductVariant, String>(
        path: ProductVariant.skuPointer,
        get: _getSku,
        set: _setSku,
      );

  static String _getSku(ProductVariant root) => root.sku;

  static ProductVariant _setSku(ProductVariant root, String value) =>
      root.copyWith(sku: value);

  ZorphyLens<ProductVariant, String> get stockLevel =>
      const ZorphyLens<ProductVariant, String>(
        path: ProductVariant.stockLevelPointer,
        get: _getStockLevel,
        set: _setStockLevel,
      );

  static String _getStockLevel(ProductVariant root) => root.stockLevel;

  static ProductVariant _setStockLevel(ProductVariant root, String value) =>
      root.copyWith(stockLevel: value);

  ZorphyLens<ProductVariant, TaxCategory> get taxCategory =>
      const ZorphyLens<ProductVariant, TaxCategory>(
        path: ProductVariant.taxCategoryPointer,
        get: _getTaxCategory,
        set: _setTaxCategory,
      );

  static TaxCategory _getTaxCategory(ProductVariant root) => root.taxCategory;

  static ProductVariant _setTaxCategory(
    ProductVariant root,
    TaxCategory value,
  ) => root.copyWith(taxCategory: value);

  ZorphyLens<ProductVariant, TaxRate> get taxRateApplied =>
      const ZorphyLens<ProductVariant, TaxRate>(
        path: ProductVariant.taxRateAppliedPointer,
        get: _getTaxRateApplied,
        set: _setTaxRateApplied,
      );

  static TaxRate _getTaxRateApplied(ProductVariant root) => root.taxRateApplied;

  static ProductVariant _setTaxRateApplied(
    ProductVariant root,
    TaxRate value,
  ) => root.copyWith(taxRateApplied: value);

  ZorphyLens<ProductVariant, List<ProductVariantTranslation>>
  get translations =>
      const ZorphyLens<ProductVariant, List<ProductVariantTranslation>>(
        path: ProductVariant.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<ProductVariantTranslation> _getTranslations(
    ProductVariant root,
  ) => root.translations;

  static ProductVariant _setTranslations(
    ProductVariant root,
    List<ProductVariantTranslation> value,
  ) => root.copyWith(translations: value);

  ZorphyLens<ProductVariant, DateTime> get updatedAt =>
      const ZorphyLens<ProductVariant, DateTime>(
        path: ProductVariant.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(ProductVariant root) => root.updatedAt;

  static ProductVariant _setUpdatedAt(ProductVariant root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [ProductVariant] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProductVariantFields.all`.
abstract final class ProductVariantFields {
  static const ZorphyField<ProductVariant, List<Asset>> assets =
      ZorphyField<ProductVariant, List<Asset>>(
        name: 'assets',
        jsonKey: 'assets',
        pointer: ProductVariant.assetsPointer,
        get: _getAssets,
        set: _setAssets,
      );

  static const ZorphyField<ProductVariant, DateTime> createdAt =
      ZorphyField<ProductVariant, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: ProductVariant.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<ProductVariant, CurrencyCode> currencyCode =
      ZorphyField<ProductVariant, CurrencyCode>(
        name: 'currencyCode',
        jsonKey: 'currencyCode',
        pointer: ProductVariant.currencyCodePointer,
        get: _getCurrencyCode,
        set: _setCurrencyCode,
      );

  static const ZorphyField<ProductVariant, Object?> customFields =
      ZorphyField<ProductVariant, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: ProductVariant.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<ProductVariant, List<FacetValue>> facetValues =
      ZorphyField<ProductVariant, List<FacetValue>>(
        name: 'facetValues',
        jsonKey: 'facetValues',
        pointer: ProductVariant.facetValuesPointer,
        get: _getFacetValues,
        set: _setFacetValues,
      );

  static const ZorphyField<ProductVariant, Asset?> featuredAsset =
      ZorphyField<ProductVariant, Asset?>(
        name: 'featuredAsset',
        jsonKey: 'featuredAsset',
        pointer: ProductVariant.featuredAssetPointer,
        get: _getFeaturedAsset,
        set: _setFeaturedAsset,
      );

  static const ZorphyField<ProductVariant, String> id =
      ZorphyField<ProductVariant, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: ProductVariant.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<ProductVariant, LanguageCode> languageCode =
      ZorphyField<ProductVariant, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: ProductVariant.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<ProductVariant, String> name =
      ZorphyField<ProductVariant, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: ProductVariant.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<ProductVariant, List<ProductOption>> options =
      ZorphyField<ProductVariant, List<ProductOption>>(
        name: 'options',
        jsonKey: 'options',
        pointer: ProductVariant.optionsPointer,
        get: _getOptions,
        set: _setOptions,
      );

  static const ZorphyField<ProductVariant, ZfaMoney> price =
      ZorphyField<ProductVariant, ZfaMoney>(
        name: 'price',
        jsonKey: 'price',
        pointer: ProductVariant.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static const ZorphyField<ProductVariant, ZfaMoney> priceWithTax =
      ZorphyField<ProductVariant, ZfaMoney>(
        name: 'priceWithTax',
        jsonKey: 'priceWithTax',
        pointer: ProductVariant.priceWithTaxPointer,
        get: _getPriceWithTax,
        set: _setPriceWithTax,
      );

  static const ZorphyField<ProductVariant, Product> product =
      ZorphyField<ProductVariant, Product>(
        name: 'product',
        jsonKey: 'product',
        pointer: ProductVariant.productPointer,
        get: _getProduct,
        set: _setProduct,
      );

  static const ZorphyField<ProductVariant, String> productId =
      ZorphyField<ProductVariant, String>(
        name: 'productId',
        jsonKey: 'productId',
        pointer: ProductVariant.productIdPointer,
        get: _getProductId,
        set: _setProductId,
      );

  static const ZorphyField<ProductVariant, String> sku =
      ZorphyField<ProductVariant, String>(
        name: 'sku',
        jsonKey: 'sku',
        pointer: ProductVariant.skuPointer,
        get: _getSku,
        set: _setSku,
      );

  static const ZorphyField<ProductVariant, String> stockLevel =
      ZorphyField<ProductVariant, String>(
        name: 'stockLevel',
        jsonKey: 'stockLevel',
        pointer: ProductVariant.stockLevelPointer,
        get: _getStockLevel,
        set: _setStockLevel,
      );

  static const ZorphyField<ProductVariant, TaxCategory> taxCategory =
      ZorphyField<ProductVariant, TaxCategory>(
        name: 'taxCategory',
        jsonKey: 'taxCategory',
        pointer: ProductVariant.taxCategoryPointer,
        get: _getTaxCategory,
        set: _setTaxCategory,
      );

  static const ZorphyField<ProductVariant, TaxRate> taxRateApplied =
      ZorphyField<ProductVariant, TaxRate>(
        name: 'taxRateApplied',
        jsonKey: 'taxRateApplied',
        pointer: ProductVariant.taxRateAppliedPointer,
        get: _getTaxRateApplied,
        set: _setTaxRateApplied,
      );

  static const ZorphyField<ProductVariant, List<ProductVariantTranslation>>
  translations = ZorphyField<ProductVariant, List<ProductVariantTranslation>>(
    name: 'translations',
    jsonKey: 'translations',
    pointer: ProductVariant.translationsPointer,
    get: _getTranslations,
    set: _setTranslations,
  );

  static const ZorphyField<ProductVariant, DateTime> updatedAt =
      ZorphyField<ProductVariant, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: ProductVariant.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<ProductVariant, Object?>> all =
      List.unmodifiable([
        assets.asObject,
        createdAt.asObject,
        currencyCode.asObject,
        customFields.asObject,
        facetValues.asObject,
        featuredAsset.asObject,
        id.asObject,
        languageCode.asObject,
        name.asObject,
        options.asObject,
        price.asObject,
        priceWithTax.asObject,
        product.asObject,
        productId.asObject,
        sku.asObject,
        stockLevel.asObject,
        taxCategory.asObject,
        taxRateApplied.asObject,
        translations.asObject,
        updatedAt.asObject,
      ]);

  static List<Asset> _getAssets(ProductVariant root) => root.assets;

  static ProductVariant _setAssets(ProductVariant root, List<Asset> value) =>
      root.copyWith(assets: value);

  static DateTime _getCreatedAt(ProductVariant root) => root.createdAt;

  static ProductVariant _setCreatedAt(ProductVariant root, DateTime value) =>
      root.copyWith(createdAt: value);

  static CurrencyCode _getCurrencyCode(ProductVariant root) =>
      root.currencyCode;

  static ProductVariant _setCurrencyCode(
    ProductVariant root,
    CurrencyCode value,
  ) => root.copyWith(currencyCode: value);

  static Object? _getCustomFields(ProductVariant root) => root.customFields;

  static ProductVariant _setCustomFields(ProductVariant root, Object? value) =>
      root.copyWith(customFields: value);

  static List<FacetValue> _getFacetValues(ProductVariant root) =>
      root.facetValues;

  static ProductVariant _setFacetValues(
    ProductVariant root,
    List<FacetValue> value,
  ) => root.copyWith(facetValues: value);

  static Asset? _getFeaturedAsset(ProductVariant root) => root.featuredAsset;

  static ProductVariant _setFeaturedAsset(ProductVariant root, Asset? value) =>
      root.copyWith(featuredAsset: value);

  static String _getId(ProductVariant root) => root.id;

  static ProductVariant _setId(ProductVariant root, String value) =>
      root.copyWith(id: value);

  static LanguageCode _getLanguageCode(ProductVariant root) =>
      root.languageCode;

  static ProductVariant _setLanguageCode(
    ProductVariant root,
    LanguageCode value,
  ) => root.copyWith(languageCode: value);

  static String _getName(ProductVariant root) => root.name;

  static ProductVariant _setName(ProductVariant root, String value) =>
      root.copyWith(name: value);

  static List<ProductOption> _getOptions(ProductVariant root) => root.options;

  static ProductVariant _setOptions(
    ProductVariant root,
    List<ProductOption> value,
  ) => root.copyWith(options: value);

  static ZfaMoney _getPrice(ProductVariant root) => root.price;

  static ProductVariant _setPrice(ProductVariant root, ZfaMoney value) =>
      root.copyWith(price: value);

  static ZfaMoney _getPriceWithTax(ProductVariant root) => root.priceWithTax;

  static ProductVariant _setPriceWithTax(ProductVariant root, ZfaMoney value) =>
      root.copyWith(priceWithTax: value);

  static Product _getProduct(ProductVariant root) => root.product;

  static ProductVariant _setProduct(ProductVariant root, Product value) =>
      root.copyWith(product: value);

  static String _getProductId(ProductVariant root) => root.productId;

  static ProductVariant _setProductId(ProductVariant root, String value) =>
      root.copyWith(productId: value);

  static String _getSku(ProductVariant root) => root.sku;

  static ProductVariant _setSku(ProductVariant root, String value) =>
      root.copyWith(sku: value);

  static String _getStockLevel(ProductVariant root) => root.stockLevel;

  static ProductVariant _setStockLevel(ProductVariant root, String value) =>
      root.copyWith(stockLevel: value);

  static TaxCategory _getTaxCategory(ProductVariant root) => root.taxCategory;

  static ProductVariant _setTaxCategory(
    ProductVariant root,
    TaxCategory value,
  ) => root.copyWith(taxCategory: value);

  static TaxRate _getTaxRateApplied(ProductVariant root) => root.taxRateApplied;

  static ProductVariant _setTaxRateApplied(
    ProductVariant root,
    TaxRate value,
  ) => root.copyWith(taxRateApplied: value);

  static List<ProductVariantTranslation> _getTranslations(
    ProductVariant root,
  ) => root.translations;

  static ProductVariant _setTranslations(
    ProductVariant root,
    List<ProductVariantTranslation> value,
  ) => root.copyWith(translations: value);

  static DateTime _getUpdatedAt(ProductVariant root) => root.updatedAt;

  static ProductVariant _setUpdatedAt(ProductVariant root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [ProductVariant] (issue #251).
final class _ProductVariantDescriptor
    implements
        ZorphySingleKeyDescriptor<ProductVariant>,
        ZorphyPatchWireDecodable<ProductVariant>,
        ZorphyKeyMapDigestible<ProductVariant>,
        ZorphySingleKeyDigestible<ProductVariant> {
  const _ProductVariantDescriptor._();

  String get typeName {
    return 'ProductVariant';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<ProductVariant, Object?>> get principalKeyFields {
    return [
      Field<ProductVariant, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  Field<ProductVariant, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(ProductVariant entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(ProductVariant entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'ProductVariant',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(ProductVariant entity) {
    return _keySegment('id', entity.id);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'id', 'expected String');
    }
    return _keySegment('id', key);
  }

  Object? keyComponent(ProductVariant entity, String field) {
    switch (field) {
      case 'id':
        return entity.id;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['id'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: ProductVariant.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'ProductVariant',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<ProductVariant, Object?>> get fields {
    return [
      Field<ProductVariant, Object?>(
        'assets',
        (entity) => entity.assets,
        (entity, value) => entity.copyWith(assets: value as List<Asset>),
      ),
      Field<ProductVariant, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      Field<ProductVariant, Object?>(
        'currencyCode',
        (entity) => entity.currencyCode,
        (entity, value) => entity.copyWith(currencyCode: value as CurrencyCode),
      ),
      Field<ProductVariant, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      Field<ProductVariant, Object?>(
        'facetValues',
        (entity) => entity.facetValues,
        (entity, value) =>
            entity.copyWith(facetValues: value as List<FacetValue>),
      ),
      Field<ProductVariant, Object?>(
        'featuredAsset',
        (entity) => entity.featuredAsset,
        (entity, value) => entity.copyWith(featuredAsset: value as Asset?),
      ),
      Field<ProductVariant, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      Field<ProductVariant, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      Field<ProductVariant, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      Field<ProductVariant, Object?>(
        'options',
        (entity) => entity.options,
        (entity, value) =>
            entity.copyWith(options: value as List<ProductOption>),
      ),
      Field<ProductVariant, Object?>(
        'price',
        (entity) => entity.price,
        (entity, value) => entity.copyWith(price: value as ZfaMoney),
      ),
      Field<ProductVariant, Object?>(
        'priceWithTax',
        (entity) => entity.priceWithTax,
        (entity, value) => entity.copyWith(priceWithTax: value as ZfaMoney),
      ),
      Field<ProductVariant, Object?>(
        'product',
        (entity) => entity.product,
        (entity, value) => entity.copyWith(product: value as Product),
      ),
      Field<ProductVariant, Object?>(
        'productId',
        (entity) => entity.productId,
        (entity, value) => entity.copyWith(productId: value as String),
      ),
      Field<ProductVariant, Object?>(
        'sku',
        (entity) => entity.sku,
        (entity, value) => entity.copyWith(sku: value as String),
      ),
      Field<ProductVariant, Object?>(
        'stockLevel',
        (entity) => entity.stockLevel,
        (entity, value) => entity.copyWith(stockLevel: value as String),
      ),
      Field<ProductVariant, Object?>(
        'taxCategory',
        (entity) => entity.taxCategory,
        (entity, value) => entity.copyWith(taxCategory: value as TaxCategory),
      ),
      Field<ProductVariant, Object?>(
        'taxRateApplied',
        (entity) => entity.taxRateApplied,
        (entity, value) => entity.copyWith(taxRateApplied: value as TaxRate),
      ),
      Field<ProductVariant, Object?>(
        'translations',
        (entity) => entity.translations,
        (entity, value) => entity.copyWith(
          translations: value as List<ProductVariantTranslation>,
        ),
      ),
      Field<ProductVariant, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<ProductVariant>> get indexes {
    return const <ZorphyIndex<ProductVariant>>[];
  }

  ZorphyPatch<ProductVariant> diff(
    ProductVariant previous,
    ProductVariant next,
  ) {
    return ProductVariantPatch.diff(previous, next);
  }

  ProductVariant applyPatch(
    ProductVariant entity,
    ZorphyPatch<ProductVariant> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(ProductVariant entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ProductVariant> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ProductVariant.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<ProductVariant>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ProductVariantPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<ProductVariant>>>(
          (value) => BoundaryOk<ZorphyPatch<ProductVariant>>(value),
          (error) => BoundaryErr<ZorphyPatch<ProductVariant>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('id', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(ProductVariant entity) {
    return entity.id;
  }

  Field<ProductVariant, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<ProductVariant> a,
    ZorphyPatch<ProductVariant> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<ProductVariant> composePatches(
    ZorphyPatch<ProductVariant> base,
    ZorphyPatch<ProductVariant> next,
  ) {
    return base.compose(next);
  }
}
