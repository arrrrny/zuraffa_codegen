// dart format width=80
part of 'url_template.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class UrlTemplate
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  UrlTemplate.fromTrusted({
    required this.id,
    required this.type,
    required this.className,
    required List<UrlEndpoint> endpoints,
    this.metadata,
    required List<Channel> channels,
    required this.createdAt,
    required this.updatedAt,
    this.channelConfig,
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

  static const UrlTemplateLenses lenses = UrlTemplateLenses();

  static const ZorphySingleKeyDescriptor<UrlTemplate> descriptor =
      _UrlTemplateDescriptor._();

  static const String idPointer = '/id';

  static const String typePointer = '/type';

  static const String classNamePointer = '/_className_';

  static const String endpointsPointer = '/endpoints';

  static const String metadataPointer = '/metadata';

  static const String channelsPointer = '/channels';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String channelConfigPointer = '/channelConfig';

  UrlTemplateCopyWith get copyWith => _UrlTemplateCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UrlTemplate &&
        this.id == other.id &&
        this.type == other.type &&
        this.className == other.className &&
        ZorphyCollections.equals(this.endpoints, other.endpoints) &&
        this.metadata == other.metadata &&
        ZorphyCollections.equals(this.channels, other.channels) &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.channelConfig == other.channelConfig;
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
  ]);

  @override
  String toString() =>
      'UrlTemplate(id: ${id}, type: ${type}, className: ${className}, endpoints: ${endpoints}, metadata: ${metadata}, channels: ${channels}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, channelConfig: ${channelConfig})';

  String get principalKey => id;

  static ZorphyBoundaryResult<UrlTemplate> fromWire(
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
      return BoundaryErr<UrlTemplate>(
        targetType: 'UrlTemplate',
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
    if (violations.isNotEmpty) {
      return BoundaryErr<UrlTemplate>(
        targetType: 'UrlTemplate',
        violations: violations,
      );
    }
    return BoundaryOk<UrlTemplate>(
      UrlTemplate.fromTrusted(
        id: _id!,
        type: _type!,
        className: _className!,
        endpoints: _endpoints!,
        metadata: _metadata,
        channels: _channels!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        channelConfig: _channelConfig,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UrlTemplate',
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
    return map;
  }

  static ZorphyBoundaryResult<UrlTemplate> fromJson(Map<String, dynamic> json) {
    return UrlTemplate.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UrlTemplate].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UrlTemplate, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<UrlTemplate, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      typePointer => ZorphyLens<UrlTemplate, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      classNamePointer => ZorphyLens<UrlTemplate, Object?>(
        path: classNamePointer,
        get: (root) => root.className,
        set: (root, value) => root.copyWith(className: value as String),
      ),
      endpointsPointer => ZorphyLens<UrlTemplate, Object?>(
        path: endpointsPointer,
        get: (root) => root.endpoints,
        set: (root, value) =>
            root.copyWith(endpoints: value as List<UrlEndpoint>),
      ),
      metadataPointer => ZorphyLens<UrlTemplate, Object?>(
        path: metadataPointer,
        get: (root) => root.metadata,
        set: (root, value) => root.copyWith(metadata: value),
      ),
      channelsPointer => ZorphyLens<UrlTemplate, Object?>(
        path: channelsPointer,
        get: (root) => root.channels,
        set: (root, value) => root.copyWith(channels: value as List<Channel>),
      ),
      createdAtPointer => ZorphyLens<UrlTemplate, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      updatedAtPointer => ZorphyLens<UrlTemplate, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      channelConfigPointer => ZorphyLens<UrlTemplate, Object?>(
        path: channelConfigPointer,
        get: (root) => root.channelConfig,
        set: (root, value) =>
            root.copyWith(channelConfig: value as ChannelConfig?),
      ),
      _ => null,
    };
  }
}

abstract interface class UrlTemplateCopyWith {
  UrlTemplate call({
    String? id,
    String? type,
    String? className,
    List<UrlEndpoint>? endpoints,
    Object? metadata = _sentinel,
    List<Channel>? channels,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? channelConfig = _sentinel,
  });
}

final class _UrlTemplateCopyWith implements UrlTemplateCopyWith {
  const _UrlTemplateCopyWith(this._value);

  final UrlTemplate _value;

  @override
  UrlTemplate call({
    Object? id,
    Object? type,
    Object? className,
    Object? endpoints,
    Object? metadata = _sentinel,
    Object? channels,
    Object? createdAt,
    Object? updatedAt,
    Object? channelConfig = _sentinel,
  }) {
    _value;
    return UrlTemplate.fromTrusted(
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
    );
  }
}

final class UrlTemplatePatch implements ZorphyPatch<UrlTemplate> {
  UrlTemplatePatch({
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String> type = const PatchValue.unchanged(),
    PatchValue<String> className = const PatchValue.unchanged(),
    PatchValue<List<UrlEndpoint>> endpoints = const PatchValue.unchanged(),
    PatchValue<Object?> metadata = const PatchValue.unchanged(),
    PatchValue<List<Channel>> channels = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
    PatchValue<ChannelConfig?> channelConfig = const PatchValue.unchanged(),
  }) : id = id,
       type = type,
       className = className,
       endpoints = endpoints,
       metadata = metadata,
       channels = channels,
       createdAt = createdAt,
       updatedAt = updatedAt,
       channelConfig = channelConfig;

  final PatchValue<String> id;

  final PatchValue<String> type;

  final PatchValue<String> className;

  final PatchValue<List<UrlEndpoint>> endpoints;

  final PatchValue<Object?> metadata;

  final PatchValue<List<Channel>> channels;

  final PatchValue<DateTime> createdAt;

  final PatchValue<DateTime> updatedAt;

  final PatchValue<ChannelConfig?> channelConfig;

  UrlTemplatePatch withId(String value) {
    return UrlTemplatePatch(
      id: PatchValue.set(value),
      type: this.type,
      className: this.className,
      endpoints: this.endpoints,
      metadata: this.metadata,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      channelConfig: this.channelConfig,
    );
  }

  UrlTemplatePatch withType(String value) {
    return UrlTemplatePatch(
      id: this.id,
      type: PatchValue.set(value),
      className: this.className,
      endpoints: this.endpoints,
      metadata: this.metadata,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      channelConfig: this.channelConfig,
    );
  }

  UrlTemplatePatch withClassName(String value) {
    return UrlTemplatePatch(
      id: this.id,
      type: this.type,
      className: PatchValue.set(value),
      endpoints: this.endpoints,
      metadata: this.metadata,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      channelConfig: this.channelConfig,
    );
  }

  UrlTemplatePatch withEndpoints(List<UrlEndpoint> value) {
    return UrlTemplatePatch(
      id: this.id,
      type: this.type,
      className: this.className,
      endpoints: PatchValue.set(value),
      metadata: this.metadata,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      channelConfig: this.channelConfig,
    );
  }

  UrlTemplatePatch withMetadata(Object? value) {
    return UrlTemplatePatch(
      id: this.id,
      type: this.type,
      className: this.className,
      endpoints: this.endpoints,
      metadata: PatchValue.set(value),
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      channelConfig: this.channelConfig,
    );
  }

  UrlTemplatePatch withChannels(List<Channel> value) {
    return UrlTemplatePatch(
      id: this.id,
      type: this.type,
      className: this.className,
      endpoints: this.endpoints,
      metadata: this.metadata,
      channels: PatchValue.set(value),
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      channelConfig: this.channelConfig,
    );
  }

  UrlTemplatePatch withCreatedAt(DateTime value) {
    return UrlTemplatePatch(
      id: this.id,
      type: this.type,
      className: this.className,
      endpoints: this.endpoints,
      metadata: this.metadata,
      channels: this.channels,
      createdAt: PatchValue.set(value),
      updatedAt: this.updatedAt,
      channelConfig: this.channelConfig,
    );
  }

  UrlTemplatePatch withUpdatedAt(DateTime value) {
    return UrlTemplatePatch(
      id: this.id,
      type: this.type,
      className: this.className,
      endpoints: this.endpoints,
      metadata: this.metadata,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: PatchValue.set(value),
      channelConfig: this.channelConfig,
    );
  }

  UrlTemplatePatch withChannelConfig(ChannelConfig? value) {
    return UrlTemplatePatch(
      id: this.id,
      type: this.type,
      className: this.className,
      endpoints: this.endpoints,
      metadata: this.metadata,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      channelConfig: PatchValue.set(value),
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
        channelConfig.isUnchanged;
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
            ? UrlTemplate.idPointer
            : '${UrlTemplate.idPointer}$pointer',
      );
    }
    for (final pointer in this.type.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlTemplate.typePointer
            : '${UrlTemplate.typePointer}$pointer',
      );
    }
    for (final pointer in this.className.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlTemplate.classNamePointer
            : '${UrlTemplate.classNamePointer}$pointer',
      );
    }
    for (final pointer in this.endpoints.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlTemplate.endpointsPointer
            : '${UrlTemplate.endpointsPointer}$pointer',
      );
    }
    for (final pointer in this.metadata.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlTemplate.metadataPointer
            : '${UrlTemplate.metadataPointer}$pointer',
      );
    }
    for (final pointer in this.channels.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlTemplate.channelsPointer
            : '${UrlTemplate.channelsPointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlTemplate.createdAtPointer
            : '${UrlTemplate.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlTemplate.updatedAtPointer
            : '${UrlTemplate.updatedAtPointer}$pointer',
      );
    }
    for (final pointer in this.channelConfig.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlTemplate.channelConfigPointer
            : '${UrlTemplate.channelConfigPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  UrlTemplate apply(covariant UrlTemplate target) {
    if (isEmpty) return target;
    return target.copyWith(
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      type: this.type.isUnchanged ? target.type : this.type.valueOrNull,
      className: this.className.isUnchanged
          ? target.className
          : this.className.valueOrNull,
      endpoints: this.endpoints.isUnchanged
          ? target.endpoints
          : this.endpoints.isDelta
          ? this.endpoints.deltaOrNull!.apply(target.endpoints)
          : this.endpoints.valueOrNull,
      metadata: this.metadata.isUnchanged
          ? target.metadata
          : this.metadata.valueOrNull,
      channels: this.channels.isUnchanged
          ? target.channels
          : this.channels.isDelta
          ? this.channels.deltaOrNull!.apply(target.channels)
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
    );
  }

  @override
  UrlTemplatePatch compose(ZorphyPatch<UrlTemplate> next) {
    if (next.isEmpty) return this;
    if (next is! UrlTemplatePatch) {
      throw ArgumentError.value(
        next,
        'next',
        'UrlTemplatePatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return UrlTemplatePatch(
      id: next.id.isUnchanged ? this.id : next.id,
      type: next.type.isUnchanged ? this.type : next.type,
      className: next.className.isUnchanged ? this.className : next.className,
      endpoints: next.endpoints.isUnchanged
          ? this.endpoints
          : next.endpoints.isSet
          ? next.endpoints
          : this.endpoints.isUnchanged
          ? next.endpoints
          : this.endpoints.isDelta
          ? PatchValue.delta(
              this.endpoints.deltaOrNull!.compose(next.endpoints.deltaOrNull!),
            )
          : PatchValue.set(
              next.endpoints.deltaOrNull!.apply(this.endpoints.valueOrNull!),
            ),
      metadata: next.metadata.isUnchanged ? this.metadata : next.metadata,
      channels: next.channels.isUnchanged
          ? this.channels
          : next.channels.isSet
          ? next.channels
          : this.channels.isUnchanged
          ? next.channels
          : this.channels.isDelta
          ? PatchValue.delta(
              this.channels.deltaOrNull!.compose(next.channels.deltaOrNull!),
            )
          : PatchValue.set(
              next.channels.deltaOrNull!.apply(this.channels.valueOrNull!),
            ),
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
      channelConfig: next.channelConfig.isUnchanged
          ? this.channelConfig
          : next.channelConfig,
    );
  }

  @override
  UrlTemplatePatch invert(UrlTemplate before) {
    return UrlTemplatePatch(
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
          : this.endpoints.isDelta
          ? PatchValue.delta(
              this.endpoints.deltaOrNull!.invert(before.endpoints),
            )
          : PatchValue.set(before.endpoints),
      metadata: this.metadata.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.metadata),
      channels: this.channels.isUnchanged
          ? const PatchValue.unchanged()
          : this.channels.isDelta
          ? PatchValue.delta(this.channels.deltaOrNull!.invert(before.channels))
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
    if (this.endpoints.isDelta)
      wire['endpoints'] =
          (this.endpoints.deltaOrNull! as ListPatchDelta<UrlEndpoint>)
              .mapElements((element) => element.toWire())
              .toWire();
    if (this.metadata.isSet) wire['metadata'] = this.metadata.valueOrNull;
    if (this.channels.isSet)
      wire['channels'] = this.channels.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.channels.isDelta)
      wire['channels'] = (this.channels.deltaOrNull! as ListPatchDelta<Channel>)
          .mapElements((element) => element.toWire())
          .toWire();
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    if (this.channelConfig.isSet)
      wire['channelConfig'] = this.channelConfig.valueOrNull?.toWire();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'UrlTemplate',
      'patchKind': 'UrlTemplate',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static UrlTemplatePatch diff(UrlTemplate previous, UrlTemplate next) {
    if (identical(previous, next)) return UrlTemplatePatch();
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
        ? PatchValue<List<UrlEndpoint>>.delta(
            ListPatchDelta.diffKeyed(
              previous.endpoints,
              next.endpoints,
              keyOf: (element) => element.principalKey,
            ),
          )
        : const PatchValue<List<UrlEndpoint>>.unchanged();
    final patch_metadata = previous.metadata != next.metadata
        ? PatchValue<Object?>.set(next.metadata)
        : const PatchValue<Object?>.unchanged();
    final patch_channels =
        !zorphyCollectionEquals(previous.channels, next.channels)
        ? PatchValue<List<Channel>>.delta(
            ListPatchDelta.diffKeyed(
              previous.channels,
              next.channels,
              keyOf: (element) => element.principalKey,
            ),
          )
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
    return UrlTemplatePatch(
      id: patch_id,
      type: patch_type,
      className: patch_className,
      endpoints: patch_endpoints,
      metadata: patch_metadata,
      channels: patch_channels,
      createdAt: patch_createdAt,
      updatedAt: patch_updatedAt,
      channelConfig: patch_channelConfig,
    );
  }

  static ZorphyBoundaryResult<UrlTemplatePatch> fromWire(
    Map<String, Object?> raw,
  ) {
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
        if (rawValue is List) {
          final decoded = ZorphyPatchWire.listValue<UrlEndpoint>(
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
                  : UrlEndpoint.fromWire(map).fold<UrlEndpoint?>(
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
              : PatchValue<List<UrlEndpoint>>.set(decoded);
        }
        if (rawValue is Map) {
          final decoded = ZorphyPatchWire.listDelta<UrlEndpoint>(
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
                  : UrlEndpoint.fromWire(map).fold<UrlEndpoint?>(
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
              : PatchValue<List<UrlEndpoint>>.delta(decoded);
        }
        violations.add(
          FieldViolation(
            path: '$prefix/endpoints',
            expected: 'List<Object?> or a list delta',
            actual: ZorphyPatchWire.describe(rawValue),
          ),
        );
        return null;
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
        if (rawValue is List) {
          final decoded = ZorphyPatchWire.listValue<Channel>(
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
                  : Channel.fromWire(map).fold<Channel?>((decoded) => decoded, (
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
              : PatchValue<List<Channel>>.set(decoded);
        }
        if (rawValue is Map) {
          final decoded = ZorphyPatchWire.listDelta<Channel>(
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
                  : Channel.fromWire(map).fold<Channel?>((decoded) => decoded, (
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
              : PatchValue<List<Channel>>.delta(decoded);
        }
        violations.add(
          FieldViolation(
            path: '$prefix/channels',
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
              : ChannelConfig.fromWire(map)
                    .fold<ChannelConfig?>((decoded) => decoded, (error) {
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
    if (violations.isNotEmpty) {
      return BoundaryErr<UrlTemplatePatch>(
        targetType: 'UrlTemplatePatch',
        violations: violations,
      );
    }
    return BoundaryOk<UrlTemplatePatch>(
      UrlTemplatePatch(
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
      ),
    );
  }
}

class UrlTemplateMockData {
  UrlTemplateMockData._();

  static UrlTemplate single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'UrlTemplateMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UrlTemplate.fromTrusted(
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
    );
  }

  static UrlTemplate? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UrlTemplate> list({int count = 10}) {
    return List<UrlTemplate>.generate(count, (index) => single(seed: index));
  }

  static UrlTemplatePatch samplePatch() {
    var patch = UrlTemplatePatch();
    patch = patch.withId('id-${0}');
    patch = patch.withType('type-${0}');
    patch = patch.withClassName('classname-${0}');
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    return patch;
  }
}

class UrlTemplateWireFixtures {
  UrlTemplateWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UrlTemplateMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('type'));
    maps.add(Map<String, Object?>.of(base)..['type'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('className'));
    maps.add(Map<String, Object?>.of(base)..['className'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('endpoints'));
    maps.add(Map<String, Object?>.of(base)..['endpoints'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('channels'));
    maps.add(Map<String, Object?>.of(base)..['channels'] = 'not-a-list');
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

/// Typed lenses over [UrlTemplate] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UrlTemplate.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UrlTemplateLenses {
  const UrlTemplateLenses();

  ZorphyLens<UrlTemplate, String> get id =>
      const ZorphyLens<UrlTemplate, String>(
        path: UrlTemplate.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(UrlTemplate root) => root.id;

  static UrlTemplate _setId(UrlTemplate root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<UrlTemplate, String> get type =>
      const ZorphyLens<UrlTemplate, String>(
        path: UrlTemplate.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(UrlTemplate root) => root.type;

  static UrlTemplate _setType(UrlTemplate root, String value) =>
      root.copyWith(type: value);

  ZorphyLens<UrlTemplate, String> get className =>
      const ZorphyLens<UrlTemplate, String>(
        path: UrlTemplate.classNamePointer,
        get: _getClassName,
        set: _setClassName,
      );

  static String _getClassName(UrlTemplate root) => root.className;

  static UrlTemplate _setClassName(UrlTemplate root, String value) =>
      root.copyWith(className: value);

  ZorphyLens<UrlTemplate, List<UrlEndpoint>> get endpoints =>
      const ZorphyLens<UrlTemplate, List<UrlEndpoint>>(
        path: UrlTemplate.endpointsPointer,
        get: _getEndpoints,
        set: _setEndpoints,
      );

  static List<UrlEndpoint> _getEndpoints(UrlTemplate root) => root.endpoints;

  static UrlTemplate _setEndpoints(UrlTemplate root, List<UrlEndpoint> value) =>
      root.copyWith(endpoints: value);

  ZorphyLens<UrlTemplate, Object?> get metadata =>
      const ZorphyLens<UrlTemplate, Object?>(
        path: UrlTemplate.metadataPointer,
        get: _getMetadata,
        set: _setMetadata,
      );

  static Object? _getMetadata(UrlTemplate root) => root.metadata;

  static UrlTemplate _setMetadata(UrlTemplate root, Object? value) =>
      root.copyWith(metadata: value);

  ZorphyLens<UrlTemplate, List<Channel>> get channels =>
      const ZorphyLens<UrlTemplate, List<Channel>>(
        path: UrlTemplate.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static List<Channel> _getChannels(UrlTemplate root) => root.channels;

  static UrlTemplate _setChannels(UrlTemplate root, List<Channel> value) =>
      root.copyWith(channels: value);

  ZorphyLens<UrlTemplate, DateTime> get createdAt =>
      const ZorphyLens<UrlTemplate, DateTime>(
        path: UrlTemplate.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(UrlTemplate root) => root.createdAt;

  static UrlTemplate _setCreatedAt(UrlTemplate root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<UrlTemplate, DateTime> get updatedAt =>
      const ZorphyLens<UrlTemplate, DateTime>(
        path: UrlTemplate.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(UrlTemplate root) => root.updatedAt;

  static UrlTemplate _setUpdatedAt(UrlTemplate root, DateTime value) =>
      root.copyWith(updatedAt: value);

  ZorphyLens<UrlTemplate, ChannelConfig?> get channelConfig =>
      const ZorphyLens<UrlTemplate, ChannelConfig?>(
        path: UrlTemplate.channelConfigPointer,
        get: _getChannelConfig,
        set: _setChannelConfig,
      );

  static ChannelConfig? _getChannelConfig(UrlTemplate root) =>
      root.channelConfig;

  static UrlTemplate _setChannelConfig(
    UrlTemplate root,
    ChannelConfig? value,
  ) => root.copyWith(channelConfig: value);
}

/// Typed field descriptors over [UrlTemplate] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UrlTemplateFields.all`.
abstract final class UrlTemplateFields {
  static const ZorphyField<UrlTemplate, String> id =
      ZorphyField<UrlTemplate, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: UrlTemplate.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<UrlTemplate, String> type =
      ZorphyField<UrlTemplate, String>(
        name: 'type',
        jsonKey: 'type',
        pointer: UrlTemplate.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<UrlTemplate, String> className =
      ZorphyField<UrlTemplate, String>(
        name: 'className',
        jsonKey: '_className_',
        pointer: UrlTemplate.classNamePointer,
        wireName: '_className_',
        get: _getClassName,
        set: _setClassName,
      );

  static const ZorphyField<UrlTemplate, List<UrlEndpoint>> endpoints =
      ZorphyField<UrlTemplate, List<UrlEndpoint>>(
        name: 'endpoints',
        jsonKey: 'endpoints',
        pointer: UrlTemplate.endpointsPointer,
        get: _getEndpoints,
        set: _setEndpoints,
      );

  static const ZorphyField<UrlTemplate, Object?> metadata =
      ZorphyField<UrlTemplate, Object?>(
        name: 'metadata',
        jsonKey: 'metadata',
        pointer: UrlTemplate.metadataPointer,
        get: _getMetadata,
        set: _setMetadata,
      );

  static const ZorphyField<UrlTemplate, List<Channel>> channels =
      ZorphyField<UrlTemplate, List<Channel>>(
        name: 'channels',
        jsonKey: 'channels',
        pointer: UrlTemplate.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static const ZorphyField<UrlTemplate, DateTime> createdAt =
      ZorphyField<UrlTemplate, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: UrlTemplate.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<UrlTemplate, DateTime> updatedAt =
      ZorphyField<UrlTemplate, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: UrlTemplate.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<UrlTemplate, ChannelConfig?> channelConfig =
      ZorphyField<UrlTemplate, ChannelConfig?>(
        name: 'channelConfig',
        jsonKey: 'channelConfig',
        pointer: UrlTemplate.channelConfigPointer,
        get: _getChannelConfig,
        set: _setChannelConfig,
      );

  static final List<ZorphyField<UrlTemplate, Object?>> all = List.unmodifiable([
    id.asObject,
    type.asObject,
    className.asObject,
    endpoints.asObject,
    metadata.asObject,
    channels.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    channelConfig.asObject,
  ]);

  static String _getId(UrlTemplate root) => root.id;

  static UrlTemplate _setId(UrlTemplate root, String value) =>
      root.copyWith(id: value);

  static String _getType(UrlTemplate root) => root.type;

  static UrlTemplate _setType(UrlTemplate root, String value) =>
      root.copyWith(type: value);

  static String _getClassName(UrlTemplate root) => root.className;

  static UrlTemplate _setClassName(UrlTemplate root, String value) =>
      root.copyWith(className: value);

  static List<UrlEndpoint> _getEndpoints(UrlTemplate root) => root.endpoints;

  static UrlTemplate _setEndpoints(UrlTemplate root, List<UrlEndpoint> value) =>
      root.copyWith(endpoints: value);

  static Object? _getMetadata(UrlTemplate root) => root.metadata;

  static UrlTemplate _setMetadata(UrlTemplate root, Object? value) =>
      root.copyWith(metadata: value);

  static List<Channel> _getChannels(UrlTemplate root) => root.channels;

  static UrlTemplate _setChannels(UrlTemplate root, List<Channel> value) =>
      root.copyWith(channels: value);

  static DateTime _getCreatedAt(UrlTemplate root) => root.createdAt;

  static UrlTemplate _setCreatedAt(UrlTemplate root, DateTime value) =>
      root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(UrlTemplate root) => root.updatedAt;

  static UrlTemplate _setUpdatedAt(UrlTemplate root, DateTime value) =>
      root.copyWith(updatedAt: value);

  static ChannelConfig? _getChannelConfig(UrlTemplate root) =>
      root.channelConfig;

  static UrlTemplate _setChannelConfig(
    UrlTemplate root,
    ChannelConfig? value,
  ) => root.copyWith(channelConfig: value);
}

/// The reflection-free descriptor for [UrlTemplate] (issue #251).
final class _UrlTemplateDescriptor
    implements
        ZorphySingleKeyDescriptor<UrlTemplate>,
        ZorphyPatchWireDecodable<UrlTemplate>,
        ZorphyKeyMapDigestible<UrlTemplate>,
        ZorphySingleKeyDigestible<UrlTemplate> {
  const _UrlTemplateDescriptor._();

  String get typeName {
    return 'UrlTemplate';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<UrlTemplate, Object?>> get principalKeyFields {
    return [
      Field<UrlTemplate, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  Field<UrlTemplate, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(UrlTemplate entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(UrlTemplate entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'UrlTemplate',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(UrlTemplate entity) {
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

  Object? keyComponent(UrlTemplate entity, String field) {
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
          path: UrlTemplate.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'UrlTemplate',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<UrlTemplate, Object?>> get fields {
    return [
      Field<UrlTemplate, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      Field<UrlTemplate, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      Field<UrlTemplate, Object?>(
        'className',
        (entity) => entity.className,
        (entity, value) => entity.copyWith(className: value as String),
      ),
      Field<UrlTemplate, Object?>(
        'endpoints',
        (entity) => entity.endpoints,
        (entity, value) =>
            entity.copyWith(endpoints: value as List<UrlEndpoint>),
      ),
      Field<UrlTemplate, Object?>(
        'metadata',
        (entity) => entity.metadata,
        (entity, value) => entity.copyWith(metadata: value),
      ),
      Field<UrlTemplate, Object?>(
        'channels',
        (entity) => entity.channels,
        (entity, value) => entity.copyWith(channels: value as List<Channel>),
      ),
      Field<UrlTemplate, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      Field<UrlTemplate, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      Field<UrlTemplate, Object?>(
        'channelConfig',
        (entity) => entity.channelConfig,
        (entity, value) =>
            entity.copyWith(channelConfig: value as ChannelConfig?),
      ),
    ];
  }

  List<ZorphyIndex<UrlTemplate>> get indexes {
    return const <ZorphyIndex<UrlTemplate>>[];
  }

  ZorphyPatch<UrlTemplate> diff(UrlTemplate previous, UrlTemplate next) {
    return UrlTemplatePatch.diff(previous, next);
  }

  UrlTemplate applyPatch(UrlTemplate entity, ZorphyPatch<UrlTemplate> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(UrlTemplate entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UrlTemplate> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UrlTemplate.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<UrlTemplate>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return UrlTemplatePatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<UrlTemplate>>>(
          (value) => BoundaryOk<ZorphyPatch<UrlTemplate>>(value),
          (error) => BoundaryErr<ZorphyPatch<UrlTemplate>>(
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

  Object principalKeyOf(UrlTemplate entity) {
    return entity.id;
  }

  Field<UrlTemplate, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<UrlTemplate> a,
    ZorphyPatch<UrlTemplate> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<UrlTemplate> composePatches(
    ZorphyPatch<UrlTemplate> base,
    ZorphyPatch<UrlTemplate> next,
  ) {
    return base.compose(next);
  }
}
