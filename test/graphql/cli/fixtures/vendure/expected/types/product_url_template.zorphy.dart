// dart format width=80
part of 'product_url_template.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ProductUrlTemplate
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  ProductUrlTemplate.fromTrusted({
    required this.id,
    required this.type,
    required this.className,
    required List<UrlEndpoint> endpoints,
    this.metadata,
    required List<Channel> channels,
    required this.createdAt,
    required this.updatedAt,
    this.channelConfig,
    this.skuRegex,
    this.slugRegex,
    this.productIdRegex,
    this.identifierRegex,
    this.categorySlugRegex,
  }) : endpoints = List<UrlEndpoint>.unmodifiable(endpoints),
       channels = List<Channel>.unmodifiable(channels);

  final String id;

  final String type;

  final String className;

  final List<UrlEndpoint> endpoints;

  final Object? metadata;

  final List<Channel> channels;

  final DateTime createdAt;

  final DateTime updatedAt;

  final ChannelConfig? channelConfig;

  final String? skuRegex;

  final String? slugRegex;

  final String? productIdRegex;

  final String? identifierRegex;

  final String? categorySlugRegex;

  static const ProductUrlTemplateLenses lenses = ProductUrlTemplateLenses();

  static const ZorphySingleKeyDescriptor<ProductUrlTemplate> descriptor =
      _ProductUrlTemplateDescriptor._();

  static const String idPointer = '/id';

  static const String typePointer = '/type';

  static const String classNamePointer = '/_className_';

  static const String endpointsPointer = '/endpoints';

  static const String metadataPointer = '/metadata';

  static const String channelsPointer = '/channels';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String channelConfigPointer = '/channelConfig';

  static const String skuRegexPointer = '/skuRegex';

  static const String slugRegexPointer = '/slugRegex';

  static const String productIdRegexPointer = '/productIdRegex';

  static const String identifierRegexPointer = '/identifierRegex';

  static const String categorySlugRegexPointer = '/categorySlugRegex';

  ProductUrlTemplateCopyWith get copyWith => _ProductUrlTemplateCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductUrlTemplate &&
        this.id == other.id &&
        this.type == other.type &&
        this.className == other.className &&
        ZorphyCollections.equals(this.endpoints, other.endpoints) &&
        this.metadata == other.metadata &&
        ZorphyCollections.equals(this.channels, other.channels) &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.channelConfig == other.channelConfig &&
        this.skuRegex == other.skuRegex &&
        this.slugRegex == other.slugRegex &&
        this.productIdRegex == other.productIdRegex &&
        this.identifierRegex == other.identifierRegex &&
        this.categorySlugRegex == other.categorySlugRegex;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    type,
    className,
    ZorphyCollections.hash(endpoints),
    metadata,
    ZorphyCollections.hash(channels),
    createdAt,
    updatedAt,
    channelConfig,
    skuRegex,
    slugRegex,
    productIdRegex,
    identifierRegex,
    categorySlugRegex,
  ]);

  @override
  String toString() =>
      'ProductUrlTemplate(id: ${id}, type: ${type}, className: ${className}, endpoints: ${endpoints}, metadata: ${metadata}, channels: ${channels}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, channelConfig: ${channelConfig}, skuRegex: ${skuRegex}, slugRegex: ${slugRegex}, productIdRegex: ${productIdRegex}, identifierRegex: ${identifierRegex}, categorySlugRegex: ${categorySlugRegex})';

  String get principalKey => id;

  static ZorphyBoundaryResult<ProductUrlTemplate> fromWire(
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
      return BoundaryErr<ProductUrlTemplate>(
        targetType: 'ProductUrlTemplate',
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
          'type',
          '_className_',
          'endpoints',
          'metadata',
          'channels',
          'createdAt',
          'updatedAt',
          'channelConfig',
          'skuRegex',
          'slugRegex',
          'productIdRegex',
          'identifierRegex',
          'categorySlugRegex',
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
    final Object? raw_type = rawMap['type'];
    final String? _type = _boundaryAs<String>(
      raw_type,
      typePointer,
      violations,
    );
    final Object? raw_className = rawMap['_className_'];
    final String? _className = _boundaryAs<String>(
      raw_className,
      classNamePointer,
      violations,
    );
    final Object? raw_endpoints = rawMap['endpoints'];
    List<UrlEndpoint>? _endpoints;
    final list_endpoints = _boundaryList(
      raw_endpoints,
      endpointsPointer,
      violations,
    );
    if (list_endpoints != null) {
      final decoded_endpoints = <UrlEndpoint>[];
      for (var i = 0; i < list_endpoints.length; i++) {
        final path_endpoints = endpointsPointer + '[$i]';
        final element_endpoints = _boundaryObject(
          list_endpoints[i],
          path_endpoints,
          violations,
        );
        if (element_endpoints != null) {
          UrlEndpoint.fromWire(
            element_endpoints,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_endpoints.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_endpoints),
            ),
          );
        }
      }
      _endpoints = decoded_endpoints;
    }
    final Object? raw_metadata = rawMap['metadata'];
    Object? _metadata;
    if (raw_metadata != null) {
      _metadata = _boundaryAs<Object>(
        raw_metadata,
        metadataPointer,
        violations,
      );
    }
    final Object? raw_channels = rawMap['channels'];
    List<Channel>? _channels;
    final list_channels = _boundaryList(
      raw_channels,
      channelsPointer,
      violations,
    );
    if (list_channels != null) {
      final decoded_channels = <Channel>[];
      for (var i = 0; i < list_channels.length; i++) {
        final path_channels = channelsPointer + '[$i]';
        final element_channels = _boundaryObject(
          list_channels[i],
          path_channels,
          violations,
        );
        if (element_channels != null) {
          Channel.fromWire(
            element_channels,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_channels.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_channels),
            ),
          );
        }
      }
      _channels = decoded_channels;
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
    final Object? raw_channelConfig = rawMap['channelConfig'];
    ChannelConfig? _channelConfig;
    if (raw_channelConfig != null) {
      final map_channelConfig = _boundaryObject(
        raw_channelConfig,
        channelConfigPointer,
        violations,
      );
      if (map_channelConfig != null) {
        ChannelConfig.fromWire(
          map_channelConfig,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _channelConfig = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, channelConfigPointer),
          ),
        );
      }
    }
    final Object? raw_skuRegex = rawMap['skuRegex'];
    String? _skuRegex;
    if (raw_skuRegex != null) {
      _skuRegex = _boundaryAs<String>(
        raw_skuRegex,
        skuRegexPointer,
        violations,
      );
    }
    final Object? raw_slugRegex = rawMap['slugRegex'];
    String? _slugRegex;
    if (raw_slugRegex != null) {
      _slugRegex = _boundaryAs<String>(
        raw_slugRegex,
        slugRegexPointer,
        violations,
      );
    }
    final Object? raw_productIdRegex = rawMap['productIdRegex'];
    String? _productIdRegex;
    if (raw_productIdRegex != null) {
      _productIdRegex = _boundaryAs<String>(
        raw_productIdRegex,
        productIdRegexPointer,
        violations,
      );
    }
    final Object? raw_identifierRegex = rawMap['identifierRegex'];
    String? _identifierRegex;
    if (raw_identifierRegex != null) {
      _identifierRegex = _boundaryAs<String>(
        raw_identifierRegex,
        identifierRegexPointer,
        violations,
      );
    }
    final Object? raw_categorySlugRegex = rawMap['categorySlugRegex'];
    String? _categorySlugRegex;
    if (raw_categorySlugRegex != null) {
      _categorySlugRegex = _boundaryAs<String>(
        raw_categorySlugRegex,
        categorySlugRegexPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ProductUrlTemplate>(
        targetType: 'ProductUrlTemplate',
        violations: violations,
      );
    }
    return BoundaryOk<ProductUrlTemplate>(
      ProductUrlTemplate.fromTrusted(
        id: _id!,
        type: _type!,
        className: _className!,
        endpoints: _endpoints!,
        metadata: _metadata,
        channels: _channels!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        channelConfig: _channelConfig,
        skuRegex: _skuRegex,
        slugRegex: _slugRegex,
        productIdRegex: _productIdRegex,
        identifierRegex: _identifierRegex,
        categorySlugRegex: _categorySlugRegex,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ProductUrlTemplate',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['type'] = this.type;
    map['_className_'] = this.className;
    map['endpoints'] = this.endpoints
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _metadata = this.metadata;
    if (_metadata != null) {
      map['metadata'] = _metadata;
    }
    map['channels'] = this.channels
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    final _channelConfig = this.channelConfig;
    if (_channelConfig != null) {
      map['channelConfig'] = _channelConfig.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _skuRegex = this.skuRegex;
    if (_skuRegex != null) {
      map['skuRegex'] = _skuRegex;
    }
    final _slugRegex = this.slugRegex;
    if (_slugRegex != null) {
      map['slugRegex'] = _slugRegex;
    }
    final _productIdRegex = this.productIdRegex;
    if (_productIdRegex != null) {
      map['productIdRegex'] = _productIdRegex;
    }
    final _identifierRegex = this.identifierRegex;
    if (_identifierRegex != null) {
      map['identifierRegex'] = _identifierRegex;
    }
    final _categorySlugRegex = this.categorySlugRegex;
    if (_categorySlugRegex != null) {
      map['categorySlugRegex'] = _categorySlugRegex;
    }
    return map;
  }

  static ZorphyBoundaryResult<ProductUrlTemplate> fromJson(
    Map<String, dynamic> json,
  ) {
    return ProductUrlTemplate.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProductUrlTemplate].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProductUrlTemplate, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<ProductUrlTemplate, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      typePointer => ZorphyLens<ProductUrlTemplate, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      classNamePointer => ZorphyLens<ProductUrlTemplate, Object?>(
        path: classNamePointer,
        get: (root) => root.className,
        set: (root, value) => root.copyWith(className: value as String),
      ),
      endpointsPointer => ZorphyLens<ProductUrlTemplate, Object?>(
        path: endpointsPointer,
        get: (root) => root.endpoints,
        set: (root, value) =>
            root.copyWith(endpoints: value as List<UrlEndpoint>),
      ),
      metadataPointer => ZorphyLens<ProductUrlTemplate, Object?>(
        path: metadataPointer,
        get: (root) => root.metadata,
        set: (root, value) => root.copyWith(metadata: value),
      ),
      channelsPointer => ZorphyLens<ProductUrlTemplate, Object?>(
        path: channelsPointer,
        get: (root) => root.channels,
        set: (root, value) => root.copyWith(channels: value as List<Channel>),
      ),
      createdAtPointer => ZorphyLens<ProductUrlTemplate, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      updatedAtPointer => ZorphyLens<ProductUrlTemplate, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      channelConfigPointer => ZorphyLens<ProductUrlTemplate, Object?>(
        path: channelConfigPointer,
        get: (root) => root.channelConfig,
        set: (root, value) =>
            root.copyWith(channelConfig: value as ChannelConfig?),
      ),
      skuRegexPointer => ZorphyLens<ProductUrlTemplate, Object?>(
        path: skuRegexPointer,
        get: (root) => root.skuRegex,
        set: (root, value) => root.copyWith(skuRegex: value as String?),
      ),
      slugRegexPointer => ZorphyLens<ProductUrlTemplate, Object?>(
        path: slugRegexPointer,
        get: (root) => root.slugRegex,
        set: (root, value) => root.copyWith(slugRegex: value as String?),
      ),
      productIdRegexPointer => ZorphyLens<ProductUrlTemplate, Object?>(
        path: productIdRegexPointer,
        get: (root) => root.productIdRegex,
        set: (root, value) => root.copyWith(productIdRegex: value as String?),
      ),
      identifierRegexPointer => ZorphyLens<ProductUrlTemplate, Object?>(
        path: identifierRegexPointer,
        get: (root) => root.identifierRegex,
        set: (root, value) => root.copyWith(identifierRegex: value as String?),
      ),
      categorySlugRegexPointer => ZorphyLens<ProductUrlTemplate, Object?>(
        path: categorySlugRegexPointer,
        get: (root) => root.categorySlugRegex,
        set: (root, value) =>
            root.copyWith(categorySlugRegex: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class ProductUrlTemplateCopyWith {
  ProductUrlTemplate call({
    String? id,
    String? type,
    String? className,
    List<UrlEndpoint>? endpoints,
    Object? metadata = _sentinel,
    List<Channel>? channels,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? channelConfig = _sentinel,
    Object? skuRegex = _sentinel,
    Object? slugRegex = _sentinel,
    Object? productIdRegex = _sentinel,
    Object? identifierRegex = _sentinel,
    Object? categorySlugRegex = _sentinel,
  });
}

final class _ProductUrlTemplateCopyWith implements ProductUrlTemplateCopyWith {
  const _ProductUrlTemplateCopyWith(this._value);

  final ProductUrlTemplate _value;

  @override
  ProductUrlTemplate call({
    Object? id,
    Object? type,
    Object? className,
    Object? endpoints,
    Object? metadata = _sentinel,
    Object? channels,
    Object? createdAt,
    Object? updatedAt,
    Object? channelConfig = _sentinel,
    Object? skuRegex = _sentinel,
    Object? slugRegex = _sentinel,
    Object? productIdRegex = _sentinel,
    Object? identifierRegex = _sentinel,
    Object? categorySlugRegex = _sentinel,
  }) {
    _value;
    return ProductUrlTemplate.fromTrusted(
      id: id == null ? _value.id : id as String,
      type: type == null ? _value.type : type as String,
      className: className == null ? _value.className : className as String,
      endpoints: endpoints == null
          ? _value.endpoints
          : endpoints as List<UrlEndpoint>,
      metadata: _zorphyCopyWithIdentical(metadata, _sentinel)
          ? _value.metadata
          : metadata,
      channels: channels == null ? _value.channels : channels as List<Channel>,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      channelConfig: _zorphyCopyWithIdentical(channelConfig, _sentinel)
          ? _value.channelConfig
          : channelConfig as ChannelConfig?,
      skuRegex: _zorphyCopyWithIdentical(skuRegex, _sentinel)
          ? _value.skuRegex
          : skuRegex as String?,
      slugRegex: _zorphyCopyWithIdentical(slugRegex, _sentinel)
          ? _value.slugRegex
          : slugRegex as String?,
      productIdRegex: _zorphyCopyWithIdentical(productIdRegex, _sentinel)
          ? _value.productIdRegex
          : productIdRegex as String?,
      identifierRegex: _zorphyCopyWithIdentical(identifierRegex, _sentinel)
          ? _value.identifierRegex
          : identifierRegex as String?,
      categorySlugRegex: _zorphyCopyWithIdentical(categorySlugRegex, _sentinel)
          ? _value.categorySlugRegex
          : categorySlugRegex as String?,
    );
  }
}

final class ProductUrlTemplatePatch implements ZorphyPatch<ProductUrlTemplate> {
  ProductUrlTemplatePatch({
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String> type = const PatchValue.unchanged(),
    PatchValue<String> className = const PatchValue.unchanged(),
    PatchValue<List<UrlEndpoint>> endpoints = const PatchValue.unchanged(),
    PatchValue<Object?> metadata = const PatchValue.unchanged(),
    PatchValue<List<Channel>> channels = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
    PatchValue<ChannelConfig?> channelConfig = const PatchValue.unchanged(),
    PatchValue<String?> skuRegex = const PatchValue.unchanged(),
    PatchValue<String?> slugRegex = const PatchValue.unchanged(),
    PatchValue<String?> productIdRegex = const PatchValue.unchanged(),
    PatchValue<String?> identifierRegex = const PatchValue.unchanged(),
    PatchValue<String?> categorySlugRegex = const PatchValue.unchanged(),
  }) : id = id,
       type = type,
       className = className,
       endpoints = endpoints,
       metadata = metadata,
       channels = channels,
       createdAt = createdAt,
       updatedAt = updatedAt,
       channelConfig = channelConfig,
       skuRegex = skuRegex,
       slugRegex = slugRegex,
       productIdRegex = productIdRegex,
       identifierRegex = identifierRegex,
       categorySlugRegex = categorySlugRegex;

  final PatchValue<String> id;

  final PatchValue<String> type;

  final PatchValue<String> className;

  final PatchValue<List<UrlEndpoint>> endpoints;

  final PatchValue<Object?> metadata;

  final PatchValue<List<Channel>> channels;

  final PatchValue<DateTime> createdAt;

  final PatchValue<DateTime> updatedAt;

  final PatchValue<ChannelConfig?> channelConfig;

  final PatchValue<String?> skuRegex;

  final PatchValue<String?> slugRegex;

  final PatchValue<String?> productIdRegex;

  final PatchValue<String?> identifierRegex;

  final PatchValue<String?> categorySlugRegex;

  ProductUrlTemplatePatch withId(String value) {
    return ProductUrlTemplatePatch(
      id: PatchValue.set(value),
      type: this.type,
      className: this.className,
      endpoints: this.endpoints,
      metadata: this.metadata,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      channelConfig: this.channelConfig,
      skuRegex: this.skuRegex,
      slugRegex: this.slugRegex,
      productIdRegex: this.productIdRegex,
      identifierRegex: this.identifierRegex,
      categorySlugRegex: this.categorySlugRegex,
    );
  }

  ProductUrlTemplatePatch withType(String value) {
    return ProductUrlTemplatePatch(
      id: this.id,
      type: PatchValue.set(value),
      className: this.className,
      endpoints: this.endpoints,
      metadata: this.metadata,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      channelConfig: this.channelConfig,
      skuRegex: this.skuRegex,
      slugRegex: this.slugRegex,
      productIdRegex: this.productIdRegex,
      identifierRegex: this.identifierRegex,
      categorySlugRegex: this.categorySlugRegex,
    );
  }

  ProductUrlTemplatePatch withClassName(String value) {
    return ProductUrlTemplatePatch(
      id: this.id,
      type: this.type,
      className: PatchValue.set(value),
      endpoints: this.endpoints,
      metadata: this.metadata,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      channelConfig: this.channelConfig,
      skuRegex: this.skuRegex,
      slugRegex: this.slugRegex,
      productIdRegex: this.productIdRegex,
      identifierRegex: this.identifierRegex,
      categorySlugRegex: this.categorySlugRegex,
    );
  }

  ProductUrlTemplatePatch withEndpoints(List<UrlEndpoint> value) {
    return ProductUrlTemplatePatch(
      id: this.id,
      type: this.type,
      className: this.className,
      endpoints: PatchValue.set(value),
      metadata: this.metadata,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      channelConfig: this.channelConfig,
      skuRegex: this.skuRegex,
      slugRegex: this.slugRegex,
      productIdRegex: this.productIdRegex,
      identifierRegex: this.identifierRegex,
      categorySlugRegex: this.categorySlugRegex,
    );
  }

  ProductUrlTemplatePatch withMetadata(Object? value) {
    return ProductUrlTemplatePatch(
      id: this.id,
      type: this.type,
      className: this.className,
      endpoints: this.endpoints,
      metadata: PatchValue.set(value),
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      channelConfig: this.channelConfig,
      skuRegex: this.skuRegex,
      slugRegex: this.slugRegex,
      productIdRegex: this.productIdRegex,
      identifierRegex: this.identifierRegex,
      categorySlugRegex: this.categorySlugRegex,
    );
  }

  ProductUrlTemplatePatch withChannels(List<Channel> value) {
    return ProductUrlTemplatePatch(
      id: this.id,
      type: this.type,
      className: this.className,
      endpoints: this.endpoints,
      metadata: this.metadata,
      channels: PatchValue.set(value),
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      channelConfig: this.channelConfig,
      skuRegex: this.skuRegex,
      slugRegex: this.slugRegex,
      productIdRegex: this.productIdRegex,
      identifierRegex: this.identifierRegex,
      categorySlugRegex: this.categorySlugRegex,
    );
  }

  ProductUrlTemplatePatch withCreatedAt(DateTime value) {
    return ProductUrlTemplatePatch(
      id: this.id,
      type: this.type,
      className: this.className,
      endpoints: this.endpoints,
      metadata: this.metadata,
      channels: this.channels,
      createdAt: PatchValue.set(value),
      updatedAt: this.updatedAt,
      channelConfig: this.channelConfig,
      skuRegex: this.skuRegex,
      slugRegex: this.slugRegex,
      productIdRegex: this.productIdRegex,
      identifierRegex: this.identifierRegex,
      categorySlugRegex: this.categorySlugRegex,
    );
  }

  ProductUrlTemplatePatch withUpdatedAt(DateTime value) {
    return ProductUrlTemplatePatch(
      id: this.id,
      type: this.type,
      className: this.className,
      endpoints: this.endpoints,
      metadata: this.metadata,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: PatchValue.set(value),
      channelConfig: this.channelConfig,
      skuRegex: this.skuRegex,
      slugRegex: this.slugRegex,
      productIdRegex: this.productIdRegex,
      identifierRegex: this.identifierRegex,
      categorySlugRegex: this.categorySlugRegex,
    );
  }

  ProductUrlTemplatePatch withChannelConfig(ChannelConfig? value) {
    return ProductUrlTemplatePatch(
      id: this.id,
      type: this.type,
      className: this.className,
      endpoints: this.endpoints,
      metadata: this.metadata,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      channelConfig: PatchValue.set(value),
      skuRegex: this.skuRegex,
      slugRegex: this.slugRegex,
      productIdRegex: this.productIdRegex,
      identifierRegex: this.identifierRegex,
      categorySlugRegex: this.categorySlugRegex,
    );
  }

  ProductUrlTemplatePatch withSkuRegex(String? value) {
    return ProductUrlTemplatePatch(
      id: this.id,
      type: this.type,
      className: this.className,
      endpoints: this.endpoints,
      metadata: this.metadata,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      channelConfig: this.channelConfig,
      skuRegex: PatchValue.set(value),
      slugRegex: this.slugRegex,
      productIdRegex: this.productIdRegex,
      identifierRegex: this.identifierRegex,
      categorySlugRegex: this.categorySlugRegex,
    );
  }

  ProductUrlTemplatePatch withSlugRegex(String? value) {
    return ProductUrlTemplatePatch(
      id: this.id,
      type: this.type,
      className: this.className,
      endpoints: this.endpoints,
      metadata: this.metadata,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      channelConfig: this.channelConfig,
      skuRegex: this.skuRegex,
      slugRegex: PatchValue.set(value),
      productIdRegex: this.productIdRegex,
      identifierRegex: this.identifierRegex,
      categorySlugRegex: this.categorySlugRegex,
    );
  }

  ProductUrlTemplatePatch withProductIdRegex(String? value) {
    return ProductUrlTemplatePatch(
      id: this.id,
      type: this.type,
      className: this.className,
      endpoints: this.endpoints,
      metadata: this.metadata,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      channelConfig: this.channelConfig,
      skuRegex: this.skuRegex,
      slugRegex: this.slugRegex,
      productIdRegex: PatchValue.set(value),
      identifierRegex: this.identifierRegex,
      categorySlugRegex: this.categorySlugRegex,
    );
  }

  ProductUrlTemplatePatch withIdentifierRegex(String? value) {
    return ProductUrlTemplatePatch(
      id: this.id,
      type: this.type,
      className: this.className,
      endpoints: this.endpoints,
      metadata: this.metadata,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      channelConfig: this.channelConfig,
      skuRegex: this.skuRegex,
      slugRegex: this.slugRegex,
      productIdRegex: this.productIdRegex,
      identifierRegex: PatchValue.set(value),
      categorySlugRegex: this.categorySlugRegex,
    );
  }

  ProductUrlTemplatePatch withCategorySlugRegex(String? value) {
    return ProductUrlTemplatePatch(
      id: this.id,
      type: this.type,
      className: this.className,
      endpoints: this.endpoints,
      metadata: this.metadata,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      channelConfig: this.channelConfig,
      skuRegex: this.skuRegex,
      slugRegex: this.slugRegex,
      productIdRegex: this.productIdRegex,
      identifierRegex: this.identifierRegex,
      categorySlugRegex: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return id.isUnchanged &&
        type.isUnchanged &&
        className.isUnchanged &&
        endpoints.isUnchanged &&
        metadata.isUnchanged &&
        channels.isUnchanged &&
        createdAt.isUnchanged &&
        updatedAt.isUnchanged &&
        channelConfig.isUnchanged &&
        skuRegex.isUnchanged &&
        slugRegex.isUnchanged &&
        productIdRegex.isUnchanged &&
        identifierRegex.isUnchanged &&
        categorySlugRegex.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductUrlTemplate.idPointer
            : '${ProductUrlTemplate.idPointer}$pointer',
      );
    }
    for (final pointer in this.type.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductUrlTemplate.typePointer
            : '${ProductUrlTemplate.typePointer}$pointer',
      );
    }
    for (final pointer in this.className.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductUrlTemplate.classNamePointer
            : '${ProductUrlTemplate.classNamePointer}$pointer',
      );
    }
    for (final pointer in this.endpoints.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductUrlTemplate.endpointsPointer
            : '${ProductUrlTemplate.endpointsPointer}$pointer',
      );
    }
    for (final pointer in this.metadata.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductUrlTemplate.metadataPointer
            : '${ProductUrlTemplate.metadataPointer}$pointer',
      );
    }
    for (final pointer in this.channels.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductUrlTemplate.channelsPointer
            : '${ProductUrlTemplate.channelsPointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductUrlTemplate.createdAtPointer
            : '${ProductUrlTemplate.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductUrlTemplate.updatedAtPointer
            : '${ProductUrlTemplate.updatedAtPointer}$pointer',
      );
    }
    for (final pointer in this.channelConfig.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductUrlTemplate.channelConfigPointer
            : '${ProductUrlTemplate.channelConfigPointer}$pointer',
      );
    }
    for (final pointer in this.skuRegex.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductUrlTemplate.skuRegexPointer
            : '${ProductUrlTemplate.skuRegexPointer}$pointer',
      );
    }
    for (final pointer in this.slugRegex.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductUrlTemplate.slugRegexPointer
            : '${ProductUrlTemplate.slugRegexPointer}$pointer',
      );
    }
    for (final pointer in this.productIdRegex.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductUrlTemplate.productIdRegexPointer
            : '${ProductUrlTemplate.productIdRegexPointer}$pointer',
      );
    }
    for (final pointer in this.identifierRegex.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductUrlTemplate.identifierRegexPointer
            : '${ProductUrlTemplate.identifierRegexPointer}$pointer',
      );
    }
    for (final pointer in this.categorySlugRegex.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ProductUrlTemplate.categorySlugRegexPointer
            : '${ProductUrlTemplate.categorySlugRegexPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  ProductUrlTemplate apply(covariant ProductUrlTemplate target) {
    if (isEmpty) return target;
    return target.copyWith(
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      type: this.type.isUnchanged ? target.type : this.type.valueOrNull,
      className: this.className.isUnchanged
          ? target.className
          : this.className.valueOrNull,
      endpoints: this.endpoints.isUnchanged
          ? target.endpoints
          : this.endpoints.valueOrNull,
      metadata: this.metadata.isUnchanged
          ? target.metadata
          : this.metadata.valueOrNull,
      channels: this.channels.isUnchanged
          ? target.channels
          : this.channels.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
      channelConfig: this.channelConfig.isUnchanged
          ? target.channelConfig
          : this.channelConfig.valueOrNull,
      skuRegex: this.skuRegex.isUnchanged
          ? target.skuRegex
          : this.skuRegex.valueOrNull,
      slugRegex: this.slugRegex.isUnchanged
          ? target.slugRegex
          : this.slugRegex.valueOrNull,
      productIdRegex: this.productIdRegex.isUnchanged
          ? target.productIdRegex
          : this.productIdRegex.valueOrNull,
      identifierRegex: this.identifierRegex.isUnchanged
          ? target.identifierRegex
          : this.identifierRegex.valueOrNull,
      categorySlugRegex: this.categorySlugRegex.isUnchanged
          ? target.categorySlugRegex
          : this.categorySlugRegex.valueOrNull,
    );
  }

  @override
  ProductUrlTemplatePatch compose(ZorphyPatch<ProductUrlTemplate> next) {
    if (next.isEmpty) return this;
    if (next is! ProductUrlTemplatePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ProductUrlTemplatePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ProductUrlTemplatePatch(
      id: next.id.isUnchanged ? this.id : next.id,
      type: next.type.isUnchanged ? this.type : next.type,
      className: next.className.isUnchanged ? this.className : next.className,
      endpoints: next.endpoints.isUnchanged ? this.endpoints : next.endpoints,
      metadata: next.metadata.isUnchanged ? this.metadata : next.metadata,
      channels: next.channels.isUnchanged ? this.channels : next.channels,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
      channelConfig: next.channelConfig.isUnchanged
          ? this.channelConfig
          : next.channelConfig,
      skuRegex: next.skuRegex.isUnchanged ? this.skuRegex : next.skuRegex,
      slugRegex: next.slugRegex.isUnchanged ? this.slugRegex : next.slugRegex,
      productIdRegex: next.productIdRegex.isUnchanged
          ? this.productIdRegex
          : next.productIdRegex,
      identifierRegex: next.identifierRegex.isUnchanged
          ? this.identifierRegex
          : next.identifierRegex,
      categorySlugRegex: next.categorySlugRegex.isUnchanged
          ? this.categorySlugRegex
          : next.categorySlugRegex,
    );
  }

  @override
  ProductUrlTemplatePatch invert(ProductUrlTemplate before) {
    return ProductUrlTemplatePatch(
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      type: this.type.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.type),
      className: this.className.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.className),
      endpoints: this.endpoints.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.endpoints),
      metadata: this.metadata.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.metadata),
      channels: this.channels.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.channels),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
      channelConfig: this.channelConfig.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.channelConfig),
      skuRegex: this.skuRegex.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.skuRegex),
      slugRegex: this.slugRegex.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.slugRegex),
      productIdRegex: this.productIdRegex.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.productIdRegex),
      identifierRegex: this.identifierRegex.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.identifierRegex),
      categorySlugRegex: this.categorySlugRegex.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.categorySlugRegex),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.type.isSet) wire['type'] = this.type.valueOrNull;
    if (this.className.isSet) wire['_className_'] = this.className.valueOrNull;
    if (this.endpoints.isSet)
      wire['endpoints'] = this.endpoints.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.metadata.isSet) wire['metadata'] = this.metadata.valueOrNull;
    if (this.channels.isSet)
      wire['channels'] = this.channels.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    if (this.channelConfig.isSet)
      wire['channelConfig'] = this.channelConfig.valueOrNull?.toWire();
    if (this.skuRegex.isSet) wire['skuRegex'] = this.skuRegex.valueOrNull;
    if (this.slugRegex.isSet) wire['slugRegex'] = this.slugRegex.valueOrNull;
    if (this.productIdRegex.isSet)
      wire['productIdRegex'] = this.productIdRegex.valueOrNull;
    if (this.identifierRegex.isSet)
      wire['identifierRegex'] = this.identifierRegex.valueOrNull;
    if (this.categorySlugRegex.isSet)
      wire['categorySlugRegex'] = this.categorySlugRegex.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'ProductUrlTemplate',
      'patchKind': 'ProductUrlTemplate',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ProductUrlTemplatePatch diff(
    ProductUrlTemplate previous,
    ProductUrlTemplate next,
  ) {
    if (identical(previous, next)) return ProductUrlTemplatePatch();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_type = previous.type != next.type
        ? PatchValue<String>.set(next.type)
        : const PatchValue<String>.unchanged();
    final patch_className = previous.className != next.className
        ? PatchValue<String>.set(next.className)
        : const PatchValue<String>.unchanged();
    final patch_endpoints =
        !zorphyCollectionEquals(previous.endpoints, next.endpoints)
        ? PatchValue<List<UrlEndpoint>>.set(next.endpoints)
        : const PatchValue<List<UrlEndpoint>>.unchanged();
    final patch_metadata = previous.metadata != next.metadata
        ? PatchValue<Object?>.set(next.metadata)
        : const PatchValue<Object?>.unchanged();
    final patch_channels =
        !zorphyCollectionEquals(previous.channels, next.channels)
        ? PatchValue<List<Channel>>.set(next.channels)
        : const PatchValue<List<Channel>>.unchanged();
    final patch_createdAt = previous.createdAt != next.createdAt
        ? PatchValue<DateTime>.set(next.createdAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_updatedAt = previous.updatedAt != next.updatedAt
        ? PatchValue<DateTime>.set(next.updatedAt)
        : const PatchValue<DateTime>.unchanged();
    final patch_channelConfig = previous.channelConfig != next.channelConfig
        ? PatchValue<ChannelConfig?>.set(next.channelConfig)
        : const PatchValue<ChannelConfig?>.unchanged();
    final patch_skuRegex = previous.skuRegex != next.skuRegex
        ? PatchValue<String?>.set(next.skuRegex)
        : const PatchValue<String?>.unchanged();
    final patch_slugRegex = previous.slugRegex != next.slugRegex
        ? PatchValue<String?>.set(next.slugRegex)
        : const PatchValue<String?>.unchanged();
    final patch_productIdRegex = previous.productIdRegex != next.productIdRegex
        ? PatchValue<String?>.set(next.productIdRegex)
        : const PatchValue<String?>.unchanged();
    final patch_identifierRegex =
        previous.identifierRegex != next.identifierRegex
        ? PatchValue<String?>.set(next.identifierRegex)
        : const PatchValue<String?>.unchanged();
    final patch_categorySlugRegex =
        previous.categorySlugRegex != next.categorySlugRegex
        ? PatchValue<String?>.set(next.categorySlugRegex)
        : const PatchValue<String?>.unchanged();
    return ProductUrlTemplatePatch(
      id: patch_id,
      type: patch_type,
      className: patch_className,
      endpoints: patch_endpoints,
      metadata: patch_metadata,
      channels: patch_channels,
      createdAt: patch_createdAt,
      updatedAt: patch_updatedAt,
      channelConfig: patch_channelConfig,
      skuRegex: patch_skuRegex,
      slugRegex: patch_slugRegex,
      productIdRegex: patch_productIdRegex,
      identifierRegex: patch_identifierRegex,
      categorySlugRegex: patch_categorySlugRegex,
    );
  }

  static ZorphyBoundaryResult<ProductUrlTemplatePatch> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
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
    PatchValue<String>? typeValue;
    if (ops != null && ops.containsKey('type')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['type'],
        '$prefix/type',
        violations,
      );
      typeValue = (() {
        final typeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/type',
          violations,
        );
        return typeDecoded == null ? null : PatchValue<String>.set(typeDecoded);
      })();
    }
    PatchValue<String>? classNameValue;
    if (ops != null && ops.containsKey('_className_')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['_className_'],
        '$prefix/_className_',
        violations,
      );
      classNameValue = (() {
        final classNameDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/_className_',
          violations,
        );
        return classNameDecoded == null
            ? null
            : PatchValue<String>.set(classNameDecoded);
      })();
    }
    PatchValue<List<UrlEndpoint>>? endpointsValue;
    if (ops != null && ops.containsKey('endpoints')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['endpoints'],
        '$prefix/endpoints',
        violations,
      );
      endpointsValue = (() {
        final endpointsDecoded = ZorphyPatchWire.listValue<UrlEndpoint>(
          rawValue,
          '$prefix/endpoints',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : UrlEndpoint.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<UrlEndpoint?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return endpointsDecoded == null
            ? null
            : PatchValue<List<UrlEndpoint>>.set(endpointsDecoded);
      })();
    }
    PatchValue<Object?>? metadataValue;
    if (ops != null && ops.containsKey('metadata')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['metadata'],
        '$prefix/metadata',
        violations,
      );
      metadataValue = (() {
        if (rawValue == null) return PatchValue<Object?>.set(null);
        final metadataDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/metadata',
          violations,
        );
        return metadataDecoded == null
            ? null
            : PatchValue<Object?>.set(metadataDecoded);
      })();
    }
    PatchValue<List<Channel>>? channelsValue;
    if (ops != null && ops.containsKey('channels')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['channels'],
        '$prefix/channels',
        violations,
      );
      channelsValue = (() {
        final channelsDecoded = ZorphyPatchWire.listValue<Channel>(
          rawValue,
          '$prefix/channels',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : Channel.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<Channel?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return channelsDecoded == null
            ? null
            : PatchValue<List<Channel>>.set(channelsDecoded);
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
    PatchValue<ChannelConfig?>? channelConfigValue;
    if (ops != null && ops.containsKey('channelConfig')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['channelConfig'],
        '$prefix/channelConfig',
        violations,
      );
      channelConfigValue = (() {
        if (rawValue == null) return PatchValue<ChannelConfig?>.set(null);
        final channelConfigDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/channelConfig',
            violations,
          );
          return map == null
              ? null
              : ChannelConfig.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<ChannelConfig?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/channelConfig',
                    ),
                  );
                  return null;
                });
        })();
        return channelConfigDecoded == null
            ? null
            : PatchValue<ChannelConfig?>.set(channelConfigDecoded);
      })();
    }
    PatchValue<String?>? skuRegexValue;
    if (ops != null && ops.containsKey('skuRegex')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['skuRegex'],
        '$prefix/skuRegex',
        violations,
      );
      skuRegexValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final skuRegexDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/skuRegex',
          violations,
        );
        return skuRegexDecoded == null
            ? null
            : PatchValue<String?>.set(skuRegexDecoded);
      })();
    }
    PatchValue<String?>? slugRegexValue;
    if (ops != null && ops.containsKey('slugRegex')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['slugRegex'],
        '$prefix/slugRegex',
        violations,
      );
      slugRegexValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final slugRegexDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/slugRegex',
          violations,
        );
        return slugRegexDecoded == null
            ? null
            : PatchValue<String?>.set(slugRegexDecoded);
      })();
    }
    PatchValue<String?>? productIdRegexValue;
    if (ops != null && ops.containsKey('productIdRegex')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['productIdRegex'],
        '$prefix/productIdRegex',
        violations,
      );
      productIdRegexValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final productIdRegexDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/productIdRegex',
          violations,
        );
        return productIdRegexDecoded == null
            ? null
            : PatchValue<String?>.set(productIdRegexDecoded);
      })();
    }
    PatchValue<String?>? identifierRegexValue;
    if (ops != null && ops.containsKey('identifierRegex')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['identifierRegex'],
        '$prefix/identifierRegex',
        violations,
      );
      identifierRegexValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final identifierRegexDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/identifierRegex',
          violations,
        );
        return identifierRegexDecoded == null
            ? null
            : PatchValue<String?>.set(identifierRegexDecoded);
      })();
    }
    PatchValue<String?>? categorySlugRegexValue;
    if (ops != null && ops.containsKey('categorySlugRegex')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['categorySlugRegex'],
        '$prefix/categorySlugRegex',
        violations,
      );
      categorySlugRegexValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final categorySlugRegexDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/categorySlugRegex',
          violations,
        );
        return categorySlugRegexDecoded == null
            ? null
            : PatchValue<String?>.set(categorySlugRegexDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ProductUrlTemplatePatch>(
        targetType: 'ProductUrlTemplatePatch',
        violations: violations,
      );
    }
    return BoundaryOk<ProductUrlTemplatePatch>(
      ProductUrlTemplatePatch(
        id: idValue ?? const PatchValue<String>.unchanged(),
        type: typeValue ?? const PatchValue<String>.unchanged(),
        className: classNameValue ?? const PatchValue<String>.unchanged(),
        endpoints:
            endpointsValue ?? const PatchValue<List<UrlEndpoint>>.unchanged(),
        metadata: metadataValue ?? const PatchValue<Object?>.unchanged(),
        channels: channelsValue ?? const PatchValue<List<Channel>>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
        channelConfig:
            channelConfigValue ?? const PatchValue<ChannelConfig?>.unchanged(),
        skuRegex: skuRegexValue ?? const PatchValue<String?>.unchanged(),
        slugRegex: slugRegexValue ?? const PatchValue<String?>.unchanged(),
        productIdRegex:
            productIdRegexValue ?? const PatchValue<String?>.unchanged(),
        identifierRegex:
            identifierRegexValue ?? const PatchValue<String?>.unchanged(),
        categorySlugRegex:
            categorySlugRegexValue ?? const PatchValue<String?>.unchanged(),
      ),
    );
  }
}

class ProductUrlTemplateMockData {
  ProductUrlTemplateMockData._();

  static ProductUrlTemplate single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ProductUrlTemplateMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ProductUrlTemplate.fromTrusted(
      id: 'id-${seed}',
      type: 'type-${seed}',
      className: 'classname-${seed}',
      endpoints: [
        ?UrlEndpointMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      channels: [?ChannelMockData.maybeSingle(seed: seed, depth: depth + 1)],
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      channelConfig: ChannelConfigMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      skuRegex: 'skuregex-${seed}',
      slugRegex: 'slugregex-${seed}',
      productIdRegex: 'productidregex-${seed}',
      identifierRegex: 'identifierregex-${seed}',
      categorySlugRegex: 'categoryslugregex-${seed}',
    );
  }

  static ProductUrlTemplate? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ProductUrlTemplate> list({int count = 10}) {
    return List<ProductUrlTemplate>.generate(
      count,
      (index) => single(seed: index),
    );
  }

  static ProductUrlTemplatePatch samplePatch() {
    var patch = ProductUrlTemplatePatch();
    patch = patch.withId('id-${0}');
    patch = patch.withType('type-${0}');
    patch = patch.withClassName('classname-${0}');
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    patch = patch.withSkuRegex('skuregex-${0}');
    patch = patch.withSlugRegex('slugregex-${0}');
    patch = patch.withProductIdRegex('productidregex-${0}');
    patch = patch.withIdentifierRegex('identifierregex-${0}');
    patch = patch.withCategorySlugRegex('categoryslugregex-${0}');
    return patch;
  }
}

class ProductUrlTemplateWireFixtures {
  ProductUrlTemplateWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ProductUrlTemplateMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('type'));
    maps.add(Map<String, Object?>.of(base)..['type'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('_className_'));
    maps.add(Map<String, Object?>.of(base)..['_className_'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('endpoints'));
    maps.add(Map<String, Object?>.of(base)..['endpoints'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('channels'));
    maps.add(Map<String, Object?>.of(base)..['channels'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..['skuRegex'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['slugRegex'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['productIdRegex'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['identifierRegex'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['categorySlugRegex'] = 12345);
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

/// Typed lenses over [ProductUrlTemplate] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProductUrlTemplate.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProductUrlTemplateLenses {
  const ProductUrlTemplateLenses();

  ZorphyLens<ProductUrlTemplate, String> get id =>
      const ZorphyLens<ProductUrlTemplate, String>(
        path: ProductUrlTemplate.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(ProductUrlTemplate root) => root.id;

  static ProductUrlTemplate _setId(ProductUrlTemplate root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<ProductUrlTemplate, String> get type =>
      const ZorphyLens<ProductUrlTemplate, String>(
        path: ProductUrlTemplate.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(ProductUrlTemplate root) => root.type;

  static ProductUrlTemplate _setType(ProductUrlTemplate root, String value) =>
      root.copyWith(type: value);

  ZorphyLens<ProductUrlTemplate, String> get className =>
      const ZorphyLens<ProductUrlTemplate, String>(
        path: ProductUrlTemplate.classNamePointer,
        get: _getClassName,
        set: _setClassName,
      );

  static String _getClassName(ProductUrlTemplate root) => root.className;

  static ProductUrlTemplate _setClassName(
    ProductUrlTemplate root,
    String value,
  ) => root.copyWith(className: value);

  ZorphyLens<ProductUrlTemplate, List<UrlEndpoint>> get endpoints =>
      const ZorphyLens<ProductUrlTemplate, List<UrlEndpoint>>(
        path: ProductUrlTemplate.endpointsPointer,
        get: _getEndpoints,
        set: _setEndpoints,
      );

  static List<UrlEndpoint> _getEndpoints(ProductUrlTemplate root) =>
      root.endpoints;

  static ProductUrlTemplate _setEndpoints(
    ProductUrlTemplate root,
    List<UrlEndpoint> value,
  ) => root.copyWith(endpoints: value);

  ZorphyLens<ProductUrlTemplate, Object?> get metadata =>
      const ZorphyLens<ProductUrlTemplate, Object?>(
        path: ProductUrlTemplate.metadataPointer,
        get: _getMetadata,
        set: _setMetadata,
      );

  static Object? _getMetadata(ProductUrlTemplate root) => root.metadata;

  static ProductUrlTemplate _setMetadata(
    ProductUrlTemplate root,
    Object? value,
  ) => root.copyWith(metadata: value);

  ZorphyLens<ProductUrlTemplate, List<Channel>> get channels =>
      const ZorphyLens<ProductUrlTemplate, List<Channel>>(
        path: ProductUrlTemplate.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static List<Channel> _getChannels(ProductUrlTemplate root) => root.channels;

  static ProductUrlTemplate _setChannels(
    ProductUrlTemplate root,
    List<Channel> value,
  ) => root.copyWith(channels: value);

  ZorphyLens<ProductUrlTemplate, DateTime> get createdAt =>
      const ZorphyLens<ProductUrlTemplate, DateTime>(
        path: ProductUrlTemplate.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(ProductUrlTemplate root) => root.createdAt;

  static ProductUrlTemplate _setCreatedAt(
    ProductUrlTemplate root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<ProductUrlTemplate, DateTime> get updatedAt =>
      const ZorphyLens<ProductUrlTemplate, DateTime>(
        path: ProductUrlTemplate.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(ProductUrlTemplate root) => root.updatedAt;

  static ProductUrlTemplate _setUpdatedAt(
    ProductUrlTemplate root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  ZorphyLens<ProductUrlTemplate, ChannelConfig?> get channelConfig =>
      const ZorphyLens<ProductUrlTemplate, ChannelConfig?>(
        path: ProductUrlTemplate.channelConfigPointer,
        get: _getChannelConfig,
        set: _setChannelConfig,
      );

  static ChannelConfig? _getChannelConfig(ProductUrlTemplate root) =>
      root.channelConfig;

  static ProductUrlTemplate _setChannelConfig(
    ProductUrlTemplate root,
    ChannelConfig? value,
  ) => root.copyWith(channelConfig: value);

  ZorphyLens<ProductUrlTemplate, String?> get skuRegex =>
      const ZorphyLens<ProductUrlTemplate, String?>(
        path: ProductUrlTemplate.skuRegexPointer,
        get: _getSkuRegex,
        set: _setSkuRegex,
      );

  static String? _getSkuRegex(ProductUrlTemplate root) => root.skuRegex;

  static ProductUrlTemplate _setSkuRegex(
    ProductUrlTemplate root,
    String? value,
  ) => root.copyWith(skuRegex: value);

  ZorphyLens<ProductUrlTemplate, String?> get slugRegex =>
      const ZorphyLens<ProductUrlTemplate, String?>(
        path: ProductUrlTemplate.slugRegexPointer,
        get: _getSlugRegex,
        set: _setSlugRegex,
      );

  static String? _getSlugRegex(ProductUrlTemplate root) => root.slugRegex;

  static ProductUrlTemplate _setSlugRegex(
    ProductUrlTemplate root,
    String? value,
  ) => root.copyWith(slugRegex: value);

  ZorphyLens<ProductUrlTemplate, String?> get productIdRegex =>
      const ZorphyLens<ProductUrlTemplate, String?>(
        path: ProductUrlTemplate.productIdRegexPointer,
        get: _getProductIdRegex,
        set: _setProductIdRegex,
      );

  static String? _getProductIdRegex(ProductUrlTemplate root) =>
      root.productIdRegex;

  static ProductUrlTemplate _setProductIdRegex(
    ProductUrlTemplate root,
    String? value,
  ) => root.copyWith(productIdRegex: value);

  ZorphyLens<ProductUrlTemplate, String?> get identifierRegex =>
      const ZorphyLens<ProductUrlTemplate, String?>(
        path: ProductUrlTemplate.identifierRegexPointer,
        get: _getIdentifierRegex,
        set: _setIdentifierRegex,
      );

  static String? _getIdentifierRegex(ProductUrlTemplate root) =>
      root.identifierRegex;

  static ProductUrlTemplate _setIdentifierRegex(
    ProductUrlTemplate root,
    String? value,
  ) => root.copyWith(identifierRegex: value);

  ZorphyLens<ProductUrlTemplate, String?> get categorySlugRegex =>
      const ZorphyLens<ProductUrlTemplate, String?>(
        path: ProductUrlTemplate.categorySlugRegexPointer,
        get: _getCategorySlugRegex,
        set: _setCategorySlugRegex,
      );

  static String? _getCategorySlugRegex(ProductUrlTemplate root) =>
      root.categorySlugRegex;

  static ProductUrlTemplate _setCategorySlugRegex(
    ProductUrlTemplate root,
    String? value,
  ) => root.copyWith(categorySlugRegex: value);
}

/// Typed field descriptors over [ProductUrlTemplate] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProductUrlTemplateFields.all`.
abstract final class ProductUrlTemplateFields {
  static const ZorphyField<ProductUrlTemplate, String> id =
      ZorphyField<ProductUrlTemplate, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: ProductUrlTemplate.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<ProductUrlTemplate, String> type =
      ZorphyField<ProductUrlTemplate, String>(
        name: 'type',
        jsonKey: 'type',
        pointer: ProductUrlTemplate.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<ProductUrlTemplate, String> className =
      ZorphyField<ProductUrlTemplate, String>(
        name: 'className',
        jsonKey: '_className_',
        pointer: ProductUrlTemplate.classNamePointer,
        wireName: '_className_',
        get: _getClassName,
        set: _setClassName,
      );

  static const ZorphyField<ProductUrlTemplate, List<UrlEndpoint>> endpoints =
      ZorphyField<ProductUrlTemplate, List<UrlEndpoint>>(
        name: 'endpoints',
        jsonKey: 'endpoints',
        pointer: ProductUrlTemplate.endpointsPointer,
        get: _getEndpoints,
        set: _setEndpoints,
      );

  static const ZorphyField<ProductUrlTemplate, Object?> metadata =
      ZorphyField<ProductUrlTemplate, Object?>(
        name: 'metadata',
        jsonKey: 'metadata',
        pointer: ProductUrlTemplate.metadataPointer,
        get: _getMetadata,
        set: _setMetadata,
      );

  static const ZorphyField<ProductUrlTemplate, List<Channel>> channels =
      ZorphyField<ProductUrlTemplate, List<Channel>>(
        name: 'channels',
        jsonKey: 'channels',
        pointer: ProductUrlTemplate.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static const ZorphyField<ProductUrlTemplate, DateTime> createdAt =
      ZorphyField<ProductUrlTemplate, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: ProductUrlTemplate.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<ProductUrlTemplate, DateTime> updatedAt =
      ZorphyField<ProductUrlTemplate, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: ProductUrlTemplate.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<ProductUrlTemplate, ChannelConfig?> channelConfig =
      ZorphyField<ProductUrlTemplate, ChannelConfig?>(
        name: 'channelConfig',
        jsonKey: 'channelConfig',
        pointer: ProductUrlTemplate.channelConfigPointer,
        get: _getChannelConfig,
        set: _setChannelConfig,
      );

  static const ZorphyField<ProductUrlTemplate, String?> skuRegex =
      ZorphyField<ProductUrlTemplate, String?>(
        name: 'skuRegex',
        jsonKey: 'skuRegex',
        pointer: ProductUrlTemplate.skuRegexPointer,
        get: _getSkuRegex,
        set: _setSkuRegex,
      );

  static const ZorphyField<ProductUrlTemplate, String?> slugRegex =
      ZorphyField<ProductUrlTemplate, String?>(
        name: 'slugRegex',
        jsonKey: 'slugRegex',
        pointer: ProductUrlTemplate.slugRegexPointer,
        get: _getSlugRegex,
        set: _setSlugRegex,
      );

  static const ZorphyField<ProductUrlTemplate, String?> productIdRegex =
      ZorphyField<ProductUrlTemplate, String?>(
        name: 'productIdRegex',
        jsonKey: 'productIdRegex',
        pointer: ProductUrlTemplate.productIdRegexPointer,
        get: _getProductIdRegex,
        set: _setProductIdRegex,
      );

  static const ZorphyField<ProductUrlTemplate, String?> identifierRegex =
      ZorphyField<ProductUrlTemplate, String?>(
        name: 'identifierRegex',
        jsonKey: 'identifierRegex',
        pointer: ProductUrlTemplate.identifierRegexPointer,
        get: _getIdentifierRegex,
        set: _setIdentifierRegex,
      );

  static const ZorphyField<ProductUrlTemplate, String?> categorySlugRegex =
      ZorphyField<ProductUrlTemplate, String?>(
        name: 'categorySlugRegex',
        jsonKey: 'categorySlugRegex',
        pointer: ProductUrlTemplate.categorySlugRegexPointer,
        get: _getCategorySlugRegex,
        set: _setCategorySlugRegex,
      );

  static final List<ZorphyField<ProductUrlTemplate, Object?>> all =
      List.unmodifiable([
        id.asObject,
        type.asObject,
        className.asObject,
        endpoints.asObject,
        metadata.asObject,
        channels.asObject,
        createdAt.asObject,
        updatedAt.asObject,
        channelConfig.asObject,
        skuRegex.asObject,
        slugRegex.asObject,
        productIdRegex.asObject,
        identifierRegex.asObject,
        categorySlugRegex.asObject,
      ]);

  static String _getId(ProductUrlTemplate root) => root.id;

  static ProductUrlTemplate _setId(ProductUrlTemplate root, String value) =>
      root.copyWith(id: value);

  static String _getType(ProductUrlTemplate root) => root.type;

  static ProductUrlTemplate _setType(ProductUrlTemplate root, String value) =>
      root.copyWith(type: value);

  static String _getClassName(ProductUrlTemplate root) => root.className;

  static ProductUrlTemplate _setClassName(
    ProductUrlTemplate root,
    String value,
  ) => root.copyWith(className: value);

  static List<UrlEndpoint> _getEndpoints(ProductUrlTemplate root) =>
      root.endpoints;

  static ProductUrlTemplate _setEndpoints(
    ProductUrlTemplate root,
    List<UrlEndpoint> value,
  ) => root.copyWith(endpoints: value);

  static Object? _getMetadata(ProductUrlTemplate root) => root.metadata;

  static ProductUrlTemplate _setMetadata(
    ProductUrlTemplate root,
    Object? value,
  ) => root.copyWith(metadata: value);

  static List<Channel> _getChannels(ProductUrlTemplate root) => root.channels;

  static ProductUrlTemplate _setChannels(
    ProductUrlTemplate root,
    List<Channel> value,
  ) => root.copyWith(channels: value);

  static DateTime _getCreatedAt(ProductUrlTemplate root) => root.createdAt;

  static ProductUrlTemplate _setCreatedAt(
    ProductUrlTemplate root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(ProductUrlTemplate root) => root.updatedAt;

  static ProductUrlTemplate _setUpdatedAt(
    ProductUrlTemplate root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);

  static ChannelConfig? _getChannelConfig(ProductUrlTemplate root) =>
      root.channelConfig;

  static ProductUrlTemplate _setChannelConfig(
    ProductUrlTemplate root,
    ChannelConfig? value,
  ) => root.copyWith(channelConfig: value);

  static String? _getSkuRegex(ProductUrlTemplate root) => root.skuRegex;

  static ProductUrlTemplate _setSkuRegex(
    ProductUrlTemplate root,
    String? value,
  ) => root.copyWith(skuRegex: value);

  static String? _getSlugRegex(ProductUrlTemplate root) => root.slugRegex;

  static ProductUrlTemplate _setSlugRegex(
    ProductUrlTemplate root,
    String? value,
  ) => root.copyWith(slugRegex: value);

  static String? _getProductIdRegex(ProductUrlTemplate root) =>
      root.productIdRegex;

  static ProductUrlTemplate _setProductIdRegex(
    ProductUrlTemplate root,
    String? value,
  ) => root.copyWith(productIdRegex: value);

  static String? _getIdentifierRegex(ProductUrlTemplate root) =>
      root.identifierRegex;

  static ProductUrlTemplate _setIdentifierRegex(
    ProductUrlTemplate root,
    String? value,
  ) => root.copyWith(identifierRegex: value);

  static String? _getCategorySlugRegex(ProductUrlTemplate root) =>
      root.categorySlugRegex;

  static ProductUrlTemplate _setCategorySlugRegex(
    ProductUrlTemplate root,
    String? value,
  ) => root.copyWith(categorySlugRegex: value);
}

/// The reflection-free descriptor for [ProductUrlTemplate] (issue #251).
final class _ProductUrlTemplateDescriptor
    implements
        ZorphySingleKeyDescriptor<ProductUrlTemplate>,
        ZorphyPatchWireDecodable<ProductUrlTemplate>,
        ZorphyKeyMapDigestible<ProductUrlTemplate>,
        ZorphySingleKeyDigestible<ProductUrlTemplate> {
  const _ProductUrlTemplateDescriptor._();

  static final List<ZorphyDescriptorField<ProductUrlTemplate, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ProductUrlTemplate, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<ProductUrlTemplate, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as String),
    )),
    (ZorphyDescriptorField<ProductUrlTemplate, Object?>(
      'className',
      (entity) => entity.className,
      (entity, value) => entity.copyWith(className: value as String),
    )),
    (ZorphyDescriptorField<ProductUrlTemplate, Object?>(
      'endpoints',
      (entity) => entity.endpoints,
      (entity, value) => entity.copyWith(endpoints: value as List<UrlEndpoint>),
    )),
    (ZorphyDescriptorField<ProductUrlTemplate, Object?>(
      'metadata',
      (entity) => entity.metadata,
      (entity, value) => entity.copyWith(metadata: value),
    )),
    (ZorphyDescriptorField<ProductUrlTemplate, Object?>(
      'channels',
      (entity) => entity.channels,
      (entity, value) => entity.copyWith(channels: value as List<Channel>),
    )),
    (ZorphyDescriptorField<ProductUrlTemplate, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<ProductUrlTemplate, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<ProductUrlTemplate, Object?>(
      'channelConfig',
      (entity) => entity.channelConfig,
      (entity, value) =>
          entity.copyWith(channelConfig: value as ChannelConfig?),
    )),
    (ZorphyDescriptorField<ProductUrlTemplate, Object?>(
      'skuRegex',
      (entity) => entity.skuRegex,
      (entity, value) => entity.copyWith(skuRegex: value as String?),
    )),
    (ZorphyDescriptorField<ProductUrlTemplate, Object?>(
      'slugRegex',
      (entity) => entity.slugRegex,
      (entity, value) => entity.copyWith(slugRegex: value as String?),
    )),
    (ZorphyDescriptorField<ProductUrlTemplate, Object?>(
      'productIdRegex',
      (entity) => entity.productIdRegex,
      (entity, value) => entity.copyWith(productIdRegex: value as String?),
    )),
    (ZorphyDescriptorField<ProductUrlTemplate, Object?>(
      'identifierRegex',
      (entity) => entity.identifierRegex,
      (entity, value) => entity.copyWith(identifierRegex: value as String?),
    )),
    (ZorphyDescriptorField<ProductUrlTemplate, Object?>(
      'categorySlugRegex',
      (entity) => entity.categorySlugRegex,
      (entity, value) => entity.copyWith(categorySlugRegex: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ProductUrlTemplate.idPointer,
    ProductUrlTemplate.typePointer,
    ProductUrlTemplate.classNamePointer,
    ProductUrlTemplate.endpointsPointer,
    ProductUrlTemplate.metadataPointer,
    ProductUrlTemplate.channelsPointer,
    ProductUrlTemplate.createdAtPointer,
    ProductUrlTemplate.updatedAtPointer,
    ProductUrlTemplate.channelConfigPointer,
    ProductUrlTemplate.skuRegexPointer,
    ProductUrlTemplate.slugRegexPointer,
    ProductUrlTemplate.productIdRegexPointer,
    ProductUrlTemplate.identifierRegexPointer,
    ProductUrlTemplate.categorySlugRegexPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ProductUrlTemplate.idPointer,
    ProductUrlTemplate.typePointer,
    '/_className_',
    ProductUrlTemplate.endpointsPointer,
    ProductUrlTemplate.metadataPointer,
    ProductUrlTemplate.channelsPointer,
    ProductUrlTemplate.createdAtPointer,
    ProductUrlTemplate.updatedAtPointer,
    ProductUrlTemplate.channelConfigPointer,
    ProductUrlTemplate.skuRegexPointer,
    ProductUrlTemplate.slugRegexPointer,
    ProductUrlTemplate.productIdRegexPointer,
    ProductUrlTemplate.identifierRegexPointer,
    ProductUrlTemplate.categorySlugRegexPointer,
  ];

  String get typeName {
    return 'ProductUrlTemplate';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<ProductUrlTemplate, Object?>>
  get principalKeyFields {
    return [
      ZorphyDescriptorField<ProductUrlTemplate, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<ProductUrlTemplate, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(ProductUrlTemplate entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(ProductUrlTemplate entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'ProductUrlTemplate',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(ProductUrlTemplate entity) {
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

  Object? keyComponent(ProductUrlTemplate entity, String field) {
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
          path: ProductUrlTemplate.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'ProductUrlTemplate',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<ProductUrlTemplate, Object?>> get fields {
    return [
      ZorphyDescriptorField<ProductUrlTemplate, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<ProductUrlTemplate, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      ZorphyDescriptorField<ProductUrlTemplate, Object?>(
        'className',
        (entity) => entity.className,
        (entity, value) => entity.copyWith(className: value as String),
      ),
      ZorphyDescriptorField<ProductUrlTemplate, Object?>(
        'endpoints',
        (entity) => entity.endpoints,
        (entity, value) =>
            entity.copyWith(endpoints: value as List<UrlEndpoint>),
      ),
      ZorphyDescriptorField<ProductUrlTemplate, Object?>(
        'metadata',
        (entity) => entity.metadata,
        (entity, value) => entity.copyWith(metadata: value),
      ),
      ZorphyDescriptorField<ProductUrlTemplate, Object?>(
        'channels',
        (entity) => entity.channels,
        (entity, value) => entity.copyWith(channels: value as List<Channel>),
      ),
      ZorphyDescriptorField<ProductUrlTemplate, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<ProductUrlTemplate, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<ProductUrlTemplate, Object?>(
        'channelConfig',
        (entity) => entity.channelConfig,
        (entity, value) =>
            entity.copyWith(channelConfig: value as ChannelConfig?),
      ),
      ZorphyDescriptorField<ProductUrlTemplate, Object?>(
        'skuRegex',
        (entity) => entity.skuRegex,
        (entity, value) => entity.copyWith(skuRegex: value as String?),
      ),
      ZorphyDescriptorField<ProductUrlTemplate, Object?>(
        'slugRegex',
        (entity) => entity.slugRegex,
        (entity, value) => entity.copyWith(slugRegex: value as String?),
      ),
      ZorphyDescriptorField<ProductUrlTemplate, Object?>(
        'productIdRegex',
        (entity) => entity.productIdRegex,
        (entity, value) => entity.copyWith(productIdRegex: value as String?),
      ),
      ZorphyDescriptorField<ProductUrlTemplate, Object?>(
        'identifierRegex',
        (entity) => entity.identifierRegex,
        (entity, value) => entity.copyWith(identifierRegex: value as String?),
      ),
      ZorphyDescriptorField<ProductUrlTemplate, Object?>(
        'categorySlugRegex',
        (entity) => entity.categorySlugRegex,
        (entity, value) => entity.copyWith(categorySlugRegex: value as String?),
      ),
    ];
  }

  List<ZorphyIndex<ProductUrlTemplate>> get indexes {
    return const <ZorphyIndex<ProductUrlTemplate>>[];
  }

  ZorphyPatch<ProductUrlTemplate> diff(
    ProductUrlTemplate previous,
    ProductUrlTemplate next,
  ) {
    return ProductUrlTemplatePatch.diff(previous, next);
  }

  ProductUrlTemplate applyPatch(
    ProductUrlTemplate entity,
    ZorphyPatch<ProductUrlTemplate> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(ProductUrlTemplate entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ProductUrlTemplate> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ProductUrlTemplate.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<ProductUrlTemplate>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ProductUrlTemplatePatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<ProductUrlTemplate>>>(
          (value) => BoundaryOk<ZorphyPatch<ProductUrlTemplate>>(value),
          (error) => BoundaryErr<ZorphyPatch<ProductUrlTemplate>>(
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

  Object principalKeyOf(ProductUrlTemplate entity) {
    return entity.id;
  }

  ZorphyDescriptorField<ProductUrlTemplate, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<ProductUrlTemplate> a,
    ZorphyPatch<ProductUrlTemplate> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<ProductUrlTemplate> composePatches(
    ZorphyPatch<ProductUrlTemplate> base,
    ZorphyPatch<ProductUrlTemplate> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<ProductUrlTemplate, Object?>?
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
