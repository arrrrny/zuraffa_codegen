// dart format width=80
part of 'get_all_url_endpoints_operation.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class GetAllUrlEndpointsData
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetAllUrlEndpointsData.fromTrusted({
    required List<GetAllUrlEndpointsDataGetAllUrlEndpoints> getAllUrlEndpoints,
  }) : getAllUrlEndpoints =
           List<GetAllUrlEndpointsDataGetAllUrlEndpoints>.unmodifiable(
             getAllUrlEndpoints,
           );

  final List<GetAllUrlEndpointsDataGetAllUrlEndpoints> getAllUrlEndpoints;

  static const GetAllUrlEndpointsDataLenses lenses =
      GetAllUrlEndpointsDataLenses();

  static const ZorphyValueDescriptor<GetAllUrlEndpointsData> descriptor =
      _GetAllUrlEndpointsDataDescriptor._();

  static const String getAllUrlEndpointsPointer = '/getAllUrlEndpoints';

  GetAllUrlEndpointsDataCopyWith get copyWith =>
      _GetAllUrlEndpointsDataCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetAllUrlEndpointsData &&
        ZorphyCollections.equals(
          this.getAllUrlEndpoints,
          other.getAllUrlEndpoints,
        );
  }

  @override
  int get hashCode =>
      Object.hashAll([ZorphyCollections.hash(getAllUrlEndpoints)]);

  @override
  String toString() =>
      'GetAllUrlEndpointsData(getAllUrlEndpoints: ${getAllUrlEndpoints})';

  static ZorphyBoundaryResult<GetAllUrlEndpointsData> fromWire(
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
      return BoundaryErr<GetAllUrlEndpointsData>(
        targetType: 'GetAllUrlEndpointsData',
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
        if (!<String>{'getAllUrlEndpoints'}.contains(key)) {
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
    final Object? raw_getAllUrlEndpoints = rawMap['getAllUrlEndpoints'];
    List<GetAllUrlEndpointsDataGetAllUrlEndpoints>? _getAllUrlEndpoints;
    final list_getAllUrlEndpoints = _boundaryList(
      raw_getAllUrlEndpoints,
      getAllUrlEndpointsPointer,
      violations,
    );
    if (list_getAllUrlEndpoints != null) {
      final decoded_getAllUrlEndpoints =
          <GetAllUrlEndpointsDataGetAllUrlEndpoints>[];
      for (var i = 0; i < list_getAllUrlEndpoints.length; i++) {
        final path_getAllUrlEndpoints = getAllUrlEndpointsPointer + '[$i]';
        final element_getAllUrlEndpoints = _boundaryObject(
          list_getAllUrlEndpoints[i],
          path_getAllUrlEndpoints,
          violations,
        );
        if (element_getAllUrlEndpoints != null) {
          GetAllUrlEndpointsDataGetAllUrlEndpoints.fromWire(
            element_getAllUrlEndpoints,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_getAllUrlEndpoints.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_getAllUrlEndpoints),
            ),
          );
        }
      }
      _getAllUrlEndpoints = decoded_getAllUrlEndpoints;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<GetAllUrlEndpointsData>(
        targetType: 'GetAllUrlEndpointsData',
        violations: violations,
      );
    }
    return BoundaryOk<GetAllUrlEndpointsData>(
      GetAllUrlEndpointsData.fromTrusted(
        getAllUrlEndpoints: _getAllUrlEndpoints!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetAllUrlEndpointsData',
      );
    }
    final map = <String, Object?>{};
    map['getAllUrlEndpoints'] = this.getAllUrlEndpoints
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static ZorphyBoundaryResult<GetAllUrlEndpointsData> fromJson(
    Map<String, dynamic> json,
  ) {
    return GetAllUrlEndpointsData.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetAllUrlEndpointsData].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetAllUrlEndpointsData, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      getAllUrlEndpointsPointer => ZorphyLens<GetAllUrlEndpointsData, Object?>(
        path: getAllUrlEndpointsPointer,
        get: (root) => root.getAllUrlEndpoints,
        set: (root, value) => root.copyWith(
          getAllUrlEndpoints:
              value as List<GetAllUrlEndpointsDataGetAllUrlEndpoints>,
        ),
      ),
      _ => null,
    };
  }
}

abstract interface class GetAllUrlEndpointsDataCopyWith {
  GetAllUrlEndpointsData call({
    List<GetAllUrlEndpointsDataGetAllUrlEndpoints>? getAllUrlEndpoints,
  });
}

final class _GetAllUrlEndpointsDataCopyWith
    implements GetAllUrlEndpointsDataCopyWith {
  const _GetAllUrlEndpointsDataCopyWith(this._value);

  final GetAllUrlEndpointsData _value;

  @override
  GetAllUrlEndpointsData call({Object? getAllUrlEndpoints}) {
    _value;
    return GetAllUrlEndpointsData.fromTrusted(
      getAllUrlEndpoints: getAllUrlEndpoints == null
          ? _value.getAllUrlEndpoints
          : getAllUrlEndpoints
                as List<GetAllUrlEndpointsDataGetAllUrlEndpoints>,
    );
  }
}

class GetAllUrlEndpointsDataMockData {
  GetAllUrlEndpointsDataMockData._();

  static GetAllUrlEndpointsData single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetAllUrlEndpointsDataMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetAllUrlEndpointsData.fromTrusted(
      getAllUrlEndpoints: [
        ?GetAllUrlEndpointsDataGetAllUrlEndpointsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
    );
  }

  static GetAllUrlEndpointsData? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetAllUrlEndpointsData> list({int count = 10}) {
    return List<GetAllUrlEndpointsData>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetAllUrlEndpointsDataWireFixtures {
  GetAllUrlEndpointsDataWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetAllUrlEndpointsDataMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('getAllUrlEndpoints'));
    maps.add(
      Map<String, Object?>.of(base)..['getAllUrlEndpoints'] = 'not-a-list',
    );
    return maps;
  }
}

final class GetAllUrlEndpointsDataGetAllUrlEndpoints
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetAllUrlEndpointsDataGetAllUrlEndpoints.fromTrusted({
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
    required List<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels> channels,
    List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>? parsers,
    this.template,
    required this.createdAt,
    required this.updatedAt,
  }) : pathPatterns = pathPatterns == null
           ? null
           : List<String>.unmodifiable(pathPatterns),
       channels =
           List<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels>.unmodifiable(
             channels,
           ),
       parsers = parsers == null
           ? null
           : List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>.unmodifiable(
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

  final GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner? urlCleaner;

  final String? countryCode;

  final String? channelSlug;

  final List<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels> channels;

  final List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>? parsers;

  final GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate? template;

  final DateTime createdAt;

  final DateTime updatedAt;

  static const GetAllUrlEndpointsDataGetAllUrlEndpointsLenses lenses =
      GetAllUrlEndpointsDataGetAllUrlEndpointsLenses();

  static const ZorphyValueDescriptor<GetAllUrlEndpointsDataGetAllUrlEndpoints>
  descriptor = _GetAllUrlEndpointsDataGetAllUrlEndpointsDescriptor._();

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

  GetAllUrlEndpointsDataGetAllUrlEndpointsCopyWith get copyWith =>
      _GetAllUrlEndpointsDataGetAllUrlEndpointsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetAllUrlEndpointsDataGetAllUrlEndpoints &&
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
      'GetAllUrlEndpointsDataGetAllUrlEndpoints(id: ${id}, name: ${name}, urlPattern: ${urlPattern}, pathPatterns: ${pathPatterns}, version: ${version}, channel: ${channel}, priority: ${priority}, patternType: ${patternType}, spaceEncoding: ${spaceEncoding}, parameterMappings: ${parameterMappings}, additionalParams: ${additionalParams}, queryFormat: ${queryFormat}, maxQueryLength: ${maxQueryLength}, isParsedOnClient: ${isParsedOnClient}, requiresHtml: ${requiresHtml}, pageType: ${pageType}, useSparkUrlForParsing: ${useSparkUrlForParsing}, forceRefresh: ${forceRefresh}, clientType: ${clientType}, userAgent: ${userAgent}, globalSlots: ${globalSlots}, body: ${body}, headers: ${headers}, cookies: ${cookies}, requestType: ${requestType}, responseType: ${responseType}, timeout: ${timeout}, payloadType: ${payloadType}, urlCleaner: ${urlCleaner}, countryCode: ${countryCode}, channelSlug: ${channelSlug}, channels: ${channels}, parsers: ${parsers}, template: ${template}, createdAt: ${createdAt}, updatedAt: ${updatedAt})';

  static ZorphyBoundaryResult<GetAllUrlEndpointsDataGetAllUrlEndpoints>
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
      return BoundaryErr<GetAllUrlEndpointsDataGetAllUrlEndpoints>(
        targetType: 'GetAllUrlEndpointsDataGetAllUrlEndpoints',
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
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner? _urlCleaner;
    if (raw_urlCleaner != null) {
      final map_urlCleaner = _boundaryObject(
        raw_urlCleaner,
        urlCleanerPointer,
        violations,
      );
      if (map_urlCleaner != null) {
        GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner.fromWire(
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
    List<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels>? _channels;
    final list_channels = _boundaryList(
      raw_channels,
      channelsPointer,
      violations,
    );
    if (list_channels != null) {
      final decoded_channels =
          <GetAllUrlEndpointsDataGetAllUrlEndpointsChannels>[];
      for (var i = 0; i < list_channels.length; i++) {
        final path_channels = channelsPointer + '[$i]';
        final element_channels = _boundaryObject(
          list_channels[i],
          path_channels,
          violations,
        );
        if (element_channels != null) {
          GetAllUrlEndpointsDataGetAllUrlEndpointsChannels.fromWire(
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
    List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>? _parsers;
    if (raw_parsers != null) {
      final list_parsers = _boundaryList(
        raw_parsers,
        parsersPointer,
        violations,
      );
      if (list_parsers != null) {
        final decoded_parsers =
            <GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>[];
        for (var i = 0; i < list_parsers.length; i++) {
          final path_parsers = parsersPointer + '[$i]';
          final element_parsers = _boundaryObject(
            list_parsers[i],
            path_parsers,
            violations,
          );
          if (element_parsers != null) {
            GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.fromWire(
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
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate? _template;
    if (raw_template != null) {
      final map_template = _boundaryObject(
        raw_template,
        templatePointer,
        violations,
      );
      if (map_template != null) {
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.fromWire(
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
      return BoundaryErr<GetAllUrlEndpointsDataGetAllUrlEndpoints>(
        targetType: 'GetAllUrlEndpointsDataGetAllUrlEndpoints',
        violations: violations,
      );
    }
    return BoundaryOk<GetAllUrlEndpointsDataGetAllUrlEndpoints>(
      GetAllUrlEndpointsDataGetAllUrlEndpoints.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetAllUrlEndpointsDataGetAllUrlEndpoints',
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

  static ZorphyBoundaryResult<GetAllUrlEndpointsDataGetAllUrlEndpoints>
  fromJson(Map<String, dynamic> json) {
    return GetAllUrlEndpointsDataGetAllUrlEndpoints.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetAllUrlEndpointsDataGetAllUrlEndpoints].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/urlCleaner/')) {
        final nested =
            GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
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
            GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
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
      idPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      namePointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: namePointer,
          get: (root) => root.name,
          set: (root, value) => root.copyWith(name: value as String),
        ),
      urlPatternPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: urlPatternPointer,
          get: (root) => root.urlPattern,
          set: (root, value) => root.copyWith(urlPattern: value as String),
        ),
      pathPatternsPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: pathPatternsPointer,
          get: (root) => root.pathPatterns,
          set: (root, value) =>
              root.copyWith(pathPatterns: value as List<String>?),
        ),
      versionPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: versionPointer,
          get: (root) => root.version,
          set: (root, value) => root.copyWith(version: value as int),
        ),
      channelPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: channelPointer,
          get: (root) => root.channel,
          set: (root, value) => root.copyWith(channel: value as UrlChannel?),
        ),
      priorityPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: priorityPointer,
          get: (root) => root.priority,
          set: (root, value) => root.copyWith(priority: value as int),
        ),
      patternTypePointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: patternTypePointer,
          get: (root) => root.patternType,
          set: (root, value) =>
              root.copyWith(patternType: value as UrlPatternType),
        ),
      spaceEncodingPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: spaceEncodingPointer,
          get: (root) => root.spaceEncoding,
          set: (root, value) =>
              root.copyWith(spaceEncoding: value as SpaceEncoding),
        ),
      parameterMappingsPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: parameterMappingsPointer,
          get: (root) => root.parameterMappings,
          set: (root, value) => root.copyWith(parameterMappings: value),
        ),
      additionalParamsPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: additionalParamsPointer,
          get: (root) => root.additionalParams,
          set: (root, value) => root.copyWith(additionalParams: value),
        ),
      queryFormatPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: queryFormatPointer,
          get: (root) => root.queryFormat,
          set: (root, value) => root.copyWith(queryFormat: value as String?),
        ),
      maxQueryLengthPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: maxQueryLengthPointer,
          get: (root) => root.maxQueryLength,
          set: (root, value) => root.copyWith(maxQueryLength: value as int?),
        ),
      isParsedOnClientPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: isParsedOnClientPointer,
          get: (root) => root.isParsedOnClient,
          set: (root, value) => root.copyWith(isParsedOnClient: value as bool),
        ),
      requiresHtmlPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: requiresHtmlPointer,
          get: (root) => root.requiresHtml,
          set: (root, value) => root.copyWith(requiresHtml: value as bool),
        ),
      pageTypePointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: pageTypePointer,
          get: (root) => root.pageType,
          set: (root, value) => root.copyWith(pageType: value as String?),
        ),
      useSparkUrlForParsingPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: useSparkUrlForParsingPointer,
          get: (root) => root.useSparkUrlForParsing,
          set: (root, value) =>
              root.copyWith(useSparkUrlForParsing: value as bool),
        ),
      forceRefreshPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: forceRefreshPointer,
          get: (root) => root.forceRefresh,
          set: (root, value) => root.copyWith(forceRefresh: value as bool),
        ),
      clientTypePointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: clientTypePointer,
          get: (root) => root.clientType,
          set: (root, value) =>
              root.copyWith(clientType: value as HttpClientType?),
        ),
      userAgentPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: userAgentPointer,
          get: (root) => root.userAgent,
          set: (root, value) =>
              root.copyWith(userAgent: value as UserAgentType?),
        ),
      globalSlotsPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: globalSlotsPointer,
          get: (root) => root.globalSlots,
          set: (root, value) => root.copyWith(globalSlots: value),
        ),
      bodyPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: bodyPointer,
          get: (root) => root.body,
          set: (root, value) => root.copyWith(body: value),
        ),
      headersPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: headersPointer,
          get: (root) => root.headers,
          set: (root, value) => root.copyWith(headers: value),
        ),
      cookiesPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: cookiesPointer,
          get: (root) => root.cookies,
          set: (root, value) => root.copyWith(cookies: value),
        ),
      requestTypePointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: requestTypePointer,
          get: (root) => root.requestType,
          set: (root, value) =>
              root.copyWith(requestType: value as RequestType?),
        ),
      responseTypePointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: responseTypePointer,
          get: (root) => root.responseType,
          set: (root, value) =>
              root.copyWith(responseType: value as HttpResponseType?),
        ),
      timeoutPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: timeoutPointer,
          get: (root) => root.timeout,
          set: (root, value) => root.copyWith(timeout: value as int?),
        ),
      payloadTypePointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: payloadTypePointer,
          get: (root) => root.payloadType,
          set: (root, value) =>
              root.copyWith(payloadType: value as HttpPayload?),
        ),
      urlCleanerPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: urlCleanerPointer,
          get: (root) => root.urlCleaner,
          set: (root, value) => root.copyWith(
            urlCleaner:
                value as GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner?,
          ),
        ),
      countryCodePointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: countryCodePointer,
          get: (root) => root.countryCode,
          set: (root, value) => root.copyWith(countryCode: value as String?),
        ),
      channelSlugPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: channelSlugPointer,
          get: (root) => root.channelSlug,
          set: (root, value) => root.copyWith(channelSlug: value as String?),
        ),
      channelsPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: channelsPointer,
          get: (root) => root.channels,
          set: (root, value) => root.copyWith(
            channels:
                value as List<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels>,
          ),
        ),
      parsersPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: parsersPointer,
          get: (root) => root.parsers,
          set: (root, value) => root.copyWith(
            parsers:
                value as List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>?,
          ),
        ),
      templatePointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: templatePointer,
          get: (root) => root.template,
          set: (root, value) => root.copyWith(
            template:
                value as GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate?,
          ),
        ),
      createdAtPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: createdAtPointer,
          get: (root) => root.createdAt,
          set: (root, value) => root.copyWith(createdAt: value as DateTime),
        ),
      updatedAtPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
          path: updatedAtPointer,
          get: (root) => root.updatedAt,
          set: (root, value) => root.copyWith(updatedAt: value as DateTime),
        ),
      _ => null,
    };
  }
}

abstract interface class GetAllUrlEndpointsDataGetAllUrlEndpointsCopyWith {
  GetAllUrlEndpointsDataGetAllUrlEndpoints call({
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
    List<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels>? channels,
    Object? parsers = _sentinel,
    Object? template = _sentinel,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

final class _GetAllUrlEndpointsDataGetAllUrlEndpointsCopyWith
    implements GetAllUrlEndpointsDataGetAllUrlEndpointsCopyWith {
  const _GetAllUrlEndpointsDataGetAllUrlEndpointsCopyWith(this._value);

  final GetAllUrlEndpointsDataGetAllUrlEndpoints _value;

  @override
  GetAllUrlEndpointsDataGetAllUrlEndpoints call({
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
    return GetAllUrlEndpointsDataGetAllUrlEndpoints.fromTrusted(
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
          : urlCleaner as GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner?,
      countryCode: _zorphyCopyWithIdentical(countryCode, _sentinel)
          ? _value.countryCode
          : countryCode as String?,
      channelSlug: _zorphyCopyWithIdentical(channelSlug, _sentinel)
          ? _value.channelSlug
          : channelSlug as String?,
      channels: channels == null
          ? _value.channels
          : channels as List<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels>,
      parsers: _zorphyCopyWithIdentical(parsers, _sentinel)
          ? _value.parsers
          : parsers as List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>?,
      template: _zorphyCopyWithIdentical(template, _sentinel)
          ? _value.template
          : template as GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate?,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
    );
  }
}

class GetAllUrlEndpointsDataGetAllUrlEndpointsMockData {
  GetAllUrlEndpointsDataGetAllUrlEndpointsMockData._();

  static GetAllUrlEndpointsDataGetAllUrlEndpoints single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetAllUrlEndpointsDataGetAllUrlEndpointsMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetAllUrlEndpointsDataGetAllUrlEndpoints.fromTrusted(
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
          GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      countryCode: 'countrycode-${seed}',
      channelSlug: 'channelslug-${seed}',
      channels: [
        ?GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      parsers: [
        ?GetAllUrlEndpointsDataGetAllUrlEndpointsParsersMockData.maybeSingle(
          seed: seed,
          depth: depth + 1,
        ),
      ],
      template:
          GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
    );
  }

  static GetAllUrlEndpointsDataGetAllUrlEndpoints? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetAllUrlEndpointsDataGetAllUrlEndpoints> list({int count = 10}) {
    return List<GetAllUrlEndpointsDataGetAllUrlEndpoints>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetAllUrlEndpointsDataGetAllUrlEndpointsWireFixtures {
  GetAllUrlEndpointsDataGetAllUrlEndpointsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsMockData.single(seed: seed)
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

final class GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner.fromTrusted({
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

  static const GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerLenses lenses =
      GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerLenses();

  static const ZorphyValueDescriptor<
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner
  >
  descriptor =
      _GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerDescriptor._();

  static const String cleanerNamePointer = '/cleanerName';

  static const String whitelistParamsPointer = '/whitelistParams';

  static const String blacklistParamsPointer = '/blacklistParams';

  static const String appendParamsPointer = '/appendParams';

  GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerCopyWith get copyWith =>
      _GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner &&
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
      'GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner(cleanerName: ${cleanerName}, whitelistParams: ${whitelistParams}, blacklistParams: ${blacklistParams}, appendParams: ${appendParams})';

  static ZorphyBoundaryResult<
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner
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
      return BoundaryErr<GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner>(
        targetType: 'GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner',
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
      return BoundaryErr<GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner>(
        targetType: 'GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner',
        violations: violations,
      );
    }
    return BoundaryOk<GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner>(
      GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner',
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

  static ZorphyBoundaryResult<
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner
  >
  fromJson(Map<String, dynamic> json) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      cleanerNamePointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner, Object?>(
          path: cleanerNamePointer,
          get: (root) => root.cleanerName,
          set: (root, value) => root.copyWith(cleanerName: value as String?),
        ),
      whitelistParamsPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner, Object?>(
          path: whitelistParamsPointer,
          get: (root) => root.whitelistParams,
          set: (root, value) =>
              root.copyWith(whitelistParams: value as List<String>?),
        ),
      blacklistParamsPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner, Object?>(
          path: blacklistParamsPointer,
          get: (root) => root.blacklistParams,
          set: (root, value) =>
              root.copyWith(blacklistParams: value as List<String>?),
        ),
      appendParamsPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner, Object?>(
          path: appendParamsPointer,
          get: (root) => root.appendParams,
          set: (root, value) => root.copyWith(appendParams: value),
        ),
      _ => null,
    };
  }
}

abstract interface class GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerCopyWith {
  GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner call({
    Object? cleanerName = _sentinel,
    Object? whitelistParams = _sentinel,
    Object? blacklistParams = _sentinel,
    Object? appendParams = _sentinel,
  });
}

final class _GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerCopyWith
    implements GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerCopyWith {
  const _GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerCopyWith(
    this._value,
  );

  final GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner _value;

  @override
  GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner call({
    Object? cleanerName = _sentinel,
    Object? whitelistParams = _sentinel,
    Object? blacklistParams = _sentinel,
    Object? appendParams = _sentinel,
  }) {
    _value;
    return GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner.fromTrusted(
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

class GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerMockData {
  GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerMockData._();

  static GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner.fromTrusted(
      cleanerName: 'cleanername-${seed}',
      whitelistParams: ['whitelistparams-${seed}'],
      blacklistParams: ['blacklistparams-${seed}'],
    );
  }

  static GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner> list({
    int count = 10,
  }) {
    return List<GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerWireFixtures {
  GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerMockData.single(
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

final class GetAllUrlEndpointsDataGetAllUrlEndpointsChannels
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetAllUrlEndpointsDataGetAllUrlEndpointsChannels.fromTrusted({
    required this.id,
    required this.code,
  });

  final String id;

  final String code;

  static const GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsLenses lenses =
      GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsLenses();

  static const ZorphyValueDescriptor<
    GetAllUrlEndpointsDataGetAllUrlEndpointsChannels
  >
  descriptor = _GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsDescriptor._();

  static const String idPointer = '/id';

  static const String codePointer = '/code';

  GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsCopyWith get copyWith =>
      _GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetAllUrlEndpointsDataGetAllUrlEndpointsChannels &&
        this.id == other.id &&
        this.code == other.code;
  }

  @override
  int get hashCode => Object.hashAll([id, code]);

  @override
  String toString() =>
      'GetAllUrlEndpointsDataGetAllUrlEndpointsChannels(id: ${id}, code: ${code})';

  static ZorphyBoundaryResult<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels>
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
      return BoundaryErr<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels>(
        targetType: 'GetAllUrlEndpointsDataGetAllUrlEndpointsChannels',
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
      return BoundaryErr<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels>(
        targetType: 'GetAllUrlEndpointsDataGetAllUrlEndpointsChannels',
        violations: violations,
      );
    }
    return BoundaryOk<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels>(
      GetAllUrlEndpointsDataGetAllUrlEndpointsChannels.fromTrusted(
        id: _id!,
        code: _code!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetAllUrlEndpointsDataGetAllUrlEndpointsChannels',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['code'] = this.code;
    return map;
  }

  static ZorphyBoundaryResult<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels>
  fromJson(Map<String, dynamic> json) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsChannels.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetAllUrlEndpointsDataGetAllUrlEndpointsChannels].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels, Object?>?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      codePointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels, Object?>(
          path: codePointer,
          get: (root) => root.code,
          set: (root, value) => root.copyWith(code: value as String),
        ),
      _ => null,
    };
  }
}

abstract interface class GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsCopyWith {
  GetAllUrlEndpointsDataGetAllUrlEndpointsChannels call({
    String? id,
    String? code,
  });
}

final class _GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsCopyWith
    implements GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsCopyWith {
  const _GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsCopyWith(this._value);

  final GetAllUrlEndpointsDataGetAllUrlEndpointsChannels _value;

  @override
  GetAllUrlEndpointsDataGetAllUrlEndpointsChannels call({
    Object? id,
    Object? code,
  }) {
    _value;
    return GetAllUrlEndpointsDataGetAllUrlEndpointsChannels.fromTrusted(
      id: id == null ? _value.id : id as String,
      code: code == null ? _value.code : code as String,
    );
  }
}

class GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsMockData {
  GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsMockData._();

  static GetAllUrlEndpointsDataGetAllUrlEndpointsChannels single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsChannels.fromTrusted(
      id: 'id-${seed}',
      code: 'code-${seed}',
    );
  }

  static GetAllUrlEndpointsDataGetAllUrlEndpointsChannels? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels> list({
    int count = 10,
  }) {
    return List<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsWireFixtures {
  GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsMockData.single(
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

final class GetAllUrlEndpointsDataGetAllUrlEndpointsParsers
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.fromTrusted({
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

  final GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange? range;

  final GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions?
  cleaningOptions;

  static const GetAllUrlEndpointsDataGetAllUrlEndpointsParsersLenses lenses =
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersLenses();

  static const ZorphyValueDescriptor<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers
  >
  descriptor = _GetAllUrlEndpointsDataGetAllUrlEndpointsParsersDescriptor._();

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

  GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCopyWith get copyWith =>
      _GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetAllUrlEndpointsDataGetAllUrlEndpointsParsers &&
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
      'GetAllUrlEndpointsDataGetAllUrlEndpointsParsers(id: ${id}, type: ${type}, parents: ${parents}, selectors: ${selectors}, cleanerName: ${cleanerName}, multiple: ${multiple}, isPrivate: ${isPrivate}, unwrapOutput: ${unwrapOutput}, hideFields: ${hideFields}, parserOptions: ${parserOptions}, transformationOptions: ${transformationOptions}, filteringOptions: ${filteringOptions}, isRequired: ${isRequired}, range: ${range}, cleaningOptions: ${cleaningOptions})';

  static ZorphyBoundaryResult<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>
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
      return BoundaryErr<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>(
        targetType: 'GetAllUrlEndpointsDataGetAllUrlEndpointsParsers',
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
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange? _range;
    if (raw_range != null) {
      final map_range = _boundaryObject(raw_range, rangePointer, violations);
      if (map_range != null) {
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.fromWire(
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
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions?
    _cleaningOptions;
    if (raw_cleaningOptions != null) {
      final map_cleaningOptions = _boundaryObject(
        raw_cleaningOptions,
        cleaningOptionsPointer,
        violations,
      );
      if (map_cleaningOptions != null) {
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions.fromWire(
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
      return BoundaryErr<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>(
        targetType: 'GetAllUrlEndpointsDataGetAllUrlEndpointsParsers',
        violations: violations,
      );
    }
    return BoundaryOk<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>(
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetAllUrlEndpointsDataGetAllUrlEndpointsParsers',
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

  static ZorphyBoundaryResult<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>
  fromJson(Map<String, dynamic> json) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetAllUrlEndpointsDataGetAllUrlEndpointsParsers].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/range/')) {
        final nested =
            GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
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
            GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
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
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      typePointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>(
          path: typePointer,
          get: (root) => root.type,
          set: (root, value) => root.copyWith(type: value as ParserType),
        ),
      parentsPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>(
          path: parentsPointer,
          get: (root) => root.parents,
          set: (root, value) => root.copyWith(parents: value as List<String>),
        ),
      selectorsPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>(
          path: selectorsPointer,
          get: (root) => root.selectors,
          set: (root, value) =>
              root.copyWith(selectors: value as List<String>?),
        ),
      cleanerNamePointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>(
          path: cleanerNamePointer,
          get: (root) => root.cleanerName,
          set: (root, value) => root.copyWith(cleanerName: value as String?),
        ),
      multiplePointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>(
          path: multiplePointer,
          get: (root) => root.multiple,
          set: (root, value) => root.copyWith(multiple: value as bool?),
        ),
      isPrivatePointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>(
          path: isPrivatePointer,
          get: (root) => root.isPrivate,
          set: (root, value) => root.copyWith(isPrivate: value as bool?),
        ),
      unwrapOutputPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>(
          path: unwrapOutputPointer,
          get: (root) => root.unwrapOutput,
          set: (root, value) => root.copyWith(unwrapOutput: value as bool?),
        ),
      hideFieldsPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>(
          path: hideFieldsPointer,
          get: (root) => root.hideFields,
          set: (root, value) => root.copyWith(hideFields: value as bool?),
        ),
      parserOptionsPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>(
          path: parserOptionsPointer,
          get: (root) => root.parserOptions,
          set: (root, value) => root.copyWith(parserOptions: value),
        ),
      transformationOptionsPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>(
          path: transformationOptionsPointer,
          get: (root) => root.transformationOptions,
          set: (root, value) => root.copyWith(transformationOptions: value),
        ),
      filteringOptionsPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>(
          path: filteringOptionsPointer,
          get: (root) => root.filteringOptions,
          set: (root, value) => root.copyWith(filteringOptions: value),
        ),
      isRequiredPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>(
          path: isRequiredPointer,
          get: (root) => root.isRequired,
          set: (root, value) => root.copyWith(isRequired: value as bool?),
        ),
      rangePointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>(
          path: rangePointer,
          get: (root) => root.range,
          set: (root, value) => root.copyWith(
            range:
                value as GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange?,
          ),
        ),
      cleaningOptionsPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>(
          path: cleaningOptionsPointer,
          get: (root) => root.cleaningOptions,
          set: (root, value) => root.copyWith(
            cleaningOptions:
                value
                    as GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions?,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCopyWith {
  GetAllUrlEndpointsDataGetAllUrlEndpointsParsers call({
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

final class _GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCopyWith
    implements GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCopyWith {
  const _GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCopyWith(this._value);

  final GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _value;

  @override
  GetAllUrlEndpointsDataGetAllUrlEndpointsParsers call({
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
    return GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.fromTrusted(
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
          : range as GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange?,
      cleaningOptions: _zorphyCopyWithIdentical(cleaningOptions, _sentinel)
          ? _value.cleaningOptions
          : cleaningOptions
                as GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions?,
    );
  }
}

class GetAllUrlEndpointsDataGetAllUrlEndpointsParsersMockData {
  GetAllUrlEndpointsDataGetAllUrlEndpointsParsersMockData._();

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetAllUrlEndpointsDataGetAllUrlEndpointsParsersMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.fromTrusted(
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
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
      cleaningOptions:
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
    );
  }

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers> list({
    int count = 10,
  }) {
    return List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetAllUrlEndpointsDataGetAllUrlEndpointsParsersWireFixtures {
  GetAllUrlEndpointsDataGetAllUrlEndpointsParsersWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsParsersMockData.single(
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

final class GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.fromTrusted({
    required this.start,
    this.end,
    this.limit,
  });

  final int start;

  final int? end;

  final int? limit;

  static const GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeLenses
  lenses = GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeLenses();

  static const ZorphyValueDescriptor<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange
  >
  descriptor =
      _GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeDescriptor._();

  static const String startPointer = '/start';

  static const String endPointer = '/end';

  static const String limitPointer = '/limit';

  GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeCopyWith get copyWith =>
      _GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange &&
        this.start == other.start &&
        this.end == other.end &&
        this.limit == other.limit;
  }

  @override
  int get hashCode => Object.hashAll([start, end, limit]);

  @override
  String toString() =>
      'GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange(start: ${start}, end: ${end}, limit: ${limit})';

  static ZorphyBoundaryResult<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange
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
      return BoundaryErr<GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange>(
        targetType: 'GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange',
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
      return BoundaryErr<GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange>(
        targetType: 'GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange',
        violations: violations,
      );
    }
    return BoundaryOk<GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange>(
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.fromTrusted(
        start: _start!,
        end: _end,
        limit: _limit,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange',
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
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange
  >
  fromJson(Map<String, dynamic> json) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      startPointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
          Object?
        >(
          path: startPointer,
          get: (root) => root.start,
          set: (root, value) => root.copyWith(start: value as int),
        ),
      endPointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
          Object?
        >(
          path: endPointer,
          get: (root) => root.end,
          set: (root, value) => root.copyWith(end: value as int?),
        ),
      limitPointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
          Object?
        >(
          path: limitPointer,
          get: (root) => root.limit,
          set: (root, value) => root.copyWith(limit: value as int?),
        ),
      _ => null,
    };
  }
}

abstract interface class GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeCopyWith {
  GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange call({
    int? start,
    Object? end = _sentinel,
    Object? limit = _sentinel,
  });
}

final class _GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeCopyWith
    implements GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeCopyWith {
  const _GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeCopyWith(
    this._value,
  );

  final GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange _value;

  @override
  GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange call({
    Object? start,
    Object? end = _sentinel,
    Object? limit = _sentinel,
  }) {
    _value;
    return GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.fromTrusted(
      start: start == null ? _value.start : start as int,
      end: _zorphyCopyWithIdentical(end, _sentinel) ? _value.end : end as int?,
      limit: _zorphyCopyWithIdentical(limit, _sentinel)
          ? _value.limit
          : limit as int?,
    );
  }
}

class GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeMockData {
  GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeMockData._();

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.fromTrusted(
      start: seed % 97 + 538,
      end: seed % 97 + 571,
      limit: seed % 97 + 443,
    );
  }

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange> list({
    int count = 10,
  }) {
    return List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeWireFixtures {
  GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeMockData.single(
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

final class GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions.fromTrusted({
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

  static const GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsLenses
  lenses =
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsLenses();

  static const ZorphyValueDescriptor<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  >
  descriptor =
      _GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsDescriptor._();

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

  GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsCopyWith
  get copyWith =>
      _GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsCopyWith(
        this,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other
            is GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions &&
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
      'GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions(type: ${type}, divideBy: ${divideBy}, multiplyBy: ${multiplyBy}, rejectZero: ${rejectZero}, rejectPrefix: ${rejectPrefix}, rejectContains: ${rejectContains}, mapKeyValue: ${mapKeyValue}, extractFields: ${extractFields}, mapKeyField: ${mapKeyField}, mapValueField: ${mapValueField}, matchUrlParam: ${matchUrlParam}, multiple: ${multiple}, nth: ${nth}, cleanerName: ${cleanerName})';

  static ZorphyBoundaryResult<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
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
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
      >(
        targetType:
            'GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions',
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
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
      >(
        targetType:
            'GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions',
        violations: violations,
      );
    }
    return BoundaryOk<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
    >(
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions',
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
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  >
  fromJson(Map<String, dynamic> json) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      typePointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
          Object?
        >(
          path: typePointer,
          get: (root) => root.type,
          set: (root, value) => root.copyWith(type: value as CleanerType?),
        ),
      divideByPointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
          Object?
        >(
          path: divideByPointer,
          get: (root) => root.divideBy,
          set: (root, value) => root.copyWith(divideBy: value as double?),
        ),
      multiplyByPointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
          Object?
        >(
          path: multiplyByPointer,
          get: (root) => root.multiplyBy,
          set: (root, value) => root.copyWith(multiplyBy: value as double?),
        ),
      rejectZeroPointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
          Object?
        >(
          path: rejectZeroPointer,
          get: (root) => root.rejectZero,
          set: (root, value) => root.copyWith(rejectZero: value as bool?),
        ),
      rejectPrefixPointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
          Object?
        >(
          path: rejectPrefixPointer,
          get: (root) => root.rejectPrefix,
          set: (root, value) => root.copyWith(rejectPrefix: value as String?),
        ),
      rejectContainsPointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
          Object?
        >(
          path: rejectContainsPointer,
          get: (root) => root.rejectContains,
          set: (root, value) => root.copyWith(rejectContains: value as String?),
        ),
      mapKeyValuePointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
          Object?
        >(
          path: mapKeyValuePointer,
          get: (root) => root.mapKeyValue,
          set: (root, value) => root.copyWith(mapKeyValue: value as bool?),
        ),
      extractFieldsPointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
          Object?
        >(
          path: extractFieldsPointer,
          get: (root) => root.extractFields,
          set: (root, value) =>
              root.copyWith(extractFields: value as List<String>?),
        ),
      mapKeyFieldPointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
          Object?
        >(
          path: mapKeyFieldPointer,
          get: (root) => root.mapKeyField,
          set: (root, value) => root.copyWith(mapKeyField: value as String?),
        ),
      mapValueFieldPointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
          Object?
        >(
          path: mapValueFieldPointer,
          get: (root) => root.mapValueField,
          set: (root, value) => root.copyWith(mapValueField: value as String?),
        ),
      matchUrlParamPointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
          Object?
        >(
          path: matchUrlParamPointer,
          get: (root) => root.matchUrlParam,
          set: (root, value) => root.copyWith(matchUrlParam: value as String?),
        ),
      multiplePointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
          Object?
        >(
          path: multiplePointer,
          get: (root) => root.multiple,
          set: (root, value) => root.copyWith(multiple: value as bool?),
        ),
      nthPointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
          Object?
        >(
          path: nthPointer,
          get: (root) => root.nth,
          set: (root, value) => root.copyWith(nth: value as int?),
        ),
      cleanerNamePointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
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

abstract interface class GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsCopyWith {
  GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions call({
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

final class _GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsCopyWith
    implements
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsCopyWith {
  const _GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsCopyWith(
    this._value,
  );

  final GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions _value;

  @override
  GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions call({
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
    return GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions.fromTrusted(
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

class GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsMockData {
  GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsMockData._();

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions.fromTrusted(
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

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions>
  list({int count = 10}) {
    return List<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
    >.generate(count, (index) => single(seed: index));
  }
}

class GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsWireFixtures {
  GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsMockData.single(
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

final class GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.fromTrusted({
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

  final GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig?
  channelConfig;

  static const GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateLenses lenses =
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateLenses();

  static const ZorphyValueDescriptor<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate
  >
  descriptor = _GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateDescriptor._();

  static const String idPointer = '/id';

  static const String typePointer = '/type';

  static const String skuRegexPointer = '/skuRegex';

  static const String slugRegexPointer = '/slugRegex';

  static const String productIdRegexPointer = '/productIdRegex';

  static const String identifierRegexPointer = '/identifierRegex';

  static const String categorySlugRegexPointer = '/categorySlugRegex';

  static const String channelConfigPointer = '/channelConfig';

  GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateCopyWith get copyWith =>
      _GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate &&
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
      'GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate(id: ${id}, type: ${type}, skuRegex: ${skuRegex}, slugRegex: ${slugRegex}, productIdRegex: ${productIdRegex}, identifierRegex: ${identifierRegex}, categorySlugRegex: ${categorySlugRegex}, channelConfig: ${channelConfig})';

  static ZorphyBoundaryResult<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate>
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
      return BoundaryErr<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate>(
        targetType: 'GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate',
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
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig?
    _channelConfig;
    if (raw_channelConfig != null) {
      final map_channelConfig = _boundaryObject(
        raw_channelConfig,
        channelConfigPointer,
        violations,
      );
      if (map_channelConfig != null) {
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig.fromWire(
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
      return BoundaryErr<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate>(
        targetType: 'GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate',
        violations: violations,
      );
    }
    return BoundaryOk<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate>(
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.fromTrusted(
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
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate',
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

  static ZorphyBoundaryResult<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate>
  fromJson(Map<String, dynamic> json) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, Object?>?
  resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/channelConfig/')) {
        final nested =
            GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig.resolvePath(
              remainder,
            );
        if (nested == null) return null;
        return ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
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
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, Object?>(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      typePointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, Object?>(
          path: typePointer,
          get: (root) => root.type,
          set: (root, value) => root.copyWith(type: value as String),
        ),
      skuRegexPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, Object?>(
          path: skuRegexPointer,
          get: (root) => root.skuRegex,
          set: (root, value) => root.copyWith(skuRegex: value as String?),
        ),
      slugRegexPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, Object?>(
          path: slugRegexPointer,
          get: (root) => root.slugRegex,
          set: (root, value) => root.copyWith(slugRegex: value as String?),
        ),
      productIdRegexPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, Object?>(
          path: productIdRegexPointer,
          get: (root) => root.productIdRegex,
          set: (root, value) => root.copyWith(productIdRegex: value as String?),
        ),
      identifierRegexPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, Object?>(
          path: identifierRegexPointer,
          get: (root) => root.identifierRegex,
          set: (root, value) =>
              root.copyWith(identifierRegex: value as String?),
        ),
      categorySlugRegexPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, Object?>(
          path: categorySlugRegexPointer,
          get: (root) => root.categorySlugRegex,
          set: (root, value) =>
              root.copyWith(categorySlugRegex: value as String?),
        ),
      channelConfigPointer =>
        ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, Object?>(
          path: channelConfigPointer,
          get: (root) => root.channelConfig,
          set: (root, value) => root.copyWith(
            channelConfig:
                value
                    as GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig?,
          ),
        ),
      _ => null,
    };
  }
}

abstract interface class GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateCopyWith {
  GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate call({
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

final class _GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateCopyWith
    implements GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateCopyWith {
  const _GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateCopyWith(this._value);

  final GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate _value;

  @override
  GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate call({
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
    return GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.fromTrusted(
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
                as GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig?,
    );
  }
}

class GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateMockData {
  GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateMockData._();

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.fromTrusted(
      id: 'id-${seed}',
      type: 'type-${seed}',
      skuRegex: 'skuregex-${seed}',
      slugRegex: 'slugregex-${seed}',
      productIdRegex: 'productidregex-${seed}',
      identifierRegex: 'identifierregex-${seed}',
      categorySlugRegex: 'categoryslugregex-${seed}',
      channelConfig:
          GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigMockData.maybeSingle(
            seed: seed,
            depth: depth + 1,
          ),
    );
  }

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate> list({
    int count = 10,
  }) {
    return List<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateWireFixtures {
  GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateMockData.single(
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

final class GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig.fromTrusted({
    required this.id,
    required this.website,
    this.displayName,
  });

  final String id;

  final String website;

  final String? displayName;

  static const GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigLenses
  lenses =
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigLenses();

  static const ZorphyValueDescriptor<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
  >
  descriptor =
      _GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigDescriptor._();

  static const String idPointer = '/id';

  static const String websitePointer = '/website';

  static const String displayNamePointer = '/displayName';

  GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigCopyWith
  get copyWith =>
      _GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigCopyWith(
        this,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other
            is GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig &&
        this.id == other.id &&
        this.website == other.website &&
        this.displayName == other.displayName;
  }

  @override
  int get hashCode => Object.hashAll([id, website, displayName]);

  @override
  String toString() =>
      'GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig(id: ${id}, website: ${website}, displayName: ${displayName})';

  static ZorphyBoundaryResult<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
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
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
      >(
        targetType:
            'GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig',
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
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
      >(
        targetType:
            'GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig',
        violations: violations,
      );
    }
    return BoundaryOk<
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
    >(
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig.fromTrusted(
        id: _id!,
        website: _website!,
        displayName: _displayName,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig',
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
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
  >
  fromJson(Map<String, dynamic> json) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig.fromWire(
      json,
    );
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
    Object?
  >?
  resolvePath(String pointer) {
    return switch (pointer) {
      idPointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
          Object?
        >(
          path: idPointer,
          get: (root) => root.id,
          set: (root, value) => root.copyWith(id: value as String),
        ),
      websitePointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
          Object?
        >(
          path: websitePointer,
          get: (root) => root.website,
          set: (root, value) => root.copyWith(website: value as String),
        ),
      displayNamePointer =>
        ZorphyLens<
          GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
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

abstract interface class GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigCopyWith {
  GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig call({
    String? id,
    String? website,
    Object? displayName = _sentinel,
  });
}

final class _GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigCopyWith
    implements
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigCopyWith {
  const _GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigCopyWith(
    this._value,
  );

  final GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig _value;

  @override
  GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig call({
    Object? id,
    Object? website,
    Object? displayName = _sentinel,
  }) {
    _value;
    return GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig.fromTrusted(
      id: id == null ? _value.id : id as String,
      website: website == null ? _value.website : website as String,
      displayName: _zorphyCopyWithIdentical(displayName, _sentinel)
          ? _value.displayName
          : displayName as String?,
    );
  }
}

class GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigMockData {
  GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigMockData._();

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig single({
    int seed = 0,
    int depth = 0,
  }) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig.fromTrusted(
      id: 'id-${seed}',
      website: 'website-${seed}',
      displayName: 'displayname-${seed}',
    );
  }

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig?
  maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig>
  list({int count = 10}) {
    return List<
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
    >.generate(count, (index) => single(seed: index));
  }
}

class GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigWireFixtures {
  GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigMockData.single(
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

/// Typed lenses over [GetAllUrlEndpointsData] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetAllUrlEndpointsData.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetAllUrlEndpointsDataLenses {
  const GetAllUrlEndpointsDataLenses();

  ZorphyLens<
    GetAllUrlEndpointsData,
    List<GetAllUrlEndpointsDataGetAllUrlEndpoints>
  >
  get getAllUrlEndpoints =>
      const ZorphyLens<
        GetAllUrlEndpointsData,
        List<GetAllUrlEndpointsDataGetAllUrlEndpoints>
      >(
        path: GetAllUrlEndpointsData.getAllUrlEndpointsPointer,
        get: _getGetAllUrlEndpoints,
        set: _setGetAllUrlEndpoints,
      );

  static List<GetAllUrlEndpointsDataGetAllUrlEndpoints> _getGetAllUrlEndpoints(
    GetAllUrlEndpointsData root,
  ) => root.getAllUrlEndpoints;

  static GetAllUrlEndpointsData _setGetAllUrlEndpoints(
    GetAllUrlEndpointsData root,
    List<GetAllUrlEndpointsDataGetAllUrlEndpoints> value,
  ) => root.copyWith(getAllUrlEndpoints: value);
}

/// Typed lenses over [GetAllUrlEndpointsDataGetAllUrlEndpoints] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetAllUrlEndpointsDataGetAllUrlEndpoints.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetAllUrlEndpointsDataGetAllUrlEndpointsLenses {
  const GetAllUrlEndpointsDataGetAllUrlEndpointsLenses();

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, String> get id =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, String>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.id;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setId(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, String> get name =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, String>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.name;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setName(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, String> get urlPattern =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, String>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.urlPatternPointer,
        get: _getUrlPattern,
        set: _setUrlPattern,
      );

  static String _getUrlPattern(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.urlPattern;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setUrlPattern(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    String value,
  ) => root.copyWith(urlPattern: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, List<String>?>
  get pathPatterns =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, List<String>?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.pathPatternsPointer,
        get: _getPathPatterns,
        set: _setPathPatterns,
      );

  static List<String>? _getPathPatterns(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.pathPatterns;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setPathPatterns(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    List<String>? value,
  ) => root.copyWith(pathPatterns: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, int> get version =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, int>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.versionPointer,
        get: _getVersion,
        set: _setVersion,
      );

  static int _getVersion(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.version;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setVersion(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    int value,
  ) => root.copyWith(version: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, UrlChannel?>
  get channel =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, UrlChannel?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.channelPointer,
        get: _getChannel,
        set: _setChannel,
      );

  static UrlChannel? _getChannel(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.channel;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setChannel(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    UrlChannel? value,
  ) => root.copyWith(channel: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, int> get priority =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, int>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.priorityPointer,
        get: _getPriority,
        set: _setPriority,
      );

  static int _getPriority(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.priority;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setPriority(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    int value,
  ) => root.copyWith(priority: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, UrlPatternType>
  get patternType =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpoints,
        UrlPatternType
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.patternTypePointer,
        get: _getPatternType,
        set: _setPatternType,
      );

  static UrlPatternType _getPatternType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.patternType;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setPatternType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    UrlPatternType value,
  ) => root.copyWith(patternType: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, SpaceEncoding>
  get spaceEncoding =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, SpaceEncoding>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.spaceEncodingPointer,
        get: _getSpaceEncoding,
        set: _setSpaceEncoding,
      );

  static SpaceEncoding _getSpaceEncoding(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.spaceEncoding;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setSpaceEncoding(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    SpaceEncoding value,
  ) => root.copyWith(spaceEncoding: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>
  get parameterMappings =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.parameterMappingsPointer,
        get: _getParameterMappings,
        set: _setParameterMappings,
      );

  static Object? _getParameterMappings(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.parameterMappings;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setParameterMappings(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    Object? value,
  ) => root.copyWith(parameterMappings: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>
  get additionalParams =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.additionalParamsPointer,
        get: _getAdditionalParams,
        set: _setAdditionalParams,
      );

  static Object? _getAdditionalParams(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.additionalParams;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setAdditionalParams(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    Object? value,
  ) => root.copyWith(additionalParams: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, String?>
  get queryFormat =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, String?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.queryFormatPointer,
        get: _getQueryFormat,
        set: _setQueryFormat,
      );

  static String? _getQueryFormat(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.queryFormat;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setQueryFormat(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    String? value,
  ) => root.copyWith(queryFormat: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, int?>
  get maxQueryLength =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, int?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.maxQueryLengthPointer,
        get: _getMaxQueryLength,
        set: _setMaxQueryLength,
      );

  static int? _getMaxQueryLength(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.maxQueryLength;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setMaxQueryLength(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    int? value,
  ) => root.copyWith(maxQueryLength: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, bool>
  get isParsedOnClient =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, bool>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.isParsedOnClientPointer,
        get: _getIsParsedOnClient,
        set: _setIsParsedOnClient,
      );

  static bool _getIsParsedOnClient(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.isParsedOnClient;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setIsParsedOnClient(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    bool value,
  ) => root.copyWith(isParsedOnClient: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, bool> get requiresHtml =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, bool>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.requiresHtmlPointer,
        get: _getRequiresHtml,
        set: _setRequiresHtml,
      );

  static bool _getRequiresHtml(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.requiresHtml;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setRequiresHtml(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    bool value,
  ) => root.copyWith(requiresHtml: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, String?> get pageType =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, String?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.pageTypePointer,
        get: _getPageType,
        set: _setPageType,
      );

  static String? _getPageType(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.pageType;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setPageType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    String? value,
  ) => root.copyWith(pageType: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, bool>
  get useSparkUrlForParsing =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, bool>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints
            .useSparkUrlForParsingPointer,
        get: _getUseSparkUrlForParsing,
        set: _setUseSparkUrlForParsing,
      );

  static bool _getUseSparkUrlForParsing(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.useSparkUrlForParsing;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setUseSparkUrlForParsing(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    bool value,
  ) => root.copyWith(useSparkUrlForParsing: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, bool> get forceRefresh =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, bool>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.forceRefreshPointer,
        get: _getForceRefresh,
        set: _setForceRefresh,
      );

  static bool _getForceRefresh(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.forceRefresh;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setForceRefresh(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    bool value,
  ) => root.copyWith(forceRefresh: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, HttpClientType?>
  get clientType =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpoints,
        HttpClientType?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.clientTypePointer,
        get: _getClientType,
        set: _setClientType,
      );

  static HttpClientType? _getClientType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.clientType;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setClientType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    HttpClientType? value,
  ) => root.copyWith(clientType: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, UserAgentType?>
  get userAgent =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpoints,
        UserAgentType?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.userAgentPointer,
        get: _getUserAgent,
        set: _setUserAgent,
      );

  static UserAgentType? _getUserAgent(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.userAgent;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setUserAgent(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    UserAgentType? value,
  ) => root.copyWith(userAgent: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>
  get globalSlots =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.globalSlotsPointer,
        get: _getGlobalSlots,
        set: _setGlobalSlots,
      );

  static Object? _getGlobalSlots(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.globalSlots;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setGlobalSlots(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    Object? value,
  ) => root.copyWith(globalSlots: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?> get body =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.bodyPointer,
        get: _getBody,
        set: _setBody,
      );

  static Object? _getBody(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.body;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setBody(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    Object? value,
  ) => root.copyWith(body: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?> get headers =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.headersPointer,
        get: _getHeaders,
        set: _setHeaders,
      );

  static Object? _getHeaders(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.headers;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setHeaders(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    Object? value,
  ) => root.copyWith(headers: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?> get cookies =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.cookiesPointer,
        get: _getCookies,
        set: _setCookies,
      );

  static Object? _getCookies(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.cookies;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setCookies(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    Object? value,
  ) => root.copyWith(cookies: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, RequestType?>
  get requestType =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, RequestType?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.requestTypePointer,
        get: _getRequestType,
        set: _setRequestType,
      );

  static RequestType? _getRequestType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.requestType;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setRequestType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    RequestType? value,
  ) => root.copyWith(requestType: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, HttpResponseType?>
  get responseType =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpoints,
        HttpResponseType?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.responseTypePointer,
        get: _getResponseType,
        set: _setResponseType,
      );

  static HttpResponseType? _getResponseType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.responseType;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setResponseType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    HttpResponseType? value,
  ) => root.copyWith(responseType: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, int?> get timeout =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, int?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.timeoutPointer,
        get: _getTimeout,
        set: _setTimeout,
      );

  static int? _getTimeout(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.timeout;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setTimeout(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    int? value,
  ) => root.copyWith(timeout: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, HttpPayload?>
  get payloadType =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, HttpPayload?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.payloadTypePointer,
        get: _getPayloadType,
        set: _setPayloadType,
      );

  static HttpPayload? _getPayloadType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.payloadType;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setPayloadType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    HttpPayload? value,
  ) => root.copyWith(payloadType: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpoints,
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner?
  >
  get urlCleaner =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpoints,
        GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.urlCleanerPointer,
        get: _getUrlCleaner,
        set: _setUrlCleaner,
      );

  static GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner? _getUrlCleaner(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.urlCleaner;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setUrlCleaner(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner? value,
  ) => root.copyWith(urlCleaner: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, String?>
  get countryCode =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, String?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.countryCodePointer,
        get: _getCountryCode,
        set: _setCountryCode,
      );

  static String? _getCountryCode(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.countryCode;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setCountryCode(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    String? value,
  ) => root.copyWith(countryCode: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, String?>
  get channelSlug =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, String?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.channelSlugPointer,
        get: _getChannelSlug,
        set: _setChannelSlug,
      );

  static String? _getChannelSlug(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.channelSlug;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setChannelSlug(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    String? value,
  ) => root.copyWith(channelSlug: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpoints,
    List<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels>
  >
  get channels =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpoints,
        List<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels>
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static List<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels> _getChannels(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.channels;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setChannels(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    List<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels> value,
  ) => root.copyWith(channels: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpoints,
    List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>?
  >
  get parsers =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpoints,
        List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.parsersPointer,
        get: _getParsers,
        set: _setParsers,
      );

  static List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>? _getParsers(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.parsers;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setParsers(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>? value,
  ) => root.copyWith(parsers: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpoints,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate?
  >
  get template =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpoints,
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.templatePointer,
        get: _getTemplate,
        set: _setTemplate,
      );

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate? _getTemplate(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.template;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setTemplate(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate? value,
  ) => root.copyWith(template: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, DateTime>
  get createdAt =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, DateTime>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.createdAt;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setCreatedAt(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, DateTime>
  get updatedAt =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpoints, DateTime>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpoints.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.updatedAt;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setUpdatedAt(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed lenses over [GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerLenses {
  const GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerLenses();

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner, String?>
  get cleanerName =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
        String?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner
            .cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static String? _getCleanerName(
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner root,
  ) => root.cleanerName;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner _setCleanerName(
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner root,
    String? value,
  ) => root.copyWith(cleanerName: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner, List<String>?>
  get whitelistParams =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
        List<String>?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner
            .whitelistParamsPointer,
        get: _getWhitelistParams,
        set: _setWhitelistParams,
      );

  static List<String>? _getWhitelistParams(
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner root,
  ) => root.whitelistParams;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner _setWhitelistParams(
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner root,
    List<String>? value,
  ) => root.copyWith(whitelistParams: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner, List<String>?>
  get blacklistParams =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
        List<String>?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner
            .blacklistParamsPointer,
        get: _getBlacklistParams,
        set: _setBlacklistParams,
      );

  static List<String>? _getBlacklistParams(
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner root,
  ) => root.blacklistParams;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner _setBlacklistParams(
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner root,
    List<String>? value,
  ) => root.copyWith(blacklistParams: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner, Object?>
  get appendParams =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
        Object?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner
            .appendParamsPointer,
        get: _getAppendParams,
        set: _setAppendParams,
      );

  static Object? _getAppendParams(
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner root,
  ) => root.appendParams;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner _setAppendParams(
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner root,
    Object? value,
  ) => root.copyWith(appendParams: value);
}

/// Typed lenses over [GetAllUrlEndpointsDataGetAllUrlEndpointsChannels] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetAllUrlEndpointsDataGetAllUrlEndpointsChannels.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsLenses {
  const GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsLenses();

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels, String> get id =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsChannels,
        String
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsChannels.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetAllUrlEndpointsDataGetAllUrlEndpointsChannels root) =>
      root.id;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsChannels _setId(
    GetAllUrlEndpointsDataGetAllUrlEndpointsChannels root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels, String>
  get code =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsChannels,
        String
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsChannels.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static String _getCode(
    GetAllUrlEndpointsDataGetAllUrlEndpointsChannels root,
  ) => root.code;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsChannels _setCode(
    GetAllUrlEndpointsDataGetAllUrlEndpointsChannels root,
    String value,
  ) => root.copyWith(code: value);
}

/// Typed lenses over [GetAllUrlEndpointsDataGetAllUrlEndpointsParsers] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetAllUrlEndpointsDataGetAllUrlEndpointsParsersLenses {
  const GetAllUrlEndpointsDataGetAllUrlEndpointsParsersLenses();

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, String> get id =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, String>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root) =>
      root.id;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setId(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, ParserType>
  get type =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        ParserType
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.typePointer,
        get: _getType,
        set: _setType,
      );

  static ParserType _getType(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.type;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setType(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    ParserType value,
  ) => root.copyWith(type: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, List<String>>
  get parents =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        List<String>
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.parentsPointer,
        get: _getParents,
        set: _setParents,
      );

  static List<String> _getParents(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.parents;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setParents(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    List<String> value,
  ) => root.copyWith(parents: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, List<String>?>
  get selectors =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        List<String>?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.selectorsPointer,
        get: _getSelectors,
        set: _setSelectors,
      );

  static List<String>? _getSelectors(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.selectors;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setSelectors(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    List<String>? value,
  ) => root.copyWith(selectors: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, String?>
  get cleanerName =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        String?
      >(
        path:
            GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static String? _getCleanerName(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.cleanerName;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setCleanerName(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    String? value,
  ) => root.copyWith(cleanerName: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, bool?>
  get multiple =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, bool?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.multiplePointer,
        get: _getMultiple,
        set: _setMultiple,
      );

  static bool? _getMultiple(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.multiple;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setMultiple(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    bool? value,
  ) => root.copyWith(multiple: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, bool?>
  get isPrivate =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, bool?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.isPrivatePointer,
        get: _getIsPrivate,
        set: _setIsPrivate,
      );

  static bool? _getIsPrivate(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.isPrivate;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setIsPrivate(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    bool? value,
  ) => root.copyWith(isPrivate: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, bool?>
  get unwrapOutput =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, bool?>(
        path:
            GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.unwrapOutputPointer,
        get: _getUnwrapOutput,
        set: _setUnwrapOutput,
      );

  static bool? _getUnwrapOutput(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.unwrapOutput;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setUnwrapOutput(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    bool? value,
  ) => root.copyWith(unwrapOutput: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, bool?>
  get hideFields =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, bool?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.hideFieldsPointer,
        get: _getHideFields,
        set: _setHideFields,
      );

  static bool? _getHideFields(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.hideFields;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setHideFields(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    bool? value,
  ) => root.copyWith(hideFields: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>
  get parserOptions =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        Object?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers
            .parserOptionsPointer,
        get: _getParserOptions,
        set: _setParserOptions,
      );

  static Object? _getParserOptions(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.parserOptions;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setParserOptions(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    Object? value,
  ) => root.copyWith(parserOptions: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>
  get transformationOptions =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        Object?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers
            .transformationOptionsPointer,
        get: _getTransformationOptions,
        set: _setTransformationOptions,
      );

  static Object? _getTransformationOptions(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.transformationOptions;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers
  _setTransformationOptions(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    Object? value,
  ) => root.copyWith(transformationOptions: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>
  get filteringOptions =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        Object?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers
            .filteringOptionsPointer,
        get: _getFilteringOptions,
        set: _setFilteringOptions,
      );

  static Object? _getFilteringOptions(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.filteringOptions;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setFilteringOptions(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    Object? value,
  ) => root.copyWith(filteringOptions: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, bool?>
  get isRequired =>
      const ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, bool?>(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.isRequiredPointer,
        get: _getIsRequired,
        set: _setIsRequired,
      );

  static bool? _getIsRequired(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.isRequired;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setIsRequired(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    bool? value,
  ) => root.copyWith(isRequired: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange?
  >
  get range =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.rangePointer,
        get: _getRange,
        set: _setRange,
      );

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange? _getRange(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.range;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setRange(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange? value,
  ) => root.copyWith(range: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions?
  >
  get cleaningOptions =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers
            .cleaningOptionsPointer,
        get: _getCleaningOptions,
        set: _setCleaningOptions,
      );

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions?
  _getCleaningOptions(GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root) =>
      root.cleaningOptions;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setCleaningOptions(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions? value,
  ) => root.copyWith(cleaningOptions: value);
}

/// Typed lenses over [GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeLenses {
  const GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeLenses();

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange, int>
  get start =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
        int
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.startPointer,
        get: _getStart,
        set: _setStart,
      );

  static int _getStart(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange root,
  ) => root.start;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange _setStart(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange root,
    int value,
  ) => root.copyWith(start: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange, int?>
  get end =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
        int?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.endPointer,
        get: _getEnd,
        set: _setEnd,
      );

  static int? _getEnd(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange root,
  ) => root.end;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange _setEnd(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange root,
    int? value,
  ) => root.copyWith(end: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange, int?>
  get limit =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
        int?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.limitPointer,
        get: _getLimit,
        set: _setLimit,
      );

  static int? _getLimit(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange root,
  ) => root.limit;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange _setLimit(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange root,
    int? value,
  ) => root.copyWith(limit: value);
}

/// Typed lenses over [GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsLenses {
  const GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsLenses();

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    CleanerType?
  >
  get type =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        CleanerType?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .typePointer,
        get: _getType,
        set: _setType,
      );

  static CleanerType? _getType(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.type;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setType(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    CleanerType? value,
  ) => root.copyWith(type: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    double?
  >
  get divideBy =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        double?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .divideByPointer,
        get: _getDivideBy,
        set: _setDivideBy,
      );

  static double? _getDivideBy(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.divideBy;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setDivideBy(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    double? value,
  ) => root.copyWith(divideBy: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    double?
  >
  get multiplyBy =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        double?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .multiplyByPointer,
        get: _getMultiplyBy,
        set: _setMultiplyBy,
      );

  static double? _getMultiplyBy(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.multiplyBy;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setMultiplyBy(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    double? value,
  ) => root.copyWith(multiplyBy: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    bool?
  >
  get rejectZero =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        bool?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .rejectZeroPointer,
        get: _getRejectZero,
        set: _setRejectZero,
      );

  static bool? _getRejectZero(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.rejectZero;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setRejectZero(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    bool? value,
  ) => root.copyWith(rejectZero: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    String?
  >
  get rejectPrefix =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        String?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .rejectPrefixPointer,
        get: _getRejectPrefix,
        set: _setRejectPrefix,
      );

  static String? _getRejectPrefix(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.rejectPrefix;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setRejectPrefix(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(rejectPrefix: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    String?
  >
  get rejectContains =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        String?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .rejectContainsPointer,
        get: _getRejectContains,
        set: _setRejectContains,
      );

  static String? _getRejectContains(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.rejectContains;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setRejectContains(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(rejectContains: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    bool?
  >
  get mapKeyValue =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        bool?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .mapKeyValuePointer,
        get: _getMapKeyValue,
        set: _setMapKeyValue,
      );

  static bool? _getMapKeyValue(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.mapKeyValue;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setMapKeyValue(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    bool? value,
  ) => root.copyWith(mapKeyValue: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    List<String>?
  >
  get extractFields =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        List<String>?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .extractFieldsPointer,
        get: _getExtractFields,
        set: _setExtractFields,
      );

  static List<String>? _getExtractFields(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.extractFields;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setExtractFields(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    List<String>? value,
  ) => root.copyWith(extractFields: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    String?
  >
  get mapKeyField =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        String?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .mapKeyFieldPointer,
        get: _getMapKeyField,
        set: _setMapKeyField,
      );

  static String? _getMapKeyField(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.mapKeyField;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setMapKeyField(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(mapKeyField: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    String?
  >
  get mapValueField =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        String?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .mapValueFieldPointer,
        get: _getMapValueField,
        set: _setMapValueField,
      );

  static String? _getMapValueField(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.mapValueField;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setMapValueField(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(mapValueField: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    String?
  >
  get matchUrlParam =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        String?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .matchUrlParamPointer,
        get: _getMatchUrlParam,
        set: _setMatchUrlParam,
      );

  static String? _getMatchUrlParam(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.matchUrlParam;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setMatchUrlParam(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(matchUrlParam: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    bool?
  >
  get multiple =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        bool?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .multiplePointer,
        get: _getMultiple,
        set: _setMultiple,
      );

  static bool? _getMultiple(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.multiple;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setMultiple(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    bool? value,
  ) => root.copyWith(multiple: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    int?
  >
  get nth =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        int?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .nthPointer,
        get: _getNth,
        set: _setNth,
      );

  static int? _getNth(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.nth;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions _setNth(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    int? value,
  ) => root.copyWith(nth: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    String?
  >
  get cleanerName =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        String?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static String? _getCleanerName(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.cleanerName;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setCleanerName(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(cleanerName: value);
}

/// Typed lenses over [GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateLenses {
  const GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateLenses();

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, String> get id =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
        String
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root) =>
      root.id;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate _setId(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, String>
  get type =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
        String
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
  ) => root.type;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate _setType(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
    String value,
  ) => root.copyWith(type: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, String?>
  get skuRegex =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
        String?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.skuRegexPointer,
        get: _getSkuRegex,
        set: _setSkuRegex,
      );

  static String? _getSkuRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
  ) => root.skuRegex;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate _setSkuRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
    String? value,
  ) => root.copyWith(skuRegex: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, String?>
  get slugRegex =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
        String?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.slugRegexPointer,
        get: _getSlugRegex,
        set: _setSlugRegex,
      );

  static String? _getSlugRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
  ) => root.slugRegex;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate _setSlugRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
    String? value,
  ) => root.copyWith(slugRegex: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, String?>
  get productIdRegex =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
        String?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate
            .productIdRegexPointer,
        get: _getProductIdRegex,
        set: _setProductIdRegex,
      );

  static String? _getProductIdRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
  ) => root.productIdRegex;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate _setProductIdRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
    String? value,
  ) => root.copyWith(productIdRegex: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, String?>
  get identifierRegex =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
        String?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate
            .identifierRegexPointer,
        get: _getIdentifierRegex,
        set: _setIdentifierRegex,
      );

  static String? _getIdentifierRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
  ) => root.identifierRegex;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate _setIdentifierRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
    String? value,
  ) => root.copyWith(identifierRegex: value);

  ZorphyLens<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, String?>
  get categorySlugRegex =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
        String?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate
            .categorySlugRegexPointer,
        get: _getCategorySlugRegex,
        set: _setCategorySlugRegex,
      );

  static String? _getCategorySlugRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
  ) => root.categorySlugRegex;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate _setCategorySlugRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
    String? value,
  ) => root.copyWith(categorySlugRegex: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig?
  >
  get channelConfig =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate
            .channelConfigPointer,
        get: _getChannelConfig,
        set: _setChannelConfig,
      );

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig?
  _getChannelConfig(GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root) =>
      root.channelConfig;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate _setChannelConfig(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig? value,
  ) => root.copyWith(channelConfig: value);
}

/// Typed lenses over [GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigLenses {
  const GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigLenses();

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
    String
  >
  get id =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
        String
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
            .idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig root,
  ) => root.id;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig _setId(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
    String
  >
  get website =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
        String
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
            .websitePointer,
        get: _getWebsite,
        set: _setWebsite,
      );

  static String _getWebsite(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig root,
  ) => root.website;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
  _setWebsite(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig root,
    String value,
  ) => root.copyWith(website: value);

  ZorphyLens<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
    String?
  >
  get displayName =>
      const ZorphyLens<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
        String?
      >(
        path: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
            .displayNamePointer,
        get: _getDisplayName,
        set: _setDisplayName,
      );

  static String? _getDisplayName(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig root,
  ) => root.displayName;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
  _setDisplayName(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig root,
    String? value,
  ) => root.copyWith(displayName: value);
}

/// Typed field descriptors over [GetAllUrlEndpointsData] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetAllUrlEndpointsDataFields.all`.
abstract final class GetAllUrlEndpointsDataFields {
  static const ZorphyField<
    GetAllUrlEndpointsData,
    List<GetAllUrlEndpointsDataGetAllUrlEndpoints>
  >
  getAllUrlEndpoints =
      ZorphyField<
        GetAllUrlEndpointsData,
        List<GetAllUrlEndpointsDataGetAllUrlEndpoints>
      >(
        name: 'getAllUrlEndpoints',
        jsonKey: 'getAllUrlEndpoints',
        pointer: GetAllUrlEndpointsData.getAllUrlEndpointsPointer,
        get: _getGetAllUrlEndpoints,
        set: _setGetAllUrlEndpoints,
      );

  static final List<ZorphyField<GetAllUrlEndpointsData, Object?>> all =
      List.unmodifiable([getAllUrlEndpoints.asObject]);

  static List<GetAllUrlEndpointsDataGetAllUrlEndpoints> _getGetAllUrlEndpoints(
    GetAllUrlEndpointsData root,
  ) => root.getAllUrlEndpoints;

  static GetAllUrlEndpointsData _setGetAllUrlEndpoints(
    GetAllUrlEndpointsData root,
    List<GetAllUrlEndpointsDataGetAllUrlEndpoints> value,
  ) => root.copyWith(getAllUrlEndpoints: value);
}

/// Typed field descriptors over [GetAllUrlEndpointsDataGetAllUrlEndpoints] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetAllUrlEndpointsDataGetAllUrlEndpointsFields.all`.
abstract final class GetAllUrlEndpointsDataGetAllUrlEndpointsFields {
  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, String>
  id = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, String>
  name = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, String>(
    name: 'name',
    jsonKey: 'name',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.namePointer,
    get: _getName,
    set: _setName,
  );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, String>
  urlPattern = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, String>(
    name: 'urlPattern',
    jsonKey: 'urlPattern',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.urlPatternPointer,
    get: _getUrlPattern,
    set: _setUrlPattern,
  );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpoints,
    List<String>?
  >
  pathPatterns =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, List<String>?>(
        name: 'pathPatterns',
        jsonKey: 'pathPatterns',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.pathPatternsPointer,
        get: _getPathPatterns,
        set: _setPathPatterns,
      );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, int>
  version = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, int>(
    name: 'version',
    jsonKey: 'version',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.versionPointer,
    get: _getVersion,
    set: _setVersion,
  );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpoints,
    UrlChannel?
  >
  channel = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, UrlChannel?>(
    name: 'channel',
    jsonKey: 'channel',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.channelPointer,
    get: _getChannel,
    set: _setChannel,
  );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, int>
  priority = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, int>(
    name: 'priority',
    jsonKey: 'priority',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.priorityPointer,
    get: _getPriority,
    set: _setPriority,
  );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpoints,
    UrlPatternType
  >
  patternType =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, UrlPatternType>(
        name: 'patternType',
        jsonKey: 'patternType',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.patternTypePointer,
        get: _getPatternType,
        set: _setPatternType,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpoints,
    SpaceEncoding
  >
  spaceEncoding =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, SpaceEncoding>(
        name: 'spaceEncoding',
        jsonKey: 'spaceEncoding',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.spaceEncodingPointer,
        get: _getSpaceEncoding,
        set: _setSpaceEncoding,
      );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>
  parameterMappings =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        name: 'parameterMappings',
        jsonKey: 'parameterMappings',
        pointer:
            GetAllUrlEndpointsDataGetAllUrlEndpoints.parameterMappingsPointer,
        get: _getParameterMappings,
        set: _setParameterMappings,
      );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>
  additionalParams =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        name: 'additionalParams',
        jsonKey: 'additionalParams',
        pointer:
            GetAllUrlEndpointsDataGetAllUrlEndpoints.additionalParamsPointer,
        get: _getAdditionalParams,
        set: _setAdditionalParams,
      );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, String?>
  queryFormat = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, String?>(
    name: 'queryFormat',
    jsonKey: 'queryFormat',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.queryFormatPointer,
    get: _getQueryFormat,
    set: _setQueryFormat,
  );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, int?>
  maxQueryLength = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, int?>(
    name: 'maxQueryLength',
    jsonKey: 'maxQueryLength',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.maxQueryLengthPointer,
    get: _getMaxQueryLength,
    set: _setMaxQueryLength,
  );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, bool>
  isParsedOnClient =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, bool>(
        name: 'isParsedOnClient',
        jsonKey: 'isParsedOnClient',
        pointer:
            GetAllUrlEndpointsDataGetAllUrlEndpoints.isParsedOnClientPointer,
        get: _getIsParsedOnClient,
        set: _setIsParsedOnClient,
      );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, bool>
  requiresHtml = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, bool>(
    name: 'requiresHtml',
    jsonKey: 'requiresHtml',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.requiresHtmlPointer,
    get: _getRequiresHtml,
    set: _setRequiresHtml,
  );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, String?>
  pageType = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, String?>(
    name: 'pageType',
    jsonKey: 'pageType',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.pageTypePointer,
    get: _getPageType,
    set: _setPageType,
  );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, bool>
  useSparkUrlForParsing =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, bool>(
        name: 'useSparkUrlForParsing',
        jsonKey: 'useSparkUrlForParsing',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints
            .useSparkUrlForParsingPointer,
        get: _getUseSparkUrlForParsing,
        set: _setUseSparkUrlForParsing,
      );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, bool>
  forceRefresh = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, bool>(
    name: 'forceRefresh',
    jsonKey: 'forceRefresh',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.forceRefreshPointer,
    get: _getForceRefresh,
    set: _setForceRefresh,
  );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpoints,
    HttpClientType?
  >
  clientType =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, HttpClientType?>(
        name: 'clientType',
        jsonKey: 'clientType',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.clientTypePointer,
        get: _getClientType,
        set: _setClientType,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpoints,
    UserAgentType?
  >
  userAgent =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, UserAgentType?>(
        name: 'userAgent',
        jsonKey: 'userAgent',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.userAgentPointer,
        get: _getUserAgent,
        set: _setUserAgent,
      );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>
  globalSlots = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
    name: 'globalSlots',
    jsonKey: 'globalSlots',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.globalSlotsPointer,
    get: _getGlobalSlots,
    set: _setGlobalSlots,
  );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>
  body = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
    name: 'body',
    jsonKey: 'body',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.bodyPointer,
    get: _getBody,
    set: _setBody,
  );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>
  headers = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
    name: 'headers',
    jsonKey: 'headers',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.headersPointer,
    get: _getHeaders,
    set: _setHeaders,
  );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>
  cookies = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
    name: 'cookies',
    jsonKey: 'cookies',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.cookiesPointer,
    get: _getCookies,
    set: _setCookies,
  );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpoints,
    RequestType?
  >
  requestType =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, RequestType?>(
        name: 'requestType',
        jsonKey: 'requestType',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.requestTypePointer,
        get: _getRequestType,
        set: _setRequestType,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpoints,
    HttpResponseType?
  >
  responseType =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, HttpResponseType?>(
        name: 'responseType',
        jsonKey: 'responseType',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.responseTypePointer,
        get: _getResponseType,
        set: _setResponseType,
      );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, int?>
  timeout = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, int?>(
    name: 'timeout',
    jsonKey: 'timeout',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.timeoutPointer,
    get: _getTimeout,
    set: _setTimeout,
  );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpoints,
    HttpPayload?
  >
  payloadType =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, HttpPayload?>(
        name: 'payloadType',
        jsonKey: 'payloadType',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.payloadTypePointer,
        get: _getPayloadType,
        set: _setPayloadType,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpoints,
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner?
  >
  urlCleaner =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpoints,
        GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner?
      >(
        name: 'urlCleaner',
        jsonKey: 'urlCleaner',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.urlCleanerPointer,
        get: _getUrlCleaner,
        set: _setUrlCleaner,
      );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, String?>
  countryCode = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, String?>(
    name: 'countryCode',
    jsonKey: 'countryCode',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.countryCodePointer,
    get: _getCountryCode,
    set: _setCountryCode,
  );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, String?>
  channelSlug = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, String?>(
    name: 'channelSlug',
    jsonKey: 'channelSlug',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.channelSlugPointer,
    get: _getChannelSlug,
    set: _setChannelSlug,
  );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpoints,
    List<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels>
  >
  channels =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpoints,
        List<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels>
      >(
        name: 'channels',
        jsonKey: 'channels',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpoints,
    List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>?
  >
  parsers =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpoints,
        List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>?
      >(
        name: 'parsers',
        jsonKey: 'parsers',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.parsersPointer,
        get: _getParsers,
        set: _setParsers,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpoints,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate?
  >
  template =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpoints,
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate?
      >(
        name: 'template',
        jsonKey: 'template',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.templatePointer,
        get: _getTemplate,
        set: _setTemplate,
      );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, DateTime>
  createdAt = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, DateTime>(
    name: 'createdAt',
    jsonKey: 'createdAt',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.createdAtPointer,
    get: _getCreatedAt,
    set: _setCreatedAt,
  );

  static const ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, DateTime>
  updatedAt = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, DateTime>(
    name: 'updatedAt',
    jsonKey: 'updatedAt',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpoints.updatedAtPointer,
    get: _getUpdatedAt,
    set: _setUpdatedAt,
  );

  static final List<
    ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>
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

  static String _getId(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.id;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setId(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    String value,
  ) => root.copyWith(id: value);

  static String _getName(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.name;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setName(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    String value,
  ) => root.copyWith(name: value);

  static String _getUrlPattern(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.urlPattern;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setUrlPattern(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    String value,
  ) => root.copyWith(urlPattern: value);

  static List<String>? _getPathPatterns(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.pathPatterns;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setPathPatterns(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    List<String>? value,
  ) => root.copyWith(pathPatterns: value);

  static int _getVersion(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.version;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setVersion(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    int value,
  ) => root.copyWith(version: value);

  static UrlChannel? _getChannel(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.channel;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setChannel(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    UrlChannel? value,
  ) => root.copyWith(channel: value);

  static int _getPriority(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.priority;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setPriority(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    int value,
  ) => root.copyWith(priority: value);

  static UrlPatternType _getPatternType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.patternType;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setPatternType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    UrlPatternType value,
  ) => root.copyWith(patternType: value);

  static SpaceEncoding _getSpaceEncoding(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.spaceEncoding;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setSpaceEncoding(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    SpaceEncoding value,
  ) => root.copyWith(spaceEncoding: value);

  static Object? _getParameterMappings(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.parameterMappings;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setParameterMappings(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    Object? value,
  ) => root.copyWith(parameterMappings: value);

  static Object? _getAdditionalParams(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.additionalParams;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setAdditionalParams(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    Object? value,
  ) => root.copyWith(additionalParams: value);

  static String? _getQueryFormat(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.queryFormat;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setQueryFormat(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    String? value,
  ) => root.copyWith(queryFormat: value);

  static int? _getMaxQueryLength(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.maxQueryLength;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setMaxQueryLength(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    int? value,
  ) => root.copyWith(maxQueryLength: value);

  static bool _getIsParsedOnClient(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.isParsedOnClient;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setIsParsedOnClient(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    bool value,
  ) => root.copyWith(isParsedOnClient: value);

  static bool _getRequiresHtml(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.requiresHtml;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setRequiresHtml(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    bool value,
  ) => root.copyWith(requiresHtml: value);

  static String? _getPageType(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.pageType;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setPageType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    String? value,
  ) => root.copyWith(pageType: value);

  static bool _getUseSparkUrlForParsing(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.useSparkUrlForParsing;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setUseSparkUrlForParsing(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    bool value,
  ) => root.copyWith(useSparkUrlForParsing: value);

  static bool _getForceRefresh(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.forceRefresh;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setForceRefresh(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    bool value,
  ) => root.copyWith(forceRefresh: value);

  static HttpClientType? _getClientType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.clientType;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setClientType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    HttpClientType? value,
  ) => root.copyWith(clientType: value);

  static UserAgentType? _getUserAgent(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.userAgent;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setUserAgent(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    UserAgentType? value,
  ) => root.copyWith(userAgent: value);

  static Object? _getGlobalSlots(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.globalSlots;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setGlobalSlots(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    Object? value,
  ) => root.copyWith(globalSlots: value);

  static Object? _getBody(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.body;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setBody(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    Object? value,
  ) => root.copyWith(body: value);

  static Object? _getHeaders(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.headers;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setHeaders(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    Object? value,
  ) => root.copyWith(headers: value);

  static Object? _getCookies(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.cookies;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setCookies(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    Object? value,
  ) => root.copyWith(cookies: value);

  static RequestType? _getRequestType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.requestType;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setRequestType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    RequestType? value,
  ) => root.copyWith(requestType: value);

  static HttpResponseType? _getResponseType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.responseType;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setResponseType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    HttpResponseType? value,
  ) => root.copyWith(responseType: value);

  static int? _getTimeout(GetAllUrlEndpointsDataGetAllUrlEndpoints root) =>
      root.timeout;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setTimeout(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    int? value,
  ) => root.copyWith(timeout: value);

  static HttpPayload? _getPayloadType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.payloadType;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setPayloadType(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    HttpPayload? value,
  ) => root.copyWith(payloadType: value);

  static GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner? _getUrlCleaner(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.urlCleaner;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setUrlCleaner(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner? value,
  ) => root.copyWith(urlCleaner: value);

  static String? _getCountryCode(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.countryCode;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setCountryCode(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    String? value,
  ) => root.copyWith(countryCode: value);

  static String? _getChannelSlug(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.channelSlug;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setChannelSlug(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    String? value,
  ) => root.copyWith(channelSlug: value);

  static List<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels> _getChannels(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.channels;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setChannels(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    List<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels> value,
  ) => root.copyWith(channels: value);

  static List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>? _getParsers(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.parsers;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setParsers(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>? value,
  ) => root.copyWith(parsers: value);

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate? _getTemplate(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.template;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setTemplate(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate? value,
  ) => root.copyWith(template: value);

  static DateTime _getCreatedAt(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.createdAt;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setCreatedAt(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    DateTime value,
  ) => root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
  ) => root.updatedAt;

  static GetAllUrlEndpointsDataGetAllUrlEndpoints _setUpdatedAt(
    GetAllUrlEndpointsDataGetAllUrlEndpoints root,
    DateTime value,
  ) => root.copyWith(updatedAt: value);
}

/// Typed field descriptors over [GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerFields.all`.
abstract final class GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerFields {
  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
    String?
  >
  cleanerName =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner, String?>(
        name: 'cleanerName',
        jsonKey: 'cleanerName',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner
            .cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
    List<String>?
  >
  whitelistParams =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
        List<String>?
      >(
        name: 'whitelistParams',
        jsonKey: 'whitelistParams',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner
            .whitelistParamsPointer,
        get: _getWhitelistParams,
        set: _setWhitelistParams,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
    List<String>?
  >
  blacklistParams =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
        List<String>?
      >(
        name: 'blacklistParams',
        jsonKey: 'blacklistParams',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner
            .blacklistParamsPointer,
        get: _getBlacklistParams,
        set: _setBlacklistParams,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
    Object?
  >
  appendParams =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner, Object?>(
        name: 'appendParams',
        jsonKey: 'appendParams',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner
            .appendParamsPointer,
        get: _getAppendParams,
        set: _setAppendParams,
      );

  static final List<
    ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner, Object?>
  >
  all = List.unmodifiable([
    cleanerName.asObject,
    whitelistParams.asObject,
    blacklistParams.asObject,
    appendParams.asObject,
  ]);

  static String? _getCleanerName(
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner root,
  ) => root.cleanerName;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner _setCleanerName(
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner root,
    String? value,
  ) => root.copyWith(cleanerName: value);

  static List<String>? _getWhitelistParams(
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner root,
  ) => root.whitelistParams;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner _setWhitelistParams(
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner root,
    List<String>? value,
  ) => root.copyWith(whitelistParams: value);

  static List<String>? _getBlacklistParams(
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner root,
  ) => root.blacklistParams;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner _setBlacklistParams(
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner root,
    List<String>? value,
  ) => root.copyWith(blacklistParams: value);

  static Object? _getAppendParams(
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner root,
  ) => root.appendParams;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner _setAppendParams(
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner root,
    Object? value,
  ) => root.copyWith(appendParams: value);
}

/// Typed field descriptors over [GetAllUrlEndpointsDataGetAllUrlEndpointsChannels] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsFields.all`.
abstract final class GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsFields {
  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsChannels,
    String
  >
  id = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsChannels.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsChannels,
    String
  >
  code = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels, String>(
    name: 'code',
    jsonKey: 'code',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsChannels.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static final List<
    ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels, Object?>
  >
  all = List.unmodifiable([id.asObject, code.asObject]);

  static String _getId(GetAllUrlEndpointsDataGetAllUrlEndpointsChannels root) =>
      root.id;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsChannels _setId(
    GetAllUrlEndpointsDataGetAllUrlEndpointsChannels root,
    String value,
  ) => root.copyWith(id: value);

  static String _getCode(
    GetAllUrlEndpointsDataGetAllUrlEndpointsChannels root,
  ) => root.code;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsChannels _setCode(
    GetAllUrlEndpointsDataGetAllUrlEndpointsChannels root,
    String value,
  ) => root.copyWith(code: value);
}

/// Typed field descriptors over [GetAllUrlEndpointsDataGetAllUrlEndpointsParsers] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetAllUrlEndpointsDataGetAllUrlEndpointsParsersFields.all`.
abstract final class GetAllUrlEndpointsDataGetAllUrlEndpointsParsersFields {
  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
    String
  >
  id = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
    ParserType
  >
  type =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, ParserType>(
        name: 'type',
        jsonKey: 'type',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
    List<String>
  >
  parents =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        List<String>
      >(
        name: 'parents',
        jsonKey: 'parents',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.parentsPointer,
        get: _getParents,
        set: _setParents,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
    List<String>?
  >
  selectors =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        List<String>?
      >(
        name: 'selectors',
        jsonKey: 'selectors',
        pointer:
            GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.selectorsPointer,
        get: _getSelectors,
        set: _setSelectors,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
    String?
  >
  cleanerName =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, String?>(
        name: 'cleanerName',
        jsonKey: 'cleanerName',
        pointer:
            GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
    bool?
  >
  multiple =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, bool?>(
        name: 'multiple',
        jsonKey: 'multiple',
        pointer:
            GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.multiplePointer,
        get: _getMultiple,
        set: _setMultiple,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
    bool?
  >
  isPrivate =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, bool?>(
        name: 'isPrivate',
        jsonKey: 'isPrivate',
        pointer:
            GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.isPrivatePointer,
        get: _getIsPrivate,
        set: _setIsPrivate,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
    bool?
  >
  unwrapOutput =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, bool?>(
        name: 'unwrapOutput',
        jsonKey: 'unwrapOutput',
        pointer:
            GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.unwrapOutputPointer,
        get: _getUnwrapOutput,
        set: _setUnwrapOutput,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
    bool?
  >
  hideFields =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, bool?>(
        name: 'hideFields',
        jsonKey: 'hideFields',
        pointer:
            GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.hideFieldsPointer,
        get: _getHideFields,
        set: _setHideFields,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
    Object?
  >
  parserOptions =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>(
        name: 'parserOptions',
        jsonKey: 'parserOptions',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers
            .parserOptionsPointer,
        get: _getParserOptions,
        set: _setParserOptions,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
    Object?
  >
  transformationOptions =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>(
        name: 'transformationOptions',
        jsonKey: 'transformationOptions',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers
            .transformationOptionsPointer,
        get: _getTransformationOptions,
        set: _setTransformationOptions,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
    Object?
  >
  filteringOptions =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>(
        name: 'filteringOptions',
        jsonKey: 'filteringOptions',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers
            .filteringOptionsPointer,
        get: _getFilteringOptions,
        set: _setFilteringOptions,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
    bool?
  >
  isRequired =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, bool?>(
        name: 'isRequired',
        jsonKey: 'isRequired',
        pointer:
            GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.isRequiredPointer,
        get: _getIsRequired,
        set: _setIsRequired,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange?
  >
  range =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange?
      >(
        name: 'range',
        jsonKey: 'range',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.rangePointer,
        get: _getRange,
        set: _setRange,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions?
  >
  cleaningOptions =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions?
      >(
        name: 'cleaningOptions',
        jsonKey: 'cleaningOptions',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsers
            .cleaningOptionsPointer,
        get: _getCleaningOptions,
        set: _setCleaningOptions,
      );

  static final List<
    ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers, Object?>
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

  static String _getId(GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root) =>
      root.id;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setId(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    String value,
  ) => root.copyWith(id: value);

  static ParserType _getType(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.type;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setType(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    ParserType value,
  ) => root.copyWith(type: value);

  static List<String> _getParents(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.parents;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setParents(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    List<String> value,
  ) => root.copyWith(parents: value);

  static List<String>? _getSelectors(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.selectors;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setSelectors(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    List<String>? value,
  ) => root.copyWith(selectors: value);

  static String? _getCleanerName(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.cleanerName;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setCleanerName(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    String? value,
  ) => root.copyWith(cleanerName: value);

  static bool? _getMultiple(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.multiple;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setMultiple(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    bool? value,
  ) => root.copyWith(multiple: value);

  static bool? _getIsPrivate(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.isPrivate;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setIsPrivate(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    bool? value,
  ) => root.copyWith(isPrivate: value);

  static bool? _getUnwrapOutput(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.unwrapOutput;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setUnwrapOutput(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    bool? value,
  ) => root.copyWith(unwrapOutput: value);

  static bool? _getHideFields(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.hideFields;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setHideFields(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    bool? value,
  ) => root.copyWith(hideFields: value);

  static Object? _getParserOptions(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.parserOptions;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setParserOptions(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    Object? value,
  ) => root.copyWith(parserOptions: value);

  static Object? _getTransformationOptions(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.transformationOptions;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers
  _setTransformationOptions(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    Object? value,
  ) => root.copyWith(transformationOptions: value);

  static Object? _getFilteringOptions(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.filteringOptions;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setFilteringOptions(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    Object? value,
  ) => root.copyWith(filteringOptions: value);

  static bool? _getIsRequired(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.isRequired;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setIsRequired(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    bool? value,
  ) => root.copyWith(isRequired: value);

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange? _getRange(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
  ) => root.range;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setRange(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange? value,
  ) => root.copyWith(range: value);

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions?
  _getCleaningOptions(GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root) =>
      root.cleaningOptions;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsers _setCleaningOptions(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers root,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions? value,
  ) => root.copyWith(cleaningOptions: value);
}

/// Typed field descriptors over [GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeFields.all`.
abstract final class GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeFields {
  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
    int
  >
  start =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange, int>(
        name: 'start',
        jsonKey: 'start',
        pointer:
            GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.startPointer,
        get: _getStart,
        set: _setStart,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
    int?
  >
  end = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange, int?>(
    name: 'end',
    jsonKey: 'end',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.endPointer,
    get: _getEnd,
    set: _setEnd,
  );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
    int?
  >
  limit =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange, int?>(
        name: 'limit',
        jsonKey: 'limit',
        pointer:
            GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.limitPointer,
        get: _getLimit,
        set: _setLimit,
      );

  static final List<
    ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange, Object?>
  >
  all = List.unmodifiable([start.asObject, end.asObject, limit.asObject]);

  static int _getStart(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange root,
  ) => root.start;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange _setStart(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange root,
    int value,
  ) => root.copyWith(start: value);

  static int? _getEnd(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange root,
  ) => root.end;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange _setEnd(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange root,
    int? value,
  ) => root.copyWith(end: value);

  static int? _getLimit(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange root,
  ) => root.limit;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange _setLimit(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange root,
    int? value,
  ) => root.copyWith(limit: value);
}

/// Typed field descriptors over [GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsFields.all`.
abstract final class GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsFields {
  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    CleanerType?
  >
  type =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        CleanerType?
      >(
        name: 'type',
        jsonKey: 'type',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    double?
  >
  divideBy =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        double?
      >(
        name: 'divideBy',
        jsonKey: 'divideBy',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .divideByPointer,
        get: _getDivideBy,
        set: _setDivideBy,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    double?
  >
  multiplyBy =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        double?
      >(
        name: 'multiplyBy',
        jsonKey: 'multiplyBy',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .multiplyByPointer,
        get: _getMultiplyBy,
        set: _setMultiplyBy,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    bool?
  >
  rejectZero =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        bool?
      >(
        name: 'rejectZero',
        jsonKey: 'rejectZero',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .rejectZeroPointer,
        get: _getRejectZero,
        set: _setRejectZero,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    String?
  >
  rejectPrefix =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        String?
      >(
        name: 'rejectPrefix',
        jsonKey: 'rejectPrefix',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .rejectPrefixPointer,
        get: _getRejectPrefix,
        set: _setRejectPrefix,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    String?
  >
  rejectContains =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        String?
      >(
        name: 'rejectContains',
        jsonKey: 'rejectContains',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .rejectContainsPointer,
        get: _getRejectContains,
        set: _setRejectContains,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    bool?
  >
  mapKeyValue =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        bool?
      >(
        name: 'mapKeyValue',
        jsonKey: 'mapKeyValue',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .mapKeyValuePointer,
        get: _getMapKeyValue,
        set: _setMapKeyValue,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    List<String>?
  >
  extractFields =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        List<String>?
      >(
        name: 'extractFields',
        jsonKey: 'extractFields',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .extractFieldsPointer,
        get: _getExtractFields,
        set: _setExtractFields,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    String?
  >
  mapKeyField =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        String?
      >(
        name: 'mapKeyField',
        jsonKey: 'mapKeyField',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .mapKeyFieldPointer,
        get: _getMapKeyField,
        set: _setMapKeyField,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    String?
  >
  mapValueField =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        String?
      >(
        name: 'mapValueField',
        jsonKey: 'mapValueField',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .mapValueFieldPointer,
        get: _getMapValueField,
        set: _setMapValueField,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    String?
  >
  matchUrlParam =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        String?
      >(
        name: 'matchUrlParam',
        jsonKey: 'matchUrlParam',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .matchUrlParamPointer,
        get: _getMatchUrlParam,
        set: _setMatchUrlParam,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    bool?
  >
  multiple =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        bool?
      >(
        name: 'multiple',
        jsonKey: 'multiple',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .multiplePointer,
        get: _getMultiple,
        set: _setMultiple,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    int?
  >
  nth =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        int?
      >(
        name: 'nth',
        jsonKey: 'nth',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .nthPointer,
        get: _getNth,
        set: _setNth,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    String?
  >
  cleanerName =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        String?
      >(
        name: 'cleanerName',
        jsonKey: 'cleanerName',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
            .cleanerNamePointer,
        get: _getCleanerName,
        set: _setCleanerName,
      );

  static final List<
    ZorphyField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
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
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.type;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setType(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    CleanerType? value,
  ) => root.copyWith(type: value);

  static double? _getDivideBy(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.divideBy;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setDivideBy(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    double? value,
  ) => root.copyWith(divideBy: value);

  static double? _getMultiplyBy(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.multiplyBy;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setMultiplyBy(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    double? value,
  ) => root.copyWith(multiplyBy: value);

  static bool? _getRejectZero(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.rejectZero;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setRejectZero(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    bool? value,
  ) => root.copyWith(rejectZero: value);

  static String? _getRejectPrefix(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.rejectPrefix;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setRejectPrefix(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(rejectPrefix: value);

  static String? _getRejectContains(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.rejectContains;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setRejectContains(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(rejectContains: value);

  static bool? _getMapKeyValue(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.mapKeyValue;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setMapKeyValue(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    bool? value,
  ) => root.copyWith(mapKeyValue: value);

  static List<String>? _getExtractFields(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.extractFields;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setExtractFields(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    List<String>? value,
  ) => root.copyWith(extractFields: value);

  static String? _getMapKeyField(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.mapKeyField;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setMapKeyField(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(mapKeyField: value);

  static String? _getMapValueField(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.mapValueField;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setMapValueField(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(mapValueField: value);

  static String? _getMatchUrlParam(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.matchUrlParam;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setMatchUrlParam(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(matchUrlParam: value);

  static bool? _getMultiple(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.multiple;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setMultiple(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    bool? value,
  ) => root.copyWith(multiple: value);

  static int? _getNth(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.nth;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions _setNth(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    int? value,
  ) => root.copyWith(nth: value);

  static String? _getCleanerName(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
  ) => root.cleanerName;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  _setCleanerName(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions root,
    String? value,
  ) => root.copyWith(cleanerName: value);
}

/// Typed field descriptors over [GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateFields.all`.
abstract final class GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateFields {
  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
    String
  >
  id = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, String>(
    name: 'id',
    jsonKey: 'id',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.idPointer,
    get: _getId,
    set: _setId,
  );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
    String
  >
  type = ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, String>(
    name: 'type',
    jsonKey: 'type',
    pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.typePointer,
    get: _getType,
    set: _setType,
  );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
    String?
  >
  skuRegex =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, String?>(
        name: 'skuRegex',
        jsonKey: 'skuRegex',
        pointer:
            GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.skuRegexPointer,
        get: _getSkuRegex,
        set: _setSkuRegex,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
    String?
  >
  slugRegex =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, String?>(
        name: 'slugRegex',
        jsonKey: 'slugRegex',
        pointer:
            GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.slugRegexPointer,
        get: _getSlugRegex,
        set: _setSlugRegex,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
    String?
  >
  productIdRegex =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, String?>(
        name: 'productIdRegex',
        jsonKey: 'productIdRegex',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate
            .productIdRegexPointer,
        get: _getProductIdRegex,
        set: _setProductIdRegex,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
    String?
  >
  identifierRegex =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, String?>(
        name: 'identifierRegex',
        jsonKey: 'identifierRegex',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate
            .identifierRegexPointer,
        get: _getIdentifierRegex,
        set: _setIdentifierRegex,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
    String?
  >
  categorySlugRegex =
      ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, String?>(
        name: 'categorySlugRegex',
        jsonKey: 'categorySlugRegex',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate
            .categorySlugRegexPointer,
        get: _getCategorySlugRegex,
        set: _setCategorySlugRegex,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig?
  >
  channelConfig =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig?
      >(
        name: 'channelConfig',
        jsonKey: 'channelConfig',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate
            .channelConfigPointer,
        get: _getChannelConfig,
        set: _setChannelConfig,
      );

  static final List<
    ZorphyField<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate, Object?>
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

  static String _getId(GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root) =>
      root.id;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate _setId(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
    String value,
  ) => root.copyWith(id: value);

  static String _getType(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
  ) => root.type;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate _setType(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
    String value,
  ) => root.copyWith(type: value);

  static String? _getSkuRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
  ) => root.skuRegex;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate _setSkuRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
    String? value,
  ) => root.copyWith(skuRegex: value);

  static String? _getSlugRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
  ) => root.slugRegex;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate _setSlugRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
    String? value,
  ) => root.copyWith(slugRegex: value);

  static String? _getProductIdRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
  ) => root.productIdRegex;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate _setProductIdRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
    String? value,
  ) => root.copyWith(productIdRegex: value);

  static String? _getIdentifierRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
  ) => root.identifierRegex;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate _setIdentifierRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
    String? value,
  ) => root.copyWith(identifierRegex: value);

  static String? _getCategorySlugRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
  ) => root.categorySlugRegex;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate _setCategorySlugRegex(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
    String? value,
  ) => root.copyWith(categorySlugRegex: value);

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig?
  _getChannelConfig(GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root) =>
      root.channelConfig;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate _setChannelConfig(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate root,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig? value,
  ) => root.copyWith(channelConfig: value);
}

/// Typed field descriptors over [GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigFields.all`.
abstract final class GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigFields {
  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
    String
  >
  id =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
        String
      >(
        name: 'id',
        jsonKey: 'id',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
            .idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
    String
  >
  website =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
        String
      >(
        name: 'website',
        jsonKey: 'website',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
            .websitePointer,
        get: _getWebsite,
        set: _setWebsite,
      );

  static const ZorphyField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
    String?
  >
  displayName =
      ZorphyField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
        String?
      >(
        name: 'displayName',
        jsonKey: 'displayName',
        pointer: GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
            .displayNamePointer,
        get: _getDisplayName,
        set: _setDisplayName,
      );

  static final List<
    ZorphyField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
      Object?
    >
  >
  all = List.unmodifiable([
    id.asObject,
    website.asObject,
    displayName.asObject,
  ]);

  static String _getId(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig root,
  ) => root.id;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig _setId(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig root,
    String value,
  ) => root.copyWith(id: value);

  static String _getWebsite(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig root,
  ) => root.website;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
  _setWebsite(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig root,
    String value,
  ) => root.copyWith(website: value);

  static String? _getDisplayName(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig root,
  ) => root.displayName;

  static GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
  _setDisplayName(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig root,
    String? value,
  ) => root.copyWith(displayName: value);
}

/// The reflection-free value descriptor for [GetAllUrlEndpointsData] (arrrrny/zorphy#1167).
final class _GetAllUrlEndpointsDataDescriptor
    implements ZorphyValueDescriptor<GetAllUrlEndpointsData> {
  const _GetAllUrlEndpointsDataDescriptor._();

  static final List<ZorphyDescriptorField<GetAllUrlEndpointsData, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetAllUrlEndpointsData, Object?>(
      'getAllUrlEndpoints',
      (entity) => entity.getAllUrlEndpoints,
      (entity, value) => entity.copyWith(
        getAllUrlEndpoints:
            value as List<GetAllUrlEndpointsDataGetAllUrlEndpoints>,
      ),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetAllUrlEndpointsData.getAllUrlEndpointsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetAllUrlEndpointsData.getAllUrlEndpointsPointer,
  ];

  String get typeName {
    return 'GetAllUrlEndpointsData';
  }

  List<ZorphyDescriptorField<GetAllUrlEndpointsData, Object?>> get fields {
    return [
      ZorphyDescriptorField<GetAllUrlEndpointsData, Object?>(
        'getAllUrlEndpoints',
        (entity) => entity.getAllUrlEndpoints,
        (entity, value) => entity.copyWith(
          getAllUrlEndpoints:
              value as List<GetAllUrlEndpointsDataGetAllUrlEndpoints>,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(GetAllUrlEndpointsData entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetAllUrlEndpointsData> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetAllUrlEndpointsData.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetAllUrlEndpointsData, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<GetAllUrlEndpointsData, Object?>?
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

/// The reflection-free value descriptor for [GetAllUrlEndpointsDataGetAllUrlEndpoints] (arrrrny/zorphy#1167).
final class _GetAllUrlEndpointsDataGetAllUrlEndpointsDescriptor
    implements ZorphyValueDescriptor<GetAllUrlEndpointsDataGetAllUrlEndpoints> {
  const _GetAllUrlEndpointsDataGetAllUrlEndpointsDescriptor._();

  static final List<
    ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'urlPattern',
      (entity) => entity.urlPattern,
      (entity, value) => entity.copyWith(urlPattern: value as String),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'pathPatterns',
      (entity) => entity.pathPatterns,
      (entity, value) => entity.copyWith(pathPatterns: value as List<String>?),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'version',
      (entity) => entity.version,
      (entity, value) => entity.copyWith(version: value as int),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'channel',
      (entity) => entity.channel,
      (entity, value) => entity.copyWith(channel: value as UrlChannel?),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'priority',
      (entity) => entity.priority,
      (entity, value) => entity.copyWith(priority: value as int),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'patternType',
      (entity) => entity.patternType,
      (entity, value) => entity.copyWith(patternType: value as UrlPatternType),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'spaceEncoding',
      (entity) => entity.spaceEncoding,
      (entity, value) => entity.copyWith(spaceEncoding: value as SpaceEncoding),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'parameterMappings',
      (entity) => entity.parameterMappings,
      (entity, value) => entity.copyWith(parameterMappings: value),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'additionalParams',
      (entity) => entity.additionalParams,
      (entity, value) => entity.copyWith(additionalParams: value),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'queryFormat',
      (entity) => entity.queryFormat,
      (entity, value) => entity.copyWith(queryFormat: value as String?),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'maxQueryLength',
      (entity) => entity.maxQueryLength,
      (entity, value) => entity.copyWith(maxQueryLength: value as int?),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'isParsedOnClient',
      (entity) => entity.isParsedOnClient,
      (entity, value) => entity.copyWith(isParsedOnClient: value as bool),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'requiresHtml',
      (entity) => entity.requiresHtml,
      (entity, value) => entity.copyWith(requiresHtml: value as bool),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'pageType',
      (entity) => entity.pageType,
      (entity, value) => entity.copyWith(pageType: value as String?),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'useSparkUrlForParsing',
      (entity) => entity.useSparkUrlForParsing,
      (entity, value) => entity.copyWith(useSparkUrlForParsing: value as bool),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'forceRefresh',
      (entity) => entity.forceRefresh,
      (entity, value) => entity.copyWith(forceRefresh: value as bool),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'clientType',
      (entity) => entity.clientType,
      (entity, value) => entity.copyWith(clientType: value as HttpClientType?),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'userAgent',
      (entity) => entity.userAgent,
      (entity, value) => entity.copyWith(userAgent: value as UserAgentType?),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'globalSlots',
      (entity) => entity.globalSlots,
      (entity, value) => entity.copyWith(globalSlots: value),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'body',
      (entity) => entity.body,
      (entity, value) => entity.copyWith(body: value),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'headers',
      (entity) => entity.headers,
      (entity, value) => entity.copyWith(headers: value),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'cookies',
      (entity) => entity.cookies,
      (entity, value) => entity.copyWith(cookies: value),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'requestType',
      (entity) => entity.requestType,
      (entity, value) => entity.copyWith(requestType: value as RequestType?),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'responseType',
      (entity) => entity.responseType,
      (entity, value) =>
          entity.copyWith(responseType: value as HttpResponseType?),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'timeout',
      (entity) => entity.timeout,
      (entity, value) => entity.copyWith(timeout: value as int?),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'payloadType',
      (entity) => entity.payloadType,
      (entity, value) => entity.copyWith(payloadType: value as HttpPayload?),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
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
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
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
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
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
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'appendParams',
      (entity) =>
          entity.urlCleaner != null ? entity.urlCleaner!.appendParams : null,
      (entity, value) => entity.urlCleaner != null
          ? entity.copyWith(
              urlCleaner: entity.urlCleaner!.copyWith(appendParams: value),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'countryCode',
      (entity) => entity.countryCode,
      (entity, value) => entity.copyWith(countryCode: value as String?),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'channelSlug',
      (entity) => entity.channelSlug,
      (entity, value) => entity.copyWith(channelSlug: value as String?),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'channels',
      (entity) => entity.channels,
      (entity, value) => entity.copyWith(
        channels:
            value as List<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels>,
      ),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'parsers',
      (entity) => entity.parsers,
      (entity, value) => entity.copyWith(
        parsers:
            value as List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>?,
      ),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'id',
      (entity) => entity.template != null ? entity.template!.id : null,
      (entity, value) => entity.template != null
          ? entity.copyWith(
              template: entity.template!.copyWith(id: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'type',
      (entity) => entity.template != null ? entity.template!.type : null,
      (entity, value) => entity.template != null
          ? entity.copyWith(
              template: entity.template!.copyWith(type: value as String),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'skuRegex',
      (entity) => entity.template != null ? entity.template!.skuRegex : null,
      (entity, value) => entity.template != null
          ? entity.copyWith(
              template: entity.template!.copyWith(skuRegex: value as String?),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'slugRegex',
      (entity) => entity.template != null ? entity.template!.slugRegex : null,
      (entity, value) => entity.template != null
          ? entity.copyWith(
              template: entity.template!.copyWith(slugRegex: value as String?),
            )
          : entity,
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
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
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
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
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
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
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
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
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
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
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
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
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetAllUrlEndpointsDataGetAllUrlEndpoints.idPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.namePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.urlPatternPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.pathPatternsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.versionPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.channelPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.priorityPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.patternTypePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.spaceEncodingPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.parameterMappingsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.additionalParamsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.queryFormatPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.maxQueryLengthPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.isParsedOnClientPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.requiresHtmlPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.pageTypePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.useSparkUrlForParsingPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.forceRefreshPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.clientTypePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.userAgentPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.globalSlotsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.bodyPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.headersPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.cookiesPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.requestTypePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.responseTypePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.timeoutPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.payloadTypePointer,
    '/urlCleaner/cleanerName',
    '/urlCleaner/whitelistParams',
    '/urlCleaner/blacklistParams',
    '/urlCleaner/appendParams',
    GetAllUrlEndpointsDataGetAllUrlEndpoints.countryCodePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.channelSlugPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.channelsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.parsersPointer,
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
    GetAllUrlEndpointsDataGetAllUrlEndpoints.createdAtPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.updatedAtPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetAllUrlEndpointsDataGetAllUrlEndpoints.idPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.namePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.urlPatternPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.pathPatternsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.versionPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.channelPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.priorityPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.patternTypePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.spaceEncodingPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.parameterMappingsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.additionalParamsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.queryFormatPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.maxQueryLengthPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.isParsedOnClientPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.requiresHtmlPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.pageTypePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.useSparkUrlForParsingPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.forceRefreshPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.clientTypePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.userAgentPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.globalSlotsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.bodyPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.headersPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.cookiesPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.requestTypePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.responseTypePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.timeoutPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.payloadTypePointer,
    '/urlCleaner/cleanerName',
    '/urlCleaner/whitelistParams',
    '/urlCleaner/blacklistParams',
    '/urlCleaner/appendParams',
    GetAllUrlEndpointsDataGetAllUrlEndpoints.countryCodePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.channelSlugPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.channelsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.parsersPointer,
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
    GetAllUrlEndpointsDataGetAllUrlEndpoints.createdAtPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpoints.updatedAtPointer,
  ];

  String get typeName {
    return 'GetAllUrlEndpointsDataGetAllUrlEndpoints';
  }

  List<ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'urlPattern',
        (entity) => entity.urlPattern,
        (entity, value) => entity.copyWith(urlPattern: value as String),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'pathPatterns',
        (entity) => entity.pathPatterns,
        (entity, value) =>
            entity.copyWith(pathPatterns: value as List<String>?),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'version',
        (entity) => entity.version,
        (entity, value) => entity.copyWith(version: value as int),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'channel',
        (entity) => entity.channel,
        (entity, value) => entity.copyWith(channel: value as UrlChannel?),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'priority',
        (entity) => entity.priority,
        (entity, value) => entity.copyWith(priority: value as int),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'patternType',
        (entity) => entity.patternType,
        (entity, value) =>
            entity.copyWith(patternType: value as UrlPatternType),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'spaceEncoding',
        (entity) => entity.spaceEncoding,
        (entity, value) =>
            entity.copyWith(spaceEncoding: value as SpaceEncoding),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'parameterMappings',
        (entity) => entity.parameterMappings,
        (entity, value) => entity.copyWith(parameterMappings: value),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'additionalParams',
        (entity) => entity.additionalParams,
        (entity, value) => entity.copyWith(additionalParams: value),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'queryFormat',
        (entity) => entity.queryFormat,
        (entity, value) => entity.copyWith(queryFormat: value as String?),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'maxQueryLength',
        (entity) => entity.maxQueryLength,
        (entity, value) => entity.copyWith(maxQueryLength: value as int?),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'isParsedOnClient',
        (entity) => entity.isParsedOnClient,
        (entity, value) => entity.copyWith(isParsedOnClient: value as bool),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'requiresHtml',
        (entity) => entity.requiresHtml,
        (entity, value) => entity.copyWith(requiresHtml: value as bool),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'pageType',
        (entity) => entity.pageType,
        (entity, value) => entity.copyWith(pageType: value as String?),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'useSparkUrlForParsing',
        (entity) => entity.useSparkUrlForParsing,
        (entity, value) =>
            entity.copyWith(useSparkUrlForParsing: value as bool),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'forceRefresh',
        (entity) => entity.forceRefresh,
        (entity, value) => entity.copyWith(forceRefresh: value as bool),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'clientType',
        (entity) => entity.clientType,
        (entity, value) =>
            entity.copyWith(clientType: value as HttpClientType?),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'userAgent',
        (entity) => entity.userAgent,
        (entity, value) => entity.copyWith(userAgent: value as UserAgentType?),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'globalSlots',
        (entity) => entity.globalSlots,
        (entity, value) => entity.copyWith(globalSlots: value),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'body',
        (entity) => entity.body,
        (entity, value) => entity.copyWith(body: value),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'headers',
        (entity) => entity.headers,
        (entity, value) => entity.copyWith(headers: value),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'cookies',
        (entity) => entity.cookies,
        (entity, value) => entity.copyWith(cookies: value),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'requestType',
        (entity) => entity.requestType,
        (entity, value) => entity.copyWith(requestType: value as RequestType?),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'responseType',
        (entity) => entity.responseType,
        (entity, value) =>
            entity.copyWith(responseType: value as HttpResponseType?),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'timeout',
        (entity) => entity.timeout,
        (entity, value) => entity.copyWith(timeout: value as int?),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'payloadType',
        (entity) => entity.payloadType,
        (entity, value) => entity.copyWith(payloadType: value as HttpPayload?),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'urlCleaner',
        (entity) => entity.urlCleaner,
        (entity, value) => entity.copyWith(
          urlCleaner:
              value as GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner?,
        ),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'countryCode',
        (entity) => entity.countryCode,
        (entity, value) => entity.copyWith(countryCode: value as String?),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'channelSlug',
        (entity) => entity.channelSlug,
        (entity, value) => entity.copyWith(channelSlug: value as String?),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'channels',
        (entity) => entity.channels,
        (entity, value) => entity.copyWith(
          channels:
              value as List<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels>,
        ),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'parsers',
        (entity) => entity.parsers,
        (entity, value) => entity.copyWith(
          parsers:
              value as List<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>?,
        ),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'template',
        (entity) => entity.template,
        (entity, value) => entity.copyWith(
          template: value as GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate?,
        ),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
    ];
  }

  Map<String, Object?> toWire(GetAllUrlEndpointsDataGetAllUrlEndpoints entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetAllUrlEndpointsDataGetAllUrlEndpoints> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetAllUrlEndpointsDataGetAllUrlEndpoints.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<GetAllUrlEndpointsDataGetAllUrlEndpoints, Object?>?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetAllUrlEndpointsDataGetAllUrlEndpoints,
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

/// The reflection-free value descriptor for [GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner] (arrrrny/zorphy#1167).
final class _GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerDescriptor
    implements
        ZorphyValueDescriptor<
          GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner
        > {
  const _GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleanerDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
      Object?
    >(
      'cleanerName',
      (entity) => entity.cleanerName,
      (entity, value) => entity.copyWith(cleanerName: value as String?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
      Object?
    >(
      'whitelistParams',
      (entity) => entity.whitelistParams,
      (entity, value) =>
          entity.copyWith(whitelistParams: value as List<String>?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
      Object?
    >(
      'blacklistParams',
      (entity) => entity.blacklistParams,
      (entity, value) =>
          entity.copyWith(blacklistParams: value as List<String>?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
      Object?
    >(
      'appendParams',
      (entity) => entity.appendParams,
      (entity, value) => entity.copyWith(appendParams: value),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner.cleanerNamePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner.whitelistParamsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner.blacklistParamsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner.appendParamsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner.cleanerNamePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner.whitelistParamsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner.blacklistParamsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner.appendParamsPointer,
  ];

  String get typeName {
    return 'GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner';
  }

  List<
    ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
        Object?
      >(
        'cleanerName',
        (entity) => entity.cleanerName,
        (entity, value) => entity.copyWith(cleanerName: value as String?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
        Object?
      >(
        'whitelistParams',
        (entity) => entity.whitelistParams,
        (entity, value) =>
            entity.copyWith(whitelistParams: value as List<String>?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
        Object?
      >(
        'blacklistParams',
        (entity) => entity.blacklistParams,
        (entity, value) =>
            entity.copyWith(blacklistParams: value as List<String>?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
        Object?
      >(
        'appendParams',
        (entity) => entity.appendParams,
        (entity, value) => entity.copyWith(appendParams: value),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsUrlCleaner,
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

/// The reflection-free value descriptor for [GetAllUrlEndpointsDataGetAllUrlEndpointsChannels] (arrrrny/zorphy#1167).
final class _GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsDescriptor
    implements
        ZorphyValueDescriptor<
          GetAllUrlEndpointsDataGetAllUrlEndpointsChannels
        > {
  const _GetAllUrlEndpointsDataGetAllUrlEndpointsChannelsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsChannels,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsChannels,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsChannels,
      Object?
    >(
      'code',
      (entity) => entity.code,
      (entity, value) => entity.copyWith(code: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetAllUrlEndpointsDataGetAllUrlEndpointsChannels.idPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsChannels.codePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetAllUrlEndpointsDataGetAllUrlEndpointsChannels.idPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsChannels.codePointer,
  ];

  String get typeName {
    return 'GetAllUrlEndpointsDataGetAllUrlEndpointsChannels';
  }

  List<
    ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsChannels,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsChannels,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsChannels,
        Object?
      >(
        'code',
        (entity) => entity.code,
        (entity, value) => entity.copyWith(code: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetAllUrlEndpointsDataGetAllUrlEndpointsChannels entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetAllUrlEndpointsDataGetAllUrlEndpointsChannels>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsChannels.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsChannels,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsChannels,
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

/// The reflection-free value descriptor for [GetAllUrlEndpointsDataGetAllUrlEndpointsParsers] (arrrrny/zorphy#1167).
final class _GetAllUrlEndpointsDataGetAllUrlEndpointsParsersDescriptor
    implements
        ZorphyValueDescriptor<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers> {
  const _GetAllUrlEndpointsDataGetAllUrlEndpointsParsersDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
      Object?
    >(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as ParserType),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
      Object?
    >(
      'parents',
      (entity) => entity.parents,
      (entity, value) => entity.copyWith(parents: value as List<String>),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
      Object?
    >(
      'selectors',
      (entity) => entity.selectors,
      (entity, value) => entity.copyWith(selectors: value as List<String>?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
      Object?
    >(
      'cleanerName',
      (entity) => entity.cleanerName,
      (entity, value) => entity.copyWith(cleanerName: value as String?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
      Object?
    >(
      'multiple',
      (entity) => entity.multiple,
      (entity, value) => entity.copyWith(multiple: value as bool?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
      Object?
    >(
      'isPrivate',
      (entity) => entity.isPrivate,
      (entity, value) => entity.copyWith(isPrivate: value as bool?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
      Object?
    >(
      'unwrapOutput',
      (entity) => entity.unwrapOutput,
      (entity, value) => entity.copyWith(unwrapOutput: value as bool?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
      Object?
    >(
      'hideFields',
      (entity) => entity.hideFields,
      (entity, value) => entity.copyWith(hideFields: value as bool?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
      Object?
    >(
      'parserOptions',
      (entity) => entity.parserOptions,
      (entity, value) => entity.copyWith(parserOptions: value),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
      Object?
    >(
      'transformationOptions',
      (entity) => entity.transformationOptions,
      (entity, value) => entity.copyWith(transformationOptions: value),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
      Object?
    >(
      'filteringOptions',
      (entity) => entity.filteringOptions,
      (entity, value) => entity.copyWith(filteringOptions: value),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
      Object?
    >(
      'isRequired',
      (entity) => entity.isRequired,
      (entity, value) => entity.copyWith(isRequired: value as bool?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
      Object?
    >(
      'start',
      (entity) => entity.range != null ? entity.range!.start : null,
      (entity, value) => entity.range != null
          ? entity.copyWith(range: entity.range!.copyWith(start: value as int))
          : entity,
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
      Object?
    >(
      'end',
      (entity) => entity.range != null ? entity.range!.end : null,
      (entity, value) => entity.range != null
          ? entity.copyWith(range: entity.range!.copyWith(end: value as int?))
          : entity,
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
      Object?
    >(
      'limit',
      (entity) => entity.range != null ? entity.range!.limit : null,
      (entity, value) => entity.range != null
          ? entity.copyWith(range: entity.range!.copyWith(limit: value as int?))
          : entity,
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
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
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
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
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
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
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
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
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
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
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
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
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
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
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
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
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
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
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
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
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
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
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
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
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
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
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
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
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.idPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.typePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.parentsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.selectorsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.cleanerNamePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.multiplePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.isPrivatePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.unwrapOutputPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.hideFieldsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.parserOptionsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers
        .transformationOptionsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.filteringOptionsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.isRequiredPointer,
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
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.idPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.typePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.parentsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.selectorsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.cleanerNamePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.multiplePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.isPrivatePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.unwrapOutputPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.hideFieldsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.parserOptionsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers
        .transformationOptionsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.filteringOptionsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.isRequiredPointer,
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
    return 'GetAllUrlEndpointsDataGetAllUrlEndpointsParsers';
  }

  List<
    ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        Object?
      >(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as ParserType),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        Object?
      >(
        'parents',
        (entity) => entity.parents,
        (entity, value) => entity.copyWith(parents: value as List<String>),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        Object?
      >(
        'selectors',
        (entity) => entity.selectors,
        (entity, value) => entity.copyWith(selectors: value as List<String>?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        Object?
      >(
        'cleanerName',
        (entity) => entity.cleanerName,
        (entity, value) => entity.copyWith(cleanerName: value as String?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        Object?
      >(
        'multiple',
        (entity) => entity.multiple,
        (entity, value) => entity.copyWith(multiple: value as bool?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        Object?
      >(
        'isPrivate',
        (entity) => entity.isPrivate,
        (entity, value) => entity.copyWith(isPrivate: value as bool?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        Object?
      >(
        'unwrapOutput',
        (entity) => entity.unwrapOutput,
        (entity, value) => entity.copyWith(unwrapOutput: value as bool?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        Object?
      >(
        'hideFields',
        (entity) => entity.hideFields,
        (entity, value) => entity.copyWith(hideFields: value as bool?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        Object?
      >(
        'parserOptions',
        (entity) => entity.parserOptions,
        (entity, value) => entity.copyWith(parserOptions: value),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        Object?
      >(
        'transformationOptions',
        (entity) => entity.transformationOptions,
        (entity, value) => entity.copyWith(transformationOptions: value),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        Object?
      >(
        'filteringOptions',
        (entity) => entity.filteringOptions,
        (entity, value) => entity.copyWith(filteringOptions: value),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        Object?
      >(
        'isRequired',
        (entity) => entity.isRequired,
        (entity, value) => entity.copyWith(isRequired: value as bool?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        Object?
      >(
        'range',
        (entity) => entity.range,
        (entity, value) => entity.copyWith(
          range: value as GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange?,
        ),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
        Object?
      >(
        'cleaningOptions',
        (entity) => entity.cleaningOptions,
        (entity, value) => entity.copyWith(
          cleaningOptions:
              value
                  as GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions?,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetAllUrlEndpointsDataGetAllUrlEndpointsParsers>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsParsers.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsers,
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

/// The reflection-free value descriptor for [GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange] (arrrrny/zorphy#1167).
final class _GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeDescriptor
    implements
        ZorphyValueDescriptor<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange
        > {
  const _GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRangeDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
      Object?
    >(
      'start',
      (entity) => entity.start,
      (entity, value) => entity.copyWith(start: value as int),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
      Object?
    >(
      'end',
      (entity) => entity.end,
      (entity, value) => entity.copyWith(end: value as int?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
      Object?
    >(
      'limit',
      (entity) => entity.limit,
      (entity, value) => entity.copyWith(limit: value as int?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.startPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.endPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.limitPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.startPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.endPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.limitPointer,
  ];

  String get typeName {
    return 'GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange';
  }

  List<
    ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
        Object?
      >(
        'start',
        (entity) => entity.start,
        (entity, value) => entity.copyWith(start: value as int),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
        Object?
      >(
        'end',
        (entity) => entity.end,
        (entity, value) => entity.copyWith(end: value as int?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
        Object?
      >(
        'limit',
        (entity) => entity.limit,
        (entity, value) => entity.copyWith(limit: value as int?),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersRange,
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

/// The reflection-free value descriptor for [GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions] (arrrrny/zorphy#1167).
final class _GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsDescriptor
    implements
        ZorphyValueDescriptor<
          GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        > {
  const _GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptionsDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
      Object?
    >(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as CleanerType?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
      Object?
    >(
      'divideBy',
      (entity) => entity.divideBy,
      (entity, value) => entity.copyWith(divideBy: value as double?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
      Object?
    >(
      'multiplyBy',
      (entity) => entity.multiplyBy,
      (entity, value) => entity.copyWith(multiplyBy: value as double?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
      Object?
    >(
      'rejectZero',
      (entity) => entity.rejectZero,
      (entity, value) => entity.copyWith(rejectZero: value as bool?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
      Object?
    >(
      'rejectPrefix',
      (entity) => entity.rejectPrefix,
      (entity, value) => entity.copyWith(rejectPrefix: value as String?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
      Object?
    >(
      'rejectContains',
      (entity) => entity.rejectContains,
      (entity, value) => entity.copyWith(rejectContains: value as String?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
      Object?
    >(
      'mapKeyValue',
      (entity) => entity.mapKeyValue,
      (entity, value) => entity.copyWith(mapKeyValue: value as bool?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
      Object?
    >(
      'extractFields',
      (entity) => entity.extractFields,
      (entity, value) => entity.copyWith(extractFields: value as List<String>?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
      Object?
    >(
      'mapKeyField',
      (entity) => entity.mapKeyField,
      (entity, value) => entity.copyWith(mapKeyField: value as String?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
      Object?
    >(
      'mapValueField',
      (entity) => entity.mapValueField,
      (entity, value) => entity.copyWith(mapValueField: value as String?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
      Object?
    >(
      'matchUrlParam',
      (entity) => entity.matchUrlParam,
      (entity, value) => entity.copyWith(matchUrlParam: value as String?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
      Object?
    >(
      'multiple',
      (entity) => entity.multiple,
      (entity, value) => entity.copyWith(multiple: value as bool?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
      Object?
    >(
      'nth',
      (entity) => entity.nth,
      (entity, value) => entity.copyWith(nth: value as int?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
      Object?
    >(
      'cleanerName',
      (entity) => entity.cleanerName,
      (entity, value) => entity.copyWith(cleanerName: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions.typePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .divideByPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .multiplyByPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .rejectZeroPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .rejectPrefixPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .rejectContainsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .mapKeyValuePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .extractFieldsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .mapKeyFieldPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .mapValueFieldPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .matchUrlParamPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .multiplePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions.nthPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .cleanerNamePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions.typePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .divideByPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .multiplyByPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .rejectZeroPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .rejectPrefixPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .rejectContainsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .mapKeyValuePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .extractFieldsPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .mapKeyFieldPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .mapValueFieldPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .matchUrlParamPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .multiplePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions.nthPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
        .cleanerNamePointer,
  ];

  String get typeName {
    return 'GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions';
  }

  List<
    ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        Object?
      >(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as CleanerType?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        Object?
      >(
        'divideBy',
        (entity) => entity.divideBy,
        (entity, value) => entity.copyWith(divideBy: value as double?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        Object?
      >(
        'multiplyBy',
        (entity) => entity.multiplyBy,
        (entity, value) => entity.copyWith(multiplyBy: value as double?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        Object?
      >(
        'rejectZero',
        (entity) => entity.rejectZero,
        (entity, value) => entity.copyWith(rejectZero: value as bool?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        Object?
      >(
        'rejectPrefix',
        (entity) => entity.rejectPrefix,
        (entity, value) => entity.copyWith(rejectPrefix: value as String?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        Object?
      >(
        'rejectContains',
        (entity) => entity.rejectContains,
        (entity, value) => entity.copyWith(rejectContains: value as String?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        Object?
      >(
        'mapKeyValue',
        (entity) => entity.mapKeyValue,
        (entity, value) => entity.copyWith(mapKeyValue: value as bool?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        Object?
      >(
        'extractFields',
        (entity) => entity.extractFields,
        (entity, value) =>
            entity.copyWith(extractFields: value as List<String>?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        Object?
      >(
        'mapKeyField',
        (entity) => entity.mapKeyField,
        (entity, value) => entity.copyWith(mapKeyField: value as String?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        Object?
      >(
        'mapValueField',
        (entity) => entity.mapValueField,
        (entity, value) => entity.copyWith(mapValueField: value as String?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        Object?
      >(
        'matchUrlParam',
        (entity) => entity.matchUrlParam,
        (entity, value) => entity.copyWith(matchUrlParam: value as String?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        Object?
      >(
        'multiple',
        (entity) => entity.multiple,
        (entity, value) => entity.copyWith(multiple: value as bool?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        Object?
      >(
        'nth',
        (entity) => entity.nth,
        (entity, value) => entity.copyWith(nth: value as int?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
        Object?
      >(
        'cleanerName',
        (entity) => entity.cleanerName,
        (entity, value) => entity.copyWith(cleanerName: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsParsersCleaningOptions,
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

/// The reflection-free value descriptor for [GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate] (arrrrny/zorphy#1167).
final class _GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateDescriptor
    implements
        ZorphyValueDescriptor<
          GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate
        > {
  const _GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
      Object?
    >(
      'type',
      (entity) => entity.type,
      (entity, value) => entity.copyWith(type: value as String),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
      Object?
    >(
      'skuRegex',
      (entity) => entity.skuRegex,
      (entity, value) => entity.copyWith(skuRegex: value as String?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
      Object?
    >(
      'slugRegex',
      (entity) => entity.slugRegex,
      (entity, value) => entity.copyWith(slugRegex: value as String?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
      Object?
    >(
      'productIdRegex',
      (entity) => entity.productIdRegex,
      (entity, value) => entity.copyWith(productIdRegex: value as String?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
      Object?
    >(
      'identifierRegex',
      (entity) => entity.identifierRegex,
      (entity, value) => entity.copyWith(identifierRegex: value as String?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
      Object?
    >(
      'categorySlugRegex',
      (entity) => entity.categorySlugRegex,
      (entity, value) => entity.copyWith(categorySlugRegex: value as String?),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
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
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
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
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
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
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.idPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.typePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.skuRegexPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.slugRegexPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.productIdRegexPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.identifierRegexPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.categorySlugRegexPointer,
    '/channelConfig/id',
    '/channelConfig/website',
    '/channelConfig/displayName',
  ];

  static final List<String> _descriptorWirePointers = [
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.idPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.typePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.skuRegexPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.slugRegexPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.productIdRegexPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.identifierRegexPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.categorySlugRegexPointer,
    '/channelConfig/id',
    '/channelConfig/website',
    '/channelConfig/displayName',
  ];

  String get typeName {
    return 'GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate';
  }

  List<
    ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
        Object?
      >(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
        Object?
      >(
        'skuRegex',
        (entity) => entity.skuRegex,
        (entity, value) => entity.copyWith(skuRegex: value as String?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
        Object?
      >(
        'slugRegex',
        (entity) => entity.slugRegex,
        (entity, value) => entity.copyWith(slugRegex: value as String?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
        Object?
      >(
        'productIdRegex',
        (entity) => entity.productIdRegex,
        (entity, value) => entity.copyWith(productIdRegex: value as String?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
        Object?
      >(
        'identifierRegex',
        (entity) => entity.identifierRegex,
        (entity, value) => entity.copyWith(identifierRegex: value as String?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
        Object?
      >(
        'categorySlugRegex',
        (entity) => entity.categorySlugRegex,
        (entity, value) => entity.copyWith(categorySlugRegex: value as String?),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
        Object?
      >(
        'channelConfig',
        (entity) => entity.channelConfig,
        (entity, value) => entity.copyWith(
          channelConfig:
              value
                  as GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig?,
        ),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate>
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplate,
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

/// The reflection-free value descriptor for [GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig] (arrrrny/zorphy#1167).
final class _GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigDescriptor
    implements
        ZorphyValueDescriptor<
          GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
        > {
  const _GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfigDescriptor._();

  static final List<
    ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
      Object?
    >
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
      Object?
    >(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
      Object?
    >(
      'website',
      (entity) => entity.website,
      (entity, value) => entity.copyWith(website: value as String),
    )),
    (ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
      Object?
    >(
      'displayName',
      (entity) => entity.displayName,
      (entity, value) => entity.copyWith(displayName: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig.idPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
        .websitePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
        .displayNamePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig.idPointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
        .websitePointer,
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
        .displayNamePointer,
  ];

  String get typeName {
    return 'GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig';
  }

  List<
    ZorphyDescriptorField<
      GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
      Object?
    >
  >
  get fields {
    return [
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
        Object?
      >(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
        Object?
      >(
        'website',
        (entity) => entity.website,
        (entity, value) => entity.copyWith(website: value as String),
      ),
      ZorphyDescriptorField<
        GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
        Object?
      >(
        'displayName',
        (entity) => entity.displayName,
        (entity, value) => entity.copyWith(displayName: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig entity,
  ) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig
  >
  fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
    Object?
  >?
  fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<
    GetAllUrlEndpointsDataGetAllUrlEndpointsTemplateChannelConfig,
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
