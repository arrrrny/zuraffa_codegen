// dart format width=80
part of 'product.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Product
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  Product.fromTrusted({
    required this.enabled,
    required List<Asset> assets,
    required List<Collection> collections,
    required this.createdAt,
    this.customFields,
    required this.description,
    required List<FacetValue> facetValues,
    this.featuredAsset,
    required this.id,
    required this.languageCode,
    required this.name,
    required List<ProductOptionGroup> optionGroups,
    required this.slug,
    required List<ProductTranslation> translations,
    required this.updatedAt,
    required this.variantList,
    required List<ProductVariant> variants,
  }) : assets = List<Asset>.unmodifiable(assets),
       collections = List<Collection>.unmodifiable(collections),
       facetValues = List<FacetValue>.unmodifiable(facetValues),
       optionGroups = List<ProductOptionGroup>.unmodifiable(optionGroups),
       translations = List<ProductTranslation>.unmodifiable(translations),
       variants = List<ProductVariant>.unmodifiable(variants);

  final bool enabled;

  final List<Asset> assets;

  final List<Collection> collections;

  final DateTime createdAt;

  final Object? customFields;

  final String description;

  final List<FacetValue> facetValues;

  final Asset? featuredAsset;

  final String id;

  final LanguageCode languageCode;

  final String name;

  final List<ProductOptionGroup> optionGroups;

  final String slug;

  final List<ProductTranslation> translations;

  final DateTime updatedAt;

  final ProductVariantList variantList;

  final List<ProductVariant> variants;

  static const ProductLenses lenses = ProductLenses();

  static const ZorphySingleKeyDescriptor<Product> descriptor =
      _ProductDescriptor._();

  static const String enabledPointer = '/enabled';

  static const String assetsPointer = '/assets';

  static const String collectionsPointer = '/collections';

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String descriptionPointer = '/description';

  static const String facetValuesPointer = '/facetValues';

  static const String featuredAssetPointer = '/featuredAsset';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String optionGroupsPointer = '/optionGroups';

  static const String slugPointer = '/slug';

  static const String translationsPointer = '/translations';

  static const String updatedAtPointer = '/updatedAt';

  static const String variantListPointer = '/variantList';

  static const String variantsPointer = '/variants';

  ProductCopyWith get copyWith => _ProductCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Product &&
        this.enabled == other.enabled &&
        ZorphyCollections.equals(this.assets, other.assets) &&
        ZorphyCollections.equals(this.collections, other.collections) &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.description == other.description &&
        ZorphyCollections.equals(this.facetValues, other.facetValues) &&
        this.featuredAsset == other.featuredAsset &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        ZorphyCollections.equals(this.optionGroups, other.optionGroups) &&
        this.slug == other.slug &&
        ZorphyCollections.equals(this.translations, other.translations) &&
        this.updatedAt == other.updatedAt &&
        this.variantList == other.variantList &&
        ZorphyCollections.equals(this.variants, other.variants);
  }

  @override
  int get hashCode => Object.hashAll([
    enabled,
    ZorphyCollections.hash(assets),
    ZorphyCollections.hash(collections),
    createdAt,
    customFields,
    description,
    ZorphyCollections.hash(facetValues),
    featuredAsset,
    id,
    languageCode,
    name,
    ZorphyCollections.hash(optionGroups),
    slug,
    ZorphyCollections.hash(translations),
    updatedAt,
    variantList,
    ZorphyCollections.hash(variants),
  ]);

  @override
  String toString() =>
      'Product(enabled: ${enabled}, assets: ${assets}, collections: ${collections}, createdAt: ${createdAt}, customFields: ${customFields}, description: ${description}, facetValues: ${facetValues}, featuredAsset: ${featuredAsset}, id: ${id}, languageCode: ${languageCode}, name: ${name}, optionGroups: ${optionGroups}, slug: ${slug}, translations: ${translations}, updatedAt: ${updatedAt}, variantList: ${variantList}, variants: ${variants})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Product> fromWire(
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
      return BoundaryErr<Product>(
        targetType: 'Product',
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
          'enabled',
          'assets',
          'collections',
          'createdAt',
          'customFields',
          'description',
          'facetValues',
          'featuredAsset',
          'id',
          'languageCode',
          'name',
          'optionGroups',
          'slug',
          'translations',
          'updatedAt',
          'variantList',
          'variants',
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
    final Object? raw_enabled = rawMap['enabled'];
    final bool? _enabled = _boundaryAs<bool>(
      raw_enabled,
      enabledPointer,
      violations,
    );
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
    final Object? raw_collections = rawMap['collections'];
    List<Collection>? _collections;
    final list_collections = _boundaryList(
      raw_collections,
      collectionsPointer,
      violations,
    );
    if (list_collections != null) {
      final decoded_collections = <Collection>[];
      for (var i = 0; i < list_collections.length; i++) {
        final path_collections = collectionsPointer + '[$i]';
        final element_collections = _boundaryObject(
          list_collections[i],
          path_collections,
          violations,
        );
        if (element_collections != null) {
          Collection.fromWire(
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
    final Object? raw_createdAt = rawMap['createdAt'];
    final DateTime? _createdAt = _boundaryDateTime(
      raw_createdAt,
      createdAtPointer,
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
    final Object? raw_description = rawMap['description'];
    final String? _description = _boundaryAs<String>(
      raw_description,
      descriptionPointer,
      violations,
    );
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
    final Object? raw_optionGroups = rawMap['optionGroups'];
    List<ProductOptionGroup>? _optionGroups;
    final list_optionGroups = _boundaryList(
      raw_optionGroups,
      optionGroupsPointer,
      violations,
    );
    if (list_optionGroups != null) {
      final decoded_optionGroups = <ProductOptionGroup>[];
      for (var i = 0; i < list_optionGroups.length; i++) {
        final path_optionGroups = optionGroupsPointer + '[$i]';
        final element_optionGroups = _boundaryObject(
          list_optionGroups[i],
          path_optionGroups,
          violations,
        );
        if (element_optionGroups != null) {
          ProductOptionGroup.fromWire(
            element_optionGroups,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_optionGroups.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_optionGroups),
            ),
          );
        }
      }
      _optionGroups = decoded_optionGroups;
    }
    final Object? raw_slug = rawMap['slug'];
    final String? _slug = _boundaryAs<String>(
      raw_slug,
      slugPointer,
      violations,
    );
    final Object? raw_translations = rawMap['translations'];
    List<ProductTranslation>? _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations = <ProductTranslation>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          ProductTranslation.fromWire(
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
    final Object? raw_variantList = rawMap['variantList'];
    ProductVariantList? _variantList;
    final map_variantList = _boundaryObject(
      raw_variantList,
      variantListPointer,
      violations,
    );
    if (map_variantList != null) {
      ProductVariantList.fromWire(
        map_variantList,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _variantList = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, variantListPointer),
        ),
      );
    }
    final Object? raw_variants = rawMap['variants'];
    List<ProductVariant>? _variants;
    final list_variants = _boundaryList(
      raw_variants,
      variantsPointer,
      violations,
    );
    if (list_variants != null) {
      final decoded_variants = <ProductVariant>[];
      for (var i = 0; i < list_variants.length; i++) {
        final path_variants = variantsPointer + '[$i]';
        final element_variants = _boundaryObject(
          list_variants[i],
          path_variants,
          violations,
        );
        if (element_variants != null) {
          ProductVariant.fromWire(
            element_variants,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_variants.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_variants),
            ),
          );
        }
      }
      _variants = decoded_variants;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<Product>(
        targetType: 'Product',
        violations: violations,
      );
    }
    return BoundaryOk<Product>(
      Product.fromTrusted(
        enabled: _enabled!,
        assets: _assets!,
        collections: _collections!,
        createdAt: _createdAt!,
        customFields: _customFields,
        description: _description!,
        facetValues: _facetValues!,
        featuredAsset: _featuredAsset,
        id: _id!,
        languageCode: _languageCode!,
        name: _name!,
        optionGroups: _optionGroups!,
        slug: _slug!,
        translations: _translations!,
        updatedAt: _updatedAt!,
        variantList: _variantList!,
        variants: _variants!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Product',
      );
    }
    final map = <String, Object?>{};
    map['enabled'] = this.enabled;
    map['assets'] = this.assets
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['collections'] = this.collections
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['description'] = this.description;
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
    map['optionGroups'] = this.optionGroups
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['slug'] = this.slug;
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['variantList'] = this.variantList.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['variants'] = this.variants
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<Product> fromJson(Map<String, dynamic> json) {
    return Product.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Product].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Product, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/variantList/')) {
        final nested = ProductVariantList.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<Product, ProductVariantList>(
          path: variantListPointer,
          get: (root) => root.variantList,
          set: (root, value) => root.copyWith(variantList: value),
        ).then(nested);
      }
    }
    return switch (pointer) {
      enabledPointer => ZorphyLens<Product, Object?>(
        path: enabledPointer,
        get: (root) => root.enabled,
        set: (root, value) => root.copyWith(enabled: value as bool),
      ),
      assetsPointer => ZorphyLens<Product, Object?>(
        path: assetsPointer,
        get: (root) => root.assets,
        set: (root, value) => root.copyWith(assets: value as List<Asset>),
      ),
      collectionsPointer => ZorphyLens<Product, Object?>(
        path: collectionsPointer,
        get: (root) => root.collections,
        set: (root, value) =>
            root.copyWith(collections: value as List<Collection>),
      ),
      createdAtPointer => ZorphyLens<Product, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<Product, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      descriptionPointer => ZorphyLens<Product, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String),
      ),
      facetValuesPointer => ZorphyLens<Product, Object?>(
        path: facetValuesPointer,
        get: (root) => root.facetValues,
        set: (root, value) =>
            root.copyWith(facetValues: value as List<FacetValue>),
      ),
      featuredAssetPointer => ZorphyLens<Product, Object?>(
        path: featuredAssetPointer,
        get: (root) => root.featuredAsset,
        set: (root, value) => root.copyWith(featuredAsset: value as Asset?),
      ),
      idPointer => ZorphyLens<Product, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      languageCodePointer => ZorphyLens<Product, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode),
      ),
      namePointer => ZorphyLens<Product, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      optionGroupsPointer => ZorphyLens<Product, Object?>(
        path: optionGroupsPointer,
        get: (root) => root.optionGroups,
        set: (root, value) =>
            root.copyWith(optionGroups: value as List<ProductOptionGroup>),
      ),
      slugPointer => ZorphyLens<Product, Object?>(
        path: slugPointer,
        get: (root) => root.slug,
        set: (root, value) => root.copyWith(slug: value as String),
      ),
      translationsPointer => ZorphyLens<Product, Object?>(
        path: translationsPointer,
        get: (root) => root.translations,
        set: (root, value) =>
            root.copyWith(translations: value as List<ProductTranslation>),
      ),
      updatedAtPointer => ZorphyLens<Product, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      variantListPointer => ZorphyLens<Product, Object?>(
        path: variantListPointer,
        get: (root) => root.variantList,
        set: (root, value) =>
            root.copyWith(variantList: value as ProductVariantList),
      ),
      variantsPointer => ZorphyLens<Product, Object?>(
        path: variantsPointer,
        get: (root) => root.variants,
        set: (root, value) =>
            root.copyWith(variants: value as List<ProductVariant>),
      ),
      _ => null,
    };
  }
}

abstract interface class ProductCopyWith {
  Product call({
    bool? enabled,
    List<Asset>? assets,
    List<Collection>? collections,
    DateTime? createdAt,
    Object? customFields = _sentinel,
    String? description,
    List<FacetValue>? facetValues,
    Object? featuredAsset = _sentinel,
    String? id,
    LanguageCode? languageCode,
    String? name,
    List<ProductOptionGroup>? optionGroups,
    String? slug,
    List<ProductTranslation>? translations,
    DateTime? updatedAt,
    ProductVariantList? variantList,
    List<ProductVariant>? variants,
  });
}

final class _ProductCopyWith implements ProductCopyWith {
  const _ProductCopyWith(this._value);

  final Product _value;

  @override
  Product call({
    Object? enabled,
    Object? assets,
    Object? collections,
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? description,
    Object? facetValues,
    Object? featuredAsset = _sentinel,
    Object? id,
    Object? languageCode,
    Object? name,
    Object? optionGroups,
    Object? slug,
    Object? translations,
    Object? updatedAt,
    Object? variantList,
    Object? variants,
  }) {
    _value;
    return Product.fromTrusted(
      enabled: enabled == null ? _value.enabled : enabled as bool,
      assets: assets == null ? _value.assets : assets as List<Asset>,
      collections: collections == null
          ? _value.collections
          : collections as List<Collection>,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      description: description == null
          ? _value.description
          : description as String,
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
      optionGroups: optionGroups == null
          ? _value.optionGroups
          : optionGroups as List<ProductOptionGroup>,
      slug: slug == null ? _value.slug : slug as String,
      translations: translations == null
          ? _value.translations
          : translations as List<ProductTranslation>,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      variantList: variantList == null
          ? _value.variantList
          : variantList as ProductVariantList,
      variants: variants == null
          ? _value.variants
          : variants as List<ProductVariant>,
    );
  }
}

final class ProductPatch implements ZorphyPatch<Product> {
  ProductPatch({
    PatchValue<bool> enabled = const PatchValue.unchanged(),
    PatchValue<List<Asset>> assets = const PatchValue.unchanged(),
    PatchValue<List<Collection>> collections = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<String> description = const PatchValue.unchanged(),
    PatchValue<List<FacetValue>> facetValues = const PatchValue.unchanged(),
    PatchValue<Asset?> featuredAsset = const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<LanguageCode> languageCode = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<List<ProductOptionGroup>> optionGroups =
        const PatchValue.unchanged(),
    PatchValue<String> slug = const PatchValue.unchanged(),
    PatchValue<List<ProductTranslation>> translations =
        const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
    PatchValue<ProductVariantList> variantList = const PatchValue.unchanged(),
    PatchValue<List<ProductVariant>> variants = const PatchValue.unchanged(),
  }) : enabled = enabled,
       assets = assets,
       collections = collections,
       createdAt = createdAt,
       customFields = customFields,
       description = description,
       facetValues = facetValues,
       featuredAsset = featuredAsset,
       id = id,
       languageCode = languageCode,
       name = name,
       optionGroups = optionGroups,
       slug = slug,
       translations = translations,
       updatedAt = updatedAt,
       variantList = variantList,
       variants = variants;

  final PatchValue<bool> enabled;

  final PatchValue<List<Asset>> assets;

  final PatchValue<List<Collection>> collections;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<String> description;

  final PatchValue<List<FacetValue>> facetValues;

  final PatchValue<Asset?> featuredAsset;

  final PatchValue<String> id;

  final PatchValue<LanguageCode> languageCode;

  final PatchValue<String> name;

  final PatchValue<List<ProductOptionGroup>> optionGroups;

  final PatchValue<String> slug;

  final PatchValue<List<ProductTranslation>> translations;

  final PatchValue<DateTime> updatedAt;

  final PatchValue<ProductVariantList> variantList;

  final PatchValue<List<ProductVariant>> variants;

  ProductPatch withEnabled(bool value) {
    return ProductPatch(
      enabled: PatchValue.set(value),
      assets: this.assets,
      collections: this.collections,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      optionGroups: this.optionGroups,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
      variantList: this.variantList,
      variants: this.variants,
    );
  }

  ProductPatch withAssets(List<Asset> value) {
    return ProductPatch(
      enabled: this.enabled,
      assets: PatchValue.set(value),
      collections: this.collections,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      optionGroups: this.optionGroups,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
      variantList: this.variantList,
      variants: this.variants,
    );
  }

  ProductPatch withCollections(List<Collection> value) {
    return ProductPatch(
      enabled: this.enabled,
      assets: this.assets,
      collections: PatchValue.set(value),
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      optionGroups: this.optionGroups,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
      variantList: this.variantList,
      variants: this.variants,
    );
  }

  ProductPatch withCreatedAt(DateTime value) {
    return ProductPatch(
      enabled: this.enabled,
      assets: this.assets,
      collections: this.collections,
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      description: this.description,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      optionGroups: this.optionGroups,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
      variantList: this.variantList,
      variants: this.variants,
    );
  }

  ProductPatch withCustomFields(Object? value) {
    return ProductPatch(
      enabled: this.enabled,
      assets: this.assets,
      collections: this.collections,
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      description: this.description,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      optionGroups: this.optionGroups,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
      variantList: this.variantList,
      variants: this.variants,
    );
  }

  ProductPatch withDescription(String value) {
    return ProductPatch(
      enabled: this.enabled,
      assets: this.assets,
      collections: this.collections,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: PatchValue.set(value),
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      optionGroups: this.optionGroups,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
      variantList: this.variantList,
      variants: this.variants,
    );
  }

  ProductPatch withFacetValues(List<FacetValue> value) {
    return ProductPatch(
      enabled: this.enabled,
      assets: this.assets,
      collections: this.collections,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      facetValues: PatchValue.set(value),
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      optionGroups: this.optionGroups,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
      variantList: this.variantList,
      variants: this.variants,
    );
  }

  ProductPatch withFeaturedAsset(Asset? value) {
    return ProductPatch(
      enabled: this.enabled,
      assets: this.assets,
      collections: this.collections,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      facetValues: this.facetValues,
      featuredAsset: PatchValue.set(value),
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      optionGroups: this.optionGroups,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
      variantList: this.variantList,
      variants: this.variants,
    );
  }

  ProductPatch withId(String value) {
    return ProductPatch(
      enabled: this.enabled,
      assets: this.assets,
      collections: this.collections,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: PatchValue.set(value),
      languageCode: this.languageCode,
      name: this.name,
      optionGroups: this.optionGroups,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
      variantList: this.variantList,
      variants: this.variants,
    );
  }

  ProductPatch withLanguageCode(LanguageCode value) {
    return ProductPatch(
      enabled: this.enabled,
      assets: this.assets,
      collections: this.collections,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: PatchValue.set(value),
      name: this.name,
      optionGroups: this.optionGroups,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
      variantList: this.variantList,
      variants: this.variants,
    );
  }

  ProductPatch withName(String value) {
    return ProductPatch(
      enabled: this.enabled,
      assets: this.assets,
      collections: this.collections,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: PatchValue.set(value),
      optionGroups: this.optionGroups,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
      variantList: this.variantList,
      variants: this.variants,
    );
  }

  ProductPatch withOptionGroups(List<ProductOptionGroup> value) {
    return ProductPatch(
      enabled: this.enabled,
      assets: this.assets,
      collections: this.collections,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      optionGroups: PatchValue.set(value),
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
      variantList: this.variantList,
      variants: this.variants,
    );
  }

  ProductPatch withSlug(String value) {
    return ProductPatch(
      enabled: this.enabled,
      assets: this.assets,
      collections: this.collections,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      optionGroups: this.optionGroups,
      slug: PatchValue.set(value),
      translations: this.translations,
      updatedAt: this.updatedAt,
      variantList: this.variantList,
      variants: this.variants,
    );
  }

  ProductPatch withTranslations(List<ProductTranslation> value) {
    return ProductPatch(
      enabled: this.enabled,
      assets: this.assets,
      collections: this.collections,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      optionGroups: this.optionGroups,
      slug: this.slug,
      translations: PatchValue.set(value),
      updatedAt: this.updatedAt,
      variantList: this.variantList,
      variants: this.variants,
    );
  }

  ProductPatch withUpdatedAt(DateTime value) {
    return ProductPatch(
      enabled: this.enabled,
      assets: this.assets,
      collections: this.collections,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      optionGroups: this.optionGroups,
      slug: this.slug,
      translations: this.translations,
      updatedAt: PatchValue.set(value),
      variantList: this.variantList,
      variants: this.variants,
    );
  }

  ProductPatch withVariantList(ProductVariantList value) {
    return ProductPatch(
      enabled: this.enabled,
      assets: this.assets,
      collections: this.collections,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      optionGroups: this.optionGroups,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
      variantList: PatchValue.set(value),
      variants: this.variants,
    );
  }

  ProductPatch withVariants(List<ProductVariant> value) {
    return ProductPatch(
      enabled: this.enabled,
      assets: this.assets,
      collections: this.collections,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      facetValues: this.facetValues,
      featuredAsset: this.featuredAsset,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      optionGroups: this.optionGroups,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
      variantList: this.variantList,
      variants: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return enabled.isUnchanged &&
        assets.isUnchanged &&
        collections.isUnchanged &&
        createdAt.isUnchanged &&
        customFields.isUnchanged &&
        description.isUnchanged &&
        facetValues.isUnchanged &&
        featuredAsset.isUnchanged &&
        id.isUnchanged &&
        languageCode.isUnchanged &&
        name.isUnchanged &&
        optionGroups.isUnchanged &&
        slug.isUnchanged &&
        translations.isUnchanged &&
        updatedAt.isUnchanged &&
        variantList.isUnchanged &&
        variants.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.enabled.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.enabledPointer
            : '${Product.enabledPointer}$pointer',
      );
    }
    for (final pointer in this.assets.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.assetsPointer
            : '${Product.assetsPointer}$pointer',
      );
    }
    for (final pointer in this.collections.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.collectionsPointer
            : '${Product.collectionsPointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.createdAtPointer
            : '${Product.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.customFieldsPointer
            : '${Product.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.description.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.descriptionPointer
            : '${Product.descriptionPointer}$pointer',
      );
    }
    for (final pointer in this.facetValues.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.facetValuesPointer
            : '${Product.facetValuesPointer}$pointer',
      );
    }
    for (final pointer in this.featuredAsset.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.featuredAssetPointer
            : '${Product.featuredAssetPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty ? Product.idPointer : '${Product.idPointer}$pointer',
      );
    }
    for (final pointer in this.languageCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.languageCodePointer
            : '${Product.languageCodePointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.namePointer
            : '${Product.namePointer}$pointer',
      );
    }
    for (final pointer in this.optionGroups.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.optionGroupsPointer
            : '${Product.optionGroupsPointer}$pointer',
      );
    }
    for (final pointer in this.slug.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.slugPointer
            : '${Product.slugPointer}$pointer',
      );
    }
    for (final pointer in this.translations.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.translationsPointer
            : '${Product.translationsPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.updatedAtPointer
            : '${Product.updatedAtPointer}$pointer',
      );
    }
    for (final pointer in this.variantList.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.variantListPointer
            : '${Product.variantListPointer}$pointer',
      );
    }
    for (final pointer in this.variants.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Product.variantsPointer
            : '${Product.variantsPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Product apply(covariant Product target) {
    if (isEmpty) return target;
    return target.copyWith(
      enabled: this.enabled.isUnchanged
          ? target.enabled
          : this.enabled.valueOrNull,
      assets: this.assets.isUnchanged
          ? target.assets
          : this.assets.isDelta
          ? this.assets.deltaOrNull!.apply(target.assets)
          : this.assets.valueOrNull,
      collections: this.collections.isUnchanged
          ? target.collections
          : this.collections.isDelta
          ? this.collections.deltaOrNull!.apply(target.collections)
          : this.collections.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      description: this.description.isUnchanged
          ? target.description
          : this.description.valueOrNull,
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
      optionGroups: this.optionGroups.isUnchanged
          ? target.optionGroups
          : this.optionGroups.isDelta
          ? this.optionGroups.deltaOrNull!.apply(target.optionGroups)
          : this.optionGroups.valueOrNull,
      slug: this.slug.isUnchanged ? target.slug : this.slug.valueOrNull,
      translations: this.translations.isUnchanged
          ? target.translations
          : this.translations.isDelta
          ? this.translations.deltaOrNull!.apply(target.translations)
          : this.translations.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
      variantList: this.variantList.isUnchanged
          ? target.variantList
          : this.variantList.valueOrNull,
      variants: this.variants.isUnchanged
          ? target.variants
          : this.variants.isDelta
          ? this.variants.deltaOrNull!.apply(target.variants)
          : this.variants.valueOrNull,
    );
  }

  @override
  ProductPatch compose(ZorphyPatch<Product> next) {
    if (next.isEmpty) return this;
    if (next is! ProductPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ProductPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ProductPatch(
      enabled: next.enabled.isUnchanged ? this.enabled : next.enabled,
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
      collections: next.collections.isUnchanged
          ? this.collections
          : next.collections.isSet
          ? next.collections
          : this.collections.isUnchanged
          ? next.collections
          : this.collections.isDelta
          ? PatchValue.delta(
              this.collections.deltaOrNull!.compose(
                next.collections.deltaOrNull!,
              ),
            )
          : PatchValue.set(
              next.collections.deltaOrNull!.apply(
                this.collections.valueOrNull!,
              ),
            ),
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      description: next.description.isUnchanged
          ? this.description
          : next.description,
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
      optionGroups: next.optionGroups.isUnchanged
          ? this.optionGroups
          : next.optionGroups.isSet
          ? next.optionGroups
          : this.optionGroups.isUnchanged
          ? next.optionGroups
          : this.optionGroups.isDelta
          ? PatchValue.delta(
              this.optionGroups.deltaOrNull!.compose(
                next.optionGroups.deltaOrNull!,
              ),
            )
          : PatchValue.set(
              next.optionGroups.deltaOrNull!.apply(
                this.optionGroups.valueOrNull!,
              ),
            ),
      slug: next.slug.isUnchanged ? this.slug : next.slug,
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
      variantList: next.variantList.isUnchanged
          ? this.variantList
          : next.variantList,
      variants: next.variants.isUnchanged
          ? this.variants
          : next.variants.isSet
          ? next.variants
          : this.variants.isUnchanged
          ? next.variants
          : this.variants.isDelta
          ? PatchValue.delta(
              this.variants.deltaOrNull!.compose(next.variants.deltaOrNull!),
            )
          : PatchValue.set(
              next.variants.deltaOrNull!.apply(this.variants.valueOrNull!),
            ),
    );
  }

  @override
  ProductPatch invert(Product before) {
    return ProductPatch(
      enabled: this.enabled.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.enabled),
      assets: this.assets.isUnchanged
          ? const PatchValue.unchanged()
          : this.assets.isDelta
          ? PatchValue.delta(this.assets.deltaOrNull!.invert(before.assets))
          : PatchValue.set(before.assets),
      collections: this.collections.isUnchanged
          ? const PatchValue.unchanged()
          : this.collections.isDelta
          ? PatchValue.delta(
              this.collections.deltaOrNull!.invert(before.collections),
            )
          : PatchValue.set(before.collections),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      description: this.description.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.description),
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
      optionGroups: this.optionGroups.isUnchanged
          ? const PatchValue.unchanged()
          : this.optionGroups.isDelta
          ? PatchValue.delta(
              this.optionGroups.deltaOrNull!.invert(before.optionGroups),
            )
          : PatchValue.set(before.optionGroups),
      slug: this.slug.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.slug),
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
      variantList: this.variantList.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.variantList),
      variants: this.variants.isUnchanged
          ? const PatchValue.unchanged()
          : this.variants.isDelta
          ? PatchValue.delta(this.variants.deltaOrNull!.invert(before.variants))
          : PatchValue.set(before.variants),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.enabled.isSet) wire['enabled'] = this.enabled.valueOrNull;
    if (this.assets.isSet)
      wire['assets'] = this.assets.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.assets.isDelta)
      wire['assets'] = (this.assets.deltaOrNull! as ListPatchDelta<Asset>)
          .mapElements((element) => element.toWire())
          .toWire();
    if (this.collections.isSet)
      wire['collections'] = this.collections.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.collections.isDelta)
      wire['collections'] =
          (this.collections.deltaOrNull! as ListPatchDelta<Collection>)
              .mapElements((element) => element.toWire())
              .toWire();
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.description.isSet)
      wire['description'] = this.description.valueOrNull;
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
    if (this.optionGroups.isSet)
      wire['optionGroups'] = this.optionGroups.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.optionGroups.isDelta)
      wire['optionGroups'] =
          (this.optionGroups.deltaOrNull! as ListPatchDelta<ProductOptionGroup>)
              .mapElements((element) => element.toWire())
              .toWire();
    if (this.slug.isSet) wire['slug'] = this.slug.valueOrNull;
    if (this.translations.isSet)
      wire['translations'] = this.translations.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.translations.isDelta)
      wire['translations'] =
          (this.translations.deltaOrNull! as ListPatchDelta<ProductTranslation>)
              .mapElements((element) => element.toWire())
              .toWire();
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    if (this.variantList.isSet)
      wire['variantList'] = this.variantList.valueOrNull?.toWire();
    if (this.variants.isSet)
      wire['variants'] = this.variants.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.variants.isDelta)
      wire['variants'] =
          (this.variants.deltaOrNull! as ListPatchDelta<ProductVariant>)
              .mapElements((element) => element.toWire())
              .toWire();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Product',
      'patchKind': 'Product',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ProductPatch diff(Product previous, Product next) {
    if (identical(previous, next)) return ProductPatch();
    final patch_enabled = previous.enabled != next.enabled
        ? PatchValue<bool>.set(next.enabled)
        : const PatchValue<bool>.unchanged();
    final patch_assets = !zorphyCollectionEquals(previous.assets, next.assets)
        ? PatchValue<List<Asset>>.delta(
            ListPatchDelta.diffKeyed(
              previous.assets,
              next.assets,
              keyOf: (element) => element.principalKey,
            ),
          )
        : const PatchValue<List<Asset>>.unchanged();
    final patch_collections =
        !zorphyCollectionEquals(previous.collections, next.collections)
        ? PatchValue<List<Collection>>.delta(
            ListPatchDelta.diffKeyed(
              previous.collections,
              next.collections,
              keyOf: (element) => element.principalKey,
            ),
          )
        : const PatchValue<List<Collection>>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_description = previous.description != next.description
        ? PatchValue<String>.set(next.description)
        : const PatchValue<String>.unchanged();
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
    final patch_optionGroups =
        !zorphyCollectionEquals(previous.optionGroups, next.optionGroups)
        ? PatchValue<List<ProductOptionGroup>>.delta(
            ListPatchDelta.diffKeyed(
              previous.optionGroups,
              next.optionGroups,
              keyOf: (element) => element.principalKey,
            ),
          )
        : const PatchValue<List<ProductOptionGroup>>.unchanged();
    final patch_slug = previous.slug != next.slug
        ? PatchValue<String>.set(next.slug)
        : const PatchValue<String>.unchanged();
    final patch_translations =
        !zorphyCollectionEquals(previous.translations, next.translations)
        ? PatchValue<List<ProductTranslation>>.delta(
            ListPatchDelta.diffKeyed(
              previous.translations,
              next.translations,
              keyOf: (element) => element.principalKey,
            ),
          )
        : const PatchValue<List<ProductTranslation>>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_variantList = previous.variantList != next.variantList
        ? PatchValue<ProductVariantList>.set(next.variantList)
        : const PatchValue<ProductVariantList>.unchanged();
    final patch_variants =
        !zorphyCollectionEquals(previous.variants, next.variants)
        ? PatchValue<List<ProductVariant>>.delta(
            ListPatchDelta.diffKeyed(
              previous.variants,
              next.variants,
              keyOf: (element) => element.principalKey,
            ),
          )
        : const PatchValue<List<ProductVariant>>.unchanged();
    return ProductPatch(
      enabled: patch_enabled,
      assets: patch_assets,
      collections: patch_collections,
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      description: patch_description,
      facetValues: patch_facetValues,
      featuredAsset: patch_featuredAsset,
      id: patch_id,
      languageCode: patch_languageCode,
      name: patch_name,
      optionGroups: patch_optionGroups,
      slug: patch_slug,
      translations: patch_translations,
      updatedAt: patch_updatedAt,
      variantList: patch_variantList,
      variants: patch_variants,
    );
  }

  static ZorphyBoundaryResult<ProductPatch> fromWire(Map<String, Object?> raw) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<bool>? enabledValue;
    if (ops != null && ops.containsKey('enabled')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['enabled'],
        '$prefix/enabled',
        violations,
      );
      enabledValue = (() {
        final enabledDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/enabled',
          violations,
        );
        return enabledDecoded == null
            ? null
            : PatchValue<bool>.set(enabledDecoded);
      })();
    }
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
    PatchValue<List<Collection>>? collectionsValue;
    if (ops != null && ops.containsKey('collections')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['collections'],
        '$prefix/collections',
        violations,
      );
      collectionsValue = (() {
        if (rawValue is List) {
          final decoded = ZorphyPatchWire.listValue<Collection>(
            rawValue,
            '$prefix/collections',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : Collection.fromWire(map).fold<Collection?>(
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
              : PatchValue<List<Collection>>.set(decoded);
        }
        if (rawValue is Map) {
          final decoded = ZorphyPatchWire.listDelta<Collection>(
            rawValue,
            '$prefix/collections',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : Collection.fromWire(map).fold<Collection?>(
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
              : PatchValue<List<Collection>>.delta(decoded);
        }
        violations.add(
          FieldViolation(
            path: '$prefix/collections',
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
    PatchValue<String>? descriptionValue;
    if (ops != null && ops.containsKey('description')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['description'],
        '$prefix/description',
        violations,
      );
      descriptionValue = (() {
        final descriptionDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/description',
          violations,
        );
        return descriptionDecoded == null
            ? null
            : PatchValue<String>.set(descriptionDecoded);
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
    PatchValue<List<ProductOptionGroup>>? optionGroupsValue;
    if (ops != null && ops.containsKey('optionGroups')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['optionGroups'],
        '$prefix/optionGroups',
        violations,
      );
      optionGroupsValue = (() {
        if (rawValue is List) {
          final decoded = ZorphyPatchWire.listValue<ProductOptionGroup>(
            rawValue,
            '$prefix/optionGroups',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : ProductOptionGroup.fromWire(map).fold<ProductOptionGroup?>(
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
              : PatchValue<List<ProductOptionGroup>>.set(decoded);
        }
        if (rawValue is Map) {
          final decoded = ZorphyPatchWire.listDelta<ProductOptionGroup>(
            rawValue,
            '$prefix/optionGroups',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : ProductOptionGroup.fromWire(map).fold<ProductOptionGroup?>(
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
              : PatchValue<List<ProductOptionGroup>>.delta(decoded);
        }
        violations.add(
          FieldViolation(
            path: '$prefix/optionGroups',
            expected: 'List<Object?> or a list delta',
            actual: ZorphyPatchWire.describe(rawValue),
          ),
        );
        return null;
      })();
    }
    PatchValue<String>? slugValue;
    if (ops != null && ops.containsKey('slug')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['slug'],
        '$prefix/slug',
        violations,
      );
      slugValue = (() {
        final slugDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/slug',
          violations,
        );
        return slugDecoded == null ? null : PatchValue<String>.set(slugDecoded);
      })();
    }
    PatchValue<List<ProductTranslation>>? translationsValue;
    if (ops != null && ops.containsKey('translations')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['translations'],
        '$prefix/translations',
        violations,
      );
      translationsValue = (() {
        if (rawValue is List) {
          final decoded = ZorphyPatchWire.listValue<ProductTranslation>(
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
                  : ProductTranslation.fromWire(map).fold<ProductTranslation?>(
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
              : PatchValue<List<ProductTranslation>>.set(decoded);
        }
        if (rawValue is Map) {
          final decoded = ZorphyPatchWire.listDelta<ProductTranslation>(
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
                  : ProductTranslation.fromWire(map).fold<ProductTranslation?>(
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
              : PatchValue<List<ProductTranslation>>.delta(decoded);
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
    PatchValue<ProductVariantList>? variantListValue;
    if (ops != null && ops.containsKey('variantList')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['variantList'],
        '$prefix/variantList',
        violations,
      );
      variantListValue = (() {
        final variantListDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/variantList',
            violations,
          );
          return map == null
              ? null
              : ProductVariantList.fromWire(map)
                    .fold<ProductVariantList?>((decoded) => decoded, (error) {
                      violations.addAll(
                        ZorphyPatchWire.prefix(
                          error.violations,
                          '$prefix/variantList',
                        ),
                      );
                      return null;
                    });
        })();
        return variantListDecoded == null
            ? null
            : PatchValue<ProductVariantList>.set(variantListDecoded);
      })();
    }
    PatchValue<List<ProductVariant>>? variantsValue;
    if (ops != null && ops.containsKey('variants')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['variants'],
        '$prefix/variants',
        violations,
      );
      variantsValue = (() {
        if (rawValue is List) {
          final decoded = ZorphyPatchWire.listValue<ProductVariant>(
            rawValue,
            '$prefix/variants',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : ProductVariant.fromWire(map).fold<ProductVariant?>(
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
              : PatchValue<List<ProductVariant>>.set(decoded);
        }
        if (rawValue is Map) {
          final decoded = ZorphyPatchWire.listDelta<ProductVariant>(
            rawValue,
            '$prefix/variants',
            violations,
            (element, elementPath, violations) => (() {
              final map = ZorphyPatchWire.asObject(
                element,
                elementPath,
                violations,
              );
              return map == null
                  ? null
                  : ProductVariant.fromWire(map).fold<ProductVariant?>(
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
              : PatchValue<List<ProductVariant>>.delta(decoded);
        }
        violations.add(
          FieldViolation(
            path: '$prefix/variants',
            expected: 'List<Object?> or a list delta',
            actual: ZorphyPatchWire.describe(rawValue),
          ),
        );
        return null;
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ProductPatch>(
        targetType: 'ProductPatch',
        violations: violations,
      );
    }
    return BoundaryOk<ProductPatch>(
      ProductPatch(
        enabled: enabledValue ?? const PatchValue<bool>.unchanged(),
        assets: assetsValue ?? const PatchValue<List<Asset>>.unchanged(),
        collections:
            collectionsValue ?? const PatchValue<List<Collection>>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        description: descriptionValue ?? const PatchValue<String>.unchanged(),
        facetValues:
            facetValuesValue ?? const PatchValue<List<FacetValue>>.unchanged(),
        featuredAsset:
            featuredAssetValue ?? const PatchValue<Asset?>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        languageCode:
            languageCodeValue ?? const PatchValue<LanguageCode>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        optionGroups:
            optionGroupsValue ??
            const PatchValue<List<ProductOptionGroup>>.unchanged(),
        slug: slugValue ?? const PatchValue<String>.unchanged(),
        translations:
            translationsValue ??
            const PatchValue<List<ProductTranslation>>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
        variantList:
            variantListValue ??
            const PatchValue<ProductVariantList>.unchanged(),
        variants:
            variantsValue ?? const PatchValue<List<ProductVariant>>.unchanged(),
      ),
    );
  }
}

class ProductMockData {
  ProductMockData._();

  static Product single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ProductMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Product.fromTrusted(
      enabled: (seed + 465) % 2 == 0,
      assets: [?AssetMockData.maybeSingle(seed: seed, depth: depth + 1)],
      collections: [
        ?CollectionMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      description: 'description-${seed}',
      facetValues: [
        ?FacetValueMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      featuredAsset: AssetMockData.maybeSingle(seed: seed, depth: depth + 1),
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      optionGroups: [
        ?ProductOptionGroupMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      slug: 'slug-${seed}',
      translations: [
        ?ProductTranslationMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      variantList: ProductVariantListMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      variants: [
        ?ProductVariantMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
    );
  }

  static Product? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Product> list({int count = 10}) {
    return List<Product>.generate(count, (index) => single(seed: index));
  }

  static ProductPatch samplePatch() {
    var patch = ProductPatch();
    patch = patch.withEnabled((0 + 465) % 2 == 0);
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withDescription('description-${0}');
    patch = patch.withId('id-${0}');
    patch = patch.withLanguageCode(
      LanguageCode.values[0 % LanguageCode.values.length],
    );
    patch = patch.withName('name-${0}');
    patch = patch.withSlug('slug-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class ProductWireFixtures {
  ProductWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProductMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('enabled'));
    maps.add(Map<String, Object?>.of(base)..['enabled'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('assets'));
    maps.add(Map<String, Object?>.of(base)..['assets'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('collections'));
    maps.add(Map<String, Object?>.of(base)..['collections'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('facetValues'));
    maps.add(Map<String, Object?>.of(base)..['facetValues'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('languageCode'));
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('optionGroups'));
    maps.add(Map<String, Object?>.of(base)..['optionGroups'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('slug'));
    maps.add(Map<String, Object?>.of(base)..['slug'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('translations'));
    maps.add(Map<String, Object?>.of(base)..['translations'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('variantList'));
    maps.add(Map<String, Object?>.of(base)..remove('variants'));
    maps.add(Map<String, Object?>.of(base)..['variants'] = 'not-a-list');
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

/// Typed lenses over [Product] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Product.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProductLenses {
  const ProductLenses();

  ZorphyLens<Product, bool> get enabled => const ZorphyLens<Product, bool>(
    path: Product.enabledPointer,
    get: _getEnabled,
    set: _setEnabled,
  );

  static bool _getEnabled(Product root) => root.enabled;

  static Product _setEnabled(Product root, bool value) =>
      root.copyWith(enabled: value);

  ZorphyLens<Product, List<Asset>> get assets =>
      const ZorphyLens<Product, List<Asset>>(
        path: Product.assetsPointer,
        get: _getAssets,
        set: _setAssets,
      );

  static List<Asset> _getAssets(Product root) => root.assets;

  static Product _setAssets(Product root, List<Asset> value) =>
      root.copyWith(assets: value);

  ZorphyLens<Product, List<Collection>> get collections =>
      const ZorphyLens<Product, List<Collection>>(
        path: Product.collectionsPointer,
        get: _getCollections,
        set: _setCollections,
      );

  static List<Collection> _getCollections(Product root) => root.collections;

  static Product _setCollections(Product root, List<Collection> value) =>
      root.copyWith(collections: value);

  ZorphyLens<Product, DateTime> get createdAt =>
      const ZorphyLens<Product, DateTime>(
        path: Product.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(Product root) => root.createdAt;

  static Product _setCreatedAt(Product root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<Product, Object?> get customFields =>
      const ZorphyLens<Product, Object?>(
        path: Product.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(Product root) => root.customFields;

  static Product _setCustomFields(Product root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<Product, String> get description =>
      const ZorphyLens<Product, String>(
        path: Product.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(Product root) => root.description;

  static Product _setDescription(Product root, String value) =>
      root.copyWith(description: value);

  ZorphyLens<Product, List<FacetValue>> get facetValues =>
      const ZorphyLens<Product, List<FacetValue>>(
        path: Product.facetValuesPointer,
        get: _getFacetValues,
        set: _setFacetValues,
      );

  static List<FacetValue> _getFacetValues(Product root) => root.facetValues;

  static Product _setFacetValues(Product root, List<FacetValue> value) =>
      root.copyWith(facetValues: value);

  ZorphyLens<Product, Asset?> get featuredAsset =>
      const ZorphyLens<Product, Asset?>(
        path: Product.featuredAssetPointer,
        get: _getFeaturedAsset,
        set: _setFeaturedAsset,
      );

  static Asset? _getFeaturedAsset(Product root) => root.featuredAsset;

  static Product _setFeaturedAsset(Product root, Asset? value) =>
      root.copyWith(featuredAsset: value);

  ZorphyLens<Product, String> get id => const ZorphyLens<Product, String>(
    path: Product.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Product root) => root.id;

  static Product _setId(Product root, String value) => root.copyWith(id: value);

  ZorphyLens<Product, LanguageCode> get languageCode =>
      const ZorphyLens<Product, LanguageCode>(
        path: Product.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode _getLanguageCode(Product root) => root.languageCode;

  static Product _setLanguageCode(Product root, LanguageCode value) =>
      root.copyWith(languageCode: value);

  ZorphyLens<Product, String> get name => const ZorphyLens<Product, String>(
    path: Product.namePointer,
    get: _getName,
    set: _setName,
  );

  static String _getName(Product root) => root.name;

  static Product _setName(Product root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<Product, List<ProductOptionGroup>> get optionGroups =>
      const ZorphyLens<Product, List<ProductOptionGroup>>(
        path: Product.optionGroupsPointer,
        get: _getOptionGroups,
        set: _setOptionGroups,
      );

  static List<ProductOptionGroup> _getOptionGroups(Product root) =>
      root.optionGroups;

  static Product _setOptionGroups(
    Product root,
    List<ProductOptionGroup> value,
  ) => root.copyWith(optionGroups: value);

  ZorphyLens<Product, String> get slug => const ZorphyLens<Product, String>(
    path: Product.slugPointer,
    get: _getSlug,
    set: _setSlug,
  );

  static String _getSlug(Product root) => root.slug;

  static Product _setSlug(Product root, String value) =>
      root.copyWith(slug: value);

  ZorphyLens<Product, List<ProductTranslation>> get translations =>
      const ZorphyLens<Product, List<ProductTranslation>>(
        path: Product.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<ProductTranslation> _getTranslations(Product root) =>
      root.translations;

  static Product _setTranslations(
    Product root,
    List<ProductTranslation> value,
  ) => root.copyWith(translations: value);

  ZorphyLens<Product, DateTime> get updatedAt =>
      const ZorphyLens<Product, DateTime>(
        path: Product.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(Product root) => root.updatedAt;

  static Product _setUpdatedAt(Product root, DateTime value) =>
      root.copyWith(updatedAt: value);

  ZorphyLens<Product, ProductVariantList> get variantList =>
      const ZorphyLens<Product, ProductVariantList>(
        path: Product.variantListPointer,
        get: _getVariantList,
        set: _setVariantList,
      );

  static ProductVariantList _getVariantList(Product root) => root.variantList;

  static Product _setVariantList(Product root, ProductVariantList value) =>
      root.copyWith(variantList: value);

  ZorphyLens<Product, List<ProductVariant>> get variants =>
      const ZorphyLens<Product, List<ProductVariant>>(
        path: Product.variantsPointer,
        get: _getVariants,
        set: _setVariants,
      );

  static List<ProductVariant> _getVariants(Product root) => root.variants;

  static Product _setVariants(Product root, List<ProductVariant> value) =>
      root.copyWith(variants: value);
}

/// Typed field descriptors over [Product] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProductFields.all`.
abstract final class ProductFields {
  static const ZorphyField<Product, bool> enabled = ZorphyField<Product, bool>(
    name: 'enabled',
    jsonKey: 'enabled',
    pointer: Product.enabledPointer,
    get: _getEnabled,
    set: _setEnabled,
  );

  static const ZorphyField<Product, List<Asset>> assets =
      ZorphyField<Product, List<Asset>>(
        name: 'assets',
        jsonKey: 'assets',
        pointer: Product.assetsPointer,
        get: _getAssets,
        set: _setAssets,
      );

  static const ZorphyField<Product, List<Collection>> collections =
      ZorphyField<Product, List<Collection>>(
        name: 'collections',
        jsonKey: 'collections',
        pointer: Product.collectionsPointer,
        get: _getCollections,
        set: _setCollections,
      );

  static const ZorphyField<Product, DateTime> createdAt =
      ZorphyField<Product, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: Product.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<Product, Object?> customFields =
      ZorphyField<Product, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: Product.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<Product, String> description =
      ZorphyField<Product, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: Product.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<Product, List<FacetValue>> facetValues =
      ZorphyField<Product, List<FacetValue>>(
        name: 'facetValues',
        jsonKey: 'facetValues',
        pointer: Product.facetValuesPointer,
        get: _getFacetValues,
        set: _setFacetValues,
      );

  static const ZorphyField<Product, Asset?> featuredAsset =
      ZorphyField<Product, Asset?>(
        name: 'featuredAsset',
        jsonKey: 'featuredAsset',
        pointer: Product.featuredAssetPointer,
        get: _getFeaturedAsset,
        set: _setFeaturedAsset,
      );

  static const ZorphyField<Product, String> id = ZorphyField<Product, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: Product.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<Product, LanguageCode> languageCode =
      ZorphyField<Product, LanguageCode>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: Product.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<Product, String> name = ZorphyField<Product, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: Product.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<Product, List<ProductOptionGroup>> optionGroups =
      ZorphyField<Product, List<ProductOptionGroup>>(
        name: 'optionGroups',
        jsonKey: 'optionGroups',
        pointer: Product.optionGroupsPointer,
        get: _getOptionGroups,
        set: _setOptionGroups,
      );

  static const ZorphyField<Product, String> slug = ZorphyField<Product, String>(
    name: 'slug',
    jsonKey: 'slug',
    pointer: Product.slugPointer,
    get: _getSlug,
    set: _setSlug,
  );

  static const ZorphyField<Product, List<ProductTranslation>> translations =
      ZorphyField<Product, List<ProductTranslation>>(
        name: 'translations',
        jsonKey: 'translations',
        pointer: Product.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static const ZorphyField<Product, DateTime> updatedAt =
      ZorphyField<Product, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: Product.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<Product, ProductVariantList> variantList =
      ZorphyField<Product, ProductVariantList>(
        name: 'variantList',
        jsonKey: 'variantList',
        pointer: Product.variantListPointer,
        get: _getVariantList,
        set: _setVariantList,
      );

  static const ZorphyField<Product, List<ProductVariant>> variants =
      ZorphyField<Product, List<ProductVariant>>(
        name: 'variants',
        jsonKey: 'variants',
        pointer: Product.variantsPointer,
        get: _getVariants,
        set: _setVariants,
      );

  static final List<ZorphyField<Product, Object?>> all = List.unmodifiable([
    enabled.asObject,
    assets.asObject,
    collections.asObject,
    createdAt.asObject,
    customFields.asObject,
    description.asObject,
    facetValues.asObject,
    featuredAsset.asObject,
    id.asObject,
    languageCode.asObject,
    name.asObject,
    optionGroups.asObject,
    slug.asObject,
    translations.asObject,
    updatedAt.asObject,
    variantList.asObject,
    variants.asObject,
  ]);

  static bool _getEnabled(Product root) => root.enabled;

  static Product _setEnabled(Product root, bool value) =>
      root.copyWith(enabled: value);

  static List<Asset> _getAssets(Product root) => root.assets;

  static Product _setAssets(Product root, List<Asset> value) =>
      root.copyWith(assets: value);

  static List<Collection> _getCollections(Product root) => root.collections;

  static Product _setCollections(Product root, List<Collection> value) =>
      root.copyWith(collections: value);

  static DateTime _getCreatedAt(Product root) => root.createdAt;

  static Product _setCreatedAt(Product root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(Product root) => root.customFields;

  static Product _setCustomFields(Product root, Object? value) =>
      root.copyWith(customFields: value);

  static String _getDescription(Product root) => root.description;

  static Product _setDescription(Product root, String value) =>
      root.copyWith(description: value);

  static List<FacetValue> _getFacetValues(Product root) => root.facetValues;

  static Product _setFacetValues(Product root, List<FacetValue> value) =>
      root.copyWith(facetValues: value);

  static Asset? _getFeaturedAsset(Product root) => root.featuredAsset;

  static Product _setFeaturedAsset(Product root, Asset? value) =>
      root.copyWith(featuredAsset: value);

  static String _getId(Product root) => root.id;

  static Product _setId(Product root, String value) => root.copyWith(id: value);

  static LanguageCode _getLanguageCode(Product root) => root.languageCode;

  static Product _setLanguageCode(Product root, LanguageCode value) =>
      root.copyWith(languageCode: value);

  static String _getName(Product root) => root.name;

  static Product _setName(Product root, String value) =>
      root.copyWith(name: value);

  static List<ProductOptionGroup> _getOptionGroups(Product root) =>
      root.optionGroups;

  static Product _setOptionGroups(
    Product root,
    List<ProductOptionGroup> value,
  ) => root.copyWith(optionGroups: value);

  static String _getSlug(Product root) => root.slug;

  static Product _setSlug(Product root, String value) =>
      root.copyWith(slug: value);

  static List<ProductTranslation> _getTranslations(Product root) =>
      root.translations;

  static Product _setTranslations(
    Product root,
    List<ProductTranslation> value,
  ) => root.copyWith(translations: value);

  static DateTime _getUpdatedAt(Product root) => root.updatedAt;

  static Product _setUpdatedAt(Product root, DateTime value) =>
      root.copyWith(updatedAt: value);

  static ProductVariantList _getVariantList(Product root) => root.variantList;

  static Product _setVariantList(Product root, ProductVariantList value) =>
      root.copyWith(variantList: value);

  static List<ProductVariant> _getVariants(Product root) => root.variants;

  static Product _setVariants(Product root, List<ProductVariant> value) =>
      root.copyWith(variants: value);
}

/// The reflection-free descriptor for [Product] (issue #251).
final class _ProductDescriptor
    implements
        ZorphySingleKeyDescriptor<Product>,
        ZorphyPatchWireDecodable<Product>,
        ZorphyKeyMapDigestible<Product>,
        ZorphySingleKeyDigestible<Product> {
  const _ProductDescriptor._();

  String get typeName {
    return 'Product';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<Product, Object?>> get principalKeyFields {
    return [
      Field<Product, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  Field<Product, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Product entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Product entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Product',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Product entity) {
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

  Object? keyComponent(Product entity, String field) {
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
          path: Product.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Product',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<Product, Object?>> get fields {
    return [
      Field<Product, Object?>(
        'enabled',
        (entity) => entity.enabled,
        (entity, value) => entity.copyWith(enabled: value as bool),
      ),
      Field<Product, Object?>(
        'assets',
        (entity) => entity.assets,
        (entity, value) => entity.copyWith(assets: value as List<Asset>),
      ),
      Field<Product, Object?>(
        'collections',
        (entity) => entity.collections,
        (entity, value) =>
            entity.copyWith(collections: value as List<Collection>),
      ),
      Field<Product, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      Field<Product, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      Field<Product, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      Field<Product, Object?>(
        'facetValues',
        (entity) => entity.facetValues,
        (entity, value) =>
            entity.copyWith(facetValues: value as List<FacetValue>),
      ),
      Field<Product, Object?>(
        'featuredAsset',
        (entity) => entity.featuredAsset,
        (entity, value) => entity.copyWith(featuredAsset: value as Asset?),
      ),
      Field<Product, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      Field<Product, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) => entity.copyWith(languageCode: value as LanguageCode),
      ),
      Field<Product, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      Field<Product, Object?>(
        'optionGroups',
        (entity) => entity.optionGroups,
        (entity, value) =>
            entity.copyWith(optionGroups: value as List<ProductOptionGroup>),
      ),
      Field<Product, Object?>(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as String),
      ),
      Field<Product, Object?>(
        'translations',
        (entity) => entity.translations,
        (entity, value) =>
            entity.copyWith(translations: value as List<ProductTranslation>),
      ),
      Field<Product, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      Field<Product, Object?>(
        'variantList',
        (entity) => entity.variantList,
        (entity, value) =>
            entity.copyWith(variantList: value as ProductVariantList),
      ),
      Field<Product, Object?>(
        'variants',
        (entity) => entity.variants,
        (entity, value) =>
            entity.copyWith(variants: value as List<ProductVariant>),
      ),
    ];
  }

  List<ZorphyIndex<Product>> get indexes {
    return const <ZorphyIndex<Product>>[];
  }

  ZorphyPatch<Product> diff(Product previous, Product next) {
    return ProductPatch.diff(previous, next);
  }

  Product applyPatch(Product entity, ZorphyPatch<Product> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Product entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Product> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Product.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Product>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ProductPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Product>>>(
          (value) => BoundaryOk<ZorphyPatch<Product>>(value),
          (error) => BoundaryErr<ZorphyPatch<Product>>(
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

  Object principalKeyOf(Product entity) {
    return entity.id;
  }

  Field<Product, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(ZorphyPatch<Product> a, ZorphyPatch<Product> b) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<Product> composePatches(
    ZorphyPatch<Product> base,
    ZorphyPatch<Product> next,
  ) {
    return base.compose(next);
  }
}
