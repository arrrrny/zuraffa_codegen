// dart format width=80
part of 'channel_config.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ChannelConfig
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  ChannelConfig.fromTrusted({
    required this.id,
    this.categoryConfigId,
    required this.website,
    required this.websiteDomain,
    this.channelListingWebsiteId,
    this.displayName,
    required this.priority,
    required this.isCore,
    required this.isEnabled,
    List<String>? inAppLinkDomains,
    this.logoUrl,
    this.metadata,
    required List<UrlTemplate> urlTemplates,
    this.slug,
    this.countryCode,
    required List<Channel> channels,
  }) : inAppLinkDomains = inAppLinkDomains == null
           ? null
           : List<String>.unmodifiable(inAppLinkDomains),
       urlTemplates = List<UrlTemplate>.unmodifiable(urlTemplates),
       channels = List<Channel>.unmodifiable(channels);

  final String id;

  final String? categoryConfigId;

  final String website;

  final String websiteDomain;

  final String? channelListingWebsiteId;

  final String? displayName;

  final int priority;

  final bool isCore;

  final bool isEnabled;

  final List<String>? inAppLinkDomains;

  final String? logoUrl;

  final Object? metadata;

  final List<UrlTemplate> urlTemplates;

  final String? slug;

  final String? countryCode;

  final List<Channel> channels;

  static const ChannelConfigLenses lenses = ChannelConfigLenses();

  static const ZorphySingleKeyDescriptor<ChannelConfig> descriptor =
      _ChannelConfigDescriptor._();

  static const String idPointer = '/id';

  static const String categoryConfigIdPointer = '/categoryConfigId';

  static const String websitePointer = '/website';

  static const String websiteDomainPointer = '/websiteDomain';

  static const String channelListingWebsiteIdPointer =
      '/channelListingWebsiteId';

  static const String displayNamePointer = '/displayName';

  static const String priorityPointer = '/priority';

  static const String isCorePointer = '/isCore';

  static const String isEnabledPointer = '/isEnabled';

  static const String inAppLinkDomainsPointer = '/inAppLinkDomains';

  static const String logoUrlPointer = '/logoUrl';

  static const String metadataPointer = '/metadata';

  static const String urlTemplatesPointer = '/urlTemplates';

  static const String slugPointer = '/slug';

  static const String countryCodePointer = '/countryCode';

  static const String channelsPointer = '/channels';

  ChannelConfigCopyWith get copyWith => _ChannelConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChannelConfig &&
        this.id == other.id &&
        this.categoryConfigId == other.categoryConfigId &&
        this.website == other.website &&
        this.websiteDomain == other.websiteDomain &&
        this.channelListingWebsiteId == other.channelListingWebsiteId &&
        this.displayName == other.displayName &&
        this.priority == other.priority &&
        this.isCore == other.isCore &&
        this.isEnabled == other.isEnabled &&
        ZorphyCollections.equals(
          this.inAppLinkDomains,
          other.inAppLinkDomains,
        ) &&
        this.logoUrl == other.logoUrl &&
        this.metadata == other.metadata &&
        ZorphyCollections.equals(this.urlTemplates, other.urlTemplates) &&
        this.slug == other.slug &&
        this.countryCode == other.countryCode &&
        ZorphyCollections.equals(this.channels, other.channels);
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    categoryConfigId,
    website,
    websiteDomain,
    channelListingWebsiteId,
    displayName,
    priority,
    isCore,
    isEnabled,
    ZorphyCollections.hash(inAppLinkDomains),
    logoUrl,
    metadata,
    ZorphyCollections.hash(urlTemplates),
    slug,
    countryCode,
    ZorphyCollections.hash(channels),
  ]);

  @override
  String toString() =>
      'ChannelConfig(id: ${id}, categoryConfigId: ${categoryConfigId}, website: ${website}, websiteDomain: ${websiteDomain}, channelListingWebsiteId: ${channelListingWebsiteId}, displayName: ${displayName}, priority: ${priority}, isCore: ${isCore}, isEnabled: ${isEnabled}, inAppLinkDomains: ${inAppLinkDomains}, logoUrl: ${logoUrl}, metadata: ${metadata}, urlTemplates: ${urlTemplates}, slug: ${slug}, countryCode: ${countryCode}, channels: ${channels})';

  String get principalKey => id;

  static ZorphyBoundaryResult<ChannelConfig> fromWire(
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
      return BoundaryErr<ChannelConfig>(
        targetType: 'ChannelConfig',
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
          'categoryConfigId',
          'website',
          'websiteDomain',
          'channelListingWebsiteId',
          'displayName',
          'priority',
          'isCore',
          'isEnabled',
          'inAppLinkDomains',
          'logoUrl',
          'metadata',
          'urlTemplates',
          'slug',
          'countryCode',
          'channels',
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
    final Object? raw_categoryConfigId = rawMap['categoryConfigId'];
    String? _categoryConfigId;
    if (raw_categoryConfigId != null) {
      _categoryConfigId = _boundaryAs<String>(
        raw_categoryConfigId,
        categoryConfigIdPointer,
        violations,
      );
    }
    final Object? raw_website = rawMap['website'];
    final String? _website = _boundaryAs<String>(
      raw_website,
      websitePointer,
      violations,
    );
    final Object? raw_websiteDomain = rawMap['websiteDomain'];
    final String? _websiteDomain = _boundaryAs<String>(
      raw_websiteDomain,
      websiteDomainPointer,
      violations,
    );
    final Object? raw_channelListingWebsiteId =
        rawMap['channelListingWebsiteId'];
    String? _channelListingWebsiteId;
    if (raw_channelListingWebsiteId != null) {
      _channelListingWebsiteId = _boundaryAs<String>(
        raw_channelListingWebsiteId,
        channelListingWebsiteIdPointer,
        violations,
      );
    }
    final Object? raw_displayName = rawMap['displayName'];
    String? _displayName;
    if (raw_displayName != null) {
      _displayName = _boundaryAs<String>(
        raw_displayName,
        displayNamePointer,
        violations,
      );
    }
    final Object? raw_priority = rawMap['priority'];
    final int? _priority = _boundaryAs<int>(
      raw_priority,
      priorityPointer,
      violations,
    );
    final Object? raw_isCore = rawMap['isCore'];
    final bool? _isCore = _boundaryAs<bool>(
      raw_isCore,
      isCorePointer,
      violations,
    );
    final Object? raw_isEnabled = rawMap['isEnabled'];
    final bool? _isEnabled = _boundaryAs<bool>(
      raw_isEnabled,
      isEnabledPointer,
      violations,
    );
    final Object? raw_inAppLinkDomains = rawMap['inAppLinkDomains'];
    List<String>? _inAppLinkDomains;
    if (raw_inAppLinkDomains != null) {
      final list_inAppLinkDomains = _boundaryList(
        raw_inAppLinkDomains,
        inAppLinkDomainsPointer,
        violations,
      );
      if (list_inAppLinkDomains != null) {
        final decoded_inAppLinkDomains = <String>[];
        for (var i = 0; i < list_inAppLinkDomains.length; i++) {
          final path_inAppLinkDomains = inAppLinkDomainsPointer + '[$i]';
          final element_inAppLinkDomains = _boundaryAs<String>(
            list_inAppLinkDomains[i],
            path_inAppLinkDomains,
            violations,
          );
          if (element_inAppLinkDomains != null) {
            decoded_inAppLinkDomains.add(element_inAppLinkDomains);
          }
        }
        _inAppLinkDomains = decoded_inAppLinkDomains;
      }
    }
    final Object? raw_logoUrl = rawMap['logoUrl'];
    String? _logoUrl;
    if (raw_logoUrl != null) {
      _logoUrl = _boundaryAs<String>(raw_logoUrl, logoUrlPointer, violations);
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
    final Object? raw_urlTemplates = rawMap['urlTemplates'];
    List<UrlTemplate>? _urlTemplates;
    final list_urlTemplates = _boundaryList(
      raw_urlTemplates,
      urlTemplatesPointer,
      violations,
    );
    if (list_urlTemplates != null) {
      final decoded_urlTemplates = <UrlTemplate>[];
      for (var i = 0; i < list_urlTemplates.length; i++) {
        final path_urlTemplates = urlTemplatesPointer + '[$i]';
        final element_urlTemplates = _boundaryObject(
          list_urlTemplates[i],
          path_urlTemplates,
          violations,
        );
        if (element_urlTemplates != null) {
          UrlTemplate.fromWire(
            element_urlTemplates,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_urlTemplates.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_urlTemplates),
            ),
          );
        }
      }
      _urlTemplates = decoded_urlTemplates;
    }
    final Object? raw_slug = rawMap['slug'];
    String? _slug;
    if (raw_slug != null) {
      _slug = _boundaryAs<String>(raw_slug, slugPointer, violations);
    }
    final Object? raw_countryCode = rawMap['countryCode'];
    String? _countryCode;
    if (raw_countryCode != null) {
      _countryCode = _boundaryAs<String>(
        raw_countryCode,
        countryCodePointer,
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
    if (violations.isNotEmpty) {
      return BoundaryErr<ChannelConfig>(
        targetType: 'ChannelConfig',
        violations: violations,
      );
    }
    return BoundaryOk<ChannelConfig>(
      ChannelConfig.fromTrusted(
        id: _id!,
        categoryConfigId: _categoryConfigId,
        website: _website!,
        websiteDomain: _websiteDomain!,
        channelListingWebsiteId: _channelListingWebsiteId,
        displayName: _displayName,
        priority: _priority!,
        isCore: _isCore!,
        isEnabled: _isEnabled!,
        inAppLinkDomains: _inAppLinkDomains,
        logoUrl: _logoUrl,
        metadata: _metadata,
        urlTemplates: _urlTemplates!,
        slug: _slug,
        countryCode: _countryCode,
        channels: _channels!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ChannelConfig',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    final _categoryConfigId = this.categoryConfigId;
    if (_categoryConfigId != null) {
      map['categoryConfigId'] = _categoryConfigId;
    }
    map['website'] = this.website;
    map['websiteDomain'] = this.websiteDomain;
    final _channelListingWebsiteId = this.channelListingWebsiteId;
    if (_channelListingWebsiteId != null) {
      map['channelListingWebsiteId'] = _channelListingWebsiteId;
    }
    final _displayName = this.displayName;
    if (_displayName != null) {
      map['displayName'] = _displayName;
    }
    map['priority'] = this.priority;
    map['isCore'] = this.isCore;
    map['isEnabled'] = this.isEnabled;
    final _inAppLinkDomains = this.inAppLinkDomains;
    if (_inAppLinkDomains != null) {
      map['inAppLinkDomains'] = _inAppLinkDomains;
    }
    final _logoUrl = this.logoUrl;
    if (_logoUrl != null) {
      map['logoUrl'] = _logoUrl;
    }
    final _metadata = this.metadata;
    if (_metadata != null) {
      map['metadata'] = _metadata;
    }
    map['urlTemplates'] = this.urlTemplates
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _slug = this.slug;
    if (_slug != null) {
      map['slug'] = _slug;
    }
    final _countryCode = this.countryCode;
    if (_countryCode != null) {
      map['countryCode'] = _countryCode;
    }
    map['channels'] = this.channels
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<ChannelConfig> fromJson(
    Map<String, dynamic> json,
  ) {
    return ChannelConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ChannelConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ChannelConfig, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<ChannelConfig, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      categoryConfigIdPointer => ZorphyLens<ChannelConfig, Object?>(
        path: categoryConfigIdPointer,
        get: (root) => root.categoryConfigId,
        set: (root, value) => root.copyWith(categoryConfigId: value as String?),
      ),
      websitePointer => ZorphyLens<ChannelConfig, Object?>(
        path: websitePointer,
        get: (root) => root.website,
        set: (root, value) => root.copyWith(website: value as String),
      ),
      websiteDomainPointer => ZorphyLens<ChannelConfig, Object?>(
        path: websiteDomainPointer,
        get: (root) => root.websiteDomain,
        set: (root, value) => root.copyWith(websiteDomain: value as String),
      ),
      channelListingWebsiteIdPointer => ZorphyLens<ChannelConfig, Object?>(
        path: channelListingWebsiteIdPointer,
        get: (root) => root.channelListingWebsiteId,
        set: (root, value) =>
            root.copyWith(channelListingWebsiteId: value as String?),
      ),
      displayNamePointer => ZorphyLens<ChannelConfig, Object?>(
        path: displayNamePointer,
        get: (root) => root.displayName,
        set: (root, value) => root.copyWith(displayName: value as String?),
      ),
      priorityPointer => ZorphyLens<ChannelConfig, Object?>(
        path: priorityPointer,
        get: (root) => root.priority,
        set: (root, value) => root.copyWith(priority: value as int),
      ),
      isCorePointer => ZorphyLens<ChannelConfig, Object?>(
        path: isCorePointer,
        get: (root) => root.isCore,
        set: (root, value) => root.copyWith(isCore: value as bool),
      ),
      isEnabledPointer => ZorphyLens<ChannelConfig, Object?>(
        path: isEnabledPointer,
        get: (root) => root.isEnabled,
        set: (root, value) => root.copyWith(isEnabled: value as bool),
      ),
      inAppLinkDomainsPointer => ZorphyLens<ChannelConfig, Object?>(
        path: inAppLinkDomainsPointer,
        get: (root) => root.inAppLinkDomains,
        set: (root, value) =>
            root.copyWith(inAppLinkDomains: value as List<String>?),
      ),
      logoUrlPointer => ZorphyLens<ChannelConfig, Object?>(
        path: logoUrlPointer,
        get: (root) => root.logoUrl,
        set: (root, value) => root.copyWith(logoUrl: value as String?),
      ),
      metadataPointer => ZorphyLens<ChannelConfig, Object?>(
        path: metadataPointer,
        get: (root) => root.metadata,
        set: (root, value) => root.copyWith(metadata: value),
      ),
      urlTemplatesPointer => ZorphyLens<ChannelConfig, Object?>(
        path: urlTemplatesPointer,
        get: (root) => root.urlTemplates,
        set: (root, value) =>
            root.copyWith(urlTemplates: value as List<UrlTemplate>),
      ),
      slugPointer => ZorphyLens<ChannelConfig, Object?>(
        path: slugPointer,
        get: (root) => root.slug,
        set: (root, value) => root.copyWith(slug: value as String?),
      ),
      countryCodePointer => ZorphyLens<ChannelConfig, Object?>(
        path: countryCodePointer,
        get: (root) => root.countryCode,
        set: (root, value) => root.copyWith(countryCode: value as String?),
      ),
      channelsPointer => ZorphyLens<ChannelConfig, Object?>(
        path: channelsPointer,
        get: (root) => root.channels,
        set: (root, value) => root.copyWith(channels: value as List<Channel>),
      ),
      _ => null,
    };
  }
}

abstract interface class ChannelConfigCopyWith {
  ChannelConfig call({
    String? id,
    Object? categoryConfigId = _sentinel,
    String? website,
    String? websiteDomain,
    Object? channelListingWebsiteId = _sentinel,
    Object? displayName = _sentinel,
    int? priority,
    bool? isCore,
    bool? isEnabled,
    Object? inAppLinkDomains = _sentinel,
    Object? logoUrl = _sentinel,
    Object? metadata = _sentinel,
    List<UrlTemplate>? urlTemplates,
    Object? slug = _sentinel,
    Object? countryCode = _sentinel,
    List<Channel>? channels,
  });
}

final class _ChannelConfigCopyWith implements ChannelConfigCopyWith {
  const _ChannelConfigCopyWith(this._value);

  final ChannelConfig _value;

  @override
  ChannelConfig call({
    Object? id,
    Object? categoryConfigId = _sentinel,
    Object? website,
    Object? websiteDomain,
    Object? channelListingWebsiteId = _sentinel,
    Object? displayName = _sentinel,
    Object? priority,
    Object? isCore,
    Object? isEnabled,
    Object? inAppLinkDomains = _sentinel,
    Object? logoUrl = _sentinel,
    Object? metadata = _sentinel,
    Object? urlTemplates,
    Object? slug = _sentinel,
    Object? countryCode = _sentinel,
    Object? channels,
  }) {
    _value;
    return ChannelConfig.fromTrusted(
      id: id == null ? _value.id : id as String,
      categoryConfigId: _zorphyCopyWithIdentical(categoryConfigId, _sentinel)
          ? _value.categoryConfigId
          : categoryConfigId as String?,
      website: website == null ? _value.website : website as String,
      websiteDomain: websiteDomain == null
          ? _value.websiteDomain
          : websiteDomain as String,
      channelListingWebsiteId:
          _zorphyCopyWithIdentical(channelListingWebsiteId, _sentinel)
          ? _value.channelListingWebsiteId
          : channelListingWebsiteId as String?,
      displayName: _zorphyCopyWithIdentical(displayName, _sentinel)
          ? _value.displayName
          : displayName as String?,
      priority: priority == null ? _value.priority : priority as int,
      isCore: isCore == null ? _value.isCore : isCore as bool,
      isEnabled: isEnabled == null ? _value.isEnabled : isEnabled as bool,
      inAppLinkDomains: _zorphyCopyWithIdentical(inAppLinkDomains, _sentinel)
          ? _value.inAppLinkDomains
          : inAppLinkDomains as List<String>?,
      logoUrl: _zorphyCopyWithIdentical(logoUrl, _sentinel)
          ? _value.logoUrl
          : logoUrl as String?,
      metadata: _zorphyCopyWithIdentical(metadata, _sentinel)
          ? _value.metadata
          : metadata,
      urlTemplates: urlTemplates == null
          ? _value.urlTemplates
          : urlTemplates as List<UrlTemplate>,
      slug: _zorphyCopyWithIdentical(slug, _sentinel)
          ? _value.slug
          : slug as String?,
      countryCode: _zorphyCopyWithIdentical(countryCode, _sentinel)
          ? _value.countryCode
          : countryCode as String?,
      channels: channels == null ? _value.channels : channels as List<Channel>,
    );
  }
}

final class ChannelConfigPatch implements ZorphyPatch<ChannelConfig> {
  ChannelConfigPatch({
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String?> categoryConfigId = const PatchValue.unchanged(),
    PatchValue<String> website = const PatchValue.unchanged(),
    PatchValue<String> websiteDomain = const PatchValue.unchanged(),
    PatchValue<String?> channelListingWebsiteId = const PatchValue.unchanged(),
    PatchValue<String?> displayName = const PatchValue.unchanged(),
    PatchValue<int> priority = const PatchValue.unchanged(),
    PatchValue<bool> isCore = const PatchValue.unchanged(),
    PatchValue<bool> isEnabled = const PatchValue.unchanged(),
    PatchValue<List<String>?> inAppLinkDomains = const PatchValue.unchanged(),
    PatchValue<String?> logoUrl = const PatchValue.unchanged(),
    PatchValue<Object?> metadata = const PatchValue.unchanged(),
    PatchValue<List<UrlTemplate>> urlTemplates = const PatchValue.unchanged(),
    PatchValue<String?> slug = const PatchValue.unchanged(),
    PatchValue<String?> countryCode = const PatchValue.unchanged(),
    PatchValue<List<Channel>> channels = const PatchValue.unchanged(),
  }) : id = id,
       categoryConfigId = categoryConfigId,
       website = website,
       websiteDomain = websiteDomain,
       channelListingWebsiteId = channelListingWebsiteId,
       displayName = displayName,
       priority = priority,
       isCore = isCore,
       isEnabled = isEnabled,
       inAppLinkDomains = inAppLinkDomains,
       logoUrl = logoUrl,
       metadata = metadata,
       urlTemplates = urlTemplates,
       slug = slug,
       countryCode = countryCode,
       channels = channels;

  final PatchValue<String> id;

  final PatchValue<String?> categoryConfigId;

  final PatchValue<String> website;

  final PatchValue<String> websiteDomain;

  final PatchValue<String?> channelListingWebsiteId;

  final PatchValue<String?> displayName;

  final PatchValue<int> priority;

  final PatchValue<bool> isCore;

  final PatchValue<bool> isEnabled;

  final PatchValue<List<String>?> inAppLinkDomains;

  final PatchValue<String?> logoUrl;

  final PatchValue<Object?> metadata;

  final PatchValue<List<UrlTemplate>> urlTemplates;

  final PatchValue<String?> slug;

  final PatchValue<String?> countryCode;

  final PatchValue<List<Channel>> channels;

  ChannelConfigPatch withId(String value) {
    return ChannelConfigPatch(
      id: PatchValue.set(value),
      categoryConfigId: this.categoryConfigId,
      website: this.website,
      websiteDomain: this.websiteDomain,
      channelListingWebsiteId: this.channelListingWebsiteId,
      displayName: this.displayName,
      priority: this.priority,
      isCore: this.isCore,
      isEnabled: this.isEnabled,
      inAppLinkDomains: this.inAppLinkDomains,
      logoUrl: this.logoUrl,
      metadata: this.metadata,
      urlTemplates: this.urlTemplates,
      slug: this.slug,
      countryCode: this.countryCode,
      channels: this.channels,
    );
  }

  ChannelConfigPatch withCategoryConfigId(String? value) {
    return ChannelConfigPatch(
      id: this.id,
      categoryConfigId: PatchValue.set(value),
      website: this.website,
      websiteDomain: this.websiteDomain,
      channelListingWebsiteId: this.channelListingWebsiteId,
      displayName: this.displayName,
      priority: this.priority,
      isCore: this.isCore,
      isEnabled: this.isEnabled,
      inAppLinkDomains: this.inAppLinkDomains,
      logoUrl: this.logoUrl,
      metadata: this.metadata,
      urlTemplates: this.urlTemplates,
      slug: this.slug,
      countryCode: this.countryCode,
      channels: this.channels,
    );
  }

  ChannelConfigPatch withWebsite(String value) {
    return ChannelConfigPatch(
      id: this.id,
      categoryConfigId: this.categoryConfigId,
      website: PatchValue.set(value),
      websiteDomain: this.websiteDomain,
      channelListingWebsiteId: this.channelListingWebsiteId,
      displayName: this.displayName,
      priority: this.priority,
      isCore: this.isCore,
      isEnabled: this.isEnabled,
      inAppLinkDomains: this.inAppLinkDomains,
      logoUrl: this.logoUrl,
      metadata: this.metadata,
      urlTemplates: this.urlTemplates,
      slug: this.slug,
      countryCode: this.countryCode,
      channels: this.channels,
    );
  }

  ChannelConfigPatch withWebsiteDomain(String value) {
    return ChannelConfigPatch(
      id: this.id,
      categoryConfigId: this.categoryConfigId,
      website: this.website,
      websiteDomain: PatchValue.set(value),
      channelListingWebsiteId: this.channelListingWebsiteId,
      displayName: this.displayName,
      priority: this.priority,
      isCore: this.isCore,
      isEnabled: this.isEnabled,
      inAppLinkDomains: this.inAppLinkDomains,
      logoUrl: this.logoUrl,
      metadata: this.metadata,
      urlTemplates: this.urlTemplates,
      slug: this.slug,
      countryCode: this.countryCode,
      channels: this.channels,
    );
  }

  ChannelConfigPatch withChannelListingWebsiteId(String? value) {
    return ChannelConfigPatch(
      id: this.id,
      categoryConfigId: this.categoryConfigId,
      website: this.website,
      websiteDomain: this.websiteDomain,
      channelListingWebsiteId: PatchValue.set(value),
      displayName: this.displayName,
      priority: this.priority,
      isCore: this.isCore,
      isEnabled: this.isEnabled,
      inAppLinkDomains: this.inAppLinkDomains,
      logoUrl: this.logoUrl,
      metadata: this.metadata,
      urlTemplates: this.urlTemplates,
      slug: this.slug,
      countryCode: this.countryCode,
      channels: this.channels,
    );
  }

  ChannelConfigPatch withDisplayName(String? value) {
    return ChannelConfigPatch(
      id: this.id,
      categoryConfigId: this.categoryConfigId,
      website: this.website,
      websiteDomain: this.websiteDomain,
      channelListingWebsiteId: this.channelListingWebsiteId,
      displayName: PatchValue.set(value),
      priority: this.priority,
      isCore: this.isCore,
      isEnabled: this.isEnabled,
      inAppLinkDomains: this.inAppLinkDomains,
      logoUrl: this.logoUrl,
      metadata: this.metadata,
      urlTemplates: this.urlTemplates,
      slug: this.slug,
      countryCode: this.countryCode,
      channels: this.channels,
    );
  }

  ChannelConfigPatch withPriority(int value) {
    return ChannelConfigPatch(
      id: this.id,
      categoryConfigId: this.categoryConfigId,
      website: this.website,
      websiteDomain: this.websiteDomain,
      channelListingWebsiteId: this.channelListingWebsiteId,
      displayName: this.displayName,
      priority: PatchValue.set(value),
      isCore: this.isCore,
      isEnabled: this.isEnabled,
      inAppLinkDomains: this.inAppLinkDomains,
      logoUrl: this.logoUrl,
      metadata: this.metadata,
      urlTemplates: this.urlTemplates,
      slug: this.slug,
      countryCode: this.countryCode,
      channels: this.channels,
    );
  }

  ChannelConfigPatch withIsCore(bool value) {
    return ChannelConfigPatch(
      id: this.id,
      categoryConfigId: this.categoryConfigId,
      website: this.website,
      websiteDomain: this.websiteDomain,
      channelListingWebsiteId: this.channelListingWebsiteId,
      displayName: this.displayName,
      priority: this.priority,
      isCore: PatchValue.set(value),
      isEnabled: this.isEnabled,
      inAppLinkDomains: this.inAppLinkDomains,
      logoUrl: this.logoUrl,
      metadata: this.metadata,
      urlTemplates: this.urlTemplates,
      slug: this.slug,
      countryCode: this.countryCode,
      channels: this.channels,
    );
  }

  ChannelConfigPatch withIsEnabled(bool value) {
    return ChannelConfigPatch(
      id: this.id,
      categoryConfigId: this.categoryConfigId,
      website: this.website,
      websiteDomain: this.websiteDomain,
      channelListingWebsiteId: this.channelListingWebsiteId,
      displayName: this.displayName,
      priority: this.priority,
      isCore: this.isCore,
      isEnabled: PatchValue.set(value),
      inAppLinkDomains: this.inAppLinkDomains,
      logoUrl: this.logoUrl,
      metadata: this.metadata,
      urlTemplates: this.urlTemplates,
      slug: this.slug,
      countryCode: this.countryCode,
      channels: this.channels,
    );
  }

  ChannelConfigPatch withInAppLinkDomains(List<String>? value) {
    return ChannelConfigPatch(
      id: this.id,
      categoryConfigId: this.categoryConfigId,
      website: this.website,
      websiteDomain: this.websiteDomain,
      channelListingWebsiteId: this.channelListingWebsiteId,
      displayName: this.displayName,
      priority: this.priority,
      isCore: this.isCore,
      isEnabled: this.isEnabled,
      inAppLinkDomains: PatchValue.set(value),
      logoUrl: this.logoUrl,
      metadata: this.metadata,
      urlTemplates: this.urlTemplates,
      slug: this.slug,
      countryCode: this.countryCode,
      channels: this.channels,
    );
  }

  ChannelConfigPatch withLogoUrl(String? value) {
    return ChannelConfigPatch(
      id: this.id,
      categoryConfigId: this.categoryConfigId,
      website: this.website,
      websiteDomain: this.websiteDomain,
      channelListingWebsiteId: this.channelListingWebsiteId,
      displayName: this.displayName,
      priority: this.priority,
      isCore: this.isCore,
      isEnabled: this.isEnabled,
      inAppLinkDomains: this.inAppLinkDomains,
      logoUrl: PatchValue.set(value),
      metadata: this.metadata,
      urlTemplates: this.urlTemplates,
      slug: this.slug,
      countryCode: this.countryCode,
      channels: this.channels,
    );
  }

  ChannelConfigPatch withMetadata(Object? value) {
    return ChannelConfigPatch(
      id: this.id,
      categoryConfigId: this.categoryConfigId,
      website: this.website,
      websiteDomain: this.websiteDomain,
      channelListingWebsiteId: this.channelListingWebsiteId,
      displayName: this.displayName,
      priority: this.priority,
      isCore: this.isCore,
      isEnabled: this.isEnabled,
      inAppLinkDomains: this.inAppLinkDomains,
      logoUrl: this.logoUrl,
      metadata: PatchValue.set(value),
      urlTemplates: this.urlTemplates,
      slug: this.slug,
      countryCode: this.countryCode,
      channels: this.channels,
    );
  }

  ChannelConfigPatch withUrlTemplates(List<UrlTemplate> value) {
    return ChannelConfigPatch(
      id: this.id,
      categoryConfigId: this.categoryConfigId,
      website: this.website,
      websiteDomain: this.websiteDomain,
      channelListingWebsiteId: this.channelListingWebsiteId,
      displayName: this.displayName,
      priority: this.priority,
      isCore: this.isCore,
      isEnabled: this.isEnabled,
      inAppLinkDomains: this.inAppLinkDomains,
      logoUrl: this.logoUrl,
      metadata: this.metadata,
      urlTemplates: PatchValue.set(value),
      slug: this.slug,
      countryCode: this.countryCode,
      channels: this.channels,
    );
  }

  ChannelConfigPatch withSlug(String? value) {
    return ChannelConfigPatch(
      id: this.id,
      categoryConfigId: this.categoryConfigId,
      website: this.website,
      websiteDomain: this.websiteDomain,
      channelListingWebsiteId: this.channelListingWebsiteId,
      displayName: this.displayName,
      priority: this.priority,
      isCore: this.isCore,
      isEnabled: this.isEnabled,
      inAppLinkDomains: this.inAppLinkDomains,
      logoUrl: this.logoUrl,
      metadata: this.metadata,
      urlTemplates: this.urlTemplates,
      slug: PatchValue.set(value),
      countryCode: this.countryCode,
      channels: this.channels,
    );
  }

  ChannelConfigPatch withCountryCode(String? value) {
    return ChannelConfigPatch(
      id: this.id,
      categoryConfigId: this.categoryConfigId,
      website: this.website,
      websiteDomain: this.websiteDomain,
      channelListingWebsiteId: this.channelListingWebsiteId,
      displayName: this.displayName,
      priority: this.priority,
      isCore: this.isCore,
      isEnabled: this.isEnabled,
      inAppLinkDomains: this.inAppLinkDomains,
      logoUrl: this.logoUrl,
      metadata: this.metadata,
      urlTemplates: this.urlTemplates,
      slug: this.slug,
      countryCode: PatchValue.set(value),
      channels: this.channels,
    );
  }

  ChannelConfigPatch withChannels(List<Channel> value) {
    return ChannelConfigPatch(
      id: this.id,
      categoryConfigId: this.categoryConfigId,
      website: this.website,
      websiteDomain: this.websiteDomain,
      channelListingWebsiteId: this.channelListingWebsiteId,
      displayName: this.displayName,
      priority: this.priority,
      isCore: this.isCore,
      isEnabled: this.isEnabled,
      inAppLinkDomains: this.inAppLinkDomains,
      logoUrl: this.logoUrl,
      metadata: this.metadata,
      urlTemplates: this.urlTemplates,
      slug: this.slug,
      countryCode: this.countryCode,
      channels: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return id.isUnchanged &&
        categoryConfigId.isUnchanged &&
        website.isUnchanged &&
        websiteDomain.isUnchanged &&
        channelListingWebsiteId.isUnchanged &&
        displayName.isUnchanged &&
        priority.isUnchanged &&
        isCore.isUnchanged &&
        isEnabled.isUnchanged &&
        inAppLinkDomains.isUnchanged &&
        logoUrl.isUnchanged &&
        metadata.isUnchanged &&
        urlTemplates.isUnchanged &&
        slug.isUnchanged &&
        countryCode.isUnchanged &&
        channels.isUnchanged;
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
            ? ChannelConfig.idPointer
            : '${ChannelConfig.idPointer}$pointer',
      );
    }
    for (final pointer in this.categoryConfigId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelConfig.categoryConfigIdPointer
            : '${ChannelConfig.categoryConfigIdPointer}$pointer',
      );
    }
    for (final pointer in this.website.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelConfig.websitePointer
            : '${ChannelConfig.websitePointer}$pointer',
      );
    }
    for (final pointer in this.websiteDomain.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelConfig.websiteDomainPointer
            : '${ChannelConfig.websiteDomainPointer}$pointer',
      );
    }
    for (final pointer in this.channelListingWebsiteId.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelConfig.channelListingWebsiteIdPointer
            : '${ChannelConfig.channelListingWebsiteIdPointer}$pointer',
      );
    }
    for (final pointer in this.displayName.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelConfig.displayNamePointer
            : '${ChannelConfig.displayNamePointer}$pointer',
      );
    }
    for (final pointer in this.priority.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelConfig.priorityPointer
            : '${ChannelConfig.priorityPointer}$pointer',
      );
    }
    for (final pointer in this.isCore.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelConfig.isCorePointer
            : '${ChannelConfig.isCorePointer}$pointer',
      );
    }
    for (final pointer in this.isEnabled.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelConfig.isEnabledPointer
            : '${ChannelConfig.isEnabledPointer}$pointer',
      );
    }
    for (final pointer in this.inAppLinkDomains.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelConfig.inAppLinkDomainsPointer
            : '${ChannelConfig.inAppLinkDomainsPointer}$pointer',
      );
    }
    for (final pointer in this.logoUrl.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelConfig.logoUrlPointer
            : '${ChannelConfig.logoUrlPointer}$pointer',
      );
    }
    for (final pointer in this.metadata.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelConfig.metadataPointer
            : '${ChannelConfig.metadataPointer}$pointer',
      );
    }
    for (final pointer in this.urlTemplates.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelConfig.urlTemplatesPointer
            : '${ChannelConfig.urlTemplatesPointer}$pointer',
      );
    }
    for (final pointer in this.slug.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelConfig.slugPointer
            : '${ChannelConfig.slugPointer}$pointer',
      );
    }
    for (final pointer in this.countryCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelConfig.countryCodePointer
            : '${ChannelConfig.countryCodePointer}$pointer',
      );
    }
    for (final pointer in this.channels.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? ChannelConfig.channelsPointer
            : '${ChannelConfig.channelsPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  ChannelConfig apply(covariant ChannelConfig target) {
    if (isEmpty) return target;
    return target.copyWith(
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      categoryConfigId: this.categoryConfigId.isUnchanged
          ? target.categoryConfigId
          : this.categoryConfigId.valueOrNull,
      website: this.website.isUnchanged
          ? target.website
          : this.website.valueOrNull,
      websiteDomain: this.websiteDomain.isUnchanged
          ? target.websiteDomain
          : this.websiteDomain.valueOrNull,
      channelListingWebsiteId: this.channelListingWebsiteId.isUnchanged
          ? target.channelListingWebsiteId
          : this.channelListingWebsiteId.valueOrNull,
      displayName: this.displayName.isUnchanged
          ? target.displayName
          : this.displayName.valueOrNull,
      priority: this.priority.isUnchanged
          ? target.priority
          : this.priority.valueOrNull,
      isCore: this.isCore.isUnchanged ? target.isCore : this.isCore.valueOrNull,
      isEnabled: this.isEnabled.isUnchanged
          ? target.isEnabled
          : this.isEnabled.valueOrNull,
      inAppLinkDomains: this.inAppLinkDomains.isUnchanged
          ? target.inAppLinkDomains
          : this.inAppLinkDomains.valueOrNull,
      logoUrl: this.logoUrl.isUnchanged
          ? target.logoUrl
          : this.logoUrl.valueOrNull,
      metadata: this.metadata.isUnchanged
          ? target.metadata
          : this.metadata.valueOrNull,
      urlTemplates: this.urlTemplates.isUnchanged
          ? target.urlTemplates
          : this.urlTemplates.valueOrNull,
      slug: this.slug.isUnchanged ? target.slug : this.slug.valueOrNull,
      countryCode: this.countryCode.isUnchanged
          ? target.countryCode
          : this.countryCode.valueOrNull,
      channels: this.channels.isUnchanged
          ? target.channels
          : this.channels.valueOrNull,
    );
  }

  @override
  ChannelConfigPatch compose(ZorphyPatch<ChannelConfig> next) {
    if (next.isEmpty) return this;
    if (next is! ChannelConfigPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'ChannelConfigPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return ChannelConfigPatch(
      id: next.id.isUnchanged ? this.id : next.id,
      categoryConfigId: next.categoryConfigId.isUnchanged
          ? this.categoryConfigId
          : next.categoryConfigId,
      website: next.website.isUnchanged ? this.website : next.website,
      websiteDomain: next.websiteDomain.isUnchanged
          ? this.websiteDomain
          : next.websiteDomain,
      channelListingWebsiteId: next.channelListingWebsiteId.isUnchanged
          ? this.channelListingWebsiteId
          : next.channelListingWebsiteId,
      displayName: next.displayName.isUnchanged
          ? this.displayName
          : next.displayName,
      priority: next.priority.isUnchanged ? this.priority : next.priority,
      isCore: next.isCore.isUnchanged ? this.isCore : next.isCore,
      isEnabled: next.isEnabled.isUnchanged ? this.isEnabled : next.isEnabled,
      inAppLinkDomains: next.inAppLinkDomains.isUnchanged
          ? this.inAppLinkDomains
          : next.inAppLinkDomains,
      logoUrl: next.logoUrl.isUnchanged ? this.logoUrl : next.logoUrl,
      metadata: next.metadata.isUnchanged ? this.metadata : next.metadata,
      urlTemplates: next.urlTemplates.isUnchanged
          ? this.urlTemplates
          : next.urlTemplates,
      slug: next.slug.isUnchanged ? this.slug : next.slug,
      countryCode: next.countryCode.isUnchanged
          ? this.countryCode
          : next.countryCode,
      channels: next.channels.isUnchanged ? this.channels : next.channels,
    );
  }

  @override
  ChannelConfigPatch invert(ChannelConfig before) {
    return ChannelConfigPatch(
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      categoryConfigId: this.categoryConfigId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.categoryConfigId),
      website: this.website.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.website),
      websiteDomain: this.websiteDomain.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.websiteDomain),
      channelListingWebsiteId: this.channelListingWebsiteId.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.channelListingWebsiteId),
      displayName: this.displayName.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.displayName),
      priority: this.priority.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.priority),
      isCore: this.isCore.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.isCore),
      isEnabled: this.isEnabled.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.isEnabled),
      inAppLinkDomains: this.inAppLinkDomains.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.inAppLinkDomains),
      logoUrl: this.logoUrl.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.logoUrl),
      metadata: this.metadata.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.metadata),
      urlTemplates: this.urlTemplates.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.urlTemplates),
      slug: this.slug.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.slug),
      countryCode: this.countryCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.countryCode),
      channels: this.channels.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.channels),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.categoryConfigId.isSet)
      wire['categoryConfigId'] = this.categoryConfigId.valueOrNull;
    if (this.website.isSet) wire['website'] = this.website.valueOrNull;
    if (this.websiteDomain.isSet)
      wire['websiteDomain'] = this.websiteDomain.valueOrNull;
    if (this.channelListingWebsiteId.isSet)
      wire['channelListingWebsiteId'] =
          this.channelListingWebsiteId.valueOrNull;
    if (this.displayName.isSet)
      wire['displayName'] = this.displayName.valueOrNull;
    if (this.priority.isSet) wire['priority'] = this.priority.valueOrNull;
    if (this.isCore.isSet) wire['isCore'] = this.isCore.valueOrNull;
    if (this.isEnabled.isSet) wire['isEnabled'] = this.isEnabled.valueOrNull;
    if (this.inAppLinkDomains.isSet)
      wire['inAppLinkDomains'] = this.inAppLinkDomains.valueOrNull
          ?.map((element) => element)
          .toList();
    if (this.logoUrl.isSet) wire['logoUrl'] = this.logoUrl.valueOrNull;
    if (this.metadata.isSet) wire['metadata'] = this.metadata.valueOrNull;
    if (this.urlTemplates.isSet)
      wire['urlTemplates'] = this.urlTemplates.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.slug.isSet) wire['slug'] = this.slug.valueOrNull;
    if (this.countryCode.isSet)
      wire['countryCode'] = this.countryCode.valueOrNull;
    if (this.channels.isSet)
      wire['channels'] = this.channels.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'ChannelConfig',
      'patchKind': 'ChannelConfig',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static ChannelConfigPatch diff(ChannelConfig previous, ChannelConfig next) {
    if (identical(previous, next)) return ChannelConfigPatch();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_categoryConfigId =
        previous.categoryConfigId != next.categoryConfigId
        ? PatchValue<String?>.set(next.categoryConfigId)
        : const PatchValue<String?>.unchanged();
    final patch_website = previous.website != next.website
        ? PatchValue<String>.set(next.website)
        : const PatchValue<String>.unchanged();
    final patch_websiteDomain = previous.websiteDomain != next.websiteDomain
        ? PatchValue<String>.set(next.websiteDomain)
        : const PatchValue<String>.unchanged();
    final patch_channelListingWebsiteId =
        previous.channelListingWebsiteId != next.channelListingWebsiteId
        ? PatchValue<String?>.set(next.channelListingWebsiteId)
        : const PatchValue<String?>.unchanged();
    final patch_displayName = previous.displayName != next.displayName
        ? PatchValue<String?>.set(next.displayName)
        : const PatchValue<String?>.unchanged();
    final patch_priority = previous.priority != next.priority
        ? PatchValue<int>.set(next.priority)
        : const PatchValue<int>.unchanged();
    final patch_isCore = previous.isCore != next.isCore
        ? PatchValue<bool>.set(next.isCore)
        : const PatchValue<bool>.unchanged();
    final patch_isEnabled = previous.isEnabled != next.isEnabled
        ? PatchValue<bool>.set(next.isEnabled)
        : const PatchValue<bool>.unchanged();
    final patch_inAppLinkDomains =
        !zorphyCollectionEquals(
          previous.inAppLinkDomains,
          next.inAppLinkDomains,
        )
        ? PatchValue<List<String>?>.set(next.inAppLinkDomains)
        : const PatchValue<List<String>?>.unchanged();
    final patch_logoUrl = previous.logoUrl != next.logoUrl
        ? PatchValue<String?>.set(next.logoUrl)
        : const PatchValue<String?>.unchanged();
    final patch_metadata = previous.metadata != next.metadata
        ? PatchValue<Object?>.set(next.metadata)
        : const PatchValue<Object?>.unchanged();
    final patch_urlTemplates =
        !zorphyCollectionEquals(previous.urlTemplates, next.urlTemplates)
        ? PatchValue<List<UrlTemplate>>.set(next.urlTemplates)
        : const PatchValue<List<UrlTemplate>>.unchanged();
    final patch_slug = previous.slug != next.slug
        ? PatchValue<String?>.set(next.slug)
        : const PatchValue<String?>.unchanged();
    final patch_countryCode = previous.countryCode != next.countryCode
        ? PatchValue<String?>.set(next.countryCode)
        : const PatchValue<String?>.unchanged();
    final patch_channels =
        !zorphyCollectionEquals(previous.channels, next.channels)
        ? PatchValue<List<Channel>>.set(next.channels)
        : const PatchValue<List<Channel>>.unchanged();
    return ChannelConfigPatch(
      id: patch_id,
      categoryConfigId: patch_categoryConfigId,
      website: patch_website,
      websiteDomain: patch_websiteDomain,
      channelListingWebsiteId: patch_channelListingWebsiteId,
      displayName: patch_displayName,
      priority: patch_priority,
      isCore: patch_isCore,
      isEnabled: patch_isEnabled,
      inAppLinkDomains: patch_inAppLinkDomains,
      logoUrl: patch_logoUrl,
      metadata: patch_metadata,
      urlTemplates: patch_urlTemplates,
      slug: patch_slug,
      countryCode: patch_countryCode,
      channels: patch_channels,
    );
  }

  static ZorphyBoundaryResult<ChannelConfigPatch> fromWire(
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
    PatchValue<String?>? categoryConfigIdValue;
    if (ops != null && ops.containsKey('categoryConfigId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['categoryConfigId'],
        '$prefix/categoryConfigId',
        violations,
      );
      categoryConfigIdValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final categoryConfigIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/categoryConfigId',
          violations,
        );
        return categoryConfigIdDecoded == null
            ? null
            : PatchValue<String?>.set(categoryConfigIdDecoded);
      })();
    }
    PatchValue<String>? websiteValue;
    if (ops != null && ops.containsKey('website')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['website'],
        '$prefix/website',
        violations,
      );
      websiteValue = (() {
        final websiteDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/website',
          violations,
        );
        return websiteDecoded == null
            ? null
            : PatchValue<String>.set(websiteDecoded);
      })();
    }
    PatchValue<String>? websiteDomainValue;
    if (ops != null && ops.containsKey('websiteDomain')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['websiteDomain'],
        '$prefix/websiteDomain',
        violations,
      );
      websiteDomainValue = (() {
        final websiteDomainDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/websiteDomain',
          violations,
        );
        return websiteDomainDecoded == null
            ? null
            : PatchValue<String>.set(websiteDomainDecoded);
      })();
    }
    PatchValue<String?>? channelListingWebsiteIdValue;
    if (ops != null && ops.containsKey('channelListingWebsiteId')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['channelListingWebsiteId'],
        '$prefix/channelListingWebsiteId',
        violations,
      );
      channelListingWebsiteIdValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final channelListingWebsiteIdDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/channelListingWebsiteId',
          violations,
        );
        return channelListingWebsiteIdDecoded == null
            ? null
            : PatchValue<String?>.set(channelListingWebsiteIdDecoded);
      })();
    }
    PatchValue<String?>? displayNameValue;
    if (ops != null && ops.containsKey('displayName')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['displayName'],
        '$prefix/displayName',
        violations,
      );
      displayNameValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final displayNameDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/displayName',
          violations,
        );
        return displayNameDecoded == null
            ? null
            : PatchValue<String?>.set(displayNameDecoded);
      })();
    }
    PatchValue<int>? priorityValue;
    if (ops != null && ops.containsKey('priority')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['priority'],
        '$prefix/priority',
        violations,
      );
      priorityValue = (() {
        final priorityDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/priority',
          violations,
        );
        return priorityDecoded == null
            ? null
            : PatchValue<int>.set(priorityDecoded);
      })();
    }
    PatchValue<bool>? isCoreValue;
    if (ops != null && ops.containsKey('isCore')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['isCore'],
        '$prefix/isCore',
        violations,
      );
      isCoreValue = (() {
        final isCoreDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/isCore',
          violations,
        );
        return isCoreDecoded == null
            ? null
            : PatchValue<bool>.set(isCoreDecoded);
      })();
    }
    PatchValue<bool>? isEnabledValue;
    if (ops != null && ops.containsKey('isEnabled')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['isEnabled'],
        '$prefix/isEnabled',
        violations,
      );
      isEnabledValue = (() {
        final isEnabledDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/isEnabled',
          violations,
        );
        return isEnabledDecoded == null
            ? null
            : PatchValue<bool>.set(isEnabledDecoded);
      })();
    }
    PatchValue<List<String>?>? inAppLinkDomainsValue;
    if (ops != null && ops.containsKey('inAppLinkDomains')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['inAppLinkDomains'],
        '$prefix/inAppLinkDomains',
        violations,
      );
      inAppLinkDomainsValue = (() {
        if (rawValue == null) return PatchValue<List<String>?>.set(null);
        final inAppLinkDomainsDecoded = ZorphyPatchWire.listValue<String>(
          rawValue,
          '$prefix/inAppLinkDomains',
          violations,
          (element, elementPath, violations) =>
              ZorphyPatchWire.as<String>(element, elementPath, violations),
        );
        return inAppLinkDomainsDecoded == null
            ? null
            : PatchValue<List<String>?>.set(inAppLinkDomainsDecoded);
      })();
    }
    PatchValue<String?>? logoUrlValue;
    if (ops != null && ops.containsKey('logoUrl')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['logoUrl'],
        '$prefix/logoUrl',
        violations,
      );
      logoUrlValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final logoUrlDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/logoUrl',
          violations,
        );
        return logoUrlDecoded == null
            ? null
            : PatchValue<String?>.set(logoUrlDecoded);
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
    PatchValue<List<UrlTemplate>>? urlTemplatesValue;
    if (ops != null && ops.containsKey('urlTemplates')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['urlTemplates'],
        '$prefix/urlTemplates',
        violations,
      );
      urlTemplatesValue = (() {
        final urlTemplatesDecoded = ZorphyPatchWire.listValue<UrlTemplate>(
          rawValue,
          '$prefix/urlTemplates',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : UrlTemplate.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<UrlTemplate?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return urlTemplatesDecoded == null
            ? null
            : PatchValue<List<UrlTemplate>>.set(urlTemplatesDecoded);
      })();
    }
    PatchValue<String?>? slugValue;
    if (ops != null && ops.containsKey('slug')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['slug'],
        '$prefix/slug',
        violations,
      );
      slugValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final slugDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/slug',
          violations,
        );
        return slugDecoded == null
            ? null
            : PatchValue<String?>.set(slugDecoded);
      })();
    }
    PatchValue<String?>? countryCodeValue;
    if (ops != null && ops.containsKey('countryCode')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['countryCode'],
        '$prefix/countryCode',
        violations,
      );
      countryCodeValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final countryCodeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/countryCode',
          violations,
        );
        return countryCodeDecoded == null
            ? null
            : PatchValue<String?>.set(countryCodeDecoded);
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
    if (violations.isNotEmpty) {
      return BoundaryErr<ChannelConfigPatch>(
        targetType: 'ChannelConfigPatch',
        violations: violations,
      );
    }
    return BoundaryOk<ChannelConfigPatch>(
      ChannelConfigPatch(
        id: idValue ?? const PatchValue<String>.unchanged(),
        categoryConfigId:
            categoryConfigIdValue ?? const PatchValue<String?>.unchanged(),
        website: websiteValue ?? const PatchValue<String>.unchanged(),
        websiteDomain:
            websiteDomainValue ?? const PatchValue<String>.unchanged(),
        channelListingWebsiteId:
            channelListingWebsiteIdValue ??
            const PatchValue<String?>.unchanged(),
        displayName: displayNameValue ?? const PatchValue<String?>.unchanged(),
        priority: priorityValue ?? const PatchValue<int>.unchanged(),
        isCore: isCoreValue ?? const PatchValue<bool>.unchanged(),
        isEnabled: isEnabledValue ?? const PatchValue<bool>.unchanged(),
        inAppLinkDomains:
            inAppLinkDomainsValue ??
            const PatchValue<List<String>?>.unchanged(),
        logoUrl: logoUrlValue ?? const PatchValue<String?>.unchanged(),
        metadata: metadataValue ?? const PatchValue<Object?>.unchanged(),
        urlTemplates:
            urlTemplatesValue ??
            const PatchValue<List<UrlTemplate>>.unchanged(),
        slug: slugValue ?? const PatchValue<String?>.unchanged(),
        countryCode: countryCodeValue ?? const PatchValue<String?>.unchanged(),
        channels: channelsValue ?? const PatchValue<List<Channel>>.unchanged(),
      ),
    );
  }
}

class ChannelConfigMockData {
  ChannelConfigMockData._();

  static ChannelConfig single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ChannelConfigMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ChannelConfig.fromTrusted(
      id: 'id-${seed}',
      categoryConfigId: 'categoryconfigid-${seed}',
      website: 'website-${seed}',
      websiteDomain: 'websitedomain-${seed}',
      channelListingWebsiteId: 'channellistingwebsiteid-${seed}',
      displayName: 'displayname-${seed}',
      priority: seed % 97 + 548,
      isCore: (seed + 73) % 2 == 0,
      isEnabled: (seed + 743) % 2 == 0,
      inAppLinkDomains: ['inapplinkdomains-${seed}'],
      logoUrl: 'logourl-${seed}',
      urlTemplates: [
        ?UrlTemplateMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      slug: 'slug-${seed}',
      countryCode: 'countrycode-${seed}',
      channels: [?ChannelMockData.maybeSingle(seed: seed, depth: depth + 1)],
    );
  }

  static ChannelConfig? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ChannelConfig> list({int count = 10}) {
    return List<ChannelConfig>.generate(count, (index) => single(seed: index));
  }

  static ChannelConfigPatch samplePatch() {
    var patch = ChannelConfigPatch();
    patch = patch.withId('id-${0}');
    patch = patch.withCategoryConfigId('categoryconfigid-${0}');
    patch = patch.withWebsite('website-${0}');
    patch = patch.withWebsiteDomain('websitedomain-${0}');
    patch = patch.withChannelListingWebsiteId('channellistingwebsiteid-${0}');
    patch = patch.withDisplayName('displayname-${0}');
    patch = patch.withPriority(0 % 97 + 548);
    patch = patch.withIsCore((0 + 73) % 2 == 0);
    patch = patch.withIsEnabled((0 + 743) % 2 == 0);
    patch = patch.withInAppLinkDomains(['inapplinkdomains-${0}']);
    patch = patch.withLogoUrl('logourl-${0}');
    patch = patch.withSlug('slug-${0}');
    patch = patch.withCountryCode('countrycode-${0}');
    return patch;
  }
}

class ChannelConfigWireFixtures {
  ChannelConfigWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ChannelConfigMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['categoryConfigId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('website'));
    maps.add(Map<String, Object?>.of(base)..['website'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('websiteDomain'));
    maps.add(Map<String, Object?>.of(base)..['websiteDomain'] = 12345);
    maps.add(
      Map<String, Object?>.of(base)..['channelListingWebsiteId'] = 12345,
    );
    maps.add(Map<String, Object?>.of(base)..['displayName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('priority'));
    maps.add(Map<String, Object?>.of(base)..['priority'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('isCore'));
    maps.add(Map<String, Object?>.of(base)..['isCore'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('isEnabled'));
    maps.add(Map<String, Object?>.of(base)..['isEnabled'] = 'not-a-bool');
    maps.add(
      Map<String, Object?>.of(base)..['inAppLinkDomains'] = 'not-a-list',
    );
    maps.add(Map<String, Object?>.of(base)..['logoUrl'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('urlTemplates'));
    maps.add(Map<String, Object?>.of(base)..['urlTemplates'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['slug'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['countryCode'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('channels'));
    maps.add(Map<String, Object?>.of(base)..['channels'] = 'not-a-list');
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

/// Typed lenses over [ChannelConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ChannelConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ChannelConfigLenses {
  const ChannelConfigLenses();

  ZorphyLens<ChannelConfig, String> get id =>
      const ZorphyLens<ChannelConfig, String>(
        path: ChannelConfig.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(ChannelConfig root) => root.id;

  static ChannelConfig _setId(ChannelConfig root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<ChannelConfig, String?> get categoryConfigId =>
      const ZorphyLens<ChannelConfig, String?>(
        path: ChannelConfig.categoryConfigIdPointer,
        get: _getCategoryConfigId,
        set: _setCategoryConfigId,
      );

  static String? _getCategoryConfigId(ChannelConfig root) =>
      root.categoryConfigId;

  static ChannelConfig _setCategoryConfigId(
    ChannelConfig root,
    String? value,
  ) => root.copyWith(categoryConfigId: value);

  ZorphyLens<ChannelConfig, String> get website =>
      const ZorphyLens<ChannelConfig, String>(
        path: ChannelConfig.websitePointer,
        get: _getWebsite,
        set: _setWebsite,
      );

  static String _getWebsite(ChannelConfig root) => root.website;

  static ChannelConfig _setWebsite(ChannelConfig root, String value) =>
      root.copyWith(website: value);

  ZorphyLens<ChannelConfig, String> get websiteDomain =>
      const ZorphyLens<ChannelConfig, String>(
        path: ChannelConfig.websiteDomainPointer,
        get: _getWebsiteDomain,
        set: _setWebsiteDomain,
      );

  static String _getWebsiteDomain(ChannelConfig root) => root.websiteDomain;

  static ChannelConfig _setWebsiteDomain(ChannelConfig root, String value) =>
      root.copyWith(websiteDomain: value);

  ZorphyLens<ChannelConfig, String?> get channelListingWebsiteId =>
      const ZorphyLens<ChannelConfig, String?>(
        path: ChannelConfig.channelListingWebsiteIdPointer,
        get: _getChannelListingWebsiteId,
        set: _setChannelListingWebsiteId,
      );

  static String? _getChannelListingWebsiteId(ChannelConfig root) =>
      root.channelListingWebsiteId;

  static ChannelConfig _setChannelListingWebsiteId(
    ChannelConfig root,
    String? value,
  ) => root.copyWith(channelListingWebsiteId: value);

  ZorphyLens<ChannelConfig, String?> get displayName =>
      const ZorphyLens<ChannelConfig, String?>(
        path: ChannelConfig.displayNamePointer,
        get: _getDisplayName,
        set: _setDisplayName,
      );

  static String? _getDisplayName(ChannelConfig root) => root.displayName;

  static ChannelConfig _setDisplayName(ChannelConfig root, String? value) =>
      root.copyWith(displayName: value);

  ZorphyLens<ChannelConfig, int> get priority =>
      const ZorphyLens<ChannelConfig, int>(
        path: ChannelConfig.priorityPointer,
        get: _getPriority,
        set: _setPriority,
      );

  static int _getPriority(ChannelConfig root) => root.priority;

  static ChannelConfig _setPriority(ChannelConfig root, int value) =>
      root.copyWith(priority: value);

  ZorphyLens<ChannelConfig, bool> get isCore =>
      const ZorphyLens<ChannelConfig, bool>(
        path: ChannelConfig.isCorePointer,
        get: _getIsCore,
        set: _setIsCore,
      );

  static bool _getIsCore(ChannelConfig root) => root.isCore;

  static ChannelConfig _setIsCore(ChannelConfig root, bool value) =>
      root.copyWith(isCore: value);

  ZorphyLens<ChannelConfig, bool> get isEnabled =>
      const ZorphyLens<ChannelConfig, bool>(
        path: ChannelConfig.isEnabledPointer,
        get: _getIsEnabled,
        set: _setIsEnabled,
      );

  static bool _getIsEnabled(ChannelConfig root) => root.isEnabled;

  static ChannelConfig _setIsEnabled(ChannelConfig root, bool value) =>
      root.copyWith(isEnabled: value);

  ZorphyLens<ChannelConfig, List<String>?> get inAppLinkDomains =>
      const ZorphyLens<ChannelConfig, List<String>?>(
        path: ChannelConfig.inAppLinkDomainsPointer,
        get: _getInAppLinkDomains,
        set: _setInAppLinkDomains,
      );

  static List<String>? _getInAppLinkDomains(ChannelConfig root) =>
      root.inAppLinkDomains;

  static ChannelConfig _setInAppLinkDomains(
    ChannelConfig root,
    List<String>? value,
  ) => root.copyWith(inAppLinkDomains: value);

  ZorphyLens<ChannelConfig, String?> get logoUrl =>
      const ZorphyLens<ChannelConfig, String?>(
        path: ChannelConfig.logoUrlPointer,
        get: _getLogoUrl,
        set: _setLogoUrl,
      );

  static String? _getLogoUrl(ChannelConfig root) => root.logoUrl;

  static ChannelConfig _setLogoUrl(ChannelConfig root, String? value) =>
      root.copyWith(logoUrl: value);

  ZorphyLens<ChannelConfig, Object?> get metadata =>
      const ZorphyLens<ChannelConfig, Object?>(
        path: ChannelConfig.metadataPointer,
        get: _getMetadata,
        set: _setMetadata,
      );

  static Object? _getMetadata(ChannelConfig root) => root.metadata;

  static ChannelConfig _setMetadata(ChannelConfig root, Object? value) =>
      root.copyWith(metadata: value);

  ZorphyLens<ChannelConfig, List<UrlTemplate>> get urlTemplates =>
      const ZorphyLens<ChannelConfig, List<UrlTemplate>>(
        path: ChannelConfig.urlTemplatesPointer,
        get: _getUrlTemplates,
        set: _setUrlTemplates,
      );

  static List<UrlTemplate> _getUrlTemplates(ChannelConfig root) =>
      root.urlTemplates;

  static ChannelConfig _setUrlTemplates(
    ChannelConfig root,
    List<UrlTemplate> value,
  ) => root.copyWith(urlTemplates: value);

  ZorphyLens<ChannelConfig, String?> get slug =>
      const ZorphyLens<ChannelConfig, String?>(
        path: ChannelConfig.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static String? _getSlug(ChannelConfig root) => root.slug;

  static ChannelConfig _setSlug(ChannelConfig root, String? value) =>
      root.copyWith(slug: value);

  ZorphyLens<ChannelConfig, String?> get countryCode =>
      const ZorphyLens<ChannelConfig, String?>(
        path: ChannelConfig.countryCodePointer,
        get: _getCountryCode,
        set: _setCountryCode,
      );

  static String? _getCountryCode(ChannelConfig root) => root.countryCode;

  static ChannelConfig _setCountryCode(ChannelConfig root, String? value) =>
      root.copyWith(countryCode: value);

  ZorphyLens<ChannelConfig, List<Channel>> get channels =>
      const ZorphyLens<ChannelConfig, List<Channel>>(
        path: ChannelConfig.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static List<Channel> _getChannels(ChannelConfig root) => root.channels;

  static ChannelConfig _setChannels(ChannelConfig root, List<Channel> value) =>
      root.copyWith(channels: value);
}

/// Typed field descriptors over [ChannelConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ChannelConfigFields.all`.
abstract final class ChannelConfigFields {
  static const ZorphyField<ChannelConfig, String> id =
      ZorphyField<ChannelConfig, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: ChannelConfig.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<ChannelConfig, String?> categoryConfigId =
      ZorphyField<ChannelConfig, String?>(
        name: 'categoryConfigId',
        jsonKey: 'categoryConfigId',
        pointer: ChannelConfig.categoryConfigIdPointer,
        get: _getCategoryConfigId,
        set: _setCategoryConfigId,
      );

  static const ZorphyField<ChannelConfig, String> website =
      ZorphyField<ChannelConfig, String>(
        name: 'website',
        jsonKey: 'website',
        pointer: ChannelConfig.websitePointer,
        get: _getWebsite,
        set: _setWebsite,
      );

  static const ZorphyField<ChannelConfig, String> websiteDomain =
      ZorphyField<ChannelConfig, String>(
        name: 'websiteDomain',
        jsonKey: 'websiteDomain',
        pointer: ChannelConfig.websiteDomainPointer,
        get: _getWebsiteDomain,
        set: _setWebsiteDomain,
      );

  static const ZorphyField<ChannelConfig, String?> channelListingWebsiteId =
      ZorphyField<ChannelConfig, String?>(
        name: 'channelListingWebsiteId',
        jsonKey: 'channelListingWebsiteId',
        pointer: ChannelConfig.channelListingWebsiteIdPointer,
        get: _getChannelListingWebsiteId,
        set: _setChannelListingWebsiteId,
      );

  static const ZorphyField<ChannelConfig, String?> displayName =
      ZorphyField<ChannelConfig, String?>(
        name: 'displayName',
        jsonKey: 'displayName',
        pointer: ChannelConfig.displayNamePointer,
        get: _getDisplayName,
        set: _setDisplayName,
      );

  static const ZorphyField<ChannelConfig, int> priority =
      ZorphyField<ChannelConfig, int>(
        name: 'priority',
        jsonKey: 'priority',
        pointer: ChannelConfig.priorityPointer,
        get: _getPriority,
        set: _setPriority,
      );

  static const ZorphyField<ChannelConfig, bool> isCore =
      ZorphyField<ChannelConfig, bool>(
        name: 'isCore',
        jsonKey: 'isCore',
        pointer: ChannelConfig.isCorePointer,
        get: _getIsCore,
        set: _setIsCore,
      );

  static const ZorphyField<ChannelConfig, bool> isEnabled =
      ZorphyField<ChannelConfig, bool>(
        name: 'isEnabled',
        jsonKey: 'isEnabled',
        pointer: ChannelConfig.isEnabledPointer,
        get: _getIsEnabled,
        set: _setIsEnabled,
      );

  static const ZorphyField<ChannelConfig, List<String>?> inAppLinkDomains =
      ZorphyField<ChannelConfig, List<String>?>(
        name: 'inAppLinkDomains',
        jsonKey: 'inAppLinkDomains',
        pointer: ChannelConfig.inAppLinkDomainsPointer,
        get: _getInAppLinkDomains,
        set: _setInAppLinkDomains,
      );

  static const ZorphyField<ChannelConfig, String?> logoUrl =
      ZorphyField<ChannelConfig, String?>(
        name: 'logoUrl',
        jsonKey: 'logoUrl',
        pointer: ChannelConfig.logoUrlPointer,
        get: _getLogoUrl,
        set: _setLogoUrl,
      );

  static const ZorphyField<ChannelConfig, Object?> metadata =
      ZorphyField<ChannelConfig, Object?>(
        name: 'metadata',
        jsonKey: 'metadata',
        pointer: ChannelConfig.metadataPointer,
        get: _getMetadata,
        set: _setMetadata,
      );

  static const ZorphyField<ChannelConfig, List<UrlTemplate>> urlTemplates =
      ZorphyField<ChannelConfig, List<UrlTemplate>>(
        name: 'urlTemplates',
        jsonKey: 'urlTemplates',
        pointer: ChannelConfig.urlTemplatesPointer,
        get: _getUrlTemplates,
        set: _setUrlTemplates,
      );

  static const ZorphyField<ChannelConfig, String?> slug =
      ZorphyField<ChannelConfig, String?>(
        name: 'slug',
        jsonKey: 'slug',
        pointer: ChannelConfig.slugPointer,
        get: _getSlug,
        set: _setSlug,
      );

  static const ZorphyField<ChannelConfig, String?> countryCode =
      ZorphyField<ChannelConfig, String?>(
        name: 'countryCode',
        jsonKey: 'countryCode',
        pointer: ChannelConfig.countryCodePointer,
        get: _getCountryCode,
        set: _setCountryCode,
      );

  static const ZorphyField<ChannelConfig, List<Channel>> channels =
      ZorphyField<ChannelConfig, List<Channel>>(
        name: 'channels',
        jsonKey: 'channels',
        pointer: ChannelConfig.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static final List<ZorphyField<ChannelConfig, Object?>> all =
      List.unmodifiable([
        id.asObject,
        categoryConfigId.asObject,
        website.asObject,
        websiteDomain.asObject,
        channelListingWebsiteId.asObject,
        displayName.asObject,
        priority.asObject,
        isCore.asObject,
        isEnabled.asObject,
        inAppLinkDomains.asObject,
        logoUrl.asObject,
        metadata.asObject,
        urlTemplates.asObject,
        slug.asObject,
        countryCode.asObject,
        channels.asObject,
      ]);

  static String _getId(ChannelConfig root) => root.id;

  static ChannelConfig _setId(ChannelConfig root, String value) =>
      root.copyWith(id: value);

  static String? _getCategoryConfigId(ChannelConfig root) =>
      root.categoryConfigId;

  static ChannelConfig _setCategoryConfigId(
    ChannelConfig root,
    String? value,
  ) => root.copyWith(categoryConfigId: value);

  static String _getWebsite(ChannelConfig root) => root.website;

  static ChannelConfig _setWebsite(ChannelConfig root, String value) =>
      root.copyWith(website: value);

  static String _getWebsiteDomain(ChannelConfig root) => root.websiteDomain;

  static ChannelConfig _setWebsiteDomain(ChannelConfig root, String value) =>
      root.copyWith(websiteDomain: value);

  static String? _getChannelListingWebsiteId(ChannelConfig root) =>
      root.channelListingWebsiteId;

  static ChannelConfig _setChannelListingWebsiteId(
    ChannelConfig root,
    String? value,
  ) => root.copyWith(channelListingWebsiteId: value);

  static String? _getDisplayName(ChannelConfig root) => root.displayName;

  static ChannelConfig _setDisplayName(ChannelConfig root, String? value) =>
      root.copyWith(displayName: value);

  static int _getPriority(ChannelConfig root) => root.priority;

  static ChannelConfig _setPriority(ChannelConfig root, int value) =>
      root.copyWith(priority: value);

  static bool _getIsCore(ChannelConfig root) => root.isCore;

  static ChannelConfig _setIsCore(ChannelConfig root, bool value) =>
      root.copyWith(isCore: value);

  static bool _getIsEnabled(ChannelConfig root) => root.isEnabled;

  static ChannelConfig _setIsEnabled(ChannelConfig root, bool value) =>
      root.copyWith(isEnabled: value);

  static List<String>? _getInAppLinkDomains(ChannelConfig root) =>
      root.inAppLinkDomains;

  static ChannelConfig _setInAppLinkDomains(
    ChannelConfig root,
    List<String>? value,
  ) => root.copyWith(inAppLinkDomains: value);

  static String? _getLogoUrl(ChannelConfig root) => root.logoUrl;

  static ChannelConfig _setLogoUrl(ChannelConfig root, String? value) =>
      root.copyWith(logoUrl: value);

  static Object? _getMetadata(ChannelConfig root) => root.metadata;

  static ChannelConfig _setMetadata(ChannelConfig root, Object? value) =>
      root.copyWith(metadata: value);

  static List<UrlTemplate> _getUrlTemplates(ChannelConfig root) =>
      root.urlTemplates;

  static ChannelConfig _setUrlTemplates(
    ChannelConfig root,
    List<UrlTemplate> value,
  ) => root.copyWith(urlTemplates: value);

  static String? _getSlug(ChannelConfig root) => root.slug;

  static ChannelConfig _setSlug(ChannelConfig root, String? value) =>
      root.copyWith(slug: value);

  static String? _getCountryCode(ChannelConfig root) => root.countryCode;

  static ChannelConfig _setCountryCode(ChannelConfig root, String? value) =>
      root.copyWith(countryCode: value);

  static List<Channel> _getChannels(ChannelConfig root) => root.channels;

  static ChannelConfig _setChannels(ChannelConfig root, List<Channel> value) =>
      root.copyWith(channels: value);
}

/// The reflection-free descriptor for [ChannelConfig] (issue #251).
final class _ChannelConfigDescriptor
    implements
        ZorphySingleKeyDescriptor<ChannelConfig>,
        ZorphyPatchWireDecodable<ChannelConfig>,
        ZorphyKeyMapDigestible<ChannelConfig>,
        ZorphySingleKeyDigestible<ChannelConfig> {
  const _ChannelConfigDescriptor._();

  static final List<ZorphyDescriptorField<ChannelConfig, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ChannelConfig, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<ChannelConfig, Object?>(
      'categoryConfigId',
      (entity) => entity.categoryConfigId,
      (entity, value) => entity.copyWith(categoryConfigId: value as String?),
    )),
    (ZorphyDescriptorField<ChannelConfig, Object?>(
      'website',
      (entity) => entity.website,
      (entity, value) => entity.copyWith(website: value as String),
    )),
    (ZorphyDescriptorField<ChannelConfig, Object?>(
      'websiteDomain',
      (entity) => entity.websiteDomain,
      (entity, value) => entity.copyWith(websiteDomain: value as String),
    )),
    (ZorphyDescriptorField<ChannelConfig, Object?>(
      'channelListingWebsiteId',
      (entity) => entity.channelListingWebsiteId,
      (entity, value) =>
          entity.copyWith(channelListingWebsiteId: value as String?),
    )),
    (ZorphyDescriptorField<ChannelConfig, Object?>(
      'displayName',
      (entity) => entity.displayName,
      (entity, value) => entity.copyWith(displayName: value as String?),
    )),
    (ZorphyDescriptorField<ChannelConfig, Object?>(
      'priority',
      (entity) => entity.priority,
      (entity, value) => entity.copyWith(priority: value as int),
    )),
    (ZorphyDescriptorField<ChannelConfig, Object?>(
      'isCore',
      (entity) => entity.isCore,
      (entity, value) => entity.copyWith(isCore: value as bool),
    )),
    (ZorphyDescriptorField<ChannelConfig, Object?>(
      'isEnabled',
      (entity) => entity.isEnabled,
      (entity, value) => entity.copyWith(isEnabled: value as bool),
    )),
    (ZorphyDescriptorField<ChannelConfig, Object?>(
      'inAppLinkDomains',
      (entity) => entity.inAppLinkDomains,
      (entity, value) =>
          entity.copyWith(inAppLinkDomains: value as List<String>?),
    )),
    (ZorphyDescriptorField<ChannelConfig, Object?>(
      'logoUrl',
      (entity) => entity.logoUrl,
      (entity, value) => entity.copyWith(logoUrl: value as String?),
    )),
    (ZorphyDescriptorField<ChannelConfig, Object?>(
      'metadata',
      (entity) => entity.metadata,
      (entity, value) => entity.copyWith(metadata: value),
    )),
    (ZorphyDescriptorField<ChannelConfig, Object?>(
      'urlTemplates',
      (entity) => entity.urlTemplates,
      (entity, value) =>
          entity.copyWith(urlTemplates: value as List<UrlTemplate>),
    )),
    (ZorphyDescriptorField<ChannelConfig, Object?>(
      'slug',
      (entity) => entity.slug,
      (entity, value) => entity.copyWith(slug: value as String?),
    )),
    (ZorphyDescriptorField<ChannelConfig, Object?>(
      'countryCode',
      (entity) => entity.countryCode,
      (entity, value) => entity.copyWith(countryCode: value as String?),
    )),
    (ZorphyDescriptorField<ChannelConfig, Object?>(
      'channels',
      (entity) => entity.channels,
      (entity, value) => entity.copyWith(channels: value as List<Channel>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ChannelConfig.idPointer,
    ChannelConfig.categoryConfigIdPointer,
    ChannelConfig.websitePointer,
    ChannelConfig.websiteDomainPointer,
    ChannelConfig.channelListingWebsiteIdPointer,
    ChannelConfig.displayNamePointer,
    ChannelConfig.priorityPointer,
    ChannelConfig.isCorePointer,
    ChannelConfig.isEnabledPointer,
    ChannelConfig.inAppLinkDomainsPointer,
    ChannelConfig.logoUrlPointer,
    ChannelConfig.metadataPointer,
    ChannelConfig.urlTemplatesPointer,
    ChannelConfig.slugPointer,
    ChannelConfig.countryCodePointer,
    ChannelConfig.channelsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ChannelConfig.idPointer,
    ChannelConfig.categoryConfigIdPointer,
    ChannelConfig.websitePointer,
    ChannelConfig.websiteDomainPointer,
    ChannelConfig.channelListingWebsiteIdPointer,
    ChannelConfig.displayNamePointer,
    ChannelConfig.priorityPointer,
    ChannelConfig.isCorePointer,
    ChannelConfig.isEnabledPointer,
    ChannelConfig.inAppLinkDomainsPointer,
    ChannelConfig.logoUrlPointer,
    ChannelConfig.metadataPointer,
    ChannelConfig.urlTemplatesPointer,
    ChannelConfig.slugPointer,
    ChannelConfig.countryCodePointer,
    ChannelConfig.channelsPointer,
  ];

  String get typeName {
    return 'ChannelConfig';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<ChannelConfig, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<ChannelConfig, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<ChannelConfig, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(ChannelConfig entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(ChannelConfig entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'ChannelConfig',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(ChannelConfig entity) {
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

  Object? keyComponent(ChannelConfig entity, String field) {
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
          path: ChannelConfig.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'ChannelConfig',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<ChannelConfig, Object?>> get fields {
    return [
      ZorphyDescriptorField<ChannelConfig, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<ChannelConfig, Object?>(
        'categoryConfigId',
        (entity) => entity.categoryConfigId,
        (entity, value) => entity.copyWith(categoryConfigId: value as String?),
      ),
      ZorphyDescriptorField<ChannelConfig, Object?>(
        'website',
        (entity) => entity.website,
        (entity, value) => entity.copyWith(website: value as String),
      ),
      ZorphyDescriptorField<ChannelConfig, Object?>(
        'websiteDomain',
        (entity) => entity.websiteDomain,
        (entity, value) => entity.copyWith(websiteDomain: value as String),
      ),
      ZorphyDescriptorField<ChannelConfig, Object?>(
        'channelListingWebsiteId',
        (entity) => entity.channelListingWebsiteId,
        (entity, value) =>
            entity.copyWith(channelListingWebsiteId: value as String?),
      ),
      ZorphyDescriptorField<ChannelConfig, Object?>(
        'displayName',
        (entity) => entity.displayName,
        (entity, value) => entity.copyWith(displayName: value as String?),
      ),
      ZorphyDescriptorField<ChannelConfig, Object?>(
        'priority',
        (entity) => entity.priority,
        (entity, value) => entity.copyWith(priority: value as int),
      ),
      ZorphyDescriptorField<ChannelConfig, Object?>(
        'isCore',
        (entity) => entity.isCore,
        (entity, value) => entity.copyWith(isCore: value as bool),
      ),
      ZorphyDescriptorField<ChannelConfig, Object?>(
        'isEnabled',
        (entity) => entity.isEnabled,
        (entity, value) => entity.copyWith(isEnabled: value as bool),
      ),
      ZorphyDescriptorField<ChannelConfig, Object?>(
        'inAppLinkDomains',
        (entity) => entity.inAppLinkDomains,
        (entity, value) =>
            entity.copyWith(inAppLinkDomains: value as List<String>?),
      ),
      ZorphyDescriptorField<ChannelConfig, Object?>(
        'logoUrl',
        (entity) => entity.logoUrl,
        (entity, value) => entity.copyWith(logoUrl: value as String?),
      ),
      ZorphyDescriptorField<ChannelConfig, Object?>(
        'metadata',
        (entity) => entity.metadata,
        (entity, value) => entity.copyWith(metadata: value),
      ),
      ZorphyDescriptorField<ChannelConfig, Object?>(
        'urlTemplates',
        (entity) => entity.urlTemplates,
        (entity, value) =>
            entity.copyWith(urlTemplates: value as List<UrlTemplate>),
      ),
      ZorphyDescriptorField<ChannelConfig, Object?>(
        'slug',
        (entity) => entity.slug,
        (entity, value) => entity.copyWith(slug: value as String?),
      ),
      ZorphyDescriptorField<ChannelConfig, Object?>(
        'countryCode',
        (entity) => entity.countryCode,
        (entity, value) => entity.copyWith(countryCode: value as String?),
      ),
      ZorphyDescriptorField<ChannelConfig, Object?>(
        'channels',
        (entity) => entity.channels,
        (entity, value) => entity.copyWith(channels: value as List<Channel>),
      ),
    ];
  }

  List<ZorphyIndex<ChannelConfig>> get indexes {
    return const <ZorphyIndex<ChannelConfig>>[];
  }

  ZorphyPatch<ChannelConfig> diff(ChannelConfig previous, ChannelConfig next) {
    return ChannelConfigPatch.diff(previous, next);
  }

  ChannelConfig applyPatch(
    ChannelConfig entity,
    ZorphyPatch<ChannelConfig> patch,
  ) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(ChannelConfig entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ChannelConfig> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ChannelConfig.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<ChannelConfig>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return ChannelConfigPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<ChannelConfig>>>(
          (value) => BoundaryOk<ZorphyPatch<ChannelConfig>>(value),
          (error) => BoundaryErr<ZorphyPatch<ChannelConfig>>(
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

  Object principalKeyOf(ChannelConfig entity) {
    return entity.id;
  }

  ZorphyDescriptorField<ChannelConfig, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<ChannelConfig> a,
    ZorphyPatch<ChannelConfig> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<ChannelConfig> composePatches(
    ZorphyPatch<ChannelConfig> base,
    ZorphyPatch<ChannelConfig> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<ChannelConfig, Object?>? _descriptorByPointer(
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
