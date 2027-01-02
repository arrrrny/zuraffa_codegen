// dart format width=80
part of 'update_url_endpoint_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class UpdateUrlEndpointVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateUrlEndpointVariables.fromTrusted({
    required this.id,
    required this.input,
  });

  final String id;

  final UpdateUrlEndpointInput input;

  static const UpdateUrlEndpointVariablesLenses lenses =
      UpdateUrlEndpointVariablesLenses();

  static const ZorphyValueDescriptor<UpdateUrlEndpointVariables> descriptor =
      _UpdateUrlEndpointVariablesDescriptor._();

  static const String idPointer = '/id';

  static const String inputPointer = '/input';

  UpdateUrlEndpointVariablesCopyWith get copyWith =>
      _UpdateUrlEndpointVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateUrlEndpointVariables &&
        this.id == other.id &&
        this.input == other.input;
  }

  @override
  int get hashCode => Object.hashAll([id, input]);

  @override
  String toString() => 'UpdateUrlEndpointVariables(id: ${id}, input: ${input})';

  static ZorphyBoundaryResult<UpdateUrlEndpointVariables> fromWire(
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
      return BoundaryErr<UpdateUrlEndpointVariables>(
        targetType: 'UpdateUrlEndpointVariables',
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
        if (!<String>{'id', 'input'}.contains(key)) {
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
    final Object? raw_input = rawMap['input'];
    UpdateUrlEndpointInput? _input;
    final map_input = _boundaryObject(raw_input, inputPointer, violations);
    if (map_input != null) {
      UpdateUrlEndpointInput.fromWire(
        map_input,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _input = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, inputPointer)),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateUrlEndpointVariables>(
        targetType: 'UpdateUrlEndpointVariables',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateUrlEndpointVariables>(
      UpdateUrlEndpointVariables.fromTrusted(id: _id!, input: _input!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateUrlEndpointVariables',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['input'] = this.input.toWire(depth: depth + 1, maxDepth: maxDepth);
    return map;
  }

  static ZorphyBoundaryResult<UpdateUrlEndpointVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateUrlEndpointVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateUrlEndpointVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateUrlEndpointVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      idPointer => ZorphyLens<UpdateUrlEndpointVariables, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      inputPointer => ZorphyLens<UpdateUrlEndpointVariables, Object?>(
        path: inputPointer,
        get: (root) => root.input,
        set: (root, value) =>
            root.copyWith(input: value as UpdateUrlEndpointInput),
      ),
      _ => null,
    };
  }
}

abstract interface class UpdateUrlEndpointVariablesCopyWith {
  UpdateUrlEndpointVariables call({String? id, UpdateUrlEndpointInput? input});
}

final class _UpdateUrlEndpointVariablesCopyWith
    implements UpdateUrlEndpointVariablesCopyWith {
  const _UpdateUrlEndpointVariablesCopyWith(this._value);

  final UpdateUrlEndpointVariables _value;

  @override
  UpdateUrlEndpointVariables call({Object? id, Object? input}) {
    _value;
    return UpdateUrlEndpointVariables.fromTrusted(
      id: id == null ? _value.id : id as String,
      input: input == null ? _value.input : input as UpdateUrlEndpointInput,
    );
  }
}

class UpdateUrlEndpointVariablesMockData {
  UpdateUrlEndpointVariablesMockData._();

  static UpdateUrlEndpointVariables single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateUrlEndpointVariablesMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateUrlEndpointVariables.fromTrusted(
      id: 'id-${seed}',
      input: UpdateUrlEndpointInputMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static UpdateUrlEndpointVariables? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateUrlEndpointVariables> list({int count = 10}) {
    return List<UpdateUrlEndpointVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateUrlEndpointVariablesWireFixtures {
  UpdateUrlEndpointVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateUrlEndpointVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('input'));
    return maps;
  }
}

final class UpdateUrlEndpointData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateUrlEndpointData.fromTrusted({required this.updateUrlEndpoint});

  final UpdateUrlEndpointDataUpdateUrlEndpoint updateUrlEndpoint;

  static const UpdateUrlEndpointDataLenses lenses =
      UpdateUrlEndpointDataLenses();

  static const ZorphyValueDescriptor<UpdateUrlEndpointData> descriptor =
      _UpdateUrlEndpointDataDescriptor._();

  static const String updateUrlEndpointPointer = '/updateUrlEndpoint';

  UpdateUrlEndpointDataCopyWith get copyWith =>
      _UpdateUrlEndpointDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateUrlEndpointData &&
        this.updateUrlEndpoint == other.updateUrlEndpoint;
  }

  @override
  int get hashCode => Object.hashAll([updateUrlEndpoint]);

  @override
  String toString() =>
      'UpdateUrlEndpointData(updateUrlEndpoint: ${updateUrlEndpoint})';

  static ZorphyBoundaryResult<UpdateUrlEndpointData> fromWire(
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
      return BoundaryErr<UpdateUrlEndpointData>(
        targetType: 'UpdateUrlEndpointData',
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
        if (!<String>{'updateUrlEndpoint'}.contains(key)) {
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
    final Object? raw_updateUrlEndpoint = rawMap['updateUrlEndpoint'];
    UpdateUrlEndpointDataUpdateUrlEndpoint? _updateUrlEndpoint;
    final map_updateUrlEndpoint = _boundaryObject(
      raw_updateUrlEndpoint,
      updateUrlEndpointPointer,
      violations,
    );
    if (map_updateUrlEndpoint != null) {
      UpdateUrlEndpointDataUpdateUrlEndpoint.fromWire(
        map_updateUrlEndpoint,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _updateUrlEndpoint = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, updateUrlEndpointPointer),
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateUrlEndpointData>(
        targetType: 'UpdateUrlEndpointData',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateUrlEndpointData>(
      UpdateUrlEndpointData.fromTrusted(updateUrlEndpoint: _updateUrlEndpoint!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateUrlEndpointData',
      );
    }
    final map = <String, Object?>{};
    map['updateUrlEndpoint'] = this.updateUrlEndpoint.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    return map;
  }

  static ZorphyBoundaryResult<UpdateUrlEndpointData> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateUrlEndpointData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateUrlEndpointData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateUrlEndpointData, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/updateUrlEndpoint/')) {
        final nested = UpdateUrlEndpointDataUpdateUrlEndpoint.resolvePath(
          remainder,
        );
        if (nested == null) return null;
        return ZorphyLens<
              UpdateUrlEndpointData,
              UpdateUrlEndpointDataUpdateUrlEndpoint
            >(
              path: updateUrlEndpointPointer,
              get: (root) => root.updateUrlEndpoint,
              set: (root, value) => root.copyWith(updateUrlEndpoint: value),
            )
            .then(nested);
      }
    }
    return switch (pointer) {
      updateUrlEndpointPointer => ZorphyLens<UpdateUrlEndpointData, Object?>(
        path: updateUrlEndpointPointer,
        get: (root) => root.updateUrlEndpoint,
        set: (root, value) => root.copyWith(
          updateUrlEndpoint: value as UpdateUrlEndpointDataUpdateUrlEndpoint,
        ),
      ),
      _ => null,
    };
  }
}

abstract interface class UpdateUrlEndpointDataCopyWith {
  UpdateUrlEndpointData call({
    UpdateUrlEndpointDataUpdateUrlEndpoint? updateUrlEndpoint,
  });
}

final class _UpdateUrlEndpointDataCopyWith
    implements UpdateUrlEndpointDataCopyWith {
  const _UpdateUrlEndpointDataCopyWith(this._value);

  final UpdateUrlEndpointData _value;

  @override
  UpdateUrlEndpointData call({Object? updateUrlEndpoint}) {
    _value;
    return UpdateUrlEndpointData.fromTrusted(
      updateUrlEndpoint: updateUrlEndpoint == null
          ? _value.updateUrlEndpoint
          : updateUrlEndpoint as UpdateUrlEndpointDataUpdateUrlEndpoint,
    );
  }
}

class UpdateUrlEndpointDataMockData {
  UpdateUrlEndpointDataMockData._();

  static UpdateUrlEndpointData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateUrlEndpointDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateUrlEndpointData.fromTrusted(
      updateUrlEndpoint: UpdateUrlEndpointDataUpdateUrlEndpointMockData.single(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static UpdateUrlEndpointData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateUrlEndpointData> list({int count = 10}) {
    return List<UpdateUrlEndpointData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateUrlEndpointDataWireFixtures {
  UpdateUrlEndpointDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateUrlEndpointDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('updateUrlEndpoint'));
    return maps;
  }
}

final class UpdateUrlEndpointDataUpdateUrlEndpoint
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  UpdateUrlEndpointDataUpdateUrlEndpoint.fromTrusted({
    required this.id,
    required this.name,
    required this.urlPattern,
    List<String>? pathPatterns,
    required this.version,
    this.channel,
    required this.priority,
    required this.patternType,
    required this.spaceEncoding,
    this.parameterMappings,
    this.additionalParams,
    this.queryFormat,
    this.maxQueryLength,
    required this.isParsedOnClient,
    required this.requiresHtml,
    this.pageType,
    required this.useSparkUrlForParsing,
    required this.forceRefresh,
    this.clientType,
    this.userAgent,
    this.globalSlots,
    this.body,
    this.headers,
    this.cookies,
    this.requestType,
    this.responseType,
    this.timeout,
    this.payloadType,
    this.urlCleaner,
    this.countryCode,
    this.channelSlug,
    required List<UpdateUrlEndpointDataUpdateUrlEndpointChannels> channels,
    List<UpdateUrlEndpointDataUpdateUrlEndpointParsers>? parsers,
    this.template,
    required this.createdAt,
    required this.updatedAt,
  }) : pathPatterns = pathPatterns == null
           ? null
           : List<String>.unmodifiable(pathPatterns),
       channels =
           List<UpdateUrlEndpointDataUpdateUrlEndpointChannels>.unmodifiable(
             channels,
           ),
       parsers = parsers == null
           ? null
           : List<UpdateUrlEndpointDataUpdateUrlEndpointParsers>.unmodifiable(
               parsers,
             );

  final String id;

  final String name;

  final String urlPattern;

  final List<String>? pathPatterns;

  final int version;

  final UrlChannel? channel;

  final int priority;

  final UrlPatternType patternType;

  final SpaceEncoding spaceEncoding;

  final Object? parameterMappings;

  final Object? additionalParams;

  final String? queryFormat;

  final int? maxQueryLength;

  final bool isParsedOnClient;

  final bool requiresHtml;

  final String? pageType;

  final bool useSparkUrlForParsing;

  final bool forceRefresh;

  final HttpClientType? clientType;

  final UserAgentType? userAgent;

  final Object? globalSlots;

  final Object? body;

  final Object? headers;

  final Object? cookies;

  final RequestType? requestType;

  final HttpResponseType? responseType;

  final int? timeout;

  final HttpPayload? payloadType;

  final UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner? urlCleaner;

  final String? countryCode;

  final String? channelSlug;

  final List<UpdateUrlEndpointDataUpdateUrlEndpointChannels> channels;

  final List<UpdateUrlEndpointDataUpdateUrlEndpointParsers>? parsers;

  final UpdateUrlEndpointDataUpdateUrlEndpointTemplate? template;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const UpdateUrlEndpointDataUpdateUrlEndpointLenses lenses =
      UpdateUrlEndpointDataUpdateUrlEndpointLenses();

  static const ZorphyValueDescriptor<UpdateUrlEndpointDataUpdateUrlEndpoint>
  descriptor = _UpdateUrlEndpointDataUpdateUrlEndpointDescriptor._();

  static const String idPointer = '/id';

  static const String namePointer = '/name';

  static const String urlPatternPointer = '/urlPattern';

  static const String pathPatternsPointer = '/pathPatterns';

  static const String versionPointer = '/version';

  static const String channelPointer = '/channel';

  static const String priorityPointer = '/priority';

  static const String patternTypePointer = '/patternType';

  static const String spaceEncodingPointer = '/spaceEncoding';

  static const String parameterMappingsPointer = '/parameterMappings';

  static const String additionalParamsPointer = '/additionalParams';

  static const String queryFormatPointer = '/queryFormat';

  static const String maxQueryLengthPointer = '/maxQueryLength';

  static const String isParsedOnClientPointer = '/isParsedOnClient';

  static const String requiresHtmlPointer = '/requiresHtml';

  static const String pageTypePointer = '/pageType';

  static const String useSparkUrlForParsingPointer = '/useSparkUrlForParsing';

  static const String forceRefreshPointer = '/forceRefresh';

  static const String clientTypePointer = '/clientType';

  static const String userAgentPointer = '/userAgent';

  static const String globalSlotsPointer = '/globalSlots';

  static const String bodyPointer = '/body';

  static const String headersPointer = '/headers';

  static const String cookiesPointer = '/cookies';

  static const String requestTypePointer = '/requestType';

  static const String responseTypePointer = '/responseType';

  static const String timeoutPointer = '/timeout';

  static const String payloadTypePointer = '/payloadType';

  static const String urlCleanerPointer = '/urlCleaner';

  static const String countryCodePointer = '/countryCode';

  static const String channelSlugPointer = '/channelSlug';

  static const String channelsPointer = '/channels';

  static const String parsersPointer = '/parsers';

  static const String templatePointer = '/template';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  UpdateUrlEndpointDataUpdateUrlEndpointCopyWith get copyWith =>
      _UpdateUrlEndpointDataUpdateUrlEndpointCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateUrlEndpointDataUpdateUrlEndpoint &&
        this.id == other.id &&
        this.name == other.name &&
        this.urlPattern == other.urlPattern &&
        ZorphyCollections.equals(this.pathPatterns, other.pathPatterns) &&
        this.version == other.version &&
        this.channel == other.channel &&
        this.priority == other.priority &&
        this.patternType == other.patternType &&
        this.spaceEncoding == other.spaceEncoding &&
        this.parameterMappings == other.parameterMappings &&
        this.additionalParams == other.additionalParams &&
        this.queryFormat == other.queryFormat &&
        this.maxQueryLength == other.maxQueryLength &&
        this.isParsedOnClient == other.isParsedOnClient &&
        this.requiresHtml == other.requiresHtml &&
        this.pageType == other.pageType &&
        this.useSparkUrlForParsing == other.useSparkUrlForParsing &&
        this.forceRefresh == other.forceRefresh &&
        this.clientType == other.clientType &&
        this.userAgent == other.userAgent &&
        this.globalSlots == other.globalSlots &&
        this.body == other.body &&
        this.headers == other.headers &&
        this.cookies == other.cookies &&
        this.requestType == other.requestType &&
        this.responseType == other.responseType &&
        this.timeout == other.timeout &&
        this.payloadType == other.payloadType &&
        this.urlCleaner == other.urlCleaner &&
        this.countryCode == other.countryCode &&
        this.channelSlug == other.channelSlug &&
        ZorphyCollections.equals(this.channels, other.channels) &&
        ZorphyCollections.equals(this.parsers, other.parsers) &&
        this.template == other.template &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    name,
    urlPattern,
    ZorphyCollections.hash(pathPatterns),
    version,
    channel,
    priority,
    patternType,
    spaceEncoding,
    parameterMappings,
    additionalParams,
    queryFormat,
    maxQueryLength,
    isParsedOnClient,
    requiresHtml,
    pageType,
    useSparkUrlForParsing,
    forceRefresh,
    clientType,
    userAgent,
    globalSlots,
    body,
    headers,
    cookies,
    requestType,
    responseType,
    timeout,
    payloadType,
    urlCleaner,
    countryCode,
    channelSlug,
    ZorphyCollections.hash(channels),
    ZorphyCollections.hash(parsers),
    template,
    createdAt,
    updatedAt,
  ]);

  @override
  String toString() =>
      'UpdateUrlEndpointDataUpdateUrlEndpoint(id: ${id}, name: ${name}, urlPattern: ${urlPattern}, pathPatterns: ${pathPatterns}, version: ${version}, channel: ${channel}, priority: ${priority}, patternType: ${patternType}, spaceEncoding: ${spaceEncoding}, parameterMappings: ${parameterMappings}, additionalParams: ${additionalParams}, queryFormat: ${queryFormat}, maxQueryLength: ${maxQueryLength}, isParsedOnClient: ${isParsedOnClient}, requiresHtml: ${requiresHtml}, pageType: ${pageType}, useSparkUrlForParsing: ${useSparkUrlForParsing}, forceRefresh: ${forceRefresh}, clientType: ${clientType}, userAgent: ${userAgent}, globalSlots: ${globalSlots}, body: ${body}, headers: ${headers}, cookies: ${cookies}, requestType: ${requestType}, responseType: ${responseType}, timeout: ${timeout}, payloadType: ${payloadType}, urlCleaner: ${urlCleaner}, countryCode: ${countryCode}, channelSlug: ${channelSlug}, channels: ${channels}, parsers: ${parsers}, template: ${template}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<UpdateUrlEndpointDataUpdateUrlEndpoint> fromWire(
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
      return BoundaryErr<UpdateUrlEndpointDataUpdateUrlEndpoint>(
        targetType: 'UpdateUrlEndpointDataUpdateUrlEndpoint',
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
          'name',
          'urlPattern',
          'pathPatterns',
          'version',
          'channel',
          'priority',
          'patternType',
          'spaceEncoding',
          'parameterMappings',
          'additionalParams',
          'queryFormat',
          'maxQueryLength',
          'isParsedOnClient',
          'requiresHtml',
          'pageType',
          'useSparkUrlForParsing',
          'forceRefresh',
          'clientType',
          'userAgent',
          'globalSlots',
          'body',
          'headers',
          'cookies',
          'requestType',
          'responseType',
          'timeout',
          'payloadType',
          'urlCleaner',
          'countryCode',
          'channelSlug',
          'channels',
          'parsers',
          'template',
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
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_urlPattern = rawMap['urlPattern'];
    final String? _urlPattern = _boundaryAs<String>(
      raw_urlPattern,
      urlPatternPointer,
      violations,
    );
    final Object? raw_pathPatterns = rawMap['pathPatterns'];
    List<String>? _pathPatterns;
    if (raw_pathPatterns != null) {
      final list_pathPatterns = _boundaryList(
        raw_pathPatterns,
        pathPatternsPointer,
        violations,
      );
      if (list_pathPatterns != null) {
        final decoded_pathPatterns = <String>[];
        for (var i = 0; i < list_pathPatterns.length; i++) {
          final path_pathPatterns = pathPatternsPointer + '[$i]';
          final element_pathPatterns = _boundaryAs<String>(
            list_pathPatterns[i],
            path_pathPatterns,
            violations,
          );
          if (element_pathPatterns != null) {
            decoded_pathPatterns.add(element_pathPatterns);
          }
        }
        _pathPatterns = decoded_pathPatterns;
      }
    }
    final Object? raw_version = rawMap['version'];
    final int? _version = _boundaryAs<int>(
      raw_version,
      versionPointer,
      violations,
    );
    final Object? raw_channel = rawMap['channel'];
    UrlChannel? _channel;
    if (raw_channel != null) {
      _channel = _boundaryEnumFromWire<UrlChannel>(
        UrlChannel.values,
        raw_channel,
        (v) => UrlChannel.fromWire(v),
        channelPointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_priority = rawMap['priority'];
    final int? _priority = _boundaryAs<int>(
      raw_priority,
      priorityPointer,
      violations,
    );
    final Object? raw_patternType = rawMap['patternType'];
    final UrlPatternType? _patternType = _boundaryEnumFromWire<UrlPatternType>(
      UrlPatternType.values,
      raw_patternType,
      (v) => UrlPatternType.fromWire(v),
      patternTypePointer,
      violations,
      mode: mode,
    );
    final Object? raw_spaceEncoding = rawMap['spaceEncoding'];
    final SpaceEncoding? _spaceEncoding = _boundaryEnumFromWire<SpaceEncoding>(
      SpaceEncoding.values,
      raw_spaceEncoding,
      (v) => SpaceEncoding.fromWire(v),
      spaceEncodingPointer,
      violations,
      mode: mode,
    );
    final Object? raw_parameterMappings = rawMap['parameterMappings'];
    Object? _parameterMappings;
    if (raw_parameterMappings != null) {
      _parameterMappings = _boundaryAs<Object>(
        raw_parameterMappings,
        parameterMappingsPointer,
        violations,
      );
    }
    final Object? raw_additionalParams = rawMap['additionalParams'];
    Object? _additionalParams;
    if (raw_additionalParams != null) {
      _additionalParams = _boundaryAs<Object>(
        raw_additionalParams,
        additionalParamsPointer,
        violations,
      );
    }
    final Object? raw_queryFormat = rawMap['queryFormat'];
    String? _queryFormat;
    if (raw_queryFormat != null) {
      _queryFormat = _boundaryAs<String>(
        raw_queryFormat,
        queryFormatPointer,
        violations,
      );
    }
    final Object? raw_maxQueryLength = rawMap['maxQueryLength'];
    int? _maxQueryLength;
    if (raw_maxQueryLength != null) {
      _maxQueryLength = _boundaryAs<int>(
        raw_maxQueryLength,
        maxQueryLengthPointer,
        violations,
      );
    }
    final Object? raw_isParsedOnClient = rawMap['isParsedOnClient'];
    final bool? _isParsedOnClient = _boundaryAs<bool>(
      raw_isParsedOnClient,
      isParsedOnClientPointer,
      violations,
    );
    final Object? raw_requiresHtml = rawMap['requiresHtml'];
    final bool? _requiresHtml = _boundaryAs<bool>(
      raw_requiresHtml,
      requiresHtmlPointer,
      violations,
    );
    final Object? raw_pageType = rawMap['pageType'];
    String? _pageType;
    if (raw_pageType != null) {
      _pageType = _boundaryAs<String>(
        raw_pageType,
        pageTypePointer,
        violations,
      );
    }
    final Object? raw_useSparkUrlForParsing = rawMap['useSparkUrlForParsing'];
    final bool? _useSparkUrlForParsing = _boundaryAs<bool>(
      raw_useSparkUrlForParsing,
      useSparkUrlForParsingPointer,
      violations,
    );
    final Object? raw_forceRefresh = rawMap['forceRefresh'];
    final bool? _forceRefresh = _boundaryAs<bool>(
      raw_forceRefresh,
      forceRefreshPointer,
      violations,
    );
    final Object? raw_clientType = rawMap['clientType'];
    HttpClientType? _clientType;
    if (raw_clientType != null) {
      _clientType = _boundaryEnumFromWire<HttpClientType>(
        HttpClientType.values,
        raw_clientType,
        (v) => HttpClientType.fromWire(v),
        clientTypePointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_userAgent = rawMap['userAgent'];
    UserAgentType? _userAgent;
    if (raw_userAgent != null) {
      _userAgent = _boundaryEnumFromWire<UserAgentType>(
        UserAgentType.values,
        raw_userAgent,
        (v) => UserAgentType.fromWire(v),
        userAgentPointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_globalSlots = rawMap['globalSlots'];
    Object? _globalSlots;
    if (raw_globalSlots != null) {
      _globalSlots = _boundaryAs<Object>(
        raw_globalSlots,
        globalSlotsPointer,
        violations,
      );
    }
    final Object? raw_body = rawMap['body'];
    Object? _body;
    if (raw_body != null) {
      _body = _boundaryAs<Object>(raw_body, bodyPointer, violations);
    }
    final Object? raw_headers = rawMap['headers'];
    Object? _headers;
    if (raw_headers != null) {
      _headers = _boundaryAs<Object>(raw_headers, headersPointer, violations);
    }
    final Object? raw_cookies = rawMap['cookies'];
    Object? _cookies;
    if (raw_cookies != null) {
      _cookies = _boundaryAs<Object>(raw_cookies, cookiesPointer, violations);
    }
    final Object? raw_requestType = rawMap['requestType'];
    RequestType? _requestType;
    if (raw_requestType != null) {
      _requestType = _boundaryEnumFromWire<RequestType>(
        RequestType.values,
        raw_requestType,
        (v) => RequestType.fromWire(v),
        requestTypePointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_responseType = rawMap['responseType'];
    HttpResponseType? _responseType;
    if (raw_responseType != null) {
      _responseType = _boundaryEnumFromWire<HttpResponseType>(
        HttpResponseType.values,
        raw_responseType,
        (v) => HttpResponseType.fromWire(v),
        responseTypePointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_timeout = rawMap['timeout'];
    int? _timeout;
    if (raw_timeout != null) {
      _timeout = _boundaryAs<int>(raw_timeout, timeoutPointer, violations);
    }
    final Object? raw_payloadType = rawMap['payloadType'];
    HttpPayload? _payloadType;
    if (raw_payloadType != null) {
      _payloadType = _boundaryEnumFromWire<HttpPayload>(
        HttpPayload.values,
        raw_payloadType,
        (v) => HttpPayload.fromWire(v),
        payloadTypePointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_urlCleaner = rawMap['urlCleaner'];
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner? _urlCleaner;
    if (raw_urlCleaner != null) {
      final map_urlCleaner = _boundaryObject(
        raw_urlCleaner,
        urlCleanerPointer,
        violations,
      );
      if (map_urlCleaner != null) {
        UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner.fromWire(
          map_urlCleaner,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _urlCleaner = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, urlCleanerPointer),
          ),
        );
      }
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
    final Object? raw_channelSlug = rawMap['channelSlug'];
    String? _channelSlug;
    if (raw_channelSlug != null) {
      _channelSlug = _boundaryAs<String>(
        raw_channelSlug,
        channelSlugPointer,
        violations,
      );
    }
    final Object? raw_channels = rawMap['channels'];
    List<UpdateUrlEndpointDataUpdateUrlEndpointChannels>? _channels;
    final list_channels = _boundaryList(
      raw_channels,
      channelsPointer,
      violations,
    );
    if (list_channels != null) {
      final decoded_channels =
          <UpdateUrlEndpointDataUpdateUrlEndpointChannels>[];
      for (var i = 0; i < list_channels.length; i++) {
        final path_channels = channelsPointer + '[$i]';
        final element_channels = _boundaryObject(
          list_channels[i],
          path_channels,
          violations,
        );
        if (element_channels != null) {
          UpdateUrlEndpointDataUpdateUrlEndpointChannels.fromWire(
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
    final Object? raw_parsers = rawMap['parsers'];
    List<UpdateUrlEndpointDataUpdateUrlEndpointParsers>? _parsers;
    if (raw_parsers != null) {
      final list_parsers = _boundaryList(
        raw_parsers,
        parsersPointer,
        violations,
      );
      if (list_parsers != null) {
        final decoded_parsers =
            <UpdateUrlEndpointDataUpdateUrlEndpointParsers>[];
        for (var i = 0; i < list_parsers.length; i++) {
          final path_parsers = parsersPointer + '[$i]';
          final element_parsers = _boundaryObject(
            list_parsers[i],
            path_parsers,
            violations,
          );
          if (element_parsers != null) {
            UpdateUrlEndpointDataUpdateUrlEndpointParsers.fromWire(
              element_parsers,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_parsers.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_parsers),
              ),
            );
          }
        }
        _parsers = decoded_parsers;
      }
    }
    final Object? raw_template = rawMap['template'];
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate? _template;
    if (raw_template != null) {
      final map_template = _boundaryObject(
        raw_template,
        templatePointer,
        violations,
      );
      if (map_template != null) {
        UpdateUrlEndpointDataUpdateUrlEndpointTemplate.fromWire(
          map_template,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _template = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, templatePointer),
          ),
        );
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
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateUrlEndpointDataUpdateUrlEndpoint>(
        targetType: 'UpdateUrlEndpointDataUpdateUrlEndpoint',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateUrlEndpointDataUpdateUrlEndpoint>(
      UpdateUrlEndpointDataUpdateUrlEndpoint.fromTrusted(
        id: _id!,
        name: _name!,
        urlPattern: _urlPattern!,
        pathPatterns: _pathPatterns,
        version: _version!,
        channel: _channel,
        priority: _priority!,
        patternType: _patternType!,
        spaceEncoding: _spaceEncoding!,
        parameterMappings: _parameterMappings,
        additionalParams: _additionalParams,
        queryFormat: _queryFormat,
        maxQueryLength: _maxQueryLength,
        isParsedOnClient: _isParsedOnClient!,
        requiresHtml: _requiresHtml!,
        pageType: _pageType,
        useSparkUrlForParsing: _useSparkUrlForParsing!,
        forceRefresh: _forceRefresh!,
        clientType: _clientType,
        userAgent: _userAgent,
        globalSlots: _globalSlots,
        body: _body,
        headers: _headers,
        cookies: _cookies,
        requestType: _requestType,
        responseType: _responseType,
        timeout: _timeout,
        payloadType: _payloadType,
        urlCleaner: _urlCleaner,
        countryCode: _countryCode,
        channelSlug: _channelSlug,
        channels: _channels!,
        parsers: _parsers,
        template: _template,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateUrlEndpointDataUpdateUrlEndpoint',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['name'] = this.name;
    map['urlPattern'] = this.urlPattern;
    final _pathPatterns = this.pathPatterns;
    if (_pathPatterns != null) {
      map['pathPatterns'] = _pathPatterns;
    }
    map['version'] = this.version;
    final _channel = this.channel;
    if (_channel != null) {
      map['channel'] = _channel.toWire();
    }
    map['priority'] = this.priority;
    map['patternType'] = this.patternType.toWire();
    map['spaceEncoding'] = this.spaceEncoding.toWire();
    final _parameterMappings = this.parameterMappings;
    if (_parameterMappings != null) {
      map['parameterMappings'] = _parameterMappings;
    }
    final _additionalParams = this.additionalParams;
    if (_additionalParams != null) {
      map['additionalParams'] = _additionalParams;
    }
    final _queryFormat = this.queryFormat;
    if (_queryFormat != null) {
      map['queryFormat'] = _queryFormat;
    }
    final _maxQueryLength = this.maxQueryLength;
    if (_maxQueryLength != null) {
      map['maxQueryLength'] = _maxQueryLength;
    }
    map['isParsedOnClient'] = this.isParsedOnClient;
    map['requiresHtml'] = this.requiresHtml;
    final _pageType = this.pageType;
    if (_pageType != null) {
      map['pageType'] = _pageType;
    }
    map['useSparkUrlForParsing'] = this.useSparkUrlForParsing;
    map['forceRefresh'] = this.forceRefresh;
    final _clientType = this.clientType;
    if (_clientType != null) {
      map['clientType'] = _clientType.toWire();
    }
    final _userAgent = this.userAgent;
    if (_userAgent != null) {
      map['userAgent'] = _userAgent.toWire();
    }
    final _globalSlots = this.globalSlots;
    if (_globalSlots != null) {
      map['globalSlots'] = _globalSlots;
    }
    final _body = this.body;
    if (_body != null) {
      map['body'] = _body;
    }
    final _headers = this.headers;
    if (_headers != null) {
      map['headers'] = _headers;
    }
    final _cookies = this.cookies;
    if (_cookies != null) {
      map['cookies'] = _cookies;
    }
    final _requestType = this.requestType;
    if (_requestType != null) {
      map['requestType'] = _requestType.toWire();
    }
    final _responseType = this.responseType;
    if (_responseType != null) {
      map['responseType'] = _responseType.toWire();
    }
    final _timeout = this.timeout;
    if (_timeout != null) {
      map['timeout'] = _timeout;
    }
    final _payloadType = this.payloadType;
    if (_payloadType != null) {
      map['payloadType'] = _payloadType.toWire();
    }
    final _urlCleaner = this.urlCleaner;
    if (_urlCleaner != null) {
      map['urlCleaner'] = _urlCleaner.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _countryCode = this.countryCode;
    if (_countryCode != null) {
      map['countryCode'] = _countryCode;
    }
    final _channelSlug = this.channelSlug;
    if (_channelSlug != null) {
      map['channelSlug'] = _channelSlug;
    }
    map['channels'] = this.channels
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _parsers = this.parsers;
    if (_parsers != null) {
      map['parsers'] = _parsers
          .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
          .toList();
    }
    final _template = this.template;
    if (_template != null) {
      map['template'] = _template.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    return map;
  }

  static ZorphyBoundaryResult<UpdateUrlEndpointDataUpdateUrlEndpoint> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateUrlEndpointDataUpdateUrlEndpoint.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateUrlEndpointDataUpdateUrlEndpoint].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/urlCleaner/')) {
        final nested =
            UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: urlCleanerPointer + nested.path,
          get: (root) {
            final urlCleaner = root.urlCleaner;
            return urlCleaner == null ? null : nested.get(urlCleaner);
          },
          set: (root, value) {
            final urlCleaner = root.urlCleaner;
            if (urlCleaner == null) return root;
            if (value == null) return root;
            return root.copyWith(urlCleaner: nested.set(urlCleaner, value));
          },
        );
      }
      if (pointer.startsWith('/template/')) {
        final nested =
            UpdateUrlEndpointDataUpdateUrlEndpointTemplate.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: templatePointer + nested.path,
          get: (root) {
            final template = root.template;
            return template == null ? null : nested.get(template);
          },
          set: (root, value) {
            final template = root.template;
            if (template == null) return root;
            if (value == null) return root;
            return root.copyWith(template: nested.set(template, value));
          },
        );
      }
    }
    return switch (pointer) {
      idPointer => ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      namePointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      urlPatternPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: urlPatternPointer,
          get: (root) => root.urlPattern,
          set: (root, value) => root.copyWith(urlPattern: value as String),
        ),
      pathPatternsPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: pathPatternsPointer,
          get: (root) => root.pathPatterns,
          set: (root, value) =>
              root.copyWith(pathPatterns: value as List<String>?),
        ),
      versionPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: versionPointer,
          get: (root) => root.version,
          set: (root, value) => root.copyWith(version: value as int),
        ),
      channelPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: channelPointer,
          get: (root) => root.channel,
          set: (root, value) => root.copyWith(channel: value as UrlChannel?),
        ),
      priorityPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: priorityPointer,
          get: (root) => root.priority,
          set: (root, value) => root.copyWith(priority: value as int),
        ),
      patternTypePointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: patternTypePointer,
          get: (root) => root.patternType,
          set: (root, value) =>
              root.copyWith(patternType: value as UrlPatternType),
        ),
      spaceEncodingPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: spaceEncodingPointer,
          get: (root) => root.spaceEncoding,
          set: (root, value) =>
              root.copyWith(spaceEncoding: value as SpaceEncoding),
        ),
      parameterMappingsPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: parameterMappingsPointer,
          get: (root) => root.parameterMappings,
          set: (root, value) => root.copyWith(parameterMappings: value),
        ),
      additionalParamsPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: additionalParamsPointer,
          get: (root) => root.additionalParams,
          set: (root, value) => root.copyWith(additionalParams: value),
        ),
      queryFormatPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: queryFormatPointer,
          get: (root) => root.queryFormat,
          set: (root, value) => root.copyWith(queryFormat: value as String?),
        ),
      maxQueryLengthPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: maxQueryLengthPointer,
          get: (root) => root.maxQueryLength,
          set: (root, value) => root.copyWith(maxQueryLength: value as int?),
        ),
      isParsedOnClientPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: isParsedOnClientPointer,
          get: (root) => root.isParsedOnClient,
          set: (root, value) => root.copyWith(isParsedOnClient: value as bool),
        ),
      requiresHtmlPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: requiresHtmlPointer,
          get: (root) => root.requiresHtml,
          set: (root, value) => root.copyWith(requiresHtml: value as bool),
        ),
      pageTypePointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: pageTypePointer,
          get: (root) => root.pageType,
          set: (root, value) => root.copyWith(pageType: value as String?),
        ),
      useSparkUrlForParsingPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: useSparkUrlForParsingPointer,
          get: (root) => root.useSparkUrlForParsing,
          set: (root, value) =>
              root.copyWith(useSparkUrlForParsing: value as bool),
        ),
      forceRefreshPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: forceRefreshPointer,
          get: (root) => root.forceRefresh,
          set: (root, value) => root.copyWith(forceRefresh: value as bool),
        ),
      clientTypePointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: clientTypePointer,
          get: (root) => root.clientType,
          set: (root, value) =>
              root.copyWith(clientType: value as HttpClientType?),
        ),
      userAgentPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: userAgentPointer,
          get: (root) => root.userAgent,
          set: (root, value) =>
              root.copyWith(userAgent: value as UserAgentType?),
        ),
      globalSlotsPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: globalSlotsPointer,
          get: (root) => root.globalSlots,
          set: (root, value) => root.copyWith(globalSlots: value),
        ),
      bodyPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: bodyPointer,
          get: (root) => root.body,
          set: (root, value) => root.copyWith(body: value),
        ),
      headersPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: headersPointer,
          get: (root) => root.headers,
          set: (root, value) => root.copyWith(headers: value),
        ),
      cookiesPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: cookiesPointer,
          get: (root) => root.cookies,
          set: (root, value) => root.copyWith(cookies: value),
        ),
      requestTypePointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: requestTypePointer,
          get: (root) => root.requestType,
          set: (root, value) =>
              root.copyWith(requestType: value as RequestType?),
        ),
      responseTypePointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: responseTypePointer,
          get: (root) => root.responseType,
          set: (root, value) =>
              root.copyWith(responseType: value as HttpResponseType?),
        ),
      timeoutPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: timeoutPointer,
          get: (root) => root.timeout,
          set: (root, value) => root.copyWith(timeout: value as int?),
        ),
      payloadTypePointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: payloadTypePointer,
          get: (root) => root.payloadType,
          set: (root, value) =>
              root.copyWith(payloadType: value as HttpPayload?),
        ),
      urlCleanerPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: urlCleanerPointer,
          get: (root) => root.urlCleaner,
          set: (root, value) => root.copyWith(
            urlCleaner:
                value as UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner?,
          ),
        ),
      countryCodePointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: countryCodePointer,
          get: (root) => root.countryCode,
          set: (root, value) => root.copyWith(countryCode: value as String?),
        ),
      channelSlugPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: channelSlugPointer,
          get: (root) => root.channelSlug,
          set: (root, value) => root.copyWith(channelSlug: value as String?),
        ),
      channelsPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: channelsPointer,
          get: (root) => root.channels,
          set: (root, value) => root.copyWith(
            channels:
                value as List<UpdateUrlEndpointDataUpdateUrlEndpointChannels>,
          ),
        ),
      parsersPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: parsersPointer,
          get: (root) => root.parsers,
          set: (root, value) => root.copyWith(
            parsers:
                value as List<UpdateUrlEndpointDataUpdateUrlEndpointParsers>?,
          ),
        ),
      templatePointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: templatePointer,
          get: (root) => root.template,
          set: (root, value) => root.copyWith(
            template: value as UpdateUrlEndpointDataUpdateUrlEndpointTemplate?,
          ),
        ),
      createdAtPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateUrlEndpointDataUpdateUrlEndpointCopyWith {
  UpdateUrlEndpointDataUpdateUrlEndpoint call({
    String? id,
    String? name,
    String? urlPattern,
    Object? pathPatterns = _sentinel,
    int? version,
    Object? channel = _sentinel,
    int? priority,
    UrlPatternType? patternType,
    SpaceEncoding? spaceEncoding,
    Object? parameterMappings = _sentinel,
    Object? additionalParams = _sentinel,
    Object? queryFormat = _sentinel,
    Object? maxQueryLength = _sentinel,
    bool? isParsedOnClient,
    bool? requiresHtml,
    Object? pageType = _sentinel,
    bool? useSparkUrlForParsing,
    bool? forceRefresh,
    Object? clientType = _sentinel,
    Object? userAgent = _sentinel,
    Object? globalSlots = _sentinel,
    Object? body = _sentinel,
    Object? headers = _sentinel,
    Object? cookies = _sentinel,
    Object? requestType = _sentinel,
    Object? responseType = _sentinel,
    Object? timeout = _sentinel,
    Object? payloadType = _sentinel,
    Object? urlCleaner = _sentinel,
    Object? countryCode = _sentinel,
    Object? channelSlug = _sentinel,
    List<UpdateUrlEndpointDataUpdateUrlEndpointChannels>? channels,
    Object? parsers = _sentinel,
    Object? template = _sentinel,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _UpdateUrlEndpointDataUpdateUrlEndpointCopyWith
    implements UpdateUrlEndpointDataUpdateUrlEndpointCopyWith {
  const _UpdateUrlEndpointDataUpdateUrlEndpointCopyWith(this._value);

  final UpdateUrlEndpointDataUpdateUrlEndpoint _value;

  @override
  UpdateUrlEndpointDataUpdateUrlEndpoint call({
    Object? id,
    Object? name,
    Object? urlPattern,
    Object? pathPatterns = _sentinel,
    Object? version,
    Object? channel = _sentinel,
    Object? priority,
    Object? patternType,
    Object? spaceEncoding,
    Object? parameterMappings = _sentinel,
    Object? additionalParams = _sentinel,
    Object? queryFormat = _sentinel,
    Object? maxQueryLength = _sentinel,
    Object? isParsedOnClient,
    Object? requiresHtml,
    Object? pageType = _sentinel,
    Object? useSparkUrlForParsing,
    Object? forceRefresh,
    Object? clientType = _sentinel,
    Object? userAgent = _sentinel,
    Object? globalSlots = _sentinel,
    Object? body = _sentinel,
    Object? headers = _sentinel,
    Object? cookies = _sentinel,
    Object? requestType = _sentinel,
    Object? responseType = _sentinel,
    Object? timeout = _sentinel,
    Object? payloadType = _sentinel,
    Object? urlCleaner = _sentinel,
    Object? countryCode = _sentinel,
    Object? channelSlug = _sentinel,
    Object? channels,
    Object? parsers = _sentinel,
    Object? template = _sentinel,
    Object? createdAt,
    Object? updatedAt,
  }) {
    _value;
    return UpdateUrlEndpointDataUpdateUrlEndpoint.fromTrusted(
      id: id == null ? _value.id : id as String,
      name: name == null ? _value.name : name as String,
      urlPattern: urlPattern == null ? _value.urlPattern : urlPattern as String,
      pathPatterns: _zorphyCopyWithIdentical(pathPatterns, _sentinel)
          ? _value.pathPatterns
          : pathPatterns as List<String>?,
      version: version == null ? _value.version : version as int,
      channel: _zorphyCopyWithIdentical(channel, _sentinel)
          ? _value.channel
          : channel as UrlChannel?,
      priority: priority == null ? _value.priority : priority as int,
      patternType: patternType == null
          ? _value.patternType
          : patternType as UrlPatternType,
      spaceEncoding: spaceEncoding == null
          ? _value.spaceEncoding
          : spaceEncoding as SpaceEncoding,
      parameterMappings: _zorphyCopyWithIdentical(parameterMappings, _sentinel)
          ? _value.parameterMappings
          : parameterMappings,
      additionalParams: _zorphyCopyWithIdentical(additionalParams, _sentinel)
          ? _value.additionalParams
          : additionalParams,
      queryFormat: _zorphyCopyWithIdentical(queryFormat, _sentinel)
          ? _value.queryFormat
          : queryFormat as String?,
      maxQueryLength: _zorphyCopyWithIdentical(maxQueryLength, _sentinel)
          ? _value.maxQueryLength
          : maxQueryLength as int?,
      isParsedOnClient: isParsedOnClient == null
          ? _value.isParsedOnClient
          : isParsedOnClient as bool,
      requiresHtml: requiresHtml == null
          ? _value.requiresHtml
          : requiresHtml as bool,
      pageType: _zorphyCopyWithIdentical(pageType, _sentinel)
          ? _value.pageType
          : pageType as String?,
      useSparkUrlForParsing: useSparkUrlForParsing == null
          ? _value.useSparkUrlForParsing
          : useSparkUrlForParsing as bool,
      forceRefresh: forceRefresh == null
          ? _value.forceRefresh
          : forceRefresh as bool,
      clientType: _zorphyCopyWithIdentical(clientType, _sentinel)
          ? _value.clientType
          : clientType as HttpClientType?,
      userAgent: _zorphyCopyWithIdentical(userAgent, _sentinel)
          ? _value.userAgent
          : userAgent as UserAgentType?,
      globalSlots: _zorphyCopyWithIdentical(globalSlots, _sentinel)
          ? _value.globalSlots
          : globalSlots,
      body: _zorphyCopyWithIdentical(body, _sentinel) ? _value.body : body,
      headers: _zorphyCopyWithIdentical(headers, _sentinel)
          ? _value.headers
          : headers,
      cookies: _zorphyCopyWithIdentical(cookies, _sentinel)
          ? _value.cookies
          : cookies,
      requestType: _zorphyCopyWithIdentical(requestType, _sentinel)
          ? _value.requestType
          : requestType as RequestType?,
      responseType: _zorphyCopyWithIdentical(responseType, _sentinel)
          ? _value.responseType
          : responseType as HttpResponseType?,
      timeout: _zorphyCopyWithIdentical(timeout, _sentinel)
          ? _value.timeout
          : timeout as int?,
      payloadType: _zorphyCopyWithIdentical(payloadType, _sentinel)
          ? _value.payloadType
          : payloadType as HttpPayload?,
      urlCleaner: _zorphyCopyWithIdentical(urlCleaner, _sentinel)
          ? _value.urlCleaner
          : urlCleaner as UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner?,
      countryCode: _zorphyCopyWithIdentical(countryCode, _sentinel)
          ? _value.countryCode
          : countryCode as String?,
      channelSlug: _zorphyCopyWithIdentical(channelSlug, _sentinel)
          ? _value.channelSlug
          : channelSlug as String?,
      channels: channels == null
          ? _value.channels
          : channels as List<UpdateUrlEndpointDataUpdateUrlEndpointChannels>,
      parsers: _zorphyCopyWithIdentical(parsers, _sentinel)
          ? _value.parsers
          : parsers as List<UpdateUrlEndpointDataUpdateUrlEndpointParsers>?,
      template: _zorphyCopyWithIdentical(template, _sentinel)
          ? _value.template
          : template as UpdateUrlEndpointDataUpdateUrlEndpointTemplate?,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

class UpdateUrlEndpointDataUpdateUrlEndpointMockData {
  UpdateUrlEndpointDataUpdateUrlEndpointMockData._();

  static UpdateUrlEndpointDataUpdateUrlEndpoint single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateUrlEndpointDataUpdateUrlEndpointMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateUrlEndpointDataUpdateUrlEndpoint.fromTrusted(
      id: 'id-${seed}',
      name: 'name-${seed}',
      urlPattern: 'urlpattern-${seed}',
      pathPatterns: ['pathpatterns-${seed}'],
      version: seed % 97 + 424,
      channel: UrlChannel.values[seed % UrlChannel.values.length],
      priority: seed % 97 + 548,
      patternType: UrlPatternType.values[seed % UrlPatternType.values.length],
      spaceEncoding: SpaceEncoding.values[seed % SpaceEncoding.values.length],
      queryFormat: 'queryformat-${seed}',
      maxQueryLength: seed % 97 + 730,
      isParsedOnClient: (seed + 293) % 2 == 0,
      requiresHtml: (seed + 425) % 2 == 0,
      pageType: 'pagetype-${seed}',
      useSparkUrlForParsing: seed.isEven,
      forceRefresh: seed.isEven,
      clientType: HttpClientType.values[seed % HttpClientType.values.length],
      userAgent: UserAgentType.values[seed % UserAgentType.values.length],
      requestType: RequestType.values[seed % RequestType.values.length],
      responseType:
          HttpResponseType.values[seed % HttpResponseType.values.length],
      timeout: seed % 97 + 945,
      payloadType: HttpPayload.values[seed % HttpPayload.values.length],
      urlCleaner:
          UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      countryCode: 'countrycode-${seed}',
      channelSlug: 'channelslug-${seed}',
      channels: [
        ?UpdateUrlEndpointDataUpdateUrlEndpointChannelsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      parsers: [
        ?UpdateUrlEndpointDataUpdateUrlEndpointParsersMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      template:
          UpdateUrlEndpointDataUpdateUrlEndpointTemplateMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static UpdateUrlEndpointDataUpdateUrlEndpoint? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateUrlEndpointDataUpdateUrlEndpoint> list({int count = 10}) {
    return List<UpdateUrlEndpointDataUpdateUrlEndpoint>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateUrlEndpointDataUpdateUrlEndpointWireFixtures {
  UpdateUrlEndpointDataUpdateUrlEndpointWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateUrlEndpointDataUpdateUrlEndpointMockData.single(seed: seed)
        .toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('urlPattern'));
    maps.add(Map<String, Object?>.of(base)..['urlPattern'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['pathPatterns'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('version'));
    maps.add(Map<String, Object?>.of(base)..['version'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('priority'));
    maps.add(Map<String, Object?>.of(base)..['priority'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('patternType'));
    maps.add(Map<String, Object?>.of(base)..remove('spaceEncoding'));
    maps.add(Map<String, Object?>.of(base)..['queryFormat'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['maxQueryLength'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('isParsedOnClient'));
    maps.add(
      Map<String, Object?>.of(base)..['isParsedOnClient'] = 'not-a-bool',
    );
    maps.add(Map<String, Object?>.of(base)..remove('requiresHtml'));
    maps.add(Map<String, Object?>.of(base)..['requiresHtml'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['pageType'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('useSparkUrlForParsing'));
    maps.add(
      Map<String, Object?>.of(base)..['useSparkUrlForParsing'] = 'not-a-bool',
    );
    maps.add(Map<String, Object?>.of(base)..remove('forceRefresh'));
    maps.add(Map<String, Object?>.of(base)..['forceRefresh'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['timeout'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..['countryCode'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['channelSlug'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('channels'));
    maps.add(Map<String, Object?>.of(base)..['channels'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['parsers'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    return maps;
  }
}

final class UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner.fromTrusted({
    this.cleanerName,
    List<String>? whitelistParams,
    List<String>? blacklistParams,
    this.appendParams,
  }) : whitelistParams = whitelistParams == null
           ? null
           : List<String>.unmodifiable(whitelistParams),
       blacklistParams = blacklistParams == null
           ? null
           : List<String>.unmodifiable(blacklistParams);

  final String? cleanerName;

  final List<String>? whitelistParams;

  final List<String>? blacklistParams;

  final Object? appendParams;

  static const UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerLenses lenses =
      UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerLenses();

  static const ZorphyValueDescriptor<
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner
  >
  descriptor = _UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerDescriptor._();

  static const String cleanerNamePointer = '/cleanerName';

  static const String whitelistParamsPointer = '/whitelistParams';

  static const String blacklistParamsPointer = '/blacklistParams';

  static const String appendParamsPointer = '/appendParams';

  UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerCopyWith get copyWith =>
      _UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner &&
        this.cleanerName == other.cleanerName &&
        ZorphyCollections.equals(this.whitelistParams, other.whitelistParams) &&
        ZorphyCollections.equals(this.blacklistParams, other.blacklistParams) &&
        this.appendParams == other.appendParams;
  }

  @override
  int get hashCode => Object.hashAll([
    cleanerName,
    ZorphyCollections.hash(whitelistParams),
    ZorphyCollections.hash(blacklistParams),
    appendParams,
  ]);

  @override
  String toString() =>
      'UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner(cleanerName: ${cleanerName}, whitelistParams: ${whitelistParams}, blacklistParams: ${blacklistParams}, appendParams: ${appendParams})';

  static ZorphyBoundaryResult<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner>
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
      return BoundaryErr<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner>(
        targetType: 'UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner',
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
          'cleanerName',
          'whitelistParams',
          'blacklistParams',
          'appendParams',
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
    final Object? raw_cleanerName = rawMap['cleanerName'];
    String? _cleanerName;
    if (raw_cleanerName != null) {
      _cleanerName = _boundaryAs<String>(
        raw_cleanerName,
        cleanerNamePointer,
        violations,
      );
    }
    final Object? raw_whitelistParams = rawMap['whitelistParams'];
    List<String>? _whitelistParams;
    if (raw_whitelistParams != null) {
      final list_whitelistParams = _boundaryList(
        raw_whitelistParams,
        whitelistParamsPointer,
        violations,
      );
      if (list_whitelistParams != null) {
        final decoded_whitelistParams = <String>[];
        for (var i = 0; i < list_whitelistParams.length; i++) {
          final path_whitelistParams = whitelistParamsPointer + '[$i]';
          final element_whitelistParams = _boundaryAs<String>(
            list_whitelistParams[i],
            path_whitelistParams,
            violations,
          );
          if (element_whitelistParams != null) {
            decoded_whitelistParams.add(element_whitelistParams);
          }
        }
        _whitelistParams = decoded_whitelistParams;
      }
    }
    final Object? raw_blacklistParams = rawMap['blacklistParams'];
    List<String>? _blacklistParams;
    if (raw_blacklistParams != null) {
      final list_blacklistParams = _boundaryList(
        raw_blacklistParams,
        blacklistParamsPointer,
        violations,
      );
      if (list_blacklistParams != null) {
        final decoded_blacklistParams = <String>[];
        for (var i = 0; i < list_blacklistParams.length; i++) {
          final path_blacklistParams = blacklistParamsPointer + '[$i]';
          final element_blacklistParams = _boundaryAs<String>(
            list_blacklistParams[i],
            path_blacklistParams,
            violations,
          );
          if (element_blacklistParams != null) {
            decoded_blacklistParams.add(element_blacklistParams);
          }
        }
        _blacklistParams = decoded_blacklistParams;
      }
    }
    final Object? raw_appendParams = rawMap['appendParams'];
    Object? _appendParams;
    if (raw_appendParams != null) {
      _appendParams = _boundaryAs<Object>(
        raw_appendParams,
        appendParamsPointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner>(
        targetType: 'UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner>(
      UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner.fromTrusted(
        cleanerName: _cleanerName,
        whitelistParams: _whitelistParams,
        blacklistParams: _blacklistParams,
        appendParams: _appendParams,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner',
      );
    }
    final map = <String, Object?>{};
    final _cleanerName = this.cleanerName;
    if (_cleanerName != null) {
      map['cleanerName'] = _cleanerName;
    }
    final _whitelistParams = this.whitelistParams;
    if (_whitelistParams != null) {
      map['whitelistParams'] = _whitelistParams;
    }
    final _blacklistParams = this.blacklistParams;
    if (_blacklistParams != null) {
      map['blacklistParams'] = _blacklistParams;
    }
    final _appendParams = this.appendParams;
    if (_appendParams != null) {
      map['appendParams'] = _appendParams;
    }
    return map;
  }

  static ZorphyBoundaryResult<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner>
  fromJson(Map<String, dynamic> json) {
    return UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      cleanerNamePointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner, Object?>(
          path: cleanerNamePointer,
          get: (root) => root.cleanerName,
          set: (root, value) => root.copyWith(cleanerName: value as String?),
        ),
      whitelistParamsPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner, Object?>(
          path: whitelistParamsPointer,
          get: (root) => root.whitelistParams,
          set: (root, value) =>
              root.copyWith(whitelistParams: value as List<String>?),
        ),
      blacklistParamsPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner, Object?>(
          path: blacklistParamsPointer,
          get: (root) => root.blacklistParams,
          set: (root, value) =>
              root.copyWith(blacklistParams: value as List<String>?),
        ),
      appendParamsPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner, Object?>(
          path: appendParamsPointer,
          get: (root) => root.appendParams,
          set: (root, value) => root.copyWith(appendParams: value),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerCopyWith {
  UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner call({
    Object? cleanerName = _sentinel,
    Object? whitelistParams = _sentinel,
    Object? blacklistParams = _sentinel,
    Object? appendParams = _sentinel,
  });
}

final class _UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerCopyWith
    implements UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerCopyWith {
  const _UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerCopyWith(this._value);

  final UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner _value;

  @override
  UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner call({
    Object? cleanerName = _sentinel,
    Object? whitelistParams = _sentinel,
    Object? blacklistParams = _sentinel,
    Object? appendParams = _sentinel,
  }) {
    _value;
    return UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner.fromTrusted(
      cleanerName: _zorphyCopyWithIdentical(cleanerName, _sentinel)
          ? _value.cleanerName
          : cleanerName as String?,
      whitelistParams: _zorphyCopyWithIdentical(whitelistParams, _sentinel)
          ? _value.whitelistParams
          : whitelistParams as List<String>?,
      blacklistParams: _zorphyCopyWithIdentical(blacklistParams, _sentinel)
          ? _value.blacklistParams
          : blacklistParams as List<String>?,
      appendParams: _zorphyCopyWithIdentical(appendParams, _sentinel)
          ? _value.appendParams
          : appendParams,
    );
  }
}

class UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerMockData {
  UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerMockData._();

  static UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner single({
    int seed = 0,
    int depth = 0,
  }) {
    return UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner.fromTrusted(
      cleanerName: 'cleanername-${seed}',
      whitelistParams: ['whitelistparams-${seed}'],
      blacklistParams: ['blacklistparams-${seed}'],
    );
  }

  static UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner> list({
    int count = 10,
  }) {
    return List<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerWireFixtures {
  UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['cleanerName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['whitelistParams'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['blacklistParams'] = 'not-a-list');
    return maps;
  }
}

final class UpdateUrlEndpointDataUpdateUrlEndpointChannels
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateUrlEndpointDataUpdateUrlEndpointChannels.fromTrusted({
    required this.id,
    required this.code,
  });

  final String id;

  final String code;

  static const UpdateUrlEndpointDataUpdateUrlEndpointChannelsLenses lenses =
      UpdateUrlEndpointDataUpdateUrlEndpointChannelsLenses();

  static const ZorphyValueDescriptor<
    UpdateUrlEndpointDataUpdateUrlEndpointChannels
  >
  descriptor = _UpdateUrlEndpointDataUpdateUrlEndpointChannelsDescriptor._();

  static const String idPointer = '/id';

  static const String codePointer = '/code';

  UpdateUrlEndpointDataUpdateUrlEndpointChannelsCopyWith get copyWith =>
      _UpdateUrlEndpointDataUpdateUrlEndpointChannelsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateUrlEndpointDataUpdateUrlEndpointChannels &&
        this.id == other.id &&
        this.code == other.code;
  }

  @override
  int get hashCode => Object.hashAll([id, code]);

  @override
  String toString() =>
      'UpdateUrlEndpointDataUpdateUrlEndpointChannels(id: ${id}, code: ${code})';

  static ZorphyBoundaryResult<UpdateUrlEndpointDataUpdateUrlEndpointChannels>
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
      return BoundaryErr<UpdateUrlEndpointDataUpdateUrlEndpointChannels>(
        targetType: 'UpdateUrlEndpointDataUpdateUrlEndpointChannels',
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
        if (!<String>{'id', 'code'}.contains(key)) {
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
    final Object? raw_code = rawMap['code'];
    final String? _code = _boundaryAs<String>(
      raw_code,
      codePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateUrlEndpointDataUpdateUrlEndpointChannels>(
        targetType: 'UpdateUrlEndpointDataUpdateUrlEndpointChannels',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateUrlEndpointDataUpdateUrlEndpointChannels>(
      UpdateUrlEndpointDataUpdateUrlEndpointChannels.fromTrusted(
        id: _id!,
        code: _code!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateUrlEndpointDataUpdateUrlEndpointChannels',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['code'] = this.code;
    return map;
  }

  static ZorphyBoundaryResult<UpdateUrlEndpointDataUpdateUrlEndpointChannels>
  fromJson(Map<String, dynamic> json) {
    return UpdateUrlEndpointDataUpdateUrlEndpointChannels.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateUrlEndpointDataUpdateUrlEndpointChannels].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointChannels, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointChannels, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      codePointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointChannels, Object?>(
          path: codePointer,
          get: (root) => root.code,
          set: (root, value) => root.copyWith(code: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateUrlEndpointDataUpdateUrlEndpointChannelsCopyWith {
  UpdateUrlEndpointDataUpdateUrlEndpointChannels call({
    String? id,
    String? code,
  });
}

final class _UpdateUrlEndpointDataUpdateUrlEndpointChannelsCopyWith
    implements UpdateUrlEndpointDataUpdateUrlEndpointChannelsCopyWith {
  const _UpdateUrlEndpointDataUpdateUrlEndpointChannelsCopyWith(this._value);

  final UpdateUrlEndpointDataUpdateUrlEndpointChannels _value;

  @override
  UpdateUrlEndpointDataUpdateUrlEndpointChannels call({
    Object? id,
    Object? code,
  }) {
    _value;
    return UpdateUrlEndpointDataUpdateUrlEndpointChannels.fromTrusted(
      id: id == null ? _value.id : id as String,
      code: code == null ? _value.code : code as String,
    );
  }
}

class UpdateUrlEndpointDataUpdateUrlEndpointChannelsMockData {
  UpdateUrlEndpointDataUpdateUrlEndpointChannelsMockData._();

  static UpdateUrlEndpointDataUpdateUrlEndpointChannels single({
    int seed = 0,
    int depth = 0,
  }) {
    return UpdateUrlEndpointDataUpdateUrlEndpointChannels.fromTrusted(
      id: 'id-${seed}',
      code: 'code-${seed}',
    );
  }

  static UpdateUrlEndpointDataUpdateUrlEndpointChannels? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateUrlEndpointDataUpdateUrlEndpointChannels> list({
    int count = 10,
  }) {
    return List<UpdateUrlEndpointDataUpdateUrlEndpointChannels>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateUrlEndpointDataUpdateUrlEndpointChannelsWireFixtures {
  UpdateUrlEndpointDataUpdateUrlEndpointChannelsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateUrlEndpointDataUpdateUrlEndpointChannelsMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..['code'] = 12345);
    return maps;
  }
}

final class UpdateUrlEndpointDataUpdateUrlEndpointParsers
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  UpdateUrlEndpointDataUpdateUrlEndpointParsers.fromTrusted({
    required this.id,
    required this.type,
    required List<String> parents,
    List<String>? selectors,
    this.cleanerName,
    this.multiple,
    this.isPrivate,
    this.unwrapOutput,
    this.hideFields,
    this.parserOptions,
    this.transformationOptions,
    this.filteringOptions,
    this.isRequired,
    this.range,
    this.cleaningOptions,
  }) : parents = List<String>.unmodifiable(parents),
       selectors = selectors == null
           ? null
           : List<String>.unmodifiable(selectors);

  final String id;

  final ParserType type;

  final List<String> parents;

  final List<String>? selectors;

  final String? cleanerName;

  final bool? multiple;

  final bool? isPrivate;

  final bool? unwrapOutput;

  final bool? hideFields;

  final Object? parserOptions;

  final Object? transformationOptions;

  final Object? filteringOptions;

  final bool? isRequired;

  final UpdateUrlEndpointDataUpdateUrlEndpointParsersRange? range;

  final UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions?
  cleaningOptions;

  static const UpdateUrlEndpointDataUpdateUrlEndpointParsersLenses lenses =
      UpdateUrlEndpointDataUpdateUrlEndpointParsersLenses();

  static const ZorphyValueDescriptor<
    UpdateUrlEndpointDataUpdateUrlEndpointParsers
  >
  descriptor = _UpdateUrlEndpointDataUpdateUrlEndpointParsersDescriptor._();

  static const String idPointer = '/id';

  static const String typePointer = '/type';

  static const String parentsPointer = '/parents';

  static const String selectorsPointer = '/selectors';

  static const String cleanerNamePointer = '/cleanerName';

  static const String multiplePointer = '/multiple';

  static const String isPrivatePointer = '/isPrivate';

  static const String unwrapOutputPointer = '/unwrapOutput';

  static const String hideFieldsPointer = '/hideFields';

  static const String parserOptionsPointer = '/parserOptions';

  static const String transformationOptionsPointer = '/transformationOptions';

  static const String filteringOptionsPointer = '/filteringOptions';

  static const String isRequiredPointer = '/isRequired';

  static const String rangePointer = '/range';

  static const String cleaningOptionsPointer = '/cleaningOptions';

  UpdateUrlEndpointDataUpdateUrlEndpointParsersCopyWith get copyWith =>
      _UpdateUrlEndpointDataUpdateUrlEndpointParsersCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateUrlEndpointDataUpdateUrlEndpointParsers &&
        this.id == other.id &&
        this.type == other.type &&
        ZorphyCollections.equals(this.parents, other.parents) &&
        ZorphyCollections.equals(this.selectors, other.selectors) &&
        this.cleanerName == other.cleanerName &&
        this.multiple == other.multiple &&
        this.isPrivate == other.isPrivate &&
        this.unwrapOutput == other.unwrapOutput &&
        this.hideFields == other.hideFields &&
        this.parserOptions == other.parserOptions &&
        this.transformationOptions == other.transformationOptions &&
        this.filteringOptions == other.filteringOptions &&
        this.isRequired == other.isRequired &&
        this.range == other.range &&
        this.cleaningOptions == other.cleaningOptions;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    type,
    ZorphyCollections.hash(parents),
    ZorphyCollections.hash(selectors),
    cleanerName,
    multiple,
    isPrivate,
    unwrapOutput,
    hideFields,
    parserOptions,
    transformationOptions,
    filteringOptions,
    isRequired,
    range,
    cleaningOptions,
  ]);

  @override
  String toString() =>
      'UpdateUrlEndpointDataUpdateUrlEndpointParsers(id: ${id}, type: ${type}, parents: ${parents}, selectors: ${selectors}, cleanerName: ${cleanerName}, multiple: ${multiple}, isPrivate: ${isPrivate}, unwrapOutput: ${unwrapOutput}, hideFields: ${hideFields}, parserOptions: ${parserOptions}, transformationOptions: ${transformationOptions}, filteringOptions: ${filteringOptions}, isRequired: ${isRequired}, range: ${range}, cleaningOptions: ${cleaningOptions})';

  static ZorphyBoundaryResult<UpdateUrlEndpointDataUpdateUrlEndpointParsers>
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
      return BoundaryErr<UpdateUrlEndpointDataUpdateUrlEndpointParsers>(
        targetType: 'UpdateUrlEndpointDataUpdateUrlEndpointParsers',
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
          'parents',
          'selectors',
          'cleanerName',
          'multiple',
          'isPrivate',
          'unwrapOutput',
          'hideFields',
          'parserOptions',
          'transformationOptions',
          'filteringOptions',
          'isRequired',
          'range',
          'cleaningOptions',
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
    final ParserType? _type = _boundaryEnumFromWire<ParserType>(
      ParserType.values,
      raw_type,
      (v) => ParserType.fromWire(v),
      typePointer,
      violations,
      mode: mode,
    );
    final Object? raw_parents = rawMap['parents'];
    List<String>? _parents;
    final list_parents = _boundaryList(raw_parents, parentsPointer, violations);
    if (list_parents != null) {
      final decoded_parents = <String>[];
      for (var i = 0; i < list_parents.length; i++) {
        final path_parents = parentsPointer + '[$i]';
        final element_parents = _boundaryAs<String>(
          list_parents[i],
          path_parents,
          violations,
        );
        if (element_parents != null) {
          decoded_parents.add(element_parents);
        }
      }
      _parents = decoded_parents;
    }
    final Object? raw_selectors = rawMap['selectors'];
    List<String>? _selectors;
    if (raw_selectors != null) {
      final list_selectors = _boundaryList(
        raw_selectors,
        selectorsPointer,
        violations,
      );
      if (list_selectors != null) {
        final decoded_selectors = <String>[];
        for (var i = 0; i < list_selectors.length; i++) {
          final path_selectors = selectorsPointer + '[$i]';
          final element_selectors = _boundaryAs<String>(
            list_selectors[i],
            path_selectors,
            violations,
          );
          if (element_selectors != null) {
            decoded_selectors.add(element_selectors);
          }
        }
        _selectors = decoded_selectors;
      }
    }
    final Object? raw_cleanerName = rawMap['cleanerName'];
    String? _cleanerName;
    if (raw_cleanerName != null) {
      _cleanerName = _boundaryAs<String>(
        raw_cleanerName,
        cleanerNamePointer,
        violations,
      );
    }
    final Object? raw_multiple = rawMap['multiple'];
    bool? _multiple;
    if (raw_multiple != null) {
      _multiple = _boundaryAs<bool>(raw_multiple, multiplePointer, violations);
    }
    final Object? raw_isPrivate = rawMap['isPrivate'];
    bool? _isPrivate;
    if (raw_isPrivate != null) {
      _isPrivate = _boundaryAs<bool>(
        raw_isPrivate,
        isPrivatePointer,
        violations,
      );
    }
    final Object? raw_unwrapOutput = rawMap['unwrapOutput'];
    bool? _unwrapOutput;
    if (raw_unwrapOutput != null) {
      _unwrapOutput = _boundaryAs<bool>(
        raw_unwrapOutput,
        unwrapOutputPointer,
        violations,
      );
    }
    final Object? raw_hideFields = rawMap['hideFields'];
    bool? _hideFields;
    if (raw_hideFields != null) {
      _hideFields = _boundaryAs<bool>(
        raw_hideFields,
        hideFieldsPointer,
        violations,
      );
    }
    final Object? raw_parserOptions = rawMap['parserOptions'];
    Object? _parserOptions;
    if (raw_parserOptions != null) {
      _parserOptions = _boundaryAs<Object>(
        raw_parserOptions,
        parserOptionsPointer,
        violations,
      );
    }
    final Object? raw_transformationOptions = rawMap['transformationOptions'];
    Object? _transformationOptions;
    if (raw_transformationOptions != null) {
      _transformationOptions = _boundaryAs<Object>(
        raw_transformationOptions,
        transformationOptionsPointer,
        violations,
      );
    }
    final Object? raw_filteringOptions = rawMap['filteringOptions'];
    Object? _filteringOptions;
    if (raw_filteringOptions != null) {
      _filteringOptions = _boundaryAs<Object>(
        raw_filteringOptions,
        filteringOptionsPointer,
        violations,
      );
    }
    final Object? raw_isRequired = rawMap['isRequired'];
    bool? _isRequired;
    if (raw_isRequired != null) {
      _isRequired = _boundaryAs<bool>(
        raw_isRequired,
        isRequiredPointer,
        violations,
      );
    }
    final Object? raw_range = rawMap['range'];
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange? _range;
    if (raw_range != null) {
      final map_range = _boundaryObject(raw_range, rangePointer, violations);
      if (map_range != null) {
        UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.fromWire(
          map_range,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _range = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, rangePointer),
          ),
        );
      }
    }
    final Object? raw_cleaningOptions = rawMap['cleaningOptions'];
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions?
    _cleaningOptions;
    if (raw_cleaningOptions != null) {
      final map_cleaningOptions = _boundaryObject(
        raw_cleaningOptions,
        cleaningOptionsPointer,
        violations,
      );
      if (map_cleaningOptions != null) {
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions.fromWire(
          map_cleaningOptions,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _cleaningOptions = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, cleaningOptionsPointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateUrlEndpointDataUpdateUrlEndpointParsers>(
        targetType: 'UpdateUrlEndpointDataUpdateUrlEndpointParsers',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateUrlEndpointDataUpdateUrlEndpointParsers>(
      UpdateUrlEndpointDataUpdateUrlEndpointParsers.fromTrusted(
        id: _id!,
        type: _type!,
        parents: _parents!,
        selectors: _selectors,
        cleanerName: _cleanerName,
        multiple: _multiple,
        isPrivate: _isPrivate,
        unwrapOutput: _unwrapOutput,
        hideFields: _hideFields,
        parserOptions: _parserOptions,
        transformationOptions: _transformationOptions,
        filteringOptions: _filteringOptions,
        isRequired: _isRequired,
        range: _range,
        cleaningOptions: _cleaningOptions,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateUrlEndpointDataUpdateUrlEndpointParsers',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['type'] = this.type.toWire();
    map['parents'] = this.parents;
    final _selectors = this.selectors;
    if (_selectors != null) {
      map['selectors'] = _selectors;
    }
    final _cleanerName = this.cleanerName;
    if (_cleanerName != null) {
      map['cleanerName'] = _cleanerName;
    }
    final _multiple = this.multiple;
    if (_multiple != null) {
      map['multiple'] = _multiple;
    }
    final _isPrivate = this.isPrivate;
    if (_isPrivate != null) {
      map['isPrivate'] = _isPrivate;
    }
    final _unwrapOutput = this.unwrapOutput;
    if (_unwrapOutput != null) {
      map['unwrapOutput'] = _unwrapOutput;
    }
    final _hideFields = this.hideFields;
    if (_hideFields != null) {
      map['hideFields'] = _hideFields;
    }
    final _parserOptions = this.parserOptions;
    if (_parserOptions != null) {
      map['parserOptions'] = _parserOptions;
    }
    final _transformationOptions = this.transformationOptions;
    if (_transformationOptions != null) {
      map['transformationOptions'] = _transformationOptions;
    }
    final _filteringOptions = this.filteringOptions;
    if (_filteringOptions != null) {
      map['filteringOptions'] = _filteringOptions;
    }
    final _isRequired = this.isRequired;
    if (_isRequired != null) {
      map['isRequired'] = _isRequired;
    }
    final _range = this.range;
    if (_range != null) {
      map['range'] = _range.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _cleaningOptions = this.cleaningOptions;
    if (_cleaningOptions != null) {
      map['cleaningOptions'] = _cleaningOptions.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    return map;
  }

  static ZorphyBoundaryResult<UpdateUrlEndpointDataUpdateUrlEndpointParsers>
  fromJson(Map<String, dynamic> json) {
    return UpdateUrlEndpointDataUpdateUrlEndpointParsers.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateUrlEndpointDataUpdateUrlEndpointParsers].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/range/')) {
        final nested =
            UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointParsers,
          Object?
        >(
          path: rangePointer + nested.path,
          get: (root) {
            final range = root.range;
            return range == null ? null : nested.get(range);
          },
          set: (root, value) {
            final range = root.range;
            if (range == null) return root;
            if (value == null) return root;
            return root.copyWith(range: nested.set(range, value));
          },
        );
      }
      if (pointer.startsWith('/cleaningOptions/')) {
        final nested =
            UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointParsers,
          Object?
        >(
          path: cleaningOptionsPointer + nested.path,
          get: (root) {
            final cleaningOptions = root.cleaningOptions;
            return cleaningOptions == null ? null : nested.get(cleaningOptions);
          },
          set: (root, value) {
            final cleaningOptions = root.cleaningOptions;
            if (cleaningOptions == null) return root;
            if (value == null) return root;
            return root.copyWith(
              cleaningOptions: nested.set(cleaningOptions, value),
            );
          },
        );
      }
    }
    return switch (pointer) {
      idPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      typePointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
          path: typePointer,
          get: (root) => root.type,
          set: (root, value) => root.copyWith(type: value as ParserType),
        ),
      parentsPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
          path: parentsPointer,
          get: (root) => root.parents,
          set: (root, value) => root.copyWith(parents: value as List<String>),
        ),
      selectorsPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
          path: selectorsPointer,
          get: (root) => root.selectors,
          set: (root, value) =>
              root.copyWith(selectors: value as List<String>?),
        ),
      cleanerNamePointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
          path: cleanerNamePointer,
          get: (root) => root.cleanerName,
          set: (root, value) => root.copyWith(cleanerName: value as String?),
        ),
      multiplePointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
          path: multiplePointer,
          get: (root) => root.multiple,
          set: (root, value) => root.copyWith(multiple: value as bool?),
        ),
      isPrivatePointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
          path: isPrivatePointer,
          get: (root) => root.isPrivate,
          set: (root, value) => root.copyWith(isPrivate: value as bool?),
        ),
      unwrapOutputPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
          path: unwrapOutputPointer,
          get: (root) => root.unwrapOutput,
          set: (root, value) => root.copyWith(unwrapOutput: value as bool?),
        ),
      hideFieldsPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
          path: hideFieldsPointer,
          get: (root) => root.hideFields,
          set: (root, value) => root.copyWith(hideFields: value as bool?),
        ),
      parserOptionsPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
          path: parserOptionsPointer,
          get: (root) => root.parserOptions,
          set: (root, value) => root.copyWith(parserOptions: value),
        ),
      transformationOptionsPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
          path: transformationOptionsPointer,
          get: (root) => root.transformationOptions,
          set: (root, value) => root.copyWith(transformationOptions: value),
        ),
      filteringOptionsPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
          path: filteringOptionsPointer,
          get: (root) => root.filteringOptions,
          set: (root, value) => root.copyWith(filteringOptions: value),
        ),
      isRequiredPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
          path: isRequiredPointer,
          get: (root) => root.isRequired,
          set: (root, value) => root.copyWith(isRequired: value as bool?),
        ),
      rangePointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
          path: rangePointer,
          get: (root) => root.range,
          set: (root, value) => root.copyWith(
            range: value as UpdateUrlEndpointDataUpdateUrlEndpointParsersRange?,
          ),
        ),
      cleaningOptionsPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
          path: cleaningOptionsPointer,
          get: (root) => root.cleaningOptions,
          set: (root, value) => root.copyWith(
            cleaningOptions:
                value
                    as UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions?,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateUrlEndpointDataUpdateUrlEndpointParsersCopyWith {
  UpdateUrlEndpointDataUpdateUrlEndpointParsers call({
    String? id,
    ParserType? type,
    List<String>? parents,
    Object? selectors = _sentinel,
    Object? cleanerName = _sentinel,
    Object? multiple = _sentinel,
    Object? isPrivate = _sentinel,
    Object? unwrapOutput = _sentinel,
    Object? hideFields = _sentinel,
    Object? parserOptions = _sentinel,
    Object? transformationOptions = _sentinel,
    Object? filteringOptions = _sentinel,
    Object? isRequired = _sentinel,
    Object? range = _sentinel,
    Object? cleaningOptions = _sentinel,
  });
}

final class _UpdateUrlEndpointDataUpdateUrlEndpointParsersCopyWith
    implements UpdateUrlEndpointDataUpdateUrlEndpointParsersCopyWith {
  const _UpdateUrlEndpointDataUpdateUrlEndpointParsersCopyWith(this._value);

  final UpdateUrlEndpointDataUpdateUrlEndpointParsers _value;

  @override
  UpdateUrlEndpointDataUpdateUrlEndpointParsers call({
    Object? id,
    Object? type,
    Object? parents,
    Object? selectors = _sentinel,
    Object? cleanerName = _sentinel,
    Object? multiple = _sentinel,
    Object? isPrivate = _sentinel,
    Object? unwrapOutput = _sentinel,
    Object? hideFields = _sentinel,
    Object? parserOptions = _sentinel,
    Object? transformationOptions = _sentinel,
    Object? filteringOptions = _sentinel,
    Object? isRequired = _sentinel,
    Object? range = _sentinel,
    Object? cleaningOptions = _sentinel,
  }) {
    _value;
    return UpdateUrlEndpointDataUpdateUrlEndpointParsers.fromTrusted(
      id: id == null ? _value.id : id as String,
      type: type == null ? _value.type : type as ParserType,
      parents: parents == null ? _value.parents : parents as List<String>,
      selectors: _zorphyCopyWithIdentical(selectors, _sentinel)
          ? _value.selectors
          : selectors as List<String>?,
      cleanerName: _zorphyCopyWithIdentical(cleanerName, _sentinel)
          ? _value.cleanerName
          : cleanerName as String?,
      multiple: _zorphyCopyWithIdentical(multiple, _sentinel)
          ? _value.multiple
          : multiple as bool?,
      isPrivate: _zorphyCopyWithIdentical(isPrivate, _sentinel)
          ? _value.isPrivate
          : isPrivate as bool?,
      unwrapOutput: _zorphyCopyWithIdentical(unwrapOutput, _sentinel)
          ? _value.unwrapOutput
          : unwrapOutput as bool?,
      hideFields: _zorphyCopyWithIdentical(hideFields, _sentinel)
          ? _value.hideFields
          : hideFields as bool?,
      parserOptions: _zorphyCopyWithIdentical(parserOptions, _sentinel)
          ? _value.parserOptions
          : parserOptions,
      transformationOptions:
          _zorphyCopyWithIdentical(transformationOptions, _sentinel)
          ? _value.transformationOptions
          : transformationOptions,
      filteringOptions: _zorphyCopyWithIdentical(filteringOptions, _sentinel)
          ? _value.filteringOptions
          : filteringOptions,
      isRequired: _zorphyCopyWithIdentical(isRequired, _sentinel)
          ? _value.isRequired
          : isRequired as bool?,
      range: _zorphyCopyWithIdentical(range, _sentinel)
          ? _value.range
          : range as UpdateUrlEndpointDataUpdateUrlEndpointParsersRange?,
      cleaningOptions: _zorphyCopyWithIdentical(cleaningOptions, _sentinel)
          ? _value.cleaningOptions
          : cleaningOptions
                as UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions?,
    );
  }
}

class UpdateUrlEndpointDataUpdateUrlEndpointParsersMockData {
  UpdateUrlEndpointDataUpdateUrlEndpointParsersMockData._();

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateUrlEndpointDataUpdateUrlEndpointParsersMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateUrlEndpointDataUpdateUrlEndpointParsers.fromTrusted(
      id: 'id-${seed}',
      type: ParserType.values[seed % ParserType.values.length],
      parents: ['parents-${seed}'],
      selectors: ['selectors-${seed}'],
      cleanerName: 'cleanername-${seed}',
      multiple: seed.isEven,
      isPrivate: (seed + 721) % 2 == 0,
      unwrapOutput: seed.isEven,
      hideFields: (seed + 139) % 2 == 0,
      isRequired: (seed + 913) % 2 == 0,
      range:
          UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      cleaningOptions:
          UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
    );
  }

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateUrlEndpointDataUpdateUrlEndpointParsers> list({
    int count = 10,
  }) {
    return List<UpdateUrlEndpointDataUpdateUrlEndpointParsers>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateUrlEndpointDataUpdateUrlEndpointParsersWireFixtures {
  UpdateUrlEndpointDataUpdateUrlEndpointParsersWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateUrlEndpointDataUpdateUrlEndpointParsersMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('type'));
    maps.add(Map<String, Object?>.of(base)..remove('parents'));
    maps.add(Map<String, Object?>.of(base)..['parents'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['selectors'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['cleanerName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['multiple'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['isPrivate'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['unwrapOutput'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['hideFields'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['isRequired'] = 'not-a-bool');
    return maps;
  }
}

final class UpdateUrlEndpointDataUpdateUrlEndpointParsersRange
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.fromTrusted({
    required this.start,
    this.end,
    this.limit,
  });

  final int start;

  final int? end;

  final int? limit;

  static const UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeLenses lenses =
      UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeLenses();

  static const ZorphyValueDescriptor<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange
  >
  descriptor =
      _UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeDescriptor._();

  static const String startPointer = '/start';

  static const String endPointer = '/end';

  static const String limitPointer = '/limit';

  UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeCopyWith get copyWith =>
      _UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateUrlEndpointDataUpdateUrlEndpointParsersRange &&
        this.start == other.start &&
        this.end == other.end &&
        this.limit == other.limit;
  }

  @override
  int get hashCode => Object.hashAll([start, end, limit]);

  @override
  String toString() =>
      'UpdateUrlEndpointDataUpdateUrlEndpointParsersRange(start: ${start}, end: ${end}, limit: ${limit})';

  static ZorphyBoundaryResult<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange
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
      return BoundaryErr<UpdateUrlEndpointDataUpdateUrlEndpointParsersRange>(
        targetType: 'UpdateUrlEndpointDataUpdateUrlEndpointParsersRange',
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
        if (!<String>{'start', 'end', 'limit'}.contains(key)) {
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
    final Object? raw_start = rawMap['start'];
    final int? _start = _boundaryAs<int>(raw_start, startPointer, violations);
    final Object? raw_end = rawMap['end'];
    int? _end;
    if (raw_end != null) {
      _end = _boundaryAs<int>(raw_end, endPointer, violations);
    }
    final Object? raw_limit = rawMap['limit'];
    int? _limit;
    if (raw_limit != null) {
      _limit = _boundaryAs<int>(raw_limit, limitPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateUrlEndpointDataUpdateUrlEndpointParsersRange>(
        targetType: 'UpdateUrlEndpointDataUpdateUrlEndpointParsersRange',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateUrlEndpointDataUpdateUrlEndpointParsersRange>(
      UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.fromTrusted(
        start: _start!,
        end: _end,
        limit: _limit,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateUrlEndpointDataUpdateUrlEndpointParsersRange',
      );
    }
    final map = <String, Object?>{};
    map['start'] = this.start;
    final _end = this.end;
    if (_end != null) {
      map['end'] = _end;
    }
    final _limit = this.limit;
    if (_limit != null) {
      map['limit'] = _limit;
    }
    return map;
  }

  static ZorphyBoundaryResult<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange
  >
  fromJson(Map<String, dynamic> json) {
    return UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateUrlEndpointDataUpdateUrlEndpointParsersRange].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      startPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsersRange, Object?>(
          path: startPointer,
          get: (root) => root.start,
          set: (root, value) => root.copyWith(start: value as int),
        ),
      endPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsersRange, Object?>(
          path: endPointer,
          get: (root) => root.end,
          set: (root, value) => root.copyWith(end: value as int?),
        ),
      limitPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsersRange, Object?>(
          path: limitPointer,
          get: (root) => root.limit,
          set: (root, value) => root.copyWith(limit: value as int?),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeCopyWith {
  UpdateUrlEndpointDataUpdateUrlEndpointParsersRange call({
    int? start,
    Object? end = _sentinel,
    Object? limit = _sentinel,
  });
}

final class _UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeCopyWith
    implements UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeCopyWith {
  const _UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeCopyWith(
    this._value,
  );

  final UpdateUrlEndpointDataUpdateUrlEndpointParsersRange _value;

  @override
  UpdateUrlEndpointDataUpdateUrlEndpointParsersRange call({
    Object? start,
    Object? end = _sentinel,
    Object? limit = _sentinel,
  }) {
    _value;
    return UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.fromTrusted(
      start: start == null ? _value.start : start as int,
      end: _zorphyCopyWithIdentical(end, _sentinel) ? _value.end : end as int?,
      limit: _zorphyCopyWithIdentical(limit, _sentinel)
          ? _value.limit
          : limit as int?,
    );
  }
}

class UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeMockData {
  UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeMockData._();

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersRange single({
    int seed = 0,
    int depth = 0,
  }) {
    return UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.fromTrusted(
      start: seed % 97 + 538,
      end: seed % 97 + 571,
      limit: seed % 97 + 443,
    );
  }

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersRange? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateUrlEndpointDataUpdateUrlEndpointParsersRange> list({
    int count = 10,
  }) {
    return List<UpdateUrlEndpointDataUpdateUrlEndpointParsersRange>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeWireFixtures {
  UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('start'));
    maps.add(Map<String, Object?>.of(base)..['start'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..['end'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..['limit'] = 'not-an-int');
    return maps;
  }
}

final class UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions.fromTrusted({
    this.type,
    this.divideBy,
    this.multiplyBy,
    this.rejectZero,
    this.rejectPrefix,
    this.rejectContains,
    this.mapKeyValue,
    List<String>? extractFields,
    this.mapKeyField,
    this.mapValueField,
    this.matchUrlParam,
    this.multiple,
    this.nth,
    this.cleanerName,
  }) : extractFields = extractFields == null
           ? null
           : List<String>.unmodifiable(extractFields);

  final CleanerType? type;

  final double? divideBy;

  final double? multiplyBy;

  final bool? rejectZero;

  final String? rejectPrefix;

  final String? rejectContains;

  final bool? mapKeyValue;

  final List<String>? extractFields;

  final String? mapKeyField;

  final String? mapValueField;

  final String? matchUrlParam;

  final bool? multiple;

  final int? nth;

  final String? cleanerName;

  static const UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsLenses
  lenses = UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsLenses();

  static const ZorphyValueDescriptor<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  >
  descriptor =
      _UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsDescriptor._();

  static const String typePointer = '/type';

  static const String divideByPointer = '/divideBy';

  static const String multiplyByPointer = '/multiplyBy';

  static const String rejectZeroPointer = '/rejectZero';

  static const String rejectPrefixPointer = '/rejectPrefix';

  static const String rejectContainsPointer = '/rejectContains';

  static const String mapKeyValuePointer = '/mapKeyValue';

  static const String extractFieldsPointer = '/extractFields';

  static const String mapKeyFieldPointer = '/mapKeyField';

  static const String mapValueFieldPointer = '/mapValueField';

  static const String matchUrlParamPointer = '/matchUrlParam';

  static const String multiplePointer = '/multiple';

  static const String nthPointer = '/nth';

  static const String cleanerNamePointer = '/cleanerName';

  UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsCopyWith
  get copyWith =>
      _UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsCopyWith(
        this,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other
            is UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions &&
        this.type == other.type &&
        this.divideBy == other.divideBy &&
        this.multiplyBy == other.multiplyBy &&
        this.rejectZero == other.rejectZero &&
        this.rejectPrefix == other.rejectPrefix &&
        this.rejectContains == other.rejectContains &&
        this.mapKeyValue == other.mapKeyValue &&
        ZorphyCollections.equals(this.extractFields, other.extractFields) &&
        this.mapKeyField == other.mapKeyField &&
        this.mapValueField == other.mapValueField &&
        this.matchUrlParam == other.matchUrlParam &&
        this.multiple == other.multiple &&
        this.nth == other.nth &&
        this.cleanerName == other.cleanerName;
  }

  @override
  int get hashCode => Object.hashAll([
    type,
    divideBy,
    multiplyBy,
    rejectZero,
    rejectPrefix,
    rejectContains,
    mapKeyValue,
    ZorphyCollections.hash(extractFields),
    mapKeyField,
    mapValueField,
    matchUrlParam,
    multiple,
    nth,
    cleanerName,
  ]);

  @override
  String toString() =>
      'UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions(type: ${type}, divideBy: ${divideBy}, multiplyBy: ${multiplyBy}, rejectZero: ${rejectZero}, rejectPrefix: ${rejectPrefix}, rejectContains: ${rejectContains}, mapKeyValue: ${mapKeyValue}, extractFields: ${extractFields}, mapKeyField: ${mapKeyField}, mapValueField: ${mapValueField}, matchUrlParam: ${matchUrlParam}, multiple: ${multiple}, nth: ${nth}, cleanerName: ${cleanerName})';

  static ZorphyBoundaryResult<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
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
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
      >(
        targetType:
            'UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions',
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
          'type',
          'divideBy',
          'multiplyBy',
          'rejectZero',
          'rejectPrefix',
          'rejectContains',
          'mapKeyValue',
          'extractFields',
          'mapKeyField',
          'mapValueField',
          'matchUrlParam',
          'multiple',
          'nth',
          'cleanerName',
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
    final Object? raw_type = rawMap['type'];
    CleanerType? _type;
    if (raw_type != null) {
      _type = _boundaryEnumFromWire<CleanerType>(
        CleanerType.values,
        raw_type,
        (v) => CleanerType.fromWire(v),
        typePointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_divideBy = rawMap['divideBy'];
    double? _divideBy;
    if (raw_divideBy != null) {
      _divideBy = _boundaryDouble(raw_divideBy, divideByPointer, violations);
    }
    final Object? raw_multiplyBy = rawMap['multiplyBy'];
    double? _multiplyBy;
    if (raw_multiplyBy != null) {
      _multiplyBy = _boundaryDouble(
        raw_multiplyBy,
        multiplyByPointer,
        violations,
      );
    }
    final Object? raw_rejectZero = rawMap['rejectZero'];
    bool? _rejectZero;
    if (raw_rejectZero != null) {
      _rejectZero = _boundaryAs<bool>(
        raw_rejectZero,
        rejectZeroPointer,
        violations,
      );
    }
    final Object? raw_rejectPrefix = rawMap['rejectPrefix'];
    String? _rejectPrefix;
    if (raw_rejectPrefix != null) {
      _rejectPrefix = _boundaryAs<String>(
        raw_rejectPrefix,
        rejectPrefixPointer,
        violations,
      );
    }
    final Object? raw_rejectContains = rawMap['rejectContains'];
    String? _rejectContains;
    if (raw_rejectContains != null) {
      _rejectContains = _boundaryAs<String>(
        raw_rejectContains,
        rejectContainsPointer,
        violations,
      );
    }
    final Object? raw_mapKeyValue = rawMap['mapKeyValue'];
    bool? _mapKeyValue;
    if (raw_mapKeyValue != null) {
      _mapKeyValue = _boundaryAs<bool>(
        raw_mapKeyValue,
        mapKeyValuePointer,
        violations,
      );
    }
    final Object? raw_extractFields = rawMap['extractFields'];
    List<String>? _extractFields;
    if (raw_extractFields != null) {
      final list_extractFields = _boundaryList(
        raw_extractFields,
        extractFieldsPointer,
        violations,
      );
      if (list_extractFields != null) {
        final decoded_extractFields = <String>[];
        for (var i = 0; i < list_extractFields.length; i++) {
          final path_extractFields = extractFieldsPointer + '[$i]';
          final element_extractFields = _boundaryAs<String>(
            list_extractFields[i],
            path_extractFields,
            violations,
          );
          if (element_extractFields != null) {
            decoded_extractFields.add(element_extractFields);
          }
        }
        _extractFields = decoded_extractFields;
      }
    }
    final Object? raw_mapKeyField = rawMap['mapKeyField'];
    String? _mapKeyField;
    if (raw_mapKeyField != null) {
      _mapKeyField = _boundaryAs<String>(
        raw_mapKeyField,
        mapKeyFieldPointer,
        violations,
      );
    }
    final Object? raw_mapValueField = rawMap['mapValueField'];
    String? _mapValueField;
    if (raw_mapValueField != null) {
      _mapValueField = _boundaryAs<String>(
        raw_mapValueField,
        mapValueFieldPointer,
        violations,
      );
    }
    final Object? raw_matchUrlParam = rawMap['matchUrlParam'];
    String? _matchUrlParam;
    if (raw_matchUrlParam != null) {
      _matchUrlParam = _boundaryAs<String>(
        raw_matchUrlParam,
        matchUrlParamPointer,
        violations,
      );
    }
    final Object? raw_multiple = rawMap['multiple'];
    bool? _multiple;
    if (raw_multiple != null) {
      _multiple = _boundaryAs<bool>(raw_multiple, multiplePointer, violations);
    }
    final Object? raw_nth = rawMap['nth'];
    int? _nth;
    if (raw_nth != null) {
      _nth = _boundaryAs<int>(raw_nth, nthPointer, violations);
    }
    final Object? raw_cleanerName = rawMap['cleanerName'];
    String? _cleanerName;
    if (raw_cleanerName != null) {
      _cleanerName = _boundaryAs<String>(
        raw_cleanerName,
        cleanerNamePointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
      >(
        targetType:
            'UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions',
        violations: violations,
      );
    }
    return BoundaryOk<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
    >(
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions.fromTrusted(
        type: _type,
        divideBy: _divideBy,
        multiplyBy: _multiplyBy,
        rejectZero: _rejectZero,
        rejectPrefix: _rejectPrefix,
        rejectContains: _rejectContains,
        mapKeyValue: _mapKeyValue,
        extractFields: _extractFields,
        mapKeyField: _mapKeyField,
        mapValueField: _mapValueField,
        matchUrlParam: _matchUrlParam,
        multiple: _multiple,
        nth: _nth,
        cleanerName: _cleanerName,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions',
      );
    }
    final map = <String, Object?>{};
    final _type = this.type;
    if (_type != null) {
      map['type'] = _type.toWire();
    }
    final _divideBy = this.divideBy;
    if (_divideBy != null) {
      map['divideBy'] = _divideBy;
    }
    final _multiplyBy = this.multiplyBy;
    if (_multiplyBy != null) {
      map['multiplyBy'] = _multiplyBy;
    }
    final _rejectZero = this.rejectZero;
    if (_rejectZero != null) {
      map['rejectZero'] = _rejectZero;
    }
    final _rejectPrefix = this.rejectPrefix;
    if (_rejectPrefix != null) {
      map['rejectPrefix'] = _rejectPrefix;
    }
    final _rejectContains = this.rejectContains;
    if (_rejectContains != null) {
      map['rejectContains'] = _rejectContains;
    }
    final _mapKeyValue = this.mapKeyValue;
    if (_mapKeyValue != null) {
      map['mapKeyValue'] = _mapKeyValue;
    }
    final _extractFields = this.extractFields;
    if (_extractFields != null) {
      map['extractFields'] = _extractFields;
    }
    final _mapKeyField = this.mapKeyField;
    if (_mapKeyField != null) {
      map['mapKeyField'] = _mapKeyField;
    }
    final _mapValueField = this.mapValueField;
    if (_mapValueField != null) {
      map['mapValueField'] = _mapValueField;
    }
    final _matchUrlParam = this.matchUrlParam;
    if (_matchUrlParam != null) {
      map['matchUrlParam'] = _matchUrlParam;
    }
    final _multiple = this.multiple;
    if (_multiple != null) {
      map['multiple'] = _multiple;
    }
    final _nth = this.nth;
    if (_nth != null) {
      map['nth'] = _nth;
    }
    final _cleanerName = this.cleanerName;
    if (_cleanerName != null) {
      map['cleanerName'] = _cleanerName;
    }
    return map;
  }

  static ZorphyBoundaryResult<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  >
  fromJson(Map<String, dynamic> json) {
    return UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      typePointer =>
        ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: typePointer,
          get: (root) => root.type,
          set: (root, value) => root.copyWith(type: value as CleanerType?),
        ),
      divideByPointer =>
        ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: divideByPointer,
          get: (root) => root.divideBy,
          set: (root, value) => root.copyWith(divideBy: value as double?),
        ),
      multiplyByPointer =>
        ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: multiplyByPointer,
          get: (root) => root.multiplyBy,
          set: (root, value) => root.copyWith(multiplyBy: value as double?),
        ),
      rejectZeroPointer =>
        ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: rejectZeroPointer,
          get: (root) => root.rejectZero,
          set: (root, value) => root.copyWith(rejectZero: value as bool?),
        ),
      rejectPrefixPointer =>
        ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: rejectPrefixPointer,
          get: (root) => root.rejectPrefix,
          set: (root, value) => root.copyWith(rejectPrefix: value as String?),
        ),
      rejectContainsPointer =>
        ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: rejectContainsPointer,
          get: (root) => root.rejectContains,
          set: (root, value) => root.copyWith(rejectContains: value as String?),
        ),
      mapKeyValuePointer =>
        ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: mapKeyValuePointer,
          get: (root) => root.mapKeyValue,
          set: (root, value) => root.copyWith(mapKeyValue: value as bool?),
        ),
      extractFieldsPointer =>
        ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: extractFieldsPointer,
          get: (root) => root.extractFields,
          set: (root, value) =>
              root.copyWith(extractFields: value as List<String>?),
        ),
      mapKeyFieldPointer =>
        ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: mapKeyFieldPointer,
          get: (root) => root.mapKeyField,
          set: (root, value) => root.copyWith(mapKeyField: value as String?),
        ),
      mapValueFieldPointer =>
        ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: mapValueFieldPointer,
          get: (root) => root.mapValueField,
          set: (root, value) => root.copyWith(mapValueField: value as String?),
        ),
      matchUrlParamPointer =>
        ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: matchUrlParamPointer,
          get: (root) => root.matchUrlParam,
          set: (root, value) => root.copyWith(matchUrlParam: value as String?),
        ),
      multiplePointer =>
        ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: multiplePointer,
          get: (root) => root.multiple,
          set: (root, value) => root.copyWith(multiple: value as bool?),
        ),
      nthPointer =>
        ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: nthPointer,
          get: (root) => root.nth,
          set: (root, value) => root.copyWith(nth: value as int?),
        ),
      cleanerNamePointer =>
        ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: cleanerNamePointer,
          get: (root) => root.cleanerName,
          set: (root, value) => root.copyWith(cleanerName: value as String?),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsCopyWith {
  UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions call({
    Object? type = _sentinel,
    Object? divideBy = _sentinel,
    Object? multiplyBy = _sentinel,
    Object? rejectZero = _sentinel,
    Object? rejectPrefix = _sentinel,
    Object? rejectContains = _sentinel,
    Object? mapKeyValue = _sentinel,
    Object? extractFields = _sentinel,
    Object? mapKeyField = _sentinel,
    Object? mapValueField = _sentinel,
    Object? matchUrlParam = _sentinel,
    Object? multiple = _sentinel,
    Object? nth = _sentinel,
    Object? cleanerName = _sentinel,
  });
}

final class _UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsCopyWith
    implements
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsCopyWith {
  const _UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsCopyWith(
    this._value,
  );

  final UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions _value;

  @override
  UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions call({
    Object? type = _sentinel,
    Object? divideBy = _sentinel,
    Object? multiplyBy = _sentinel,
    Object? rejectZero = _sentinel,
    Object? rejectPrefix = _sentinel,
    Object? rejectContains = _sentinel,
    Object? mapKeyValue = _sentinel,
    Object? extractFields = _sentinel,
    Object? mapKeyField = _sentinel,
    Object? mapValueField = _sentinel,
    Object? matchUrlParam = _sentinel,
    Object? multiple = _sentinel,
    Object? nth = _sentinel,
    Object? cleanerName = _sentinel,
  }) {
    _value;
    return UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions.fromTrusted(
      type: _zorphyCopyWithIdentical(type, _sentinel)
          ? _value.type
          : type as CleanerType?,
      divideBy: _zorphyCopyWithIdentical(divideBy, _sentinel)
          ? _value.divideBy
          : divideBy as double?,
      multiplyBy: _zorphyCopyWithIdentical(multiplyBy, _sentinel)
          ? _value.multiplyBy
          : multiplyBy as double?,
      rejectZero: _zorphyCopyWithIdentical(rejectZero, _sentinel)
          ? _value.rejectZero
          : rejectZero as bool?,
      rejectPrefix: _zorphyCopyWithIdentical(rejectPrefix, _sentinel)
          ? _value.rejectPrefix
          : rejectPrefix as String?,
      rejectContains: _zorphyCopyWithIdentical(rejectContains, _sentinel)
          ? _value.rejectContains
          : rejectContains as String?,
      mapKeyValue: _zorphyCopyWithIdentical(mapKeyValue, _sentinel)
          ? _value.mapKeyValue
          : mapKeyValue as bool?,
      extractFields: _zorphyCopyWithIdentical(extractFields, _sentinel)
          ? _value.extractFields
          : extractFields as List<String>?,
      mapKeyField: _zorphyCopyWithIdentical(mapKeyField, _sentinel)
          ? _value.mapKeyField
          : mapKeyField as String?,
      mapValueField: _zorphyCopyWithIdentical(mapValueField, _sentinel)
          ? _value.mapValueField
          : mapValueField as String?,
      matchUrlParam: _zorphyCopyWithIdentical(matchUrlParam, _sentinel)
          ? _value.matchUrlParam
          : matchUrlParam as String?,
      multiple: _zorphyCopyWithIdentical(multiple, _sentinel)
          ? _value.multiple
          : multiple as bool?,
      nth: _zorphyCopyWithIdentical(nth, _sentinel) ? _value.nth : nth as int?,
      cleanerName: _zorphyCopyWithIdentical(cleanerName, _sentinel)
          ? _value.cleanerName
          : cleanerName as String?,
    );
  }
}

class UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsMockData {
  UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsMockData._();

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions single({
    int seed = 0,
    int depth = 0,
  }) {
    return UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions.fromTrusted(
      type: CleanerType.values[seed % CleanerType.values.length],
      divideBy: (seed % 97 + 456).toDouble() + 0.5,
      multiplyBy: (seed % 97 + 803).toDouble() + 0.5,
      rejectZero: (seed + 863) % 2 == 0,
      rejectPrefix: 'rejectprefix-${seed}',
      rejectContains: 'rejectcontains-${seed}',
      mapKeyValue: seed.isEven,
      extractFields: ['extractfields-${seed}'],
      mapKeyField: 'mapkeyfield-${seed}',
      mapValueField: 'mapvaluefield-${seed}',
      matchUrlParam: 'matchurlparam-${seed}',
      multiple: seed.isEven,
      nth: seed % 97 + 410,
      cleanerName: 'cleanername-${seed}',
    );
  }

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions>
  list({int count = 10}) {
    return List<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
    >.generate(count, (index) => single(seed: index));
  }
}

class UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsWireFixtures {
  UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['divideBy'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..['multiplyBy'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..['rejectZero'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['rejectPrefix'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['rejectContains'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['mapKeyValue'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['extractFields'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['mapKeyField'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['mapValueField'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['matchUrlParam'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['multiple'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['nth'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..['cleanerName'] = 12345);
    return maps;
  }
}

final class UpdateUrlEndpointDataUpdateUrlEndpointTemplate
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateUrlEndpointDataUpdateUrlEndpointTemplate.fromTrusted({
    required this.id,
    required this.type,
    this.skuRegex,
    this.slugRegex,
    this.productIdRegex,
    this.identifierRegex,
    this.categorySlugRegex,
    this.channelConfig,
  });

  final String id;

  final String type;

  final String? skuRegex;

  final String? slugRegex;

  final String? productIdRegex;

  final String? identifierRegex;

  final String? categorySlugRegex;

  final UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig?
  channelConfig;

  static const UpdateUrlEndpointDataUpdateUrlEndpointTemplateLenses lenses =
      UpdateUrlEndpointDataUpdateUrlEndpointTemplateLenses();

  static const ZorphyValueDescriptor<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate
  >
  descriptor = _UpdateUrlEndpointDataUpdateUrlEndpointTemplateDescriptor._();

  static const String idPointer = '/id';

  static const String typePointer = '/type';

  static const String skuRegexPointer = '/skuRegex';

  static const String slugRegexPointer = '/slugRegex';

  static const String productIdRegexPointer = '/productIdRegex';

  static const String identifierRegexPointer = '/identifierRegex';

  static const String categorySlugRegexPointer = '/categorySlugRegex';

  static const String channelConfigPointer = '/channelConfig';

  UpdateUrlEndpointDataUpdateUrlEndpointTemplateCopyWith get copyWith =>
      _UpdateUrlEndpointDataUpdateUrlEndpointTemplateCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateUrlEndpointDataUpdateUrlEndpointTemplate &&
        this.id == other.id &&
        this.type == other.type &&
        this.skuRegex == other.skuRegex &&
        this.slugRegex == other.slugRegex &&
        this.productIdRegex == other.productIdRegex &&
        this.identifierRegex == other.identifierRegex &&
        this.categorySlugRegex == other.categorySlugRegex &&
        this.channelConfig == other.channelConfig;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    type,
    skuRegex,
    slugRegex,
    productIdRegex,
    identifierRegex,
    categorySlugRegex,
    channelConfig,
  ]);

  @override
  String toString() =>
      'UpdateUrlEndpointDataUpdateUrlEndpointTemplate(id: ${id}, type: ${type}, skuRegex: ${skuRegex}, slugRegex: ${slugRegex}, productIdRegex: ${productIdRegex}, identifierRegex: ${identifierRegex}, categorySlugRegex: ${categorySlugRegex}, channelConfig: ${channelConfig})';

  static ZorphyBoundaryResult<UpdateUrlEndpointDataUpdateUrlEndpointTemplate>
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
      return BoundaryErr<UpdateUrlEndpointDataUpdateUrlEndpointTemplate>(
        targetType: 'UpdateUrlEndpointDataUpdateUrlEndpointTemplate',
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
          'skuRegex',
          'slugRegex',
          'productIdRegex',
          'identifierRegex',
          'categorySlugRegex',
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
    final Object? raw_channelConfig = rawMap['channelConfig'];
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig? _channelConfig;
    if (raw_channelConfig != null) {
      final map_channelConfig = _boundaryObject(
        raw_channelConfig,
        channelConfigPointer,
        violations,
      );
      if (map_channelConfig != null) {
        UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig.fromWire(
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
      return BoundaryErr<UpdateUrlEndpointDataUpdateUrlEndpointTemplate>(
        targetType: 'UpdateUrlEndpointDataUpdateUrlEndpointTemplate',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateUrlEndpointDataUpdateUrlEndpointTemplate>(
      UpdateUrlEndpointDataUpdateUrlEndpointTemplate.fromTrusted(
        id: _id!,
        type: _type!,
        skuRegex: _skuRegex,
        slugRegex: _slugRegex,
        productIdRegex: _productIdRegex,
        identifierRegex: _identifierRegex,
        categorySlugRegex: _categorySlugRegex,
        channelConfig: _channelConfig,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateUrlEndpointDataUpdateUrlEndpointTemplate',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['type'] = this.type;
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
    final _channelConfig = this.channelConfig;
    if (_channelConfig != null) {
      map['channelConfig'] = _channelConfig.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    return map;
  }

  static ZorphyBoundaryResult<UpdateUrlEndpointDataUpdateUrlEndpointTemplate>
  fromJson(Map<String, dynamic> json) {
    return UpdateUrlEndpointDataUpdateUrlEndpointTemplate.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateUrlEndpointDataUpdateUrlEndpointTemplate].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, Object?>?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/channelConfig/')) {
        final nested =
            UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
          Object?
        >(
          path: channelConfigPointer + nested.path,
          get: (root) {
            final channelConfig = root.channelConfig;
            return channelConfig == null ? null : nested.get(channelConfig);
          },
          set: (root, value) {
            final channelConfig = root.channelConfig;
            if (channelConfig == null) return root;
            if (value == null) return root;
            return root.copyWith(
              channelConfig: nested.set(channelConfig, value),
            );
          },
        );
      }
    }
    return switch (pointer) {
      idPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      typePointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, Object?>(
          path: typePointer,
          get: (root) => root.type,
          set: (root, value) => root.copyWith(type: value as String),
        ),
      skuRegexPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, Object?>(
          path: skuRegexPointer,
          get: (root) => root.skuRegex,
          set: (root, value) => root.copyWith(skuRegex: value as String?),
        ),
      slugRegexPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, Object?>(
          path: slugRegexPointer,
          get: (root) => root.slugRegex,
          set: (root, value) => root.copyWith(slugRegex: value as String?),
        ),
      productIdRegexPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, Object?>(
          path: productIdRegexPointer,
          get: (root) => root.productIdRegex,
          set: (root, value) => root.copyWith(productIdRegex: value as String?),
        ),
      identifierRegexPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, Object?>(
          path: identifierRegexPointer,
          get: (root) => root.identifierRegex,
          set: (root, value) =>
              root.copyWith(identifierRegex: value as String?),
        ),
      categorySlugRegexPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, Object?>(
          path: categorySlugRegexPointer,
          get: (root) => root.categorySlugRegex,
          set: (root, value) =>
              root.copyWith(categorySlugRegex: value as String?),
        ),
      channelConfigPointer =>
        ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, Object?>(
          path: channelConfigPointer,
          get: (root) => root.channelConfig,
          set: (root, value) => root.copyWith(
            channelConfig:
                value
                    as UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig?,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateUrlEndpointDataUpdateUrlEndpointTemplateCopyWith {
  UpdateUrlEndpointDataUpdateUrlEndpointTemplate call({
    String? id,
    String? type,
    Object? skuRegex = _sentinel,
    Object? slugRegex = _sentinel,
    Object? productIdRegex = _sentinel,
    Object? identifierRegex = _sentinel,
    Object? categorySlugRegex = _sentinel,
    Object? channelConfig = _sentinel,
  });
}

final class _UpdateUrlEndpointDataUpdateUrlEndpointTemplateCopyWith
    implements UpdateUrlEndpointDataUpdateUrlEndpointTemplateCopyWith {
  const _UpdateUrlEndpointDataUpdateUrlEndpointTemplateCopyWith(this._value);

  final UpdateUrlEndpointDataUpdateUrlEndpointTemplate _value;

  @override
  UpdateUrlEndpointDataUpdateUrlEndpointTemplate call({
    Object? id,
    Object? type,
    Object? skuRegex = _sentinel,
    Object? slugRegex = _sentinel,
    Object? productIdRegex = _sentinel,
    Object? identifierRegex = _sentinel,
    Object? categorySlugRegex = _sentinel,
    Object? channelConfig = _sentinel,
  }) {
    _value;
    return UpdateUrlEndpointDataUpdateUrlEndpointTemplate.fromTrusted(
      id: id == null ? _value.id : id as String,
      type: type == null ? _value.type : type as String,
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
      channelConfig: _zorphyCopyWithIdentical(channelConfig, _sentinel)
          ? _value.channelConfig
          : channelConfig
                as UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig?,
    );
  }
}

class UpdateUrlEndpointDataUpdateUrlEndpointTemplateMockData {
  UpdateUrlEndpointDataUpdateUrlEndpointTemplateMockData._();

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateUrlEndpointDataUpdateUrlEndpointTemplateMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateUrlEndpointDataUpdateUrlEndpointTemplate.fromTrusted(
      id: 'id-${seed}',
      type: 'type-${seed}',
      skuRegex: 'skuregex-${seed}',
      slugRegex: 'slugregex-${seed}',
      productIdRegex: 'productidregex-${seed}',
      identifierRegex: 'identifierregex-${seed}',
      categorySlugRegex: 'categoryslugregex-${seed}',
      channelConfig:
          UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
    );
  }

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateUrlEndpointDataUpdateUrlEndpointTemplate> list({
    int count = 10,
  }) {
    return List<UpdateUrlEndpointDataUpdateUrlEndpointTemplate>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateUrlEndpointDataUpdateUrlEndpointTemplateWireFixtures {
  UpdateUrlEndpointDataUpdateUrlEndpointTemplateWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateUrlEndpointDataUpdateUrlEndpointTemplateMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('type'));
    maps.add(Map<String, Object?>.of(base)..['type'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['skuRegex'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['slugRegex'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['productIdRegex'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['identifierRegex'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['categorySlugRegex'] = 12345);
    return maps;
  }
}

final class UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig.fromTrusted({
    required this.id,
    required this.website,
    this.displayName,
  });

  final String id;

  final String website;

  final String? displayName;

  static const UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigLenses
  lenses = UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigLenses();

  static const ZorphyValueDescriptor<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
  >
  descriptor =
      _UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigDescriptor._();

  static const String idPointer = '/id';

  static const String websitePointer = '/website';

  static const String displayNamePointer = '/displayName';

  UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigCopyWith
  get copyWith =>
      _UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigCopyWith(
        this,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other
            is UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig &&
        this.id == other.id &&
        this.website == other.website &&
        this.displayName == other.displayName;
  }

  @override
  int get hashCode => Object.hashAll([id, website, displayName]);

  @override
  String toString() =>
      'UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig(id: ${id}, website: ${website}, displayName: ${displayName})';

  static ZorphyBoundaryResult<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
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
        UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
      >(
        targetType:
            'UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig',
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
        if (!<String>{'id', 'website', 'displayName'}.contains(key)) {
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
    final Object? raw_website = rawMap['website'];
    final String? _website = _boundaryAs<String>(
      raw_website,
      websitePointer,
      violations,
    );
    final Object? raw_displayName = rawMap['displayName'];
    String? _displayName;
    if (raw_displayName != null) {
      _displayName = _boundaryAs<String>(
        raw_displayName,
        displayNamePointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
      >(
        targetType:
            'UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig',
        violations: violations,
      );
    }
    return BoundaryOk<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
    >(
      UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig.fromTrusted(
        id: _id!,
        website: _website!,
        displayName: _displayName,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['website'] = this.website;
    final _displayName = this.displayName;
    if (_displayName != null) {
      map['displayName'] = _displayName;
    }
    return map;
  }

  static ZorphyBoundaryResult<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
  >
  fromJson(Map<String, dynamic> json) {
    return UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      websitePointer =>
        ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
          Object?
        >(
          path: websitePointer,
          get: (root) => root.website,
          set: (root, value) => root.copyWith(website: value as String),
        ),
      displayNamePointer =>
        ZorphyLens<
          UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
          Object?
        >(
          path: displayNamePointer,
          get: (root) => root.displayName,
          set: (root, value) => root.copyWith(displayName: value as String?),
        ),
      _ => null,
    };
  }
}

abstract interface class UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigCopyWith {
  UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig call({
    String? id,
    String? website,
    Object? displayName = _sentinel,
  });
}

final class _UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigCopyWith
    implements
        UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigCopyWith {
  const _UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigCopyWith(
    this._value,
  );

  final UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig _value;

  @override
  UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig call({
    Object? id,
    Object? website,
    Object? displayName = _sentinel,
  }) {
    _value;
    return UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig.fromTrusted(
      id: id == null ? _value.id : id as String,
      website: website == null ? _value.website : website as String,
      displayName: _zorphyCopyWithIdentical(displayName, _sentinel)
          ? _value.displayName
          : displayName as String?,
    );
  }
}

class UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigMockData {
  UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigMockData._();

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig single({
    int seed = 0,
    int depth = 0,
  }) {
    return UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig.fromTrusted(
      id: 'id-${seed}',
      website: 'website-${seed}',
      displayName: 'displayname-${seed}',
    );
  }

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig>
  list({int count = 10}) {
    return List<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
    >.generate(count, (index) => single(seed: index));
  }
}

class UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigWireFixtures {
  UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigMockData.single(
      seed: seed,
    ).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('website'));
    maps.add(Map<String, Object?>.of(base)..['website'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['displayName'] = 12345);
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

/// Typed lenses over [UpdateUrlEndpointVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateUrlEndpointVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateUrlEndpointVariablesLenses {
  const UpdateUrlEndpointVariablesLenses();

  ZorphyLens<UpdateUrlEndpointVariables, String> get id =>
      const ZorphyLens<UpdateUrlEndpointVariables, String>(
        path: UpdateUrlEndpointVariables.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(UpdateUrlEndpointVariables root) => root.id;

  static UpdateUrlEndpointVariables _setId(
    UpdateUrlEndpointVariables root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<UpdateUrlEndpointVariables, UpdateUrlEndpointInput> get input =>
      const ZorphyLens<UpdateUrlEndpointVariables, UpdateUrlEndpointInput>(
        path: UpdateUrlEndpointVariables.inputPointer,
        get: _getInput,
        set: _setInput,
      );

  static UpdateUrlEndpointInput _getInput(UpdateUrlEndpointVariables root) =>
      root.input;

  static UpdateUrlEndpointVariables _setInput(
    UpdateUrlEndpointVariables root,
    UpdateUrlEndpointInput value,
  ) => root.copyWith(input: value);
}

/// Typed lenses over [UpdateUrlEndpointData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateUrlEndpointData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateUrlEndpointDataLenses {
  const UpdateUrlEndpointDataLenses();

  ZorphyLens<UpdateUrlEndpointData, UpdateUrlEndpointDataUpdateUrlEndpoint>
  get updateUrlEndpoint =>
      const ZorphyLens<
        UpdateUrlEndpointData,
        UpdateUrlEndpointDataUpdateUrlEndpoint
      >(
        path: UpdateUrlEndpointData.updateUrlEndpointPointer,
        get: _getUpdateUrlEndpoint,
        set: _setUpdateUrlEndpoint,
      );

  static UpdateUrlEndpointDataUpdateUrlEndpoint _getUpdateUrlEndpoint(
    UpdateUrlEndpointData root,
  ) => root.updateUrlEndpoint;

  static UpdateUrlEndpointData _setUpdateUrlEndpoint(
    UpdateUrlEndpointData root,
    UpdateUrlEndpointDataUpdateUrlEndpoint value,
  ) => root.copyWith(updateUrlEndpoint: value);
}

/// Typed lenses over [UpdateUrlEndpointDataUpdateUrlEndpoint] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateUrlEndpointDataUpdateUrlEndpoint.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateUrlEndpointDataUpdateUrlEndpointLenses {
  const UpdateUrlEndpointDataUpdateUrlEndpointLenses();

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, String> get id =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, String>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(UpdateUrlEndpointDataUpdateUrlEndpoint root) => root.id;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setId(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, String> get name =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, String>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.name;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setName(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, String> get urlPattern =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, String>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.urlPatternPointer,
        get: _getUrlPattern,
        set: _setUrlPattern,
      );

  static String _getUrlPattern(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.urlPattern;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setUrlPattern(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    String value,
  ) => root.copyWith(urlPattern: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, List<String>?>
  get pathPatterns =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, List<String>?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.pathPatternsPointer,
        get: _getPathPatterns,
        set: _setPathPatterns,
      );

  static List<String>? _getPathPatterns(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.pathPatterns;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setPathPatterns(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    List<String>? value,
  ) => root.copyWith(pathPatterns: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, int> get version =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, int>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.versionPointer,
        get: _getVersion,
        set: _setVersion,
      );

  static int _getVersion(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.version;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setVersion(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    int value,
  ) => root.copyWith(version: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, UrlChannel?> get channel =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, UrlChannel?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.channelPointer,
        get: _getChannel,
        set: _setChannel,
      );

  static UrlChannel? _getChannel(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.channel;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setChannel(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    UrlChannel? value,
  ) => root.copyWith(channel: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, int> get priority =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, int>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.priorityPointer,
        get: _getPriority,
        set: _setPriority,
      );

  static int _getPriority(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.priority;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setPriority(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    int value,
  ) => root.copyWith(priority: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, UrlPatternType>
  get patternType =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, UrlPatternType>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.patternTypePointer,
        get: _getPatternType,
        set: _setPatternType,
      );

  static UrlPatternType _getPatternType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.patternType;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setPatternType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    UrlPatternType value,
  ) => root.copyWith(patternType: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, SpaceEncoding>
  get spaceEncoding =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, SpaceEncoding>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.spaceEncodingPointer,
        get: _getSpaceEncoding,
        set: _setSpaceEncoding,
      );

  static SpaceEncoding _getSpaceEncoding(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.spaceEncoding;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setSpaceEncoding(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    SpaceEncoding value,
  ) => root.copyWith(spaceEncoding: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>
  get parameterMappings =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.parameterMappingsPointer,
        get: _getParameterMappings,
        set: _setParameterMappings,
      );

  static Object? _getParameterMappings(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.parameterMappings;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setParameterMappings(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    Object? value,
  ) => root.copyWith(parameterMappings: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>
  get additionalParams =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.additionalParamsPointer,
        get: _getAdditionalParams,
        set: _setAdditionalParams,
      );

  static Object? _getAdditionalParams(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.additionalParams;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setAdditionalParams(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    Object? value,
  ) => root.copyWith(additionalParams: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, String?> get queryFormat =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, String?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.queryFormatPointer,
        get: _getQueryFormat,
        set: _setQueryFormat,
      );

  static String? _getQueryFormat(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.queryFormat;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setQueryFormat(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    String? value,
  ) => root.copyWith(queryFormat: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, int?> get maxQueryLength =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, int?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.maxQueryLengthPointer,
        get: _getMaxQueryLength,
        set: _setMaxQueryLength,
      );

  static int? _getMaxQueryLength(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.maxQueryLength;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setMaxQueryLength(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    int? value,
  ) => root.copyWith(maxQueryLength: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, bool>
  get isParsedOnClient =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, bool>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.isParsedOnClientPointer,
        get: _getIsParsedOnClient,
        set: _setIsParsedOnClient,
      );

  static bool _getIsParsedOnClient(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.isParsedOnClient;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setIsParsedOnClient(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    bool value,
  ) => root.copyWith(isParsedOnClient: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, bool> get requiresHtml =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, bool>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.requiresHtmlPointer,
        get: _getRequiresHtml,
        set: _setRequiresHtml,
      );

  static bool _getRequiresHtml(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.requiresHtml;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setRequiresHtml(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    bool value,
  ) => root.copyWith(requiresHtml: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, String?> get pageType =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, String?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.pageTypePointer,
        get: _getPageType,
        set: _setPageType,
      );

  static String? _getPageType(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.pageType;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setPageType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    String? value,
  ) => root.copyWith(pageType: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, bool>
  get useSparkUrlForParsing =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, bool>(
        path:
            UpdateUrlEndpointDataUpdateUrlEndpoint.useSparkUrlForParsingPointer,
        get: _getUseSparkUrlForParsing,
        set: _setUseSparkUrlForParsing,
      );

  static bool _getUseSparkUrlForParsing(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.useSparkUrlForParsing;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setUseSparkUrlForParsing(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    bool value,
  ) => root.copyWith(useSparkUrlForParsing: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, bool> get forceRefresh =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, bool>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.forceRefreshPointer,
        get: _getForceRefresh,
        set: _setForceRefresh,
      );

  static bool _getForceRefresh(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.forceRefresh;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setForceRefresh(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    bool value,
  ) => root.copyWith(forceRefresh: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, HttpClientType?>
  get clientType =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, HttpClientType?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.clientTypePointer,
        get: _getClientType,
        set: _setClientType,
      );

  static HttpClientType? _getClientType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.clientType;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setClientType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    HttpClientType? value,
  ) => root.copyWith(clientType: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, UserAgentType?>
  get userAgent =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, UserAgentType?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.userAgentPointer,
        get: _getUserAgent,
        set: _setUserAgent,
      );

  static UserAgentType? _getUserAgent(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.userAgent;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setUserAgent(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    UserAgentType? value,
  ) => root.copyWith(userAgent: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?> get globalSlots =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.globalSlotsPointer,
        get: _getGlobalSlots,
        set: _setGlobalSlots,
      );

  static Object? _getGlobalSlots(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.globalSlots;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setGlobalSlots(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    Object? value,
  ) => root.copyWith(globalSlots: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?> get body =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.bodyPointer,
        get: _getBody,
        set: _setBody,
      );

  static Object? _getBody(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.body;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setBody(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    Object? value,
  ) => root.copyWith(body: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?> get headers =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.headersPointer,
        get: _getHeaders,
        set: _setHeaders,
      );

  static Object? _getHeaders(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.headers;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setHeaders(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    Object? value,
  ) => root.copyWith(headers: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?> get cookies =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.cookiesPointer,
        get: _getCookies,
        set: _setCookies,
      );

  static Object? _getCookies(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.cookies;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setCookies(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    Object? value,
  ) => root.copyWith(cookies: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, RequestType?>
  get requestType =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, RequestType?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.requestTypePointer,
        get: _getRequestType,
        set: _setRequestType,
      );

  static RequestType? _getRequestType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.requestType;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setRequestType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    RequestType? value,
  ) => root.copyWith(requestType: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, HttpResponseType?>
  get responseType =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpoint,
        HttpResponseType?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.responseTypePointer,
        get: _getResponseType,
        set: _setResponseType,
      );

  static HttpResponseType? _getResponseType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.responseType;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setResponseType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    HttpResponseType? value,
  ) => root.copyWith(responseType: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, int?> get timeout =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, int?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.timeoutPointer,
        get: _getTimeout,
        set: _setTimeout,
      );

  static int? _getTimeout(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.timeout;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setTimeout(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    int? value,
  ) => root.copyWith(timeout: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, HttpPayload?>
  get payloadType =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, HttpPayload?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.payloadTypePointer,
        get: _getPayloadType,
        set: _setPayloadType,
      );

  static HttpPayload? _getPayloadType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.payloadType;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setPayloadType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    HttpPayload? value,
  ) => root.copyWith(payloadType: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpoint,
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner?
  >
  get urlCleaner =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpoint,
        UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.urlCleanerPointer,
        get: _getUrlCleaner,
        set: _setUrlCleaner,
      );

  static UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner? _getUrlCleaner(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.urlCleaner;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setUrlCleaner(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner? value,
  ) => root.copyWith(urlCleaner: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, String?> get countryCode =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, String?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.countryCodePointer,
        get: _getCountryCode,
        set: _setCountryCode,
      );

  static String? _getCountryCode(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.countryCode;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setCountryCode(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    String? value,
  ) => root.copyWith(countryCode: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, String?> get channelSlug =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, String?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.channelSlugPointer,
        get: _getChannelSlug,
        set: _setChannelSlug,
      );

  static String? _getChannelSlug(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.channelSlug;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setChannelSlug(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    String? value,
  ) => root.copyWith(channelSlug: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpoint,
    List<UpdateUrlEndpointDataUpdateUrlEndpointChannels>
  >
  get channels =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpoint,
        List<UpdateUrlEndpointDataUpdateUrlEndpointChannels>
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static List<UpdateUrlEndpointDataUpdateUrlEndpointChannels> _getChannels(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.channels;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setChannels(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    List<UpdateUrlEndpointDataUpdateUrlEndpointChannels> value,
  ) => root.copyWith(channels: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpoint,
    List<UpdateUrlEndpointDataUpdateUrlEndpointParsers>?
  >
  get parsers =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpoint,
        List<UpdateUrlEndpointDataUpdateUrlEndpointParsers>?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.parsersPointer,
        get: _getParsers,
        set: _setParsers,
      );

  static List<UpdateUrlEndpointDataUpdateUrlEndpointParsers>? _getParsers(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.parsers;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setParsers(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    List<UpdateUrlEndpointDataUpdateUrlEndpointParsers>? value,
  ) => root.copyWith(parsers: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpoint,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate?
  >
  get template =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpoint,
        UpdateUrlEndpointDataUpdateUrlEndpointTemplate?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.templatePointer,
        get: _getTemplate,
        set: _setTemplate,
      );

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate? _getTemplate(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.template;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setTemplate(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate? value,
  ) => root.copyWith(template: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, DateTime> get createdAt =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, DateTime>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.createdAt;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setCreatedAt(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, DateTime> get updatedAt =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpoint, DateTime>(
        path: UpdateUrlEndpointDataUpdateUrlEndpoint.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.updatedAt;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setUpdatedAt(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed lenses over [UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerLenses {
  const UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerLenses();

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner, String?>
  get cleanerName =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
        String?
      >(
        path:
            UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static String? _getCleanerName(
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner root,
  ) => root.cleanerName;

  static UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner _setCleanerName(
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner root,
    String? value,
  ) => root.copyWith(cleanerName: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner, List<String>?>
  get whitelistParams =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
        List<String>?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner
            .whitelistParamsPointer,
        get: _getWhitelistParams,
        set: _setWhitelistParams,
      );

  static List<String>? _getWhitelistParams(
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner root,
  ) => root.whitelistParams;

  static UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner _setWhitelistParams(
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner root,
    List<String>? value,
  ) => root.copyWith(whitelistParams: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner, List<String>?>
  get blacklistParams =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
        List<String>?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner
            .blacklistParamsPointer,
        get: _getBlacklistParams,
        set: _setBlacklistParams,
      );

  static List<String>? _getBlacklistParams(
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner root,
  ) => root.blacklistParams;

  static UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner _setBlacklistParams(
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner root,
    List<String>? value,
  ) => root.copyWith(blacklistParams: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner, Object?>
  get appendParams =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
        Object?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner
            .appendParamsPointer,
        get: _getAppendParams,
        set: _setAppendParams,
      );

  static Object? _getAppendParams(
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner root,
  ) => root.appendParams;

  static UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner _setAppendParams(
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner root,
    Object? value,
  ) => root.copyWith(appendParams: value);
}

/// Typed lenses over [UpdateUrlEndpointDataUpdateUrlEndpointChannels] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateUrlEndpointDataUpdateUrlEndpointChannels.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateUrlEndpointDataUpdateUrlEndpointChannelsLenses {
  const UpdateUrlEndpointDataUpdateUrlEndpointChannelsLenses();

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointChannels, String> get id =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointChannels, String>(
        path: UpdateUrlEndpointDataUpdateUrlEndpointChannels.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(UpdateUrlEndpointDataUpdateUrlEndpointChannels root) =>
      root.id;

  static UpdateUrlEndpointDataUpdateUrlEndpointChannels _setId(
    UpdateUrlEndpointDataUpdateUrlEndpointChannels root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointChannels, String> get code =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointChannels, String>(
        path: UpdateUrlEndpointDataUpdateUrlEndpointChannels.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(UpdateUrlEndpointDataUpdateUrlEndpointChannels root) =>
      root.code;

  static UpdateUrlEndpointDataUpdateUrlEndpointChannels _setCode(
    UpdateUrlEndpointDataUpdateUrlEndpointChannels root,
    String value,
  ) => root.copyWith(code: value);
}

/// Typed lenses over [UpdateUrlEndpointDataUpdateUrlEndpointParsers] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateUrlEndpointDataUpdateUrlEndpointParsers.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateUrlEndpointDataUpdateUrlEndpointParsersLenses {
  const UpdateUrlEndpointDataUpdateUrlEndpointParsersLenses();

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, String> get id =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, String>(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsers.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(UpdateUrlEndpointDataUpdateUrlEndpointParsers root) =>
      root.id;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setId(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, ParserType>
  get type =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        ParserType
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsers.typePointer,
        get: _getType,
        set: _setType,
      );

  static ParserType _getType(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.type;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setType(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    ParserType value,
  ) => root.copyWith(type: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, List<String>>
  get parents =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        List<String>
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsers.parentsPointer,
        get: _getParents,
        set: _setParents,
      );

  static List<String> _getParents(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.parents;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setParents(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    List<String> value,
  ) => root.copyWith(parents: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, List<String>?>
  get selectors =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        List<String>?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsers.selectorsPointer,
        get: _getSelectors,
        set: _setSelectors,
      );

  static List<String>? _getSelectors(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.selectors;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setSelectors(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    List<String>? value,
  ) => root.copyWith(selectors: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, String?>
  get cleanerName =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, String?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsers.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static String? _getCleanerName(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.cleanerName;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setCleanerName(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    String? value,
  ) => root.copyWith(cleanerName: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>
  get multiple =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsers.multiplePointer,
        get: _getMultiple,
        set: _setMultiple,
      );

  static bool? _getMultiple(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.multiple;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setMultiple(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(multiple: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>
  get isPrivate =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsers.isPrivatePointer,
        get: _getIsPrivate,
        set: _setIsPrivate,
      );

  static bool? _getIsPrivate(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.isPrivate;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setIsPrivate(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(isPrivate: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>
  get unwrapOutput =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsers.unwrapOutputPointer,
        get: _getUnwrapOutput,
        set: _setUnwrapOutput,
      );

  static bool? _getUnwrapOutput(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.unwrapOutput;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setUnwrapOutput(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(unwrapOutput: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>
  get hideFields =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsers.hideFieldsPointer,
        get: _getHideFields,
        set: _setHideFields,
      );

  static bool? _getHideFields(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.hideFields;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setHideFields(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(hideFields: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>
  get parserOptions =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
        path:
            UpdateUrlEndpointDataUpdateUrlEndpointParsers.parserOptionsPointer,
        get: _getParserOptions,
        set: _setParserOptions,
      );

  static Object? _getParserOptions(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.parserOptions;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setParserOptions(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    Object? value,
  ) => root.copyWith(parserOptions: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>
  get transformationOptions =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsers
            .transformationOptionsPointer,
        get: _getTransformationOptions,
        set: _setTransformationOptions,
      );

  static Object? _getTransformationOptions(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.transformationOptions;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers
  _setTransformationOptions(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    Object? value,
  ) => root.copyWith(transformationOptions: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>
  get filteringOptions =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsers
            .filteringOptionsPointer,
        get: _getFilteringOptions,
        set: _setFilteringOptions,
      );

  static Object? _getFilteringOptions(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.filteringOptions;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setFilteringOptions(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    Object? value,
  ) => root.copyWith(filteringOptions: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>
  get isRequired =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsers.isRequiredPointer,
        get: _getIsRequired,
        set: _setIsRequired,
      );

  static bool? _getIsRequired(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.isRequired;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setIsRequired(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(isRequired: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointParsers,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange?
  >
  get range =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        UpdateUrlEndpointDataUpdateUrlEndpointParsersRange?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsers.rangePointer,
        get: _getRange,
        set: _setRange,
      );

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersRange? _getRange(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.range;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setRange(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange? value,
  ) => root.copyWith(range: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointParsers,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions?
  >
  get cleaningOptions =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsers
            .cleaningOptionsPointer,
        get: _getCleaningOptions,
        set: _setCleaningOptions,
      );

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions?
  _getCleaningOptions(UpdateUrlEndpointDataUpdateUrlEndpointParsers root) =>
      root.cleaningOptions;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setCleaningOptions(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions? value,
  ) => root.copyWith(cleaningOptions: value);
}

/// Typed lenses over [UpdateUrlEndpointDataUpdateUrlEndpointParsersRange] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeLenses {
  const UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeLenses();

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsersRange, int>
  get start =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsersRange, int>(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.startPointer,
        get: _getStart,
        set: _setStart,
      );

  static int _getStart(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange root,
  ) => root.start;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersRange _setStart(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange root,
    int value,
  ) => root.copyWith(start: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsersRange, int?>
  get end =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersRange,
        int?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.endPointer,
        get: _getEnd,
        set: _setEnd,
      );

  static int? _getEnd(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange root,
  ) => root.end;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersRange _setEnd(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange root,
    int? value,
  ) => root.copyWith(end: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsersRange, int?>
  get limit =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersRange,
        int?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.limitPointer,
        get: _getLimit,
        set: _setLimit,
      );

  static int? _getLimit(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange root,
  ) => root.limit;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersRange _setLimit(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange root,
    int? value,
  ) => root.copyWith(limit: value);
}

/// Typed lenses over [UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsLenses {
  const UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsLenses();

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    CleanerType?
  >
  get type =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        CleanerType?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .typePointer,
        get: _getType,
        set: _setType,
      );

  static CleanerType? _getType(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.type;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions _setType(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    CleanerType? value,
  ) => root.copyWith(type: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    double?
  >
  get divideBy =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        double?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .divideByPointer,
        get: _getDivideBy,
        set: _setDivideBy,
      );

  static double? _getDivideBy(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.divideBy;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setDivideBy(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    double? value,
  ) => root.copyWith(divideBy: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    double?
  >
  get multiplyBy =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        double?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .multiplyByPointer,
        get: _getMultiplyBy,
        set: _setMultiplyBy,
      );

  static double? _getMultiplyBy(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.multiplyBy;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setMultiplyBy(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    double? value,
  ) => root.copyWith(multiplyBy: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    bool?
  >
  get rejectZero =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        bool?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .rejectZeroPointer,
        get: _getRejectZero,
        set: _setRejectZero,
      );

  static bool? _getRejectZero(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.rejectZero;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setRejectZero(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    bool? value,
  ) => root.copyWith(rejectZero: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    String?
  >
  get rejectPrefix =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        String?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .rejectPrefixPointer,
        get: _getRejectPrefix,
        set: _setRejectPrefix,
      );

  static String? _getRejectPrefix(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.rejectPrefix;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setRejectPrefix(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(rejectPrefix: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    String?
  >
  get rejectContains =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        String?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .rejectContainsPointer,
        get: _getRejectContains,
        set: _setRejectContains,
      );

  static String? _getRejectContains(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.rejectContains;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setRejectContains(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(rejectContains: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    bool?
  >
  get mapKeyValue =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        bool?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .mapKeyValuePointer,
        get: _getMapKeyValue,
        set: _setMapKeyValue,
      );

  static bool? _getMapKeyValue(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.mapKeyValue;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setMapKeyValue(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    bool? value,
  ) => root.copyWith(mapKeyValue: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    List<String>?
  >
  get extractFields =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        List<String>?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .extractFieldsPointer,
        get: _getExtractFields,
        set: _setExtractFields,
      );

  static List<String>? _getExtractFields(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.extractFields;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setExtractFields(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    List<String>? value,
  ) => root.copyWith(extractFields: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    String?
  >
  get mapKeyField =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        String?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .mapKeyFieldPointer,
        get: _getMapKeyField,
        set: _setMapKeyField,
      );

  static String? _getMapKeyField(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.mapKeyField;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setMapKeyField(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(mapKeyField: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    String?
  >
  get mapValueField =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        String?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .mapValueFieldPointer,
        get: _getMapValueField,
        set: _setMapValueField,
      );

  static String? _getMapValueField(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.mapValueField;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setMapValueField(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(mapValueField: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    String?
  >
  get matchUrlParam =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        String?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .matchUrlParamPointer,
        get: _getMatchUrlParam,
        set: _setMatchUrlParam,
      );

  static String? _getMatchUrlParam(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.matchUrlParam;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setMatchUrlParam(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(matchUrlParam: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    bool?
  >
  get multiple =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        bool?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .multiplePointer,
        get: _getMultiple,
        set: _setMultiple,
      );

  static bool? _getMultiple(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.multiple;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setMultiple(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    bool? value,
  ) => root.copyWith(multiple: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions, int?>
  get nth =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        int?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .nthPointer,
        get: _getNth,
        set: _setNth,
      );

  static int? _getNth(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.nth;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions _setNth(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    int? value,
  ) => root.copyWith(nth: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    String?
  >
  get cleanerName =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        String?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static String? _getCleanerName(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.cleanerName;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setCleanerName(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(cleanerName: value);
}

/// Typed lenses over [UpdateUrlEndpointDataUpdateUrlEndpointTemplate] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateUrlEndpointDataUpdateUrlEndpointTemplate.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateUrlEndpointDataUpdateUrlEndpointTemplateLenses {
  const UpdateUrlEndpointDataUpdateUrlEndpointTemplateLenses();

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String> get id =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String>(
        path: UpdateUrlEndpointDataUpdateUrlEndpointTemplate.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(UpdateUrlEndpointDataUpdateUrlEndpointTemplate root) =>
      root.id;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate _setId(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String> get type =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String>(
        path: UpdateUrlEndpointDataUpdateUrlEndpointTemplate.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(UpdateUrlEndpointDataUpdateUrlEndpointTemplate root) =>
      root.type;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate _setType(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
    String value,
  ) => root.copyWith(type: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String?>
  get skuRegex =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpointTemplate.skuRegexPointer,
        get: _getSkuRegex,
        set: _setSkuRegex,
      );

  static String? _getSkuRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
  ) => root.skuRegex;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate _setSkuRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(skuRegex: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String?>
  get slugRegex =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpointTemplate.slugRegexPointer,
        get: _getSlugRegex,
        set: _setSlugRegex,
      );

  static String? _getSlugRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
  ) => root.slugRegex;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate _setSlugRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(slugRegex: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String?>
  get productIdRegex =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpointTemplate
            .productIdRegexPointer,
        get: _getProductIdRegex,
        set: _setProductIdRegex,
      );

  static String? _getProductIdRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
  ) => root.productIdRegex;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate _setProductIdRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(productIdRegex: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String?>
  get identifierRegex =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpointTemplate
            .identifierRegexPointer,
        get: _getIdentifierRegex,
        set: _setIdentifierRegex,
      );

  static String? _getIdentifierRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
  ) => root.identifierRegex;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate _setIdentifierRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(identifierRegex: value);

  ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String?>
  get categorySlugRegex =>
      const ZorphyLens<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String?>(
        path: UpdateUrlEndpointDataUpdateUrlEndpointTemplate
            .categorySlugRegexPointer,
        get: _getCategorySlugRegex,
        set: _setCategorySlugRegex,
      );

  static String? _getCategorySlugRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
  ) => root.categorySlugRegex;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate _setCategorySlugRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(categorySlugRegex: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig?
  >
  get channelConfig =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
        UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig?
      >(
        path:
            UpdateUrlEndpointDataUpdateUrlEndpointTemplate.channelConfigPointer,
        get: _getChannelConfig,
        set: _setChannelConfig,
      );

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig?
  _getChannelConfig(UpdateUrlEndpointDataUpdateUrlEndpointTemplate root) =>
      root.channelConfig;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate _setChannelConfig(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig? value,
  ) => root.copyWith(channelConfig: value);
}

/// Typed lenses over [UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigLenses {
  const UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigLenses();

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
    String
  >
  get id =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
        String
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
            .idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig root,
  ) => root.id;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig _setId(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
    String
  >
  get website =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
        String
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
            .websitePointer,
        get: _getWebsite,
        set: _setWebsite,
      );

  static String _getWebsite(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig root,
  ) => root.website;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
  _setWebsite(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig root,
    String value,
  ) => root.copyWith(website: value);

  ZorphyLens<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
    String?
  >
  get displayName =>
      const ZorphyLens<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
        String?
      >(
        path: UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
            .displayNamePointer,
        get: _getDisplayName,
        set: _setDisplayName,
      );

  static String? _getDisplayName(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig root,
  ) => root.displayName;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
  _setDisplayName(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig root,
    String? value,
  ) => root.copyWith(displayName: value);
}

/// Typed field descriptors over [UpdateUrlEndpointVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateUrlEndpointVariablesFields.all`.
abstract final class UpdateUrlEndpointVariablesFields {
  static const ZorphyField<UpdateUrlEndpointVariables, String> id =
      ZorphyField<UpdateUrlEndpointVariables, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: UpdateUrlEndpointVariables.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<UpdateUrlEndpointVariables, UpdateUrlEndpointInput>
  input = ZorphyField<UpdateUrlEndpointVariables, UpdateUrlEndpointInput>(
    name: 'input',
    jsonKey: 'input',
    pointer: UpdateUrlEndpointVariables.inputPointer,
    get: _getInput,
    set: _setInput,
  );

  static final List<ZorphyField<UpdateUrlEndpointVariables, Object?>> all =
      List.unmodifiable([id.asObject, input.asObject]);

  static String _getId(UpdateUrlEndpointVariables root) => root.id;

  static UpdateUrlEndpointVariables _setId(
    UpdateUrlEndpointVariables root,
    String value,
  ) => root.copyWith(id: value);

  static UpdateUrlEndpointInput _getInput(UpdateUrlEndpointVariables root) =>
      root.input;

  static UpdateUrlEndpointVariables _setInput(
    UpdateUrlEndpointVariables root,
    UpdateUrlEndpointInput value,
  ) => root.copyWith(input: value);
}

/// Typed field descriptors over [UpdateUrlEndpointData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateUrlEndpointDataFields.all`.
abstract final class UpdateUrlEndpointDataFields {
  static const ZorphyField<
    UpdateUrlEndpointData,
    UpdateUrlEndpointDataUpdateUrlEndpoint
  >
  updateUrlEndpoint =
      ZorphyField<
        UpdateUrlEndpointData,
        UpdateUrlEndpointDataUpdateUrlEndpoint
      >(
        name: 'updateUrlEndpoint',
        jsonKey: 'updateUrlEndpoint',
        pointer: UpdateUrlEndpointData.updateUrlEndpointPointer,
        get: _getUpdateUrlEndpoint,
        set: _setUpdateUrlEndpoint,
      );

  static final List<ZorphyField<UpdateUrlEndpointData, Object?>> all =
      List.unmodifiable([updateUrlEndpoint.asObject]);

  static UpdateUrlEndpointDataUpdateUrlEndpoint _getUpdateUrlEndpoint(
    UpdateUrlEndpointData root,
  ) => root.updateUrlEndpoint;

  static UpdateUrlEndpointData _setUpdateUrlEndpoint(
    UpdateUrlEndpointData root,
    UpdateUrlEndpointDataUpdateUrlEndpoint value,
  ) => root.copyWith(updateUrlEndpoint: value);
}

/// Typed field descriptors over [UpdateUrlEndpointDataUpdateUrlEndpoint] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateUrlEndpointDataUpdateUrlEndpointFields.all`.
abstract final class UpdateUrlEndpointDataUpdateUrlEndpointFields {
  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, String> id =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, String>
  name = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, String>
  urlPattern = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, String>(
    name: 'urlPattern',
    jsonKey: 'urlPattern',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.urlPatternPointer,
    get: _getUrlPattern,
    set: _setUrlPattern,
  );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpoint,
    List<String>?
  >
  pathPatterns =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, List<String>?>(
        name: 'pathPatterns',
        jsonKey: 'pathPatterns',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.pathPatternsPointer,
        get: _getPathPatterns,
        set: _setPathPatterns,
      );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, int>
  version = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, int>(
    name: 'version',
    jsonKey: 'version',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.versionPointer,
    get: _getVersion,
    set: _setVersion,
  );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, UrlChannel?>
  channel = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, UrlChannel?>(
    name: 'channel',
    jsonKey: 'channel',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.channelPointer,
    get: _getChannel,
    set: _setChannel,
  );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, int>
  priority = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, int>(
    name: 'priority',
    jsonKey: 'priority',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.priorityPointer,
    get: _getPriority,
    set: _setPriority,
  );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpoint,
    UrlPatternType
  >
  patternType =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, UrlPatternType>(
        name: 'patternType',
        jsonKey: 'patternType',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.patternTypePointer,
        get: _getPatternType,
        set: _setPatternType,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpoint,
    SpaceEncoding
  >
  spaceEncoding =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, SpaceEncoding>(
        name: 'spaceEncoding',
        jsonKey: 'spaceEncoding',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.spaceEncodingPointer,
        get: _getSpaceEncoding,
        set: _setSpaceEncoding,
      );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>
  parameterMappings =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        name: 'parameterMappings',
        jsonKey: 'parameterMappings',
        pointer:
            UpdateUrlEndpointDataUpdateUrlEndpoint.parameterMappingsPointer,
        get: _getParameterMappings,
        set: _setParameterMappings,
      );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>
  additionalParams =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        name: 'additionalParams',
        jsonKey: 'additionalParams',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.additionalParamsPointer,
        get: _getAdditionalParams,
        set: _setAdditionalParams,
      );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, String?>
  queryFormat = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, String?>(
    name: 'queryFormat',
    jsonKey: 'queryFormat',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.queryFormatPointer,
    get: _getQueryFormat,
    set: _setQueryFormat,
  );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, int?>
  maxQueryLength = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, int?>(
    name: 'maxQueryLength',
    jsonKey: 'maxQueryLength',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.maxQueryLengthPointer,
    get: _getMaxQueryLength,
    set: _setMaxQueryLength,
  );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, bool>
  isParsedOnClient = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, bool>(
    name: 'isParsedOnClient',
    jsonKey: 'isParsedOnClient',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.isParsedOnClientPointer,
    get: _getIsParsedOnClient,
    set: _setIsParsedOnClient,
  );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, bool>
  requiresHtml = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, bool>(
    name: 'requiresHtml',
    jsonKey: 'requiresHtml',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.requiresHtmlPointer,
    get: _getRequiresHtml,
    set: _setRequiresHtml,
  );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, String?>
  pageType = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, String?>(
    name: 'pageType',
    jsonKey: 'pageType',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.pageTypePointer,
    get: _getPageType,
    set: _setPageType,
  );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, bool>
  useSparkUrlForParsing =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, bool>(
        name: 'useSparkUrlForParsing',
        jsonKey: 'useSparkUrlForParsing',
        pointer:
            UpdateUrlEndpointDataUpdateUrlEndpoint.useSparkUrlForParsingPointer,
        get: _getUseSparkUrlForParsing,
        set: _setUseSparkUrlForParsing,
      );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, bool>
  forceRefresh = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, bool>(
    name: 'forceRefresh',
    jsonKey: 'forceRefresh',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.forceRefreshPointer,
    get: _getForceRefresh,
    set: _setForceRefresh,
  );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpoint,
    HttpClientType?
  >
  clientType =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, HttpClientType?>(
        name: 'clientType',
        jsonKey: 'clientType',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.clientTypePointer,
        get: _getClientType,
        set: _setClientType,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpoint,
    UserAgentType?
  >
  userAgent =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, UserAgentType?>(
        name: 'userAgent',
        jsonKey: 'userAgent',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.userAgentPointer,
        get: _getUserAgent,
        set: _setUserAgent,
      );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>
  globalSlots = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
    name: 'globalSlots',
    jsonKey: 'globalSlots',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.globalSlotsPointer,
    get: _getGlobalSlots,
    set: _setGlobalSlots,
  );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>
  body = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
    name: 'body',
    jsonKey: 'body',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.bodyPointer,
    get: _getBody,
    set: _setBody,
  );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>
  headers = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
    name: 'headers',
    jsonKey: 'headers',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.headersPointer,
    get: _getHeaders,
    set: _setHeaders,
  );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>
  cookies = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
    name: 'cookies',
    jsonKey: 'cookies',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.cookiesPointer,
    get: _getCookies,
    set: _setCookies,
  );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, RequestType?>
  requestType =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, RequestType?>(
        name: 'requestType',
        jsonKey: 'requestType',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.requestTypePointer,
        get: _getRequestType,
        set: _setRequestType,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpoint,
    HttpResponseType?
  >
  responseType =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, HttpResponseType?>(
        name: 'responseType',
        jsonKey: 'responseType',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.responseTypePointer,
        get: _getResponseType,
        set: _setResponseType,
      );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, int?>
  timeout = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, int?>(
    name: 'timeout',
    jsonKey: 'timeout',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.timeoutPointer,
    get: _getTimeout,
    set: _setTimeout,
  );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, HttpPayload?>
  payloadType =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, HttpPayload?>(
        name: 'payloadType',
        jsonKey: 'payloadType',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.payloadTypePointer,
        get: _getPayloadType,
        set: _setPayloadType,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpoint,
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner?
  >
  urlCleaner =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpoint,
        UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner?
      >(
        name: 'urlCleaner',
        jsonKey: 'urlCleaner',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.urlCleanerPointer,
        get: _getUrlCleaner,
        set: _setUrlCleaner,
      );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, String?>
  countryCode = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, String?>(
    name: 'countryCode',
    jsonKey: 'countryCode',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.countryCodePointer,
    get: _getCountryCode,
    set: _setCountryCode,
  );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, String?>
  channelSlug = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, String?>(
    name: 'channelSlug',
    jsonKey: 'channelSlug',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.channelSlugPointer,
    get: _getChannelSlug,
    set: _setChannelSlug,
  );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpoint,
    List<UpdateUrlEndpointDataUpdateUrlEndpointChannels>
  >
  channels =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpoint,
        List<UpdateUrlEndpointDataUpdateUrlEndpointChannels>
      >(
        name: 'channels',
        jsonKey: 'channels',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpoint,
    List<UpdateUrlEndpointDataUpdateUrlEndpointParsers>?
  >
  parsers =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpoint,
        List<UpdateUrlEndpointDataUpdateUrlEndpointParsers>?
      >(
        name: 'parsers',
        jsonKey: 'parsers',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.parsersPointer,
        get: _getParsers,
        set: _setParsers,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpoint,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate?
  >
  template =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpoint,
        UpdateUrlEndpointDataUpdateUrlEndpointTemplate?
      >(
        name: 'template',
        jsonKey: 'template',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.templatePointer,
        get: _getTemplate,
        set: _setTemplate,
      );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, DateTime>
  createdAt = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, DateTime>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, DateTime>
  updatedAt = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, DateTime>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpoint.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static final List<
    ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    name.asObject,
    urlPattern.asObject,
    pathPatterns.asObject,
    version.asObject,
    channel.asObject,
    priority.asObject,
    patternType.asObject,
    spaceEncoding.asObject,
    parameterMappings.asObject,
    additionalParams.asObject,
    queryFormat.asObject,
    maxQueryLength.asObject,
    isParsedOnClient.asObject,
    requiresHtml.asObject,
    pageType.asObject,
    useSparkUrlForParsing.asObject,
    forceRefresh.asObject,
    clientType.asObject,
    userAgent.asObject,
    globalSlots.asObject,
    body.asObject,
    headers.asObject,
    cookies.asObject,
    requestType.asObject,
    responseType.asObject,
    timeout.asObject,
    payloadType.asObject,
    urlCleaner.asObject,
    countryCode.asObject,
    channelSlug.asObject,
    channels.asObject,
    parsers.asObject,
    template.asObject,
    createdAt.asObject,
    updatedAt.asObject,
  ]);

  static String _getId(UpdateUrlEndpointDataUpdateUrlEndpoint root) => root.id;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setId(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    String value,
  ) => root.copyWith(id: value);

  static String _getName(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.name;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setName(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    String value,
  ) => root.copyWith(name: value);

  static String _getUrlPattern(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.urlPattern;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setUrlPattern(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    String value,
  ) => root.copyWith(urlPattern: value);

  static List<String>? _getPathPatterns(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.pathPatterns;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setPathPatterns(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    List<String>? value,
  ) => root.copyWith(pathPatterns: value);

  static int _getVersion(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.version;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setVersion(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    int value,
  ) => root.copyWith(version: value);

  static UrlChannel? _getChannel(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.channel;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setChannel(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    UrlChannel? value,
  ) => root.copyWith(channel: value);

  static int _getPriority(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.priority;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setPriority(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    int value,
  ) => root.copyWith(priority: value);

  static UrlPatternType _getPatternType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.patternType;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setPatternType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    UrlPatternType value,
  ) => root.copyWith(patternType: value);

  static SpaceEncoding _getSpaceEncoding(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.spaceEncoding;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setSpaceEncoding(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    SpaceEncoding value,
  ) => root.copyWith(spaceEncoding: value);

  static Object? _getParameterMappings(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.parameterMappings;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setParameterMappings(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    Object? value,
  ) => root.copyWith(parameterMappings: value);

  static Object? _getAdditionalParams(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.additionalParams;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setAdditionalParams(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    Object? value,
  ) => root.copyWith(additionalParams: value);

  static String? _getQueryFormat(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.queryFormat;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setQueryFormat(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    String? value,
  ) => root.copyWith(queryFormat: value);

  static int? _getMaxQueryLength(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.maxQueryLength;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setMaxQueryLength(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    int? value,
  ) => root.copyWith(maxQueryLength: value);

  static bool _getIsParsedOnClient(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.isParsedOnClient;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setIsParsedOnClient(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    bool value,
  ) => root.copyWith(isParsedOnClient: value);

  static bool _getRequiresHtml(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.requiresHtml;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setRequiresHtml(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    bool value,
  ) => root.copyWith(requiresHtml: value);

  static String? _getPageType(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.pageType;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setPageType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    String? value,
  ) => root.copyWith(pageType: value);

  static bool _getUseSparkUrlForParsing(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.useSparkUrlForParsing;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setUseSparkUrlForParsing(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    bool value,
  ) => root.copyWith(useSparkUrlForParsing: value);

  static bool _getForceRefresh(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.forceRefresh;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setForceRefresh(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    bool value,
  ) => root.copyWith(forceRefresh: value);

  static HttpClientType? _getClientType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.clientType;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setClientType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    HttpClientType? value,
  ) => root.copyWith(clientType: value);

  static UserAgentType? _getUserAgent(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.userAgent;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setUserAgent(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    UserAgentType? value,
  ) => root.copyWith(userAgent: value);

  static Object? _getGlobalSlots(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.globalSlots;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setGlobalSlots(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    Object? value,
  ) => root.copyWith(globalSlots: value);

  static Object? _getBody(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.body;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setBody(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    Object? value,
  ) => root.copyWith(body: value);

  static Object? _getHeaders(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.headers;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setHeaders(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    Object? value,
  ) => root.copyWith(headers: value);

  static Object? _getCookies(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.cookies;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setCookies(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    Object? value,
  ) => root.copyWith(cookies: value);

  static RequestType? _getRequestType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.requestType;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setRequestType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    RequestType? value,
  ) => root.copyWith(requestType: value);

  static HttpResponseType? _getResponseType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.responseType;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setResponseType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    HttpResponseType? value,
  ) => root.copyWith(responseType: value);

  static int? _getTimeout(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.timeout;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setTimeout(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    int? value,
  ) => root.copyWith(timeout: value);

  static HttpPayload? _getPayloadType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.payloadType;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setPayloadType(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    HttpPayload? value,
  ) => root.copyWith(payloadType: value);

  static UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner? _getUrlCleaner(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.urlCleaner;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setUrlCleaner(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner? value,
  ) => root.copyWith(urlCleaner: value);

  static String? _getCountryCode(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.countryCode;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setCountryCode(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    String? value,
  ) => root.copyWith(countryCode: value);

  static String? _getChannelSlug(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.channelSlug;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setChannelSlug(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    String? value,
  ) => root.copyWith(channelSlug: value);

  static List<UpdateUrlEndpointDataUpdateUrlEndpointChannels> _getChannels(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.channels;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setChannels(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    List<UpdateUrlEndpointDataUpdateUrlEndpointChannels> value,
  ) => root.copyWith(channels: value);

  static List<UpdateUrlEndpointDataUpdateUrlEndpointParsers>? _getParsers(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.parsers;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setParsers(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    List<UpdateUrlEndpointDataUpdateUrlEndpointParsers>? value,
  ) => root.copyWith(parsers: value);

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate? _getTemplate(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
  ) => root.template;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setTemplate(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate? value,
  ) => root.copyWith(template: value);

  static DateTime _getCreatedAt(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.createdAt;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setCreatedAt(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(UpdateUrlEndpointDataUpdateUrlEndpoint root) =>
      root.updatedAt;

  static UpdateUrlEndpointDataUpdateUrlEndpoint _setUpdatedAt(
    UpdateUrlEndpointDataUpdateUrlEndpoint root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerFields.all`.
abstract final class UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerFields {
  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
    String?
  >
  cleanerName =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner, String?>(
        name: 'cleanerName',
        jsonKey: 'cleanerName',
        pointer:
            UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
    List<String>?
  >
  whitelistParams =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
        List<String>?
      >(
        name: 'whitelistParams',
        jsonKey: 'whitelistParams',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner
            .whitelistParamsPointer,
        get: _getWhitelistParams,
        set: _setWhitelistParams,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
    List<String>?
  >
  blacklistParams =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
        List<String>?
      >(
        name: 'blacklistParams',
        jsonKey: 'blacklistParams',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner
            .blacklistParamsPointer,
        get: _getBlacklistParams,
        set: _setBlacklistParams,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
    Object?
  >
  appendParams =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner, Object?>(
        name: 'appendParams',
        jsonKey: 'appendParams',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner
            .appendParamsPointer,
        get: _getAppendParams,
        set: _setAppendParams,
      );

  static final List<
    ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner, Object?>
  >
  all = List.unmodifiable([
    cleanerName.asObject,
    whitelistParams.asObject,
    blacklistParams.asObject,
    appendParams.asObject,
  ]);

  static String? _getCleanerName(
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner root,
  ) => root.cleanerName;

  static UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner _setCleanerName(
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner root,
    String? value,
  ) => root.copyWith(cleanerName: value);

  static List<String>? _getWhitelistParams(
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner root,
  ) => root.whitelistParams;

  static UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner _setWhitelistParams(
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner root,
    List<String>? value,
  ) => root.copyWith(whitelistParams: value);

  static List<String>? _getBlacklistParams(
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner root,
  ) => root.blacklistParams;

  static UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner _setBlacklistParams(
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner root,
    List<String>? value,
  ) => root.copyWith(blacklistParams: value);

  static Object? _getAppendParams(
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner root,
  ) => root.appendParams;

  static UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner _setAppendParams(
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner root,
    Object? value,
  ) => root.copyWith(appendParams: value);
}

/// Typed field descriptors over [UpdateUrlEndpointDataUpdateUrlEndpointChannels] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateUrlEndpointDataUpdateUrlEndpointChannelsFields.all`.
abstract final class UpdateUrlEndpointDataUpdateUrlEndpointChannelsFields {
  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointChannels,
    String
  >
  id = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointChannels, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpointChannels.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointChannels,
    String
  >
  code = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointChannels, String>(
    name: 'code',
    jsonKey: 'code',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpointChannels.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static final List<
    ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointChannels, Object?>
  >
  all = List.unmodifiable([id.asObject, code.asObject]);

  static String _getId(UpdateUrlEndpointDataUpdateUrlEndpointChannels root) =>
      root.id;

  static UpdateUrlEndpointDataUpdateUrlEndpointChannels _setId(
    UpdateUrlEndpointDataUpdateUrlEndpointChannels root,
    String value,
  ) => root.copyWith(id: value);

  static String _getCode(UpdateUrlEndpointDataUpdateUrlEndpointChannels root) =>
      root.code;

  static UpdateUrlEndpointDataUpdateUrlEndpointChannels _setCode(
    UpdateUrlEndpointDataUpdateUrlEndpointChannels root,
    String value,
  ) => root.copyWith(code: value);
}

/// Typed field descriptors over [UpdateUrlEndpointDataUpdateUrlEndpointParsers] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateUrlEndpointDataUpdateUrlEndpointParsersFields.all`.
abstract final class UpdateUrlEndpointDataUpdateUrlEndpointParsersFields {
  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsers,
    String
  >
  id = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsers.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsers,
    ParserType
  >
  type = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, ParserType>(
    name: 'type',
    jsonKey: 'type',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsers.typePointer,
    get: _getType,
    set: _setType,
  );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsers,
    List<String>
  >
  parents =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, List<String>>(
        name: 'parents',
        jsonKey: 'parents',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsers.parentsPointer,
        get: _getParents,
        set: _setParents,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsers,
    List<String>?
  >
  selectors =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, List<String>?>(
        name: 'selectors',
        jsonKey: 'selectors',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsers.selectorsPointer,
        get: _getSelectors,
        set: _setSelectors,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsers,
    String?
  >
  cleanerName =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, String?>(
        name: 'cleanerName',
        jsonKey: 'cleanerName',
        pointer:
            UpdateUrlEndpointDataUpdateUrlEndpointParsers.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>
  multiple = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>(
    name: 'multiple',
    jsonKey: 'multiple',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsers.multiplePointer,
    get: _getMultiple,
    set: _setMultiple,
  );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>
  isPrivate = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>(
    name: 'isPrivate',
    jsonKey: 'isPrivate',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsers.isPrivatePointer,
    get: _getIsPrivate,
    set: _setIsPrivate,
  );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>
  unwrapOutput =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>(
        name: 'unwrapOutput',
        jsonKey: 'unwrapOutput',
        pointer:
            UpdateUrlEndpointDataUpdateUrlEndpointParsers.unwrapOutputPointer,
        get: _getUnwrapOutput,
        set: _setUnwrapOutput,
      );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>
  hideFields =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>(
        name: 'hideFields',
        jsonKey: 'hideFields',
        pointer:
            UpdateUrlEndpointDataUpdateUrlEndpointParsers.hideFieldsPointer,
        get: _getHideFields,
        set: _setHideFields,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsers,
    Object?
  >
  parserOptions =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
        name: 'parserOptions',
        jsonKey: 'parserOptions',
        pointer:
            UpdateUrlEndpointDataUpdateUrlEndpointParsers.parserOptionsPointer,
        get: _getParserOptions,
        set: _setParserOptions,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsers,
    Object?
  >
  transformationOptions =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
        name: 'transformationOptions',
        jsonKey: 'transformationOptions',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsers
            .transformationOptionsPointer,
        get: _getTransformationOptions,
        set: _setTransformationOptions,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsers,
    Object?
  >
  filteringOptions =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>(
        name: 'filteringOptions',
        jsonKey: 'filteringOptions',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsers
            .filteringOptionsPointer,
        get: _getFilteringOptions,
        set: _setFilteringOptions,
      );

  static const ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>
  isRequired =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, bool?>(
        name: 'isRequired',
        jsonKey: 'isRequired',
        pointer:
            UpdateUrlEndpointDataUpdateUrlEndpointParsers.isRequiredPointer,
        get: _getIsRequired,
        set: _setIsRequired,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsers,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange?
  >
  range =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        UpdateUrlEndpointDataUpdateUrlEndpointParsersRange?
      >(
        name: 'range',
        jsonKey: 'range',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsers.rangePointer,
        get: _getRange,
        set: _setRange,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsers,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions?
  >
  cleaningOptions =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions?
      >(
        name: 'cleaningOptions',
        jsonKey: 'cleaningOptions',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsers
            .cleaningOptionsPointer,
        get: _getCleaningOptions,
        set: _setCleaningOptions,
      );

  static final List<
    ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    type.asObject,
    parents.asObject,
    selectors.asObject,
    cleanerName.asObject,
    multiple.asObject,
    isPrivate.asObject,
    unwrapOutput.asObject,
    hideFields.asObject,
    parserOptions.asObject,
    transformationOptions.asObject,
    filteringOptions.asObject,
    isRequired.asObject,
    range.asObject,
    cleaningOptions.asObject,
  ]);

  static String _getId(UpdateUrlEndpointDataUpdateUrlEndpointParsers root) =>
      root.id;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setId(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    String value,
  ) => root.copyWith(id: value);

  static ParserType _getType(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.type;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setType(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    ParserType value,
  ) => root.copyWith(type: value);

  static List<String> _getParents(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.parents;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setParents(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    List<String> value,
  ) => root.copyWith(parents: value);

  static List<String>? _getSelectors(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.selectors;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setSelectors(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    List<String>? value,
  ) => root.copyWith(selectors: value);

  static String? _getCleanerName(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.cleanerName;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setCleanerName(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    String? value,
  ) => root.copyWith(cleanerName: value);

  static bool? _getMultiple(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.multiple;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setMultiple(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(multiple: value);

  static bool? _getIsPrivate(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.isPrivate;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setIsPrivate(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(isPrivate: value);

  static bool? _getUnwrapOutput(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.unwrapOutput;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setUnwrapOutput(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(unwrapOutput: value);

  static bool? _getHideFields(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.hideFields;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setHideFields(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(hideFields: value);

  static Object? _getParserOptions(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.parserOptions;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setParserOptions(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    Object? value,
  ) => root.copyWith(parserOptions: value);

  static Object? _getTransformationOptions(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.transformationOptions;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers
  _setTransformationOptions(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    Object? value,
  ) => root.copyWith(transformationOptions: value);

  static Object? _getFilteringOptions(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.filteringOptions;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setFilteringOptions(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    Object? value,
  ) => root.copyWith(filteringOptions: value);

  static bool? _getIsRequired(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.isRequired;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setIsRequired(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(isRequired: value);

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersRange? _getRange(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
  ) => root.range;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setRange(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange? value,
  ) => root.copyWith(range: value);

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions?
  _getCleaningOptions(UpdateUrlEndpointDataUpdateUrlEndpointParsers root) =>
      root.cleaningOptions;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsers _setCleaningOptions(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers root,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions? value,
  ) => root.copyWith(cleaningOptions: value);
}

/// Typed field descriptors over [UpdateUrlEndpointDataUpdateUrlEndpointParsersRange] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeFields.all`.
abstract final class UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeFields {
  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange,
    int
  >
  start = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsersRange, int>(
    name: 'start',
    jsonKey: 'start',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.startPointer,
    get: _getStart,
    set: _setStart,
  );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange,
    int?
  >
  end = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsersRange, int?>(
    name: 'end',
    jsonKey: 'end',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.endPointer,
    get: _getEnd,
    set: _setEnd,
  );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange,
    int?
  >
  limit = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsersRange, int?>(
    name: 'limit',
    jsonKey: 'limit',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.limitPointer,
    get: _getLimit,
    set: _setLimit,
  );

  static final List<
    ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointParsersRange, Object?>
  >
  all = List.unmodifiable([start.asObject, end.asObject, limit.asObject]);

  static int _getStart(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange root,
  ) => root.start;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersRange _setStart(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange root,
    int value,
  ) => root.copyWith(start: value);

  static int? _getEnd(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange root,
  ) => root.end;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersRange _setEnd(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange root,
    int? value,
  ) => root.copyWith(end: value);

  static int? _getLimit(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange root,
  ) => root.limit;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersRange _setLimit(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange root,
    int? value,
  ) => root.copyWith(limit: value);
}

/// Typed field descriptors over [UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsFields.all`.
abstract final class UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsFields {
  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    CleanerType?
  >
  type =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        CleanerType?
      >(
        name: 'type',
        jsonKey: 'type',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    double?
  >
  divideBy =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        double?
      >(
        name: 'divideBy',
        jsonKey: 'divideBy',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .divideByPointer,
        get: _getDivideBy,
        set: _setDivideBy,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    double?
  >
  multiplyBy =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        double?
      >(
        name: 'multiplyBy',
        jsonKey: 'multiplyBy',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .multiplyByPointer,
        get: _getMultiplyBy,
        set: _setMultiplyBy,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    bool?
  >
  rejectZero =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        bool?
      >(
        name: 'rejectZero',
        jsonKey: 'rejectZero',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .rejectZeroPointer,
        get: _getRejectZero,
        set: _setRejectZero,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    String?
  >
  rejectPrefix =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        String?
      >(
        name: 'rejectPrefix',
        jsonKey: 'rejectPrefix',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .rejectPrefixPointer,
        get: _getRejectPrefix,
        set: _setRejectPrefix,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    String?
  >
  rejectContains =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        String?
      >(
        name: 'rejectContains',
        jsonKey: 'rejectContains',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .rejectContainsPointer,
        get: _getRejectContains,
        set: _setRejectContains,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    bool?
  >
  mapKeyValue =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        bool?
      >(
        name: 'mapKeyValue',
        jsonKey: 'mapKeyValue',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .mapKeyValuePointer,
        get: _getMapKeyValue,
        set: _setMapKeyValue,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    List<String>?
  >
  extractFields =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        List<String>?
      >(
        name: 'extractFields',
        jsonKey: 'extractFields',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .extractFieldsPointer,
        get: _getExtractFields,
        set: _setExtractFields,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    String?
  >
  mapKeyField =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        String?
      >(
        name: 'mapKeyField',
        jsonKey: 'mapKeyField',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .mapKeyFieldPointer,
        get: _getMapKeyField,
        set: _setMapKeyField,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    String?
  >
  mapValueField =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        String?
      >(
        name: 'mapValueField',
        jsonKey: 'mapValueField',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .mapValueFieldPointer,
        get: _getMapValueField,
        set: _setMapValueField,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    String?
  >
  matchUrlParam =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        String?
      >(
        name: 'matchUrlParam',
        jsonKey: 'matchUrlParam',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .matchUrlParamPointer,
        get: _getMatchUrlParam,
        set: _setMatchUrlParam,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    bool?
  >
  multiple =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        bool?
      >(
        name: 'multiple',
        jsonKey: 'multiple',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .multiplePointer,
        get: _getMultiple,
        set: _setMultiple,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    int?
  >
  nth =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        int?
      >(
        name: 'nth',
        jsonKey: 'nth',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .nthPointer,
        get: _getNth,
        set: _setNth,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    String?
  >
  cleanerName =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        String?
      >(
        name: 'cleanerName',
        jsonKey: 'cleanerName',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
            .cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static final List<
    ZorphyField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
      Object?
    >
  >
  all = List.unmodifiable([
    type.asObject,
    divideBy.asObject,
    multiplyBy.asObject,
    rejectZero.asObject,
    rejectPrefix.asObject,
    rejectContains.asObject,
    mapKeyValue.asObject,
    extractFields.asObject,
    mapKeyField.asObject,
    mapValueField.asObject,
    matchUrlParam.asObject,
    multiple.asObject,
    nth.asObject,
    cleanerName.asObject,
  ]);

  static CleanerType? _getType(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.type;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions _setType(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    CleanerType? value,
  ) => root.copyWith(type: value);

  static double? _getDivideBy(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.divideBy;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setDivideBy(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    double? value,
  ) => root.copyWith(divideBy: value);

  static double? _getMultiplyBy(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.multiplyBy;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setMultiplyBy(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    double? value,
  ) => root.copyWith(multiplyBy: value);

  static bool? _getRejectZero(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.rejectZero;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setRejectZero(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    bool? value,
  ) => root.copyWith(rejectZero: value);

  static String? _getRejectPrefix(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.rejectPrefix;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setRejectPrefix(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(rejectPrefix: value);

  static String? _getRejectContains(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.rejectContains;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setRejectContains(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(rejectContains: value);

  static bool? _getMapKeyValue(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.mapKeyValue;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setMapKeyValue(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    bool? value,
  ) => root.copyWith(mapKeyValue: value);

  static List<String>? _getExtractFields(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.extractFields;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setExtractFields(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    List<String>? value,
  ) => root.copyWith(extractFields: value);

  static String? _getMapKeyField(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.mapKeyField;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setMapKeyField(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(mapKeyField: value);

  static String? _getMapValueField(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.mapValueField;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setMapValueField(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(mapValueField: value);

  static String? _getMatchUrlParam(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.matchUrlParam;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setMatchUrlParam(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(matchUrlParam: value);

  static bool? _getMultiple(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.multiple;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setMultiple(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    bool? value,
  ) => root.copyWith(multiple: value);

  static int? _getNth(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.nth;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions _setNth(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    int? value,
  ) => root.copyWith(nth: value);

  static String? _getCleanerName(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
  ) => root.cleanerName;

  static UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  _setCleanerName(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(cleanerName: value);
}

/// Typed field descriptors over [UpdateUrlEndpointDataUpdateUrlEndpointTemplate] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateUrlEndpointDataUpdateUrlEndpointTemplateFields.all`.
abstract final class UpdateUrlEndpointDataUpdateUrlEndpointTemplateFields {
  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
    String
  >
  id = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpointTemplate.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
    String
  >
  type = ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String>(
    name: 'type',
    jsonKey: 'type',
    pointer: UpdateUrlEndpointDataUpdateUrlEndpointTemplate.typePointer,
    get: _getType,
    set: _setType,
  );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
    String?
  >
  skuRegex =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String?>(
        name: 'skuRegex',
        jsonKey: 'skuRegex',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointTemplate.skuRegexPointer,
        get: _getSkuRegex,
        set: _setSkuRegex,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
    String?
  >
  slugRegex =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String?>(
        name: 'slugRegex',
        jsonKey: 'slugRegex',
        pointer:
            UpdateUrlEndpointDataUpdateUrlEndpointTemplate.slugRegexPointer,
        get: _getSlugRegex,
        set: _setSlugRegex,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
    String?
  >
  productIdRegex =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String?>(
        name: 'productIdRegex',
        jsonKey: 'productIdRegex',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointTemplate
            .productIdRegexPointer,
        get: _getProductIdRegex,
        set: _setProductIdRegex,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
    String?
  >
  identifierRegex =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String?>(
        name: 'identifierRegex',
        jsonKey: 'identifierRegex',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointTemplate
            .identifierRegexPointer,
        get: _getIdentifierRegex,
        set: _setIdentifierRegex,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
    String?
  >
  categorySlugRegex =
      ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, String?>(
        name: 'categorySlugRegex',
        jsonKey: 'categorySlugRegex',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointTemplate
            .categorySlugRegexPointer,
        get: _getCategorySlugRegex,
        set: _setCategorySlugRegex,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig?
  >
  channelConfig =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
        UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig?
      >(
        name: 'channelConfig',
        jsonKey: 'channelConfig',
        pointer:
            UpdateUrlEndpointDataUpdateUrlEndpointTemplate.channelConfigPointer,
        get: _getChannelConfig,
        set: _setChannelConfig,
      );

  static final List<
    ZorphyField<UpdateUrlEndpointDataUpdateUrlEndpointTemplate, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    type.asObject,
    skuRegex.asObject,
    slugRegex.asObject,
    productIdRegex.asObject,
    identifierRegex.asObject,
    categorySlugRegex.asObject,
    channelConfig.asObject,
  ]);

  static String _getId(UpdateUrlEndpointDataUpdateUrlEndpointTemplate root) =>
      root.id;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate _setId(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
    String value,
  ) => root.copyWith(id: value);

  static String _getType(UpdateUrlEndpointDataUpdateUrlEndpointTemplate root) =>
      root.type;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate _setType(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
    String value,
  ) => root.copyWith(type: value);

  static String? _getSkuRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
  ) => root.skuRegex;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate _setSkuRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(skuRegex: value);

  static String? _getSlugRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
  ) => root.slugRegex;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate _setSlugRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(slugRegex: value);

  static String? _getProductIdRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
  ) => root.productIdRegex;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate _setProductIdRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(productIdRegex: value);

  static String? _getIdentifierRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
  ) => root.identifierRegex;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate _setIdentifierRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(identifierRegex: value);

  static String? _getCategorySlugRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
  ) => root.categorySlugRegex;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate _setCategorySlugRegex(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(categorySlugRegex: value);

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig?
  _getChannelConfig(UpdateUrlEndpointDataUpdateUrlEndpointTemplate root) =>
      root.channelConfig;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplate _setChannelConfig(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate root,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig? value,
  ) => root.copyWith(channelConfig: value);
}

/// Typed field descriptors over [UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigFields.all`.
abstract final class UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigFields {
  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
    String
  >
  id =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
            .idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
    String
  >
  website =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
        String
      >(
        name: 'website',
        jsonKey: 'website',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
            .websitePointer,
        get: _getWebsite,
        set: _setWebsite,
      );

  static const ZorphyField<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
    String?
  >
  displayName =
      ZorphyField<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
        String?
      >(
        name: 'displayName',
        jsonKey: 'displayName',
        pointer: UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
            .displayNamePointer,
        get: _getDisplayName,
        set: _setDisplayName,
      );

  static final List<
    ZorphyField<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
      Object?
    >
  >
  all = List.unmodifiable([
    id.asObject,
    website.asObject,
    displayName.asObject,
  ]);

  static String _getId(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig root,
  ) => root.id;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig _setId(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig root,
    String value,
  ) => root.copyWith(id: value);

  static String _getWebsite(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig root,
  ) => root.website;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
  _setWebsite(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig root,
    String value,
  ) => root.copyWith(website: value);

  static String? _getDisplayName(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig root,
  ) => root.displayName;

  static UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
  _setDisplayName(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig root,
    String? value,
  ) => root.copyWith(displayName: value);
}

/// The reflection-free value descriptor for [UpdateUrlEndpointVariables] (arrrrny/zorphy#1167).
final class _UpdateUrlEndpointVariablesDescriptor
    implements ZorphyValueDescriptor<UpdateUrlEndpointVariables> {
  const _UpdateUrlEndpointVariablesDescriptor._();

  static final List<ZorphyDescriptorField<UpdateUrlEndpointVariables, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateUrlEndpointVariables, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointVariables, Object?>(
      'input',
      (entity) => entity.input,
      (entity, value) =>
          entity.copyWith(input: value as UpdateUrlEndpointInput),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateUrlEndpointVariables.idPointer,
    UpdateUrlEndpointVariables.inputPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateUrlEndpointVariables.idPointer,
    UpdateUrlEndpointVariables.inputPointer,
  ];

  String get typeName {
    return 'UpdateUrlEndpointVariables';
  }

  List<ZorphyDescriptorField<UpdateUrlEndpointVariables, Object?>> get fields {
    return [
      ZorphyDescriptorField<UpdateUrlEndpointVariables, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointVariables, Object?>(
        'input',
        (entity) => entity.input,
        (entity, value) =>
            entity.copyWith(input: value as UpdateUrlEndpointInput),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateUrlEndpointVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateUrlEndpointVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateUrlEndpointVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateUrlEndpointVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateUrlEndpointVariables, Object?>?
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

/// The reflection-free value descriptor for [UpdateUrlEndpointData] (arrrrny/zorphy#1167).
final class _UpdateUrlEndpointDataDescriptor
    implements ZorphyValueDescriptor<UpdateUrlEndpointData> {
  const _UpdateUrlEndpointDataDescriptor._();

  static final List<ZorphyDescriptorField<UpdateUrlEndpointData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'id',
      (entity) => entity.updateUrlEndpoint.id,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          id: value as String,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'name',
      (entity) => entity.updateUrlEndpoint.name,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          name: value as String,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'urlPattern',
      (entity) => entity.updateUrlEndpoint.urlPattern,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          urlPattern: value as String,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'pathPatterns',
      (entity) => entity.updateUrlEndpoint.pathPatterns,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          pathPatterns: value as List<String>?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'version',
      (entity) => entity.updateUrlEndpoint.version,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          version: value as int,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'channel',
      (entity) => entity.updateUrlEndpoint.channel,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          channel: value as UrlChannel?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'priority',
      (entity) => entity.updateUrlEndpoint.priority,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          priority: value as int,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'patternType',
      (entity) => entity.updateUrlEndpoint.patternType,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          patternType: value as UrlPatternType,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'spaceEncoding',
      (entity) => entity.updateUrlEndpoint.spaceEncoding,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          spaceEncoding: value as SpaceEncoding,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'parameterMappings',
      (entity) => entity.updateUrlEndpoint.parameterMappings,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          parameterMappings: value,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'additionalParams',
      (entity) => entity.updateUrlEndpoint.additionalParams,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          additionalParams: value,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'queryFormat',
      (entity) => entity.updateUrlEndpoint.queryFormat,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          queryFormat: value as String?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'maxQueryLength',
      (entity) => entity.updateUrlEndpoint.maxQueryLength,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          maxQueryLength: value as int?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'isParsedOnClient',
      (entity) => entity.updateUrlEndpoint.isParsedOnClient,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          isParsedOnClient: value as bool,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'requiresHtml',
      (entity) => entity.updateUrlEndpoint.requiresHtml,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          requiresHtml: value as bool,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'pageType',
      (entity) => entity.updateUrlEndpoint.pageType,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          pageType: value as String?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'useSparkUrlForParsing',
      (entity) => entity.updateUrlEndpoint.useSparkUrlForParsing,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          useSparkUrlForParsing: value as bool,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'forceRefresh',
      (entity) => entity.updateUrlEndpoint.forceRefresh,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          forceRefresh: value as bool,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'clientType',
      (entity) => entity.updateUrlEndpoint.clientType,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          clientType: value as HttpClientType?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'userAgent',
      (entity) => entity.updateUrlEndpoint.userAgent,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          userAgent: value as UserAgentType?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'globalSlots',
      (entity) => entity.updateUrlEndpoint.globalSlots,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          globalSlots: value,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'body',
      (entity) => entity.updateUrlEndpoint.body,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(body: value),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'headers',
      (entity) => entity.updateUrlEndpoint.headers,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(headers: value),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'cookies',
      (entity) => entity.updateUrlEndpoint.cookies,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(cookies: value),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'requestType',
      (entity) => entity.updateUrlEndpoint.requestType,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          requestType: value as RequestType?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'responseType',
      (entity) => entity.updateUrlEndpoint.responseType,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          responseType: value as HttpResponseType?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'timeout',
      (entity) => entity.updateUrlEndpoint.timeout,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          timeout: value as int?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'payloadType',
      (entity) => entity.updateUrlEndpoint.payloadType,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          payloadType: value as HttpPayload?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'cleanerName',
      (entity) => entity.updateUrlEndpoint.urlCleaner != null
          ? entity.updateUrlEndpoint.urlCleaner!.cleanerName
          : null,
      (entity, value) => entity.updateUrlEndpoint.urlCleaner != null
          ? entity.copyWith(
              updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
                urlCleaner: entity.updateUrlEndpoint.urlCleaner!.copyWith(
                  cleanerName: value as String?,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'whitelistParams',
      (entity) => entity.updateUrlEndpoint.urlCleaner != null
          ? entity.updateUrlEndpoint.urlCleaner!.whitelistParams
          : null,
      (entity, value) => entity.updateUrlEndpoint.urlCleaner != null
          ? entity.copyWith(
              updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
                urlCleaner: entity.updateUrlEndpoint.urlCleaner!.copyWith(
                  whitelistParams: value as List<String>?,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'blacklistParams',
      (entity) => entity.updateUrlEndpoint.urlCleaner != null
          ? entity.updateUrlEndpoint.urlCleaner!.blacklistParams
          : null,
      (entity, value) => entity.updateUrlEndpoint.urlCleaner != null
          ? entity.copyWith(
              updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
                urlCleaner: entity.updateUrlEndpoint.urlCleaner!.copyWith(
                  blacklistParams: value as List<String>?,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'appendParams',
      (entity) => entity.updateUrlEndpoint.urlCleaner != null
          ? entity.updateUrlEndpoint.urlCleaner!.appendParams
          : null,
      (entity, value) => entity.updateUrlEndpoint.urlCleaner != null
          ? entity.copyWith(
              updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
                urlCleaner: entity.updateUrlEndpoint.urlCleaner!.copyWith(
                  appendParams: value,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'countryCode',
      (entity) => entity.updateUrlEndpoint.countryCode,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          countryCode: value as String?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'channelSlug',
      (entity) => entity.updateUrlEndpoint.channelSlug,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          channelSlug: value as String?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'channels',
      (entity) => entity.updateUrlEndpoint.channels,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          channels:
              value as List<UpdateUrlEndpointDataUpdateUrlEndpointChannels>,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'parsers',
      (entity) => entity.updateUrlEndpoint.parsers,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          parsers:
              value as List<UpdateUrlEndpointDataUpdateUrlEndpointParsers>?,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'id',
      (entity) => entity.updateUrlEndpoint.template != null
          ? entity.updateUrlEndpoint.template!.id
          : null,
      (entity, value) => entity.updateUrlEndpoint.template != null
          ? entity.copyWith(
              updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
                template: entity.updateUrlEndpoint.template!.copyWith(
                  id: value as String,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'type',
      (entity) => entity.updateUrlEndpoint.template != null
          ? entity.updateUrlEndpoint.template!.type
          : null,
      (entity, value) => entity.updateUrlEndpoint.template != null
          ? entity.copyWith(
              updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
                template: entity.updateUrlEndpoint.template!.copyWith(
                  type: value as String,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'skuRegex',
      (entity) => entity.updateUrlEndpoint.template != null
          ? entity.updateUrlEndpoint.template!.skuRegex
          : null,
      (entity, value) => entity.updateUrlEndpoint.template != null
          ? entity.copyWith(
              updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
                template: entity.updateUrlEndpoint.template!.copyWith(
                  skuRegex: value as String?,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'slugRegex',
      (entity) => entity.updateUrlEndpoint.template != null
          ? entity.updateUrlEndpoint.template!.slugRegex
          : null,
      (entity, value) => entity.updateUrlEndpoint.template != null
          ? entity.copyWith(
              updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
                template: entity.updateUrlEndpoint.template!.copyWith(
                  slugRegex: value as String?,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'productIdRegex',
      (entity) => entity.updateUrlEndpoint.template != null
          ? entity.updateUrlEndpoint.template!.productIdRegex
          : null,
      (entity, value) => entity.updateUrlEndpoint.template != null
          ? entity.copyWith(
              updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
                template: entity.updateUrlEndpoint.template!.copyWith(
                  productIdRegex: value as String?,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'identifierRegex',
      (entity) => entity.updateUrlEndpoint.template != null
          ? entity.updateUrlEndpoint.template!.identifierRegex
          : null,
      (entity, value) => entity.updateUrlEndpoint.template != null
          ? entity.copyWith(
              updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
                template: entity.updateUrlEndpoint.template!.copyWith(
                  identifierRegex: value as String?,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'categorySlugRegex',
      (entity) => entity.updateUrlEndpoint.template != null
          ? entity.updateUrlEndpoint.template!.categorySlugRegex
          : null,
      (entity, value) => entity.updateUrlEndpoint.template != null
          ? entity.copyWith(
              updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
                template: entity.updateUrlEndpoint.template!.copyWith(
                  categorySlugRegex: value as String?,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'id',
      (entity) =>
          entity.updateUrlEndpoint.template != null &&
              entity.updateUrlEndpoint.template!.channelConfig != null
          ? entity.updateUrlEndpoint.template!.channelConfig!.id
          : null,
      (entity, value) =>
          entity.updateUrlEndpoint.template != null &&
              entity.updateUrlEndpoint.template!.channelConfig != null
          ? entity.copyWith(
              updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
                template: entity.updateUrlEndpoint.template!.copyWith(
                  channelConfig: entity
                      .updateUrlEndpoint
                      .template!
                      .channelConfig!
                      .copyWith(id: value as String),
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'website',
      (entity) =>
          entity.updateUrlEndpoint.template != null &&
              entity.updateUrlEndpoint.template!.channelConfig != null
          ? entity.updateUrlEndpoint.template!.channelConfig!.website
          : null,
      (entity, value) =>
          entity.updateUrlEndpoint.template != null &&
              entity.updateUrlEndpoint.template!.channelConfig != null
          ? entity.copyWith(
              updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
                template: entity.updateUrlEndpoint.template!.copyWith(
                  channelConfig: entity
                      .updateUrlEndpoint
                      .template!
                      .channelConfig!
                      .copyWith(website: value as String),
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'displayName',
      (entity) =>
          entity.updateUrlEndpoint.template != null &&
              entity.updateUrlEndpoint.template!.channelConfig != null
          ? entity.updateUrlEndpoint.template!.channelConfig!.displayName
          : null,
      (entity, value) =>
          entity.updateUrlEndpoint.template != null &&
              entity.updateUrlEndpoint.template!.channelConfig != null
          ? entity.copyWith(
              updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
                template: entity.updateUrlEndpoint.template!.copyWith(
                  channelConfig: entity
                      .updateUrlEndpoint
                      .template!
                      .channelConfig!
                      .copyWith(displayName: value as String?),
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'createdAt',
      (entity) => entity.updateUrlEndpoint.createdAt,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          createdAt: value as DateTime,
        ),
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
      'updatedAt',
      (entity) => entity.updateUrlEndpoint.updatedAt,
      (entity, value) => entity.copyWith(
        updateUrlEndpoint: entity.updateUrlEndpoint.copyWith(
          updatedAt: value as DateTime,
        ),
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    '/updateUrlEndpoint/id',
    '/updateUrlEndpoint/name',
    '/updateUrlEndpoint/urlPattern',
    '/updateUrlEndpoint/pathPatterns',
    '/updateUrlEndpoint/version',
    '/updateUrlEndpoint/channel',
    '/updateUrlEndpoint/priority',
    '/updateUrlEndpoint/patternType',
    '/updateUrlEndpoint/spaceEncoding',
    '/updateUrlEndpoint/parameterMappings',
    '/updateUrlEndpoint/additionalParams',
    '/updateUrlEndpoint/queryFormat',
    '/updateUrlEndpoint/maxQueryLength',
    '/updateUrlEndpoint/isParsedOnClient',
    '/updateUrlEndpoint/requiresHtml',
    '/updateUrlEndpoint/pageType',
    '/updateUrlEndpoint/useSparkUrlForParsing',
    '/updateUrlEndpoint/forceRefresh',
    '/updateUrlEndpoint/clientType',
    '/updateUrlEndpoint/userAgent',
    '/updateUrlEndpoint/globalSlots',
    '/updateUrlEndpoint/body',
    '/updateUrlEndpoint/headers',
    '/updateUrlEndpoint/cookies',
    '/updateUrlEndpoint/requestType',
    '/updateUrlEndpoint/responseType',
    '/updateUrlEndpoint/timeout',
    '/updateUrlEndpoint/payloadType',
    '/updateUrlEndpoint/urlCleaner/cleanerName',
    '/updateUrlEndpoint/urlCleaner/whitelistParams',
    '/updateUrlEndpoint/urlCleaner/blacklistParams',
    '/updateUrlEndpoint/urlCleaner/appendParams',
    '/updateUrlEndpoint/countryCode',
    '/updateUrlEndpoint/channelSlug',
    '/updateUrlEndpoint/channels',
    '/updateUrlEndpoint/parsers',
    '/updateUrlEndpoint/template/id',
    '/updateUrlEndpoint/template/type',
    '/updateUrlEndpoint/template/skuRegex',
    '/updateUrlEndpoint/template/slugRegex',
    '/updateUrlEndpoint/template/productIdRegex',
    '/updateUrlEndpoint/template/identifierRegex',
    '/updateUrlEndpoint/template/categorySlugRegex',
    '/updateUrlEndpoint/template/channelConfig/id',
    '/updateUrlEndpoint/template/channelConfig/website',
    '/updateUrlEndpoint/template/channelConfig/displayName',
    '/updateUrlEndpoint/createdAt',
    '/updateUrlEndpoint/updatedAt',
  ];

  static final List<String> _descriptorWirePointers = [
    '/updateUrlEndpoint/id',
    '/updateUrlEndpoint/name',
    '/updateUrlEndpoint/urlPattern',
    '/updateUrlEndpoint/pathPatterns',
    '/updateUrlEndpoint/version',
    '/updateUrlEndpoint/channel',
    '/updateUrlEndpoint/priority',
    '/updateUrlEndpoint/patternType',
    '/updateUrlEndpoint/spaceEncoding',
    '/updateUrlEndpoint/parameterMappings',
    '/updateUrlEndpoint/additionalParams',
    '/updateUrlEndpoint/queryFormat',
    '/updateUrlEndpoint/maxQueryLength',
    '/updateUrlEndpoint/isParsedOnClient',
    '/updateUrlEndpoint/requiresHtml',
    '/updateUrlEndpoint/pageType',
    '/updateUrlEndpoint/useSparkUrlForParsing',
    '/updateUrlEndpoint/forceRefresh',
    '/updateUrlEndpoint/clientType',
    '/updateUrlEndpoint/userAgent',
    '/updateUrlEndpoint/globalSlots',
    '/updateUrlEndpoint/body',
    '/updateUrlEndpoint/headers',
    '/updateUrlEndpoint/cookies',
    '/updateUrlEndpoint/requestType',
    '/updateUrlEndpoint/responseType',
    '/updateUrlEndpoint/timeout',
    '/updateUrlEndpoint/payloadType',
    '/updateUrlEndpoint/urlCleaner/cleanerName',
    '/updateUrlEndpoint/urlCleaner/whitelistParams',
    '/updateUrlEndpoint/urlCleaner/blacklistParams',
    '/updateUrlEndpoint/urlCleaner/appendParams',
    '/updateUrlEndpoint/countryCode',
    '/updateUrlEndpoint/channelSlug',
    '/updateUrlEndpoint/channels',
    '/updateUrlEndpoint/parsers',
    '/updateUrlEndpoint/template/id',
    '/updateUrlEndpoint/template/type',
    '/updateUrlEndpoint/template/skuRegex',
    '/updateUrlEndpoint/template/slugRegex',
    '/updateUrlEndpoint/template/productIdRegex',
    '/updateUrlEndpoint/template/identifierRegex',
    '/updateUrlEndpoint/template/categorySlugRegex',
    '/updateUrlEndpoint/template/channelConfig/id',
    '/updateUrlEndpoint/template/channelConfig/website',
    '/updateUrlEndpoint/template/channelConfig/displayName',
    '/updateUrlEndpoint/createdAt',
    '/updateUrlEndpoint/updatedAt',
  ];

  String get typeName {
    return 'UpdateUrlEndpointData';
  }

  List<ZorphyDescriptorField<UpdateUrlEndpointData, Object?>> get fields {
    return [
      ZorphyDescriptorField<UpdateUrlEndpointData, Object?>(
        'updateUrlEndpoint',
        (entity) => entity.updateUrlEndpoint,
        (entity, value) => entity.copyWith(
          updateUrlEndpoint: value as UpdateUrlEndpointDataUpdateUrlEndpoint,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateUrlEndpointData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateUrlEndpointData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateUrlEndpointData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateUrlEndpointData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateUrlEndpointData, Object?>?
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

/// The reflection-free value descriptor for [UpdateUrlEndpointDataUpdateUrlEndpoint] (arrrrny/zorphy#1167).
final class _UpdateUrlEndpointDataUpdateUrlEndpointDescriptor
    implements ZorphyValueDescriptor<UpdateUrlEndpointDataUpdateUrlEndpoint> {
  const _UpdateUrlEndpointDataUpdateUrlEndpointDescriptor._();

  static final List<
    ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'urlPattern',
      (entity) => entity.urlPattern,
      (entity, value) => entity.copyWith(urlPattern: value as String),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'pathPatterns',
      (entity) => entity.pathPatterns,
      (entity, value) => entity.copyWith(pathPatterns: value as List<String>?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'version',
      (entity) => entity.version,
      (entity, value) => entity.copyWith(version: value as int),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'channel',
      (entity) => entity.channel,
      (entity, value) => entity.copyWith(channel: value as UrlChannel?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'priority',
      (entity) => entity.priority,
      (entity, value) => entity.copyWith(priority: value as int),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'patternType',
      (entity) => entity.patternType,
      (entity, value) => entity.copyWith(patternType: value as UrlPatternType),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'spaceEncoding',
      (entity) => entity.spaceEncoding,
      (entity, value) => entity.copyWith(spaceEncoding: value as SpaceEncoding),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'parameterMappings',
      (entity) => entity.parameterMappings,
      (entity, value) => entity.copyWith(parameterMappings: value),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'additionalParams',
      (entity) => entity.additionalParams,
      (entity, value) => entity.copyWith(additionalParams: value),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'queryFormat',
      (entity) => entity.queryFormat,
      (entity, value) => entity.copyWith(queryFormat: value as String?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'maxQueryLength',
      (entity) => entity.maxQueryLength,
      (entity, value) => entity.copyWith(maxQueryLength: value as int?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'isParsedOnClient',
      (entity) => entity.isParsedOnClient,
      (entity, value) => entity.copyWith(isParsedOnClient: value as bool),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'requiresHtml',
      (entity) => entity.requiresHtml,
      (entity, value) => entity.copyWith(requiresHtml: value as bool),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'pageType',
      (entity) => entity.pageType,
      (entity, value) => entity.copyWith(pageType: value as String?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'useSparkUrlForParsing',
      (entity) => entity.useSparkUrlForParsing,
      (entity, value) => entity.copyWith(useSparkUrlForParsing: value as bool),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'forceRefresh',
      (entity) => entity.forceRefresh,
      (entity, value) => entity.copyWith(forceRefresh: value as bool),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'clientType',
      (entity) => entity.clientType,
      (entity, value) => entity.copyWith(clientType: value as HttpClientType?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'userAgent',
      (entity) => entity.userAgent,
      (entity, value) => entity.copyWith(userAgent: value as UserAgentType?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'globalSlots',
      (entity) => entity.globalSlots,
      (entity, value) => entity.copyWith(globalSlots: value),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'body',
      (entity) => entity.body,
      (entity, value) => entity.copyWith(body: value),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'headers',
      (entity) => entity.headers,
      (entity, value) => entity.copyWith(headers: value),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'cookies',
      (entity) => entity.cookies,
      (entity, value) => entity.copyWith(cookies: value),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'requestType',
      (entity) => entity.requestType,
      (entity, value) => entity.copyWith(requestType: value as RequestType?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'responseType',
      (entity) => entity.responseType,
      (entity, value) =>
          entity.copyWith(responseType: value as HttpResponseType?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'timeout',
      (entity) => entity.timeout,
      (entity, value) => entity.copyWith(timeout: value as int?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'payloadType',
      (entity) => entity.payloadType,
      (entity, value) => entity.copyWith(payloadType: value as HttpPayload?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'cleanerName',
      (entity) =>
          entity.urlCleaner != null ? entity.urlCleaner!.cleanerName : null,
      (entity, value) => entity.urlCleaner != null
          ? entity.copyWith(
              urlCleaner: entity.urlCleaner!.copyWith(
                cleanerName: value as String?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'whitelistParams',
      (entity) =>
          entity.urlCleaner != null ? entity.urlCleaner!.whitelistParams : null,
      (entity, value) => entity.urlCleaner != null
          ? entity.copyWith(
              urlCleaner: entity.urlCleaner!.copyWith(
                whitelistParams: value as List<String>?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'blacklistParams',
      (entity) =>
          entity.urlCleaner != null ? entity.urlCleaner!.blacklistParams : null,
      (entity, value) => entity.urlCleaner != null
          ? entity.copyWith(
              urlCleaner: entity.urlCleaner!.copyWith(
                blacklistParams: value as List<String>?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'appendParams',
      (entity) =>
          entity.urlCleaner != null ? entity.urlCleaner!.appendParams : null,
      (entity, value) => entity.urlCleaner != null
          ? entity.copyWith(
              urlCleaner: entity.urlCleaner!.copyWith(appendParams: value),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'countryCode',
      (entity) => entity.countryCode,
      (entity, value) => entity.copyWith(countryCode: value as String?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'channelSlug',
      (entity) => entity.channelSlug,
      (entity, value) => entity.copyWith(channelSlug: value as String?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'channels',
      (entity) => entity.channels,
      (entity, value) => entity.copyWith(
        channels: value as List<UpdateUrlEndpointDataUpdateUrlEndpointChannels>,
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'parsers',
      (entity) => entity.parsers,
      (entity, value) => entity.copyWith(
        parsers: value as List<UpdateUrlEndpointDataUpdateUrlEndpointParsers>?,
      ),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'id',
      (entity) => entity.template != null ? entity.template!.id : null,
      (entity, value) => entity.template != null
          ? entity.copyWith(
              template: entity.template!.copyWith(id: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'type',
      (entity) => entity.template != null ? entity.template!.type : null,
      (entity, value) => entity.template != null
          ? entity.copyWith(
              template: entity.template!.copyWith(type: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'skuRegex',
      (entity) => entity.template != null ? entity.template!.skuRegex : null,
      (entity, value) => entity.template != null
          ? entity.copyWith(
              template: entity.template!.copyWith(skuRegex: value as String?),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'slugRegex',
      (entity) => entity.template != null ? entity.template!.slugRegex : null,
      (entity, value) => entity.template != null
          ? entity.copyWith(
              template: entity.template!.copyWith(slugRegex: value as String?),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'productIdRegex',
      (entity) =>
          entity.template != null ? entity.template!.productIdRegex : null,
      (entity, value) => entity.template != null
          ? entity.copyWith(
              template: entity.template!.copyWith(
                productIdRegex: value as String?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'identifierRegex',
      (entity) =>
          entity.template != null ? entity.template!.identifierRegex : null,
      (entity, value) => entity.template != null
          ? entity.copyWith(
              template: entity.template!.copyWith(
                identifierRegex: value as String?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'categorySlugRegex',
      (entity) =>
          entity.template != null ? entity.template!.categorySlugRegex : null,
      (entity, value) => entity.template != null
          ? entity.copyWith(
              template: entity.template!.copyWith(
                categorySlugRegex: value as String?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'id',
      (entity) =>
          entity.template != null && entity.template!.channelConfig != null
          ? entity.template!.channelConfig!.id
          : null,
      (entity, value) =>
          entity.template != null && entity.template!.channelConfig != null
          ? entity.copyWith(
              template: entity.template!.copyWith(
                channelConfig: entity.template!.channelConfig!.copyWith(
                  id: value as String,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'website',
      (entity) =>
          entity.template != null && entity.template!.channelConfig != null
          ? entity.template!.channelConfig!.website
          : null,
      (entity, value) =>
          entity.template != null && entity.template!.channelConfig != null
          ? entity.copyWith(
              template: entity.template!.copyWith(
                channelConfig: entity.template!.channelConfig!.copyWith(
                  website: value as String,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'displayName',
      (entity) =>
          entity.template != null && entity.template!.channelConfig != null
          ? entity.template!.channelConfig!.displayName
          : null,
      (entity, value) =>
          entity.template != null && entity.template!.channelConfig != null
          ? entity.copyWith(
              template: entity.template!.copyWith(
                channelConfig: entity.template!.channelConfig!.copyWith(
                  displayName: value as String?,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateUrlEndpointDataUpdateUrlEndpoint.idPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.namePointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.urlPatternPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.pathPatternsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.versionPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.channelPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.priorityPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.patternTypePointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.spaceEncodingPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.parameterMappingsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.additionalParamsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.queryFormatPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.maxQueryLengthPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.isParsedOnClientPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.requiresHtmlPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.pageTypePointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.useSparkUrlForParsingPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.forceRefreshPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.clientTypePointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.userAgentPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.globalSlotsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.bodyPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.headersPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.cookiesPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.requestTypePointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.responseTypePointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.timeoutPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.payloadTypePointer,
    '/urlCleaner/cleanerName',
    '/urlCleaner/whitelistParams',
    '/urlCleaner/blacklistParams',
    '/urlCleaner/appendParams',
    UpdateUrlEndpointDataUpdateUrlEndpoint.countryCodePointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.channelSlugPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.channelsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.parsersPointer,
    '/template/id',
    '/template/type',
    '/template/skuRegex',
    '/template/slugRegex',
    '/template/productIdRegex',
    '/template/identifierRegex',
    '/template/categorySlugRegex',
    '/template/channelConfig/id',
    '/template/channelConfig/website',
    '/template/channelConfig/displayName',
    UpdateUrlEndpointDataUpdateUrlEndpoint.createdAtPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateUrlEndpointDataUpdateUrlEndpoint.idPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.namePointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.urlPatternPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.pathPatternsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.versionPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.channelPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.priorityPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.patternTypePointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.spaceEncodingPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.parameterMappingsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.additionalParamsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.queryFormatPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.maxQueryLengthPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.isParsedOnClientPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.requiresHtmlPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.pageTypePointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.useSparkUrlForParsingPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.forceRefreshPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.clientTypePointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.userAgentPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.globalSlotsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.bodyPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.headersPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.cookiesPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.requestTypePointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.responseTypePointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.timeoutPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.payloadTypePointer,
    '/urlCleaner/cleanerName',
    '/urlCleaner/whitelistParams',
    '/urlCleaner/blacklistParams',
    '/urlCleaner/appendParams',
    UpdateUrlEndpointDataUpdateUrlEndpoint.countryCodePointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.channelSlugPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.channelsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.parsersPointer,
    '/template/id',
    '/template/type',
    '/template/skuRegex',
    '/template/slugRegex',
    '/template/productIdRegex',
    '/template/identifierRegex',
    '/template/categorySlugRegex',
    '/template/channelConfig/id',
    '/template/channelConfig/website',
    '/template/channelConfig/displayName',
    UpdateUrlEndpointDataUpdateUrlEndpoint.createdAtPointer,
    UpdateUrlEndpointDataUpdateUrlEndpoint.updatedAtPointer,
  ];

  String get typeName {
    return 'UpdateUrlEndpointDataUpdateUrlEndpoint';
  }

  List<ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'urlPattern',
        (entity) => entity.urlPattern,
        (entity, value) => entity.copyWith(urlPattern: value as String),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'pathPatterns',
        (entity) => entity.pathPatterns,
        (entity, value) =>
            entity.copyWith(pathPatterns: value as List<String>?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'version',
        (entity) => entity.version,
        (entity, value) => entity.copyWith(version: value as int),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'channel',
        (entity) => entity.channel,
        (entity, value) => entity.copyWith(channel: value as UrlChannel?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'priority',
        (entity) => entity.priority,
        (entity, value) => entity.copyWith(priority: value as int),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'patternType',
        (entity) => entity.patternType,
        (entity, value) =>
            entity.copyWith(patternType: value as UrlPatternType),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'spaceEncoding',
        (entity) => entity.spaceEncoding,
        (entity, value) =>
            entity.copyWith(spaceEncoding: value as SpaceEncoding),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'parameterMappings',
        (entity) => entity.parameterMappings,
        (entity, value) => entity.copyWith(parameterMappings: value),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'additionalParams',
        (entity) => entity.additionalParams,
        (entity, value) => entity.copyWith(additionalParams: value),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'queryFormat',
        (entity) => entity.queryFormat,
        (entity, value) => entity.copyWith(queryFormat: value as String?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'maxQueryLength',
        (entity) => entity.maxQueryLength,
        (entity, value) => entity.copyWith(maxQueryLength: value as int?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'isParsedOnClient',
        (entity) => entity.isParsedOnClient,
        (entity, value) => entity.copyWith(isParsedOnClient: value as bool),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'requiresHtml',
        (entity) => entity.requiresHtml,
        (entity, value) => entity.copyWith(requiresHtml: value as bool),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'pageType',
        (entity) => entity.pageType,
        (entity, value) => entity.copyWith(pageType: value as String?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'useSparkUrlForParsing',
        (entity) => entity.useSparkUrlForParsing,
        (entity, value) =>
            entity.copyWith(useSparkUrlForParsing: value as bool),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'forceRefresh',
        (entity) => entity.forceRefresh,
        (entity, value) => entity.copyWith(forceRefresh: value as bool),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'clientType',
        (entity) => entity.clientType,
        (entity, value) =>
            entity.copyWith(clientType: value as HttpClientType?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'userAgent',
        (entity) => entity.userAgent,
        (entity, value) => entity.copyWith(userAgent: value as UserAgentType?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'globalSlots',
        (entity) => entity.globalSlots,
        (entity, value) => entity.copyWith(globalSlots: value),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'body',
        (entity) => entity.body,
        (entity, value) => entity.copyWith(body: value),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'headers',
        (entity) => entity.headers,
        (entity, value) => entity.copyWith(headers: value),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'cookies',
        (entity) => entity.cookies,
        (entity, value) => entity.copyWith(cookies: value),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'requestType',
        (entity) => entity.requestType,
        (entity, value) => entity.copyWith(requestType: value as RequestType?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'responseType',
        (entity) => entity.responseType,
        (entity, value) =>
            entity.copyWith(responseType: value as HttpResponseType?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'timeout',
        (entity) => entity.timeout,
        (entity, value) => entity.copyWith(timeout: value as int?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'payloadType',
        (entity) => entity.payloadType,
        (entity, value) => entity.copyWith(payloadType: value as HttpPayload?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'urlCleaner',
        (entity) => entity.urlCleaner,
        (entity, value) => entity.copyWith(
          urlCleaner:
              value as UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner?,
        ),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'countryCode',
        (entity) => entity.countryCode,
        (entity, value) => entity.copyWith(countryCode: value as String?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'channelSlug',
        (entity) => entity.channelSlug,
        (entity, value) => entity.copyWith(channelSlug: value as String?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'channels',
        (entity) => entity.channels,
        (entity, value) => entity.copyWith(
          channels:
              value as List<UpdateUrlEndpointDataUpdateUrlEndpointChannels>,
        ),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'parsers',
        (entity) => entity.parsers,
        (entity, value) => entity.copyWith(
          parsers:
              value as List<UpdateUrlEndpointDataUpdateUrlEndpointParsers>?,
        ),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'template',
        (entity) => entity.template,
        (entity, value) => entity.copyWith(
          template: value as UpdateUrlEndpointDataUpdateUrlEndpointTemplate?,
        ),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateUrlEndpointDataUpdateUrlEndpoint entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateUrlEndpointDataUpdateUrlEndpoint> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateUrlEndpointDataUpdateUrlEndpoint.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpoint, Object?>?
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

/// The reflection-free value descriptor for [UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner] (arrrrny/zorphy#1167).
final class _UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerDescriptor
    implements
        ZorphyValueDescriptor<
          UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner
        > {
  const _UpdateUrlEndpointDataUpdateUrlEndpointUrlCleanerDescriptor._();

  static final List<
    ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
      Object?
    >(
      'cleanerName',
      (entity) => entity.cleanerName,
      (entity, value) => entity.copyWith(cleanerName: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
      Object?
    >(
      'whitelistParams',
      (entity) => entity.whitelistParams,
      (entity, value) =>
          entity.copyWith(whitelistParams: value as List<String>?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
      Object?
    >(
      'blacklistParams',
      (entity) => entity.blacklistParams,
      (entity, value) =>
          entity.copyWith(blacklistParams: value as List<String>?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
      Object?
    >(
      'appendParams',
      (entity) => entity.appendParams,
      (entity, value) => entity.copyWith(appendParams: value),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner.cleanerNamePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner.whitelistParamsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner.blacklistParamsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner.appendParamsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner.cleanerNamePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner.whitelistParamsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner.blacklistParamsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner.appendParamsPointer,
  ];

  String get typeName {
    return 'UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner';
  }

  List<
    ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
        Object?
      >(
        'cleanerName',
        (entity) => entity.cleanerName,
        (entity, value) => entity.copyWith(cleanerName: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
        Object?
      >(
        'whitelistParams',
        (entity) => entity.whitelistParams,
        (entity, value) =>
            entity.copyWith(whitelistParams: value as List<String>?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
        Object?
      >(
        'blacklistParams',
        (entity) => entity.blacklistParams,
        (entity, value) =>
            entity.copyWith(blacklistParams: value as List<String>?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
        Object?
      >(
        'appendParams',
        (entity) => entity.appendParams,
        (entity, value) => entity.copyWith(appendParams: value),
      ),
    ];
  }

  Map<String, Object?> toWire(
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateUrlEndpointDataUpdateUrlEndpointUrlCleaner,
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

/// The reflection-free value descriptor for [UpdateUrlEndpointDataUpdateUrlEndpointChannels] (arrrrny/zorphy#1167).
final class _UpdateUrlEndpointDataUpdateUrlEndpointChannelsDescriptor
    implements
        ZorphyValueDescriptor<UpdateUrlEndpointDataUpdateUrlEndpointChannels> {
  const _UpdateUrlEndpointDataUpdateUrlEndpointChannelsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointChannels,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointChannels,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointChannels,
      Object?
    >(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateUrlEndpointDataUpdateUrlEndpointChannels.idPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointChannels.codePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateUrlEndpointDataUpdateUrlEndpointChannels.idPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointChannels.codePointer,
  ];

  String get typeName {
    return 'UpdateUrlEndpointDataUpdateUrlEndpointChannels';
  }

  List<
    ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointChannels,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointChannels,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointChannels,
        Object?
      >(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(
    UpdateUrlEndpointDataUpdateUrlEndpointChannels entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateUrlEndpointDataUpdateUrlEndpointChannels> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateUrlEndpointDataUpdateUrlEndpointChannels.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    UpdateUrlEndpointDataUpdateUrlEndpointChannels,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateUrlEndpointDataUpdateUrlEndpointChannels,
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

/// The reflection-free value descriptor for [UpdateUrlEndpointDataUpdateUrlEndpointParsers] (arrrrny/zorphy#1167).
final class _UpdateUrlEndpointDataUpdateUrlEndpointParsersDescriptor
    implements
        ZorphyValueDescriptor<UpdateUrlEndpointDataUpdateUrlEndpointParsers> {
  const _UpdateUrlEndpointDataUpdateUrlEndpointParsersDescriptor._();

  static final List<
    ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as ParserType),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'parents',
      (entity) => entity.parents,
      (entity, value) => entity.copyWith(parents: value as List<String>),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'selectors',
      (entity) => entity.selectors,
      (entity, value) => entity.copyWith(selectors: value as List<String>?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'cleanerName',
      (entity) => entity.cleanerName,
      (entity, value) => entity.copyWith(cleanerName: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'multiple',
      (entity) => entity.multiple,
      (entity, value) => entity.copyWith(multiple: value as bool?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'isPrivate',
      (entity) => entity.isPrivate,
      (entity, value) => entity.copyWith(isPrivate: value as bool?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'unwrapOutput',
      (entity) => entity.unwrapOutput,
      (entity, value) => entity.copyWith(unwrapOutput: value as bool?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'hideFields',
      (entity) => entity.hideFields,
      (entity, value) => entity.copyWith(hideFields: value as bool?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'parserOptions',
      (entity) => entity.parserOptions,
      (entity, value) => entity.copyWith(parserOptions: value),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'transformationOptions',
      (entity) => entity.transformationOptions,
      (entity, value) => entity.copyWith(transformationOptions: value),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'filteringOptions',
      (entity) => entity.filteringOptions,
      (entity, value) => entity.copyWith(filteringOptions: value),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'isRequired',
      (entity) => entity.isRequired,
      (entity, value) => entity.copyWith(isRequired: value as bool?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'start',
      (entity) => entity.range != null ? entity.range!.start : null,
      (entity, value) => entity.range != null
          ? entity.copyWith(range: entity.range!.copyWith(start: value as int))
          : entity,
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'end',
      (entity) => entity.range != null ? entity.range!.end : null,
      (entity, value) => entity.range != null
          ? entity.copyWith(range: entity.range!.copyWith(end: value as int?))
          : entity,
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'limit',
      (entity) => entity.range != null ? entity.range!.limit : null,
      (entity, value) => entity.range != null
          ? entity.copyWith(range: entity.range!.copyWith(limit: value as int?))
          : entity,
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'type',
      (entity) =>
          entity.cleaningOptions != null ? entity.cleaningOptions!.type : null,
      (entity, value) => entity.cleaningOptions != null
          ? entity.copyWith(
              cleaningOptions: entity.cleaningOptions!.copyWith(
                type: value as CleanerType?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'divideBy',
      (entity) => entity.cleaningOptions != null
          ? entity.cleaningOptions!.divideBy
          : null,
      (entity, value) => entity.cleaningOptions != null
          ? entity.copyWith(
              cleaningOptions: entity.cleaningOptions!.copyWith(
                divideBy: value as double?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'multiplyBy',
      (entity) => entity.cleaningOptions != null
          ? entity.cleaningOptions!.multiplyBy
          : null,
      (entity, value) => entity.cleaningOptions != null
          ? entity.copyWith(
              cleaningOptions: entity.cleaningOptions!.copyWith(
                multiplyBy: value as double?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'rejectZero',
      (entity) => entity.cleaningOptions != null
          ? entity.cleaningOptions!.rejectZero
          : null,
      (entity, value) => entity.cleaningOptions != null
          ? entity.copyWith(
              cleaningOptions: entity.cleaningOptions!.copyWith(
                rejectZero: value as bool?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'rejectPrefix',
      (entity) => entity.cleaningOptions != null
          ? entity.cleaningOptions!.rejectPrefix
          : null,
      (entity, value) => entity.cleaningOptions != null
          ? entity.copyWith(
              cleaningOptions: entity.cleaningOptions!.copyWith(
                rejectPrefix: value as String?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'rejectContains',
      (entity) => entity.cleaningOptions != null
          ? entity.cleaningOptions!.rejectContains
          : null,
      (entity, value) => entity.cleaningOptions != null
          ? entity.copyWith(
              cleaningOptions: entity.cleaningOptions!.copyWith(
                rejectContains: value as String?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'mapKeyValue',
      (entity) => entity.cleaningOptions != null
          ? entity.cleaningOptions!.mapKeyValue
          : null,
      (entity, value) => entity.cleaningOptions != null
          ? entity.copyWith(
              cleaningOptions: entity.cleaningOptions!.copyWith(
                mapKeyValue: value as bool?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'extractFields',
      (entity) => entity.cleaningOptions != null
          ? entity.cleaningOptions!.extractFields
          : null,
      (entity, value) => entity.cleaningOptions != null
          ? entity.copyWith(
              cleaningOptions: entity.cleaningOptions!.copyWith(
                extractFields: value as List<String>?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'mapKeyField',
      (entity) => entity.cleaningOptions != null
          ? entity.cleaningOptions!.mapKeyField
          : null,
      (entity, value) => entity.cleaningOptions != null
          ? entity.copyWith(
              cleaningOptions: entity.cleaningOptions!.copyWith(
                mapKeyField: value as String?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'mapValueField',
      (entity) => entity.cleaningOptions != null
          ? entity.cleaningOptions!.mapValueField
          : null,
      (entity, value) => entity.cleaningOptions != null
          ? entity.copyWith(
              cleaningOptions: entity.cleaningOptions!.copyWith(
                mapValueField: value as String?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'matchUrlParam',
      (entity) => entity.cleaningOptions != null
          ? entity.cleaningOptions!.matchUrlParam
          : null,
      (entity, value) => entity.cleaningOptions != null
          ? entity.copyWith(
              cleaningOptions: entity.cleaningOptions!.copyWith(
                matchUrlParam: value as String?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'multiple',
      (entity) => entity.cleaningOptions != null
          ? entity.cleaningOptions!.multiple
          : null,
      (entity, value) => entity.cleaningOptions != null
          ? entity.copyWith(
              cleaningOptions: entity.cleaningOptions!.copyWith(
                multiple: value as bool?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'nth',
      (entity) =>
          entity.cleaningOptions != null ? entity.cleaningOptions!.nth : null,
      (entity, value) => entity.cleaningOptions != null
          ? entity.copyWith(
              cleaningOptions: entity.cleaningOptions!.copyWith(
                nth: value as int?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >(
      'cleanerName',
      (entity) => entity.cleaningOptions != null
          ? entity.cleaningOptions!.cleanerName
          : null,
      (entity, value) => entity.cleaningOptions != null
          ? entity.copyWith(
              cleaningOptions: entity.cleaningOptions!.copyWith(
                cleanerName: value as String?,
              ),
            )
          : entity,
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.idPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.typePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.parentsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.selectorsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.cleanerNamePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.multiplePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.isPrivatePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.unwrapOutputPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.hideFieldsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.parserOptionsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.transformationOptionsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.filteringOptionsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.isRequiredPointer,
    '/range/start',
    '/range/end',
    '/range/limit',
    '/cleaningOptions/type',
    '/cleaningOptions/divideBy',
    '/cleaningOptions/multiplyBy',
    '/cleaningOptions/rejectZero',
    '/cleaningOptions/rejectPrefix',
    '/cleaningOptions/rejectContains',
    '/cleaningOptions/mapKeyValue',
    '/cleaningOptions/extractFields',
    '/cleaningOptions/mapKeyField',
    '/cleaningOptions/mapValueField',
    '/cleaningOptions/matchUrlParam',
    '/cleaningOptions/multiple',
    '/cleaningOptions/nth',
    '/cleaningOptions/cleanerName',
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.idPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.typePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.parentsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.selectorsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.cleanerNamePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.multiplePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.isPrivatePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.unwrapOutputPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.hideFieldsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.parserOptionsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.transformationOptionsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.filteringOptionsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsers.isRequiredPointer,
    '/range/start',
    '/range/end',
    '/range/limit',
    '/cleaningOptions/type',
    '/cleaningOptions/divideBy',
    '/cleaningOptions/multiplyBy',
    '/cleaningOptions/rejectZero',
    '/cleaningOptions/rejectPrefix',
    '/cleaningOptions/rejectContains',
    '/cleaningOptions/mapKeyValue',
    '/cleaningOptions/extractFields',
    '/cleaningOptions/mapKeyField',
    '/cleaningOptions/mapValueField',
    '/cleaningOptions/matchUrlParam',
    '/cleaningOptions/multiple',
    '/cleaningOptions/nth',
    '/cleaningOptions/cleanerName',
  ];

  String get typeName {
    return 'UpdateUrlEndpointDataUpdateUrlEndpointParsers';
  }

  List<
    ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsers,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        Object?
      >(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as ParserType),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        Object?
      >(
        'parents',
        (entity) => entity.parents,
        (entity, value) => entity.copyWith(parents: value as List<String>),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        Object?
      >(
        'selectors',
        (entity) => entity.selectors,
        (entity, value) => entity.copyWith(selectors: value as List<String>?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        Object?
      >(
        'cleanerName',
        (entity) => entity.cleanerName,
        (entity, value) => entity.copyWith(cleanerName: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        Object?
      >(
        'multiple',
        (entity) => entity.multiple,
        (entity, value) => entity.copyWith(multiple: value as bool?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        Object?
      >(
        'isPrivate',
        (entity) => entity.isPrivate,
        (entity, value) => entity.copyWith(isPrivate: value as bool?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        Object?
      >(
        'unwrapOutput',
        (entity) => entity.unwrapOutput,
        (entity, value) => entity.copyWith(unwrapOutput: value as bool?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        Object?
      >(
        'hideFields',
        (entity) => entity.hideFields,
        (entity, value) => entity.copyWith(hideFields: value as bool?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        Object?
      >(
        'parserOptions',
        (entity) => entity.parserOptions,
        (entity, value) => entity.copyWith(parserOptions: value),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        Object?
      >(
        'transformationOptions',
        (entity) => entity.transformationOptions,
        (entity, value) => entity.copyWith(transformationOptions: value),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        Object?
      >(
        'filteringOptions',
        (entity) => entity.filteringOptions,
        (entity, value) => entity.copyWith(filteringOptions: value),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        Object?
      >(
        'isRequired',
        (entity) => entity.isRequired,
        (entity, value) => entity.copyWith(isRequired: value as bool?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        Object?
      >(
        'range',
        (entity) => entity.range,
        (entity, value) => entity.copyWith(
          range: value as UpdateUrlEndpointDataUpdateUrlEndpointParsersRange?,
        ),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsers,
        Object?
      >(
        'cleaningOptions',
        (entity) => entity.cleaningOptions,
        (entity, value) => entity.copyWith(
          cleaningOptions:
              value
                  as UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions?,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    UpdateUrlEndpointDataUpdateUrlEndpointParsers entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateUrlEndpointDataUpdateUrlEndpointParsers> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateUrlEndpointDataUpdateUrlEndpointParsers.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<UpdateUrlEndpointDataUpdateUrlEndpointParsers, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsers,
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

/// The reflection-free value descriptor for [UpdateUrlEndpointDataUpdateUrlEndpointParsersRange] (arrrrny/zorphy#1167).
final class _UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeDescriptor
    implements
        ZorphyValueDescriptor<
          UpdateUrlEndpointDataUpdateUrlEndpointParsersRange
        > {
  const _UpdateUrlEndpointDataUpdateUrlEndpointParsersRangeDescriptor._();

  static final List<
    ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersRange,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersRange,
      Object?
    >(
      'start',
      (entity) => entity.start,
      (entity, value) => entity.copyWith(start: value as int),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersRange,
      Object?
    >(
      'end',
      (entity) => entity.end,
      (entity, value) => entity.copyWith(end: value as int?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersRange,
      Object?
    >(
      'limit',
      (entity) => entity.limit,
      (entity, value) => entity.copyWith(limit: value as int?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.startPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.endPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.limitPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.startPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.endPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.limitPointer,
  ];

  String get typeName {
    return 'UpdateUrlEndpointDataUpdateUrlEndpointParsersRange';
  }

  List<
    ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersRange,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersRange,
        Object?
      >(
        'start',
        (entity) => entity.start,
        (entity, value) => entity.copyWith(start: value as int),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersRange,
        Object?
      >(
        'end',
        (entity) => entity.end,
        (entity, value) => entity.copyWith(end: value as int?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersRange,
        Object?
      >(
        'limit',
        (entity) => entity.limit,
        (entity, value) => entity.copyWith(limit: value as int?),
      ),
    ];
  }

  Map<String, Object?> toWire(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateUrlEndpointDataUpdateUrlEndpointParsersRange>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateUrlEndpointDataUpdateUrlEndpointParsersRange.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersRange,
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

/// The reflection-free value descriptor for [UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions] (arrrrny/zorphy#1167).
final class _UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsDescriptor
    implements
        ZorphyValueDescriptor<
          UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        > {
  const _UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptionsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as CleanerType?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'divideBy',
      (entity) => entity.divideBy,
      (entity, value) => entity.copyWith(divideBy: value as double?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'multiplyBy',
      (entity) => entity.multiplyBy,
      (entity, value) => entity.copyWith(multiplyBy: value as double?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'rejectZero',
      (entity) => entity.rejectZero,
      (entity, value) => entity.copyWith(rejectZero: value as bool?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'rejectPrefix',
      (entity) => entity.rejectPrefix,
      (entity, value) => entity.copyWith(rejectPrefix: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'rejectContains',
      (entity) => entity.rejectContains,
      (entity, value) => entity.copyWith(rejectContains: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'mapKeyValue',
      (entity) => entity.mapKeyValue,
      (entity, value) => entity.copyWith(mapKeyValue: value as bool?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'extractFields',
      (entity) => entity.extractFields,
      (entity, value) => entity.copyWith(extractFields: value as List<String>?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'mapKeyField',
      (entity) => entity.mapKeyField,
      (entity, value) => entity.copyWith(mapKeyField: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'mapValueField',
      (entity) => entity.mapValueField,
      (entity, value) => entity.copyWith(mapValueField: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'matchUrlParam',
      (entity) => entity.matchUrlParam,
      (entity, value) => entity.copyWith(matchUrlParam: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'multiple',
      (entity) => entity.multiple,
      (entity, value) => entity.copyWith(multiple: value as bool?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'nth',
      (entity) => entity.nth,
      (entity, value) => entity.copyWith(nth: value as int?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'cleanerName',
      (entity) => entity.cleanerName,
      (entity, value) => entity.copyWith(cleanerName: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions.typePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .divideByPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .multiplyByPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .rejectZeroPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .rejectPrefixPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .rejectContainsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .mapKeyValuePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .extractFieldsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .mapKeyFieldPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .mapValueFieldPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .matchUrlParamPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .multiplePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions.nthPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .cleanerNamePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions.typePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .divideByPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .multiplyByPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .rejectZeroPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .rejectPrefixPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .rejectContainsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .mapKeyValuePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .extractFieldsPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .mapKeyFieldPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .mapValueFieldPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .matchUrlParamPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .multiplePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions.nthPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
        .cleanerNamePointer,
  ];

  String get typeName {
    return 'UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions';
  }

  List<
    ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as CleanerType?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'divideBy',
        (entity) => entity.divideBy,
        (entity, value) => entity.copyWith(divideBy: value as double?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'multiplyBy',
        (entity) => entity.multiplyBy,
        (entity, value) => entity.copyWith(multiplyBy: value as double?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'rejectZero',
        (entity) => entity.rejectZero,
        (entity, value) => entity.copyWith(rejectZero: value as bool?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'rejectPrefix',
        (entity) => entity.rejectPrefix,
        (entity, value) => entity.copyWith(rejectPrefix: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'rejectContains',
        (entity) => entity.rejectContains,
        (entity, value) => entity.copyWith(rejectContains: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'mapKeyValue',
        (entity) => entity.mapKeyValue,
        (entity, value) => entity.copyWith(mapKeyValue: value as bool?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'extractFields',
        (entity) => entity.extractFields,
        (entity, value) =>
            entity.copyWith(extractFields: value as List<String>?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'mapKeyField',
        (entity) => entity.mapKeyField,
        (entity, value) => entity.copyWith(mapKeyField: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'mapValueField',
        (entity) => entity.mapValueField,
        (entity, value) => entity.copyWith(mapValueField: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'matchUrlParam',
        (entity) => entity.matchUrlParam,
        (entity, value) => entity.copyWith(matchUrlParam: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'multiple',
        (entity) => entity.multiple,
        (entity, value) => entity.copyWith(multiple: value as bool?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'nth',
        (entity) => entity.nth,
        (entity, value) => entity.copyWith(nth: value as int?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'cleanerName',
        (entity) => entity.cleanerName,
        (entity, value) => entity.copyWith(cleanerName: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateUrlEndpointDataUpdateUrlEndpointParsersCleaningOptions,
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

/// The reflection-free value descriptor for [UpdateUrlEndpointDataUpdateUrlEndpointTemplate] (arrrrny/zorphy#1167).
final class _UpdateUrlEndpointDataUpdateUrlEndpointTemplateDescriptor
    implements
        ZorphyValueDescriptor<UpdateUrlEndpointDataUpdateUrlEndpointTemplate> {
  const _UpdateUrlEndpointDataUpdateUrlEndpointTemplateDescriptor._();

  static final List<
    ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
      Object?
    >(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as String),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
      Object?
    >(
      'skuRegex',
      (entity) => entity.skuRegex,
      (entity, value) => entity.copyWith(skuRegex: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
      Object?
    >(
      'slugRegex',
      (entity) => entity.slugRegex,
      (entity, value) => entity.copyWith(slugRegex: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
      Object?
    >(
      'productIdRegex',
      (entity) => entity.productIdRegex,
      (entity, value) => entity.copyWith(productIdRegex: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
      Object?
    >(
      'identifierRegex',
      (entity) => entity.identifierRegex,
      (entity, value) => entity.copyWith(identifierRegex: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
      Object?
    >(
      'categorySlugRegex',
      (entity) => entity.categorySlugRegex,
      (entity, value) => entity.copyWith(categorySlugRegex: value as String?),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
      Object?
    >(
      'id',
      (entity) =>
          entity.channelConfig != null ? entity.channelConfig!.id : null,
      (entity, value) => entity.channelConfig != null
          ? entity.copyWith(
              channelConfig: entity.channelConfig!.copyWith(
                id: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
      Object?
    >(
      'website',
      (entity) =>
          entity.channelConfig != null ? entity.channelConfig!.website : null,
      (entity, value) => entity.channelConfig != null
          ? entity.copyWith(
              channelConfig: entity.channelConfig!.copyWith(
                website: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
      Object?
    >(
      'displayName',
      (entity) => entity.channelConfig != null
          ? entity.channelConfig!.displayName
          : null,
      (entity, value) => entity.channelConfig != null
          ? entity.copyWith(
              channelConfig: entity.channelConfig!.copyWith(
                displayName: value as String?,
              ),
            )
          : entity,
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate.idPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate.typePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate.skuRegexPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate.slugRegexPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate.productIdRegexPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate.identifierRegexPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate.categorySlugRegexPointer,
    '/channelConfig/id',
    '/channelConfig/website',
    '/channelConfig/displayName',
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate.idPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate.typePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate.skuRegexPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate.slugRegexPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate.productIdRegexPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate.identifierRegexPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate.categorySlugRegexPointer,
    '/channelConfig/id',
    '/channelConfig/website',
    '/channelConfig/displayName',
  ];

  String get typeName {
    return 'UpdateUrlEndpointDataUpdateUrlEndpointTemplate';
  }

  List<
    ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
        Object?
      >(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
        Object?
      >(
        'skuRegex',
        (entity) => entity.skuRegex,
        (entity, value) => entity.copyWith(skuRegex: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
        Object?
      >(
        'slugRegex',
        (entity) => entity.slugRegex,
        (entity, value) => entity.copyWith(slugRegex: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
        Object?
      >(
        'productIdRegex',
        (entity) => entity.productIdRegex,
        (entity, value) => entity.copyWith(productIdRegex: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
        Object?
      >(
        'identifierRegex',
        (entity) => entity.identifierRegex,
        (entity, value) => entity.copyWith(identifierRegex: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
        Object?
      >(
        'categorySlugRegex',
        (entity) => entity.categorySlugRegex,
        (entity, value) => entity.copyWith(categorySlugRegex: value as String?),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
        Object?
      >(
        'channelConfig',
        (entity) => entity.channelConfig,
        (entity, value) => entity.copyWith(
          channelConfig:
              value
                  as UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig?,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateUrlEndpointDataUpdateUrlEndpointTemplate> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateUrlEndpointDataUpdateUrlEndpointTemplate.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplate,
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

/// The reflection-free value descriptor for [UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig] (arrrrny/zorphy#1167).
final class _UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigDescriptor
    implements
        ZorphyValueDescriptor<
          UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
        > {
  const _UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfigDescriptor._();

  static final List<
    ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
      Object?
    >(
      'website',
      (entity) => entity.website,
      (entity, value) => entity.copyWith(website: value as String),
    )),
    (ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
      Object?
    >(
      'displayName',
      (entity) => entity.displayName,
      (entity, value) => entity.copyWith(displayName: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig.idPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig.websitePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
        .displayNamePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig.idPointer,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig.websitePointer,
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
        .displayNamePointer,
  ];

  String get typeName {
    return 'UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig';
  }

  List<
    ZorphyDescriptorField<
      UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
        Object?
      >(
        'website',
        (entity) => entity.website,
        (entity, value) => entity.copyWith(website: value as String),
      ),
      ZorphyDescriptorField<
        UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
        Object?
      >(
        'displayName',
        (entity) => entity.displayName,
        (entity, value) => entity.copyWith(displayName: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    UpdateUrlEndpointDataUpdateUrlEndpointTemplateChannelConfig,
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
