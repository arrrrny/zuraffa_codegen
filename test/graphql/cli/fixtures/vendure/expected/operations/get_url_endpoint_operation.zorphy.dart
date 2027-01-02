// dart format width=80
part of 'get_url_endpoint_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class GetUrlEndpointVariables
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetUrlEndpointVariables.fromTrusted({required this.id});

  final String id;

  static const GetUrlEndpointVariablesLenses lenses =
      GetUrlEndpointVariablesLenses();

  static const ZorphyValueDescriptor<GetUrlEndpointVariables> descriptor =
      _GetUrlEndpointVariablesDescriptor._();

  static const String idPointer = '/id';

  GetUrlEndpointVariablesCopyWith get copyWith =>
      _GetUrlEndpointVariablesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetUrlEndpointVariables && this.id == other.id;
  }

  @override
  int get hashCode => Object.hashAll([id]);

  @override
  String toString() => 'GetUrlEndpointVariables(id: ${id})';

  static ZorphyBoundaryResult<GetUrlEndpointVariables> fromWire(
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
      return BoundaryErr<GetUrlEndpointVariables>(
        targetType: 'GetUrlEndpointVariables',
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
        if (!<String>{'id'}.contains(key)) {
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
    if (violations.isNotEmpty) {
      return BoundaryErr<GetUrlEndpointVariables>(
        targetType: 'GetUrlEndpointVariables',
        violations: violations,
      );
    }
    return BoundaryOk<GetUrlEndpointVariables>(
      GetUrlEndpointVariables.fromTrusted(id: _id!),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetUrlEndpointVariables',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    return map;
  }

  static ZorphyBoundaryResult<GetUrlEndpointVariables> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetUrlEndpointVariables.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetUrlEndpointVariables].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetUrlEndpointVariables, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      idPointer => ZorphyLens<GetUrlEndpointVariables, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class GetUrlEndpointVariablesCopyWith {
  GetUrlEndpointVariables call({String? id});
}

final class _GetUrlEndpointVariablesCopyWith
    implements GetUrlEndpointVariablesCopyWith {
  const _GetUrlEndpointVariablesCopyWith(this._value);

  final GetUrlEndpointVariables _value;

  @override
  GetUrlEndpointVariables call({Object? id}) {
    _value;
    return GetUrlEndpointVariables.fromTrusted(
      id: id == null ? _value.id : id as String,
    );
  }
}

class GetUrlEndpointVariablesMockData {
  GetUrlEndpointVariablesMockData._();

  static GetUrlEndpointVariables single({int seed = 0, int depth = 0}) {
    return GetUrlEndpointVariables.fromTrusted(id: 'id-${seed}');
  }

  static GetUrlEndpointVariables? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetUrlEndpointVariables> list({int count = 10}) {
    return List<GetUrlEndpointVariables>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetUrlEndpointVariablesWireFixtures {
  GetUrlEndpointVariablesWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetUrlEndpointVariablesMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    return maps;
  }
}

final class GetUrlEndpointData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetUrlEndpointData.fromTrusted({this.getUrlEndpoint});

  final GetUrlEndpointDataGetUrlEndpoint? getUrlEndpoint;

  static const GetUrlEndpointDataLenses lenses = GetUrlEndpointDataLenses();

  static const ZorphyValueDescriptor<GetUrlEndpointData> descriptor =
      _GetUrlEndpointDataDescriptor._();

  static const String getUrlEndpointPointer = '/getUrlEndpoint';

  GetUrlEndpointDataCopyWith get copyWith => _GetUrlEndpointDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetUrlEndpointData &&
        this.getUrlEndpoint == other.getUrlEndpoint;
  }

  @override
  int get hashCode => Object.hashAll([getUrlEndpoint]);

  @override
  String toString() => 'GetUrlEndpointData(getUrlEndpoint: ${getUrlEndpoint})';

  static ZorphyBoundaryResult<GetUrlEndpointData> fromWire(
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
      return BoundaryErr<GetUrlEndpointData>(
        targetType: 'GetUrlEndpointData',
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
        if (!<String>{'getUrlEndpoint'}.contains(key)) {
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
    final Object? raw_getUrlEndpoint = rawMap['getUrlEndpoint'];
    GetUrlEndpointDataGetUrlEndpoint? _getUrlEndpoint;
    if (raw_getUrlEndpoint != null) {
      final map_getUrlEndpoint = _boundaryObject(
        raw_getUrlEndpoint,
        getUrlEndpointPointer,
        violations,
      );
      if (map_getUrlEndpoint != null) {
        GetUrlEndpointDataGetUrlEndpoint.fromWire(
          map_getUrlEndpoint,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _getUrlEndpoint = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, getUrlEndpointPointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetUrlEndpointData>(
        targetType: 'GetUrlEndpointData',
        violations: violations,
      );
    }
    return BoundaryOk<GetUrlEndpointData>(
      GetUrlEndpointData.fromTrusted(getUrlEndpoint: _getUrlEndpoint),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetUrlEndpointData',
      );
    }
    final map = <String, Object?>{};
    final _getUrlEndpoint = this.getUrlEndpoint;
    if (_getUrlEndpoint != null) {
      map['getUrlEndpoint'] = _getUrlEndpoint.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    return map;
  }

  static ZorphyBoundaryResult<GetUrlEndpointData> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetUrlEndpointData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetUrlEndpointData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetUrlEndpointData, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/getUrlEndpoint/')) {
        final nested = GetUrlEndpointDataGetUrlEndpoint.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<GetUrlEndpointData, Object?>(
          path: getUrlEndpointPointer + nested.path,
          get: (root) {
            final getUrlEndpoint = root.getUrlEndpoint;
            return getUrlEndpoint == null ? null : nested.get(getUrlEndpoint);
          },
          set: (root, value) {
            final getUrlEndpoint = root.getUrlEndpoint;
            if (getUrlEndpoint == null) return root;
            if (value == null) return root;
            return root.copyWith(
              getUrlEndpoint: nested.set(getUrlEndpoint, value),
            );
          },
        );
      }
    }
    return switch (pointer) {
      getUrlEndpointPointer => ZorphyLens<GetUrlEndpointData, Object?>(
        path: getUrlEndpointPointer,
        get: (root) => root.getUrlEndpoint,
        set: (root, value) => root.copyWith(
          getUrlEndpoint: value as GetUrlEndpointDataGetUrlEndpoint?,
        ),
      ),
      _ => null,
    };
  }
}

abstract interface class GetUrlEndpointDataCopyWith {
  GetUrlEndpointData call({Object? getUrlEndpoint = _sentinel});
}

final class _GetUrlEndpointDataCopyWith implements GetUrlEndpointDataCopyWith {
  const _GetUrlEndpointDataCopyWith(this._value);

  final GetUrlEndpointData _value;

  @override
  GetUrlEndpointData call({Object? getUrlEndpoint = _sentinel}) {
    _value;
    return GetUrlEndpointData.fromTrusted(
      getUrlEndpoint: _zorphyCopyWithIdentical(getUrlEndpoint, _sentinel)
          ? _value.getUrlEndpoint
          : getUrlEndpoint as GetUrlEndpointDataGetUrlEndpoint?,
    );
  }
}

class GetUrlEndpointDataMockData {
  GetUrlEndpointDataMockData._();

  static GetUrlEndpointData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetUrlEndpointDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetUrlEndpointData.fromTrusted(
      getUrlEndpoint: GetUrlEndpointDataGetUrlEndpointMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static GetUrlEndpointData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetUrlEndpointData> list({int count = 10}) {
    return List<GetUrlEndpointData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetUrlEndpointDataWireFixtures {
  GetUrlEndpointDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetUrlEndpointDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final maps = <Map<String, Object?>>[];
    return maps;
  }
}

final class GetUrlEndpointDataGetUrlEndpoint
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetUrlEndpointDataGetUrlEndpoint.fromTrusted({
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
    required List<GetUrlEndpointDataGetUrlEndpointChannels> channels,
    List<GetUrlEndpointDataGetUrlEndpointParsers>? parsers,
    this.template,
    required this.createdAt,
    required this.updatedAt,
  }) : pathPatterns = pathPatterns == null
           ? null
           : List<String>.unmodifiable(pathPatterns),
       channels = List<GetUrlEndpointDataGetUrlEndpointChannels>.unmodifiable(
         channels,
       ),
       parsers = parsers == null
           ? null
           : List<GetUrlEndpointDataGetUrlEndpointParsers>.unmodifiable(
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

  final GetUrlEndpointDataGetUrlEndpointUrlCleaner? urlCleaner;

  final String? countryCode;

  final String? channelSlug;

  final List<GetUrlEndpointDataGetUrlEndpointChannels> channels;

  final List<GetUrlEndpointDataGetUrlEndpointParsers>? parsers;

  final GetUrlEndpointDataGetUrlEndpointTemplate? template;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const GetUrlEndpointDataGetUrlEndpointLenses lenses =
      GetUrlEndpointDataGetUrlEndpointLenses();

  static const ZorphyValueDescriptor<GetUrlEndpointDataGetUrlEndpoint>
  descriptor = _GetUrlEndpointDataGetUrlEndpointDescriptor._();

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

  GetUrlEndpointDataGetUrlEndpointCopyWith get copyWith =>
      _GetUrlEndpointDataGetUrlEndpointCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetUrlEndpointDataGetUrlEndpoint &&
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
      'GetUrlEndpointDataGetUrlEndpoint(id: ${id}, name: ${name}, urlPattern: ${urlPattern}, pathPatterns: ${pathPatterns}, version: ${version}, channel: ${channel}, priority: ${priority}, patternType: ${patternType}, spaceEncoding: ${spaceEncoding}, parameterMappings: ${parameterMappings}, additionalParams: ${additionalParams}, queryFormat: ${queryFormat}, maxQueryLength: ${maxQueryLength}, isParsedOnClient: ${isParsedOnClient}, requiresHtml: ${requiresHtml}, pageType: ${pageType}, useSparkUrlForParsing: ${useSparkUrlForParsing}, forceRefresh: ${forceRefresh}, clientType: ${clientType}, userAgent: ${userAgent}, globalSlots: ${globalSlots}, body: ${body}, headers: ${headers}, cookies: ${cookies}, requestType: ${requestType}, responseType: ${responseType}, timeout: ${timeout}, payloadType: ${payloadType}, urlCleaner: ${urlCleaner}, countryCode: ${countryCode}, channelSlug: ${channelSlug}, channels: ${channels}, parsers: ${parsers}, template: ${template}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpoint> fromWire(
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
      return BoundaryErr<GetUrlEndpointDataGetUrlEndpoint>(
        targetType: 'GetUrlEndpointDataGetUrlEndpoint',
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
    GetUrlEndpointDataGetUrlEndpointUrlCleaner? _urlCleaner;
    if (raw_urlCleaner != null) {
      final map_urlCleaner = _boundaryObject(
        raw_urlCleaner,
        urlCleanerPointer,
        violations,
      );
      if (map_urlCleaner != null) {
        GetUrlEndpointDataGetUrlEndpointUrlCleaner.fromWire(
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
    List<GetUrlEndpointDataGetUrlEndpointChannels>? _channels;
    final list_channels = _boundaryList(
      raw_channels,
      channelsPointer,
      violations,
    );
    if (list_channels != null) {
      final decoded_channels = <GetUrlEndpointDataGetUrlEndpointChannels>[];
      for (var i = 0; i < list_channels.length; i++) {
        final path_channels = channelsPointer + '[$i]';
        final element_channels = _boundaryObject(
          list_channels[i],
          path_channels,
          violations,
        );
        if (element_channels != null) {
          GetUrlEndpointDataGetUrlEndpointChannels.fromWire(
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
    List<GetUrlEndpointDataGetUrlEndpointParsers>? _parsers;
    if (raw_parsers != null) {
      final list_parsers = _boundaryList(
        raw_parsers,
        parsersPointer,
        violations,
      );
      if (list_parsers != null) {
        final decoded_parsers = <GetUrlEndpointDataGetUrlEndpointParsers>[];
        for (var i = 0; i < list_parsers.length; i++) {
          final path_parsers = parsersPointer + '[$i]';
          final element_parsers = _boundaryObject(
            list_parsers[i],
            path_parsers,
            violations,
          );
          if (element_parsers != null) {
            GetUrlEndpointDataGetUrlEndpointParsers.fromWire(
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
    GetUrlEndpointDataGetUrlEndpointTemplate? _template;
    if (raw_template != null) {
      final map_template = _boundaryObject(
        raw_template,
        templatePointer,
        violations,
      );
      if (map_template != null) {
        GetUrlEndpointDataGetUrlEndpointTemplate.fromWire(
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
      return BoundaryErr<GetUrlEndpointDataGetUrlEndpoint>(
        targetType: 'GetUrlEndpointDataGetUrlEndpoint',
        violations: violations,
      );
    }
    return BoundaryOk<GetUrlEndpointDataGetUrlEndpoint>(
      GetUrlEndpointDataGetUrlEndpoint.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetUrlEndpointDataGetUrlEndpoint',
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

  static ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpoint> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetUrlEndpointDataGetUrlEndpoint.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetUrlEndpointDataGetUrlEndpoint].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>? resolvePath(
    String pointer,
  ) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/urlCleaner/')) {
        final nested = GetUrlEndpointDataGetUrlEndpointUrlCleaner.resolvePath(
          remainder,
        );
        if (nested == null) return null;
        return ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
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
        final nested = GetUrlEndpointDataGetUrlEndpointTemplate.resolvePath(
          remainder,
        );
        if (nested == null) return null;
        return ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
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
      idPointer => ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      namePointer => ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      urlPatternPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: urlPatternPointer,
          get: (root) => root.urlPattern,
          set: (root, value) => root.copyWith(urlPattern: value as String),
        ),
      pathPatternsPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: pathPatternsPointer,
          get: (root) => root.pathPatterns,
          set: (root, value) =>
              root.copyWith(pathPatterns: value as List<String>?),
        ),
      versionPointer => ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: versionPointer,
        get: (root) => root.version,
        set: (root, value) => root.copyWith(version: value as int),
      ),
      channelPointer => ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: channelPointer,
        get: (root) => root.channel,
        set: (root, value) => root.copyWith(channel: value as UrlChannel?),
      ),
      priorityPointer => ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: priorityPointer,
        get: (root) => root.priority,
        set: (root, value) => root.copyWith(priority: value as int),
      ),
      patternTypePointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: patternTypePointer,
          get: (root) => root.patternType,
          set: (root, value) =>
              root.copyWith(patternType: value as UrlPatternType),
        ),
      spaceEncodingPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: spaceEncodingPointer,
          get: (root) => root.spaceEncoding,
          set: (root, value) =>
              root.copyWith(spaceEncoding: value as SpaceEncoding),
        ),
      parameterMappingsPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: parameterMappingsPointer,
          get: (root) => root.parameterMappings,
          set: (root, value) => root.copyWith(parameterMappings: value),
        ),
      additionalParamsPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: additionalParamsPointer,
          get: (root) => root.additionalParams,
          set: (root, value) => root.copyWith(additionalParams: value),
        ),
      queryFormatPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: queryFormatPointer,
          get: (root) => root.queryFormat,
          set: (root, value) => root.copyWith(queryFormat: value as String?),
        ),
      maxQueryLengthPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: maxQueryLengthPointer,
          get: (root) => root.maxQueryLength,
          set: (root, value) => root.copyWith(maxQueryLength: value as int?),
        ),
      isParsedOnClientPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: isParsedOnClientPointer,
          get: (root) => root.isParsedOnClient,
          set: (root, value) => root.copyWith(isParsedOnClient: value as bool),
        ),
      requiresHtmlPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: requiresHtmlPointer,
          get: (root) => root.requiresHtml,
          set: (root, value) => root.copyWith(requiresHtml: value as bool),
        ),
      pageTypePointer => ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: pageTypePointer,
        get: (root) => root.pageType,
        set: (root, value) => root.copyWith(pageType: value as String?),
      ),
      useSparkUrlForParsingPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: useSparkUrlForParsingPointer,
          get: (root) => root.useSparkUrlForParsing,
          set: (root, value) =>
              root.copyWith(useSparkUrlForParsing: value as bool),
        ),
      forceRefreshPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: forceRefreshPointer,
          get: (root) => root.forceRefresh,
          set: (root, value) => root.copyWith(forceRefresh: value as bool),
        ),
      clientTypePointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: clientTypePointer,
          get: (root) => root.clientType,
          set: (root, value) =>
              root.copyWith(clientType: value as HttpClientType?),
        ),
      userAgentPointer => ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: userAgentPointer,
        get: (root) => root.userAgent,
        set: (root, value) => root.copyWith(userAgent: value as UserAgentType?),
      ),
      globalSlotsPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: globalSlotsPointer,
          get: (root) => root.globalSlots,
          set: (root, value) => root.copyWith(globalSlots: value),
        ),
      bodyPointer => ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: bodyPointer,
        get: (root) => root.body,
        set: (root, value) => root.copyWith(body: value),
      ),
      headersPointer => ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: headersPointer,
        get: (root) => root.headers,
        set: (root, value) => root.copyWith(headers: value),
      ),
      cookiesPointer => ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: cookiesPointer,
        get: (root) => root.cookies,
        set: (root, value) => root.copyWith(cookies: value),
      ),
      requestTypePointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: requestTypePointer,
          get: (root) => root.requestType,
          set: (root, value) =>
              root.copyWith(requestType: value as RequestType?),
        ),
      responseTypePointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: responseTypePointer,
          get: (root) => root.responseType,
          set: (root, value) =>
              root.copyWith(responseType: value as HttpResponseType?),
        ),
      timeoutPointer => ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: timeoutPointer,
        get: (root) => root.timeout,
        set: (root, value) => root.copyWith(timeout: value as int?),
      ),
      payloadTypePointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: payloadTypePointer,
          get: (root) => root.payloadType,
          set: (root, value) =>
              root.copyWith(payloadType: value as HttpPayload?),
        ),
      urlCleanerPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: urlCleanerPointer,
          get: (root) => root.urlCleaner,
          set: (root, value) => root.copyWith(
            urlCleaner: value as GetUrlEndpointDataGetUrlEndpointUrlCleaner?,
          ),
        ),
      countryCodePointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: countryCodePointer,
          get: (root) => root.countryCode,
          set: (root, value) => root.copyWith(countryCode: value as String?),
        ),
      channelSlugPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
          path: channelSlugPointer,
          get: (root) => root.channelSlug,
          set: (root, value) => root.copyWith(channelSlug: value as String?),
        ),
      channelsPointer => ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: channelsPointer,
        get: (root) => root.channels,
        set: (root, value) => root.copyWith(
          channels: value as List<GetUrlEndpointDataGetUrlEndpointChannels>,
        ),
      ),
      parsersPointer => ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: parsersPointer,
        get: (root) => root.parsers,
        set: (root, value) => root.copyWith(
          parsers: value as List<GetUrlEndpointDataGetUrlEndpointParsers>?,
        ),
      ),
      templatePointer => ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: templatePointer,
        get: (root) => root.template,
        set: (root, value) => root.copyWith(
          template: value as GetUrlEndpointDataGetUrlEndpointTemplate?,
        ),
      ),
      createdAtPointer => ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      updatedAtPointer => ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      _ => null,
    };
  }
}

abstract interface class GetUrlEndpointDataGetUrlEndpointCopyWith {
  GetUrlEndpointDataGetUrlEndpoint call({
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
    List<GetUrlEndpointDataGetUrlEndpointChannels>? channels,
    Object? parsers = _sentinel,
    Object? template = _sentinel,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _GetUrlEndpointDataGetUrlEndpointCopyWith
    implements GetUrlEndpointDataGetUrlEndpointCopyWith {
  const _GetUrlEndpointDataGetUrlEndpointCopyWith(this._value);

  final GetUrlEndpointDataGetUrlEndpoint _value;

  @override
  GetUrlEndpointDataGetUrlEndpoint call({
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
    return GetUrlEndpointDataGetUrlEndpoint.fromTrusted(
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
          : urlCleaner as GetUrlEndpointDataGetUrlEndpointUrlCleaner?,
      countryCode: _zorphyCopyWithIdentical(countryCode, _sentinel)
          ? _value.countryCode
          : countryCode as String?,
      channelSlug: _zorphyCopyWithIdentical(channelSlug, _sentinel)
          ? _value.channelSlug
          : channelSlug as String?,
      channels: channels == null
          ? _value.channels
          : channels as List<GetUrlEndpointDataGetUrlEndpointChannels>,
      parsers: _zorphyCopyWithIdentical(parsers, _sentinel)
          ? _value.parsers
          : parsers as List<GetUrlEndpointDataGetUrlEndpointParsers>?,
      template: _zorphyCopyWithIdentical(template, _sentinel)
          ? _value.template
          : template as GetUrlEndpointDataGetUrlEndpointTemplate?,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

class GetUrlEndpointDataGetUrlEndpointMockData {
  GetUrlEndpointDataGetUrlEndpointMockData._();

  static GetUrlEndpointDataGetUrlEndpoint single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetUrlEndpointDataGetUrlEndpointMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetUrlEndpointDataGetUrlEndpoint.fromTrusted(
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
          GetUrlEndpointDataGetUrlEndpointUrlCleanerMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      countryCode: 'countrycode-${seed}',
      channelSlug: 'channelslug-${seed}',
      channels: [
        ?GetUrlEndpointDataGetUrlEndpointChannelsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      parsers: [
        ?GetUrlEndpointDataGetUrlEndpointParsersMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      template: GetUrlEndpointDataGetUrlEndpointTemplateMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static GetUrlEndpointDataGetUrlEndpoint? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetUrlEndpointDataGetUrlEndpoint> list({int count = 10}) {
    return List<GetUrlEndpointDataGetUrlEndpoint>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetUrlEndpointDataGetUrlEndpointWireFixtures {
  GetUrlEndpointDataGetUrlEndpointWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetUrlEndpointDataGetUrlEndpointMockData.single(seed: seed).toWire();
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

final class GetUrlEndpointDataGetUrlEndpointUrlCleaner
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetUrlEndpointDataGetUrlEndpointUrlCleaner.fromTrusted({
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

  static const GetUrlEndpointDataGetUrlEndpointUrlCleanerLenses lenses =
      GetUrlEndpointDataGetUrlEndpointUrlCleanerLenses();

  static const ZorphyValueDescriptor<GetUrlEndpointDataGetUrlEndpointUrlCleaner>
  descriptor = _GetUrlEndpointDataGetUrlEndpointUrlCleanerDescriptor._();

  static const String cleanerNamePointer = '/cleanerName';

  static const String whitelistParamsPointer = '/whitelistParams';

  static const String blacklistParamsPointer = '/blacklistParams';

  static const String appendParamsPointer = '/appendParams';

  GetUrlEndpointDataGetUrlEndpointUrlCleanerCopyWith get copyWith =>
      _GetUrlEndpointDataGetUrlEndpointUrlCleanerCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetUrlEndpointDataGetUrlEndpointUrlCleaner &&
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
      'GetUrlEndpointDataGetUrlEndpointUrlCleaner(cleanerName: ${cleanerName}, whitelistParams: ${whitelistParams}, blacklistParams: ${blacklistParams}, appendParams: ${appendParams})';

  static ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpointUrlCleaner>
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
      return BoundaryErr<GetUrlEndpointDataGetUrlEndpointUrlCleaner>(
        targetType: 'GetUrlEndpointDataGetUrlEndpointUrlCleaner',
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
      return BoundaryErr<GetUrlEndpointDataGetUrlEndpointUrlCleaner>(
        targetType: 'GetUrlEndpointDataGetUrlEndpointUrlCleaner',
        violations: violations,
      );
    }
    return BoundaryOk<GetUrlEndpointDataGetUrlEndpointUrlCleaner>(
      GetUrlEndpointDataGetUrlEndpointUrlCleaner.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetUrlEndpointDataGetUrlEndpointUrlCleaner',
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

  static ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpointUrlCleaner>
  fromJson(Map<String, dynamic> json) {
    return GetUrlEndpointDataGetUrlEndpointUrlCleaner.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetUrlEndpointDataGetUrlEndpointUrlCleaner].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetUrlEndpointDataGetUrlEndpointUrlCleaner, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      cleanerNamePointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointUrlCleaner, Object?>(
          path: cleanerNamePointer,
          get: (root) => root.cleanerName,
          set: (root, value) => root.copyWith(cleanerName: value as String?),
        ),
      whitelistParamsPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointUrlCleaner, Object?>(
          path: whitelistParamsPointer,
          get: (root) => root.whitelistParams,
          set: (root, value) =>
              root.copyWith(whitelistParams: value as List<String>?),
        ),
      blacklistParamsPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointUrlCleaner, Object?>(
          path: blacklistParamsPointer,
          get: (root) => root.blacklistParams,
          set: (root, value) =>
              root.copyWith(blacklistParams: value as List<String>?),
        ),
      appendParamsPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointUrlCleaner, Object?>(
          path: appendParamsPointer,
          get: (root) => root.appendParams,
          set: (root, value) => root.copyWith(appendParams: value),
        ),
      _ => null,
    };
  }
}

abstract interface class GetUrlEndpointDataGetUrlEndpointUrlCleanerCopyWith {
  GetUrlEndpointDataGetUrlEndpointUrlCleaner call({
    Object? cleanerName = _sentinel,
    Object? whitelistParams = _sentinel,
    Object? blacklistParams = _sentinel,
    Object? appendParams = _sentinel,
  });
}

final class _GetUrlEndpointDataGetUrlEndpointUrlCleanerCopyWith
    implements GetUrlEndpointDataGetUrlEndpointUrlCleanerCopyWith {
  const _GetUrlEndpointDataGetUrlEndpointUrlCleanerCopyWith(this._value);

  final GetUrlEndpointDataGetUrlEndpointUrlCleaner _value;

  @override
  GetUrlEndpointDataGetUrlEndpointUrlCleaner call({
    Object? cleanerName = _sentinel,
    Object? whitelistParams = _sentinel,
    Object? blacklistParams = _sentinel,
    Object? appendParams = _sentinel,
  }) {
    _value;
    return GetUrlEndpointDataGetUrlEndpointUrlCleaner.fromTrusted(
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

class GetUrlEndpointDataGetUrlEndpointUrlCleanerMockData {
  GetUrlEndpointDataGetUrlEndpointUrlCleanerMockData._();

  static GetUrlEndpointDataGetUrlEndpointUrlCleaner single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetUrlEndpointDataGetUrlEndpointUrlCleaner.fromTrusted(
      cleanerName: 'cleanername-${seed}',
      whitelistParams: ['whitelistparams-${seed}'],
      blacklistParams: ['blacklistparams-${seed}'],
    );
  }

  static GetUrlEndpointDataGetUrlEndpointUrlCleaner? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetUrlEndpointDataGetUrlEndpointUrlCleaner> list({
    int count = 10,
  }) {
    return List<GetUrlEndpointDataGetUrlEndpointUrlCleaner>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetUrlEndpointDataGetUrlEndpointUrlCleanerWireFixtures {
  GetUrlEndpointDataGetUrlEndpointUrlCleanerWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetUrlEndpointDataGetUrlEndpointUrlCleanerMockData.single(seed: seed)
        .toWire();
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

final class GetUrlEndpointDataGetUrlEndpointChannels
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetUrlEndpointDataGetUrlEndpointChannels.fromTrusted({
    required this.id,
    required this.code,
  });

  final String id;

  final String code;

  static const GetUrlEndpointDataGetUrlEndpointChannelsLenses lenses =
      GetUrlEndpointDataGetUrlEndpointChannelsLenses();

  static const ZorphyValueDescriptor<GetUrlEndpointDataGetUrlEndpointChannels>
  descriptor = _GetUrlEndpointDataGetUrlEndpointChannelsDescriptor._();

  static const String idPointer = '/id';

  static const String codePointer = '/code';

  GetUrlEndpointDataGetUrlEndpointChannelsCopyWith get copyWith =>
      _GetUrlEndpointDataGetUrlEndpointChannelsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetUrlEndpointDataGetUrlEndpointChannels &&
        this.id == other.id &&
        this.code == other.code;
  }

  @override
  int get hashCode => Object.hashAll([id, code]);

  @override
  String toString() =>
      'GetUrlEndpointDataGetUrlEndpointChannels(id: ${id}, code: ${code})';

  static ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpointChannels>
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
      return BoundaryErr<GetUrlEndpointDataGetUrlEndpointChannels>(
        targetType: 'GetUrlEndpointDataGetUrlEndpointChannels',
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
      return BoundaryErr<GetUrlEndpointDataGetUrlEndpointChannels>(
        targetType: 'GetUrlEndpointDataGetUrlEndpointChannels',
        violations: violations,
      );
    }
    return BoundaryOk<GetUrlEndpointDataGetUrlEndpointChannels>(
      GetUrlEndpointDataGetUrlEndpointChannels.fromTrusted(
        id: _id!,
        code: _code!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetUrlEndpointDataGetUrlEndpointChannels',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['code'] = this.code;
    return map;
  }

  static ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpointChannels>
  fromJson(Map<String, dynamic> json) {
    return GetUrlEndpointDataGetUrlEndpointChannels.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetUrlEndpointDataGetUrlEndpointChannels].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetUrlEndpointDataGetUrlEndpointChannels, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointChannels, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      codePointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointChannels, Object?>(
          path: codePointer,
          get: (root) => root.code,
          set: (root, value) => root.copyWith(code: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class GetUrlEndpointDataGetUrlEndpointChannelsCopyWith {
  GetUrlEndpointDataGetUrlEndpointChannels call({String? id, String? code});
}

final class _GetUrlEndpointDataGetUrlEndpointChannelsCopyWith
    implements GetUrlEndpointDataGetUrlEndpointChannelsCopyWith {
  const _GetUrlEndpointDataGetUrlEndpointChannelsCopyWith(this._value);

  final GetUrlEndpointDataGetUrlEndpointChannels _value;

  @override
  GetUrlEndpointDataGetUrlEndpointChannels call({Object? id, Object? code}) {
    _value;
    return GetUrlEndpointDataGetUrlEndpointChannels.fromTrusted(
      id: id == null ? _value.id : id as String,
      code: code == null ? _value.code : code as String,
    );
  }
}

class GetUrlEndpointDataGetUrlEndpointChannelsMockData {
  GetUrlEndpointDataGetUrlEndpointChannelsMockData._();

  static GetUrlEndpointDataGetUrlEndpointChannels single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetUrlEndpointDataGetUrlEndpointChannels.fromTrusted(
      id: 'id-${seed}',
      code: 'code-${seed}',
    );
  }

  static GetUrlEndpointDataGetUrlEndpointChannels? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetUrlEndpointDataGetUrlEndpointChannels> list({int count = 10}) {
    return List<GetUrlEndpointDataGetUrlEndpointChannels>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetUrlEndpointDataGetUrlEndpointChannelsWireFixtures {
  GetUrlEndpointDataGetUrlEndpointChannelsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetUrlEndpointDataGetUrlEndpointChannelsMockData.single(seed: seed)
        .toWire();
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

final class GetUrlEndpointDataGetUrlEndpointParsers
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetUrlEndpointDataGetUrlEndpointParsers.fromTrusted({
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

  final GetUrlEndpointDataGetUrlEndpointParsersRange? range;

  final GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions? cleaningOptions;

  static const GetUrlEndpointDataGetUrlEndpointParsersLenses lenses =
      GetUrlEndpointDataGetUrlEndpointParsersLenses();

  static const ZorphyValueDescriptor<GetUrlEndpointDataGetUrlEndpointParsers>
  descriptor = _GetUrlEndpointDataGetUrlEndpointParsersDescriptor._();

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

  GetUrlEndpointDataGetUrlEndpointParsersCopyWith get copyWith =>
      _GetUrlEndpointDataGetUrlEndpointParsersCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetUrlEndpointDataGetUrlEndpointParsers &&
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
      'GetUrlEndpointDataGetUrlEndpointParsers(id: ${id}, type: ${type}, parents: ${parents}, selectors: ${selectors}, cleanerName: ${cleanerName}, multiple: ${multiple}, isPrivate: ${isPrivate}, unwrapOutput: ${unwrapOutput}, hideFields: ${hideFields}, parserOptions: ${parserOptions}, transformationOptions: ${transformationOptions}, filteringOptions: ${filteringOptions}, isRequired: ${isRequired}, range: ${range}, cleaningOptions: ${cleaningOptions})';

  static ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpointParsers> fromWire(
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
      return BoundaryErr<GetUrlEndpointDataGetUrlEndpointParsers>(
        targetType: 'GetUrlEndpointDataGetUrlEndpointParsers',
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
    GetUrlEndpointDataGetUrlEndpointParsersRange? _range;
    if (raw_range != null) {
      final map_range = _boundaryObject(raw_range, rangePointer, violations);
      if (map_range != null) {
        GetUrlEndpointDataGetUrlEndpointParsersRange.fromWire(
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
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions? _cleaningOptions;
    if (raw_cleaningOptions != null) {
      final map_cleaningOptions = _boundaryObject(
        raw_cleaningOptions,
        cleaningOptionsPointer,
        violations,
      );
      if (map_cleaningOptions != null) {
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.fromWire(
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
      return BoundaryErr<GetUrlEndpointDataGetUrlEndpointParsers>(
        targetType: 'GetUrlEndpointDataGetUrlEndpointParsers',
        violations: violations,
      );
    }
    return BoundaryOk<GetUrlEndpointDataGetUrlEndpointParsers>(
      GetUrlEndpointDataGetUrlEndpointParsers.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetUrlEndpointDataGetUrlEndpointParsers',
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

  static ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpointParsers> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetUrlEndpointDataGetUrlEndpointParsers.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetUrlEndpointDataGetUrlEndpointParsers].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/range/')) {
        final nested = GetUrlEndpointDataGetUrlEndpointParsersRange.resolvePath(
          remainder,
        );
        if (nested == null) return null;
        return ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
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
            GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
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
      idPointer => ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      typePointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
          path: typePointer,
          get: (root) => root.type,
          set: (root, value) => root.copyWith(type: value as ParserType),
        ),
      parentsPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
          path: parentsPointer,
          get: (root) => root.parents,
          set: (root, value) => root.copyWith(parents: value as List<String>),
        ),
      selectorsPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
          path: selectorsPointer,
          get: (root) => root.selectors,
          set: (root, value) =>
              root.copyWith(selectors: value as List<String>?),
        ),
      cleanerNamePointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
          path: cleanerNamePointer,
          get: (root) => root.cleanerName,
          set: (root, value) => root.copyWith(cleanerName: value as String?),
        ),
      multiplePointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
          path: multiplePointer,
          get: (root) => root.multiple,
          set: (root, value) => root.copyWith(multiple: value as bool?),
        ),
      isPrivatePointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
          path: isPrivatePointer,
          get: (root) => root.isPrivate,
          set: (root, value) => root.copyWith(isPrivate: value as bool?),
        ),
      unwrapOutputPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
          path: unwrapOutputPointer,
          get: (root) => root.unwrapOutput,
          set: (root, value) => root.copyWith(unwrapOutput: value as bool?),
        ),
      hideFieldsPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
          path: hideFieldsPointer,
          get: (root) => root.hideFields,
          set: (root, value) => root.copyWith(hideFields: value as bool?),
        ),
      parserOptionsPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
          path: parserOptionsPointer,
          get: (root) => root.parserOptions,
          set: (root, value) => root.copyWith(parserOptions: value),
        ),
      transformationOptionsPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
          path: transformationOptionsPointer,
          get: (root) => root.transformationOptions,
          set: (root, value) => root.copyWith(transformationOptions: value),
        ),
      filteringOptionsPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
          path: filteringOptionsPointer,
          get: (root) => root.filteringOptions,
          set: (root, value) => root.copyWith(filteringOptions: value),
        ),
      isRequiredPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
          path: isRequiredPointer,
          get: (root) => root.isRequired,
          set: (root, value) => root.copyWith(isRequired: value as bool?),
        ),
      rangePointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
          path: rangePointer,
          get: (root) => root.range,
          set: (root, value) => root.copyWith(
            range: value as GetUrlEndpointDataGetUrlEndpointParsersRange?,
          ),
        ),
      cleaningOptionsPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
          path: cleaningOptionsPointer,
          get: (root) => root.cleaningOptions,
          set: (root, value) => root.copyWith(
            cleaningOptions:
                value
                    as GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions?,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class GetUrlEndpointDataGetUrlEndpointParsersCopyWith {
  GetUrlEndpointDataGetUrlEndpointParsers call({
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

final class _GetUrlEndpointDataGetUrlEndpointParsersCopyWith
    implements GetUrlEndpointDataGetUrlEndpointParsersCopyWith {
  const _GetUrlEndpointDataGetUrlEndpointParsersCopyWith(this._value);

  final GetUrlEndpointDataGetUrlEndpointParsers _value;

  @override
  GetUrlEndpointDataGetUrlEndpointParsers call({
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
    return GetUrlEndpointDataGetUrlEndpointParsers.fromTrusted(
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
          : range as GetUrlEndpointDataGetUrlEndpointParsersRange?,
      cleaningOptions: _zorphyCopyWithIdentical(cleaningOptions, _sentinel)
          ? _value.cleaningOptions
          : cleaningOptions
                as GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions?,
    );
  }
}

class GetUrlEndpointDataGetUrlEndpointParsersMockData {
  GetUrlEndpointDataGetUrlEndpointParsersMockData._();

  static GetUrlEndpointDataGetUrlEndpointParsers single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetUrlEndpointDataGetUrlEndpointParsersMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetUrlEndpointDataGetUrlEndpointParsers.fromTrusted(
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
      range: GetUrlEndpointDataGetUrlEndpointParsersRangeMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      cleaningOptions:
          GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
    );
  }

  static GetUrlEndpointDataGetUrlEndpointParsers? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetUrlEndpointDataGetUrlEndpointParsers> list({int count = 10}) {
    return List<GetUrlEndpointDataGetUrlEndpointParsers>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetUrlEndpointDataGetUrlEndpointParsersWireFixtures {
  GetUrlEndpointDataGetUrlEndpointParsersWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetUrlEndpointDataGetUrlEndpointParsersMockData.single(seed: seed)
        .toWire();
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

final class GetUrlEndpointDataGetUrlEndpointParsersRange
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetUrlEndpointDataGetUrlEndpointParsersRange.fromTrusted({
    required this.start,
    this.end,
    this.limit,
  });

  final int start;

  final int? end;

  final int? limit;

  static const GetUrlEndpointDataGetUrlEndpointParsersRangeLenses lenses =
      GetUrlEndpointDataGetUrlEndpointParsersRangeLenses();

  static const ZorphyValueDescriptor<
    GetUrlEndpointDataGetUrlEndpointParsersRange
  >
  descriptor = _GetUrlEndpointDataGetUrlEndpointParsersRangeDescriptor._();

  static const String startPointer = '/start';

  static const String endPointer = '/end';

  static const String limitPointer = '/limit';

  GetUrlEndpointDataGetUrlEndpointParsersRangeCopyWith get copyWith =>
      _GetUrlEndpointDataGetUrlEndpointParsersRangeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetUrlEndpointDataGetUrlEndpointParsersRange &&
        this.start == other.start &&
        this.end == other.end &&
        this.limit == other.limit;
  }

  @override
  int get hashCode => Object.hashAll([start, end, limit]);

  @override
  String toString() =>
      'GetUrlEndpointDataGetUrlEndpointParsersRange(start: ${start}, end: ${end}, limit: ${limit})';

  static ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpointParsersRange>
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
      return BoundaryErr<GetUrlEndpointDataGetUrlEndpointParsersRange>(
        targetType: 'GetUrlEndpointDataGetUrlEndpointParsersRange',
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
      return BoundaryErr<GetUrlEndpointDataGetUrlEndpointParsersRange>(
        targetType: 'GetUrlEndpointDataGetUrlEndpointParsersRange',
        violations: violations,
      );
    }
    return BoundaryOk<GetUrlEndpointDataGetUrlEndpointParsersRange>(
      GetUrlEndpointDataGetUrlEndpointParsersRange.fromTrusted(
        start: _start!,
        end: _end,
        limit: _limit,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetUrlEndpointDataGetUrlEndpointParsersRange',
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

  static ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpointParsersRange>
  fromJson(Map<String, dynamic> json) {
    return GetUrlEndpointDataGetUrlEndpointParsersRange.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetUrlEndpointDataGetUrlEndpointParsersRange].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersRange, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      startPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersRange, Object?>(
          path: startPointer,
          get: (root) => root.start,
          set: (root, value) => root.copyWith(start: value as int),
        ),
      endPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersRange, Object?>(
          path: endPointer,
          get: (root) => root.end,
          set: (root, value) => root.copyWith(end: value as int?),
        ),
      limitPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersRange, Object?>(
          path: limitPointer,
          get: (root) => root.limit,
          set: (root, value) => root.copyWith(limit: value as int?),
        ),
      _ => null,
    };
  }
}

abstract interface class GetUrlEndpointDataGetUrlEndpointParsersRangeCopyWith {
  GetUrlEndpointDataGetUrlEndpointParsersRange call({
    int? start,
    Object? end = _sentinel,
    Object? limit = _sentinel,
  });
}

final class _GetUrlEndpointDataGetUrlEndpointParsersRangeCopyWith
    implements GetUrlEndpointDataGetUrlEndpointParsersRangeCopyWith {
  const _GetUrlEndpointDataGetUrlEndpointParsersRangeCopyWith(this._value);

  final GetUrlEndpointDataGetUrlEndpointParsersRange _value;

  @override
  GetUrlEndpointDataGetUrlEndpointParsersRange call({
    Object? start,
    Object? end = _sentinel,
    Object? limit = _sentinel,
  }) {
    _value;
    return GetUrlEndpointDataGetUrlEndpointParsersRange.fromTrusted(
      start: start == null ? _value.start : start as int,
      end: _zorphyCopyWithIdentical(end, _sentinel) ? _value.end : end as int?,
      limit: _zorphyCopyWithIdentical(limit, _sentinel)
          ? _value.limit
          : limit as int?,
    );
  }
}

class GetUrlEndpointDataGetUrlEndpointParsersRangeMockData {
  GetUrlEndpointDataGetUrlEndpointParsersRangeMockData._();

  static GetUrlEndpointDataGetUrlEndpointParsersRange single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetUrlEndpointDataGetUrlEndpointParsersRange.fromTrusted(
      start: seed % 97 + 538,
      end: seed % 97 + 571,
      limit: seed % 97 + 443,
    );
  }

  static GetUrlEndpointDataGetUrlEndpointParsersRange? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetUrlEndpointDataGetUrlEndpointParsersRange> list({
    int count = 10,
  }) {
    return List<GetUrlEndpointDataGetUrlEndpointParsersRange>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetUrlEndpointDataGetUrlEndpointParsersRangeWireFixtures {
  GetUrlEndpointDataGetUrlEndpointParsersRangeWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetUrlEndpointDataGetUrlEndpointParsersRangeMockData.single(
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

final class GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.fromTrusted({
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

  static const GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsLenses
  lenses = GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsLenses();

  static const ZorphyValueDescriptor<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
  >
  descriptor =
      _GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsDescriptor._();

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

  GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsCopyWith get copyWith =>
      _GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions &&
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
      'GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions(type: ${type}, divideBy: ${divideBy}, multiplyBy: ${multiplyBy}, rejectZero: ${rejectZero}, rejectPrefix: ${rejectPrefix}, rejectContains: ${rejectContains}, mapKeyValue: ${mapKeyValue}, extractFields: ${extractFields}, mapKeyField: ${mapKeyField}, mapValueField: ${mapValueField}, matchUrlParam: ${matchUrlParam}, multiple: ${multiple}, nth: ${nth}, cleanerName: ${cleanerName})';

  static ZorphyBoundaryResult<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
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
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
      >(
        targetType: 'GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions',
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
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
      >(
        targetType: 'GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions',
        violations: violations,
      );
    }
    return BoundaryOk<GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions>(
      GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions',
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
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
  >
  fromJson(Map<String, dynamic> json) {
    return GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      typePointer =>
        ZorphyLens<
          GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: typePointer,
          get: (root) => root.type,
          set: (root, value) => root.copyWith(type: value as CleanerType?),
        ),
      divideByPointer =>
        ZorphyLens<
          GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: divideByPointer,
          get: (root) => root.divideBy,
          set: (root, value) => root.copyWith(divideBy: value as double?),
        ),
      multiplyByPointer =>
        ZorphyLens<
          GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: multiplyByPointer,
          get: (root) => root.multiplyBy,
          set: (root, value) => root.copyWith(multiplyBy: value as double?),
        ),
      rejectZeroPointer =>
        ZorphyLens<
          GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: rejectZeroPointer,
          get: (root) => root.rejectZero,
          set: (root, value) => root.copyWith(rejectZero: value as bool?),
        ),
      rejectPrefixPointer =>
        ZorphyLens<
          GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: rejectPrefixPointer,
          get: (root) => root.rejectPrefix,
          set: (root, value) => root.copyWith(rejectPrefix: value as String?),
        ),
      rejectContainsPointer =>
        ZorphyLens<
          GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: rejectContainsPointer,
          get: (root) => root.rejectContains,
          set: (root, value) => root.copyWith(rejectContains: value as String?),
        ),
      mapKeyValuePointer =>
        ZorphyLens<
          GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: mapKeyValuePointer,
          get: (root) => root.mapKeyValue,
          set: (root, value) => root.copyWith(mapKeyValue: value as bool?),
        ),
      extractFieldsPointer =>
        ZorphyLens<
          GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: extractFieldsPointer,
          get: (root) => root.extractFields,
          set: (root, value) =>
              root.copyWith(extractFields: value as List<String>?),
        ),
      mapKeyFieldPointer =>
        ZorphyLens<
          GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: mapKeyFieldPointer,
          get: (root) => root.mapKeyField,
          set: (root, value) => root.copyWith(mapKeyField: value as String?),
        ),
      mapValueFieldPointer =>
        ZorphyLens<
          GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: mapValueFieldPointer,
          get: (root) => root.mapValueField,
          set: (root, value) => root.copyWith(mapValueField: value as String?),
        ),
      matchUrlParamPointer =>
        ZorphyLens<
          GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: matchUrlParamPointer,
          get: (root) => root.matchUrlParam,
          set: (root, value) => root.copyWith(matchUrlParam: value as String?),
        ),
      multiplePointer =>
        ZorphyLens<
          GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: multiplePointer,
          get: (root) => root.multiple,
          set: (root, value) => root.copyWith(multiple: value as bool?),
        ),
      nthPointer =>
        ZorphyLens<
          GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
          Object?
        >(
          path: nthPointer,
          get: (root) => root.nth,
          set: (root, value) => root.copyWith(nth: value as int?),
        ),
      cleanerNamePointer =>
        ZorphyLens<
          GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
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

abstract interface class GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsCopyWith {
  GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions call({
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

final class _GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsCopyWith
    implements GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsCopyWith {
  const _GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsCopyWith(
    this._value,
  );

  final GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions _value;

  @override
  GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions call({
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
    return GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.fromTrusted(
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

class GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsMockData {
  GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsMockData._();

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.fromTrusted(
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

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions> list({
    int count = 10,
  }) {
    return List<
      GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
    >.generate(count, (index) => single(seed: index));
  }
}

class GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsWireFixtures {
  GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsMockData.single(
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

final class GetUrlEndpointDataGetUrlEndpointTemplate
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetUrlEndpointDataGetUrlEndpointTemplate.fromTrusted({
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

  final GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig? channelConfig;

  static const GetUrlEndpointDataGetUrlEndpointTemplateLenses lenses =
      GetUrlEndpointDataGetUrlEndpointTemplateLenses();

  static const ZorphyValueDescriptor<GetUrlEndpointDataGetUrlEndpointTemplate>
  descriptor = _GetUrlEndpointDataGetUrlEndpointTemplateDescriptor._();

  static const String idPointer = '/id';

  static const String typePointer = '/type';

  static const String skuRegexPointer = '/skuRegex';

  static const String slugRegexPointer = '/slugRegex';

  static const String productIdRegexPointer = '/productIdRegex';

  static const String identifierRegexPointer = '/identifierRegex';

  static const String categorySlugRegexPointer = '/categorySlugRegex';

  static const String channelConfigPointer = '/channelConfig';

  GetUrlEndpointDataGetUrlEndpointTemplateCopyWith get copyWith =>
      _GetUrlEndpointDataGetUrlEndpointTemplateCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetUrlEndpointDataGetUrlEndpointTemplate &&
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
      'GetUrlEndpointDataGetUrlEndpointTemplate(id: ${id}, type: ${type}, skuRegex: ${skuRegex}, slugRegex: ${slugRegex}, productIdRegex: ${productIdRegex}, identifierRegex: ${identifierRegex}, categorySlugRegex: ${categorySlugRegex}, channelConfig: ${channelConfig})';

  static ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpointTemplate>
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
      return BoundaryErr<GetUrlEndpointDataGetUrlEndpointTemplate>(
        targetType: 'GetUrlEndpointDataGetUrlEndpointTemplate',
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
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig? _channelConfig;
    if (raw_channelConfig != null) {
      final map_channelConfig = _boundaryObject(
        raw_channelConfig,
        channelConfigPointer,
        violations,
      );
      if (map_channelConfig != null) {
        GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig.fromWire(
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
      return BoundaryErr<GetUrlEndpointDataGetUrlEndpointTemplate>(
        targetType: 'GetUrlEndpointDataGetUrlEndpointTemplate',
        violations: violations,
      );
    }
    return BoundaryOk<GetUrlEndpointDataGetUrlEndpointTemplate>(
      GetUrlEndpointDataGetUrlEndpointTemplate.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetUrlEndpointDataGetUrlEndpointTemplate',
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

  static ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpointTemplate>
  fromJson(Map<String, dynamic> json) {
    return GetUrlEndpointDataGetUrlEndpointTemplate.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetUrlEndpointDataGetUrlEndpointTemplate].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/channelConfig/')) {
        final nested =
            GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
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
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      typePointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
          path: typePointer,
          get: (root) => root.type,
          set: (root, value) => root.copyWith(type: value as String),
        ),
      skuRegexPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
          path: skuRegexPointer,
          get: (root) => root.skuRegex,
          set: (root, value) => root.copyWith(skuRegex: value as String?),
        ),
      slugRegexPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
          path: slugRegexPointer,
          get: (root) => root.slugRegex,
          set: (root, value) => root.copyWith(slugRegex: value as String?),
        ),
      productIdRegexPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
          path: productIdRegexPointer,
          get: (root) => root.productIdRegex,
          set: (root, value) => root.copyWith(productIdRegex: value as String?),
        ),
      identifierRegexPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
          path: identifierRegexPointer,
          get: (root) => root.identifierRegex,
          set: (root, value) =>
              root.copyWith(identifierRegex: value as String?),
        ),
      categorySlugRegexPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
          path: categorySlugRegexPointer,
          get: (root) => root.categorySlugRegex,
          set: (root, value) =>
              root.copyWith(categorySlugRegex: value as String?),
        ),
      channelConfigPointer =>
        ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
          path: channelConfigPointer,
          get: (root) => root.channelConfig,
          set: (root, value) => root.copyWith(
            channelConfig:
                value as GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig?,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class GetUrlEndpointDataGetUrlEndpointTemplateCopyWith {
  GetUrlEndpointDataGetUrlEndpointTemplate call({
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

final class _GetUrlEndpointDataGetUrlEndpointTemplateCopyWith
    implements GetUrlEndpointDataGetUrlEndpointTemplateCopyWith {
  const _GetUrlEndpointDataGetUrlEndpointTemplateCopyWith(this._value);

  final GetUrlEndpointDataGetUrlEndpointTemplate _value;

  @override
  GetUrlEndpointDataGetUrlEndpointTemplate call({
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
    return GetUrlEndpointDataGetUrlEndpointTemplate.fromTrusted(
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
                as GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig?,
    );
  }
}

class GetUrlEndpointDataGetUrlEndpointTemplateMockData {
  GetUrlEndpointDataGetUrlEndpointTemplateMockData._();

  static GetUrlEndpointDataGetUrlEndpointTemplate single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetUrlEndpointDataGetUrlEndpointTemplateMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetUrlEndpointDataGetUrlEndpointTemplate.fromTrusted(
      id: 'id-${seed}',
      type: 'type-${seed}',
      skuRegex: 'skuregex-${seed}',
      slugRegex: 'slugregex-${seed}',
      productIdRegex: 'productidregex-${seed}',
      identifierRegex: 'identifierregex-${seed}',
      categorySlugRegex: 'categoryslugregex-${seed}',
      channelConfig:
          GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
    );
  }

  static GetUrlEndpointDataGetUrlEndpointTemplate? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetUrlEndpointDataGetUrlEndpointTemplate> list({int count = 10}) {
    return List<GetUrlEndpointDataGetUrlEndpointTemplate>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetUrlEndpointDataGetUrlEndpointTemplateWireFixtures {
  GetUrlEndpointDataGetUrlEndpointTemplateWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetUrlEndpointDataGetUrlEndpointTemplateMockData.single(seed: seed)
        .toWire();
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

final class GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig.fromTrusted({
    required this.id,
    required this.website,
    this.displayName,
  });

  final String id;

  final String website;

  final String? displayName;

  static const GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigLenses
  lenses = GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigLenses();

  static const ZorphyValueDescriptor<
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig
  >
  descriptor =
      _GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigDescriptor._();

  static const String idPointer = '/id';

  static const String websitePointer = '/website';

  static const String displayNamePointer = '/displayName';

  GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigCopyWith get copyWith =>
      _GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig &&
        this.id == other.id &&
        this.website == other.website &&
        this.displayName == other.displayName;
  }

  @override
  int get hashCode => Object.hashAll([id, website, displayName]);

  @override
  String toString() =>
      'GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig(id: ${id}, website: ${website}, displayName: ${displayName})';

  static ZorphyBoundaryResult<
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig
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
      return BoundaryErr<GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig>(
        targetType: 'GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig',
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
      return BoundaryErr<GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig>(
        targetType: 'GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig',
        violations: violations,
      );
    }
    return BoundaryOk<GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig>(
      GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig.fromTrusted(
        id: _id!,
        website: _website!,
        displayName: _displayName,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig',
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
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig
  >
  fromJson(Map<String, dynamic> json) {
    return GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      websitePointer =>
        ZorphyLens<
          GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
          Object?
        >(
          path: websitePointer,
          get: (root) => root.website,
          set: (root, value) => root.copyWith(website: value as String),
        ),
      displayNamePointer =>
        ZorphyLens<
          GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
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

abstract interface class GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigCopyWith {
  GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig call({
    String? id,
    String? website,
    Object? displayName = _sentinel,
  });
}

final class _GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigCopyWith
    implements GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigCopyWith {
  const _GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigCopyWith(
    this._value,
  );

  final GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig _value;

  @override
  GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig call({
    Object? id,
    Object? website,
    Object? displayName = _sentinel,
  }) {
    _value;
    return GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig.fromTrusted(
      id: id == null ? _value.id : id as String,
      website: website == null ? _value.website : website as String,
      displayName: _zorphyCopyWithIdentical(displayName, _sentinel)
          ? _value.displayName
          : displayName as String?,
    );
  }
}

class GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigMockData {
  GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigMockData._();

  static GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig.fromTrusted(
      id: 'id-${seed}',
      website: 'website-${seed}',
      displayName: 'displayname-${seed}',
    );
  }

  static GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig> list({
    int count = 10,
  }) {
    return List<GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigWireFixtures {
  GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigMockData.single(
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

/// Typed lenses over [GetUrlEndpointVariables] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetUrlEndpointVariables.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetUrlEndpointVariablesLenses {
  const GetUrlEndpointVariablesLenses();

  ZorphyLens<GetUrlEndpointVariables, String> get id =>
      const ZorphyLens<GetUrlEndpointVariables, String>(
        path: GetUrlEndpointVariables.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetUrlEndpointVariables root) => root.id;

  static GetUrlEndpointVariables _setId(
    GetUrlEndpointVariables root,
    String value,
  ) => root.copyWith(id: value);
}

/// Typed lenses over [GetUrlEndpointData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetUrlEndpointData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetUrlEndpointDataLenses {
  const GetUrlEndpointDataLenses();

  ZorphyLens<GetUrlEndpointData, GetUrlEndpointDataGetUrlEndpoint?>
  get getUrlEndpoint =>
      const ZorphyLens<GetUrlEndpointData, GetUrlEndpointDataGetUrlEndpoint?>(
        path: GetUrlEndpointData.getUrlEndpointPointer,
        get: _getGetUrlEndpoint,
        set: _setGetUrlEndpoint,
      );

  static GetUrlEndpointDataGetUrlEndpoint? _getGetUrlEndpoint(
    GetUrlEndpointData root,
  ) => root.getUrlEndpoint;

  static GetUrlEndpointData _setGetUrlEndpoint(
    GetUrlEndpointData root,
    GetUrlEndpointDataGetUrlEndpoint? value,
  ) => root.copyWith(getUrlEndpoint: value);
}

/// Typed lenses over [GetUrlEndpointDataGetUrlEndpoint] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetUrlEndpointDataGetUrlEndpoint.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetUrlEndpointDataGetUrlEndpointLenses {
  const GetUrlEndpointDataGetUrlEndpointLenses();

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, String> get id =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, String>(
        path: GetUrlEndpointDataGetUrlEndpoint.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetUrlEndpointDataGetUrlEndpoint root) => root.id;

  static GetUrlEndpointDataGetUrlEndpoint _setId(
    GetUrlEndpointDataGetUrlEndpoint root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, String> get name =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, String>(
        path: GetUrlEndpointDataGetUrlEndpoint.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetUrlEndpointDataGetUrlEndpoint root) => root.name;

  static GetUrlEndpointDataGetUrlEndpoint _setName(
    GetUrlEndpointDataGetUrlEndpoint root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, String> get urlPattern =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, String>(
        path: GetUrlEndpointDataGetUrlEndpoint.urlPatternPointer,
        get: _getUrlPattern,
        set: _setUrlPattern,
      );

  static String _getUrlPattern(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.urlPattern;

  static GetUrlEndpointDataGetUrlEndpoint _setUrlPattern(
    GetUrlEndpointDataGetUrlEndpoint root,
    String value,
  ) => root.copyWith(urlPattern: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, List<String>?>
  get pathPatterns =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, List<String>?>(
        path: GetUrlEndpointDataGetUrlEndpoint.pathPatternsPointer,
        get: _getPathPatterns,
        set: _setPathPatterns,
      );

  static List<String>? _getPathPatterns(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.pathPatterns;

  static GetUrlEndpointDataGetUrlEndpoint _setPathPatterns(
    GetUrlEndpointDataGetUrlEndpoint root,
    List<String>? value,
  ) => root.copyWith(pathPatterns: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, int> get version =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, int>(
        path: GetUrlEndpointDataGetUrlEndpoint.versionPointer,
        get: _getVersion,
        set: _setVersion,
      );

  static int _getVersion(GetUrlEndpointDataGetUrlEndpoint root) => root.version;

  static GetUrlEndpointDataGetUrlEndpoint _setVersion(
    GetUrlEndpointDataGetUrlEndpoint root,
    int value,
  ) => root.copyWith(version: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, UrlChannel?> get channel =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, UrlChannel?>(
        path: GetUrlEndpointDataGetUrlEndpoint.channelPointer,
        get: _getChannel,
        set: _setChannel,
      );

  static UrlChannel? _getChannel(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.channel;

  static GetUrlEndpointDataGetUrlEndpoint _setChannel(
    GetUrlEndpointDataGetUrlEndpoint root,
    UrlChannel? value,
  ) => root.copyWith(channel: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, int> get priority =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, int>(
        path: GetUrlEndpointDataGetUrlEndpoint.priorityPointer,
        get: _getPriority,
        set: _setPriority,
      );

  static int _getPriority(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.priority;

  static GetUrlEndpointDataGetUrlEndpoint _setPriority(
    GetUrlEndpointDataGetUrlEndpoint root,
    int value,
  ) => root.copyWith(priority: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, UrlPatternType>
  get patternType =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, UrlPatternType>(
        path: GetUrlEndpointDataGetUrlEndpoint.patternTypePointer,
        get: _getPatternType,
        set: _setPatternType,
      );

  static UrlPatternType _getPatternType(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.patternType;

  static GetUrlEndpointDataGetUrlEndpoint _setPatternType(
    GetUrlEndpointDataGetUrlEndpoint root,
    UrlPatternType value,
  ) => root.copyWith(patternType: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, SpaceEncoding>
  get spaceEncoding =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, SpaceEncoding>(
        path: GetUrlEndpointDataGetUrlEndpoint.spaceEncodingPointer,
        get: _getSpaceEncoding,
        set: _setSpaceEncoding,
      );

  static SpaceEncoding _getSpaceEncoding(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.spaceEncoding;

  static GetUrlEndpointDataGetUrlEndpoint _setSpaceEncoding(
    GetUrlEndpointDataGetUrlEndpoint root,
    SpaceEncoding value,
  ) => root.copyWith(spaceEncoding: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?> get parameterMappings =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: GetUrlEndpointDataGetUrlEndpoint.parameterMappingsPointer,
        get: _getParameterMappings,
        set: _setParameterMappings,
      );

  static Object? _getParameterMappings(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.parameterMappings;

  static GetUrlEndpointDataGetUrlEndpoint _setParameterMappings(
    GetUrlEndpointDataGetUrlEndpoint root,
    Object? value,
  ) => root.copyWith(parameterMappings: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?> get additionalParams =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: GetUrlEndpointDataGetUrlEndpoint.additionalParamsPointer,
        get: _getAdditionalParams,
        set: _setAdditionalParams,
      );

  static Object? _getAdditionalParams(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.additionalParams;

  static GetUrlEndpointDataGetUrlEndpoint _setAdditionalParams(
    GetUrlEndpointDataGetUrlEndpoint root,
    Object? value,
  ) => root.copyWith(additionalParams: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, String?> get queryFormat =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, String?>(
        path: GetUrlEndpointDataGetUrlEndpoint.queryFormatPointer,
        get: _getQueryFormat,
        set: _setQueryFormat,
      );

  static String? _getQueryFormat(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.queryFormat;

  static GetUrlEndpointDataGetUrlEndpoint _setQueryFormat(
    GetUrlEndpointDataGetUrlEndpoint root,
    String? value,
  ) => root.copyWith(queryFormat: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, int?> get maxQueryLength =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, int?>(
        path: GetUrlEndpointDataGetUrlEndpoint.maxQueryLengthPointer,
        get: _getMaxQueryLength,
        set: _setMaxQueryLength,
      );

  static int? _getMaxQueryLength(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.maxQueryLength;

  static GetUrlEndpointDataGetUrlEndpoint _setMaxQueryLength(
    GetUrlEndpointDataGetUrlEndpoint root,
    int? value,
  ) => root.copyWith(maxQueryLength: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, bool> get isParsedOnClient =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, bool>(
        path: GetUrlEndpointDataGetUrlEndpoint.isParsedOnClientPointer,
        get: _getIsParsedOnClient,
        set: _setIsParsedOnClient,
      );

  static bool _getIsParsedOnClient(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.isParsedOnClient;

  static GetUrlEndpointDataGetUrlEndpoint _setIsParsedOnClient(
    GetUrlEndpointDataGetUrlEndpoint root,
    bool value,
  ) => root.copyWith(isParsedOnClient: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, bool> get requiresHtml =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, bool>(
        path: GetUrlEndpointDataGetUrlEndpoint.requiresHtmlPointer,
        get: _getRequiresHtml,
        set: _setRequiresHtml,
      );

  static bool _getRequiresHtml(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.requiresHtml;

  static GetUrlEndpointDataGetUrlEndpoint _setRequiresHtml(
    GetUrlEndpointDataGetUrlEndpoint root,
    bool value,
  ) => root.copyWith(requiresHtml: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, String?> get pageType =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, String?>(
        path: GetUrlEndpointDataGetUrlEndpoint.pageTypePointer,
        get: _getPageType,
        set: _setPageType,
      );

  static String? _getPageType(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.pageType;

  static GetUrlEndpointDataGetUrlEndpoint _setPageType(
    GetUrlEndpointDataGetUrlEndpoint root,
    String? value,
  ) => root.copyWith(pageType: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, bool>
  get useSparkUrlForParsing =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, bool>(
        path: GetUrlEndpointDataGetUrlEndpoint.useSparkUrlForParsingPointer,
        get: _getUseSparkUrlForParsing,
        set: _setUseSparkUrlForParsing,
      );

  static bool _getUseSparkUrlForParsing(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.useSparkUrlForParsing;

  static GetUrlEndpointDataGetUrlEndpoint _setUseSparkUrlForParsing(
    GetUrlEndpointDataGetUrlEndpoint root,
    bool value,
  ) => root.copyWith(useSparkUrlForParsing: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, bool> get forceRefresh =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, bool>(
        path: GetUrlEndpointDataGetUrlEndpoint.forceRefreshPointer,
        get: _getForceRefresh,
        set: _setForceRefresh,
      );

  static bool _getForceRefresh(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.forceRefresh;

  static GetUrlEndpointDataGetUrlEndpoint _setForceRefresh(
    GetUrlEndpointDataGetUrlEndpoint root,
    bool value,
  ) => root.copyWith(forceRefresh: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, HttpClientType?>
  get clientType =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, HttpClientType?>(
        path: GetUrlEndpointDataGetUrlEndpoint.clientTypePointer,
        get: _getClientType,
        set: _setClientType,
      );

  static HttpClientType? _getClientType(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.clientType;

  static GetUrlEndpointDataGetUrlEndpoint _setClientType(
    GetUrlEndpointDataGetUrlEndpoint root,
    HttpClientType? value,
  ) => root.copyWith(clientType: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, UserAgentType?> get userAgent =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, UserAgentType?>(
        path: GetUrlEndpointDataGetUrlEndpoint.userAgentPointer,
        get: _getUserAgent,
        set: _setUserAgent,
      );

  static UserAgentType? _getUserAgent(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.userAgent;

  static GetUrlEndpointDataGetUrlEndpoint _setUserAgent(
    GetUrlEndpointDataGetUrlEndpoint root,
    UserAgentType? value,
  ) => root.copyWith(userAgent: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?> get globalSlots =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: GetUrlEndpointDataGetUrlEndpoint.globalSlotsPointer,
        get: _getGlobalSlots,
        set: _setGlobalSlots,
      );

  static Object? _getGlobalSlots(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.globalSlots;

  static GetUrlEndpointDataGetUrlEndpoint _setGlobalSlots(
    GetUrlEndpointDataGetUrlEndpoint root,
    Object? value,
  ) => root.copyWith(globalSlots: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?> get body =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: GetUrlEndpointDataGetUrlEndpoint.bodyPointer,
        get: _getBody,
        set: _setBody,
      );

  static Object? _getBody(GetUrlEndpointDataGetUrlEndpoint root) => root.body;

  static GetUrlEndpointDataGetUrlEndpoint _setBody(
    GetUrlEndpointDataGetUrlEndpoint root,
    Object? value,
  ) => root.copyWith(body: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?> get headers =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: GetUrlEndpointDataGetUrlEndpoint.headersPointer,
        get: _getHeaders,
        set: _setHeaders,
      );

  static Object? _getHeaders(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.headers;

  static GetUrlEndpointDataGetUrlEndpoint _setHeaders(
    GetUrlEndpointDataGetUrlEndpoint root,
    Object? value,
  ) => root.copyWith(headers: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?> get cookies =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        path: GetUrlEndpointDataGetUrlEndpoint.cookiesPointer,
        get: _getCookies,
        set: _setCookies,
      );

  static Object? _getCookies(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.cookies;

  static GetUrlEndpointDataGetUrlEndpoint _setCookies(
    GetUrlEndpointDataGetUrlEndpoint root,
    Object? value,
  ) => root.copyWith(cookies: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, RequestType?> get requestType =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, RequestType?>(
        path: GetUrlEndpointDataGetUrlEndpoint.requestTypePointer,
        get: _getRequestType,
        set: _setRequestType,
      );

  static RequestType? _getRequestType(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.requestType;

  static GetUrlEndpointDataGetUrlEndpoint _setRequestType(
    GetUrlEndpointDataGetUrlEndpoint root,
    RequestType? value,
  ) => root.copyWith(requestType: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, HttpResponseType?>
  get responseType =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, HttpResponseType?>(
        path: GetUrlEndpointDataGetUrlEndpoint.responseTypePointer,
        get: _getResponseType,
        set: _setResponseType,
      );

  static HttpResponseType? _getResponseType(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.responseType;

  static GetUrlEndpointDataGetUrlEndpoint _setResponseType(
    GetUrlEndpointDataGetUrlEndpoint root,
    HttpResponseType? value,
  ) => root.copyWith(responseType: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, int?> get timeout =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, int?>(
        path: GetUrlEndpointDataGetUrlEndpoint.timeoutPointer,
        get: _getTimeout,
        set: _setTimeout,
      );

  static int? _getTimeout(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.timeout;

  static GetUrlEndpointDataGetUrlEndpoint _setTimeout(
    GetUrlEndpointDataGetUrlEndpoint root,
    int? value,
  ) => root.copyWith(timeout: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, HttpPayload?> get payloadType =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, HttpPayload?>(
        path: GetUrlEndpointDataGetUrlEndpoint.payloadTypePointer,
        get: _getPayloadType,
        set: _setPayloadType,
      );

  static HttpPayload? _getPayloadType(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.payloadType;

  static GetUrlEndpointDataGetUrlEndpoint _setPayloadType(
    GetUrlEndpointDataGetUrlEndpoint root,
    HttpPayload? value,
  ) => root.copyWith(payloadType: value);

  ZorphyLens<
    GetUrlEndpointDataGetUrlEndpoint,
    GetUrlEndpointDataGetUrlEndpointUrlCleaner?
  >
  get urlCleaner =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpoint,
        GetUrlEndpointDataGetUrlEndpointUrlCleaner?
      >(
        path: GetUrlEndpointDataGetUrlEndpoint.urlCleanerPointer,
        get: _getUrlCleaner,
        set: _setUrlCleaner,
      );

  static GetUrlEndpointDataGetUrlEndpointUrlCleaner? _getUrlCleaner(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.urlCleaner;

  static GetUrlEndpointDataGetUrlEndpoint _setUrlCleaner(
    GetUrlEndpointDataGetUrlEndpoint root,
    GetUrlEndpointDataGetUrlEndpointUrlCleaner? value,
  ) => root.copyWith(urlCleaner: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, String?> get countryCode =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, String?>(
        path: GetUrlEndpointDataGetUrlEndpoint.countryCodePointer,
        get: _getCountryCode,
        set: _setCountryCode,
      );

  static String? _getCountryCode(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.countryCode;

  static GetUrlEndpointDataGetUrlEndpoint _setCountryCode(
    GetUrlEndpointDataGetUrlEndpoint root,
    String? value,
  ) => root.copyWith(countryCode: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, String?> get channelSlug =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, String?>(
        path: GetUrlEndpointDataGetUrlEndpoint.channelSlugPointer,
        get: _getChannelSlug,
        set: _setChannelSlug,
      );

  static String? _getChannelSlug(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.channelSlug;

  static GetUrlEndpointDataGetUrlEndpoint _setChannelSlug(
    GetUrlEndpointDataGetUrlEndpoint root,
    String? value,
  ) => root.copyWith(channelSlug: value);

  ZorphyLens<
    GetUrlEndpointDataGetUrlEndpoint,
    List<GetUrlEndpointDataGetUrlEndpointChannels>
  >
  get channels =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpoint,
        List<GetUrlEndpointDataGetUrlEndpointChannels>
      >(
        path: GetUrlEndpointDataGetUrlEndpoint.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static List<GetUrlEndpointDataGetUrlEndpointChannels> _getChannels(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.channels;

  static GetUrlEndpointDataGetUrlEndpoint _setChannels(
    GetUrlEndpointDataGetUrlEndpoint root,
    List<GetUrlEndpointDataGetUrlEndpointChannels> value,
  ) => root.copyWith(channels: value);

  ZorphyLens<
    GetUrlEndpointDataGetUrlEndpoint,
    List<GetUrlEndpointDataGetUrlEndpointParsers>?
  >
  get parsers =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpoint,
        List<GetUrlEndpointDataGetUrlEndpointParsers>?
      >(
        path: GetUrlEndpointDataGetUrlEndpoint.parsersPointer,
        get: _getParsers,
        set: _setParsers,
      );

  static List<GetUrlEndpointDataGetUrlEndpointParsers>? _getParsers(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.parsers;

  static GetUrlEndpointDataGetUrlEndpoint _setParsers(
    GetUrlEndpointDataGetUrlEndpoint root,
    List<GetUrlEndpointDataGetUrlEndpointParsers>? value,
  ) => root.copyWith(parsers: value);

  ZorphyLens<
    GetUrlEndpointDataGetUrlEndpoint,
    GetUrlEndpointDataGetUrlEndpointTemplate?
  >
  get template =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpoint,
        GetUrlEndpointDataGetUrlEndpointTemplate?
      >(
        path: GetUrlEndpointDataGetUrlEndpoint.templatePointer,
        get: _getTemplate,
        set: _setTemplate,
      );

  static GetUrlEndpointDataGetUrlEndpointTemplate? _getTemplate(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.template;

  static GetUrlEndpointDataGetUrlEndpoint _setTemplate(
    GetUrlEndpointDataGetUrlEndpoint root,
    GetUrlEndpointDataGetUrlEndpointTemplate? value,
  ) => root.copyWith(template: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, DateTime> get createdAt =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, DateTime>(
        path: GetUrlEndpointDataGetUrlEndpoint.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.createdAt;

  static GetUrlEndpointDataGetUrlEndpoint _setCreatedAt(
    GetUrlEndpointDataGetUrlEndpoint root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, DateTime> get updatedAt =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpoint, DateTime>(
        path: GetUrlEndpointDataGetUrlEndpoint.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.updatedAt;

  static GetUrlEndpointDataGetUrlEndpoint _setUpdatedAt(
    GetUrlEndpointDataGetUrlEndpoint root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed lenses over [GetUrlEndpointDataGetUrlEndpointUrlCleaner] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetUrlEndpointDataGetUrlEndpointUrlCleaner.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetUrlEndpointDataGetUrlEndpointUrlCleanerLenses {
  const GetUrlEndpointDataGetUrlEndpointUrlCleanerLenses();

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointUrlCleaner, String?>
  get cleanerName =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointUrlCleaner, String?>(
        path: GetUrlEndpointDataGetUrlEndpointUrlCleaner.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static String? _getCleanerName(
    GetUrlEndpointDataGetUrlEndpointUrlCleaner root,
  ) => root.cleanerName;

  static GetUrlEndpointDataGetUrlEndpointUrlCleaner _setCleanerName(
    GetUrlEndpointDataGetUrlEndpointUrlCleaner root,
    String? value,
  ) => root.copyWith(cleanerName: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointUrlCleaner, List<String>?>
  get whitelistParams =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointUrlCleaner,
        List<String>?
      >(
        path: GetUrlEndpointDataGetUrlEndpointUrlCleaner.whitelistParamsPointer,
        get: _getWhitelistParams,
        set: _setWhitelistParams,
      );

  static List<String>? _getWhitelistParams(
    GetUrlEndpointDataGetUrlEndpointUrlCleaner root,
  ) => root.whitelistParams;

  static GetUrlEndpointDataGetUrlEndpointUrlCleaner _setWhitelistParams(
    GetUrlEndpointDataGetUrlEndpointUrlCleaner root,
    List<String>? value,
  ) => root.copyWith(whitelistParams: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointUrlCleaner, List<String>?>
  get blacklistParams =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointUrlCleaner,
        List<String>?
      >(
        path: GetUrlEndpointDataGetUrlEndpointUrlCleaner.blacklistParamsPointer,
        get: _getBlacklistParams,
        set: _setBlacklistParams,
      );

  static List<String>? _getBlacklistParams(
    GetUrlEndpointDataGetUrlEndpointUrlCleaner root,
  ) => root.blacklistParams;

  static GetUrlEndpointDataGetUrlEndpointUrlCleaner _setBlacklistParams(
    GetUrlEndpointDataGetUrlEndpointUrlCleaner root,
    List<String>? value,
  ) => root.copyWith(blacklistParams: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointUrlCleaner, Object?>
  get appendParams =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointUrlCleaner, Object?>(
        path: GetUrlEndpointDataGetUrlEndpointUrlCleaner.appendParamsPointer,
        get: _getAppendParams,
        set: _setAppendParams,
      );

  static Object? _getAppendParams(
    GetUrlEndpointDataGetUrlEndpointUrlCleaner root,
  ) => root.appendParams;

  static GetUrlEndpointDataGetUrlEndpointUrlCleaner _setAppendParams(
    GetUrlEndpointDataGetUrlEndpointUrlCleaner root,
    Object? value,
  ) => root.copyWith(appendParams: value);
}

/// Typed lenses over [GetUrlEndpointDataGetUrlEndpointChannels] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetUrlEndpointDataGetUrlEndpointChannels.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetUrlEndpointDataGetUrlEndpointChannelsLenses {
  const GetUrlEndpointDataGetUrlEndpointChannelsLenses();

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointChannels, String> get id =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointChannels, String>(
        path: GetUrlEndpointDataGetUrlEndpointChannels.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetUrlEndpointDataGetUrlEndpointChannels root) =>
      root.id;

  static GetUrlEndpointDataGetUrlEndpointChannels _setId(
    GetUrlEndpointDataGetUrlEndpointChannels root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointChannels, String> get code =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointChannels, String>(
        path: GetUrlEndpointDataGetUrlEndpointChannels.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(GetUrlEndpointDataGetUrlEndpointChannels root) =>
      root.code;

  static GetUrlEndpointDataGetUrlEndpointChannels _setCode(
    GetUrlEndpointDataGetUrlEndpointChannels root,
    String value,
  ) => root.copyWith(code: value);
}

/// Typed lenses over [GetUrlEndpointDataGetUrlEndpointParsers] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetUrlEndpointDataGetUrlEndpointParsers.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetUrlEndpointDataGetUrlEndpointParsersLenses {
  const GetUrlEndpointDataGetUrlEndpointParsersLenses();

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, String> get id =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, String>(
        path: GetUrlEndpointDataGetUrlEndpointParsers.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetUrlEndpointDataGetUrlEndpointParsers root) => root.id;

  static GetUrlEndpointDataGetUrlEndpointParsers _setId(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, ParserType> get type =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, ParserType>(
        path: GetUrlEndpointDataGetUrlEndpointParsers.typePointer,
        get: _getType,
        set: _setType,
      );

  static ParserType _getType(GetUrlEndpointDataGetUrlEndpointParsers root) =>
      root.type;

  static GetUrlEndpointDataGetUrlEndpointParsers _setType(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    ParserType value,
  ) => root.copyWith(type: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, List<String>>
  get parents =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, List<String>>(
        path: GetUrlEndpointDataGetUrlEndpointParsers.parentsPointer,
        get: _getParents,
        set: _setParents,
      );

  static List<String> _getParents(
    GetUrlEndpointDataGetUrlEndpointParsers root,
  ) => root.parents;

  static GetUrlEndpointDataGetUrlEndpointParsers _setParents(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    List<String> value,
  ) => root.copyWith(parents: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, List<String>?>
  get selectors =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, List<String>?>(
        path: GetUrlEndpointDataGetUrlEndpointParsers.selectorsPointer,
        get: _getSelectors,
        set: _setSelectors,
      );

  static List<String>? _getSelectors(
    GetUrlEndpointDataGetUrlEndpointParsers root,
  ) => root.selectors;

  static GetUrlEndpointDataGetUrlEndpointParsers _setSelectors(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    List<String>? value,
  ) => root.copyWith(selectors: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, String?>
  get cleanerName =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, String?>(
        path: GetUrlEndpointDataGetUrlEndpointParsers.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static String? _getCleanerName(
    GetUrlEndpointDataGetUrlEndpointParsers root,
  ) => root.cleanerName;

  static GetUrlEndpointDataGetUrlEndpointParsers _setCleanerName(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    String? value,
  ) => root.copyWith(cleanerName: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, bool?> get multiple =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, bool?>(
        path: GetUrlEndpointDataGetUrlEndpointParsers.multiplePointer,
        get: _getMultiple,
        set: _setMultiple,
      );

  static bool? _getMultiple(GetUrlEndpointDataGetUrlEndpointParsers root) =>
      root.multiple;

  static GetUrlEndpointDataGetUrlEndpointParsers _setMultiple(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(multiple: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, bool?> get isPrivate =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, bool?>(
        path: GetUrlEndpointDataGetUrlEndpointParsers.isPrivatePointer,
        get: _getIsPrivate,
        set: _setIsPrivate,
      );

  static bool? _getIsPrivate(GetUrlEndpointDataGetUrlEndpointParsers root) =>
      root.isPrivate;

  static GetUrlEndpointDataGetUrlEndpointParsers _setIsPrivate(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(isPrivate: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, bool?> get unwrapOutput =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, bool?>(
        path: GetUrlEndpointDataGetUrlEndpointParsers.unwrapOutputPointer,
        get: _getUnwrapOutput,
        set: _setUnwrapOutput,
      );

  static bool? _getUnwrapOutput(GetUrlEndpointDataGetUrlEndpointParsers root) =>
      root.unwrapOutput;

  static GetUrlEndpointDataGetUrlEndpointParsers _setUnwrapOutput(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(unwrapOutput: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, bool?> get hideFields =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, bool?>(
        path: GetUrlEndpointDataGetUrlEndpointParsers.hideFieldsPointer,
        get: _getHideFields,
        set: _setHideFields,
      );

  static bool? _getHideFields(GetUrlEndpointDataGetUrlEndpointParsers root) =>
      root.hideFields;

  static GetUrlEndpointDataGetUrlEndpointParsers _setHideFields(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(hideFields: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>
  get parserOptions =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        path: GetUrlEndpointDataGetUrlEndpointParsers.parserOptionsPointer,
        get: _getParserOptions,
        set: _setParserOptions,
      );

  static Object? _getParserOptions(
    GetUrlEndpointDataGetUrlEndpointParsers root,
  ) => root.parserOptions;

  static GetUrlEndpointDataGetUrlEndpointParsers _setParserOptions(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    Object? value,
  ) => root.copyWith(parserOptions: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>
  get transformationOptions =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        path: GetUrlEndpointDataGetUrlEndpointParsers
            .transformationOptionsPointer,
        get: _getTransformationOptions,
        set: _setTransformationOptions,
      );

  static Object? _getTransformationOptions(
    GetUrlEndpointDataGetUrlEndpointParsers root,
  ) => root.transformationOptions;

  static GetUrlEndpointDataGetUrlEndpointParsers _setTransformationOptions(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    Object? value,
  ) => root.copyWith(transformationOptions: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>
  get filteringOptions =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        path: GetUrlEndpointDataGetUrlEndpointParsers.filteringOptionsPointer,
        get: _getFilteringOptions,
        set: _setFilteringOptions,
      );

  static Object? _getFilteringOptions(
    GetUrlEndpointDataGetUrlEndpointParsers root,
  ) => root.filteringOptions;

  static GetUrlEndpointDataGetUrlEndpointParsers _setFilteringOptions(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    Object? value,
  ) => root.copyWith(filteringOptions: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, bool?> get isRequired =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsers, bool?>(
        path: GetUrlEndpointDataGetUrlEndpointParsers.isRequiredPointer,
        get: _getIsRequired,
        set: _setIsRequired,
      );

  static bool? _getIsRequired(GetUrlEndpointDataGetUrlEndpointParsers root) =>
      root.isRequired;

  static GetUrlEndpointDataGetUrlEndpointParsers _setIsRequired(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(isRequired: value);

  ZorphyLens<
    GetUrlEndpointDataGetUrlEndpointParsers,
    GetUrlEndpointDataGetUrlEndpointParsersRange?
  >
  get range =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointParsers,
        GetUrlEndpointDataGetUrlEndpointParsersRange?
      >(
        path: GetUrlEndpointDataGetUrlEndpointParsers.rangePointer,
        get: _getRange,
        set: _setRange,
      );

  static GetUrlEndpointDataGetUrlEndpointParsersRange? _getRange(
    GetUrlEndpointDataGetUrlEndpointParsers root,
  ) => root.range;

  static GetUrlEndpointDataGetUrlEndpointParsers _setRange(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    GetUrlEndpointDataGetUrlEndpointParsersRange? value,
  ) => root.copyWith(range: value);

  ZorphyLens<
    GetUrlEndpointDataGetUrlEndpointParsers,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions?
  >
  get cleaningOptions =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointParsers,
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions?
      >(
        path: GetUrlEndpointDataGetUrlEndpointParsers.cleaningOptionsPointer,
        get: _getCleaningOptions,
        set: _setCleaningOptions,
      );

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions?
  _getCleaningOptions(GetUrlEndpointDataGetUrlEndpointParsers root) =>
      root.cleaningOptions;

  static GetUrlEndpointDataGetUrlEndpointParsers _setCleaningOptions(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions? value,
  ) => root.copyWith(cleaningOptions: value);
}

/// Typed lenses over [GetUrlEndpointDataGetUrlEndpointParsersRange] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetUrlEndpointDataGetUrlEndpointParsersRange.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetUrlEndpointDataGetUrlEndpointParsersRangeLenses {
  const GetUrlEndpointDataGetUrlEndpointParsersRangeLenses();

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersRange, int> get start =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersRange, int>(
        path: GetUrlEndpointDataGetUrlEndpointParsersRange.startPointer,
        get: _getStart,
        set: _setStart,
      );

  static int _getStart(GetUrlEndpointDataGetUrlEndpointParsersRange root) =>
      root.start;

  static GetUrlEndpointDataGetUrlEndpointParsersRange _setStart(
    GetUrlEndpointDataGetUrlEndpointParsersRange root,
    int value,
  ) => root.copyWith(start: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersRange, int?> get end =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersRange, int?>(
        path: GetUrlEndpointDataGetUrlEndpointParsersRange.endPointer,
        get: _getEnd,
        set: _setEnd,
      );

  static int? _getEnd(GetUrlEndpointDataGetUrlEndpointParsersRange root) =>
      root.end;

  static GetUrlEndpointDataGetUrlEndpointParsersRange _setEnd(
    GetUrlEndpointDataGetUrlEndpointParsersRange root,
    int? value,
  ) => root.copyWith(end: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersRange, int?> get limit =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersRange, int?>(
        path: GetUrlEndpointDataGetUrlEndpointParsersRange.limitPointer,
        get: _getLimit,
        set: _setLimit,
      );

  static int? _getLimit(GetUrlEndpointDataGetUrlEndpointParsersRange root) =>
      root.limit;

  static GetUrlEndpointDataGetUrlEndpointParsersRange _setLimit(
    GetUrlEndpointDataGetUrlEndpointParsersRange root,
    int? value,
  ) => root.copyWith(limit: value);
}

/// Typed lenses over [GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsLenses {
  const GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsLenses();

  ZorphyLens<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
    CleanerType?
  >
  get type =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        CleanerType?
      >(
        path:
            GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.typePointer,
        get: _getType,
        set: _setType,
      );

  static CleanerType? _getType(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.type;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions _setType(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    CleanerType? value,
  ) => root.copyWith(type: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions, double?>
  get divideBy =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        double?
      >(
        path: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .divideByPointer,
        get: _getDivideBy,
        set: _setDivideBy,
      );

  static double? _getDivideBy(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.divideBy;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions _setDivideBy(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    double? value,
  ) => root.copyWith(divideBy: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions, double?>
  get multiplyBy =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        double?
      >(
        path: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .multiplyByPointer,
        get: _getMultiplyBy,
        set: _setMultiplyBy,
      );

  static double? _getMultiplyBy(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.multiplyBy;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions _setMultiplyBy(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    double? value,
  ) => root.copyWith(multiplyBy: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions, bool?>
  get rejectZero =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        bool?
      >(
        path: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .rejectZeroPointer,
        get: _getRejectZero,
        set: _setRejectZero,
      );

  static bool? _getRejectZero(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.rejectZero;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions _setRejectZero(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    bool? value,
  ) => root.copyWith(rejectZero: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions, String?>
  get rejectPrefix =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        String?
      >(
        path: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .rejectPrefixPointer,
        get: _getRejectPrefix,
        set: _setRejectPrefix,
      );

  static String? _getRejectPrefix(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.rejectPrefix;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
  _setRejectPrefix(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(rejectPrefix: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions, String?>
  get rejectContains =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        String?
      >(
        path: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .rejectContainsPointer,
        get: _getRejectContains,
        set: _setRejectContains,
      );

  static String? _getRejectContains(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.rejectContains;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
  _setRejectContains(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(rejectContains: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions, bool?>
  get mapKeyValue =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        bool?
      >(
        path: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .mapKeyValuePointer,
        get: _getMapKeyValue,
        set: _setMapKeyValue,
      );

  static bool? _getMapKeyValue(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.mapKeyValue;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions _setMapKeyValue(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    bool? value,
  ) => root.copyWith(mapKeyValue: value);

  ZorphyLens<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
    List<String>?
  >
  get extractFields =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        List<String>?
      >(
        path: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .extractFieldsPointer,
        get: _getExtractFields,
        set: _setExtractFields,
      );

  static List<String>? _getExtractFields(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.extractFields;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
  _setExtractFields(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    List<String>? value,
  ) => root.copyWith(extractFields: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions, String?>
  get mapKeyField =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        String?
      >(
        path: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .mapKeyFieldPointer,
        get: _getMapKeyField,
        set: _setMapKeyField,
      );

  static String? _getMapKeyField(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.mapKeyField;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions _setMapKeyField(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(mapKeyField: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions, String?>
  get mapValueField =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        String?
      >(
        path: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .mapValueFieldPointer,
        get: _getMapValueField,
        set: _setMapValueField,
      );

  static String? _getMapValueField(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.mapValueField;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
  _setMapValueField(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(mapValueField: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions, String?>
  get matchUrlParam =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        String?
      >(
        path: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .matchUrlParamPointer,
        get: _getMatchUrlParam,
        set: _setMatchUrlParam,
      );

  static String? _getMatchUrlParam(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.matchUrlParam;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
  _setMatchUrlParam(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(matchUrlParam: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions, bool?>
  get multiple =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        bool?
      >(
        path: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .multiplePointer,
        get: _getMultiple,
        set: _setMultiple,
      );

  static bool? _getMultiple(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.multiple;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions _setMultiple(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    bool? value,
  ) => root.copyWith(multiple: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions, int?>
  get nth =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        int?
      >(
        path: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.nthPointer,
        get: _getNth,
        set: _setNth,
      );

  static int? _getNth(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.nth;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions _setNth(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    int? value,
  ) => root.copyWith(nth: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions, String?>
  get cleanerName =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        String?
      >(
        path: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static String? _getCleanerName(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.cleanerName;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions _setCleanerName(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(cleanerName: value);
}

/// Typed lenses over [GetUrlEndpointDataGetUrlEndpointTemplate] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetUrlEndpointDataGetUrlEndpointTemplate.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetUrlEndpointDataGetUrlEndpointTemplateLenses {
  const GetUrlEndpointDataGetUrlEndpointTemplateLenses();

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, String> get id =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, String>(
        path: GetUrlEndpointDataGetUrlEndpointTemplate.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetUrlEndpointDataGetUrlEndpointTemplate root) =>
      root.id;

  static GetUrlEndpointDataGetUrlEndpointTemplate _setId(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, String> get type =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, String>(
        path: GetUrlEndpointDataGetUrlEndpointTemplate.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(GetUrlEndpointDataGetUrlEndpointTemplate root) =>
      root.type;

  static GetUrlEndpointDataGetUrlEndpointTemplate _setType(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
    String value,
  ) => root.copyWith(type: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, String?> get skuRegex =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, String?>(
        path: GetUrlEndpointDataGetUrlEndpointTemplate.skuRegexPointer,
        get: _getSkuRegex,
        set: _setSkuRegex,
      );

  static String? _getSkuRegex(GetUrlEndpointDataGetUrlEndpointTemplate root) =>
      root.skuRegex;

  static GetUrlEndpointDataGetUrlEndpointTemplate _setSkuRegex(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(skuRegex: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, String?> get slugRegex =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, String?>(
        path: GetUrlEndpointDataGetUrlEndpointTemplate.slugRegexPointer,
        get: _getSlugRegex,
        set: _setSlugRegex,
      );

  static String? _getSlugRegex(GetUrlEndpointDataGetUrlEndpointTemplate root) =>
      root.slugRegex;

  static GetUrlEndpointDataGetUrlEndpointTemplate _setSlugRegex(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(slugRegex: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, String?>
  get productIdRegex =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, String?>(
        path: GetUrlEndpointDataGetUrlEndpointTemplate.productIdRegexPointer,
        get: _getProductIdRegex,
        set: _setProductIdRegex,
      );

  static String? _getProductIdRegex(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
  ) => root.productIdRegex;

  static GetUrlEndpointDataGetUrlEndpointTemplate _setProductIdRegex(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(productIdRegex: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, String?>
  get identifierRegex =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, String?>(
        path: GetUrlEndpointDataGetUrlEndpointTemplate.identifierRegexPointer,
        get: _getIdentifierRegex,
        set: _setIdentifierRegex,
      );

  static String? _getIdentifierRegex(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
  ) => root.identifierRegex;

  static GetUrlEndpointDataGetUrlEndpointTemplate _setIdentifierRegex(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(identifierRegex: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, String?>
  get categorySlugRegex =>
      const ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplate, String?>(
        path: GetUrlEndpointDataGetUrlEndpointTemplate.categorySlugRegexPointer,
        get: _getCategorySlugRegex,
        set: _setCategorySlugRegex,
      );

  static String? _getCategorySlugRegex(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
  ) => root.categorySlugRegex;

  static GetUrlEndpointDataGetUrlEndpointTemplate _setCategorySlugRegex(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(categorySlugRegex: value);

  ZorphyLens<
    GetUrlEndpointDataGetUrlEndpointTemplate,
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig?
  >
  get channelConfig =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointTemplate,
        GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig?
      >(
        path: GetUrlEndpointDataGetUrlEndpointTemplate.channelConfigPointer,
        get: _getChannelConfig,
        set: _setChannelConfig,
      );

  static GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig?
  _getChannelConfig(GetUrlEndpointDataGetUrlEndpointTemplate root) =>
      root.channelConfig;

  static GetUrlEndpointDataGetUrlEndpointTemplate _setChannelConfig(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig? value,
  ) => root.copyWith(channelConfig: value);
}

/// Typed lenses over [GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigLenses {
  const GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigLenses();

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig, String>
  get id =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
        String
      >(
        path: GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig root,
  ) => root.id;

  static GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig _setId(
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig, String>
  get website =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
        String
      >(
        path: GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig
            .websitePointer,
        get: _getWebsite,
        set: _setWebsite,
      );

  static String _getWebsite(
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig root,
  ) => root.website;

  static GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig _setWebsite(
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig root,
    String value,
  ) => root.copyWith(website: value);

  ZorphyLens<GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig, String?>
  get displayName =>
      const ZorphyLens<
        GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
        String?
      >(
        path: GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig
            .displayNamePointer,
        get: _getDisplayName,
        set: _setDisplayName,
      );

  static String? _getDisplayName(
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig root,
  ) => root.displayName;

  static GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig _setDisplayName(
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig root,
    String? value,
  ) => root.copyWith(displayName: value);
}

/// Typed field descriptors over [GetUrlEndpointVariables] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetUrlEndpointVariablesFields.all`.
abstract final class GetUrlEndpointVariablesFields {
  static const ZorphyField<GetUrlEndpointVariables, String> id =
      ZorphyField<GetUrlEndpointVariables, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetUrlEndpointVariables.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<GetUrlEndpointVariables, Object?>> all =
      List.unmodifiable([id.asObject]);

  static String _getId(GetUrlEndpointVariables root) => root.id;

  static GetUrlEndpointVariables _setId(
    GetUrlEndpointVariables root,
    String value,
  ) => root.copyWith(id: value);
}

/// Typed field descriptors over [GetUrlEndpointData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetUrlEndpointDataFields.all`.
abstract final class GetUrlEndpointDataFields {
  static const ZorphyField<
    GetUrlEndpointData,
    GetUrlEndpointDataGetUrlEndpoint?
  >
  getUrlEndpoint =
      ZorphyField<GetUrlEndpointData, GetUrlEndpointDataGetUrlEndpoint?>(
        name: 'getUrlEndpoint',
        jsonKey: 'getUrlEndpoint',
        pointer: GetUrlEndpointData.getUrlEndpointPointer,
        get: _getGetUrlEndpoint,
        set: _setGetUrlEndpoint,
      );

  static final List<ZorphyField<GetUrlEndpointData, Object?>> all =
      List.unmodifiable([getUrlEndpoint.asObject]);

  static GetUrlEndpointDataGetUrlEndpoint? _getGetUrlEndpoint(
    GetUrlEndpointData root,
  ) => root.getUrlEndpoint;

  static GetUrlEndpointData _setGetUrlEndpoint(
    GetUrlEndpointData root,
    GetUrlEndpointDataGetUrlEndpoint? value,
  ) => root.copyWith(getUrlEndpoint: value);
}

/// Typed field descriptors over [GetUrlEndpointDataGetUrlEndpoint] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetUrlEndpointDataGetUrlEndpointFields.all`.
abstract final class GetUrlEndpointDataGetUrlEndpointFields {
  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, String> id =
      ZorphyField<GetUrlEndpointDataGetUrlEndpoint, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetUrlEndpointDataGetUrlEndpoint.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, String> name =
      ZorphyField<GetUrlEndpointDataGetUrlEndpoint, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: GetUrlEndpointDataGetUrlEndpoint.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, String>
  urlPattern = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, String>(
    name: 'urlPattern',
    jsonKey: 'urlPattern',
    pointer: GetUrlEndpointDataGetUrlEndpoint.urlPatternPointer,
    get: _getUrlPattern,
    set: _setUrlPattern,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, List<String>?>
  pathPatterns = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, List<String>?>(
    name: 'pathPatterns',
    jsonKey: 'pathPatterns',
    pointer: GetUrlEndpointDataGetUrlEndpoint.pathPatternsPointer,
    get: _getPathPatterns,
    set: _setPathPatterns,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, int> version =
      ZorphyField<GetUrlEndpointDataGetUrlEndpoint, int>(
        name: 'version',
        jsonKey: 'version',
        pointer: GetUrlEndpointDataGetUrlEndpoint.versionPointer,
        get: _getVersion,
        set: _setVersion,
      );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, UrlChannel?>
  channel = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, UrlChannel?>(
    name: 'channel',
    jsonKey: 'channel',
    pointer: GetUrlEndpointDataGetUrlEndpoint.channelPointer,
    get: _getChannel,
    set: _setChannel,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, int> priority =
      ZorphyField<GetUrlEndpointDataGetUrlEndpoint, int>(
        name: 'priority',
        jsonKey: 'priority',
        pointer: GetUrlEndpointDataGetUrlEndpoint.priorityPointer,
        get: _getPriority,
        set: _setPriority,
      );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, UrlPatternType>
  patternType = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, UrlPatternType>(
    name: 'patternType',
    jsonKey: 'patternType',
    pointer: GetUrlEndpointDataGetUrlEndpoint.patternTypePointer,
    get: _getPatternType,
    set: _setPatternType,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, SpaceEncoding>
  spaceEncoding = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, SpaceEncoding>(
    name: 'spaceEncoding',
    jsonKey: 'spaceEncoding',
    pointer: GetUrlEndpointDataGetUrlEndpoint.spaceEncodingPointer,
    get: _getSpaceEncoding,
    set: _setSpaceEncoding,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, Object?>
  parameterMappings = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
    name: 'parameterMappings',
    jsonKey: 'parameterMappings',
    pointer: GetUrlEndpointDataGetUrlEndpoint.parameterMappingsPointer,
    get: _getParameterMappings,
    set: _setParameterMappings,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, Object?>
  additionalParams = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
    name: 'additionalParams',
    jsonKey: 'additionalParams',
    pointer: GetUrlEndpointDataGetUrlEndpoint.additionalParamsPointer,
    get: _getAdditionalParams,
    set: _setAdditionalParams,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, String?>
  queryFormat = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, String?>(
    name: 'queryFormat',
    jsonKey: 'queryFormat',
    pointer: GetUrlEndpointDataGetUrlEndpoint.queryFormatPointer,
    get: _getQueryFormat,
    set: _setQueryFormat,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, int?>
  maxQueryLength = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, int?>(
    name: 'maxQueryLength',
    jsonKey: 'maxQueryLength',
    pointer: GetUrlEndpointDataGetUrlEndpoint.maxQueryLengthPointer,
    get: _getMaxQueryLength,
    set: _setMaxQueryLength,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, bool>
  isParsedOnClient = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, bool>(
    name: 'isParsedOnClient',
    jsonKey: 'isParsedOnClient',
    pointer: GetUrlEndpointDataGetUrlEndpoint.isParsedOnClientPointer,
    get: _getIsParsedOnClient,
    set: _setIsParsedOnClient,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, bool>
  requiresHtml = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, bool>(
    name: 'requiresHtml',
    jsonKey: 'requiresHtml',
    pointer: GetUrlEndpointDataGetUrlEndpoint.requiresHtmlPointer,
    get: _getRequiresHtml,
    set: _setRequiresHtml,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, String?> pageType =
      ZorphyField<GetUrlEndpointDataGetUrlEndpoint, String?>(
        name: 'pageType',
        jsonKey: 'pageType',
        pointer: GetUrlEndpointDataGetUrlEndpoint.pageTypePointer,
        get: _getPageType,
        set: _setPageType,
      );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, bool>
  useSparkUrlForParsing = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, bool>(
    name: 'useSparkUrlForParsing',
    jsonKey: 'useSparkUrlForParsing',
    pointer: GetUrlEndpointDataGetUrlEndpoint.useSparkUrlForParsingPointer,
    get: _getUseSparkUrlForParsing,
    set: _setUseSparkUrlForParsing,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, bool>
  forceRefresh = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, bool>(
    name: 'forceRefresh',
    jsonKey: 'forceRefresh',
    pointer: GetUrlEndpointDataGetUrlEndpoint.forceRefreshPointer,
    get: _getForceRefresh,
    set: _setForceRefresh,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, HttpClientType?>
  clientType = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, HttpClientType?>(
    name: 'clientType',
    jsonKey: 'clientType',
    pointer: GetUrlEndpointDataGetUrlEndpoint.clientTypePointer,
    get: _getClientType,
    set: _setClientType,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, UserAgentType?>
  userAgent = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, UserAgentType?>(
    name: 'userAgent',
    jsonKey: 'userAgent',
    pointer: GetUrlEndpointDataGetUrlEndpoint.userAgentPointer,
    get: _getUserAgent,
    set: _setUserAgent,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, Object?>
  globalSlots = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
    name: 'globalSlots',
    jsonKey: 'globalSlots',
    pointer: GetUrlEndpointDataGetUrlEndpoint.globalSlotsPointer,
    get: _getGlobalSlots,
    set: _setGlobalSlots,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, Object?> body =
      ZorphyField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        name: 'body',
        jsonKey: 'body',
        pointer: GetUrlEndpointDataGetUrlEndpoint.bodyPointer,
        get: _getBody,
        set: _setBody,
      );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, Object?> headers =
      ZorphyField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        name: 'headers',
        jsonKey: 'headers',
        pointer: GetUrlEndpointDataGetUrlEndpoint.headersPointer,
        get: _getHeaders,
        set: _setHeaders,
      );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, Object?> cookies =
      ZorphyField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        name: 'cookies',
        jsonKey: 'cookies',
        pointer: GetUrlEndpointDataGetUrlEndpoint.cookiesPointer,
        get: _getCookies,
        set: _setCookies,
      );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, RequestType?>
  requestType = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, RequestType?>(
    name: 'requestType',
    jsonKey: 'requestType',
    pointer: GetUrlEndpointDataGetUrlEndpoint.requestTypePointer,
    get: _getRequestType,
    set: _setRequestType,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, HttpResponseType?>
  responseType =
      ZorphyField<GetUrlEndpointDataGetUrlEndpoint, HttpResponseType?>(
        name: 'responseType',
        jsonKey: 'responseType',
        pointer: GetUrlEndpointDataGetUrlEndpoint.responseTypePointer,
        get: _getResponseType,
        set: _setResponseType,
      );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, int?> timeout =
      ZorphyField<GetUrlEndpointDataGetUrlEndpoint, int?>(
        name: 'timeout',
        jsonKey: 'timeout',
        pointer: GetUrlEndpointDataGetUrlEndpoint.timeoutPointer,
        get: _getTimeout,
        set: _setTimeout,
      );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, HttpPayload?>
  payloadType = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, HttpPayload?>(
    name: 'payloadType',
    jsonKey: 'payloadType',
    pointer: GetUrlEndpointDataGetUrlEndpoint.payloadTypePointer,
    get: _getPayloadType,
    set: _setPayloadType,
  );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpoint,
    GetUrlEndpointDataGetUrlEndpointUrlCleaner?
  >
  urlCleaner =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpoint,
        GetUrlEndpointDataGetUrlEndpointUrlCleaner?
      >(
        name: 'urlCleaner',
        jsonKey: 'urlCleaner',
        pointer: GetUrlEndpointDataGetUrlEndpoint.urlCleanerPointer,
        get: _getUrlCleaner,
        set: _setUrlCleaner,
      );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, String?>
  countryCode = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, String?>(
    name: 'countryCode',
    jsonKey: 'countryCode',
    pointer: GetUrlEndpointDataGetUrlEndpoint.countryCodePointer,
    get: _getCountryCode,
    set: _setCountryCode,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, String?>
  channelSlug = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, String?>(
    name: 'channelSlug',
    jsonKey: 'channelSlug',
    pointer: GetUrlEndpointDataGetUrlEndpoint.channelSlugPointer,
    get: _getChannelSlug,
    set: _setChannelSlug,
  );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpoint,
    List<GetUrlEndpointDataGetUrlEndpointChannels>
  >
  channels =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpoint,
        List<GetUrlEndpointDataGetUrlEndpointChannels>
      >(
        name: 'channels',
        jsonKey: 'channels',
        pointer: GetUrlEndpointDataGetUrlEndpoint.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpoint,
    List<GetUrlEndpointDataGetUrlEndpointParsers>?
  >
  parsers =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpoint,
        List<GetUrlEndpointDataGetUrlEndpointParsers>?
      >(
        name: 'parsers',
        jsonKey: 'parsers',
        pointer: GetUrlEndpointDataGetUrlEndpoint.parsersPointer,
        get: _getParsers,
        set: _setParsers,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpoint,
    GetUrlEndpointDataGetUrlEndpointTemplate?
  >
  template =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpoint,
        GetUrlEndpointDataGetUrlEndpointTemplate?
      >(
        name: 'template',
        jsonKey: 'template',
        pointer: GetUrlEndpointDataGetUrlEndpoint.templatePointer,
        get: _getTemplate,
        set: _setTemplate,
      );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, DateTime>
  createdAt = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, DateTime>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: GetUrlEndpointDataGetUrlEndpoint.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpoint, DateTime>
  updatedAt = ZorphyField<GetUrlEndpointDataGetUrlEndpoint, DateTime>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: GetUrlEndpointDataGetUrlEndpoint.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static final List<ZorphyField<GetUrlEndpointDataGetUrlEndpoint, Object?>>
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

  static String _getId(GetUrlEndpointDataGetUrlEndpoint root) => root.id;

  static GetUrlEndpointDataGetUrlEndpoint _setId(
    GetUrlEndpointDataGetUrlEndpoint root,
    String value,
  ) => root.copyWith(id: value);

  static String _getName(GetUrlEndpointDataGetUrlEndpoint root) => root.name;

  static GetUrlEndpointDataGetUrlEndpoint _setName(
    GetUrlEndpointDataGetUrlEndpoint root,
    String value,
  ) => root.copyWith(name: value);

  static String _getUrlPattern(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.urlPattern;

  static GetUrlEndpointDataGetUrlEndpoint _setUrlPattern(
    GetUrlEndpointDataGetUrlEndpoint root,
    String value,
  ) => root.copyWith(urlPattern: value);

  static List<String>? _getPathPatterns(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.pathPatterns;

  static GetUrlEndpointDataGetUrlEndpoint _setPathPatterns(
    GetUrlEndpointDataGetUrlEndpoint root,
    List<String>? value,
  ) => root.copyWith(pathPatterns: value);

  static int _getVersion(GetUrlEndpointDataGetUrlEndpoint root) => root.version;

  static GetUrlEndpointDataGetUrlEndpoint _setVersion(
    GetUrlEndpointDataGetUrlEndpoint root,
    int value,
  ) => root.copyWith(version: value);

  static UrlChannel? _getChannel(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.channel;

  static GetUrlEndpointDataGetUrlEndpoint _setChannel(
    GetUrlEndpointDataGetUrlEndpoint root,
    UrlChannel? value,
  ) => root.copyWith(channel: value);

  static int _getPriority(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.priority;

  static GetUrlEndpointDataGetUrlEndpoint _setPriority(
    GetUrlEndpointDataGetUrlEndpoint root,
    int value,
  ) => root.copyWith(priority: value);

  static UrlPatternType _getPatternType(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.patternType;

  static GetUrlEndpointDataGetUrlEndpoint _setPatternType(
    GetUrlEndpointDataGetUrlEndpoint root,
    UrlPatternType value,
  ) => root.copyWith(patternType: value);

  static SpaceEncoding _getSpaceEncoding(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.spaceEncoding;

  static GetUrlEndpointDataGetUrlEndpoint _setSpaceEncoding(
    GetUrlEndpointDataGetUrlEndpoint root,
    SpaceEncoding value,
  ) => root.copyWith(spaceEncoding: value);

  static Object? _getParameterMappings(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.parameterMappings;

  static GetUrlEndpointDataGetUrlEndpoint _setParameterMappings(
    GetUrlEndpointDataGetUrlEndpoint root,
    Object? value,
  ) => root.copyWith(parameterMappings: value);

  static Object? _getAdditionalParams(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.additionalParams;

  static GetUrlEndpointDataGetUrlEndpoint _setAdditionalParams(
    GetUrlEndpointDataGetUrlEndpoint root,
    Object? value,
  ) => root.copyWith(additionalParams: value);

  static String? _getQueryFormat(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.queryFormat;

  static GetUrlEndpointDataGetUrlEndpoint _setQueryFormat(
    GetUrlEndpointDataGetUrlEndpoint root,
    String? value,
  ) => root.copyWith(queryFormat: value);

  static int? _getMaxQueryLength(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.maxQueryLength;

  static GetUrlEndpointDataGetUrlEndpoint _setMaxQueryLength(
    GetUrlEndpointDataGetUrlEndpoint root,
    int? value,
  ) => root.copyWith(maxQueryLength: value);

  static bool _getIsParsedOnClient(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.isParsedOnClient;

  static GetUrlEndpointDataGetUrlEndpoint _setIsParsedOnClient(
    GetUrlEndpointDataGetUrlEndpoint root,
    bool value,
  ) => root.copyWith(isParsedOnClient: value);

  static bool _getRequiresHtml(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.requiresHtml;

  static GetUrlEndpointDataGetUrlEndpoint _setRequiresHtml(
    GetUrlEndpointDataGetUrlEndpoint root,
    bool value,
  ) => root.copyWith(requiresHtml: value);

  static String? _getPageType(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.pageType;

  static GetUrlEndpointDataGetUrlEndpoint _setPageType(
    GetUrlEndpointDataGetUrlEndpoint root,
    String? value,
  ) => root.copyWith(pageType: value);

  static bool _getUseSparkUrlForParsing(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.useSparkUrlForParsing;

  static GetUrlEndpointDataGetUrlEndpoint _setUseSparkUrlForParsing(
    GetUrlEndpointDataGetUrlEndpoint root,
    bool value,
  ) => root.copyWith(useSparkUrlForParsing: value);

  static bool _getForceRefresh(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.forceRefresh;

  static GetUrlEndpointDataGetUrlEndpoint _setForceRefresh(
    GetUrlEndpointDataGetUrlEndpoint root,
    bool value,
  ) => root.copyWith(forceRefresh: value);

  static HttpClientType? _getClientType(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.clientType;

  static GetUrlEndpointDataGetUrlEndpoint _setClientType(
    GetUrlEndpointDataGetUrlEndpoint root,
    HttpClientType? value,
  ) => root.copyWith(clientType: value);

  static UserAgentType? _getUserAgent(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.userAgent;

  static GetUrlEndpointDataGetUrlEndpoint _setUserAgent(
    GetUrlEndpointDataGetUrlEndpoint root,
    UserAgentType? value,
  ) => root.copyWith(userAgent: value);

  static Object? _getGlobalSlots(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.globalSlots;

  static GetUrlEndpointDataGetUrlEndpoint _setGlobalSlots(
    GetUrlEndpointDataGetUrlEndpoint root,
    Object? value,
  ) => root.copyWith(globalSlots: value);

  static Object? _getBody(GetUrlEndpointDataGetUrlEndpoint root) => root.body;

  static GetUrlEndpointDataGetUrlEndpoint _setBody(
    GetUrlEndpointDataGetUrlEndpoint root,
    Object? value,
  ) => root.copyWith(body: value);

  static Object? _getHeaders(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.headers;

  static GetUrlEndpointDataGetUrlEndpoint _setHeaders(
    GetUrlEndpointDataGetUrlEndpoint root,
    Object? value,
  ) => root.copyWith(headers: value);

  static Object? _getCookies(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.cookies;

  static GetUrlEndpointDataGetUrlEndpoint _setCookies(
    GetUrlEndpointDataGetUrlEndpoint root,
    Object? value,
  ) => root.copyWith(cookies: value);

  static RequestType? _getRequestType(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.requestType;

  static GetUrlEndpointDataGetUrlEndpoint _setRequestType(
    GetUrlEndpointDataGetUrlEndpoint root,
    RequestType? value,
  ) => root.copyWith(requestType: value);

  static HttpResponseType? _getResponseType(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.responseType;

  static GetUrlEndpointDataGetUrlEndpoint _setResponseType(
    GetUrlEndpointDataGetUrlEndpoint root,
    HttpResponseType? value,
  ) => root.copyWith(responseType: value);

  static int? _getTimeout(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.timeout;

  static GetUrlEndpointDataGetUrlEndpoint _setTimeout(
    GetUrlEndpointDataGetUrlEndpoint root,
    int? value,
  ) => root.copyWith(timeout: value);

  static HttpPayload? _getPayloadType(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.payloadType;

  static GetUrlEndpointDataGetUrlEndpoint _setPayloadType(
    GetUrlEndpointDataGetUrlEndpoint root,
    HttpPayload? value,
  ) => root.copyWith(payloadType: value);

  static GetUrlEndpointDataGetUrlEndpointUrlCleaner? _getUrlCleaner(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.urlCleaner;

  static GetUrlEndpointDataGetUrlEndpoint _setUrlCleaner(
    GetUrlEndpointDataGetUrlEndpoint root,
    GetUrlEndpointDataGetUrlEndpointUrlCleaner? value,
  ) => root.copyWith(urlCleaner: value);

  static String? _getCountryCode(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.countryCode;

  static GetUrlEndpointDataGetUrlEndpoint _setCountryCode(
    GetUrlEndpointDataGetUrlEndpoint root,
    String? value,
  ) => root.copyWith(countryCode: value);

  static String? _getChannelSlug(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.channelSlug;

  static GetUrlEndpointDataGetUrlEndpoint _setChannelSlug(
    GetUrlEndpointDataGetUrlEndpoint root,
    String? value,
  ) => root.copyWith(channelSlug: value);

  static List<GetUrlEndpointDataGetUrlEndpointChannels> _getChannels(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.channels;

  static GetUrlEndpointDataGetUrlEndpoint _setChannels(
    GetUrlEndpointDataGetUrlEndpoint root,
    List<GetUrlEndpointDataGetUrlEndpointChannels> value,
  ) => root.copyWith(channels: value);

  static List<GetUrlEndpointDataGetUrlEndpointParsers>? _getParsers(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.parsers;

  static GetUrlEndpointDataGetUrlEndpoint _setParsers(
    GetUrlEndpointDataGetUrlEndpoint root,
    List<GetUrlEndpointDataGetUrlEndpointParsers>? value,
  ) => root.copyWith(parsers: value);

  static GetUrlEndpointDataGetUrlEndpointTemplate? _getTemplate(
    GetUrlEndpointDataGetUrlEndpoint root,
  ) => root.template;

  static GetUrlEndpointDataGetUrlEndpoint _setTemplate(
    GetUrlEndpointDataGetUrlEndpoint root,
    GetUrlEndpointDataGetUrlEndpointTemplate? value,
  ) => root.copyWith(template: value);

  static DateTime _getCreatedAt(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.createdAt;

  static GetUrlEndpointDataGetUrlEndpoint _setCreatedAt(
    GetUrlEndpointDataGetUrlEndpoint root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(GetUrlEndpointDataGetUrlEndpoint root) =>
      root.updatedAt;

  static GetUrlEndpointDataGetUrlEndpoint _setUpdatedAt(
    GetUrlEndpointDataGetUrlEndpoint root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [GetUrlEndpointDataGetUrlEndpointUrlCleaner] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetUrlEndpointDataGetUrlEndpointUrlCleanerFields.all`.
abstract final class GetUrlEndpointDataGetUrlEndpointUrlCleanerFields {
  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointUrlCleaner, String?>
  cleanerName =
      ZorphyField<GetUrlEndpointDataGetUrlEndpointUrlCleaner, String?>(
        name: 'cleanerName',
        jsonKey: 'cleanerName',
        pointer: GetUrlEndpointDataGetUrlEndpointUrlCleaner.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointUrlCleaner,
    List<String>?
  >
  whitelistParams =
      ZorphyField<GetUrlEndpointDataGetUrlEndpointUrlCleaner, List<String>?>(
        name: 'whitelistParams',
        jsonKey: 'whitelistParams',
        pointer:
            GetUrlEndpointDataGetUrlEndpointUrlCleaner.whitelistParamsPointer,
        get: _getWhitelistParams,
        set: _setWhitelistParams,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointUrlCleaner,
    List<String>?
  >
  blacklistParams =
      ZorphyField<GetUrlEndpointDataGetUrlEndpointUrlCleaner, List<String>?>(
        name: 'blacklistParams',
        jsonKey: 'blacklistParams',
        pointer:
            GetUrlEndpointDataGetUrlEndpointUrlCleaner.blacklistParamsPointer,
        get: _getBlacklistParams,
        set: _setBlacklistParams,
      );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointUrlCleaner, Object?>
  appendParams =
      ZorphyField<GetUrlEndpointDataGetUrlEndpointUrlCleaner, Object?>(
        name: 'appendParams',
        jsonKey: 'appendParams',
        pointer: GetUrlEndpointDataGetUrlEndpointUrlCleaner.appendParamsPointer,
        get: _getAppendParams,
        set: _setAppendParams,
      );

  static final List<
    ZorphyField<GetUrlEndpointDataGetUrlEndpointUrlCleaner, Object?>
  >
  all = List.unmodifiable([
    cleanerName.asObject,
    whitelistParams.asObject,
    blacklistParams.asObject,
    appendParams.asObject,
  ]);

  static String? _getCleanerName(
    GetUrlEndpointDataGetUrlEndpointUrlCleaner root,
  ) => root.cleanerName;

  static GetUrlEndpointDataGetUrlEndpointUrlCleaner _setCleanerName(
    GetUrlEndpointDataGetUrlEndpointUrlCleaner root,
    String? value,
  ) => root.copyWith(cleanerName: value);

  static List<String>? _getWhitelistParams(
    GetUrlEndpointDataGetUrlEndpointUrlCleaner root,
  ) => root.whitelistParams;

  static GetUrlEndpointDataGetUrlEndpointUrlCleaner _setWhitelistParams(
    GetUrlEndpointDataGetUrlEndpointUrlCleaner root,
    List<String>? value,
  ) => root.copyWith(whitelistParams: value);

  static List<String>? _getBlacklistParams(
    GetUrlEndpointDataGetUrlEndpointUrlCleaner root,
  ) => root.blacklistParams;

  static GetUrlEndpointDataGetUrlEndpointUrlCleaner _setBlacklistParams(
    GetUrlEndpointDataGetUrlEndpointUrlCleaner root,
    List<String>? value,
  ) => root.copyWith(blacklistParams: value);

  static Object? _getAppendParams(
    GetUrlEndpointDataGetUrlEndpointUrlCleaner root,
  ) => root.appendParams;

  static GetUrlEndpointDataGetUrlEndpointUrlCleaner _setAppendParams(
    GetUrlEndpointDataGetUrlEndpointUrlCleaner root,
    Object? value,
  ) => root.copyWith(appendParams: value);
}

/// Typed field descriptors over [GetUrlEndpointDataGetUrlEndpointChannels] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetUrlEndpointDataGetUrlEndpointChannelsFields.all`.
abstract final class GetUrlEndpointDataGetUrlEndpointChannelsFields {
  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointChannels, String>
  id = ZorphyField<GetUrlEndpointDataGetUrlEndpointChannels, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetUrlEndpointDataGetUrlEndpointChannels.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointChannels, String>
  code = ZorphyField<GetUrlEndpointDataGetUrlEndpointChannels, String>(
    name: 'code',
    jsonKey: 'code',
    pointer: GetUrlEndpointDataGetUrlEndpointChannels.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static final List<
    ZorphyField<GetUrlEndpointDataGetUrlEndpointChannels, Object?>
  >
  all = List.unmodifiable([id.asObject, code.asObject]);

  static String _getId(GetUrlEndpointDataGetUrlEndpointChannels root) =>
      root.id;

  static GetUrlEndpointDataGetUrlEndpointChannels _setId(
    GetUrlEndpointDataGetUrlEndpointChannels root,
    String value,
  ) => root.copyWith(id: value);

  static String _getCode(GetUrlEndpointDataGetUrlEndpointChannels root) =>
      root.code;

  static GetUrlEndpointDataGetUrlEndpointChannels _setCode(
    GetUrlEndpointDataGetUrlEndpointChannels root,
    String value,
  ) => root.copyWith(code: value);
}

/// Typed field descriptors over [GetUrlEndpointDataGetUrlEndpointParsers] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetUrlEndpointDataGetUrlEndpointParsersFields.all`.
abstract final class GetUrlEndpointDataGetUrlEndpointParsersFields {
  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, String> id =
      ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: GetUrlEndpointDataGetUrlEndpointParsers.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, ParserType>
  type = ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, ParserType>(
    name: 'type',
    jsonKey: 'type',
    pointer: GetUrlEndpointDataGetUrlEndpointParsers.typePointer,
    get: _getType,
    set: _setType,
  );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointParsers,
    List<String>
  >
  parents = ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, List<String>>(
    name: 'parents',
    jsonKey: 'parents',
    pointer: GetUrlEndpointDataGetUrlEndpointParsers.parentsPointer,
    get: _getParents,
    set: _setParents,
  );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointParsers,
    List<String>?
  >
  selectors =
      ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, List<String>?>(
        name: 'selectors',
        jsonKey: 'selectors',
        pointer: GetUrlEndpointDataGetUrlEndpointParsers.selectorsPointer,
        get: _getSelectors,
        set: _setSelectors,
      );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, String?>
  cleanerName = ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, String?>(
    name: 'cleanerName',
    jsonKey: 'cleanerName',
    pointer: GetUrlEndpointDataGetUrlEndpointParsers.cleanerNamePointer,
    get: _getCleanerName,
    set: _setCleanerName,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, bool?>
  multiple = ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, bool?>(
    name: 'multiple',
    jsonKey: 'multiple',
    pointer: GetUrlEndpointDataGetUrlEndpointParsers.multiplePointer,
    get: _getMultiple,
    set: _setMultiple,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, bool?>
  isPrivate = ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, bool?>(
    name: 'isPrivate',
    jsonKey: 'isPrivate',
    pointer: GetUrlEndpointDataGetUrlEndpointParsers.isPrivatePointer,
    get: _getIsPrivate,
    set: _setIsPrivate,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, bool?>
  unwrapOutput = ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, bool?>(
    name: 'unwrapOutput',
    jsonKey: 'unwrapOutput',
    pointer: GetUrlEndpointDataGetUrlEndpointParsers.unwrapOutputPointer,
    get: _getUnwrapOutput,
    set: _setUnwrapOutput,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, bool?>
  hideFields = ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, bool?>(
    name: 'hideFields',
    jsonKey: 'hideFields',
    pointer: GetUrlEndpointDataGetUrlEndpointParsers.hideFieldsPointer,
    get: _getHideFields,
    set: _setHideFields,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>
  parserOptions = ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
    name: 'parserOptions',
    jsonKey: 'parserOptions',
    pointer: GetUrlEndpointDataGetUrlEndpointParsers.parserOptionsPointer,
    get: _getParserOptions,
    set: _setParserOptions,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>
  transformationOptions =
      ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        name: 'transformationOptions',
        jsonKey: 'transformationOptions',
        pointer: GetUrlEndpointDataGetUrlEndpointParsers
            .transformationOptionsPointer,
        get: _getTransformationOptions,
        set: _setTransformationOptions,
      );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>
  filteringOptions =
      ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        name: 'filteringOptions',
        jsonKey: 'filteringOptions',
        pointer:
            GetUrlEndpointDataGetUrlEndpointParsers.filteringOptionsPointer,
        get: _getFilteringOptions,
        set: _setFilteringOptions,
      );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, bool?>
  isRequired = ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, bool?>(
    name: 'isRequired',
    jsonKey: 'isRequired',
    pointer: GetUrlEndpointDataGetUrlEndpointParsers.isRequiredPointer,
    get: _getIsRequired,
    set: _setIsRequired,
  );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointParsers,
    GetUrlEndpointDataGetUrlEndpointParsersRange?
  >
  range =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpointParsers,
        GetUrlEndpointDataGetUrlEndpointParsersRange?
      >(
        name: 'range',
        jsonKey: 'range',
        pointer: GetUrlEndpointDataGetUrlEndpointParsers.rangePointer,
        get: _getRange,
        set: _setRange,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointParsers,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions?
  >
  cleaningOptions =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpointParsers,
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions?
      >(
        name: 'cleaningOptions',
        jsonKey: 'cleaningOptions',
        pointer: GetUrlEndpointDataGetUrlEndpointParsers.cleaningOptionsPointer,
        get: _getCleaningOptions,
        set: _setCleaningOptions,
      );

  static final List<
    ZorphyField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>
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

  static String _getId(GetUrlEndpointDataGetUrlEndpointParsers root) => root.id;

  static GetUrlEndpointDataGetUrlEndpointParsers _setId(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    String value,
  ) => root.copyWith(id: value);

  static ParserType _getType(GetUrlEndpointDataGetUrlEndpointParsers root) =>
      root.type;

  static GetUrlEndpointDataGetUrlEndpointParsers _setType(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    ParserType value,
  ) => root.copyWith(type: value);

  static List<String> _getParents(
    GetUrlEndpointDataGetUrlEndpointParsers root,
  ) => root.parents;

  static GetUrlEndpointDataGetUrlEndpointParsers _setParents(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    List<String> value,
  ) => root.copyWith(parents: value);

  static List<String>? _getSelectors(
    GetUrlEndpointDataGetUrlEndpointParsers root,
  ) => root.selectors;

  static GetUrlEndpointDataGetUrlEndpointParsers _setSelectors(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    List<String>? value,
  ) => root.copyWith(selectors: value);

  static String? _getCleanerName(
    GetUrlEndpointDataGetUrlEndpointParsers root,
  ) => root.cleanerName;

  static GetUrlEndpointDataGetUrlEndpointParsers _setCleanerName(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    String? value,
  ) => root.copyWith(cleanerName: value);

  static bool? _getMultiple(GetUrlEndpointDataGetUrlEndpointParsers root) =>
      root.multiple;

  static GetUrlEndpointDataGetUrlEndpointParsers _setMultiple(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(multiple: value);

  static bool? _getIsPrivate(GetUrlEndpointDataGetUrlEndpointParsers root) =>
      root.isPrivate;

  static GetUrlEndpointDataGetUrlEndpointParsers _setIsPrivate(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(isPrivate: value);

  static bool? _getUnwrapOutput(GetUrlEndpointDataGetUrlEndpointParsers root) =>
      root.unwrapOutput;

  static GetUrlEndpointDataGetUrlEndpointParsers _setUnwrapOutput(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(unwrapOutput: value);

  static bool? _getHideFields(GetUrlEndpointDataGetUrlEndpointParsers root) =>
      root.hideFields;

  static GetUrlEndpointDataGetUrlEndpointParsers _setHideFields(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(hideFields: value);

  static Object? _getParserOptions(
    GetUrlEndpointDataGetUrlEndpointParsers root,
  ) => root.parserOptions;

  static GetUrlEndpointDataGetUrlEndpointParsers _setParserOptions(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    Object? value,
  ) => root.copyWith(parserOptions: value);

  static Object? _getTransformationOptions(
    GetUrlEndpointDataGetUrlEndpointParsers root,
  ) => root.transformationOptions;

  static GetUrlEndpointDataGetUrlEndpointParsers _setTransformationOptions(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    Object? value,
  ) => root.copyWith(transformationOptions: value);

  static Object? _getFilteringOptions(
    GetUrlEndpointDataGetUrlEndpointParsers root,
  ) => root.filteringOptions;

  static GetUrlEndpointDataGetUrlEndpointParsers _setFilteringOptions(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    Object? value,
  ) => root.copyWith(filteringOptions: value);

  static bool? _getIsRequired(GetUrlEndpointDataGetUrlEndpointParsers root) =>
      root.isRequired;

  static GetUrlEndpointDataGetUrlEndpointParsers _setIsRequired(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    bool? value,
  ) => root.copyWith(isRequired: value);

  static GetUrlEndpointDataGetUrlEndpointParsersRange? _getRange(
    GetUrlEndpointDataGetUrlEndpointParsers root,
  ) => root.range;

  static GetUrlEndpointDataGetUrlEndpointParsers _setRange(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    GetUrlEndpointDataGetUrlEndpointParsersRange? value,
  ) => root.copyWith(range: value);

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions?
  _getCleaningOptions(GetUrlEndpointDataGetUrlEndpointParsers root) =>
      root.cleaningOptions;

  static GetUrlEndpointDataGetUrlEndpointParsers _setCleaningOptions(
    GetUrlEndpointDataGetUrlEndpointParsers root,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions? value,
  ) => root.copyWith(cleaningOptions: value);
}

/// Typed field descriptors over [GetUrlEndpointDataGetUrlEndpointParsersRange] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetUrlEndpointDataGetUrlEndpointParsersRangeFields.all`.
abstract final class GetUrlEndpointDataGetUrlEndpointParsersRangeFields {
  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointParsersRange, int>
  start = ZorphyField<GetUrlEndpointDataGetUrlEndpointParsersRange, int>(
    name: 'start',
    jsonKey: 'start',
    pointer: GetUrlEndpointDataGetUrlEndpointParsersRange.startPointer,
    get: _getStart,
    set: _setStart,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointParsersRange, int?>
  end = ZorphyField<GetUrlEndpointDataGetUrlEndpointParsersRange, int?>(
    name: 'end',
    jsonKey: 'end',
    pointer: GetUrlEndpointDataGetUrlEndpointParsersRange.endPointer,
    get: _getEnd,
    set: _setEnd,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointParsersRange, int?>
  limit = ZorphyField<GetUrlEndpointDataGetUrlEndpointParsersRange, int?>(
    name: 'limit',
    jsonKey: 'limit',
    pointer: GetUrlEndpointDataGetUrlEndpointParsersRange.limitPointer,
    get: _getLimit,
    set: _setLimit,
  );

  static final List<
    ZorphyField<GetUrlEndpointDataGetUrlEndpointParsersRange, Object?>
  >
  all = List.unmodifiable([start.asObject, end.asObject, limit.asObject]);

  static int _getStart(GetUrlEndpointDataGetUrlEndpointParsersRange root) =>
      root.start;

  static GetUrlEndpointDataGetUrlEndpointParsersRange _setStart(
    GetUrlEndpointDataGetUrlEndpointParsersRange root,
    int value,
  ) => root.copyWith(start: value);

  static int? _getEnd(GetUrlEndpointDataGetUrlEndpointParsersRange root) =>
      root.end;

  static GetUrlEndpointDataGetUrlEndpointParsersRange _setEnd(
    GetUrlEndpointDataGetUrlEndpointParsersRange root,
    int? value,
  ) => root.copyWith(end: value);

  static int? _getLimit(GetUrlEndpointDataGetUrlEndpointParsersRange root) =>
      root.limit;

  static GetUrlEndpointDataGetUrlEndpointParsersRange _setLimit(
    GetUrlEndpointDataGetUrlEndpointParsersRange root,
    int? value,
  ) => root.copyWith(limit: value);
}

/// Typed field descriptors over [GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsFields.all`.
abstract final class GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsFields {
  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
    CleanerType?
  >
  type =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        CleanerType?
      >(
        name: 'type',
        jsonKey: 'type',
        pointer:
            GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
    double?
  >
  divideBy =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        double?
      >(
        name: 'divideBy',
        jsonKey: 'divideBy',
        pointer: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .divideByPointer,
        get: _getDivideBy,
        set: _setDivideBy,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
    double?
  >
  multiplyBy =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        double?
      >(
        name: 'multiplyBy',
        jsonKey: 'multiplyBy',
        pointer: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .multiplyByPointer,
        get: _getMultiplyBy,
        set: _setMultiplyBy,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
    bool?
  >
  rejectZero =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        bool?
      >(
        name: 'rejectZero',
        jsonKey: 'rejectZero',
        pointer: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .rejectZeroPointer,
        get: _getRejectZero,
        set: _setRejectZero,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
    String?
  >
  rejectPrefix =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        String?
      >(
        name: 'rejectPrefix',
        jsonKey: 'rejectPrefix',
        pointer: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .rejectPrefixPointer,
        get: _getRejectPrefix,
        set: _setRejectPrefix,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
    String?
  >
  rejectContains =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        String?
      >(
        name: 'rejectContains',
        jsonKey: 'rejectContains',
        pointer: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .rejectContainsPointer,
        get: _getRejectContains,
        set: _setRejectContains,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
    bool?
  >
  mapKeyValue =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        bool?
      >(
        name: 'mapKeyValue',
        jsonKey: 'mapKeyValue',
        pointer: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .mapKeyValuePointer,
        get: _getMapKeyValue,
        set: _setMapKeyValue,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
    List<String>?
  >
  extractFields =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        List<String>?
      >(
        name: 'extractFields',
        jsonKey: 'extractFields',
        pointer: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .extractFieldsPointer,
        get: _getExtractFields,
        set: _setExtractFields,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
    String?
  >
  mapKeyField =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        String?
      >(
        name: 'mapKeyField',
        jsonKey: 'mapKeyField',
        pointer: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .mapKeyFieldPointer,
        get: _getMapKeyField,
        set: _setMapKeyField,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
    String?
  >
  mapValueField =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        String?
      >(
        name: 'mapValueField',
        jsonKey: 'mapValueField',
        pointer: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .mapValueFieldPointer,
        get: _getMapValueField,
        set: _setMapValueField,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
    String?
  >
  matchUrlParam =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        String?
      >(
        name: 'matchUrlParam',
        jsonKey: 'matchUrlParam',
        pointer: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .matchUrlParamPointer,
        get: _getMatchUrlParam,
        set: _setMatchUrlParam,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
    bool?
  >
  multiple =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        bool?
      >(
        name: 'multiple',
        jsonKey: 'multiple',
        pointer: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .multiplePointer,
        get: _getMultiple,
        set: _setMultiple,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
    int?
  >
  nth =
      ZorphyField<GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions, int?>(
        name: 'nth',
        jsonKey: 'nth',
        pointer:
            GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.nthPointer,
        get: _getNth,
        set: _setNth,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
    String?
  >
  cleanerName =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        String?
      >(
        name: 'cleanerName',
        jsonKey: 'cleanerName',
        pointer: GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
            .cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static final List<
    ZorphyField<GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions, Object?>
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
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.type;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions _setType(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    CleanerType? value,
  ) => root.copyWith(type: value);

  static double? _getDivideBy(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.divideBy;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions _setDivideBy(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    double? value,
  ) => root.copyWith(divideBy: value);

  static double? _getMultiplyBy(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.multiplyBy;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions _setMultiplyBy(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    double? value,
  ) => root.copyWith(multiplyBy: value);

  static bool? _getRejectZero(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.rejectZero;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions _setRejectZero(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    bool? value,
  ) => root.copyWith(rejectZero: value);

  static String? _getRejectPrefix(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.rejectPrefix;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
  _setRejectPrefix(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(rejectPrefix: value);

  static String? _getRejectContains(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.rejectContains;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
  _setRejectContains(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(rejectContains: value);

  static bool? _getMapKeyValue(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.mapKeyValue;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions _setMapKeyValue(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    bool? value,
  ) => root.copyWith(mapKeyValue: value);

  static List<String>? _getExtractFields(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.extractFields;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
  _setExtractFields(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    List<String>? value,
  ) => root.copyWith(extractFields: value);

  static String? _getMapKeyField(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.mapKeyField;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions _setMapKeyField(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(mapKeyField: value);

  static String? _getMapValueField(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.mapValueField;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
  _setMapValueField(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(mapValueField: value);

  static String? _getMatchUrlParam(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.matchUrlParam;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
  _setMatchUrlParam(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(matchUrlParam: value);

  static bool? _getMultiple(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.multiple;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions _setMultiple(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    bool? value,
  ) => root.copyWith(multiple: value);

  static int? _getNth(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.nth;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions _setNth(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    int? value,
  ) => root.copyWith(nth: value);

  static String? _getCleanerName(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
  ) => root.cleanerName;

  static GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions _setCleanerName(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(cleanerName: value);
}

/// Typed field descriptors over [GetUrlEndpointDataGetUrlEndpointTemplate] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetUrlEndpointDataGetUrlEndpointTemplateFields.all`.
abstract final class GetUrlEndpointDataGetUrlEndpointTemplateFields {
  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointTemplate, String>
  id = ZorphyField<GetUrlEndpointDataGetUrlEndpointTemplate, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetUrlEndpointDataGetUrlEndpointTemplate.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointTemplate, String>
  type = ZorphyField<GetUrlEndpointDataGetUrlEndpointTemplate, String>(
    name: 'type',
    jsonKey: 'type',
    pointer: GetUrlEndpointDataGetUrlEndpointTemplate.typePointer,
    get: _getType,
    set: _setType,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointTemplate, String?>
  skuRegex = ZorphyField<GetUrlEndpointDataGetUrlEndpointTemplate, String?>(
    name: 'skuRegex',
    jsonKey: 'skuRegex',
    pointer: GetUrlEndpointDataGetUrlEndpointTemplate.skuRegexPointer,
    get: _getSkuRegex,
    set: _setSkuRegex,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointTemplate, String?>
  slugRegex = ZorphyField<GetUrlEndpointDataGetUrlEndpointTemplate, String?>(
    name: 'slugRegex',
    jsonKey: 'slugRegex',
    pointer: GetUrlEndpointDataGetUrlEndpointTemplate.slugRegexPointer,
    get: _getSlugRegex,
    set: _setSlugRegex,
  );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointTemplate, String?>
  productIdRegex =
      ZorphyField<GetUrlEndpointDataGetUrlEndpointTemplate, String?>(
        name: 'productIdRegex',
        jsonKey: 'productIdRegex',
        pointer: GetUrlEndpointDataGetUrlEndpointTemplate.productIdRegexPointer,
        get: _getProductIdRegex,
        set: _setProductIdRegex,
      );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointTemplate, String?>
  identifierRegex =
      ZorphyField<GetUrlEndpointDataGetUrlEndpointTemplate, String?>(
        name: 'identifierRegex',
        jsonKey: 'identifierRegex',
        pointer:
            GetUrlEndpointDataGetUrlEndpointTemplate.identifierRegexPointer,
        get: _getIdentifierRegex,
        set: _setIdentifierRegex,
      );

  static const ZorphyField<GetUrlEndpointDataGetUrlEndpointTemplate, String?>
  categorySlugRegex =
      ZorphyField<GetUrlEndpointDataGetUrlEndpointTemplate, String?>(
        name: 'categorySlugRegex',
        jsonKey: 'categorySlugRegex',
        pointer:
            GetUrlEndpointDataGetUrlEndpointTemplate.categorySlugRegexPointer,
        get: _getCategorySlugRegex,
        set: _setCategorySlugRegex,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointTemplate,
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig?
  >
  channelConfig =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpointTemplate,
        GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig?
      >(
        name: 'channelConfig',
        jsonKey: 'channelConfig',
        pointer: GetUrlEndpointDataGetUrlEndpointTemplate.channelConfigPointer,
        get: _getChannelConfig,
        set: _setChannelConfig,
      );

  static final List<
    ZorphyField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>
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

  static String _getId(GetUrlEndpointDataGetUrlEndpointTemplate root) =>
      root.id;

  static GetUrlEndpointDataGetUrlEndpointTemplate _setId(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
    String value,
  ) => root.copyWith(id: value);

  static String _getType(GetUrlEndpointDataGetUrlEndpointTemplate root) =>
      root.type;

  static GetUrlEndpointDataGetUrlEndpointTemplate _setType(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
    String value,
  ) => root.copyWith(type: value);

  static String? _getSkuRegex(GetUrlEndpointDataGetUrlEndpointTemplate root) =>
      root.skuRegex;

  static GetUrlEndpointDataGetUrlEndpointTemplate _setSkuRegex(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(skuRegex: value);

  static String? _getSlugRegex(GetUrlEndpointDataGetUrlEndpointTemplate root) =>
      root.slugRegex;

  static GetUrlEndpointDataGetUrlEndpointTemplate _setSlugRegex(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(slugRegex: value);

  static String? _getProductIdRegex(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
  ) => root.productIdRegex;

  static GetUrlEndpointDataGetUrlEndpointTemplate _setProductIdRegex(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(productIdRegex: value);

  static String? _getIdentifierRegex(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
  ) => root.identifierRegex;

  static GetUrlEndpointDataGetUrlEndpointTemplate _setIdentifierRegex(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(identifierRegex: value);

  static String? _getCategorySlugRegex(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
  ) => root.categorySlugRegex;

  static GetUrlEndpointDataGetUrlEndpointTemplate _setCategorySlugRegex(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
    String? value,
  ) => root.copyWith(categorySlugRegex: value);

  static GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig?
  _getChannelConfig(GetUrlEndpointDataGetUrlEndpointTemplate root) =>
      root.channelConfig;

  static GetUrlEndpointDataGetUrlEndpointTemplate _setChannelConfig(
    GetUrlEndpointDataGetUrlEndpointTemplate root,
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig? value,
  ) => root.copyWith(channelConfig: value);
}

/// Typed field descriptors over [GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigFields.all`.
abstract final class GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigFields {
  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
    String
  >
  id =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer:
            GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
    String
  >
  website =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
        String
      >(
        name: 'website',
        jsonKey: 'website',
        pointer: GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig
            .websitePointer,
        get: _getWebsite,
        set: _setWebsite,
      );

  static const ZorphyField<
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
    String?
  >
  displayName =
      ZorphyField<
        GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
        String?
      >(
        name: 'displayName',
        jsonKey: 'displayName',
        pointer: GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig
            .displayNamePointer,
        get: _getDisplayName,
        set: _setDisplayName,
      );

  static final List<
    ZorphyField<GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig, Object?>
  >
  all = List.unmodifiable([
    id.asObject,
    website.asObject,
    displayName.asObject,
  ]);

  static String _getId(
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig root,
  ) => root.id;

  static GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig _setId(
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig root,
    String value,
  ) => root.copyWith(id: value);

  static String _getWebsite(
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig root,
  ) => root.website;

  static GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig _setWebsite(
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig root,
    String value,
  ) => root.copyWith(website: value);

  static String? _getDisplayName(
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig root,
  ) => root.displayName;

  static GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig _setDisplayName(
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig root,
    String? value,
  ) => root.copyWith(displayName: value);
}

/// The reflection-free value descriptor for [GetUrlEndpointVariables] (arrrrny/zorphy#1167).
final class _GetUrlEndpointVariablesDescriptor
    implements ZorphyValueDescriptor<GetUrlEndpointVariables> {
  const _GetUrlEndpointVariablesDescriptor._();

  static final List<ZorphyDescriptorField<GetUrlEndpointVariables, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetUrlEndpointVariables, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetUrlEndpointVariables.idPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetUrlEndpointVariables.idPointer,
  ];

  String get typeName {
    return 'GetUrlEndpointVariables';
  }

  List<ZorphyDescriptorField<GetUrlEndpointVariables, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetUrlEndpointVariables, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(GetUrlEndpointVariables entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetUrlEndpointVariables> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetUrlEndpointVariables.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetUrlEndpointVariables, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetUrlEndpointVariables, Object?>?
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

/// The reflection-free value descriptor for [GetUrlEndpointData] (arrrrny/zorphy#1167).
final class _GetUrlEndpointDataDescriptor
    implements ZorphyValueDescriptor<GetUrlEndpointData> {
  const _GetUrlEndpointDataDescriptor._();

  static final List<ZorphyDescriptorField<GetUrlEndpointData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'id',
      (entity) =>
          entity.getUrlEndpoint != null ? entity.getUrlEndpoint!.id : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                id: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'name',
      (entity) =>
          entity.getUrlEndpoint != null ? entity.getUrlEndpoint!.name : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                name: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'urlPattern',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.urlPattern
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                urlPattern: value as String,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'pathPatterns',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.pathPatterns
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                pathPatterns: value as List<String>?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'version',
      (entity) =>
          entity.getUrlEndpoint != null ? entity.getUrlEndpoint!.version : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                version: value as int,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'channel',
      (entity) =>
          entity.getUrlEndpoint != null ? entity.getUrlEndpoint!.channel : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                channel: value as UrlChannel?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'priority',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.priority
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                priority: value as int,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'patternType',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.patternType
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                patternType: value as UrlPatternType,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'spaceEncoding',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.spaceEncoding
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                spaceEncoding: value as SpaceEncoding,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'parameterMappings',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.parameterMappings
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                parameterMappings: value,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'additionalParams',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.additionalParams
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                additionalParams: value,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'queryFormat',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.queryFormat
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                queryFormat: value as String?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'maxQueryLength',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.maxQueryLength
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                maxQueryLength: value as int?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'isParsedOnClient',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.isParsedOnClient
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                isParsedOnClient: value as bool,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'requiresHtml',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.requiresHtml
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                requiresHtml: value as bool,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'pageType',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.pageType
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                pageType: value as String?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'useSparkUrlForParsing',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.useSparkUrlForParsing
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                useSparkUrlForParsing: value as bool,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'forceRefresh',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.forceRefresh
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                forceRefresh: value as bool,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'clientType',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.clientType
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                clientType: value as HttpClientType?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'userAgent',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.userAgent
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                userAgent: value as UserAgentType?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'globalSlots',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.globalSlots
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                globalSlots: value,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'body',
      (entity) =>
          entity.getUrlEndpoint != null ? entity.getUrlEndpoint!.body : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(body: value),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'headers',
      (entity) =>
          entity.getUrlEndpoint != null ? entity.getUrlEndpoint!.headers : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(headers: value),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'cookies',
      (entity) =>
          entity.getUrlEndpoint != null ? entity.getUrlEndpoint!.cookies : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(cookies: value),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'requestType',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.requestType
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                requestType: value as RequestType?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'responseType',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.responseType
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                responseType: value as HttpResponseType?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'timeout',
      (entity) =>
          entity.getUrlEndpoint != null ? entity.getUrlEndpoint!.timeout : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                timeout: value as int?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'payloadType',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.payloadType
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                payloadType: value as HttpPayload?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'cleanerName',
      (entity) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.urlCleaner != null
          ? entity.getUrlEndpoint!.urlCleaner!.cleanerName
          : null,
      (entity, value) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.urlCleaner != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                urlCleaner: entity.getUrlEndpoint!.urlCleaner!.copyWith(
                  cleanerName: value as String?,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'whitelistParams',
      (entity) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.urlCleaner != null
          ? entity.getUrlEndpoint!.urlCleaner!.whitelistParams
          : null,
      (entity, value) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.urlCleaner != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                urlCleaner: entity.getUrlEndpoint!.urlCleaner!.copyWith(
                  whitelistParams: value as List<String>?,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'blacklistParams',
      (entity) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.urlCleaner != null
          ? entity.getUrlEndpoint!.urlCleaner!.blacklistParams
          : null,
      (entity, value) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.urlCleaner != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                urlCleaner: entity.getUrlEndpoint!.urlCleaner!.copyWith(
                  blacklistParams: value as List<String>?,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'appendParams',
      (entity) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.urlCleaner != null
          ? entity.getUrlEndpoint!.urlCleaner!.appendParams
          : null,
      (entity, value) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.urlCleaner != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                urlCleaner: entity.getUrlEndpoint!.urlCleaner!.copyWith(
                  appendParams: value,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'countryCode',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.countryCode
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                countryCode: value as String?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'channelSlug',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.channelSlug
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                channelSlug: value as String?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'channels',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.channels
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                channels:
                    value as List<GetUrlEndpointDataGetUrlEndpointChannels>,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'parsers',
      (entity) =>
          entity.getUrlEndpoint != null ? entity.getUrlEndpoint!.parsers : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                parsers:
                    value as List<GetUrlEndpointDataGetUrlEndpointParsers>?,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'id',
      (entity) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null
          ? entity.getUrlEndpoint!.template!.id
          : null,
      (entity, value) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                template: entity.getUrlEndpoint!.template!.copyWith(
                  id: value as String,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'type',
      (entity) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null
          ? entity.getUrlEndpoint!.template!.type
          : null,
      (entity, value) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                template: entity.getUrlEndpoint!.template!.copyWith(
                  type: value as String,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'skuRegex',
      (entity) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null
          ? entity.getUrlEndpoint!.template!.skuRegex
          : null,
      (entity, value) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                template: entity.getUrlEndpoint!.template!.copyWith(
                  skuRegex: value as String?,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'slugRegex',
      (entity) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null
          ? entity.getUrlEndpoint!.template!.slugRegex
          : null,
      (entity, value) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                template: entity.getUrlEndpoint!.template!.copyWith(
                  slugRegex: value as String?,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'productIdRegex',
      (entity) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null
          ? entity.getUrlEndpoint!.template!.productIdRegex
          : null,
      (entity, value) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                template: entity.getUrlEndpoint!.template!.copyWith(
                  productIdRegex: value as String?,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'identifierRegex',
      (entity) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null
          ? entity.getUrlEndpoint!.template!.identifierRegex
          : null,
      (entity, value) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                template: entity.getUrlEndpoint!.template!.copyWith(
                  identifierRegex: value as String?,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'categorySlugRegex',
      (entity) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null
          ? entity.getUrlEndpoint!.template!.categorySlugRegex
          : null,
      (entity, value) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                template: entity.getUrlEndpoint!.template!.copyWith(
                  categorySlugRegex: value as String?,
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'id',
      (entity) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null &&
              entity.getUrlEndpoint!.template!.channelConfig != null
          ? entity.getUrlEndpoint!.template!.channelConfig!.id
          : null,
      (entity, value) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null &&
              entity.getUrlEndpoint!.template!.channelConfig != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                template: entity.getUrlEndpoint!.template!.copyWith(
                  channelConfig: entity.getUrlEndpoint!.template!.channelConfig!
                      .copyWith(id: value as String),
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'website',
      (entity) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null &&
              entity.getUrlEndpoint!.template!.channelConfig != null
          ? entity.getUrlEndpoint!.template!.channelConfig!.website
          : null,
      (entity, value) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null &&
              entity.getUrlEndpoint!.template!.channelConfig != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                template: entity.getUrlEndpoint!.template!.copyWith(
                  channelConfig: entity.getUrlEndpoint!.template!.channelConfig!
                      .copyWith(website: value as String),
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'displayName',
      (entity) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null &&
              entity.getUrlEndpoint!.template!.channelConfig != null
          ? entity.getUrlEndpoint!.template!.channelConfig!.displayName
          : null,
      (entity, value) =>
          entity.getUrlEndpoint != null &&
              entity.getUrlEndpoint!.template != null &&
              entity.getUrlEndpoint!.template!.channelConfig != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                template: entity.getUrlEndpoint!.template!.copyWith(
                  channelConfig: entity.getUrlEndpoint!.template!.channelConfig!
                      .copyWith(displayName: value as String?),
                ),
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'createdAt',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.createdAt
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                createdAt: value as DateTime,
              ),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointData, Object?>(
      'updatedAt',
      (entity) => entity.getUrlEndpoint != null
          ? entity.getUrlEndpoint!.updatedAt
          : null,
      (entity, value) => entity.getUrlEndpoint != null
          ? entity.copyWith(
              getUrlEndpoint: entity.getUrlEndpoint!.copyWith(
                updatedAt: value as DateTime,
              ),
            )
          : entity,
    )),
  ];

  static final List<String> _descriptorPointers = [
    '/getUrlEndpoint/id',
    '/getUrlEndpoint/name',
    '/getUrlEndpoint/urlPattern',
    '/getUrlEndpoint/pathPatterns',
    '/getUrlEndpoint/version',
    '/getUrlEndpoint/channel',
    '/getUrlEndpoint/priority',
    '/getUrlEndpoint/patternType',
    '/getUrlEndpoint/spaceEncoding',
    '/getUrlEndpoint/parameterMappings',
    '/getUrlEndpoint/additionalParams',
    '/getUrlEndpoint/queryFormat',
    '/getUrlEndpoint/maxQueryLength',
    '/getUrlEndpoint/isParsedOnClient',
    '/getUrlEndpoint/requiresHtml',
    '/getUrlEndpoint/pageType',
    '/getUrlEndpoint/useSparkUrlForParsing',
    '/getUrlEndpoint/forceRefresh',
    '/getUrlEndpoint/clientType',
    '/getUrlEndpoint/userAgent',
    '/getUrlEndpoint/globalSlots',
    '/getUrlEndpoint/body',
    '/getUrlEndpoint/headers',
    '/getUrlEndpoint/cookies',
    '/getUrlEndpoint/requestType',
    '/getUrlEndpoint/responseType',
    '/getUrlEndpoint/timeout',
    '/getUrlEndpoint/payloadType',
    '/getUrlEndpoint/urlCleaner/cleanerName',
    '/getUrlEndpoint/urlCleaner/whitelistParams',
    '/getUrlEndpoint/urlCleaner/blacklistParams',
    '/getUrlEndpoint/urlCleaner/appendParams',
    '/getUrlEndpoint/countryCode',
    '/getUrlEndpoint/channelSlug',
    '/getUrlEndpoint/channels',
    '/getUrlEndpoint/parsers',
    '/getUrlEndpoint/template/id',
    '/getUrlEndpoint/template/type',
    '/getUrlEndpoint/template/skuRegex',
    '/getUrlEndpoint/template/slugRegex',
    '/getUrlEndpoint/template/productIdRegex',
    '/getUrlEndpoint/template/identifierRegex',
    '/getUrlEndpoint/template/categorySlugRegex',
    '/getUrlEndpoint/template/channelConfig/id',
    '/getUrlEndpoint/template/channelConfig/website',
    '/getUrlEndpoint/template/channelConfig/displayName',
    '/getUrlEndpoint/createdAt',
    '/getUrlEndpoint/updatedAt',
  ];

  static final List<String> _descriptorWirePointers = [
    '/getUrlEndpoint/id',
    '/getUrlEndpoint/name',
    '/getUrlEndpoint/urlPattern',
    '/getUrlEndpoint/pathPatterns',
    '/getUrlEndpoint/version',
    '/getUrlEndpoint/channel',
    '/getUrlEndpoint/priority',
    '/getUrlEndpoint/patternType',
    '/getUrlEndpoint/spaceEncoding',
    '/getUrlEndpoint/parameterMappings',
    '/getUrlEndpoint/additionalParams',
    '/getUrlEndpoint/queryFormat',
    '/getUrlEndpoint/maxQueryLength',
    '/getUrlEndpoint/isParsedOnClient',
    '/getUrlEndpoint/requiresHtml',
    '/getUrlEndpoint/pageType',
    '/getUrlEndpoint/useSparkUrlForParsing',
    '/getUrlEndpoint/forceRefresh',
    '/getUrlEndpoint/clientType',
    '/getUrlEndpoint/userAgent',
    '/getUrlEndpoint/globalSlots',
    '/getUrlEndpoint/body',
    '/getUrlEndpoint/headers',
    '/getUrlEndpoint/cookies',
    '/getUrlEndpoint/requestType',
    '/getUrlEndpoint/responseType',
    '/getUrlEndpoint/timeout',
    '/getUrlEndpoint/payloadType',
    '/getUrlEndpoint/urlCleaner/cleanerName',
    '/getUrlEndpoint/urlCleaner/whitelistParams',
    '/getUrlEndpoint/urlCleaner/blacklistParams',
    '/getUrlEndpoint/urlCleaner/appendParams',
    '/getUrlEndpoint/countryCode',
    '/getUrlEndpoint/channelSlug',
    '/getUrlEndpoint/channels',
    '/getUrlEndpoint/parsers',
    '/getUrlEndpoint/template/id',
    '/getUrlEndpoint/template/type',
    '/getUrlEndpoint/template/skuRegex',
    '/getUrlEndpoint/template/slugRegex',
    '/getUrlEndpoint/template/productIdRegex',
    '/getUrlEndpoint/template/identifierRegex',
    '/getUrlEndpoint/template/categorySlugRegex',
    '/getUrlEndpoint/template/channelConfig/id',
    '/getUrlEndpoint/template/channelConfig/website',
    '/getUrlEndpoint/template/channelConfig/displayName',
    '/getUrlEndpoint/createdAt',
    '/getUrlEndpoint/updatedAt',
  ];

  String get typeName {
    return 'GetUrlEndpointData';
  }

  List<ZorphyDescriptorField<GetUrlEndpointData, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetUrlEndpointData, Object?>(
        'getUrlEndpoint',
        (entity) => entity.getUrlEndpoint,
        (entity, value) => entity.copyWith(
          getUrlEndpoint: value as GetUrlEndpointDataGetUrlEndpoint?,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetUrlEndpointData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetUrlEndpointData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetUrlEndpointData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetUrlEndpointData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetUrlEndpointData, Object?>?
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

/// The reflection-free value descriptor for [GetUrlEndpointDataGetUrlEndpoint] (arrrrny/zorphy#1167).
final class _GetUrlEndpointDataGetUrlEndpointDescriptor
    implements ZorphyValueDescriptor<GetUrlEndpointDataGetUrlEndpoint> {
  const _GetUrlEndpointDataGetUrlEndpointDescriptor._();

  static final List<
    ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'urlPattern',
      (entity) => entity.urlPattern,
      (entity, value) => entity.copyWith(urlPattern: value as String),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'pathPatterns',
      (entity) => entity.pathPatterns,
      (entity, value) => entity.copyWith(pathPatterns: value as List<String>?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'version',
      (entity) => entity.version,
      (entity, value) => entity.copyWith(version: value as int),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'channel',
      (entity) => entity.channel,
      (entity, value) => entity.copyWith(channel: value as UrlChannel?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'priority',
      (entity) => entity.priority,
      (entity, value) => entity.copyWith(priority: value as int),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'patternType',
      (entity) => entity.patternType,
      (entity, value) => entity.copyWith(patternType: value as UrlPatternType),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'spaceEncoding',
      (entity) => entity.spaceEncoding,
      (entity, value) => entity.copyWith(spaceEncoding: value as SpaceEncoding),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'parameterMappings',
      (entity) => entity.parameterMappings,
      (entity, value) => entity.copyWith(parameterMappings: value),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'additionalParams',
      (entity) => entity.additionalParams,
      (entity, value) => entity.copyWith(additionalParams: value),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'queryFormat',
      (entity) => entity.queryFormat,
      (entity, value) => entity.copyWith(queryFormat: value as String?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'maxQueryLength',
      (entity) => entity.maxQueryLength,
      (entity, value) => entity.copyWith(maxQueryLength: value as int?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'isParsedOnClient',
      (entity) => entity.isParsedOnClient,
      (entity, value) => entity.copyWith(isParsedOnClient: value as bool),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'requiresHtml',
      (entity) => entity.requiresHtml,
      (entity, value) => entity.copyWith(requiresHtml: value as bool),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'pageType',
      (entity) => entity.pageType,
      (entity, value) => entity.copyWith(pageType: value as String?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'useSparkUrlForParsing',
      (entity) => entity.useSparkUrlForParsing,
      (entity, value) => entity.copyWith(useSparkUrlForParsing: value as bool),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'forceRefresh',
      (entity) => entity.forceRefresh,
      (entity, value) => entity.copyWith(forceRefresh: value as bool),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'clientType',
      (entity) => entity.clientType,
      (entity, value) => entity.copyWith(clientType: value as HttpClientType?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'userAgent',
      (entity) => entity.userAgent,
      (entity, value) => entity.copyWith(userAgent: value as UserAgentType?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'globalSlots',
      (entity) => entity.globalSlots,
      (entity, value) => entity.copyWith(globalSlots: value),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'body',
      (entity) => entity.body,
      (entity, value) => entity.copyWith(body: value),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'headers',
      (entity) => entity.headers,
      (entity, value) => entity.copyWith(headers: value),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'cookies',
      (entity) => entity.cookies,
      (entity, value) => entity.copyWith(cookies: value),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'requestType',
      (entity) => entity.requestType,
      (entity, value) => entity.copyWith(requestType: value as RequestType?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'responseType',
      (entity) => entity.responseType,
      (entity, value) =>
          entity.copyWith(responseType: value as HttpResponseType?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'timeout',
      (entity) => entity.timeout,
      (entity, value) => entity.copyWith(timeout: value as int?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'payloadType',
      (entity) => entity.payloadType,
      (entity, value) => entity.copyWith(payloadType: value as HttpPayload?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'appendParams',
      (entity) =>
          entity.urlCleaner != null ? entity.urlCleaner!.appendParams : null,
      (entity, value) => entity.urlCleaner != null
          ? entity.copyWith(
              urlCleaner: entity.urlCleaner!.copyWith(appendParams: value),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'countryCode',
      (entity) => entity.countryCode,
      (entity, value) => entity.copyWith(countryCode: value as String?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'channelSlug',
      (entity) => entity.channelSlug,
      (entity, value) => entity.copyWith(channelSlug: value as String?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'channels',
      (entity) => entity.channels,
      (entity, value) => entity.copyWith(
        channels: value as List<GetUrlEndpointDataGetUrlEndpointChannels>,
      ),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'parsers',
      (entity) => entity.parsers,
      (entity, value) => entity.copyWith(
        parsers: value as List<GetUrlEndpointDataGetUrlEndpointParsers>?,
      ),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'id',
      (entity) => entity.template != null ? entity.template!.id : null,
      (entity, value) => entity.template != null
          ? entity.copyWith(
              template: entity.template!.copyWith(id: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'type',
      (entity) => entity.template != null ? entity.template!.type : null,
      (entity, value) => entity.template != null
          ? entity.copyWith(
              template: entity.template!.copyWith(type: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'skuRegex',
      (entity) => entity.template != null ? entity.template!.skuRegex : null,
      (entity, value) => entity.template != null
          ? entity.copyWith(
              template: entity.template!.copyWith(skuRegex: value as String?),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'slugRegex',
      (entity) => entity.template != null ? entity.template!.slugRegex : null,
      (entity, value) => entity.template != null
          ? entity.copyWith(
              template: entity.template!.copyWith(slugRegex: value as String?),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetUrlEndpointDataGetUrlEndpoint.idPointer,
    GetUrlEndpointDataGetUrlEndpoint.namePointer,
    GetUrlEndpointDataGetUrlEndpoint.urlPatternPointer,
    GetUrlEndpointDataGetUrlEndpoint.pathPatternsPointer,
    GetUrlEndpointDataGetUrlEndpoint.versionPointer,
    GetUrlEndpointDataGetUrlEndpoint.channelPointer,
    GetUrlEndpointDataGetUrlEndpoint.priorityPointer,
    GetUrlEndpointDataGetUrlEndpoint.patternTypePointer,
    GetUrlEndpointDataGetUrlEndpoint.spaceEncodingPointer,
    GetUrlEndpointDataGetUrlEndpoint.parameterMappingsPointer,
    GetUrlEndpointDataGetUrlEndpoint.additionalParamsPointer,
    GetUrlEndpointDataGetUrlEndpoint.queryFormatPointer,
    GetUrlEndpointDataGetUrlEndpoint.maxQueryLengthPointer,
    GetUrlEndpointDataGetUrlEndpoint.isParsedOnClientPointer,
    GetUrlEndpointDataGetUrlEndpoint.requiresHtmlPointer,
    GetUrlEndpointDataGetUrlEndpoint.pageTypePointer,
    GetUrlEndpointDataGetUrlEndpoint.useSparkUrlForParsingPointer,
    GetUrlEndpointDataGetUrlEndpoint.forceRefreshPointer,
    GetUrlEndpointDataGetUrlEndpoint.clientTypePointer,
    GetUrlEndpointDataGetUrlEndpoint.userAgentPointer,
    GetUrlEndpointDataGetUrlEndpoint.globalSlotsPointer,
    GetUrlEndpointDataGetUrlEndpoint.bodyPointer,
    GetUrlEndpointDataGetUrlEndpoint.headersPointer,
    GetUrlEndpointDataGetUrlEndpoint.cookiesPointer,
    GetUrlEndpointDataGetUrlEndpoint.requestTypePointer,
    GetUrlEndpointDataGetUrlEndpoint.responseTypePointer,
    GetUrlEndpointDataGetUrlEndpoint.timeoutPointer,
    GetUrlEndpointDataGetUrlEndpoint.payloadTypePointer,
    '/urlCleaner/cleanerName',
    '/urlCleaner/whitelistParams',
    '/urlCleaner/blacklistParams',
    '/urlCleaner/appendParams',
    GetUrlEndpointDataGetUrlEndpoint.countryCodePointer,
    GetUrlEndpointDataGetUrlEndpoint.channelSlugPointer,
    GetUrlEndpointDataGetUrlEndpoint.channelsPointer,
    GetUrlEndpointDataGetUrlEndpoint.parsersPointer,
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
    GetUrlEndpointDataGetUrlEndpoint.createdAtPointer,
    GetUrlEndpointDataGetUrlEndpoint.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetUrlEndpointDataGetUrlEndpoint.idPointer,
    GetUrlEndpointDataGetUrlEndpoint.namePointer,
    GetUrlEndpointDataGetUrlEndpoint.urlPatternPointer,
    GetUrlEndpointDataGetUrlEndpoint.pathPatternsPointer,
    GetUrlEndpointDataGetUrlEndpoint.versionPointer,
    GetUrlEndpointDataGetUrlEndpoint.channelPointer,
    GetUrlEndpointDataGetUrlEndpoint.priorityPointer,
    GetUrlEndpointDataGetUrlEndpoint.patternTypePointer,
    GetUrlEndpointDataGetUrlEndpoint.spaceEncodingPointer,
    GetUrlEndpointDataGetUrlEndpoint.parameterMappingsPointer,
    GetUrlEndpointDataGetUrlEndpoint.additionalParamsPointer,
    GetUrlEndpointDataGetUrlEndpoint.queryFormatPointer,
    GetUrlEndpointDataGetUrlEndpoint.maxQueryLengthPointer,
    GetUrlEndpointDataGetUrlEndpoint.isParsedOnClientPointer,
    GetUrlEndpointDataGetUrlEndpoint.requiresHtmlPointer,
    GetUrlEndpointDataGetUrlEndpoint.pageTypePointer,
    GetUrlEndpointDataGetUrlEndpoint.useSparkUrlForParsingPointer,
    GetUrlEndpointDataGetUrlEndpoint.forceRefreshPointer,
    GetUrlEndpointDataGetUrlEndpoint.clientTypePointer,
    GetUrlEndpointDataGetUrlEndpoint.userAgentPointer,
    GetUrlEndpointDataGetUrlEndpoint.globalSlotsPointer,
    GetUrlEndpointDataGetUrlEndpoint.bodyPointer,
    GetUrlEndpointDataGetUrlEndpoint.headersPointer,
    GetUrlEndpointDataGetUrlEndpoint.cookiesPointer,
    GetUrlEndpointDataGetUrlEndpoint.requestTypePointer,
    GetUrlEndpointDataGetUrlEndpoint.responseTypePointer,
    GetUrlEndpointDataGetUrlEndpoint.timeoutPointer,
    GetUrlEndpointDataGetUrlEndpoint.payloadTypePointer,
    '/urlCleaner/cleanerName',
    '/urlCleaner/whitelistParams',
    '/urlCleaner/blacklistParams',
    '/urlCleaner/appendParams',
    GetUrlEndpointDataGetUrlEndpoint.countryCodePointer,
    GetUrlEndpointDataGetUrlEndpoint.channelSlugPointer,
    GetUrlEndpointDataGetUrlEndpoint.channelsPointer,
    GetUrlEndpointDataGetUrlEndpoint.parsersPointer,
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
    GetUrlEndpointDataGetUrlEndpoint.createdAtPointer,
    GetUrlEndpointDataGetUrlEndpoint.updatedAtPointer,
  ];

  String get typeName {
    return 'GetUrlEndpointDataGetUrlEndpoint';
  }

  List<ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'urlPattern',
        (entity) => entity.urlPattern,
        (entity, value) => entity.copyWith(urlPattern: value as String),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'pathPatterns',
        (entity) => entity.pathPatterns,
        (entity, value) =>
            entity.copyWith(pathPatterns: value as List<String>?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'version',
        (entity) => entity.version,
        (entity, value) => entity.copyWith(version: value as int),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'channel',
        (entity) => entity.channel,
        (entity, value) => entity.copyWith(channel: value as UrlChannel?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'priority',
        (entity) => entity.priority,
        (entity, value) => entity.copyWith(priority: value as int),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'patternType',
        (entity) => entity.patternType,
        (entity, value) =>
            entity.copyWith(patternType: value as UrlPatternType),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'spaceEncoding',
        (entity) => entity.spaceEncoding,
        (entity, value) =>
            entity.copyWith(spaceEncoding: value as SpaceEncoding),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'parameterMappings',
        (entity) => entity.parameterMappings,
        (entity, value) => entity.copyWith(parameterMappings: value),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'additionalParams',
        (entity) => entity.additionalParams,
        (entity, value) => entity.copyWith(additionalParams: value),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'queryFormat',
        (entity) => entity.queryFormat,
        (entity, value) => entity.copyWith(queryFormat: value as String?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'maxQueryLength',
        (entity) => entity.maxQueryLength,
        (entity, value) => entity.copyWith(maxQueryLength: value as int?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'isParsedOnClient',
        (entity) => entity.isParsedOnClient,
        (entity, value) => entity.copyWith(isParsedOnClient: value as bool),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'requiresHtml',
        (entity) => entity.requiresHtml,
        (entity, value) => entity.copyWith(requiresHtml: value as bool),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'pageType',
        (entity) => entity.pageType,
        (entity, value) => entity.copyWith(pageType: value as String?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'useSparkUrlForParsing',
        (entity) => entity.useSparkUrlForParsing,
        (entity, value) =>
            entity.copyWith(useSparkUrlForParsing: value as bool),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'forceRefresh',
        (entity) => entity.forceRefresh,
        (entity, value) => entity.copyWith(forceRefresh: value as bool),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'clientType',
        (entity) => entity.clientType,
        (entity, value) =>
            entity.copyWith(clientType: value as HttpClientType?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'userAgent',
        (entity) => entity.userAgent,
        (entity, value) => entity.copyWith(userAgent: value as UserAgentType?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'globalSlots',
        (entity) => entity.globalSlots,
        (entity, value) => entity.copyWith(globalSlots: value),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'body',
        (entity) => entity.body,
        (entity, value) => entity.copyWith(body: value),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'headers',
        (entity) => entity.headers,
        (entity, value) => entity.copyWith(headers: value),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'cookies',
        (entity) => entity.cookies,
        (entity, value) => entity.copyWith(cookies: value),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'requestType',
        (entity) => entity.requestType,
        (entity, value) => entity.copyWith(requestType: value as RequestType?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'responseType',
        (entity) => entity.responseType,
        (entity, value) =>
            entity.copyWith(responseType: value as HttpResponseType?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'timeout',
        (entity) => entity.timeout,
        (entity, value) => entity.copyWith(timeout: value as int?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'payloadType',
        (entity) => entity.payloadType,
        (entity, value) => entity.copyWith(payloadType: value as HttpPayload?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'urlCleaner',
        (entity) => entity.urlCleaner,
        (entity, value) => entity.copyWith(
          urlCleaner: value as GetUrlEndpointDataGetUrlEndpointUrlCleaner?,
        ),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'countryCode',
        (entity) => entity.countryCode,
        (entity, value) => entity.copyWith(countryCode: value as String?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'channelSlug',
        (entity) => entity.channelSlug,
        (entity, value) => entity.copyWith(channelSlug: value as String?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'channels',
        (entity) => entity.channels,
        (entity, value) => entity.copyWith(
          channels: value as List<GetUrlEndpointDataGetUrlEndpointChannels>,
        ),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'parsers',
        (entity) => entity.parsers,
        (entity, value) => entity.copyWith(
          parsers: value as List<GetUrlEndpointDataGetUrlEndpointParsers>?,
        ),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'template',
        (entity) => entity.template,
        (entity, value) => entity.copyWith(
          template: value as GetUrlEndpointDataGetUrlEndpointTemplate?,
        ),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(GetUrlEndpointDataGetUrlEndpoint entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpoint> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetUrlEndpointDataGetUrlEndpoint.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpoint, Object?>?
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

/// The reflection-free value descriptor for [GetUrlEndpointDataGetUrlEndpointUrlCleaner] (arrrrny/zorphy#1167).
final class _GetUrlEndpointDataGetUrlEndpointUrlCleanerDescriptor
    implements
        ZorphyValueDescriptor<GetUrlEndpointDataGetUrlEndpointUrlCleaner> {
  const _GetUrlEndpointDataGetUrlEndpointUrlCleanerDescriptor._();

  static final List<
    ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointUrlCleaner, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointUrlCleaner, Object?>(
      'cleanerName',
      (entity) => entity.cleanerName,
      (entity, value) => entity.copyWith(cleanerName: value as String?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointUrlCleaner, Object?>(
      'whitelistParams',
      (entity) => entity.whitelistParams,
      (entity, value) =>
          entity.copyWith(whitelistParams: value as List<String>?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointUrlCleaner, Object?>(
      'blacklistParams',
      (entity) => entity.blacklistParams,
      (entity, value) =>
          entity.copyWith(blacklistParams: value as List<String>?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointUrlCleaner, Object?>(
      'appendParams',
      (entity) => entity.appendParams,
      (entity, value) => entity.copyWith(appendParams: value),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetUrlEndpointDataGetUrlEndpointUrlCleaner.cleanerNamePointer,
    GetUrlEndpointDataGetUrlEndpointUrlCleaner.whitelistParamsPointer,
    GetUrlEndpointDataGetUrlEndpointUrlCleaner.blacklistParamsPointer,
    GetUrlEndpointDataGetUrlEndpointUrlCleaner.appendParamsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetUrlEndpointDataGetUrlEndpointUrlCleaner.cleanerNamePointer,
    GetUrlEndpointDataGetUrlEndpointUrlCleaner.whitelistParamsPointer,
    GetUrlEndpointDataGetUrlEndpointUrlCleaner.blacklistParamsPointer,
    GetUrlEndpointDataGetUrlEndpointUrlCleaner.appendParamsPointer,
  ];

  String get typeName {
    return 'GetUrlEndpointDataGetUrlEndpointUrlCleaner';
  }

  List<
    ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointUrlCleaner, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointUrlCleaner,
        Object?
      >(
        'cleanerName',
        (entity) => entity.cleanerName,
        (entity, value) => entity.copyWith(cleanerName: value as String?),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointUrlCleaner,
        Object?
      >(
        'whitelistParams',
        (entity) => entity.whitelistParams,
        (entity, value) =>
            entity.copyWith(whitelistParams: value as List<String>?),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointUrlCleaner,
        Object?
      >(
        'blacklistParams',
        (entity) => entity.blacklistParams,
        (entity, value) =>
            entity.copyWith(blacklistParams: value as List<String>?),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointUrlCleaner,
        Object?
      >(
        'appendParams',
        (entity) => entity.appendParams,
        (entity, value) => entity.copyWith(appendParams: value),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetUrlEndpointDataGetUrlEndpointUrlCleaner entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpointUrlCleaner> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetUrlEndpointDataGetUrlEndpointUrlCleaner.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointUrlCleaner, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetUrlEndpointDataGetUrlEndpointUrlCleaner,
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

/// The reflection-free value descriptor for [GetUrlEndpointDataGetUrlEndpointChannels] (arrrrny/zorphy#1167).
final class _GetUrlEndpointDataGetUrlEndpointChannelsDescriptor
    implements ZorphyValueDescriptor<GetUrlEndpointDataGetUrlEndpointChannels> {
  const _GetUrlEndpointDataGetUrlEndpointChannelsDescriptor._();

  static final List<
    ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointChannels, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointChannels, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointChannels, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetUrlEndpointDataGetUrlEndpointChannels.idPointer,
    GetUrlEndpointDataGetUrlEndpointChannels.codePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetUrlEndpointDataGetUrlEndpointChannels.idPointer,
    GetUrlEndpointDataGetUrlEndpointChannels.codePointer,
  ];

  String get typeName {
    return 'GetUrlEndpointDataGetUrlEndpointChannels';
  }

  List<ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointChannels, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointChannels, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointChannels, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(GetUrlEndpointDataGetUrlEndpointChannels entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpointChannels> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetUrlEndpointDataGetUrlEndpointChannels.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointChannels, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetUrlEndpointDataGetUrlEndpointChannels,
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

/// The reflection-free value descriptor for [GetUrlEndpointDataGetUrlEndpointParsers] (arrrrny/zorphy#1167).
final class _GetUrlEndpointDataGetUrlEndpointParsersDescriptor
    implements ZorphyValueDescriptor<GetUrlEndpointDataGetUrlEndpointParsers> {
  const _GetUrlEndpointDataGetUrlEndpointParsersDescriptor._();

  static final List<
    ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as ParserType),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
      'parents',
      (entity) => entity.parents,
      (entity, value) => entity.copyWith(parents: value as List<String>),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
      'selectors',
      (entity) => entity.selectors,
      (entity, value) => entity.copyWith(selectors: value as List<String>?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
      'cleanerName',
      (entity) => entity.cleanerName,
      (entity, value) => entity.copyWith(cleanerName: value as String?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
      'multiple',
      (entity) => entity.multiple,
      (entity, value) => entity.copyWith(multiple: value as bool?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
      'isPrivate',
      (entity) => entity.isPrivate,
      (entity, value) => entity.copyWith(isPrivate: value as bool?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
      'unwrapOutput',
      (entity) => entity.unwrapOutput,
      (entity, value) => entity.copyWith(unwrapOutput: value as bool?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
      'hideFields',
      (entity) => entity.hideFields,
      (entity, value) => entity.copyWith(hideFields: value as bool?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
      'parserOptions',
      (entity) => entity.parserOptions,
      (entity, value) => entity.copyWith(parserOptions: value),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
      'transformationOptions',
      (entity) => entity.transformationOptions,
      (entity, value) => entity.copyWith(transformationOptions: value),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
      'filteringOptions',
      (entity) => entity.filteringOptions,
      (entity, value) => entity.copyWith(filteringOptions: value),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
      'isRequired',
      (entity) => entity.isRequired,
      (entity, value) => entity.copyWith(isRequired: value as bool?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
      'start',
      (entity) => entity.range != null ? entity.range!.start : null,
      (entity, value) => entity.range != null
          ? entity.copyWith(range: entity.range!.copyWith(start: value as int))
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
      'end',
      (entity) => entity.range != null ? entity.range!.end : null,
      (entity, value) => entity.range != null
          ? entity.copyWith(range: entity.range!.copyWith(end: value as int?))
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
      'limit',
      (entity) => entity.range != null ? entity.range!.limit : null,
      (entity, value) => entity.range != null
          ? entity.copyWith(range: entity.range!.copyWith(limit: value as int?))
          : entity,
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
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
    GetUrlEndpointDataGetUrlEndpointParsers.idPointer,
    GetUrlEndpointDataGetUrlEndpointParsers.typePointer,
    GetUrlEndpointDataGetUrlEndpointParsers.parentsPointer,
    GetUrlEndpointDataGetUrlEndpointParsers.selectorsPointer,
    GetUrlEndpointDataGetUrlEndpointParsers.cleanerNamePointer,
    GetUrlEndpointDataGetUrlEndpointParsers.multiplePointer,
    GetUrlEndpointDataGetUrlEndpointParsers.isPrivatePointer,
    GetUrlEndpointDataGetUrlEndpointParsers.unwrapOutputPointer,
    GetUrlEndpointDataGetUrlEndpointParsers.hideFieldsPointer,
    GetUrlEndpointDataGetUrlEndpointParsers.parserOptionsPointer,
    GetUrlEndpointDataGetUrlEndpointParsers.transformationOptionsPointer,
    GetUrlEndpointDataGetUrlEndpointParsers.filteringOptionsPointer,
    GetUrlEndpointDataGetUrlEndpointParsers.isRequiredPointer,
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
    GetUrlEndpointDataGetUrlEndpointParsers.idPointer,
    GetUrlEndpointDataGetUrlEndpointParsers.typePointer,
    GetUrlEndpointDataGetUrlEndpointParsers.parentsPointer,
    GetUrlEndpointDataGetUrlEndpointParsers.selectorsPointer,
    GetUrlEndpointDataGetUrlEndpointParsers.cleanerNamePointer,
    GetUrlEndpointDataGetUrlEndpointParsers.multiplePointer,
    GetUrlEndpointDataGetUrlEndpointParsers.isPrivatePointer,
    GetUrlEndpointDataGetUrlEndpointParsers.unwrapOutputPointer,
    GetUrlEndpointDataGetUrlEndpointParsers.hideFieldsPointer,
    GetUrlEndpointDataGetUrlEndpointParsers.parserOptionsPointer,
    GetUrlEndpointDataGetUrlEndpointParsers.transformationOptionsPointer,
    GetUrlEndpointDataGetUrlEndpointParsers.filteringOptionsPointer,
    GetUrlEndpointDataGetUrlEndpointParsers.isRequiredPointer,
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
    return 'GetUrlEndpointDataGetUrlEndpointParsers';
  }

  List<ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as ParserType),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        'parents',
        (entity) => entity.parents,
        (entity, value) => entity.copyWith(parents: value as List<String>),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        'selectors',
        (entity) => entity.selectors,
        (entity, value) => entity.copyWith(selectors: value as List<String>?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        'cleanerName',
        (entity) => entity.cleanerName,
        (entity, value) => entity.copyWith(cleanerName: value as String?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        'multiple',
        (entity) => entity.multiple,
        (entity, value) => entity.copyWith(multiple: value as bool?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        'isPrivate',
        (entity) => entity.isPrivate,
        (entity, value) => entity.copyWith(isPrivate: value as bool?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        'unwrapOutput',
        (entity) => entity.unwrapOutput,
        (entity, value) => entity.copyWith(unwrapOutput: value as bool?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        'hideFields',
        (entity) => entity.hideFields,
        (entity, value) => entity.copyWith(hideFields: value as bool?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        'parserOptions',
        (entity) => entity.parserOptions,
        (entity, value) => entity.copyWith(parserOptions: value),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        'transformationOptions',
        (entity) => entity.transformationOptions,
        (entity, value) => entity.copyWith(transformationOptions: value),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        'filteringOptions',
        (entity) => entity.filteringOptions,
        (entity, value) => entity.copyWith(filteringOptions: value),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        'isRequired',
        (entity) => entity.isRequired,
        (entity, value) => entity.copyWith(isRequired: value as bool?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        'range',
        (entity) => entity.range,
        (entity, value) => entity.copyWith(
          range: value as GetUrlEndpointDataGetUrlEndpointParsersRange?,
        ),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>(
        'cleaningOptions',
        (entity) => entity.cleaningOptions,
        (entity, value) => entity.copyWith(
          cleaningOptions:
              value as GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions?,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetUrlEndpointDataGetUrlEndpointParsers entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpointParsers> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetUrlEndpointDataGetUrlEndpointParsers.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsers, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetUrlEndpointDataGetUrlEndpointParsers,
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

/// The reflection-free value descriptor for [GetUrlEndpointDataGetUrlEndpointParsersRange] (arrrrny/zorphy#1167).
final class _GetUrlEndpointDataGetUrlEndpointParsersRangeDescriptor
    implements
        ZorphyValueDescriptor<GetUrlEndpointDataGetUrlEndpointParsersRange> {
  const _GetUrlEndpointDataGetUrlEndpointParsersRangeDescriptor._();

  static final List<
    ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsersRange, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointParsersRange,
      Object?
    >(
      'start',
      (entity) => entity.start,
      (entity, value) => entity.copyWith(start: value as int),
    )),
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointParsersRange,
      Object?
    >(
      'end',
      (entity) => entity.end,
      (entity, value) => entity.copyWith(end: value as int?),
    )),
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointParsersRange,
      Object?
    >(
      'limit',
      (entity) => entity.limit,
      (entity, value) => entity.copyWith(limit: value as int?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetUrlEndpointDataGetUrlEndpointParsersRange.startPointer,
    GetUrlEndpointDataGetUrlEndpointParsersRange.endPointer,
    GetUrlEndpointDataGetUrlEndpointParsersRange.limitPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetUrlEndpointDataGetUrlEndpointParsersRange.startPointer,
    GetUrlEndpointDataGetUrlEndpointParsersRange.endPointer,
    GetUrlEndpointDataGetUrlEndpointParsersRange.limitPointer,
  ];

  String get typeName {
    return 'GetUrlEndpointDataGetUrlEndpointParsersRange';
  }

  List<
    ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsersRange, Object?>
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointParsersRange,
        Object?
      >(
        'start',
        (entity) => entity.start,
        (entity, value) => entity.copyWith(start: value as int),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointParsersRange,
        Object?
      >(
        'end',
        (entity) => entity.end,
        (entity, value) => entity.copyWith(end: value as int?),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointParsersRange,
        Object?
      >(
        'limit',
        (entity) => entity.limit,
        (entity, value) => entity.copyWith(limit: value as int?),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetUrlEndpointDataGetUrlEndpointParsersRange entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpointParsersRange> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetUrlEndpointDataGetUrlEndpointParsersRange.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointParsersRange, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetUrlEndpointDataGetUrlEndpointParsersRange,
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

/// The reflection-free value descriptor for [GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions] (arrrrny/zorphy#1167).
final class _GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsDescriptor
    implements
        ZorphyValueDescriptor<
          GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
        > {
  const _GetUrlEndpointDataGetUrlEndpointParsersCleaningOptionsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as CleanerType?),
    )),
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'divideBy',
      (entity) => entity.divideBy,
      (entity, value) => entity.copyWith(divideBy: value as double?),
    )),
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'multiplyBy',
      (entity) => entity.multiplyBy,
      (entity, value) => entity.copyWith(multiplyBy: value as double?),
    )),
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'rejectZero',
      (entity) => entity.rejectZero,
      (entity, value) => entity.copyWith(rejectZero: value as bool?),
    )),
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'rejectPrefix',
      (entity) => entity.rejectPrefix,
      (entity, value) => entity.copyWith(rejectPrefix: value as String?),
    )),
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'rejectContains',
      (entity) => entity.rejectContains,
      (entity, value) => entity.copyWith(rejectContains: value as String?),
    )),
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'mapKeyValue',
      (entity) => entity.mapKeyValue,
      (entity, value) => entity.copyWith(mapKeyValue: value as bool?),
    )),
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'extractFields',
      (entity) => entity.extractFields,
      (entity, value) => entity.copyWith(extractFields: value as List<String>?),
    )),
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'mapKeyField',
      (entity) => entity.mapKeyField,
      (entity, value) => entity.copyWith(mapKeyField: value as String?),
    )),
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'mapValueField',
      (entity) => entity.mapValueField,
      (entity, value) => entity.copyWith(mapValueField: value as String?),
    )),
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'matchUrlParam',
      (entity) => entity.matchUrlParam,
      (entity, value) => entity.copyWith(matchUrlParam: value as String?),
    )),
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'multiple',
      (entity) => entity.multiple,
      (entity, value) => entity.copyWith(multiple: value as bool?),
    )),
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'nth',
      (entity) => entity.nth,
      (entity, value) => entity.copyWith(nth: value as int?),
    )),
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
      Object?
    >(
      'cleanerName',
      (entity) => entity.cleanerName,
      (entity, value) => entity.copyWith(cleanerName: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.typePointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.divideByPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.multiplyByPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.rejectZeroPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.rejectPrefixPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
        .rejectContainsPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.mapKeyValuePointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.extractFieldsPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.mapKeyFieldPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.mapValueFieldPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.matchUrlParamPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.multiplePointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.nthPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.cleanerNamePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.typePointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.divideByPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.multiplyByPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.rejectZeroPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.rejectPrefixPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions
        .rejectContainsPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.mapKeyValuePointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.extractFieldsPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.mapKeyFieldPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.mapValueFieldPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.matchUrlParamPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.multiplePointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.nthPointer,
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.cleanerNamePointer,
  ];

  String get typeName {
    return 'GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions';
  }

  List<
    ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as CleanerType?),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'divideBy',
        (entity) => entity.divideBy,
        (entity, value) => entity.copyWith(divideBy: value as double?),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'multiplyBy',
        (entity) => entity.multiplyBy,
        (entity, value) => entity.copyWith(multiplyBy: value as double?),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'rejectZero',
        (entity) => entity.rejectZero,
        (entity, value) => entity.copyWith(rejectZero: value as bool?),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'rejectPrefix',
        (entity) => entity.rejectPrefix,
        (entity, value) => entity.copyWith(rejectPrefix: value as String?),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'rejectContains',
        (entity) => entity.rejectContains,
        (entity, value) => entity.copyWith(rejectContains: value as String?),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'mapKeyValue',
        (entity) => entity.mapKeyValue,
        (entity, value) => entity.copyWith(mapKeyValue: value as bool?),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'extractFields',
        (entity) => entity.extractFields,
        (entity, value) =>
            entity.copyWith(extractFields: value as List<String>?),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'mapKeyField',
        (entity) => entity.mapKeyField,
        (entity, value) => entity.copyWith(mapKeyField: value as String?),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'mapValueField',
        (entity) => entity.mapValueField,
        (entity, value) => entity.copyWith(mapValueField: value as String?),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'matchUrlParam',
        (entity) => entity.matchUrlParam,
        (entity, value) => entity.copyWith(matchUrlParam: value as String?),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'multiple',
        (entity) => entity.multiple,
        (entity, value) => entity.copyWith(multiple: value as bool?),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'nth',
        (entity) => entity.nth,
        (entity, value) => entity.copyWith(nth: value as int?),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
        Object?
      >(
        'cleanerName',
        (entity) => entity.cleanerName,
        (entity, value) => entity.copyWith(cleanerName: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetUrlEndpointDataGetUrlEndpointParsersCleaningOptions,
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

/// The reflection-free value descriptor for [GetUrlEndpointDataGetUrlEndpointTemplate] (arrrrny/zorphy#1167).
final class _GetUrlEndpointDataGetUrlEndpointTemplateDescriptor
    implements ZorphyValueDescriptor<GetUrlEndpointDataGetUrlEndpointTemplate> {
  const _GetUrlEndpointDataGetUrlEndpointTemplateDescriptor._();

  static final List<
    ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as String),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
      'skuRegex',
      (entity) => entity.skuRegex,
      (entity, value) => entity.copyWith(skuRegex: value as String?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
      'slugRegex',
      (entity) => entity.slugRegex,
      (entity, value) => entity.copyWith(slugRegex: value as String?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
      'productIdRegex',
      (entity) => entity.productIdRegex,
      (entity, value) => entity.copyWith(productIdRegex: value as String?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
      'identifierRegex',
      (entity) => entity.identifierRegex,
      (entity, value) => entity.copyWith(identifierRegex: value as String?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
      'categorySlugRegex',
      (entity) => entity.categorySlugRegex,
      (entity, value) => entity.copyWith(categorySlugRegex: value as String?),
    )),
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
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
    (ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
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
    GetUrlEndpointDataGetUrlEndpointTemplate.idPointer,
    GetUrlEndpointDataGetUrlEndpointTemplate.typePointer,
    GetUrlEndpointDataGetUrlEndpointTemplate.skuRegexPointer,
    GetUrlEndpointDataGetUrlEndpointTemplate.slugRegexPointer,
    GetUrlEndpointDataGetUrlEndpointTemplate.productIdRegexPointer,
    GetUrlEndpointDataGetUrlEndpointTemplate.identifierRegexPointer,
    GetUrlEndpointDataGetUrlEndpointTemplate.categorySlugRegexPointer,
    '/channelConfig/id',
    '/channelConfig/website',
    '/channelConfig/displayName',
  ];

  static final List<String> _descriptorWirePointers = [
    GetUrlEndpointDataGetUrlEndpointTemplate.idPointer,
    GetUrlEndpointDataGetUrlEndpointTemplate.typePointer,
    GetUrlEndpointDataGetUrlEndpointTemplate.skuRegexPointer,
    GetUrlEndpointDataGetUrlEndpointTemplate.slugRegexPointer,
    GetUrlEndpointDataGetUrlEndpointTemplate.productIdRegexPointer,
    GetUrlEndpointDataGetUrlEndpointTemplate.identifierRegexPointer,
    GetUrlEndpointDataGetUrlEndpointTemplate.categorySlugRegexPointer,
    '/channelConfig/id',
    '/channelConfig/website',
    '/channelConfig/displayName',
  ];

  String get typeName {
    return 'GetUrlEndpointDataGetUrlEndpointTemplate';
  }

  List<ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
        'skuRegex',
        (entity) => entity.skuRegex,
        (entity, value) => entity.copyWith(skuRegex: value as String?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
        'slugRegex',
        (entity) => entity.slugRegex,
        (entity, value) => entity.copyWith(slugRegex: value as String?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
        'productIdRegex',
        (entity) => entity.productIdRegex,
        (entity, value) => entity.copyWith(productIdRegex: value as String?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
        'identifierRegex',
        (entity) => entity.identifierRegex,
        (entity, value) => entity.copyWith(identifierRegex: value as String?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
        'categorySlugRegex',
        (entity) => entity.categorySlugRegex,
        (entity, value) => entity.copyWith(categorySlugRegex: value as String?),
      ),
      ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>(
        'channelConfig',
        (entity) => entity.channelConfig,
        (entity, value) => entity.copyWith(
          channelConfig:
              value as GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig?,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetUrlEndpointDataGetUrlEndpointTemplate entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpointTemplate> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetUrlEndpointDataGetUrlEndpointTemplate.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetUrlEndpointDataGetUrlEndpointTemplate, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetUrlEndpointDataGetUrlEndpointTemplate,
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

/// The reflection-free value descriptor for [GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig] (arrrrny/zorphy#1167).
final class _GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigDescriptor
    implements
        ZorphyValueDescriptor<
          GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig
        > {
  const _GetUrlEndpointDataGetUrlEndpointTemplateChannelConfigDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
      Object?
    >(
      'website',
      (entity) => entity.website,
      (entity, value) => entity.copyWith(website: value as String),
    )),
    (ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
      Object?
    >(
      'displayName',
      (entity) => entity.displayName,
      (entity, value) => entity.copyWith(displayName: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig.idPointer,
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig.websitePointer,
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig.displayNamePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig.idPointer,
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig.websitePointer,
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig.displayNamePointer,
  ];

  String get typeName {
    return 'GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig';
  }

  List<
    ZorphyDescriptorField<
      GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
        Object?
      >(
        'website',
        (entity) => entity.website,
        (entity, value) => entity.copyWith(website: value as String),
      ),
      ZorphyDescriptorField<
        GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
        Object?
      >(
        'displayName',
        (entity) => entity.displayName,
        (entity, value) => entity.copyWith(displayName: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetUrlEndpointDataGetUrlEndpointTemplateChannelConfig,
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
