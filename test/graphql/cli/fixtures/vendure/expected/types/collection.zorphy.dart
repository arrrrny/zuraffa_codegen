// dart format width=80
part of 'collection.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class Collection
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  Collection.fromTrusted({
    required List<Asset> assets,
    required List<CollectionBreadcrumb> breadcrumbs,
    List<Collection>? children,
    required this.createdAt,
    this.customFields,
    required this.description,
    this.featuredAsset,
    required List<ConfigurableOperation> filters,
    required this.id,
    this.languageCode,
    required this.name,
    this.parent,
    required this.parentId,
    required this.position,
    required this.productVariants,
    required this.slug,
    required List<CollectionTranslation> translations,
    required this.updatedAt,
  }) : assets = List<Asset>.unmodifiable(assets),
       breadcrumbs = List<CollectionBreadcrumb>.unmodifiable(breadcrumbs),
       children = children == null
           ? null
           : List<Collection>.unmodifiable(children),
       filters = List<ConfigurableOperation>.unmodifiable(filters),
       translations = List<CollectionTranslation>.unmodifiable(translations);

  final List<Asset> assets;

  final List<CollectionBreadcrumb> breadcrumbs;

  final List<Collection>? children;

  final DateTime createdAt;

  final Object? customFields;

  final String description;

  final Asset? featuredAsset;

  final List<ConfigurableOperation> filters;

  final String id;

  final LanguageCode? languageCode;

  final String name;

  final Collection? parent;

  final String parentId;

  final int position;

  final ProductVariantList productVariants;

  final String slug;

  final List<CollectionTranslation> translations;

  final DateTime updatedAt;

  static const CollectionLenses lenses = CollectionLenses();

  static const ZorphySingleKeyDescriptor<Collection> descriptor =
      _CollectionDescriptor._();

  static const String assetsPointer = '/assets';

  static const String breadcrumbsPointer = '/breadcrumbs';

  static const String childrenPointer = '/children';

  static const String createdAtPointer = '/createdAt';

  static const String customFieldsPointer = '/customFields';

  static const String descriptionPointer = '/description';

  static const String featuredAssetPointer = '/featuredAsset';

  static const String filtersPointer = '/filters';

  static const String idPointer = '/id';

  static const String languageCodePointer = '/languageCode';

  static const String namePointer = '/name';

  static const String parentPointer = '/parent';

  static const String parentIdPointer = '/parentId';

  static const String positionPointer = '/position';

  static const String productVariantsPointer = '/productVariants';

  static const String slugPointer = '/slug';

  static const String translationsPointer = '/translations';

  static const String updatedAtPointer = '/updatedAt';

  CollectionCopyWith get copyWith => _CollectionCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Collection &&
        ZorphyCollections.equals(this.assets, other.assets) &&
        ZorphyCollections.equals(this.breadcrumbs, other.breadcrumbs) &&
        ZorphyCollections.equals(this.children, other.children) &&
        this.createdAt == other.createdAt &&
        this.customFields == other.customFields &&
        this.description == other.description &&
        this.featuredAsset == other.featuredAsset &&
        ZorphyCollections.equals(this.filters, other.filters) &&
        this.id == other.id &&
        this.languageCode == other.languageCode &&
        this.name == other.name &&
        this.parent == other.parent &&
        this.parentId == other.parentId &&
        this.position == other.position &&
        this.productVariants == other.productVariants &&
        this.slug == other.slug &&
        ZorphyCollections.equals(this.translations, other.translations) &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    ZorphyCollections.hash(assets),
    ZorphyCollections.hash(breadcrumbs),
    ZorphyCollections.hash(children),
    createdAt,
    customFields,
    description,
    featuredAsset,
    ZorphyCollections.hash(filters),
    id,
    languageCode,
    name,
    parent,
    parentId,
    position,
    productVariants,
    slug,
    ZorphyCollections.hash(translations),
    updatedAt,
  ]);

  @override
  String toString() =>
      'Collection(assets: ${assets}, breadcrumbs: ${breadcrumbs}, children: ${children}, createdAt: ${createdAt}, customFields: ${customFields}, description: ${description}, featuredAsset: ${featuredAsset}, filters: ${filters}, id: ${id}, languageCode: ${languageCode}, name: ${name}, parent: ${parent}, parentId: ${parentId}, position: ${position}, productVariants: ${productVariants}, slug: ${slug}, translations: ${translations}, updatedAt: ${updatedAt})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Collection> fromWire(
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
      return BoundaryErr<Collection>(
        targetType: 'Collection',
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
          'breadcrumbs',
          'children',
          'createdAt',
          'customFields',
          'description',
          'featuredAsset',
          'filters',
          'id',
          'languageCode',
          'name',
          'parent',
          'parentId',
          'position',
          'productVariants',
          'slug',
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
    final Object? raw_breadcrumbs = rawMap['breadcrumbs'];
    List<CollectionBreadcrumb>? _breadcrumbs;
    final list_breadcrumbs = _boundaryList(
      raw_breadcrumbs,
      breadcrumbsPointer,
      violations,
    );
    if (list_breadcrumbs != null) {
      final decoded_breadcrumbs = <CollectionBreadcrumb>[];
      for (var i = 0; i < list_breadcrumbs.length; i++) {
        final path_breadcrumbs = breadcrumbsPointer + '[$i]';
        final element_breadcrumbs = _boundaryObject(
          list_breadcrumbs[i],
          path_breadcrumbs,
          violations,
        );
        if (element_breadcrumbs != null) {
          CollectionBreadcrumb.fromWire(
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
    final Object? raw_children = rawMap['children'];
    List<Collection>? _children;
    if (raw_children != null) {
      final list_children = _boundaryList(
        raw_children,
        childrenPointer,
        violations,
      );
      if (list_children != null) {
        final decoded_children = <Collection>[];
        for (var i = 0; i < list_children.length; i++) {
          final path_children = childrenPointer + '[$i]';
          final element_children = _boundaryObject(
            list_children[i],
            path_children,
            violations,
          );
          if (element_children != null) {
            Collection.fromWire(
              element_children,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_children.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_children),
              ),
            );
          }
        }
        _children = decoded_children;
      }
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
    final Object? raw_filters = rawMap['filters'];
    List<ConfigurableOperation>? _filters;
    final list_filters = _boundaryList(raw_filters, filtersPointer, violations);
    if (list_filters != null) {
      final decoded_filters = <ConfigurableOperation>[];
      for (var i = 0; i < list_filters.length; i++) {
        final path_filters = filtersPointer + '[$i]';
        final element_filters = _boundaryObject(
          list_filters[i],
          path_filters,
          violations,
        );
        if (element_filters != null) {
          ConfigurableOperation.fromWire(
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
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
    final Object? raw_parent = rawMap['parent'];
    Collection? _parent;
    if (raw_parent != null) {
      final map_parent = _boundaryObject(raw_parent, parentPointer, violations);
      if (map_parent != null) {
        Collection.fromWire(
          map_parent,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _parent = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, parentPointer),
          ),
        );
      }
    }
    final Object? raw_parentId = rawMap['parentId'];
    final String? _parentId = _boundaryAs<String>(
      raw_parentId,
      parentIdPointer,
      violations,
    );
    final Object? raw_position = rawMap['position'];
    final int? _position = _boundaryAs<int>(
      raw_position,
      positionPointer,
      violations,
    );
    final Object? raw_productVariants = rawMap['productVariants'];
    ProductVariantList? _productVariants;
    final map_productVariants = _boundaryObject(
      raw_productVariants,
      productVariantsPointer,
      violations,
    );
    if (map_productVariants != null) {
      ProductVariantList.fromWire(
        map_productVariants,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _productVariants = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, productVariantsPointer),
        ),
      );
    }
    final Object? raw_slug = rawMap['slug'];
    final String? _slug = _boundaryAs<String>(
      raw_slug,
      slugPointer,
      violations,
    );
    final Object? raw_translations = rawMap['translations'];
    List<CollectionTranslation>? _translations;
    final list_translations = _boundaryList(
      raw_translations,
      translationsPointer,
      violations,
    );
    if (list_translations != null) {
      final decoded_translations = <CollectionTranslation>[];
      for (var i = 0; i < list_translations.length; i++) {
        final path_translations = translationsPointer + '[$i]';
        final element_translations = _boundaryObject(
          list_translations[i],
          path_translations,
          violations,
        );
        if (element_translations != null) {
          CollectionTranslation.fromWire(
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
      return BoundaryErr<Collection>(
        targetType: 'Collection',
        violations: violations,
      );
    }
    return BoundaryOk<Collection>(
      Collection.fromTrusted(
        assets: _assets!,
        breadcrumbs: _breadcrumbs!,
        children: _children,
        createdAt: _createdAt!,
        customFields: _customFields,
        description: _description!,
        featuredAsset: _featuredAsset,
        filters: _filters!,
        id: _id!,
        languageCode: _languageCode,
        name: _name!,
        parent: _parent,
        parentId: _parentId!,
        position: _position!,
        productVariants: _productVariants!,
        slug: _slug!,
        translations: _translations!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Collection',
      );
    }
    final map = <String, Object?>{};
    map['assets'] = this.assets
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['breadcrumbs'] = this.breadcrumbs
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _children = this.children;
    if (_children != null) {
      map['children'] = _children
          .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
          .toList();
    }
    map['createdAt'] = this.createdAt.toIso8601String();
    final _customFields = this.customFields;
    if (_customFields != null) {
      map['customFields'] = _customFields;
    }
    map['description'] = this.description;
    final _featuredAsset = this.featuredAsset;
    if (_featuredAsset != null) {
      map['featuredAsset'] = _featuredAsset.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    map['filters'] = this.filters
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['id'] = this.id;
    final _languageCode = this.languageCode;
    if (_languageCode != null) {
      map['languageCode'] = _languageCode.toWire();
    }
    map['name'] = this.name;
    final _parent = this.parent;
    if (_parent != null) {
      map['parent'] = _parent.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    map['parentId'] = this.parentId;
    map['position'] = this.position;
    map['productVariants'] = this.productVariants.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['slug'] = this.slug;
    map['translations'] = this.translations
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<Collection> fromJson(Map<String, dynamic> json) {
    return Collection.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Collection].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Collection, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/parent/')) {
        final nested = Collection.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<Collection, Object?>(
          path: parentPointer + nested.path,
          get: (root) {
            final parent = root.parent;
            return parent == null ? null : nested.get(parent);
          },
          set: (root, value) {
            final parent = root.parent;
            if (parent == null) return root;
            if (value == null) return root;
            return root.copyWith(parent: nested.set(parent, value));
          },
        );
      }
    }
    return switch (pointer) {
      assetsPointer => ZorphyLens<Collection, Object?>(
        path: assetsPointer,
        get: (root) => root.assets,
        set: (root, value) => root.copyWith(assets: value as List<Asset>),
      ),
      breadcrumbsPointer => ZorphyLens<Collection, Object?>(
        path: breadcrumbsPointer,
        get: (root) => root.breadcrumbs,
        set: (root, value) =>
            root.copyWith(breadcrumbs: value as List<CollectionBreadcrumb>),
      ),
      childrenPointer => ZorphyLens<Collection, Object?>(
        path: childrenPointer,
        get: (root) => root.children,
        set: (root, value) =>
            root.copyWith(children: value as List<Collection>?),
      ),
      createdAtPointer => ZorphyLens<Collection, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      customFieldsPointer => ZorphyLens<Collection, Object?>(
        path: customFieldsPointer,
        get: (root) => root.customFields,
        set: (root, value) => root.copyWith(customFields: value),
      ),
      descriptionPointer => ZorphyLens<Collection, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String),
      ),
      featuredAssetPointer => ZorphyLens<Collection, Object?>(
        path: featuredAssetPointer,
        get: (root) => root.featuredAsset,
        set: (root, value) => root.copyWith(featuredAsset: value as Asset?),
      ),
      filtersPointer => ZorphyLens<Collection, Object?>(
        path: filtersPointer,
        get: (root) => root.filters,
        set: (root, value) =>
            root.copyWith(filters: value as List<ConfigurableOperation>),
      ),
      idPointer => ZorphyLens<Collection, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      languageCodePointer => ZorphyLens<Collection, Object?>(
        path: languageCodePointer,
        get: (root) => root.languageCode,
        set: (root, value) =>
            root.copyWith(languageCode: value as LanguageCode?),
      ),
      namePointer => ZorphyLens<Collection, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      parentPointer => ZorphyLens<Collection, Object?>(
        path: parentPointer,
        get: (root) => root.parent,
        set: (root, value) => root.copyWith(parent: value as Collection?),
      ),
      parentIdPointer => ZorphyLens<Collection, Object?>(
        path: parentIdPointer,
        get: (root) => root.parentId,
        set: (root, value) => root.copyWith(parentId: value as String),
      ),
      positionPointer => ZorphyLens<Collection, Object?>(
        path: positionPointer,
        get: (root) => root.position,
        set: (root, value) => root.copyWith(position: value as int),
      ),
      productVariantsPointer => ZorphyLens<Collection, Object?>(
        path: productVariantsPointer,
        get: (root) => root.productVariants,
        set: (root, value) =>
            root.copyWith(productVariants: value as ProductVariantList),
      ),
      slugPointer => ZorphyLens<Collection, Object?>(
        path: slugPointer,
        get: (root) => root.slug,
        set: (root, value) => root.copyWith(slug: value as String),
      ),
      translationsPointer => ZorphyLens<Collection, Object?>(
        path: translationsPointer,
        get: (root) => root.translations,
        set: (root, value) =>
            root.copyWith(translations: value as List<CollectionTranslation>),
      ),
      updatedAtPointer => ZorphyLens<Collection, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class CollectionCopyWith {
  Collection call({
    List<Asset>? assets,
    List<CollectionBreadcrumb>? breadcrumbs,
    Object? children = _sentinel,
    DateTime? createdAt,
    Object? customFields = _sentinel,
    String? description,
    Object? featuredAsset = _sentinel,
    List<ConfigurableOperation>? filters,
    String? id,
    Object? languageCode = _sentinel,
    String? name,
    Object? parent = _sentinel,
    String? parentId,
    int? position,
    ProductVariantList? productVariants,
    String? slug,
    List<CollectionTranslation>? translations,
    DateTime? updatedAt,
  });
}

final class _CollectionCopyWith implements CollectionCopyWith {
  const _CollectionCopyWith(this._value);

  final Collection _value;

  @override
  Collection call({
    Object? assets,
    Object? breadcrumbs,
    Object? children = _sentinel,
    Object? createdAt,
    Object? customFields = _sentinel,
    Object? description,
    Object? featuredAsset = _sentinel,
    Object? filters,
    Object? id,
    Object? languageCode = _sentinel,
    Object? name,
    Object? parent = _sentinel,
    Object? parentId,
    Object? position,
    Object? productVariants,
    Object? slug,
    Object? translations,
    Object? updatedAt,
  }) {
    _value;
    return Collection.fromTrusted(
      assets: assets == null ? _value.assets : assets as List<Asset>,
      breadcrumbs: breadcrumbs == null
          ? _value.breadcrumbs
          : breadcrumbs as List<CollectionBreadcrumb>,
      children: _zorphyCopyWithIdentical(children, _sentinel)
          ? _value.children
          : children as List<Collection>?,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      customFields: _zorphyCopyWithIdentical(customFields, _sentinel)
          ? _value.customFields
          : customFields,
      description: description == null
          ? _value.description
          : description as String,
      featuredAsset: _zorphyCopyWithIdentical(featuredAsset, _sentinel)
          ? _value.featuredAsset
          : featuredAsset as Asset?,
      filters: filters == null
          ? _value.filters
          : filters as List<ConfigurableOperation>,
      id: id == null ? _value.id : id as String,
      languageCode: _zorphyCopyWithIdentical(languageCode, _sentinel)
          ? _value.languageCode
          : languageCode as LanguageCode?,
      name: name == null ? _value.name : name as String,
      parent: _zorphyCopyWithIdentical(parent, _sentinel)
          ? _value.parent
          : parent as Collection?,
      parentId: parentId == null ? _value.parentId : parentId as String,
      position: position == null ? _value.position : position as int,
      productVariants: productVariants == null
          ? _value.productVariants
          : productVariants as ProductVariantList,
      slug: slug == null ? _value.slug : slug as String,
      translations: translations == null
          ? _value.translations
          : translations as List<CollectionTranslation>,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

final class CollectionPatch implements ZorphyPatch<Collection> {
  CollectionPatch({
    PatchValue<List<Asset>> assets = const PatchValue.unchanged(),
    PatchValue<List<CollectionBreadcrumb>> breadcrumbs =
        const PatchValue.unchanged(),
    PatchValue<List<Collection>?> children = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<Object?> customFields = const PatchValue.unchanged(),
    PatchValue<String> description = const PatchValue.unchanged(),
    PatchValue<Asset?> featuredAsset = const PatchValue.unchanged(),
    PatchValue<List<ConfigurableOperation>> filters =
        const PatchValue.unchanged(),
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<LanguageCode?> languageCode = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<Collection?> parent = const PatchValue.unchanged(),
    PatchValue<String> parentId = const PatchValue.unchanged(),
    PatchValue<int> position = const PatchValue.unchanged(),
    PatchValue<ProductVariantList> productVariants =
        const PatchValue.unchanged(),
    PatchValue<String> slug = const PatchValue.unchanged(),
    PatchValue<List<CollectionTranslation>> translations =
        const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
  }) : assets = assets,
       breadcrumbs = breadcrumbs,
       children = children,
       createdAt = createdAt,
       customFields = customFields,
       description = description,
       featuredAsset = featuredAsset,
       filters = filters,
       id = id,
       languageCode = languageCode,
       name = name,
       parent = parent,
       parentId = parentId,
       position = position,
       productVariants = productVariants,
       slug = slug,
       translations = translations,
       updatedAt = updatedAt;

  final PatchValue<List<Asset>> assets;

  final PatchValue<List<CollectionBreadcrumb>> breadcrumbs;

  final PatchValue<List<Collection>?> children;

  final PatchValue<DateTime> createdAt;

  final PatchValue<Object?> customFields;

  final PatchValue<String> description;

  final PatchValue<Asset?> featuredAsset;

  final PatchValue<List<ConfigurableOperation>> filters;

  final PatchValue<String> id;

  final PatchValue<LanguageCode?> languageCode;

  final PatchValue<String> name;

  final PatchValue<Collection?> parent;

  final PatchValue<String> parentId;

  final PatchValue<int> position;

  final PatchValue<ProductVariantList> productVariants;

  final PatchValue<String> slug;

  final PatchValue<List<CollectionTranslation>> translations;

  final PatchValue<DateTime> updatedAt;

  CollectionPatch withAssets(List<Asset> value) {
    return CollectionPatch(
      assets: PatchValue.set(value),
      breadcrumbs: this.breadcrumbs,
      children: this.children,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      featuredAsset: this.featuredAsset,
      filters: this.filters,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      position: this.position,
      productVariants: this.productVariants,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  CollectionPatch withBreadcrumbs(List<CollectionBreadcrumb> value) {
    return CollectionPatch(
      assets: this.assets,
      breadcrumbs: PatchValue.set(value),
      children: this.children,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      featuredAsset: this.featuredAsset,
      filters: this.filters,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      position: this.position,
      productVariants: this.productVariants,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  CollectionPatch withChildren(List<Collection>? value) {
    return CollectionPatch(
      assets: this.assets,
      breadcrumbs: this.breadcrumbs,
      children: PatchValue.set(value),
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      featuredAsset: this.featuredAsset,
      filters: this.filters,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      position: this.position,
      productVariants: this.productVariants,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  CollectionPatch withCreatedAt(DateTime value) {
    return CollectionPatch(
      assets: this.assets,
      breadcrumbs: this.breadcrumbs,
      children: this.children,
      createdAt: PatchValue.set(value),
      customFields: this.customFields,
      description: this.description,
      featuredAsset: this.featuredAsset,
      filters: this.filters,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      position: this.position,
      productVariants: this.productVariants,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  CollectionPatch withCustomFields(Object? value) {
    return CollectionPatch(
      assets: this.assets,
      breadcrumbs: this.breadcrumbs,
      children: this.children,
      createdAt: this.createdAt,
      customFields: PatchValue.set(value),
      description: this.description,
      featuredAsset: this.featuredAsset,
      filters: this.filters,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      position: this.position,
      productVariants: this.productVariants,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  CollectionPatch withDescription(String value) {
    return CollectionPatch(
      assets: this.assets,
      breadcrumbs: this.breadcrumbs,
      children: this.children,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: PatchValue.set(value),
      featuredAsset: this.featuredAsset,
      filters: this.filters,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      position: this.position,
      productVariants: this.productVariants,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  CollectionPatch withFeaturedAsset(Asset? value) {
    return CollectionPatch(
      assets: this.assets,
      breadcrumbs: this.breadcrumbs,
      children: this.children,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      featuredAsset: PatchValue.set(value),
      filters: this.filters,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      position: this.position,
      productVariants: this.productVariants,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  CollectionPatch withFilters(List<ConfigurableOperation> value) {
    return CollectionPatch(
      assets: this.assets,
      breadcrumbs: this.breadcrumbs,
      children: this.children,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      featuredAsset: this.featuredAsset,
      filters: PatchValue.set(value),
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      position: this.position,
      productVariants: this.productVariants,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  CollectionPatch withId(String value) {
    return CollectionPatch(
      assets: this.assets,
      breadcrumbs: this.breadcrumbs,
      children: this.children,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      featuredAsset: this.featuredAsset,
      filters: this.filters,
      id: PatchValue.set(value),
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      position: this.position,
      productVariants: this.productVariants,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  CollectionPatch withLanguageCode(LanguageCode? value) {
    return CollectionPatch(
      assets: this.assets,
      breadcrumbs: this.breadcrumbs,
      children: this.children,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      featuredAsset: this.featuredAsset,
      filters: this.filters,
      id: this.id,
      languageCode: PatchValue.set(value),
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      position: this.position,
      productVariants: this.productVariants,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  CollectionPatch withName(String value) {
    return CollectionPatch(
      assets: this.assets,
      breadcrumbs: this.breadcrumbs,
      children: this.children,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      featuredAsset: this.featuredAsset,
      filters: this.filters,
      id: this.id,
      languageCode: this.languageCode,
      name: PatchValue.set(value),
      parent: this.parent,
      parentId: this.parentId,
      position: this.position,
      productVariants: this.productVariants,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  CollectionPatch withParent(Collection? value) {
    return CollectionPatch(
      assets: this.assets,
      breadcrumbs: this.breadcrumbs,
      children: this.children,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      featuredAsset: this.featuredAsset,
      filters: this.filters,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: PatchValue.set(value),
      parentId: this.parentId,
      position: this.position,
      productVariants: this.productVariants,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  CollectionPatch withParentId(String value) {
    return CollectionPatch(
      assets: this.assets,
      breadcrumbs: this.breadcrumbs,
      children: this.children,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      featuredAsset: this.featuredAsset,
      filters: this.filters,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: PatchValue.set(value),
      position: this.position,
      productVariants: this.productVariants,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  CollectionPatch withPosition(int value) {
    return CollectionPatch(
      assets: this.assets,
      breadcrumbs: this.breadcrumbs,
      children: this.children,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      featuredAsset: this.featuredAsset,
      filters: this.filters,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      position: PatchValue.set(value),
      productVariants: this.productVariants,
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  CollectionPatch withProductVariants(ProductVariantList value) {
    return CollectionPatch(
      assets: this.assets,
      breadcrumbs: this.breadcrumbs,
      children: this.children,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      featuredAsset: this.featuredAsset,
      filters: this.filters,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      position: this.position,
      productVariants: PatchValue.set(value),
      slug: this.slug,
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  CollectionPatch withSlug(String value) {
    return CollectionPatch(
      assets: this.assets,
      breadcrumbs: this.breadcrumbs,
      children: this.children,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      featuredAsset: this.featuredAsset,
      filters: this.filters,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      position: this.position,
      productVariants: this.productVariants,
      slug: PatchValue.set(value),
      translations: this.translations,
      updatedAt: this.updatedAt,
    );
  }

  CollectionPatch withTranslations(List<CollectionTranslation> value) {
    return CollectionPatch(
      assets: this.assets,
      breadcrumbs: this.breadcrumbs,
      children: this.children,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      featuredAsset: this.featuredAsset,
      filters: this.filters,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      position: this.position,
      productVariants: this.productVariants,
      slug: this.slug,
      translations: PatchValue.set(value),
      updatedAt: this.updatedAt,
    );
  }

  CollectionPatch withUpdatedAt(DateTime value) {
    return CollectionPatch(
      assets: this.assets,
      breadcrumbs: this.breadcrumbs,
      children: this.children,
      createdAt: this.createdAt,
      customFields: this.customFields,
      description: this.description,
      featuredAsset: this.featuredAsset,
      filters: this.filters,
      id: this.id,
      languageCode: this.languageCode,
      name: this.name,
      parent: this.parent,
      parentId: this.parentId,
      position: this.position,
      productVariants: this.productVariants,
      slug: this.slug,
      translations: this.translations,
      updatedAt: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return assets.isUnchanged &&
        breadcrumbs.isUnchanged &&
        children.isUnchanged &&
        createdAt.isUnchanged &&
        customFields.isUnchanged &&
        description.isUnchanged &&
        featuredAsset.isUnchanged &&
        filters.isUnchanged &&
        id.isUnchanged &&
        languageCode.isUnchanged &&
        name.isUnchanged &&
        parent.isUnchanged &&
        parentId.isUnchanged &&
        position.isUnchanged &&
        productVariants.isUnchanged &&
        slug.isUnchanged &&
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
            ? Collection.assetsPointer
            : '${Collection.assetsPointer}$pointer',
      );
    }
    for (final pointer in this.breadcrumbs.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.breadcrumbsPointer
            : '${Collection.breadcrumbsPointer}$pointer',
      );
    }
    for (final pointer in this.children.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.childrenPointer
            : '${Collection.childrenPointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.createdAtPointer
            : '${Collection.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.customFields.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.customFieldsPointer
            : '${Collection.customFieldsPointer}$pointer',
      );
    }
    for (final pointer in this.description.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.descriptionPointer
            : '${Collection.descriptionPointer}$pointer',
      );
    }
    for (final pointer in this.featuredAsset.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.featuredAssetPointer
            : '${Collection.featuredAssetPointer}$pointer',
      );
    }
    for (final pointer in this.filters.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.filtersPointer
            : '${Collection.filtersPointer}$pointer',
      );
    }
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.idPointer
            : '${Collection.idPointer}$pointer',
      );
    }
    for (final pointer in this.languageCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.languageCodePointer
            : '${Collection.languageCodePointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.namePointer
            : '${Collection.namePointer}$pointer',
      );
    }
    for (final pointer in this.parent.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.parentPointer
            : '${Collection.parentPointer}$pointer',
      );
    }
    for (final pointer in this.parentId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.parentIdPointer
            : '${Collection.parentIdPointer}$pointer',
      );
    }
    for (final pointer in this.position.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.positionPointer
            : '${Collection.positionPointer}$pointer',
      );
    }
    for (final pointer in this.productVariants.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.productVariantsPointer
            : '${Collection.productVariantsPointer}$pointer',
      );
    }
    for (final pointer in this.slug.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.slugPointer
            : '${Collection.slugPointer}$pointer',
      );
    }
    for (final pointer in this.translations.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.translationsPointer
            : '${Collection.translationsPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Collection.updatedAtPointer
            : '${Collection.updatedAtPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Collection apply(covariant Collection target) {
    if (isEmpty) return target;
    return target.copyWith(
      assets: this.assets.isUnchanged ? target.assets : this.assets.valueOrNull,
      breadcrumbs: this.breadcrumbs.isUnchanged
          ? target.breadcrumbs
          : this.breadcrumbs.valueOrNull,
      children: this.children.isUnchanged
          ? target.children
          : this.children.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      customFields: this.customFields.isUnchanged
          ? target.customFields
          : this.customFields.valueOrNull,
      description: this.description.isUnchanged
          ? target.description
          : this.description.valueOrNull,
      featuredAsset: this.featuredAsset.isUnchanged
          ? target.featuredAsset
          : this.featuredAsset.valueOrNull,
      filters: this.filters.isUnchanged
          ? target.filters
          : this.filters.valueOrNull,
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      languageCode: this.languageCode.isUnchanged
          ? target.languageCode
          : this.languageCode.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      parent: this.parent.isUnchanged ? target.parent : this.parent.valueOrNull,
      parentId: this.parentId.isUnchanged
          ? target.parentId
          : this.parentId.valueOrNull,
      position: this.position.isUnchanged
          ? target.position
          : this.position.valueOrNull,
      productVariants: this.productVariants.isUnchanged
          ? target.productVariants
          : this.productVariants.valueOrNull,
      slug: this.slug.isUnchanged ? target.slug : this.slug.valueOrNull,
      translations: this.translations.isUnchanged
          ? target.translations
          : this.translations.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
    );
  }

  @override
  CollectionPatch compose(ZorphyPatch<Collection> next) {
    if (next.isEmpty) return this;
    if (next is! CollectionPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'CollectionPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return CollectionPatch(
      assets: next.assets.isUnchanged ? this.assets : next.assets,
      breadcrumbs: next.breadcrumbs.isUnchanged
          ? this.breadcrumbs
          : next.breadcrumbs,
      children: next.children.isUnchanged ? this.children : next.children,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      customFields: next.customFields.isUnchanged
          ? this.customFields
          : next.customFields,
      description: next.description.isUnchanged
          ? this.description
          : next.description,
      featuredAsset: next.featuredAsset.isUnchanged
          ? this.featuredAsset
          : next.featuredAsset,
      filters: next.filters.isUnchanged ? this.filters : next.filters,
      id: next.id.isUnchanged ? this.id : next.id,
      languageCode: next.languageCode.isUnchanged
          ? this.languageCode
          : next.languageCode,
      name: next.name.isUnchanged ? this.name : next.name,
      parent: next.parent.isUnchanged ? this.parent : next.parent,
      parentId: next.parentId.isUnchanged ? this.parentId : next.parentId,
      position: next.position.isUnchanged ? this.position : next.position,
      productVariants: next.productVariants.isUnchanged
          ? this.productVariants
          : next.productVariants,
      slug: next.slug.isUnchanged ? this.slug : next.slug,
      translations: next.translations.isUnchanged
          ? this.translations
          : next.translations,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
    );
  }

  @override
  CollectionPatch invert(Collection before) {
    return CollectionPatch(
      assets: this.assets.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.assets),
      breadcrumbs: this.breadcrumbs.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.breadcrumbs),
      children: this.children.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.children),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      customFields: this.customFields.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.customFields),
      description: this.description.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.description),
      featuredAsset: this.featuredAsset.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.featuredAsset),
      filters: this.filters.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.filters),
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      languageCode: this.languageCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.languageCode),
      name: this.name.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.name),
      parent: this.parent.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.parent),
      parentId: this.parentId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.parentId),
      position: this.position.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.position),
      productVariants: this.productVariants.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.productVariants),
      slug: this.slug.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.slug),
      translations: this.translations.isUnchanged
          ? const PatchValue.unchanged()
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
    if (this.breadcrumbs.isSet)
      wire['breadcrumbs'] = this.breadcrumbs.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.children.isSet)
      wire['children'] = this.children.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.customFields.isSet)
      wire['customFields'] = this.customFields.valueOrNull;
    if (this.description.isSet)
      wire['description'] = this.description.valueOrNull;
    if (this.featuredAsset.isSet)
      wire['featuredAsset'] = this.featuredAsset.valueOrNull?.toWire();
    if (this.filters.isSet)
      wire['filters'] = this.filters.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.languageCode.isSet)
      wire['languageCode'] = this.languageCode.valueOrNull == null
          ? null
          : EnumName(this.languageCode.valueOrNull!).name;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.parent.isSet) wire['parent'] = this.parent.valueOrNull?.toWire();
    if (this.parentId.isSet) wire['parentId'] = this.parentId.valueOrNull;
    if (this.position.isSet) wire['position'] = this.position.valueOrNull;
    if (this.productVariants.isSet)
      wire['productVariants'] = this.productVariants.valueOrNull?.toWire();
    if (this.slug.isSet) wire['slug'] = this.slug.valueOrNull;
    if (this.translations.isSet)
      wire['translations'] = this.translations.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Collection',
      'patchKind': 'Collection',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static CollectionPatch diff(Collection previous, Collection next) {
    if (identical(previous, next)) return CollectionPatch();
    final patch_assets = !zorphyCollectionEquals(previous.assets, next.assets)
        ? PatchValue<List<Asset>>.set(next.assets)
        : const PatchValue<List<Asset>>.unchanged();
    final patch_breadcrumbs =
        !zorphyCollectionEquals(previous.breadcrumbs, next.breadcrumbs)
        ? PatchValue<List<CollectionBreadcrumb>>.set(next.breadcrumbs)
        : const PatchValue<List<CollectionBreadcrumb>>.unchanged();
    final patch_children =
        !zorphyCollectionEquals(previous.children, next.children)
        ? PatchValue<List<Collection>?>.set(next.children)
        : const PatchValue<List<Collection>?>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_customFields = previous.customFields != next.customFields
        ? PatchValue<Object?>.set(next.customFields)
        : const PatchValue<Object?>.unchanged();
    final patch_description = previous.description != next.description
        ? PatchValue<String>.set(next.description)
        : const PatchValue<String>.unchanged();
    final patch_featuredAsset = previous.featuredAsset != next.featuredAsset
        ? PatchValue<Asset?>.set(next.featuredAsset)
        : const PatchValue<Asset?>.unchanged();
    final patch_filters =
        !zorphyCollectionEquals(previous.filters, next.filters)
        ? PatchValue<List<ConfigurableOperation>>.set(next.filters)
        : const PatchValue<List<ConfigurableOperation>>.unchanged();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_languageCode = previous.languageCode != next.languageCode
        ? PatchValue<LanguageCode?>.set(next.languageCode)
        : const PatchValue<LanguageCode?>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_parent = previous.parent != next.parent
        ? PatchValue<Collection?>.set(next.parent)
        : const PatchValue<Collection?>.unchanged();
    final patch_parentId = previous.parentId != next.parentId
        ? PatchValue<String>.set(next.parentId)
        : const PatchValue<String>.unchanged();
    final patch_position = previous.position != next.position
        ? PatchValue<int>.set(next.position)
        : const PatchValue<int>.unchanged();
    final patch_productVariants =
        previous.productVariants != next.productVariants
        ? PatchValue<ProductVariantList>.set(next.productVariants)
        : const PatchValue<ProductVariantList>.unchanged();
    final patch_slug = previous.slug != next.slug
        ? PatchValue<String>.set(next.slug)
        : const PatchValue<String>.unchanged();
    final patch_translations =
        !zorphyCollectionEquals(previous.translations, next.translations)
        ? PatchValue<List<CollectionTranslation>>.set(next.translations)
        : const PatchValue<List<CollectionTranslation>>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    return CollectionPatch(
      assets: patch_assets,
      breadcrumbs: patch_breadcrumbs,
      children: patch_children,
      createdAt: patch_createdAt,
      customFields: patch_customFields,
      description: patch_description,
      featuredAsset: patch_featuredAsset,
      filters: patch_filters,
      id: patch_id,
      languageCode: patch_languageCode,
      name: patch_name,
      parent: patch_parent,
      parentId: patch_parentId,
      position: patch_position,
      productVariants: patch_productVariants,
      slug: patch_slug,
      translations: patch_translations,
      updatedAt: patch_updatedAt,
    );
  }

  static ZorphyBoundaryResult<CollectionPatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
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
        final assetsDecoded = ZorphyPatchWire.listValue<Asset>(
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
                : Asset.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<Asset?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return assetsDecoded == null
            ? null
            : PatchValue<List<Asset>>.set(assetsDecoded);
      })();
    }
    PatchValue<List<CollectionBreadcrumb>>? breadcrumbsValue;
    if (ops != null && ops.containsKey('breadcrumbs')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['breadcrumbs'],
        '$prefix/breadcrumbs',
        violations,
      );
      breadcrumbsValue = (() {
        final breadcrumbsDecoded =
            ZorphyPatchWire.listValue<CollectionBreadcrumb>(
              rawValue,
              '$prefix/breadcrumbs',
              violations,
              (element, elementPath, violations) => (() {
                final map = ZorphyPatchWire.asObject(
                  element,
                  elementPath,
                  violations,
                );
                return map == null
                    ? null
                    : CollectionBreadcrumb.fromWire(
                        map,
                        mode: mode,
                        maxDepth: maxDepth,
                        depth: (depth) + 1,
                      ).fold<CollectionBreadcrumb?>((decoded) => decoded, (
                        error,
                      ) {
                        violations.addAll(
                          ZorphyPatchWire.prefix(error.violations, elementPath),
                        );
                        return null;
                      });
              })(),
            );
        return breadcrumbsDecoded == null
            ? null
            : PatchValue<List<CollectionBreadcrumb>>.set(breadcrumbsDecoded);
      })();
    }
    PatchValue<List<Collection>?>? childrenValue;
    if (ops != null && ops.containsKey('children')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['children'],
        '$prefix/children',
        violations,
      );
      childrenValue = (() {
        if (rawValue == null) return PatchValue<List<Collection>?>.set(null);
        final childrenDecoded = ZorphyPatchWire.listValue<Collection>(
          rawValue,
          '$prefix/children',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : Collection.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<Collection?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return childrenDecoded == null
            ? null
            : PatchValue<List<Collection>?>.set(childrenDecoded);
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
              : Asset.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<Asset?>((decoded) => decoded, (error) {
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
    PatchValue<List<ConfigurableOperation>>? filtersValue;
    if (ops != null && ops.containsKey('filters')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['filters'],
        '$prefix/filters',
        violations,
      );
      filtersValue = (() {
        final filtersDecoded = ZorphyPatchWire.listValue<ConfigurableOperation>(
          rawValue,
          '$prefix/filters',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : ConfigurableOperation.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<ConfigurableOperation?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return filtersDecoded == null
            ? null
            : PatchValue<List<ConfigurableOperation>>.set(filtersDecoded);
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
    PatchValue<LanguageCode?>? languageCodeValue;
    if (ops != null && ops.containsKey('languageCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['languageCode'],
        '$prefix/languageCode',
        violations,
      );
      languageCodeValue = (() {
        if (rawValue == null) return PatchValue<LanguageCode?>.set(null);
        final languageCodeDecoded = ZorphyPatchWire.enumByName<LanguageCode>(
          LanguageCode.values,
          rawValue,
          '$prefix/languageCode',
          violations,
          mode: mode,
        );
        return languageCodeDecoded == null
            ? null
            : PatchValue<LanguageCode?>.set(languageCodeDecoded);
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
    PatchValue<Collection?>? parentValue;
    if (ops != null && ops.containsKey('parent')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['parent'],
        '$prefix/parent',
        violations,
      );
      parentValue = (() {
        if (rawValue == null) return PatchValue<Collection?>.set(null);
        final parentDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/parent',
            violations,
          );
          return map == null
              ? null
              : Collection.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<Collection?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(error.violations, '$prefix/parent'),
                  );
                  return null;
                });
        })();
        return parentDecoded == null
            ? null
            : PatchValue<Collection?>.set(parentDecoded);
      })();
    }
    PatchValue<String>? parentIdValue;
    if (ops != null && ops.containsKey('parentId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['parentId'],
        '$prefix/parentId',
        violations,
      );
      parentIdValue = (() {
        final parentIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/parentId',
          violations,
        );
        return parentIdDecoded == null
            ? null
            : PatchValue<String>.set(parentIdDecoded);
      })();
    }
    PatchValue<int>? positionValue;
    if (ops != null && ops.containsKey('position')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['position'],
        '$prefix/position',
        violations,
      );
      positionValue = (() {
        final positionDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/position',
          violations,
        );
        return positionDecoded == null
            ? null
            : PatchValue<int>.set(positionDecoded);
      })();
    }
    PatchValue<ProductVariantList>? productVariantsValue;
    if (ops != null && ops.containsKey('productVariants')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['productVariants'],
        '$prefix/productVariants',
        violations,
      );
      productVariantsValue = (() {
        final productVariantsDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/productVariants',
            violations,
          );
          return map == null
              ? null
              : ProductVariantList.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ProductVariantList?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/productVariants',
                    ),
                  );
                  return null;
                });
        })();
        return productVariantsDecoded == null
            ? null
            : PatchValue<ProductVariantList>.set(productVariantsDecoded);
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
    PatchValue<List<CollectionTranslation>>? translationsValue;
    if (ops != null && ops.containsKey('translations')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['translations'],
        '$prefix/translations',
        violations,
      );
      translationsValue = (() {
        final translationsDecoded =
            ZorphyPatchWire.listValue<CollectionTranslation>(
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
                    : CollectionTranslation.fromWire(
                        map,
                        mode: mode,
                        maxDepth: maxDepth,
                        depth: (depth) + 1,
                      ).fold<CollectionTranslation?>((decoded) => decoded, (
                        error,
                      ) {
                        violations.addAll(
                          ZorphyPatchWire.prefix(error.violations, elementPath),
                        );
                        return null;
                      });
              })(),
            );
        return translationsDecoded == null
            ? null
            : PatchValue<List<CollectionTranslation>>.set(translationsDecoded);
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
      return BoundaryErr<CollectionPatch>(
        targetType: 'CollectionPatch',
        violations: violations,
      );
    }
    return BoundaryOk<CollectionPatch>(
      CollectionPatch(
        assets: assetsValue ?? const PatchValue<List<Asset>>.unchanged(),
        breadcrumbs:
            breadcrumbsValue ??
            const PatchValue<List<CollectionBreadcrumb>>.unchanged(),
        children:
            childrenValue ?? const PatchValue<List<Collection>?>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        customFields:
            customFieldsValue ?? const PatchValue<Object?>.unchanged(),
        description: descriptionValue ?? const PatchValue<String>.unchanged(),
        featuredAsset:
            featuredAssetValue ?? const PatchValue<Asset?>.unchanged(),
        filters:
            filtersValue ??
            const PatchValue<List<ConfigurableOperation>>.unchanged(),
        id: idValue ?? const PatchValue<String>.unchanged(),
        languageCode:
            languageCodeValue ?? const PatchValue<LanguageCode?>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        parent: parentValue ?? const PatchValue<Collection?>.unchanged(),
        parentId: parentIdValue ?? const PatchValue<String>.unchanged(),
        position: positionValue ?? const PatchValue<int>.unchanged(),
        productVariants:
            productVariantsValue ??
            const PatchValue<ProductVariantList>.unchanged(),
        slug: slugValue ?? const PatchValue<String>.unchanged(),
        translations:
            translationsValue ??
            const PatchValue<List<CollectionTranslation>>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
      ),
    );
  }
}

class CollectionMockData {
  CollectionMockData._();

  static Collection single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'CollectionMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Collection.fromTrusted(
      assets: [?AssetMockData.maybeSingle(seed: seed, depth: depth + 1)],
      breadcrumbs: [
        ?CollectionBreadcrumbMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      children: [?CollectionMockData.maybeSingle(seed: seed, depth: depth + 1)],
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      description: 'description-${seed}',
      featuredAsset: AssetMockData.maybeSingle(seed: seed, depth: depth + 1),
      filters: [
        ?ConfigurableOperationMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      id: 'id-${seed}',
      languageCode: LanguageCode.values[seed % LanguageCode.values.length],
      name: 'name-${seed}',
      parent: CollectionMockData.maybeSingle(seed: seed, depth: depth + 1),
      parentId: 'parentid-${seed}',
      position: seed % 97 + 305,
      productVariants: ProductVariantListMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
      slug: 'slug-${seed}',
      translations: [
        ?CollectionTranslationMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static Collection? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Collection> list({int count = 10}) {
    return List<Collection>.generate(count, (index) => single(seed: index));
  }

  static CollectionPatch samplePatch() {
    var patch = CollectionPatch();
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withDescription('description-${0}');
    patch = patch.withId('id-${0}');
    patch = patch.withLanguageCode(
      LanguageCode.values[0 % LanguageCode.values.length],
    );
    patch = patch.withName('name-${0}');
    patch = patch.withParentId('parentid-${0}');
    patch = patch.withPosition(0 % 97 + 305);
    patch = patch.withSlug('slug-${0}');
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class CollectionWireFixtures {
  CollectionWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CollectionMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('assets'));
    maps.add(Map<String, Object?>.of(base)..['assets'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('breadcrumbs'));
    maps.add(Map<String, Object?>.of(base)..['breadcrumbs'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['children'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('description'));
    maps.add(Map<String, Object?>.of(base)..['description'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('filters'));
    maps.add(Map<String, Object?>.of(base)..['filters'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('parentId'));
    maps.add(Map<String, Object?>.of(base)..['parentId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('position'));
    maps.add(Map<String, Object?>.of(base)..['position'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('productVariants'));
    maps.add(Map<String, Object?>.of(base)..remove('slug'));
    maps.add(Map<String, Object?>.of(base)..['slug'] = 12345);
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

/// Typed lenses over [Collection] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Collection.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CollectionLenses {
  const CollectionLenses();

  ZorphyLens<Collection, List<Asset>> get assets =>
      const ZorphyLens<Collection, List<Asset>>(
        path: Collection.assetsPointer,
        get: _getAssets,
        set: _setAssets,
      );

  static List<Asset> _getAssets(Collection root) => root.assets;

  static Collection _setAssets(Collection root, List<Asset> value) =>
      root.copyWith(assets: value);

  ZorphyLens<Collection, List<CollectionBreadcrumb>> get breadcrumbs =>
      const ZorphyLens<Collection, List<CollectionBreadcrumb>>(
        path: Collection.breadcrumbsPointer,
        get: _getBreadcrumbs,
        set: _setBreadcrumbs,
      );

  static List<CollectionBreadcrumb> _getBreadcrumbs(Collection root) =>
      root.breadcrumbs;

  static Collection _setBreadcrumbs(
    Collection root,
    List<CollectionBreadcrumb> value,
  ) => root.copyWith(breadcrumbs: value);

  ZorphyLens<Collection, List<Collection>?> get children =>
      const ZorphyLens<Collection, List<Collection>?>(
        path: Collection.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static List<Collection>? _getChildren(Collection root) => root.children;

  static Collection _setChildren(Collection root, List<Collection>? value) =>
      root.copyWith(children: value);

  ZorphyLens<Collection, DateTime> get createdAt =>
      const ZorphyLens<Collection, DateTime>(
        path: Collection.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(Collection root) => root.createdAt;

  static Collection _setCreatedAt(Collection root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<Collection, Object?> get customFields =>
      const ZorphyLens<Collection, Object?>(
        path: Collection.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static Object? _getCustomFields(Collection root) => root.customFields;

  static Collection _setCustomFields(Collection root, Object? value) =>
      root.copyWith(customFields: value);

  ZorphyLens<Collection, String> get description =>
      const ZorphyLens<Collection, String>(
        path: Collection.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String _getDescription(Collection root) => root.description;

  static Collection _setDescription(Collection root, String value) =>
      root.copyWith(description: value);

  ZorphyLens<Collection, Asset?> get featuredAsset =>
      const ZorphyLens<Collection, Asset?>(
        path: Collection.featuredAssetPointer,
        get: _getFeaturedAsset,
        set: _setFeaturedAsset,
      );

  static Asset? _getFeaturedAsset(Collection root) => root.featuredAsset;

  static Collection _setFeaturedAsset(Collection root, Asset? value) =>
      root.copyWith(featuredAsset: value);

  ZorphyLens<Collection, List<ConfigurableOperation>> get filters =>
      const ZorphyLens<Collection, List<ConfigurableOperation>>(
        path: Collection.filtersPointer,
        get: _getFilters,
        set: _setFilters,
      );

  static List<ConfigurableOperation> _getFilters(Collection root) =>
      root.filters;

  static Collection _setFilters(
    Collection root,
    List<ConfigurableOperation> value,
  ) => root.copyWith(filters: value);

  ZorphyLens<Collection, String> get id => const ZorphyLens<Collection, String>(
    path: Collection.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Collection root) => root.id;

  static Collection _setId(Collection root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<Collection, LanguageCode?> get languageCode =>
      const ZorphyLens<Collection, LanguageCode?>(
        path: Collection.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static LanguageCode? _getLanguageCode(Collection root) => root.languageCode;

  static Collection _setLanguageCode(Collection root, LanguageCode? value) =>
      root.copyWith(languageCode: value);

  ZorphyLens<Collection, String> get name =>
      const ZorphyLens<Collection, String>(
        path: Collection.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(Collection root) => root.name;

  static Collection _setName(Collection root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<Collection, Collection?> get parent =>
      const ZorphyLens<Collection, Collection?>(
        path: Collection.parentPointer,
        get: _getParent,
        set: _setParent,
      );

  static Collection? _getParent(Collection root) => root.parent;

  static Collection _setParent(Collection root, Collection? value) =>
      root.copyWith(parent: value);

  ZorphyLens<Collection, String> get parentId =>
      const ZorphyLens<Collection, String>(
        path: Collection.parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static String _getParentId(Collection root) => root.parentId;

  static Collection _setParentId(Collection root, String value) =>
      root.copyWith(parentId: value);

  ZorphyLens<Collection, int> get position => const ZorphyLens<Collection, int>(
    path: Collection.positionPointer,
    get: _getPosition,
    set: _setPosition,
  );

  static int _getPosition(Collection root) => root.position;

  static Collection _setPosition(Collection root, int value) =>
      root.copyWith(position: value);

  ZorphyLens<Collection, ProductVariantList> get productVariants =>
      const ZorphyLens<Collection, ProductVariantList>(
        path: Collection.productVariantsPointer,
        get: _getProductVariants,
        set: _setProductVariants,
      );

  static ProductVariantList _getProductVariants(Collection root) =>
      root.productVariants;

  static Collection _setProductVariants(
    Collection root,
    ProductVariantList value,
  ) => root.copyWith(productVariants: value);

  ZorphyLens<Collection, String> get slug =>
      const ZorphyLens<Collection, String>(
        path: Collection.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static String _getSlug(Collection root) => root.slug;

  static Collection _setSlug(Collection root, String value) =>
      root.copyWith(slug: value);

  ZorphyLens<Collection, List<CollectionTranslation>> get translations =>
      const ZorphyLens<Collection, List<CollectionTranslation>>(
        path: Collection.translationsPointer,
        get: _getTranslations,
        set: _setTranslations,
      );

  static List<CollectionTranslation> _getTranslations(Collection root) =>
      root.translations;

  static Collection _setTranslations(
    Collection root,
    List<CollectionTranslation> value,
  ) => root.copyWith(translations: value);

  ZorphyLens<Collection, DateTime> get updatedAt =>
      const ZorphyLens<Collection, DateTime>(
        path: Collection.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(Collection root) => root.updatedAt;

  static Collection _setUpdatedAt(Collection root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [Collection] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CollectionFields.all`.
abstract final class CollectionFields {
  static const ZorphyField<Collection, List<Asset>> assets =
      ZorphyField<Collection, List<Asset>>(
        name: 'assets',
        jsonKey: 'assets',
        pointer: Collection.assetsPointer,
        get: _getAssets,
        set: _setAssets,
      );

  static const ZorphyField<Collection, List<CollectionBreadcrumb>> breadcrumbs =
      ZorphyField<Collection, List<CollectionBreadcrumb>>(
        name: 'breadcrumbs',
        jsonKey: 'breadcrumbs',
        pointer: Collection.breadcrumbsPointer,
        get: _getBreadcrumbs,
        set: _setBreadcrumbs,
      );

  static const ZorphyField<Collection, List<Collection>?> children =
      ZorphyField<Collection, List<Collection>?>(
        name: 'children',
        jsonKey: 'children',
        pointer: Collection.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static const ZorphyField<Collection, DateTime> createdAt =
      ZorphyField<Collection, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: Collection.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<Collection, Object?> customFields =
      ZorphyField<Collection, Object?>(
        name: 'customFields',
        jsonKey: 'customFields',
        pointer: Collection.customFieldsPointer,
        get: _getCustomFields,
        set: _setCustomFields,
      );

  static const ZorphyField<Collection, String> description =
      ZorphyField<Collection, String>(
        name: 'description',
        jsonKey: 'description',
        pointer: Collection.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<Collection, Asset?> featuredAsset =
      ZorphyField<Collection, Asset?>(
        name: 'featuredAsset',
        jsonKey: 'featuredAsset',
        pointer: Collection.featuredAssetPointer,
        get: _getFeaturedAsset,
        set: _setFeaturedAsset,
      );

  static const ZorphyField<Collection, List<ConfigurableOperation>> filters =
      ZorphyField<Collection, List<ConfigurableOperation>>(
        name: 'filters',
        jsonKey: 'filters',
        pointer: Collection.filtersPointer,
        get: _getFilters,
        set: _setFilters,
      );

  static const ZorphyField<Collection, String> id =
      ZorphyField<Collection, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: Collection.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<Collection, LanguageCode?> languageCode =
      ZorphyField<Collection, LanguageCode?>(
        name: 'languageCode',
        jsonKey: 'languageCode',
        pointer: Collection.languageCodePointer,
        get: _getLanguageCode,
        set: _setLanguageCode,
      );

  static const ZorphyField<Collection, String> name =
      ZorphyField<Collection, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: Collection.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<Collection, Collection?> parent =
      ZorphyField<Collection, Collection?>(
        name: 'parent',
        jsonKey: 'parent',
        pointer: Collection.parentPointer,
        get: _getParent,
        set: _setParent,
      );

  static const ZorphyField<Collection, String> parentId =
      ZorphyField<Collection, String>(
        name: 'parentId',
        jsonKey: 'parentId',
        pointer: Collection.parentIdPointer,
        get: _getParentId,
        set: _setParentId,
      );

  static const ZorphyField<Collection, int> position =
      ZorphyField<Collection, int>(
        name: 'position',
        jsonKey: 'position',
        pointer: Collection.positionPointer,
        get: _getPosition,
        set: _setPosition,
      );

  static const ZorphyField<Collection, ProductVariantList> productVariants =
      ZorphyField<Collection, ProductVariantList>(
        name: 'productVariants',
        jsonKey: 'productVariants',
        pointer: Collection.productVariantsPointer,
        get: _getProductVariants,
        set: _setProductVariants,
      );

  static const ZorphyField<Collection, String> slug =
      ZorphyField<Collection, String>(
        name: 'slug',
        jsonKey: 'slug',
        pointer: Collection.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static const ZorphyField<Collection, List<CollectionTranslation>>
  translations = ZorphyField<Collection, List<CollectionTranslation>>(
    name: 'translations',
    jsonKey: 'translations',
    pointer: Collection.translationsPointer,
    get: _getTranslations,
    set: _setTranslations,
  );

  static const ZorphyField<Collection, DateTime> updatedAt =
      ZorphyField<Collection, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: Collection.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static final List<ZorphyField<Collection, Object?>> all = List.unmodifiable([
    assets.asObject,
    breadcrumbs.asObject,
    children.asObject,
    createdAt.asObject,
    customFields.asObject,
    description.asObject,
    featuredAsset.asObject,
    filters.asObject,
    id.asObject,
    languageCode.asObject,
    name.asObject,
    parent.asObject,
    parentId.asObject,
    position.asObject,
    productVariants.asObject,
    slug.asObject,
    translations.asObject,
    updatedAt.asObject,
  ]);

  static List<Asset> _getAssets(Collection root) => root.assets;

  static Collection _setAssets(Collection root, List<Asset> value) =>
      root.copyWith(assets: value);

  static List<CollectionBreadcrumb> _getBreadcrumbs(Collection root) =>
      root.breadcrumbs;

  static Collection _setBreadcrumbs(
    Collection root,
    List<CollectionBreadcrumb> value,
  ) => root.copyWith(breadcrumbs: value);

  static List<Collection>? _getChildren(Collection root) => root.children;

  static Collection _setChildren(Collection root, List<Collection>? value) =>
      root.copyWith(children: value);

  static DateTime _getCreatedAt(Collection root) => root.createdAt;

  static Collection _setCreatedAt(Collection root, DateTime value) =>
      root.copyWith(createdAt: value);

  static Object? _getCustomFields(Collection root) => root.customFields;

  static Collection _setCustomFields(Collection root, Object? value) =>
      root.copyWith(customFields: value);

  static String _getDescription(Collection root) => root.description;

  static Collection _setDescription(Collection root, String value) =>
      root.copyWith(description: value);

  static Asset? _getFeaturedAsset(Collection root) => root.featuredAsset;

  static Collection _setFeaturedAsset(Collection root, Asset? value) =>
      root.copyWith(featuredAsset: value);

  static List<ConfigurableOperation> _getFilters(Collection root) =>
      root.filters;

  static Collection _setFilters(
    Collection root,
    List<ConfigurableOperation> value,
  ) => root.copyWith(filters: value);

  static String _getId(Collection root) => root.id;

  static Collection _setId(Collection root, String value) =>
      root.copyWith(id: value);

  static LanguageCode? _getLanguageCode(Collection root) => root.languageCode;

  static Collection _setLanguageCode(Collection root, LanguageCode? value) =>
      root.copyWith(languageCode: value);

  static String _getName(Collection root) => root.name;

  static Collection _setName(Collection root, String value) =>
      root.copyWith(name: value);

  static Collection? _getParent(Collection root) => root.parent;

  static Collection _setParent(Collection root, Collection? value) =>
      root.copyWith(parent: value);

  static String _getParentId(Collection root) => root.parentId;

  static Collection _setParentId(Collection root, String value) =>
      root.copyWith(parentId: value);

  static int _getPosition(Collection root) => root.position;

  static Collection _setPosition(Collection root, int value) =>
      root.copyWith(position: value);

  static ProductVariantList _getProductVariants(Collection root) =>
      root.productVariants;

  static Collection _setProductVariants(
    Collection root,
    ProductVariantList value,
  ) => root.copyWith(productVariants: value);

  static String _getSlug(Collection root) => root.slug;

  static Collection _setSlug(Collection root, String value) =>
      root.copyWith(slug: value);

  static List<CollectionTranslation> _getTranslations(Collection root) =>
      root.translations;

  static Collection _setTranslations(
    Collection root,
    List<CollectionTranslation> value,
  ) => root.copyWith(translations: value);

  static DateTime _getUpdatedAt(Collection root) => root.updatedAt;

  static Collection _setUpdatedAt(Collection root, DateTime value) =>
      root.copyWith(updatedAt: value);
}

/// The reflection-free descriptor for [Collection] (issue #251).
final class _CollectionDescriptor
    implements
        ZorphySingleKeyDescriptor<Collection>,
        ZorphyPatchWireDecodable<Collection>,
        ZorphyKeyMapDigestible<Collection>,
        ZorphySingleKeyDigestible<Collection> {
  const _CollectionDescriptor._();

  static final List<ZorphyDescriptorField<Collection, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<Collection, Object?>(
      'assets',
      (entity) => entity.assets,
      (entity, value) => entity.copyWith(assets: value as List<Asset>),
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'breadcrumbs',
      (entity) => entity.breadcrumbs,
      (entity, value) =>
          entity.copyWith(breadcrumbs: value as List<CollectionBreadcrumb>),
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'children',
      (entity) => entity.children,
      (entity, value) => entity.copyWith(children: value as List<Collection>?),
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'customFields',
      (entity) => entity.customFields,
      (entity, value) => entity.copyWith(customFields: value),
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'description',
      (entity) => entity.description,
      (entity, value) => entity.copyWith(description: value as String),
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'featuredAsset',
      (entity) => entity.featuredAsset,
      (entity, value) => entity.copyWith(featuredAsset: value as Asset?),
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'filters',
      (entity) => entity.filters,
      (entity, value) =>
          entity.copyWith(filters: value as List<ConfigurableOperation>),
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'languageCode',
      (entity) => entity.languageCode,
      (entity, value) => entity.copyWith(languageCode: value as LanguageCode?),
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'assets',
      (entity) => entity.parent != null ? entity.parent!.assets : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(assets: value as List<Asset>),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'breadcrumbs',
      (entity) => entity.parent != null ? entity.parent!.breadcrumbs : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(
                breadcrumbs: value as List<CollectionBreadcrumb>,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'children',
      (entity) => entity.parent != null ? entity.parent!.children : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(
                children: value as List<Collection>?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'createdAt',
      (entity) => entity.parent != null ? entity.parent!.createdAt : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(createdAt: value as DateTime),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'customFields',
      (entity) => entity.parent != null ? entity.parent!.customFields : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(customFields: value),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'description',
      (entity) => entity.parent != null ? entity.parent!.description : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(description: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'featuredAsset',
      (entity) => entity.parent != null ? entity.parent!.featuredAsset : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(featuredAsset: value as Asset?),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'filters',
      (entity) => entity.parent != null ? entity.parent!.filters : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(
                filters: value as List<ConfigurableOperation>,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'id',
      (entity) => entity.parent != null ? entity.parent!.id : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(id: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'languageCode',
      (entity) => entity.parent != null ? entity.parent!.languageCode : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(
                languageCode: value as LanguageCode?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'name',
      (entity) => entity.parent != null ? entity.parent!.name : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(name: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'parent',
      (entity) => entity.parent != null ? entity.parent!.parent : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(parent: value as Collection?),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'parentId',
      (entity) => entity.parent != null ? entity.parent!.parentId : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(parentId: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'position',
      (entity) => entity.parent != null ? entity.parent!.position : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(position: value as int),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'productVariants',
      (entity) => entity.parent != null ? entity.parent!.productVariants : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(
                productVariants: value as ProductVariantList,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'slug',
      (entity) => entity.parent != null ? entity.parent!.slug : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(slug: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'translations',
      (entity) => entity.parent != null ? entity.parent!.translations : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(
                translations: value as List<CollectionTranslation>,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'updatedAt',
      (entity) => entity.parent != null ? entity.parent!.updatedAt : null,
      (entity, value) => entity.parent != null
          ? entity.copyWith(
              parent: entity.parent!.copyWith(updatedAt: value as DateTime),
            )
          : entity,
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'parentId',
      (entity) => entity.parentId,
      (entity, value) => entity.copyWith(parentId: value as String),
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'position',
      (entity) => entity.position,
      (entity, value) => entity.copyWith(position: value as int),
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'productVariants',
      (entity) => entity.productVariants,
      (entity, value) =>
          entity.copyWith(productVariants: value as ProductVariantList),
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'slug',
      (entity) => entity.slug,
      (entity, value) => entity.copyWith(slug: value as String),
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'translations',
      (entity) => entity.translations,
      (entity, value) =>
          entity.copyWith(translations: value as List<CollectionTranslation>),
    )),
    (ZorphyDescriptorField<Collection, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    Collection.assetsPointer,
    Collection.breadcrumbsPointer,
    Collection.childrenPointer,
    Collection.createdAtPointer,
    Collection.customFieldsPointer,
    Collection.descriptionPointer,
    Collection.featuredAssetPointer,
    Collection.filtersPointer,
    Collection.idPointer,
    Collection.languageCodePointer,
    Collection.namePointer,
    '/parent/assets',
    '/parent/breadcrumbs',
    '/parent/children',
    '/parent/createdAt',
    '/parent/customFields',
    '/parent/description',
    '/parent/featuredAsset',
    '/parent/filters',
    '/parent/id',
    '/parent/languageCode',
    '/parent/name',
    '/parent/parent',
    '/parent/parentId',
    '/parent/position',
    '/parent/productVariants',
    '/parent/slug',
    '/parent/translations',
    '/parent/updatedAt',
    Collection.parentIdPointer,
    Collection.positionPointer,
    Collection.productVariantsPointer,
    Collection.slugPointer,
    Collection.translationsPointer,
    Collection.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    Collection.assetsPointer,
    Collection.breadcrumbsPointer,
    Collection.childrenPointer,
    Collection.createdAtPointer,
    Collection.customFieldsPointer,
    Collection.descriptionPointer,
    Collection.featuredAssetPointer,
    Collection.filtersPointer,
    Collection.idPointer,
    Collection.languageCodePointer,
    Collection.namePointer,
    '/parent/assets',
    '/parent/breadcrumbs',
    '/parent/children',
    '/parent/createdAt',
    '/parent/customFields',
    '/parent/description',
    '/parent/featuredAsset',
    '/parent/filters',
    '/parent/id',
    '/parent/languageCode',
    '/parent/name',
    '/parent/parent',
    '/parent/parentId',
    '/parent/position',
    '/parent/productVariants',
    '/parent/slug',
    '/parent/translations',
    '/parent/updatedAt',
    Collection.parentIdPointer,
    Collection.positionPointer,
    Collection.productVariantsPointer,
    Collection.slugPointer,
    Collection.translationsPointer,
    Collection.updatedAtPointer,
  ];

  String get typeName {
    return 'Collection';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<Collection, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<Collection, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<Collection, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Collection entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Collection entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Collection',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Collection entity) {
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

  Object? keyComponent(Collection entity, String field) {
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
          path: Collection.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Collection',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<Collection, Object?>> get fields {
    return [
      ZorphyDescriptorField<Collection, Object?>(
        'assets',
        (entity) => entity.assets,
        (entity, value) => entity.copyWith(assets: value as List<Asset>),
      ),
      ZorphyDescriptorField<Collection, Object?>(
        'breadcrumbs',
        (entity) => entity.breadcrumbs,
        (entity, value) =>
            entity.copyWith(breadcrumbs: value as List<CollectionBreadcrumb>),
      ),
      ZorphyDescriptorField<Collection, Object?>(
        'children',
        (entity) => entity.children,
        (entity, value) =>
            entity.copyWith(children: value as List<Collection>?),
      ),
      ZorphyDescriptorField<Collection, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<Collection, Object?>(
        'customFields',
        (entity) => entity.customFields,
        (entity, value) => entity.copyWith(customFields: value),
      ),
      ZorphyDescriptorField<Collection, Object?>(
        'description',
        (entity) => entity.description,
        (entity, value) => entity.copyWith(description: value as String),
      ),
      ZorphyDescriptorField<Collection, Object?>(
        'featuredAsset',
        (entity) => entity.featuredAsset,
        (entity, value) => entity.copyWith(featuredAsset: value as Asset?),
      ),
      ZorphyDescriptorField<Collection, Object?>(
        'filters',
        (entity) => entity.filters,
        (entity, value) =>
            entity.copyWith(filters: value as List<ConfigurableOperation>),
      ),
      ZorphyDescriptorField<Collection, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<Collection, Object?>(
        'languageCode',
        (entity) => entity.languageCode,
        (entity, value) =>
            entity.copyWith(languageCode: value as LanguageCode?),
      ),
      ZorphyDescriptorField<Collection, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<Collection, Object?>(
        'parent',
        (entity) => entity.parent,
        (entity, value) => entity.copyWith(parent: value as Collection?),
      ),
      ZorphyDescriptorField<Collection, Object?>(
        'parentId',
        (entity) => entity.parentId,
        (entity, value) => entity.copyWith(parentId: value as String),
      ),
      ZorphyDescriptorField<Collection, Object?>(
        'position',
        (entity) => entity.position,
        (entity, value) => entity.copyWith(position: value as int),
      ),
      ZorphyDescriptorField<Collection, Object?>(
        'productVariants',
        (entity) => entity.productVariants,
        (entity, value) =>
            entity.copyWith(productVariants: value as ProductVariantList),
      ),
      ZorphyDescriptorField<Collection, Object?>(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as String),
      ),
      ZorphyDescriptorField<Collection, Object?>(
        'translations',
        (entity) => entity.translations,
        (entity, value) =>
            entity.copyWith(translations: value as List<CollectionTranslation>),
      ),
      ZorphyDescriptorField<Collection, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  List<ZorphyIndex<Collection>> get indexes {
    return const <ZorphyIndex<Collection>>[];
  }

  ZorphyPatch<Collection> diff(Collection previous, Collection next) {
    return CollectionPatch.diff(previous, next);
  }

  Collection applyPatch(Collection entity, ZorphyPatch<Collection> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Collection entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Collection> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Collection.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Collection>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return CollectionPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Collection>>>(
          (value) => BoundaryOk<ZorphyPatch<Collection>>(value),
          (error) => BoundaryErr<ZorphyPatch<Collection>>(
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

  Object principalKeyOf(Collection entity) {
    return entity.id;
  }

  ZorphyDescriptorField<Collection, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<Collection> a,
    ZorphyPatch<Collection> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<Collection> composePatches(
    ZorphyPatch<Collection> base,
    ZorphyPatch<Collection> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<Collection, Object?>? _descriptorByPointer(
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
