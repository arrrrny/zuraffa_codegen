// dart format width=80
part of 'url_endpoint.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class UrlEndpoint
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  UrlEndpoint.fromTrusted({
    required this.id,
    this.channel,
    required this.priority,
    required this.urlPattern,
    required this.patternType,
    required this.spaceEncoding,
    this.parameterMappings,
    this.additionalParams,
    this.queryFormat,
    this.maxQueryLength,
    required this.isParsedOnClient,
    required this.name,
    List<String>? pathPatterns,
    required this.requiresHtml,
    this.urlCleaner,
    this.pagination,
    this.filtering,
    List<Parser>? parsers,
    this.clientType,
    this.userAgent,
    this.headers,
    this.globalSlots,
    this.cookies,
    this.body,
    this.requestType,
    this.responseType,
    this.pageType,
    this.timeout,
    required this.useSparkUrlForParsing,
    required this.forceRefresh,
    this.payloadType,
    this.template,
    required List<Channel> channels,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
    this.countryCode,
    this.channelSlug,
    List<UrlEndpointVersion>? versions,
  }) : pathPatterns = pathPatterns == null
           ? null
           : List<String>.unmodifiable(pathPatterns),
       parsers = parsers == null ? null : List<Parser>.unmodifiable(parsers),
       channels = List<Channel>.unmodifiable(channels),
       versions = versions == null
           ? null
           : List<UrlEndpointVersion>.unmodifiable(versions);

  final String id;

  final UrlChannel? channel;

  final int priority;

  final String urlPattern;

  final UrlPatternType patternType;

  final SpaceEncoding spaceEncoding;

  final Object? parameterMappings;

  final Object? additionalParams;

  final String? queryFormat;

  final int? maxQueryLength;

  final bool isParsedOnClient;

  final String name;

  final List<String>? pathPatterns;

  final bool requiresHtml;

  final UrlCleaner? urlCleaner;

  final Pagination? pagination;

  final Object? filtering;

  final List<Parser>? parsers;

  final HttpClientType? clientType;

  final UserAgentType? userAgent;

  final Object? headers;

  final Object? globalSlots;

  final Object? cookies;

  final Object? body;

  final RequestType? requestType;

  final HttpResponseType? responseType;

  final String? pageType;

  final int? timeout;

  final bool useSparkUrlForParsing;

  final bool forceRefresh;

  final HttpPayload? payloadType;

  final UrlTemplate? template;

  final List<Channel> channels;

  final DateTime createdAt;

  final DateTime updatedAt;

  final int version;

  final String? countryCode;

  final String? channelSlug;

  final List<UrlEndpointVersion>? versions;

  static const UrlEndpointLenses lenses = UrlEndpointLenses();

  static const ZorphySingleKeyDescriptor<UrlEndpoint> descriptor =
      _UrlEndpointDescriptor._();

  static const String idPointer = '/id';

  static const String channelPointer = '/channel';

  static const String priorityPointer = '/priority';

  static const String urlPatternPointer = '/urlPattern';

  static const String patternTypePointer = '/patternType';

  static const String spaceEncodingPointer = '/spaceEncoding';

  static const String parameterMappingsPointer = '/parameterMappings';

  static const String additionalParamsPointer = '/additionalParams';

  static const String queryFormatPointer = '/queryFormat';

  static const String maxQueryLengthPointer = '/maxQueryLength';

  static const String isParsedOnClientPointer = '/isParsedOnClient';

  static const String namePointer = '/name';

  static const String pathPatternsPointer = '/pathPatterns';

  static const String requiresHtmlPointer = '/requiresHtml';

  static const String urlCleanerPointer = '/urlCleaner';

  static const String paginationPointer = '/pagination';

  static const String filteringPointer = '/filtering';

  static const String parsersPointer = '/parsers';

  static const String clientTypePointer = '/clientType';

  static const String userAgentPointer = '/userAgent';

  static const String headersPointer = '/headers';

  static const String globalSlotsPointer = '/globalSlots';

  static const String cookiesPointer = '/cookies';

  static const String bodyPointer = '/body';

  static const String requestTypePointer = '/requestType';

  static const String responseTypePointer = '/responseType';

  static const String pageTypePointer = '/pageType';

  static const String timeoutPointer = '/timeout';

  static const String useSparkUrlForParsingPointer = '/useSparkUrlForParsing';

  static const String forceRefreshPointer = '/forceRefresh';

  static const String payloadTypePointer = '/payloadType';

  static const String templatePointer = '/template';

  static const String channelsPointer = '/channels';

  static const String createdAtPointer = '/createdAt';

  static const String updatedAtPointer = '/updatedAt';

  static const String versionPointer = '/version';

  static const String countryCodePointer = '/countryCode';

  static const String channelSlugPointer = '/channelSlug';

  static const String versionsPointer = '/versions';

  UrlEndpointCopyWith get copyWith => _UrlEndpointCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UrlEndpoint &&
        this.id == other.id &&
        this.channel == other.channel &&
        this.priority == other.priority &&
        this.urlPattern == other.urlPattern &&
        this.patternType == other.patternType &&
        this.spaceEncoding == other.spaceEncoding &&
        this.parameterMappings == other.parameterMappings &&
        this.additionalParams == other.additionalParams &&
        this.queryFormat == other.queryFormat &&
        this.maxQueryLength == other.maxQueryLength &&
        this.isParsedOnClient == other.isParsedOnClient &&
        this.name == other.name &&
        ZorphyCollections.equals(this.pathPatterns, other.pathPatterns) &&
        this.requiresHtml == other.requiresHtml &&
        this.urlCleaner == other.urlCleaner &&
        this.pagination == other.pagination &&
        this.filtering == other.filtering &&
        ZorphyCollections.equals(this.parsers, other.parsers) &&
        this.clientType == other.clientType &&
        this.userAgent == other.userAgent &&
        this.headers == other.headers &&
        this.globalSlots == other.globalSlots &&
        this.cookies == other.cookies &&
        this.body == other.body &&
        this.requestType == other.requestType &&
        this.responseType == other.responseType &&
        this.pageType == other.pageType &&
        this.timeout == other.timeout &&
        this.useSparkUrlForParsing == other.useSparkUrlForParsing &&
        this.forceRefresh == other.forceRefresh &&
        this.payloadType == other.payloadType &&
        this.template == other.template &&
        ZorphyCollections.equals(this.channels, other.channels) &&
        this.createdAt == other.createdAt &&
        this.updatedAt == other.updatedAt &&
        this.version == other.version &&
        this.countryCode == other.countryCode &&
        this.channelSlug == other.channelSlug &&
        ZorphyCollections.equals(this.versions, other.versions);
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    channel,
    priority,
    urlPattern,
    patternType,
    spaceEncoding,
    parameterMappings,
    additionalParams,
    queryFormat,
    maxQueryLength,
    isParsedOnClient,
    name,
    ZorphyCollections.hash(pathPatterns),
    requiresHtml,
    urlCleaner,
    pagination,
    filtering,
    ZorphyCollections.hash(parsers),
    clientType,
    userAgent,
    headers,
    globalSlots,
    cookies,
    body,
    requestType,
    responseType,
    pageType,
    timeout,
    useSparkUrlForParsing,
    forceRefresh,
    payloadType,
    template,
    ZorphyCollections.hash(channels),
    createdAt,
    updatedAt,
    version,
    countryCode,
    channelSlug,
    ZorphyCollections.hash(versions),
  ]);

  @override
  String toString() =>
      'UrlEndpoint(id: ${id}, channel: ${channel}, priority: ${priority}, urlPattern: ${urlPattern}, patternType: ${patternType}, spaceEncoding: ${spaceEncoding}, parameterMappings: ${parameterMappings}, additionalParams: ${additionalParams}, queryFormat: ${queryFormat}, maxQueryLength: ${maxQueryLength}, isParsedOnClient: ${isParsedOnClient}, name: ${name}, pathPatterns: ${pathPatterns}, requiresHtml: ${requiresHtml}, urlCleaner: ${urlCleaner}, pagination: ${pagination}, filtering: ${filtering}, parsers: ${parsers}, clientType: ${clientType}, userAgent: ${userAgent}, headers: ${headers}, globalSlots: ${globalSlots}, cookies: ${cookies}, body: ${body}, requestType: ${requestType}, responseType: ${responseType}, pageType: ${pageType}, timeout: ${timeout}, useSparkUrlForParsing: ${useSparkUrlForParsing}, forceRefresh: ${forceRefresh}, payloadType: ${payloadType}, template: ${template}, channels: ${channels}, createdAt: ${createdAt}, updatedAt: ${updatedAt}, version: ${version}, countryCode: ${countryCode}, channelSlug: ${channelSlug}, versions: ${versions})';

  String get principalKey => id;

  static ZorphyBoundaryResult<UrlEndpoint> fromWire(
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
      return BoundaryErr<UrlEndpoint>(
        targetType: 'UrlEndpoint',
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
          'channel',
          'priority',
          'urlPattern',
          'patternType',
          'spaceEncoding',
          'parameterMappings',
          'additionalParams',
          'queryFormat',
          'maxQueryLength',
          'isParsedOnClient',
          'name',
          'pathPatterns',
          'requiresHtml',
          'urlCleaner',
          'pagination',
          'filtering',
          'parsers',
          'clientType',
          'userAgent',
          'headers',
          'globalSlots',
          'cookies',
          'body',
          'requestType',
          'responseType',
          'pageType',
          'timeout',
          'useSparkUrlForParsing',
          'forceRefresh',
          'payloadType',
          'template',
          'channels',
          'createdAt',
          'updatedAt',
          'version',
          'countryCode',
          'channelSlug',
          'versions',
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
    final Object? raw_urlPattern = rawMap['urlPattern'];
    final String? _urlPattern = _boundaryAs<String>(
      raw_urlPattern,
      urlPatternPointer,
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
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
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
    final Object? raw_requiresHtml = rawMap['requiresHtml'];
    final bool? _requiresHtml = _boundaryAs<bool>(
      raw_requiresHtml,
      requiresHtmlPointer,
      violations,
    );
    final Object? raw_urlCleaner = rawMap['urlCleaner'];
    UrlCleaner? _urlCleaner;
    if (raw_urlCleaner != null) {
      final map_urlCleaner = _boundaryObject(
        raw_urlCleaner,
        urlCleanerPointer,
        violations,
      );
      if (map_urlCleaner != null) {
        UrlCleaner.fromWire(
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
    final Object? raw_pagination = rawMap['pagination'];
    Pagination? _pagination;
    if (raw_pagination != null) {
      final map_pagination = _boundaryObject(
        raw_pagination,
        paginationPointer,
        violations,
      );
      if (map_pagination != null) {
        Pagination.fromWire(
          map_pagination,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _pagination = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, paginationPointer),
          ),
        );
      }
    }
    final Object? raw_filtering = rawMap['filtering'];
    Object? _filtering;
    if (raw_filtering != null) {
      _filtering = _boundaryAs<Object>(
        raw_filtering,
        filteringPointer,
        violations,
      );
    }
    final Object? raw_parsers = rawMap['parsers'];
    List<Parser>? _parsers;
    if (raw_parsers != null) {
      final list_parsers = _boundaryList(
        raw_parsers,
        parsersPointer,
        violations,
      );
      if (list_parsers != null) {
        final decoded_parsers = <Parser>[];
        for (var i = 0; i < list_parsers.length; i++) {
          final path_parsers = parsersPointer + '[$i]';
          final element_parsers = _boundaryObject(
            list_parsers[i],
            path_parsers,
            violations,
          );
          if (element_parsers != null) {
            Parser.fromWire(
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
    final Object? raw_headers = rawMap['headers'];
    Object? _headers;
    if (raw_headers != null) {
      _headers = _boundaryAs<Object>(raw_headers, headersPointer, violations);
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
    final Object? raw_cookies = rawMap['cookies'];
    Object? _cookies;
    if (raw_cookies != null) {
      _cookies = _boundaryAs<Object>(raw_cookies, cookiesPointer, violations);
    }
    final Object? raw_body = rawMap['body'];
    Object? _body;
    if (raw_body != null) {
      _body = _boundaryAs<Object>(raw_body, bodyPointer, violations);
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
    final Object? raw_pageType = rawMap['pageType'];
    String? _pageType;
    if (raw_pageType != null) {
      _pageType = _boundaryAs<String>(
        raw_pageType,
        pageTypePointer,
        violations,
      );
    }
    final Object? raw_timeout = rawMap['timeout'];
    int? _timeout;
    if (raw_timeout != null) {
      _timeout = _boundaryAs<int>(raw_timeout, timeoutPointer, violations);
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
    final Object? raw_template = rawMap['template'];
    UrlTemplate? _template;
    if (raw_template != null) {
      final map_template = _boundaryObject(
        raw_template,
        templatePointer,
        violations,
      );
      if (map_template != null) {
        UrlTemplate.fromWire(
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
    final Object? raw_version = rawMap['version'];
    final int? _version = _boundaryAs<int>(
      raw_version,
      versionPointer,
      violations,
    );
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
    final Object? raw_versions = rawMap['versions'];
    List<UrlEndpointVersion>? _versions;
    if (raw_versions != null) {
      final list_versions = _boundaryList(
        raw_versions,
        versionsPointer,
        violations,
      );
      if (list_versions != null) {
        final decoded_versions = <UrlEndpointVersion>[];
        for (var i = 0; i < list_versions.length; i++) {
          final path_versions = versionsPointer + '[$i]';
          final element_versions = _boundaryObject(
            list_versions[i],
            path_versions,
            violations,
          );
          if (element_versions != null) {
            UrlEndpointVersion.fromWire(
              element_versions,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_versions.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_versions),
              ),
            );
          }
        }
        _versions = decoded_versions;
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UrlEndpoint>(
        targetType: 'UrlEndpoint',
        violations: violations,
      );
    }
    return BoundaryOk<UrlEndpoint>(
      UrlEndpoint.fromTrusted(
        id: _id!,
        channel: _channel,
        priority: _priority!,
        urlPattern: _urlPattern!,
        patternType: _patternType!,
        spaceEncoding: _spaceEncoding!,
        parameterMappings: _parameterMappings,
        additionalParams: _additionalParams,
        queryFormat: _queryFormat,
        maxQueryLength: _maxQueryLength,
        isParsedOnClient: _isParsedOnClient!,
        name: _name!,
        pathPatterns: _pathPatterns,
        requiresHtml: _requiresHtml!,
        urlCleaner: _urlCleaner,
        pagination: _pagination,
        filtering: _filtering,
        parsers: _parsers,
        clientType: _clientType,
        userAgent: _userAgent,
        headers: _headers,
        globalSlots: _globalSlots,
        cookies: _cookies,
        body: _body,
        requestType: _requestType,
        responseType: _responseType,
        pageType: _pageType,
        timeout: _timeout,
        useSparkUrlForParsing: _useSparkUrlForParsing!,
        forceRefresh: _forceRefresh!,
        payloadType: _payloadType,
        template: _template,
        channels: _channels!,
        createdAt: _createdAt!,
        updatedAt: _updatedAt!,
        version: _version!,
        countryCode: _countryCode,
        channelSlug: _channelSlug,
        versions: _versions,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UrlEndpoint',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    final _channel = this.channel;
    if (_channel != null) {
      map['channel'] = _channel.toWire();
    }
    map['priority'] = this.priority;
    map['urlPattern'] = this.urlPattern;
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
    map['name'] = this.name;
    final _pathPatterns = this.pathPatterns;
    if (_pathPatterns != null) {
      map['pathPatterns'] = _pathPatterns;
    }
    map['requiresHtml'] = this.requiresHtml;
    final _urlCleaner = this.urlCleaner;
    if (_urlCleaner != null) {
      map['urlCleaner'] = _urlCleaner.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _pagination = this.pagination;
    if (_pagination != null) {
      map['pagination'] = _pagination.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _filtering = this.filtering;
    if (_filtering != null) {
      map['filtering'] = _filtering;
    }
    final _parsers = this.parsers;
    if (_parsers != null) {
      map['parsers'] = _parsers
          .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
          .toList();
    }
    final _clientType = this.clientType;
    if (_clientType != null) {
      map['clientType'] = _clientType.toWire();
    }
    final _userAgent = this.userAgent;
    if (_userAgent != null) {
      map['userAgent'] = _userAgent.toWire();
    }
    final _headers = this.headers;
    if (_headers != null) {
      map['headers'] = _headers;
    }
    final _globalSlots = this.globalSlots;
    if (_globalSlots != null) {
      map['globalSlots'] = _globalSlots;
    }
    final _cookies = this.cookies;
    if (_cookies != null) {
      map['cookies'] = _cookies;
    }
    final _body = this.body;
    if (_body != null) {
      map['body'] = _body;
    }
    final _requestType = this.requestType;
    if (_requestType != null) {
      map['requestType'] = _requestType.toWire();
    }
    final _responseType = this.responseType;
    if (_responseType != null) {
      map['responseType'] = _responseType.toWire();
    }
    final _pageType = this.pageType;
    if (_pageType != null) {
      map['pageType'] = _pageType;
    }
    final _timeout = this.timeout;
    if (_timeout != null) {
      map['timeout'] = _timeout;
    }
    map['useSparkUrlForParsing'] = this.useSparkUrlForParsing;
    map['forceRefresh'] = this.forceRefresh;
    final _payloadType = this.payloadType;
    if (_payloadType != null) {
      map['payloadType'] = _payloadType.toWire();
    }
    final _template = this.template;
    if (_template != null) {
      map['template'] = _template.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    map['channels'] = this.channels
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['createdAt'] = this.createdAt.toIso8601String();
    map['updatedAt'] = this.updatedAt.toIso8601String();
    map['version'] = this.version;
    final _countryCode = this.countryCode;
    if (_countryCode != null) {
      map['countryCode'] = _countryCode;
    }
    final _channelSlug = this.channelSlug;
    if (_channelSlug != null) {
      map['channelSlug'] = _channelSlug;
    }
    final _versions = this.versions;
    if (_versions != null) {
      map['versions'] = _versions
          .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
          .toList();
    }
    return map;
  }

  static ZorphyBoundaryResult<UrlEndpoint> fromJson(Map<String, dynamic> json) {
    return UrlEndpoint.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UrlEndpoint].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UrlEndpoint, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      channelPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: channelPointer,
        get: (root) => root.channel,
        set: (root, value) => root.copyWith(channel: value as UrlChannel?),
      ),
      priorityPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: priorityPointer,
        get: (root) => root.priority,
        set: (root, value) => root.copyWith(priority: value as int),
      ),
      urlPatternPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: urlPatternPointer,
        get: (root) => root.urlPattern,
        set: (root, value) => root.copyWith(urlPattern: value as String),
      ),
      patternTypePointer => ZorphyLens<UrlEndpoint, Object?>(
        path: patternTypePointer,
        get: (root) => root.patternType,
        set: (root, value) =>
            root.copyWith(patternType: value as UrlPatternType),
      ),
      spaceEncodingPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: spaceEncodingPointer,
        get: (root) => root.spaceEncoding,
        set: (root, value) =>
            root.copyWith(spaceEncoding: value as SpaceEncoding),
      ),
      parameterMappingsPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: parameterMappingsPointer,
        get: (root) => root.parameterMappings,
        set: (root, value) => root.copyWith(parameterMappings: value),
      ),
      additionalParamsPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: additionalParamsPointer,
        get: (root) => root.additionalParams,
        set: (root, value) => root.copyWith(additionalParams: value),
      ),
      queryFormatPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: queryFormatPointer,
        get: (root) => root.queryFormat,
        set: (root, value) => root.copyWith(queryFormat: value as String?),
      ),
      maxQueryLengthPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: maxQueryLengthPointer,
        get: (root) => root.maxQueryLength,
        set: (root, value) => root.copyWith(maxQueryLength: value as int?),
      ),
      isParsedOnClientPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: isParsedOnClientPointer,
        get: (root) => root.isParsedOnClient,
        set: (root, value) => root.copyWith(isParsedOnClient: value as bool),
      ),
      namePointer => ZorphyLens<UrlEndpoint, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      pathPatternsPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: pathPatternsPointer,
        get: (root) => root.pathPatterns,
        set: (root, value) =>
            root.copyWith(pathPatterns: value as List<String>?),
      ),
      requiresHtmlPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: requiresHtmlPointer,
        get: (root) => root.requiresHtml,
        set: (root, value) => root.copyWith(requiresHtml: value as bool),
      ),
      urlCleanerPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: urlCleanerPointer,
        get: (root) => root.urlCleaner,
        set: (root, value) => root.copyWith(urlCleaner: value as UrlCleaner?),
      ),
      paginationPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: paginationPointer,
        get: (root) => root.pagination,
        set: (root, value) => root.copyWith(pagination: value as Pagination?),
      ),
      filteringPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: filteringPointer,
        get: (root) => root.filtering,
        set: (root, value) => root.copyWith(filtering: value),
      ),
      parsersPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: parsersPointer,
        get: (root) => root.parsers,
        set: (root, value) => root.copyWith(parsers: value as List<Parser>?),
      ),
      clientTypePointer => ZorphyLens<UrlEndpoint, Object?>(
        path: clientTypePointer,
        get: (root) => root.clientType,
        set: (root, value) =>
            root.copyWith(clientType: value as HttpClientType?),
      ),
      userAgentPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: userAgentPointer,
        get: (root) => root.userAgent,
        set: (root, value) => root.copyWith(userAgent: value as UserAgentType?),
      ),
      headersPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: headersPointer,
        get: (root) => root.headers,
        set: (root, value) => root.copyWith(headers: value),
      ),
      globalSlotsPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: globalSlotsPointer,
        get: (root) => root.globalSlots,
        set: (root, value) => root.copyWith(globalSlots: value),
      ),
      cookiesPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: cookiesPointer,
        get: (root) => root.cookies,
        set: (root, value) => root.copyWith(cookies: value),
      ),
      bodyPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: bodyPointer,
        get: (root) => root.body,
        set: (root, value) => root.copyWith(body: value),
      ),
      requestTypePointer => ZorphyLens<UrlEndpoint, Object?>(
        path: requestTypePointer,
        get: (root) => root.requestType,
        set: (root, value) => root.copyWith(requestType: value as RequestType?),
      ),
      responseTypePointer => ZorphyLens<UrlEndpoint, Object?>(
        path: responseTypePointer,
        get: (root) => root.responseType,
        set: (root, value) =>
            root.copyWith(responseType: value as HttpResponseType?),
      ),
      pageTypePointer => ZorphyLens<UrlEndpoint, Object?>(
        path: pageTypePointer,
        get: (root) => root.pageType,
        set: (root, value) => root.copyWith(pageType: value as String?),
      ),
      timeoutPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: timeoutPointer,
        get: (root) => root.timeout,
        set: (root, value) => root.copyWith(timeout: value as int?),
      ),
      useSparkUrlForParsingPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: useSparkUrlForParsingPointer,
        get: (root) => root.useSparkUrlForParsing,
        set: (root, value) =>
            root.copyWith(useSparkUrlForParsing: value as bool),
      ),
      forceRefreshPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: forceRefreshPointer,
        get: (root) => root.forceRefresh,
        set: (root, value) => root.copyWith(forceRefresh: value as bool),
      ),
      payloadTypePointer => ZorphyLens<UrlEndpoint, Object?>(
        path: payloadTypePointer,
        get: (root) => root.payloadType,
        set: (root, value) => root.copyWith(payloadType: value as HttpPayload?),
      ),
      templatePointer => ZorphyLens<UrlEndpoint, Object?>(
        path: templatePointer,
        get: (root) => root.template,
        set: (root, value) => root.copyWith(template: value as UrlTemplate?),
      ),
      channelsPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: channelsPointer,
        get: (root) => root.channels,
        set: (root, value) => root.copyWith(channels: value as List<Channel>),
      ),
      createdAtPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: createdAtPointer,
        get: (root) => root.createdAt,
        set: (root, value) => root.copyWith(createdAt: value as DateTime),
      ),
      updatedAtPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: updatedAtPointer,
        get: (root) => root.updatedAt,
        set: (root, value) => root.copyWith(updatedAt: value as DateTime),
      ),
      versionPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: versionPointer,
        get: (root) => root.version,
        set: (root, value) => root.copyWith(version: value as int),
      ),
      countryCodePointer => ZorphyLens<UrlEndpoint, Object?>(
        path: countryCodePointer,
        get: (root) => root.countryCode,
        set: (root, value) => root.copyWith(countryCode: value as String?),
      ),
      channelSlugPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: channelSlugPointer,
        get: (root) => root.channelSlug,
        set: (root, value) => root.copyWith(channelSlug: value as String?),
      ),
      versionsPointer => ZorphyLens<UrlEndpoint, Object?>(
        path: versionsPointer,
        get: (root) => root.versions,
        set: (root, value) =>
            root.copyWith(versions: value as List<UrlEndpointVersion>?),
      ),
      _ => null,
    };
  }
}

abstract interface class UrlEndpointCopyWith {
  UrlEndpoint call({
    String? id,
    Object? channel = _sentinel,
    int? priority,
    String? urlPattern,
    UrlPatternType? patternType,
    SpaceEncoding? spaceEncoding,
    Object? parameterMappings = _sentinel,
    Object? additionalParams = _sentinel,
    Object? queryFormat = _sentinel,
    Object? maxQueryLength = _sentinel,
    bool? isParsedOnClient,
    String? name,
    Object? pathPatterns = _sentinel,
    bool? requiresHtml,
    Object? urlCleaner = _sentinel,
    Object? pagination = _sentinel,
    Object? filtering = _sentinel,
    Object? parsers = _sentinel,
    Object? clientType = _sentinel,
    Object? userAgent = _sentinel,
    Object? headers = _sentinel,
    Object? globalSlots = _sentinel,
    Object? cookies = _sentinel,
    Object? body = _sentinel,
    Object? requestType = _sentinel,
    Object? responseType = _sentinel,
    Object? pageType = _sentinel,
    Object? timeout = _sentinel,
    bool? useSparkUrlForParsing,
    bool? forceRefresh,
    Object? payloadType = _sentinel,
    Object? template = _sentinel,
    List<Channel>? channels,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? version,
    Object? countryCode = _sentinel,
    Object? channelSlug = _sentinel,
    Object? versions = _sentinel,
  });
}

final class _UrlEndpointCopyWith implements UrlEndpointCopyWith {
  const _UrlEndpointCopyWith(this._value);

  final UrlEndpoint _value;

  @override
  UrlEndpoint call({
    Object? id,
    Object? channel = _sentinel,
    Object? priority,
    Object? urlPattern,
    Object? patternType,
    Object? spaceEncoding,
    Object? parameterMappings = _sentinel,
    Object? additionalParams = _sentinel,
    Object? queryFormat = _sentinel,
    Object? maxQueryLength = _sentinel,
    Object? isParsedOnClient,
    Object? name,
    Object? pathPatterns = _sentinel,
    Object? requiresHtml,
    Object? urlCleaner = _sentinel,
    Object? pagination = _sentinel,
    Object? filtering = _sentinel,
    Object? parsers = _sentinel,
    Object? clientType = _sentinel,
    Object? userAgent = _sentinel,
    Object? headers = _sentinel,
    Object? globalSlots = _sentinel,
    Object? cookies = _sentinel,
    Object? body = _sentinel,
    Object? requestType = _sentinel,
    Object? responseType = _sentinel,
    Object? pageType = _sentinel,
    Object? timeout = _sentinel,
    Object? useSparkUrlForParsing,
    Object? forceRefresh,
    Object? payloadType = _sentinel,
    Object? template = _sentinel,
    Object? channels,
    Object? createdAt,
    Object? updatedAt,
    Object? version,
    Object? countryCode = _sentinel,
    Object? channelSlug = _sentinel,
    Object? versions = _sentinel,
  }) {
    _value;
    return UrlEndpoint.fromTrusted(
      id: id == null ? _value.id : id as String,
      channel: _zorphyCopyWithIdentical(channel, _sentinel)
          ? _value.channel
          : channel as UrlChannel?,
      priority: priority == null ? _value.priority : priority as int,
      urlPattern: urlPattern == null ? _value.urlPattern : urlPattern as String,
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
      name: name == null ? _value.name : name as String,
      pathPatterns: _zorphyCopyWithIdentical(pathPatterns, _sentinel)
          ? _value.pathPatterns
          : pathPatterns as List<String>?,
      requiresHtml: requiresHtml == null
          ? _value.requiresHtml
          : requiresHtml as bool,
      urlCleaner: _zorphyCopyWithIdentical(urlCleaner, _sentinel)
          ? _value.urlCleaner
          : urlCleaner as UrlCleaner?,
      pagination: _zorphyCopyWithIdentical(pagination, _sentinel)
          ? _value.pagination
          : pagination as Pagination?,
      filtering: _zorphyCopyWithIdentical(filtering, _sentinel)
          ? _value.filtering
          : filtering,
      parsers: _zorphyCopyWithIdentical(parsers, _sentinel)
          ? _value.parsers
          : parsers as List<Parser>?,
      clientType: _zorphyCopyWithIdentical(clientType, _sentinel)
          ? _value.clientType
          : clientType as HttpClientType?,
      userAgent: _zorphyCopyWithIdentical(userAgent, _sentinel)
          ? _value.userAgent
          : userAgent as UserAgentType?,
      headers: _zorphyCopyWithIdentical(headers, _sentinel)
          ? _value.headers
          : headers,
      globalSlots: _zorphyCopyWithIdentical(globalSlots, _sentinel)
          ? _value.globalSlots
          : globalSlots,
      cookies: _zorphyCopyWithIdentical(cookies, _sentinel)
          ? _value.cookies
          : cookies,
      body: _zorphyCopyWithIdentical(body, _sentinel) ? _value.body : body,
      requestType: _zorphyCopyWithIdentical(requestType, _sentinel)
          ? _value.requestType
          : requestType as RequestType?,
      responseType: _zorphyCopyWithIdentical(responseType, _sentinel)
          ? _value.responseType
          : responseType as HttpResponseType?,
      pageType: _zorphyCopyWithIdentical(pageType, _sentinel)
          ? _value.pageType
          : pageType as String?,
      timeout: _zorphyCopyWithIdentical(timeout, _sentinel)
          ? _value.timeout
          : timeout as int?,
      useSparkUrlForParsing: useSparkUrlForParsing == null
          ? _value.useSparkUrlForParsing
          : useSparkUrlForParsing as bool,
      forceRefresh: forceRefresh == null
          ? _value.forceRefresh
          : forceRefresh as bool,
      payloadType: _zorphyCopyWithIdentical(payloadType, _sentinel)
          ? _value.payloadType
          : payloadType as HttpPayload?,
      template: _zorphyCopyWithIdentical(template, _sentinel)
          ? _value.template
          : template as UrlTemplate?,
      channels: channels == null ? _value.channels : channels as List<Channel>,
      createdAt: createdAt == null ? _value.createdAt : createdAt as DateTime,
      updatedAt: updatedAt == null ? _value.updatedAt : updatedAt as DateTime,
      version: version == null ? _value.version : version as int,
      countryCode: _zorphyCopyWithIdentical(countryCode, _sentinel)
          ? _value.countryCode
          : countryCode as String?,
      channelSlug: _zorphyCopyWithIdentical(channelSlug, _sentinel)
          ? _value.channelSlug
          : channelSlug as String?,
      versions: _zorphyCopyWithIdentical(versions, _sentinel)
          ? _value.versions
          : versions as List<UrlEndpointVersion>?,
    );
  }
}

final class UrlEndpointPatch implements ZorphyPatch<UrlEndpoint> {
  UrlEndpointPatch({
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<UrlChannel?> channel = const PatchValue.unchanged(),
    PatchValue<int> priority = const PatchValue.unchanged(),
    PatchValue<String> urlPattern = const PatchValue.unchanged(),
    PatchValue<UrlPatternType> patternType = const PatchValue.unchanged(),
    PatchValue<SpaceEncoding> spaceEncoding = const PatchValue.unchanged(),
    PatchValue<Object?> parameterMappings = const PatchValue.unchanged(),
    PatchValue<Object?> additionalParams = const PatchValue.unchanged(),
    PatchValue<String?> queryFormat = const PatchValue.unchanged(),
    PatchValue<int?> maxQueryLength = const PatchValue.unchanged(),
    PatchValue<bool> isParsedOnClient = const PatchValue.unchanged(),
    PatchValue<String> name = const PatchValue.unchanged(),
    PatchValue<List<String>?> pathPatterns = const PatchValue.unchanged(),
    PatchValue<bool> requiresHtml = const PatchValue.unchanged(),
    PatchValue<UrlCleaner?> urlCleaner = const PatchValue.unchanged(),
    PatchValue<Pagination?> pagination = const PatchValue.unchanged(),
    PatchValue<Object?> filtering = const PatchValue.unchanged(),
    PatchValue<List<Parser>?> parsers = const PatchValue.unchanged(),
    PatchValue<HttpClientType?> clientType = const PatchValue.unchanged(),
    PatchValue<UserAgentType?> userAgent = const PatchValue.unchanged(),
    PatchValue<Object?> headers = const PatchValue.unchanged(),
    PatchValue<Object?> globalSlots = const PatchValue.unchanged(),
    PatchValue<Object?> cookies = const PatchValue.unchanged(),
    PatchValue<Object?> body = const PatchValue.unchanged(),
    PatchValue<RequestType?> requestType = const PatchValue.unchanged(),
    PatchValue<HttpResponseType?> responseType = const PatchValue.unchanged(),
    PatchValue<String?> pageType = const PatchValue.unchanged(),
    PatchValue<int?> timeout = const PatchValue.unchanged(),
    PatchValue<bool> useSparkUrlForParsing = const PatchValue.unchanged(),
    PatchValue<bool> forceRefresh = const PatchValue.unchanged(),
    PatchValue<HttpPayload?> payloadType = const PatchValue.unchanged(),
    PatchValue<UrlTemplate?> template = const PatchValue.unchanged(),
    PatchValue<List<Channel>> channels = const PatchValue.unchanged(),
    PatchValue<DateTime> createdAt = const PatchValue.unchanged(),
    PatchValue<DateTime> updatedAt = const PatchValue.unchanged(),
    PatchValue<int> version = const PatchValue.unchanged(),
    PatchValue<String?> countryCode = const PatchValue.unchanged(),
    PatchValue<String?> channelSlug = const PatchValue.unchanged(),
    PatchValue<List<UrlEndpointVersion>?> versions =
        const PatchValue.unchanged(),
  }) : id = id,
       channel = channel,
       priority = priority,
       urlPattern = urlPattern,
       patternType = patternType,
       spaceEncoding = spaceEncoding,
       parameterMappings = parameterMappings,
       additionalParams = additionalParams,
       queryFormat = queryFormat,
       maxQueryLength = maxQueryLength,
       isParsedOnClient = isParsedOnClient,
       name = name,
       pathPatterns = pathPatterns,
       requiresHtml = requiresHtml,
       urlCleaner = urlCleaner,
       pagination = pagination,
       filtering = filtering,
       parsers = parsers,
       clientType = clientType,
       userAgent = userAgent,
       headers = headers,
       globalSlots = globalSlots,
       cookies = cookies,
       body = body,
       requestType = requestType,
       responseType = responseType,
       pageType = pageType,
       timeout = timeout,
       useSparkUrlForParsing = useSparkUrlForParsing,
       forceRefresh = forceRefresh,
       payloadType = payloadType,
       template = template,
       channels = channels,
       createdAt = createdAt,
       updatedAt = updatedAt,
       version = version,
       countryCode = countryCode,
       channelSlug = channelSlug,
       versions = versions;

  final PatchValue<String> id;

  final PatchValue<UrlChannel?> channel;

  final PatchValue<int> priority;

  final PatchValue<String> urlPattern;

  final PatchValue<UrlPatternType> patternType;

  final PatchValue<SpaceEncoding> spaceEncoding;

  final PatchValue<Object?> parameterMappings;

  final PatchValue<Object?> additionalParams;

  final PatchValue<String?> queryFormat;

  final PatchValue<int?> maxQueryLength;

  final PatchValue<bool> isParsedOnClient;

  final PatchValue<String> name;

  final PatchValue<List<String>?> pathPatterns;

  final PatchValue<bool> requiresHtml;

  final PatchValue<UrlCleaner?> urlCleaner;

  final PatchValue<Pagination?> pagination;

  final PatchValue<Object?> filtering;

  final PatchValue<List<Parser>?> parsers;

  final PatchValue<HttpClientType?> clientType;

  final PatchValue<UserAgentType?> userAgent;

  final PatchValue<Object?> headers;

  final PatchValue<Object?> globalSlots;

  final PatchValue<Object?> cookies;

  final PatchValue<Object?> body;

  final PatchValue<RequestType?> requestType;

  final PatchValue<HttpResponseType?> responseType;

  final PatchValue<String?> pageType;

  final PatchValue<int?> timeout;

  final PatchValue<bool> useSparkUrlForParsing;

  final PatchValue<bool> forceRefresh;

  final PatchValue<HttpPayload?> payloadType;

  final PatchValue<UrlTemplate?> template;

  final PatchValue<List<Channel>> channels;

  final PatchValue<DateTime> createdAt;

  final PatchValue<DateTime> updatedAt;

  final PatchValue<int> version;

  final PatchValue<String?> countryCode;

  final PatchValue<String?> channelSlug;

  final PatchValue<List<UrlEndpointVersion>?> versions;

  UrlEndpointPatch withId(String value) {
    return UrlEndpointPatch(
      id: PatchValue.set(value),
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withChannel(UrlChannel? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: PatchValue.set(value),
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withPriority(int value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: PatchValue.set(value),
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withUrlPattern(String value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: PatchValue.set(value),
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withPatternType(UrlPatternType value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: PatchValue.set(value),
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withSpaceEncoding(SpaceEncoding value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: PatchValue.set(value),
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withParameterMappings(Object? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: PatchValue.set(value),
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withAdditionalParams(Object? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: PatchValue.set(value),
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withQueryFormat(String? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: PatchValue.set(value),
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withMaxQueryLength(int? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: PatchValue.set(value),
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withIsParsedOnClient(bool value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: PatchValue.set(value),
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withName(String value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: PatchValue.set(value),
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withPathPatterns(List<String>? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: PatchValue.set(value),
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withRequiresHtml(bool value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: PatchValue.set(value),
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withUrlCleaner(UrlCleaner? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: PatchValue.set(value),
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withPagination(Pagination? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: PatchValue.set(value),
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withFiltering(Object? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: PatchValue.set(value),
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withParsers(List<Parser>? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: PatchValue.set(value),
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withClientType(HttpClientType? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: PatchValue.set(value),
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withUserAgent(UserAgentType? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: PatchValue.set(value),
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withHeaders(Object? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: PatchValue.set(value),
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withGlobalSlots(Object? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: PatchValue.set(value),
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withCookies(Object? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: PatchValue.set(value),
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withBody(Object? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: PatchValue.set(value),
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withRequestType(RequestType? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: PatchValue.set(value),
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withResponseType(HttpResponseType? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: PatchValue.set(value),
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withPageType(String? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: PatchValue.set(value),
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withTimeout(int? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: PatchValue.set(value),
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withUseSparkUrlForParsing(bool value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: PatchValue.set(value),
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withForceRefresh(bool value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: PatchValue.set(value),
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withPayloadType(HttpPayload? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: PatchValue.set(value),
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withTemplate(UrlTemplate? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: PatchValue.set(value),
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withChannels(List<Channel> value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: PatchValue.set(value),
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withCreatedAt(DateTime value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: PatchValue.set(value),
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withUpdatedAt(DateTime value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: PatchValue.set(value),
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withVersion(int value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: PatchValue.set(value),
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withCountryCode(String? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: PatchValue.set(value),
      channelSlug: this.channelSlug,
      versions: this.versions,
    );
  }

  UrlEndpointPatch withChannelSlug(String? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: PatchValue.set(value),
      versions: this.versions,
    );
  }

  UrlEndpointPatch withVersions(List<UrlEndpointVersion>? value) {
    return UrlEndpointPatch(
      id: this.id,
      channel: this.channel,
      priority: this.priority,
      urlPattern: this.urlPattern,
      patternType: this.patternType,
      spaceEncoding: this.spaceEncoding,
      parameterMappings: this.parameterMappings,
      additionalParams: this.additionalParams,
      queryFormat: this.queryFormat,
      maxQueryLength: this.maxQueryLength,
      isParsedOnClient: this.isParsedOnClient,
      name: this.name,
      pathPatterns: this.pathPatterns,
      requiresHtml: this.requiresHtml,
      urlCleaner: this.urlCleaner,
      pagination: this.pagination,
      filtering: this.filtering,
      parsers: this.parsers,
      clientType: this.clientType,
      userAgent: this.userAgent,
      headers: this.headers,
      globalSlots: this.globalSlots,
      cookies: this.cookies,
      body: this.body,
      requestType: this.requestType,
      responseType: this.responseType,
      pageType: this.pageType,
      timeout: this.timeout,
      useSparkUrlForParsing: this.useSparkUrlForParsing,
      forceRefresh: this.forceRefresh,
      payloadType: this.payloadType,
      template: this.template,
      channels: this.channels,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt,
      version: this.version,
      countryCode: this.countryCode,
      channelSlug: this.channelSlug,
      versions: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return id.isUnchanged &&
        channel.isUnchanged &&
        priority.isUnchanged &&
        urlPattern.isUnchanged &&
        patternType.isUnchanged &&
        spaceEncoding.isUnchanged &&
        parameterMappings.isUnchanged &&
        additionalParams.isUnchanged &&
        queryFormat.isUnchanged &&
        maxQueryLength.isUnchanged &&
        isParsedOnClient.isUnchanged &&
        name.isUnchanged &&
        pathPatterns.isUnchanged &&
        requiresHtml.isUnchanged &&
        urlCleaner.isUnchanged &&
        pagination.isUnchanged &&
        filtering.isUnchanged &&
        parsers.isUnchanged &&
        clientType.isUnchanged &&
        userAgent.isUnchanged &&
        headers.isUnchanged &&
        globalSlots.isUnchanged &&
        cookies.isUnchanged &&
        body.isUnchanged &&
        requestType.isUnchanged &&
        responseType.isUnchanged &&
        pageType.isUnchanged &&
        timeout.isUnchanged &&
        useSparkUrlForParsing.isUnchanged &&
        forceRefresh.isUnchanged &&
        payloadType.isUnchanged &&
        template.isUnchanged &&
        channels.isUnchanged &&
        createdAt.isUnchanged &&
        updatedAt.isUnchanged &&
        version.isUnchanged &&
        countryCode.isUnchanged &&
        channelSlug.isUnchanged &&
        versions.isUnchanged;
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
            ? UrlEndpoint.idPointer
            : '${UrlEndpoint.idPointer}$pointer',
      );
    }
    for (final pointer in this.channel.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.channelPointer
            : '${UrlEndpoint.channelPointer}$pointer',
      );
    }
    for (final pointer in this.priority.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.priorityPointer
            : '${UrlEndpoint.priorityPointer}$pointer',
      );
    }
    for (final pointer in this.urlPattern.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.urlPatternPointer
            : '${UrlEndpoint.urlPatternPointer}$pointer',
      );
    }
    for (final pointer in this.patternType.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.patternTypePointer
            : '${UrlEndpoint.patternTypePointer}$pointer',
      );
    }
    for (final pointer in this.spaceEncoding.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.spaceEncodingPointer
            : '${UrlEndpoint.spaceEncodingPointer}$pointer',
      );
    }
    for (final pointer in this.parameterMappings.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.parameterMappingsPointer
            : '${UrlEndpoint.parameterMappingsPointer}$pointer',
      );
    }
    for (final pointer in this.additionalParams.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.additionalParamsPointer
            : '${UrlEndpoint.additionalParamsPointer}$pointer',
      );
    }
    for (final pointer in this.queryFormat.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.queryFormatPointer
            : '${UrlEndpoint.queryFormatPointer}$pointer',
      );
    }
    for (final pointer in this.maxQueryLength.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.maxQueryLengthPointer
            : '${UrlEndpoint.maxQueryLengthPointer}$pointer',
      );
    }
    for (final pointer in this.isParsedOnClient.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.isParsedOnClientPointer
            : '${UrlEndpoint.isParsedOnClientPointer}$pointer',
      );
    }
    for (final pointer in this.name.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.namePointer
            : '${UrlEndpoint.namePointer}$pointer',
      );
    }
    for (final pointer in this.pathPatterns.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.pathPatternsPointer
            : '${UrlEndpoint.pathPatternsPointer}$pointer',
      );
    }
    for (final pointer in this.requiresHtml.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.requiresHtmlPointer
            : '${UrlEndpoint.requiresHtmlPointer}$pointer',
      );
    }
    for (final pointer in this.urlCleaner.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.urlCleanerPointer
            : '${UrlEndpoint.urlCleanerPointer}$pointer',
      );
    }
    for (final pointer in this.pagination.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.paginationPointer
            : '${UrlEndpoint.paginationPointer}$pointer',
      );
    }
    for (final pointer in this.filtering.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.filteringPointer
            : '${UrlEndpoint.filteringPointer}$pointer',
      );
    }
    for (final pointer in this.parsers.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.parsersPointer
            : '${UrlEndpoint.parsersPointer}$pointer',
      );
    }
    for (final pointer in this.clientType.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.clientTypePointer
            : '${UrlEndpoint.clientTypePointer}$pointer',
      );
    }
    for (final pointer in this.userAgent.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.userAgentPointer
            : '${UrlEndpoint.userAgentPointer}$pointer',
      );
    }
    for (final pointer in this.headers.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.headersPointer
            : '${UrlEndpoint.headersPointer}$pointer',
      );
    }
    for (final pointer in this.globalSlots.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.globalSlotsPointer
            : '${UrlEndpoint.globalSlotsPointer}$pointer',
      );
    }
    for (final pointer in this.cookies.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.cookiesPointer
            : '${UrlEndpoint.cookiesPointer}$pointer',
      );
    }
    for (final pointer in this.body.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.bodyPointer
            : '${UrlEndpoint.bodyPointer}$pointer',
      );
    }
    for (final pointer in this.requestType.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.requestTypePointer
            : '${UrlEndpoint.requestTypePointer}$pointer',
      );
    }
    for (final pointer in this.responseType.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.responseTypePointer
            : '${UrlEndpoint.responseTypePointer}$pointer',
      );
    }
    for (final pointer in this.pageType.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.pageTypePointer
            : '${UrlEndpoint.pageTypePointer}$pointer',
      );
    }
    for (final pointer in this.timeout.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.timeoutPointer
            : '${UrlEndpoint.timeoutPointer}$pointer',
      );
    }
    for (final pointer in this.useSparkUrlForParsing.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.useSparkUrlForParsingPointer
            : '${UrlEndpoint.useSparkUrlForParsingPointer}$pointer',
      );
    }
    for (final pointer in this.forceRefresh.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.forceRefreshPointer
            : '${UrlEndpoint.forceRefreshPointer}$pointer',
      );
    }
    for (final pointer in this.payloadType.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.payloadTypePointer
            : '${UrlEndpoint.payloadTypePointer}$pointer',
      );
    }
    for (final pointer in this.template.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.templatePointer
            : '${UrlEndpoint.templatePointer}$pointer',
      );
    }
    for (final pointer in this.channels.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.channelsPointer
            : '${UrlEndpoint.channelsPointer}$pointer',
      );
    }
    for (final pointer in this.createdAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.createdAtPointer
            : '${UrlEndpoint.createdAtPointer}$pointer',
      );
    }
    for (final pointer in this.updatedAt.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.updatedAtPointer
            : '${UrlEndpoint.updatedAtPointer}$pointer',
      );
    }
    for (final pointer in this.version.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.versionPointer
            : '${UrlEndpoint.versionPointer}$pointer',
      );
    }
    for (final pointer in this.countryCode.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.countryCodePointer
            : '${UrlEndpoint.countryCodePointer}$pointer',
      );
    }
    for (final pointer in this.channelSlug.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.channelSlugPointer
            : '${UrlEndpoint.channelSlugPointer}$pointer',
      );
    }
    for (final pointer in this.versions.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? UrlEndpoint.versionsPointer
            : '${UrlEndpoint.versionsPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  UrlEndpoint apply(covariant UrlEndpoint target) {
    if (isEmpty) return target;
    return target.copyWith(
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      channel: this.channel.isUnchanged
          ? target.channel
          : this.channel.valueOrNull,
      priority: this.priority.isUnchanged
          ? target.priority
          : this.priority.valueOrNull,
      urlPattern: this.urlPattern.isUnchanged
          ? target.urlPattern
          : this.urlPattern.valueOrNull,
      patternType: this.patternType.isUnchanged
          ? target.patternType
          : this.patternType.valueOrNull,
      spaceEncoding: this.spaceEncoding.isUnchanged
          ? target.spaceEncoding
          : this.spaceEncoding.valueOrNull,
      parameterMappings: this.parameterMappings.isUnchanged
          ? target.parameterMappings
          : this.parameterMappings.valueOrNull,
      additionalParams: this.additionalParams.isUnchanged
          ? target.additionalParams
          : this.additionalParams.valueOrNull,
      queryFormat: this.queryFormat.isUnchanged
          ? target.queryFormat
          : this.queryFormat.valueOrNull,
      maxQueryLength: this.maxQueryLength.isUnchanged
          ? target.maxQueryLength
          : this.maxQueryLength.valueOrNull,
      isParsedOnClient: this.isParsedOnClient.isUnchanged
          ? target.isParsedOnClient
          : this.isParsedOnClient.valueOrNull,
      name: this.name.isUnchanged ? target.name : this.name.valueOrNull,
      pathPatterns: this.pathPatterns.isUnchanged
          ? target.pathPatterns
          : this.pathPatterns.valueOrNull,
      requiresHtml: this.requiresHtml.isUnchanged
          ? target.requiresHtml
          : this.requiresHtml.valueOrNull,
      urlCleaner: this.urlCleaner.isUnchanged
          ? target.urlCleaner
          : this.urlCleaner.valueOrNull,
      pagination: this.pagination.isUnchanged
          ? target.pagination
          : this.pagination.valueOrNull,
      filtering: this.filtering.isUnchanged
          ? target.filtering
          : this.filtering.valueOrNull,
      parsers: this.parsers.isUnchanged
          ? target.parsers
          : this.parsers.valueOrNull,
      clientType: this.clientType.isUnchanged
          ? target.clientType
          : this.clientType.valueOrNull,
      userAgent: this.userAgent.isUnchanged
          ? target.userAgent
          : this.userAgent.valueOrNull,
      headers: this.headers.isUnchanged
          ? target.headers
          : this.headers.valueOrNull,
      globalSlots: this.globalSlots.isUnchanged
          ? target.globalSlots
          : this.globalSlots.valueOrNull,
      cookies: this.cookies.isUnchanged
          ? target.cookies
          : this.cookies.valueOrNull,
      body: this.body.isUnchanged ? target.body : this.body.valueOrNull,
      requestType: this.requestType.isUnchanged
          ? target.requestType
          : this.requestType.valueOrNull,
      responseType: this.responseType.isUnchanged
          ? target.responseType
          : this.responseType.valueOrNull,
      pageType: this.pageType.isUnchanged
          ? target.pageType
          : this.pageType.valueOrNull,
      timeout: this.timeout.isUnchanged
          ? target.timeout
          : this.timeout.valueOrNull,
      useSparkUrlForParsing: this.useSparkUrlForParsing.isUnchanged
          ? target.useSparkUrlForParsing
          : this.useSparkUrlForParsing.valueOrNull,
      forceRefresh: this.forceRefresh.isUnchanged
          ? target.forceRefresh
          : this.forceRefresh.valueOrNull,
      payloadType: this.payloadType.isUnchanged
          ? target.payloadType
          : this.payloadType.valueOrNull,
      template: this.template.isUnchanged
          ? target.template
          : this.template.valueOrNull,
      channels: this.channels.isUnchanged
          ? target.channels
          : this.channels.valueOrNull,
      createdAt: this.createdAt.isUnchanged
          ? target.createdAt
          : this.createdAt.valueOrNull,
      updatedAt: this.updatedAt.isUnchanged
          ? target.updatedAt
          : this.updatedAt.valueOrNull,
      version: this.version.isUnchanged
          ? target.version
          : this.version.valueOrNull,
      countryCode: this.countryCode.isUnchanged
          ? target.countryCode
          : this.countryCode.valueOrNull,
      channelSlug: this.channelSlug.isUnchanged
          ? target.channelSlug
          : this.channelSlug.valueOrNull,
      versions: this.versions.isUnchanged
          ? target.versions
          : this.versions.valueOrNull,
    );
  }

  @override
  UrlEndpointPatch compose(ZorphyPatch<UrlEndpoint> next) {
    if (next.isEmpty) return this;
    if (next is! UrlEndpointPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'UrlEndpointPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return UrlEndpointPatch(
      id: next.id.isUnchanged ? this.id : next.id,
      channel: next.channel.isUnchanged ? this.channel : next.channel,
      priority: next.priority.isUnchanged ? this.priority : next.priority,
      urlPattern: next.urlPattern.isUnchanged
          ? this.urlPattern
          : next.urlPattern,
      patternType: next.patternType.isUnchanged
          ? this.patternType
          : next.patternType,
      spaceEncoding: next.spaceEncoding.isUnchanged
          ? this.spaceEncoding
          : next.spaceEncoding,
      parameterMappings: next.parameterMappings.isUnchanged
          ? this.parameterMappings
          : next.parameterMappings,
      additionalParams: next.additionalParams.isUnchanged
          ? this.additionalParams
          : next.additionalParams,
      queryFormat: next.queryFormat.isUnchanged
          ? this.queryFormat
          : next.queryFormat,
      maxQueryLength: next.maxQueryLength.isUnchanged
          ? this.maxQueryLength
          : next.maxQueryLength,
      isParsedOnClient: next.isParsedOnClient.isUnchanged
          ? this.isParsedOnClient
          : next.isParsedOnClient,
      name: next.name.isUnchanged ? this.name : next.name,
      pathPatterns: next.pathPatterns.isUnchanged
          ? this.pathPatterns
          : next.pathPatterns,
      requiresHtml: next.requiresHtml.isUnchanged
          ? this.requiresHtml
          : next.requiresHtml,
      urlCleaner: next.urlCleaner.isUnchanged
          ? this.urlCleaner
          : next.urlCleaner,
      pagination: next.pagination.isUnchanged
          ? this.pagination
          : next.pagination,
      filtering: next.filtering.isUnchanged ? this.filtering : next.filtering,
      parsers: next.parsers.isUnchanged ? this.parsers : next.parsers,
      clientType: next.clientType.isUnchanged
          ? this.clientType
          : next.clientType,
      userAgent: next.userAgent.isUnchanged ? this.userAgent : next.userAgent,
      headers: next.headers.isUnchanged ? this.headers : next.headers,
      globalSlots: next.globalSlots.isUnchanged
          ? this.globalSlots
          : next.globalSlots,
      cookies: next.cookies.isUnchanged ? this.cookies : next.cookies,
      body: next.body.isUnchanged ? this.body : next.body,
      requestType: next.requestType.isUnchanged
          ? this.requestType
          : next.requestType,
      responseType: next.responseType.isUnchanged
          ? this.responseType
          : next.responseType,
      pageType: next.pageType.isUnchanged ? this.pageType : next.pageType,
      timeout: next.timeout.isUnchanged ? this.timeout : next.timeout,
      useSparkUrlForParsing: next.useSparkUrlForParsing.isUnchanged
          ? this.useSparkUrlForParsing
          : next.useSparkUrlForParsing,
      forceRefresh: next.forceRefresh.isUnchanged
          ? this.forceRefresh
          : next.forceRefresh,
      payloadType: next.payloadType.isUnchanged
          ? this.payloadType
          : next.payloadType,
      template: next.template.isUnchanged ? this.template : next.template,
      channels: next.channels.isUnchanged ? this.channels : next.channels,
      createdAt: next.createdAt.isUnchanged ? this.createdAt : next.createdAt,
      updatedAt: next.updatedAt.isUnchanged ? this.updatedAt : next.updatedAt,
      version: next.version.isUnchanged ? this.version : next.version,
      countryCode: next.countryCode.isUnchanged
          ? this.countryCode
          : next.countryCode,
      channelSlug: next.channelSlug.isUnchanged
          ? this.channelSlug
          : next.channelSlug,
      versions: next.versions.isUnchanged ? this.versions : next.versions,
    );
  }

  @override
  UrlEndpointPatch invert(UrlEndpoint before) {
    return UrlEndpointPatch(
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      channel: this.channel.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.channel),
      priority: this.priority.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.priority),
      urlPattern: this.urlPattern.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.urlPattern),
      patternType: this.patternType.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.patternType),
      spaceEncoding: this.spaceEncoding.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.spaceEncoding),
      parameterMappings: this.parameterMappings.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.parameterMappings),
      additionalParams: this.additionalParams.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.additionalParams),
      queryFormat: this.queryFormat.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.queryFormat),
      maxQueryLength: this.maxQueryLength.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.maxQueryLength),
      isParsedOnClient: this.isParsedOnClient.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.isParsedOnClient),
      name: this.name.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.name),
      pathPatterns: this.pathPatterns.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.pathPatterns),
      requiresHtml: this.requiresHtml.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.requiresHtml),
      urlCleaner: this.urlCleaner.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.urlCleaner),
      pagination: this.pagination.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.pagination),
      filtering: this.filtering.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.filtering),
      parsers: this.parsers.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.parsers),
      clientType: this.clientType.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.clientType),
      userAgent: this.userAgent.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.userAgent),
      headers: this.headers.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.headers),
      globalSlots: this.globalSlots.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.globalSlots),
      cookies: this.cookies.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.cookies),
      body: this.body.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.body),
      requestType: this.requestType.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.requestType),
      responseType: this.responseType.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.responseType),
      pageType: this.pageType.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.pageType),
      timeout: this.timeout.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.timeout),
      useSparkUrlForParsing: this.useSparkUrlForParsing.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.useSparkUrlForParsing),
      forceRefresh: this.forceRefresh.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.forceRefresh),
      payloadType: this.payloadType.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.payloadType),
      template: this.template.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.template),
      channels: this.channels.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.channels),
      createdAt: this.createdAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.createdAt),
      updatedAt: this.updatedAt.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.updatedAt),
      version: this.version.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.version),
      countryCode: this.countryCode.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.countryCode),
      channelSlug: this.channelSlug.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.channelSlug),
      versions: this.versions.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.versions),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.channel.isSet)
      wire['channel'] = this.channel.valueOrNull == null
          ? null
          : EnumName(this.channel.valueOrNull!).name;
    if (this.priority.isSet) wire['priority'] = this.priority.valueOrNull;
    if (this.urlPattern.isSet) wire['urlPattern'] = this.urlPattern.valueOrNull;
    if (this.patternType.isSet)
      wire['patternType'] = this.patternType.valueOrNull == null
          ? null
          : EnumName(this.patternType.valueOrNull!).name;
    if (this.spaceEncoding.isSet)
      wire['spaceEncoding'] = this.spaceEncoding.valueOrNull == null
          ? null
          : EnumName(this.spaceEncoding.valueOrNull!).name;
    if (this.parameterMappings.isSet)
      wire['parameterMappings'] = this.parameterMappings.valueOrNull;
    if (this.additionalParams.isSet)
      wire['additionalParams'] = this.additionalParams.valueOrNull;
    if (this.queryFormat.isSet)
      wire['queryFormat'] = this.queryFormat.valueOrNull;
    if (this.maxQueryLength.isSet)
      wire['maxQueryLength'] = this.maxQueryLength.valueOrNull;
    if (this.isParsedOnClient.isSet)
      wire['isParsedOnClient'] = this.isParsedOnClient.valueOrNull;
    if (this.name.isSet) wire['name'] = this.name.valueOrNull;
    if (this.pathPatterns.isSet)
      wire['pathPatterns'] = this.pathPatterns.valueOrNull
          ?.map((element) => element)
          .toList();
    if (this.requiresHtml.isSet)
      wire['requiresHtml'] = this.requiresHtml.valueOrNull;
    if (this.urlCleaner.isSet)
      wire['urlCleaner'] = this.urlCleaner.valueOrNull?.toWire();
    if (this.pagination.isSet)
      wire['pagination'] = this.pagination.valueOrNull?.toWire();
    if (this.filtering.isSet) wire['filtering'] = this.filtering.valueOrNull;
    if (this.parsers.isSet)
      wire['parsers'] = this.parsers.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.clientType.isSet)
      wire['clientType'] = this.clientType.valueOrNull == null
          ? null
          : EnumName(this.clientType.valueOrNull!).name;
    if (this.userAgent.isSet)
      wire['userAgent'] = this.userAgent.valueOrNull == null
          ? null
          : EnumName(this.userAgent.valueOrNull!).name;
    if (this.headers.isSet) wire['headers'] = this.headers.valueOrNull;
    if (this.globalSlots.isSet)
      wire['globalSlots'] = this.globalSlots.valueOrNull;
    if (this.cookies.isSet) wire['cookies'] = this.cookies.valueOrNull;
    if (this.body.isSet) wire['body'] = this.body.valueOrNull;
    if (this.requestType.isSet)
      wire['requestType'] = this.requestType.valueOrNull == null
          ? null
          : EnumName(this.requestType.valueOrNull!).name;
    if (this.responseType.isSet)
      wire['responseType'] = this.responseType.valueOrNull == null
          ? null
          : EnumName(this.responseType.valueOrNull!).name;
    if (this.pageType.isSet) wire['pageType'] = this.pageType.valueOrNull;
    if (this.timeout.isSet) wire['timeout'] = this.timeout.valueOrNull;
    if (this.useSparkUrlForParsing.isSet)
      wire['useSparkUrlForParsing'] = this.useSparkUrlForParsing.valueOrNull;
    if (this.forceRefresh.isSet)
      wire['forceRefresh'] = this.forceRefresh.valueOrNull;
    if (this.payloadType.isSet)
      wire['payloadType'] = this.payloadType.valueOrNull == null
          ? null
          : EnumName(this.payloadType.valueOrNull!).name;
    if (this.template.isSet)
      wire['template'] = this.template.valueOrNull?.toWire();
    if (this.channels.isSet)
      wire['channels'] = this.channels.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.createdAt.isSet)
      wire['createdAt'] = this.createdAt.valueOrNull?.toIso8601String();
    if (this.updatedAt.isSet)
      wire['updatedAt'] = this.updatedAt.valueOrNull?.toIso8601String();
    if (this.version.isSet) wire['version'] = this.version.valueOrNull;
    if (this.countryCode.isSet)
      wire['countryCode'] = this.countryCode.valueOrNull;
    if (this.channelSlug.isSet)
      wire['channelSlug'] = this.channelSlug.valueOrNull;
    if (this.versions.isSet)
      wire['versions'] = this.versions.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'UrlEndpoint',
      'patchKind': 'UrlEndpoint',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static UrlEndpointPatch diff(UrlEndpoint previous, UrlEndpoint next) {
    if (identical(previous, next)) return UrlEndpointPatch();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_channel = previous.channel != next.channel
        ? PatchValue<UrlChannel?>.set(next.channel)
        : const PatchValue<UrlChannel?>.unchanged();
    final patch_priority = previous.priority != next.priority
        ? PatchValue<int>.set(next.priority)
        : const PatchValue<int>.unchanged();
    final patch_urlPattern = previous.urlPattern != next.urlPattern
        ? PatchValue<String>.set(next.urlPattern)
        : const PatchValue<String>.unchanged();
    final patch_patternType = previous.patternType != next.patternType
        ? PatchValue<UrlPatternType>.set(next.patternType)
        : const PatchValue<UrlPatternType>.unchanged();
    final patch_spaceEncoding = previous.spaceEncoding != next.spaceEncoding
        ? PatchValue<SpaceEncoding>.set(next.spaceEncoding)
        : const PatchValue<SpaceEncoding>.unchanged();
    final patch_parameterMappings =
        previous.parameterMappings != next.parameterMappings
        ? PatchValue<Object?>.set(next.parameterMappings)
        : const PatchValue<Object?>.unchanged();
    final patch_additionalParams =
        previous.additionalParams != next.additionalParams
        ? PatchValue<Object?>.set(next.additionalParams)
        : const PatchValue<Object?>.unchanged();
    final patch_queryFormat = previous.queryFormat != next.queryFormat
        ? PatchValue<String?>.set(next.queryFormat)
        : const PatchValue<String?>.unchanged();
    final patch_maxQueryLength = previous.maxQueryLength != next.maxQueryLength
        ? PatchValue<int?>.set(next.maxQueryLength)
        : const PatchValue<int?>.unchanged();
    final patch_isParsedOnClient =
        previous.isParsedOnClient != next.isParsedOnClient
        ? PatchValue<bool>.set(next.isParsedOnClient)
        : const PatchValue<bool>.unchanged();
    final patch_name = previous.name != next.name
        ? PatchValue<String>.set(next.name)
        : const PatchValue<String>.unchanged();
    final patch_pathPatterns =
        !zorphyCollectionEquals(previous.pathPatterns, next.pathPatterns)
        ? PatchValue<List<String>?>.set(next.pathPatterns)
        : const PatchValue<List<String>?>.unchanged();
    final patch_requiresHtml = previous.requiresHtml != next.requiresHtml
        ? PatchValue<bool>.set(next.requiresHtml)
        : const PatchValue<bool>.unchanged();
    final patch_urlCleaner = previous.urlCleaner != next.urlCleaner
        ? PatchValue<UrlCleaner?>.set(next.urlCleaner)
        : const PatchValue<UrlCleaner?>.unchanged();
    final patch_pagination = previous.pagination != next.pagination
        ? PatchValue<Pagination?>.set(next.pagination)
        : const PatchValue<Pagination?>.unchanged();
    final patch_filtering = previous.filtering != next.filtering
        ? PatchValue<Object?>.set(next.filtering)
        : const PatchValue<Object?>.unchanged();
    final patch_parsers =
        !zorphyCollectionEquals(previous.parsers, next.parsers)
        ? PatchValue<List<Parser>?>.set(next.parsers)
        : const PatchValue<List<Parser>?>.unchanged();
    final patch_clientType = previous.clientType != next.clientType
        ? PatchValue<HttpClientType?>.set(next.clientType)
        : const PatchValue<HttpClientType?>.unchanged();
    final patch_userAgent = previous.userAgent != next.userAgent
        ? PatchValue<UserAgentType?>.set(next.userAgent)
        : const PatchValue<UserAgentType?>.unchanged();
    final patch_headers = previous.headers != next.headers
        ? PatchValue<Object?>.set(next.headers)
        : const PatchValue<Object?>.unchanged();
    final patch_globalSlots = previous.globalSlots != next.globalSlots
        ? PatchValue<Object?>.set(next.globalSlots)
        : const PatchValue<Object?>.unchanged();
    final patch_cookies = previous.cookies != next.cookies
        ? PatchValue<Object?>.set(next.cookies)
        : const PatchValue<Object?>.unchanged();
    final patch_body = previous.body != next.body
        ? PatchValue<Object?>.set(next.body)
        : const PatchValue<Object?>.unchanged();
    final patch_requestType = previous.requestType != next.requestType
        ? PatchValue<RequestType?>.set(next.requestType)
        : const PatchValue<RequestType?>.unchanged();
    final patch_responseType = previous.responseType != next.responseType
        ? PatchValue<HttpResponseType?>.set(next.responseType)
        : const PatchValue<HttpResponseType?>.unchanged();
    final patch_pageType = previous.pageType != next.pageType
        ? PatchValue<String?>.set(next.pageType)
        : const PatchValue<String?>.unchanged();
    final patch_timeout = previous.timeout != next.timeout
        ? PatchValue<int?>.set(next.timeout)
        : const PatchValue<int?>.unchanged();
    final patch_useSparkUrlForParsing =
        previous.useSparkUrlForParsing != next.useSparkUrlForParsing
        ? PatchValue<bool>.set(next.useSparkUrlForParsing)
        : const PatchValue<bool>.unchanged();
    final patch_forceRefresh = previous.forceRefresh != next.forceRefresh
        ? PatchValue<bool>.set(next.forceRefresh)
        : const PatchValue<bool>.unchanged();
    final patch_payloadType = previous.payloadType != next.payloadType
        ? PatchValue<HttpPayload?>.set(next.payloadType)
        : const PatchValue<HttpPayload?>.unchanged();
    final patch_template = previous.template != next.template
        ? PatchValue<UrlTemplate?>.set(next.template)
        : const PatchValue<UrlTemplate?>.unchanged();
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
    final patch_version = previous.version != next.version
        ? PatchValue<int>.set(next.version)
        : const PatchValue<int>.unchanged();
    final patch_countryCode = previous.countryCode != next.countryCode
        ? PatchValue<String?>.set(next.countryCode)
        : const PatchValue<String?>.unchanged();
    final patch_channelSlug = previous.channelSlug != next.channelSlug
        ? PatchValue<String?>.set(next.channelSlug)
        : const PatchValue<String?>.unchanged();
    final patch_versions =
        !zorphyCollectionEquals(previous.versions, next.versions)
        ? PatchValue<List<UrlEndpointVersion>?>.set(next.versions)
        : const PatchValue<List<UrlEndpointVersion>?>.unchanged();
    return UrlEndpointPatch(
      id: patch_id,
      channel: patch_channel,
      priority: patch_priority,
      urlPattern: patch_urlPattern,
      patternType: patch_patternType,
      spaceEncoding: patch_spaceEncoding,
      parameterMappings: patch_parameterMappings,
      additionalParams: patch_additionalParams,
      queryFormat: patch_queryFormat,
      maxQueryLength: patch_maxQueryLength,
      isParsedOnClient: patch_isParsedOnClient,
      name: patch_name,
      pathPatterns: patch_pathPatterns,
      requiresHtml: patch_requiresHtml,
      urlCleaner: patch_urlCleaner,
      pagination: patch_pagination,
      filtering: patch_filtering,
      parsers: patch_parsers,
      clientType: patch_clientType,
      userAgent: patch_userAgent,
      headers: patch_headers,
      globalSlots: patch_globalSlots,
      cookies: patch_cookies,
      body: patch_body,
      requestType: patch_requestType,
      responseType: patch_responseType,
      pageType: patch_pageType,
      timeout: patch_timeout,
      useSparkUrlForParsing: patch_useSparkUrlForParsing,
      forceRefresh: patch_forceRefresh,
      payloadType: patch_payloadType,
      template: patch_template,
      channels: patch_channels,
      createdAt: patch_createdAt,
      updatedAt: patch_updatedAt,
      version: patch_version,
      countryCode: patch_countryCode,
      channelSlug: patch_channelSlug,
      versions: patch_versions,
    );
  }

  static ZorphyBoundaryResult<UrlEndpointPatch> fromWire(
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
    PatchValue<UrlChannel?>? channelValue;
    if (ops != null && ops.containsKey('channel')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['channel'],
        '$prefix/channel',
        violations,
      );
      channelValue = (() {
        if (rawValue == null) return PatchValue<UrlChannel?>.set(null);
        final channelDecoded = ZorphyPatchWire.enumByName<UrlChannel>(
          UrlChannel.values,
          rawValue,
          '$prefix/channel',
          violations,
          mode: mode,
        );
        return channelDecoded == null
            ? null
            : PatchValue<UrlChannel?>.set(channelDecoded);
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
    PatchValue<String>? urlPatternValue;
    if (ops != null && ops.containsKey('urlPattern')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['urlPattern'],
        '$prefix/urlPattern',
        violations,
      );
      urlPatternValue = (() {
        final urlPatternDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/urlPattern',
          violations,
        );
        return urlPatternDecoded == null
            ? null
            : PatchValue<String>.set(urlPatternDecoded);
      })();
    }
    PatchValue<UrlPatternType>? patternTypeValue;
    if (ops != null && ops.containsKey('patternType')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['patternType'],
        '$prefix/patternType',
        violations,
      );
      patternTypeValue = (() {
        final patternTypeDecoded = ZorphyPatchWire.enumByName<UrlPatternType>(
          UrlPatternType.values,
          rawValue,
          '$prefix/patternType',
          violations,
          mode: mode,
        );
        return patternTypeDecoded == null
            ? null
            : PatchValue<UrlPatternType>.set(patternTypeDecoded);
      })();
    }
    PatchValue<SpaceEncoding>? spaceEncodingValue;
    if (ops != null && ops.containsKey('spaceEncoding')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['spaceEncoding'],
        '$prefix/spaceEncoding',
        violations,
      );
      spaceEncodingValue = (() {
        final spaceEncodingDecoded = ZorphyPatchWire.enumByName<SpaceEncoding>(
          SpaceEncoding.values,
          rawValue,
          '$prefix/spaceEncoding',
          violations,
          mode: mode,
        );
        return spaceEncodingDecoded == null
            ? null
            : PatchValue<SpaceEncoding>.set(spaceEncodingDecoded);
      })();
    }
    PatchValue<Object?>? parameterMappingsValue;
    if (ops != null && ops.containsKey('parameterMappings')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['parameterMappings'],
        '$prefix/parameterMappings',
        violations,
      );
      parameterMappingsValue = (() {
        if (rawValue == null) return PatchValue<Object?>.set(null);
        final parameterMappingsDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/parameterMappings',
          violations,
        );
        return parameterMappingsDecoded == null
            ? null
            : PatchValue<Object?>.set(parameterMappingsDecoded);
      })();
    }
    PatchValue<Object?>? additionalParamsValue;
    if (ops != null && ops.containsKey('additionalParams')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['additionalParams'],
        '$prefix/additionalParams',
        violations,
      );
      additionalParamsValue = (() {
        if (rawValue == null) return PatchValue<Object?>.set(null);
        final additionalParamsDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/additionalParams',
          violations,
        );
        return additionalParamsDecoded == null
            ? null
            : PatchValue<Object?>.set(additionalParamsDecoded);
      })();
    }
    PatchValue<String?>? queryFormatValue;
    if (ops != null && ops.containsKey('queryFormat')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['queryFormat'],
        '$prefix/queryFormat',
        violations,
      );
      queryFormatValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final queryFormatDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/queryFormat',
          violations,
        );
        return queryFormatDecoded == null
            ? null
            : PatchValue<String?>.set(queryFormatDecoded);
      })();
    }
    PatchValue<int?>? maxQueryLengthValue;
    if (ops != null && ops.containsKey('maxQueryLength')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['maxQueryLength'],
        '$prefix/maxQueryLength',
        violations,
      );
      maxQueryLengthValue = (() {
        if (rawValue == null) return PatchValue<int?>.set(null);
        final maxQueryLengthDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/maxQueryLength',
          violations,
        );
        return maxQueryLengthDecoded == null
            ? null
            : PatchValue<int?>.set(maxQueryLengthDecoded);
      })();
    }
    PatchValue<bool>? isParsedOnClientValue;
    if (ops != null && ops.containsKey('isParsedOnClient')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['isParsedOnClient'],
        '$prefix/isParsedOnClient',
        violations,
      );
      isParsedOnClientValue = (() {
        final isParsedOnClientDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/isParsedOnClient',
          violations,
        );
        return isParsedOnClientDecoded == null
            ? null
            : PatchValue<bool>.set(isParsedOnClientDecoded);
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
    PatchValue<List<String>?>? pathPatternsValue;
    if (ops != null && ops.containsKey('pathPatterns')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['pathPatterns'],
        '$prefix/pathPatterns',
        violations,
      );
      pathPatternsValue = (() {
        if (rawValue == null) return PatchValue<List<String>?>.set(null);
        final pathPatternsDecoded = ZorphyPatchWire.listValue<String>(
          rawValue,
          '$prefix/pathPatterns',
          violations,
          (element, elementPath, violations) =>
              ZorphyPatchWire.as<String>(element, elementPath, violations),
        );
        return pathPatternsDecoded == null
            ? null
            : PatchValue<List<String>?>.set(pathPatternsDecoded);
      })();
    }
    PatchValue<bool>? requiresHtmlValue;
    if (ops != null && ops.containsKey('requiresHtml')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['requiresHtml'],
        '$prefix/requiresHtml',
        violations,
      );
      requiresHtmlValue = (() {
        final requiresHtmlDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/requiresHtml',
          violations,
        );
        return requiresHtmlDecoded == null
            ? null
            : PatchValue<bool>.set(requiresHtmlDecoded);
      })();
    }
    PatchValue<UrlCleaner?>? urlCleanerValue;
    if (ops != null && ops.containsKey('urlCleaner')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['urlCleaner'],
        '$prefix/urlCleaner',
        violations,
      );
      urlCleanerValue = (() {
        if (rawValue == null) return PatchValue<UrlCleaner?>.set(null);
        final urlCleanerDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/urlCleaner',
            violations,
          );
          return map == null
              ? null
              : UrlCleaner.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<UrlCleaner?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/urlCleaner',
                    ),
                  );
                  return null;
                });
        })();
        return urlCleanerDecoded == null
            ? null
            : PatchValue<UrlCleaner?>.set(urlCleanerDecoded);
      })();
    }
    PatchValue<Pagination?>? paginationValue;
    if (ops != null && ops.containsKey('pagination')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['pagination'],
        '$prefix/pagination',
        violations,
      );
      paginationValue = (() {
        if (rawValue == null) return PatchValue<Pagination?>.set(null);
        final paginationDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/pagination',
            violations,
          );
          return map == null
              ? null
              : Pagination.fromWire(
                  map,
                  mode: mode,
                  maxDepth: maxDepth,
                  depth: (depth) + 1,
                ).fold<Pagination?>((decoded) => decoded, (error) {
                  violations.addAll(
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/pagination',
                    ),
                  );
                  return null;
                });
        })();
        return paginationDecoded == null
            ? null
            : PatchValue<Pagination?>.set(paginationDecoded);
      })();
    }
    PatchValue<Object?>? filteringValue;
    if (ops != null && ops.containsKey('filtering')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['filtering'],
        '$prefix/filtering',
        violations,
      );
      filteringValue = (() {
        if (rawValue == null) return PatchValue<Object?>.set(null);
        final filteringDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/filtering',
          violations,
        );
        return filteringDecoded == null
            ? null
            : PatchValue<Object?>.set(filteringDecoded);
      })();
    }
    PatchValue<List<Parser>?>? parsersValue;
    if (ops != null && ops.containsKey('parsers')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['parsers'],
        '$prefix/parsers',
        violations,
      );
      parsersValue = (() {
        if (rawValue == null) return PatchValue<List<Parser>?>.set(null);
        final parsersDecoded = ZorphyPatchWire.listValue<Parser>(
          rawValue,
          '$prefix/parsers',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : Parser.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<Parser?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return parsersDecoded == null
            ? null
            : PatchValue<List<Parser>?>.set(parsersDecoded);
      })();
    }
    PatchValue<HttpClientType?>? clientTypeValue;
    if (ops != null && ops.containsKey('clientType')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['clientType'],
        '$prefix/clientType',
        violations,
      );
      clientTypeValue = (() {
        if (rawValue == null) return PatchValue<HttpClientType?>.set(null);
        final clientTypeDecoded = ZorphyPatchWire.enumByName<HttpClientType>(
          HttpClientType.values,
          rawValue,
          '$prefix/clientType',
          violations,
          mode: mode,
        );
        return clientTypeDecoded == null
            ? null
            : PatchValue<HttpClientType?>.set(clientTypeDecoded);
      })();
    }
    PatchValue<UserAgentType?>? userAgentValue;
    if (ops != null && ops.containsKey('userAgent')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['userAgent'],
        '$prefix/userAgent',
        violations,
      );
      userAgentValue = (() {
        if (rawValue == null) return PatchValue<UserAgentType?>.set(null);
        final userAgentDecoded = ZorphyPatchWire.enumByName<UserAgentType>(
          UserAgentType.values,
          rawValue,
          '$prefix/userAgent',
          violations,
          mode: mode,
        );
        return userAgentDecoded == null
            ? null
            : PatchValue<UserAgentType?>.set(userAgentDecoded);
      })();
    }
    PatchValue<Object?>? headersValue;
    if (ops != null && ops.containsKey('headers')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['headers'],
        '$prefix/headers',
        violations,
      );
      headersValue = (() {
        if (rawValue == null) return PatchValue<Object?>.set(null);
        final headersDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/headers',
          violations,
        );
        return headersDecoded == null
            ? null
            : PatchValue<Object?>.set(headersDecoded);
      })();
    }
    PatchValue<Object?>? globalSlotsValue;
    if (ops != null && ops.containsKey('globalSlots')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['globalSlots'],
        '$prefix/globalSlots',
        violations,
      );
      globalSlotsValue = (() {
        if (rawValue == null) return PatchValue<Object?>.set(null);
        final globalSlotsDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/globalSlots',
          violations,
        );
        return globalSlotsDecoded == null
            ? null
            : PatchValue<Object?>.set(globalSlotsDecoded);
      })();
    }
    PatchValue<Object?>? cookiesValue;
    if (ops != null && ops.containsKey('cookies')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['cookies'],
        '$prefix/cookies',
        violations,
      );
      cookiesValue = (() {
        if (rawValue == null) return PatchValue<Object?>.set(null);
        final cookiesDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/cookies',
          violations,
        );
        return cookiesDecoded == null
            ? null
            : PatchValue<Object?>.set(cookiesDecoded);
      })();
    }
    PatchValue<Object?>? bodyValue;
    if (ops != null && ops.containsKey('body')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['body'],
        '$prefix/body',
        violations,
      );
      bodyValue = (() {
        if (rawValue == null) return PatchValue<Object?>.set(null);
        final bodyDecoded = ZorphyPatchWire.as<Object>(
          rawValue,
          '$prefix/body',
          violations,
        );
        return bodyDecoded == null
            ? null
            : PatchValue<Object?>.set(bodyDecoded);
      })();
    }
    PatchValue<RequestType?>? requestTypeValue;
    if (ops != null && ops.containsKey('requestType')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['requestType'],
        '$prefix/requestType',
        violations,
      );
      requestTypeValue = (() {
        if (rawValue == null) return PatchValue<RequestType?>.set(null);
        final requestTypeDecoded = ZorphyPatchWire.enumByName<RequestType>(
          RequestType.values,
          rawValue,
          '$prefix/requestType',
          violations,
          mode: mode,
        );
        return requestTypeDecoded == null
            ? null
            : PatchValue<RequestType?>.set(requestTypeDecoded);
      })();
    }
    PatchValue<HttpResponseType?>? responseTypeValue;
    if (ops != null && ops.containsKey('responseType')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['responseType'],
        '$prefix/responseType',
        violations,
      );
      responseTypeValue = (() {
        if (rawValue == null) return PatchValue<HttpResponseType?>.set(null);
        final responseTypeDecoded =
            ZorphyPatchWire.enumByName<HttpResponseType>(
              HttpResponseType.values,
              rawValue,
              '$prefix/responseType',
              violations,
              mode: mode,
            );
        return responseTypeDecoded == null
            ? null
            : PatchValue<HttpResponseType?>.set(responseTypeDecoded);
      })();
    }
    PatchValue<String?>? pageTypeValue;
    if (ops != null && ops.containsKey('pageType')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['pageType'],
        '$prefix/pageType',
        violations,
      );
      pageTypeValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final pageTypeDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/pageType',
          violations,
        );
        return pageTypeDecoded == null
            ? null
            : PatchValue<String?>.set(pageTypeDecoded);
      })();
    }
    PatchValue<int?>? timeoutValue;
    if (ops != null && ops.containsKey('timeout')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['timeout'],
        '$prefix/timeout',
        violations,
      );
      timeoutValue = (() {
        if (rawValue == null) return PatchValue<int?>.set(null);
        final timeoutDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/timeout',
          violations,
        );
        return timeoutDecoded == null
            ? null
            : PatchValue<int?>.set(timeoutDecoded);
      })();
    }
    PatchValue<bool>? useSparkUrlForParsingValue;
    if (ops != null && ops.containsKey('useSparkUrlForParsing')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['useSparkUrlForParsing'],
        '$prefix/useSparkUrlForParsing',
        violations,
      );
      useSparkUrlForParsingValue = (() {
        final useSparkUrlForParsingDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/useSparkUrlForParsing',
          violations,
        );
        return useSparkUrlForParsingDecoded == null
            ? null
            : PatchValue<bool>.set(useSparkUrlForParsingDecoded);
      })();
    }
    PatchValue<bool>? forceRefreshValue;
    if (ops != null && ops.containsKey('forceRefresh')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['forceRefresh'],
        '$prefix/forceRefresh',
        violations,
      );
      forceRefreshValue = (() {
        final forceRefreshDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/forceRefresh',
          violations,
        );
        return forceRefreshDecoded == null
            ? null
            : PatchValue<bool>.set(forceRefreshDecoded);
      })();
    }
    PatchValue<HttpPayload?>? payloadTypeValue;
    if (ops != null && ops.containsKey('payloadType')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['payloadType'],
        '$prefix/payloadType',
        violations,
      );
      payloadTypeValue = (() {
        if (rawValue == null) return PatchValue<HttpPayload?>.set(null);
        final payloadTypeDecoded = ZorphyPatchWire.enumByName<HttpPayload>(
          HttpPayload.values,
          rawValue,
          '$prefix/payloadType',
          violations,
          mode: mode,
        );
        return payloadTypeDecoded == null
            ? null
            : PatchValue<HttpPayload?>.set(payloadTypeDecoded);
      })();
    }
    PatchValue<UrlTemplate?>? templateValue;
    if (ops != null && ops.containsKey('template')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['template'],
        '$prefix/template',
        violations,
      );
      templateValue = (() {
        if (rawValue == null) return PatchValue<UrlTemplate?>.set(null);
        final templateDecoded = (() {
          final map = ZorphyPatchWire.asObject(
            rawValue,
            '$prefix/template',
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
                    ZorphyPatchWire.prefix(
                      error.violations,
                      '$prefix/template',
                    ),
                  );
                  return null;
                });
        })();
        return templateDecoded == null
            ? null
            : PatchValue<UrlTemplate?>.set(templateDecoded);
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
    PatchValue<int>? versionValue;
    if (ops != null && ops.containsKey('version')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['version'],
        '$prefix/version',
        violations,
      );
      versionValue = (() {
        final versionDecoded = ZorphyPatchWire.as<int>(
          rawValue,
          '$prefix/version',
          violations,
        );
        return versionDecoded == null
            ? null
            : PatchValue<int>.set(versionDecoded);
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
    PatchValue<String?>? channelSlugValue;
    if (ops != null && ops.containsKey('channelSlug')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['channelSlug'],
        '$prefix/channelSlug',
        violations,
      );
      channelSlugValue = (() {
        if (rawValue == null) return PatchValue<String?>.set(null);
        final channelSlugDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/channelSlug',
          violations,
        );
        return channelSlugDecoded == null
            ? null
            : PatchValue<String?>.set(channelSlugDecoded);
      })();
    }
    PatchValue<List<UrlEndpointVersion>?>? versionsValue;
    if (ops != null && ops.containsKey('versions')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['versions'],
        '$prefix/versions',
        violations,
      );
      versionsValue = (() {
        if (rawValue == null)
          return PatchValue<List<UrlEndpointVersion>?>.set(null);
        final versionsDecoded = ZorphyPatchWire.listValue<UrlEndpointVersion>(
          rawValue,
          '$prefix/versions',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : UrlEndpointVersion.fromWire(
                    map,
                    mode: mode,
                    maxDepth: maxDepth,
                    depth: (depth) + 1,
                  ).fold<UrlEndpointVersion?>((decoded) => decoded, (error) {
                    violations.addAll(
                      ZorphyPatchWire.prefix(error.violations, elementPath),
                    );
                    return null;
                  });
          })(),
        );
        return versionsDecoded == null
            ? null
            : PatchValue<List<UrlEndpointVersion>?>.set(versionsDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UrlEndpointPatch>(
        targetType: 'UrlEndpointPatch',
        violations: violations,
      );
    }
    return BoundaryOk<UrlEndpointPatch>(
      UrlEndpointPatch(
        id: idValue ?? const PatchValue<String>.unchanged(),
        channel: channelValue ?? const PatchValue<UrlChannel?>.unchanged(),
        priority: priorityValue ?? const PatchValue<int>.unchanged(),
        urlPattern: urlPatternValue ?? const PatchValue<String>.unchanged(),
        patternType:
            patternTypeValue ?? const PatchValue<UrlPatternType>.unchanged(),
        spaceEncoding:
            spaceEncodingValue ?? const PatchValue<SpaceEncoding>.unchanged(),
        parameterMappings:
            parameterMappingsValue ?? const PatchValue<Object?>.unchanged(),
        additionalParams:
            additionalParamsValue ?? const PatchValue<Object?>.unchanged(),
        queryFormat: queryFormatValue ?? const PatchValue<String?>.unchanged(),
        maxQueryLength:
            maxQueryLengthValue ?? const PatchValue<int?>.unchanged(),
        isParsedOnClient:
            isParsedOnClientValue ?? const PatchValue<bool>.unchanged(),
        name: nameValue ?? const PatchValue<String>.unchanged(),
        pathPatterns:
            pathPatternsValue ?? const PatchValue<List<String>?>.unchanged(),
        requiresHtml: requiresHtmlValue ?? const PatchValue<bool>.unchanged(),
        urlCleaner:
            urlCleanerValue ?? const PatchValue<UrlCleaner?>.unchanged(),
        pagination:
            paginationValue ?? const PatchValue<Pagination?>.unchanged(),
        filtering: filteringValue ?? const PatchValue<Object?>.unchanged(),
        parsers: parsersValue ?? const PatchValue<List<Parser>?>.unchanged(),
        clientType:
            clientTypeValue ?? const PatchValue<HttpClientType?>.unchanged(),
        userAgent:
            userAgentValue ?? const PatchValue<UserAgentType?>.unchanged(),
        headers: headersValue ?? const PatchValue<Object?>.unchanged(),
        globalSlots: globalSlotsValue ?? const PatchValue<Object?>.unchanged(),
        cookies: cookiesValue ?? const PatchValue<Object?>.unchanged(),
        body: bodyValue ?? const PatchValue<Object?>.unchanged(),
        requestType:
            requestTypeValue ?? const PatchValue<RequestType?>.unchanged(),
        responseType:
            responseTypeValue ??
            const PatchValue<HttpResponseType?>.unchanged(),
        pageType: pageTypeValue ?? const PatchValue<String?>.unchanged(),
        timeout: timeoutValue ?? const PatchValue<int?>.unchanged(),
        useSparkUrlForParsing:
            useSparkUrlForParsingValue ?? const PatchValue<bool>.unchanged(),
        forceRefresh: forceRefreshValue ?? const PatchValue<bool>.unchanged(),
        payloadType:
            payloadTypeValue ?? const PatchValue<HttpPayload?>.unchanged(),
        template: templateValue ?? const PatchValue<UrlTemplate?>.unchanged(),
        channels: channelsValue ?? const PatchValue<List<Channel>>.unchanged(),
        createdAt: createdAtValue ?? const PatchValue<DateTime>.unchanged(),
        updatedAt: updatedAtValue ?? const PatchValue<DateTime>.unchanged(),
        version: versionValue ?? const PatchValue<int>.unchanged(),
        countryCode: countryCodeValue ?? const PatchValue<String?>.unchanged(),
        channelSlug: channelSlugValue ?? const PatchValue<String?>.unchanged(),
        versions:
            versionsValue ??
            const PatchValue<List<UrlEndpointVersion>?>.unchanged(),
      ),
    );
  }
}

class UrlEndpointMockData {
  UrlEndpointMockData._();

  static UrlEndpoint single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'UrlEndpointMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UrlEndpoint.fromTrusted(
      id: 'id-${seed}',
      channel: UrlChannel.values[seed % UrlChannel.values.length],
      priority: seed % 97 + 548,
      urlPattern: 'urlpattern-${seed}',
      patternType: UrlPatternType.values[seed % UrlPatternType.values.length],
      spaceEncoding: SpaceEncoding.values[seed % SpaceEncoding.values.length],
      queryFormat: 'queryformat-${seed}',
      maxQueryLength: seed % 97 + 730,
      isParsedOnClient: (seed + 293) % 2 == 0,
      name: 'name-${seed}',
      pathPatterns: ['pathpatterns-${seed}'],
      requiresHtml: (seed + 425) % 2 == 0,
      urlCleaner: UrlCleanerMockData.maybeSingle(seed: seed, depth: depth + 1),
      pagination: PaginationMockData.maybeSingle(seed: seed, depth: depth + 1),
      parsers: [?ParserMockData.maybeSingle(seed: seed, depth: depth + 1)],
      clientType: HttpClientType.values[seed % HttpClientType.values.length],
      userAgent: UserAgentType.values[seed % UserAgentType.values.length],
      requestType: RequestType.values[seed % RequestType.values.length],
      responseType:
          HttpResponseType.values[seed % HttpResponseType.values.length],
      pageType: 'pagetype-${seed}',
      timeout: seed % 97 + 945,
      useSparkUrlForParsing: seed.isEven,
      forceRefresh: seed.isEven,
      payloadType: HttpPayload.values[seed % HttpPayload.values.length],
      template: UrlTemplateMockData.maybeSingle(seed: seed, depth: depth + 1),
      channels: [?ChannelMockData.maybeSingle(seed: seed, depth: depth + 1)],
      createdAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 299)),
      updatedAt: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 334)),
      version: seed % 97 + 424,
      countryCode: 'countrycode-${seed}',
      channelSlug: 'channelslug-${seed}',
      versions: [
        ?UrlEndpointVersionMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
    );
  }

  static UrlEndpoint? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UrlEndpoint> list({int count = 10}) {
    return List<UrlEndpoint>.generate(count, (index) => single(seed: index));
  }

  static UrlEndpointPatch samplePatch() {
    var patch = UrlEndpointPatch();
    patch = patch.withId('id-${0}');
    patch = patch.withChannel(UrlChannel.values[0 % UrlChannel.values.length]);
    patch = patch.withPriority(0 % 97 + 548);
    patch = patch.withUrlPattern('urlpattern-${0}');
    patch = patch.withPatternType(
      UrlPatternType.values[0 % UrlPatternType.values.length],
    );
    patch = patch.withSpaceEncoding(
      SpaceEncoding.values[0 % SpaceEncoding.values.length],
    );
    patch = patch.withQueryFormat('queryformat-${0}');
    patch = patch.withMaxQueryLength(0 % 97 + 730);
    patch = patch.withIsParsedOnClient((0 + 293) % 2 == 0);
    patch = patch.withName('name-${0}');
    patch = patch.withPathPatterns(['pathpatterns-${0}']);
    patch = patch.withRequiresHtml((0 + 425) % 2 == 0);
    patch = patch.withClientType(
      HttpClientType.values[0 % HttpClientType.values.length],
    );
    patch = patch.withUserAgent(
      UserAgentType.values[0 % UserAgentType.values.length],
    );
    patch = patch.withRequestType(
      RequestType.values[0 % RequestType.values.length],
    );
    patch = patch.withResponseType(
      HttpResponseType.values[0 % HttpResponseType.values.length],
    );
    patch = patch.withPageType('pagetype-${0}');
    patch = patch.withTimeout(0 % 97 + 945);
    patch = patch.withUseSparkUrlForParsing(0.isEven);
    patch = patch.withForceRefresh(0.isEven);
    patch = patch.withPayloadType(
      HttpPayload.values[0 % HttpPayload.values.length],
    );
    patch = patch.withCreatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 299)),
    );
    patch = patch.withUpdatedAt(
      DateTime.utc(2026, 1, 1).add(Duration(hours: 0 + 334)),
    );
    patch = patch.withVersion(0 % 97 + 424);
    patch = patch.withCountryCode('countrycode-${0}');
    patch = patch.withChannelSlug('channelslug-${0}');
    return patch;
  }
}

class UrlEndpointWireFixtures {
  UrlEndpointWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UrlEndpointMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('priority'));
    maps.add(Map<String, Object?>.of(base)..['priority'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('urlPattern'));
    maps.add(Map<String, Object?>.of(base)..['urlPattern'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('patternType'));
    maps.add(Map<String, Object?>.of(base)..remove('spaceEncoding'));
    maps.add(Map<String, Object?>.of(base)..['queryFormat'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['maxQueryLength'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('isParsedOnClient'));
    maps.add(
      Map<String, Object?>.of(base)..['isParsedOnClient'] = 'not-a-bool',
    );
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['pathPatterns'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('requiresHtml'));
    maps.add(Map<String, Object?>.of(base)..['requiresHtml'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['parsers'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['pageType'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['timeout'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('useSparkUrlForParsing'));
    maps.add(
      Map<String, Object?>.of(base)..['useSparkUrlForParsing'] = 'not-a-bool',
    );
    maps.add(Map<String, Object?>.of(base)..remove('forceRefresh'));
    maps.add(Map<String, Object?>.of(base)..['forceRefresh'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..remove('channels'));
    maps.add(Map<String, Object?>.of(base)..['channels'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('createdAt'));
    maps.add(Map<String, Object?>.of(base)..['createdAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('updatedAt'));
    maps.add(Map<String, Object?>.of(base)..['updatedAt'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..remove('version'));
    maps.add(Map<String, Object?>.of(base)..['version'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..['countryCode'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['channelSlug'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['versions'] = 'not-a-list');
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

/// Typed lenses over [UrlEndpoint] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UrlEndpoint.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UrlEndpointLenses {
  const UrlEndpointLenses();

  ZorphyLens<UrlEndpoint, String> get id =>
      const ZorphyLens<UrlEndpoint, String>(
        path: UrlEndpoint.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(UrlEndpoint root) => root.id;

  static UrlEndpoint _setId(UrlEndpoint root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<UrlEndpoint, UrlChannel?> get channel =>
      const ZorphyLens<UrlEndpoint, UrlChannel?>(
        path: UrlEndpoint.channelPointer,
        get: _getChannel,
        set: _setChannel,
      );

  static UrlChannel? _getChannel(UrlEndpoint root) => root.channel;

  static UrlEndpoint _setChannel(UrlEndpoint root, UrlChannel? value) =>
      root.copyWith(channel: value);

  ZorphyLens<UrlEndpoint, int> get priority =>
      const ZorphyLens<UrlEndpoint, int>(
        path: UrlEndpoint.priorityPointer,
        get: _getPriority,
        set: _setPriority,
      );

  static int _getPriority(UrlEndpoint root) => root.priority;

  static UrlEndpoint _setPriority(UrlEndpoint root, int value) =>
      root.copyWith(priority: value);

  ZorphyLens<UrlEndpoint, String> get urlPattern =>
      const ZorphyLens<UrlEndpoint, String>(
        path: UrlEndpoint.urlPatternPointer,
        get: _getUrlPattern,
        set: _setUrlPattern,
      );

  static String _getUrlPattern(UrlEndpoint root) => root.urlPattern;

  static UrlEndpoint _setUrlPattern(UrlEndpoint root, String value) =>
      root.copyWith(urlPattern: value);

  ZorphyLens<UrlEndpoint, UrlPatternType> get patternType =>
      const ZorphyLens<UrlEndpoint, UrlPatternType>(
        path: UrlEndpoint.patternTypePointer,
        get: _getPatternType,
        set: _setPatternType,
      );

  static UrlPatternType _getPatternType(UrlEndpoint root) => root.patternType;

  static UrlEndpoint _setPatternType(UrlEndpoint root, UrlPatternType value) =>
      root.copyWith(patternType: value);

  ZorphyLens<UrlEndpoint, SpaceEncoding> get spaceEncoding =>
      const ZorphyLens<UrlEndpoint, SpaceEncoding>(
        path: UrlEndpoint.spaceEncodingPointer,
        get: _getSpaceEncoding,
        set: _setSpaceEncoding,
      );

  static SpaceEncoding _getSpaceEncoding(UrlEndpoint root) =>
      root.spaceEncoding;

  static UrlEndpoint _setSpaceEncoding(UrlEndpoint root, SpaceEncoding value) =>
      root.copyWith(spaceEncoding: value);

  ZorphyLens<UrlEndpoint, Object?> get parameterMappings =>
      const ZorphyLens<UrlEndpoint, Object?>(
        path: UrlEndpoint.parameterMappingsPointer,
        get: _getParameterMappings,
        set: _setParameterMappings,
      );

  static Object? _getParameterMappings(UrlEndpoint root) =>
      root.parameterMappings;

  static UrlEndpoint _setParameterMappings(UrlEndpoint root, Object? value) =>
      root.copyWith(parameterMappings: value);

  ZorphyLens<UrlEndpoint, Object?> get additionalParams =>
      const ZorphyLens<UrlEndpoint, Object?>(
        path: UrlEndpoint.additionalParamsPointer,
        get: _getAdditionalParams,
        set: _setAdditionalParams,
      );

  static Object? _getAdditionalParams(UrlEndpoint root) =>
      root.additionalParams;

  static UrlEndpoint _setAdditionalParams(UrlEndpoint root, Object? value) =>
      root.copyWith(additionalParams: value);

  ZorphyLens<UrlEndpoint, String?> get queryFormat =>
      const ZorphyLens<UrlEndpoint, String?>(
        path: UrlEndpoint.queryFormatPointer,
        get: _getQueryFormat,
        set: _setQueryFormat,
      );

  static String? _getQueryFormat(UrlEndpoint root) => root.queryFormat;

  static UrlEndpoint _setQueryFormat(UrlEndpoint root, String? value) =>
      root.copyWith(queryFormat: value);

  ZorphyLens<UrlEndpoint, int?> get maxQueryLength =>
      const ZorphyLens<UrlEndpoint, int?>(
        path: UrlEndpoint.maxQueryLengthPointer,
        get: _getMaxQueryLength,
        set: _setMaxQueryLength,
      );

  static int? _getMaxQueryLength(UrlEndpoint root) => root.maxQueryLength;

  static UrlEndpoint _setMaxQueryLength(UrlEndpoint root, int? value) =>
      root.copyWith(maxQueryLength: value);

  ZorphyLens<UrlEndpoint, bool> get isParsedOnClient =>
      const ZorphyLens<UrlEndpoint, bool>(
        path: UrlEndpoint.isParsedOnClientPointer,
        get: _getIsParsedOnClient,
        set: _setIsParsedOnClient,
      );

  static bool _getIsParsedOnClient(UrlEndpoint root) => root.isParsedOnClient;

  static UrlEndpoint _setIsParsedOnClient(UrlEndpoint root, bool value) =>
      root.copyWith(isParsedOnClient: value);

  ZorphyLens<UrlEndpoint, String> get name =>
      const ZorphyLens<UrlEndpoint, String>(
        path: UrlEndpoint.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(UrlEndpoint root) => root.name;

  static UrlEndpoint _setName(UrlEndpoint root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<UrlEndpoint, List<String>?> get pathPatterns =>
      const ZorphyLens<UrlEndpoint, List<String>?>(
        path: UrlEndpoint.pathPatternsPointer,
        get: _getPathPatterns,
        set: _setPathPatterns,
      );

  static List<String>? _getPathPatterns(UrlEndpoint root) => root.pathPatterns;

  static UrlEndpoint _setPathPatterns(UrlEndpoint root, List<String>? value) =>
      root.copyWith(pathPatterns: value);

  ZorphyLens<UrlEndpoint, bool> get requiresHtml =>
      const ZorphyLens<UrlEndpoint, bool>(
        path: UrlEndpoint.requiresHtmlPointer,
        get: _getRequiresHtml,
        set: _setRequiresHtml,
      );

  static bool _getRequiresHtml(UrlEndpoint root) => root.requiresHtml;

  static UrlEndpoint _setRequiresHtml(UrlEndpoint root, bool value) =>
      root.copyWith(requiresHtml: value);

  ZorphyLens<UrlEndpoint, UrlCleaner?> get urlCleaner =>
      const ZorphyLens<UrlEndpoint, UrlCleaner?>(
        path: UrlEndpoint.urlCleanerPointer,
        get: _getUrlCleaner,
        set: _setUrlCleaner,
      );

  static UrlCleaner? _getUrlCleaner(UrlEndpoint root) => root.urlCleaner;

  static UrlEndpoint _setUrlCleaner(UrlEndpoint root, UrlCleaner? value) =>
      root.copyWith(urlCleaner: value);

  ZorphyLens<UrlEndpoint, Pagination?> get pagination =>
      const ZorphyLens<UrlEndpoint, Pagination?>(
        path: UrlEndpoint.paginationPointer,
        get: _getPagination,
        set: _setPagination,
      );

  static Pagination? _getPagination(UrlEndpoint root) => root.pagination;

  static UrlEndpoint _setPagination(UrlEndpoint root, Pagination? value) =>
      root.copyWith(pagination: value);

  ZorphyLens<UrlEndpoint, Object?> get filtering =>
      const ZorphyLens<UrlEndpoint, Object?>(
        path: UrlEndpoint.filteringPointer,
        get: _getFiltering,
        set: _setFiltering,
      );

  static Object? _getFiltering(UrlEndpoint root) => root.filtering;

  static UrlEndpoint _setFiltering(UrlEndpoint root, Object? value) =>
      root.copyWith(filtering: value);

  ZorphyLens<UrlEndpoint, List<Parser>?> get parsers =>
      const ZorphyLens<UrlEndpoint, List<Parser>?>(
        path: UrlEndpoint.parsersPointer,
        get: _getParsers,
        set: _setParsers,
      );

  static List<Parser>? _getParsers(UrlEndpoint root) => root.parsers;

  static UrlEndpoint _setParsers(UrlEndpoint root, List<Parser>? value) =>
      root.copyWith(parsers: value);

  ZorphyLens<UrlEndpoint, HttpClientType?> get clientType =>
      const ZorphyLens<UrlEndpoint, HttpClientType?>(
        path: UrlEndpoint.clientTypePointer,
        get: _getClientType,
        set: _setClientType,
      );

  static HttpClientType? _getClientType(UrlEndpoint root) => root.clientType;

  static UrlEndpoint _setClientType(UrlEndpoint root, HttpClientType? value) =>
      root.copyWith(clientType: value);

  ZorphyLens<UrlEndpoint, UserAgentType?> get userAgent =>
      const ZorphyLens<UrlEndpoint, UserAgentType?>(
        path: UrlEndpoint.userAgentPointer,
        get: _getUserAgent,
        set: _setUserAgent,
      );

  static UserAgentType? _getUserAgent(UrlEndpoint root) => root.userAgent;

  static UrlEndpoint _setUserAgent(UrlEndpoint root, UserAgentType? value) =>
      root.copyWith(userAgent: value);

  ZorphyLens<UrlEndpoint, Object?> get headers =>
      const ZorphyLens<UrlEndpoint, Object?>(
        path: UrlEndpoint.headersPointer,
        get: _getHeaders,
        set: _setHeaders,
      );

  static Object? _getHeaders(UrlEndpoint root) => root.headers;

  static UrlEndpoint _setHeaders(UrlEndpoint root, Object? value) =>
      root.copyWith(headers: value);

  ZorphyLens<UrlEndpoint, Object?> get globalSlots =>
      const ZorphyLens<UrlEndpoint, Object?>(
        path: UrlEndpoint.globalSlotsPointer,
        get: _getGlobalSlots,
        set: _setGlobalSlots,
      );

  static Object? _getGlobalSlots(UrlEndpoint root) => root.globalSlots;

  static UrlEndpoint _setGlobalSlots(UrlEndpoint root, Object? value) =>
      root.copyWith(globalSlots: value);

  ZorphyLens<UrlEndpoint, Object?> get cookies =>
      const ZorphyLens<UrlEndpoint, Object?>(
        path: UrlEndpoint.cookiesPointer,
        get: _getCookies,
        set: _setCookies,
      );

  static Object? _getCookies(UrlEndpoint root) => root.cookies;

  static UrlEndpoint _setCookies(UrlEndpoint root, Object? value) =>
      root.copyWith(cookies: value);

  ZorphyLens<UrlEndpoint, Object?> get body =>
      const ZorphyLens<UrlEndpoint, Object?>(
        path: UrlEndpoint.bodyPointer,
        get: _getBody,
        set: _setBody,
      );

  static Object? _getBody(UrlEndpoint root) => root.body;

  static UrlEndpoint _setBody(UrlEndpoint root, Object? value) =>
      root.copyWith(body: value);

  ZorphyLens<UrlEndpoint, RequestType?> get requestType =>
      const ZorphyLens<UrlEndpoint, RequestType?>(
        path: UrlEndpoint.requestTypePointer,
        get: _getRequestType,
        set: _setRequestType,
      );

  static RequestType? _getRequestType(UrlEndpoint root) => root.requestType;

  static UrlEndpoint _setRequestType(UrlEndpoint root, RequestType? value) =>
      root.copyWith(requestType: value);

  ZorphyLens<UrlEndpoint, HttpResponseType?> get responseType =>
      const ZorphyLens<UrlEndpoint, HttpResponseType?>(
        path: UrlEndpoint.responseTypePointer,
        get: _getResponseType,
        set: _setResponseType,
      );

  static HttpResponseType? _getResponseType(UrlEndpoint root) =>
      root.responseType;

  static UrlEndpoint _setResponseType(
    UrlEndpoint root,
    HttpResponseType? value,
  ) => root.copyWith(responseType: value);

  ZorphyLens<UrlEndpoint, String?> get pageType =>
      const ZorphyLens<UrlEndpoint, String?>(
        path: UrlEndpoint.pageTypePointer,
        get: _getPageType,
        set: _setPageType,
      );

  static String? _getPageType(UrlEndpoint root) => root.pageType;

  static UrlEndpoint _setPageType(UrlEndpoint root, String? value) =>
      root.copyWith(pageType: value);

  ZorphyLens<UrlEndpoint, int?> get timeout =>
      const ZorphyLens<UrlEndpoint, int?>(
        path: UrlEndpoint.timeoutPointer,
        get: _getTimeout,
        set: _setTimeout,
      );

  static int? _getTimeout(UrlEndpoint root) => root.timeout;

  static UrlEndpoint _setTimeout(UrlEndpoint root, int? value) =>
      root.copyWith(timeout: value);

  ZorphyLens<UrlEndpoint, bool> get useSparkUrlForParsing =>
      const ZorphyLens<UrlEndpoint, bool>(
        path: UrlEndpoint.useSparkUrlForParsingPointer,
        get: _getUseSparkUrlForParsing,
        set: _setUseSparkUrlForParsing,
      );

  static bool _getUseSparkUrlForParsing(UrlEndpoint root) =>
      root.useSparkUrlForParsing;

  static UrlEndpoint _setUseSparkUrlForParsing(UrlEndpoint root, bool value) =>
      root.copyWith(useSparkUrlForParsing: value);

  ZorphyLens<UrlEndpoint, bool> get forceRefresh =>
      const ZorphyLens<UrlEndpoint, bool>(
        path: UrlEndpoint.forceRefreshPointer,
        get: _getForceRefresh,
        set: _setForceRefresh,
      );

  static bool _getForceRefresh(UrlEndpoint root) => root.forceRefresh;

  static UrlEndpoint _setForceRefresh(UrlEndpoint root, bool value) =>
      root.copyWith(forceRefresh: value);

  ZorphyLens<UrlEndpoint, HttpPayload?> get payloadType =>
      const ZorphyLens<UrlEndpoint, HttpPayload?>(
        path: UrlEndpoint.payloadTypePointer,
        get: _getPayloadType,
        set: _setPayloadType,
      );

  static HttpPayload? _getPayloadType(UrlEndpoint root) => root.payloadType;

  static UrlEndpoint _setPayloadType(UrlEndpoint root, HttpPayload? value) =>
      root.copyWith(payloadType: value);

  ZorphyLens<UrlEndpoint, UrlTemplate?> get template =>
      const ZorphyLens<UrlEndpoint, UrlTemplate?>(
        path: UrlEndpoint.templatePointer,
        get: _getTemplate,
        set: _setTemplate,
      );

  static UrlTemplate? _getTemplate(UrlEndpoint root) => root.template;

  static UrlEndpoint _setTemplate(UrlEndpoint root, UrlTemplate? value) =>
      root.copyWith(template: value);

  ZorphyLens<UrlEndpoint, List<Channel>> get channels =>
      const ZorphyLens<UrlEndpoint, List<Channel>>(
        path: UrlEndpoint.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static List<Channel> _getChannels(UrlEndpoint root) => root.channels;

  static UrlEndpoint _setChannels(UrlEndpoint root, List<Channel> value) =>
      root.copyWith(channels: value);

  ZorphyLens<UrlEndpoint, DateTime> get createdAt =>
      const ZorphyLens<UrlEndpoint, DateTime>(
        path: UrlEndpoint.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static DateTime _getCreatedAt(UrlEndpoint root) => root.createdAt;

  static UrlEndpoint _setCreatedAt(UrlEndpoint root, DateTime value) =>
      root.copyWith(createdAt: value);

  ZorphyLens<UrlEndpoint, DateTime> get updatedAt =>
      const ZorphyLens<UrlEndpoint, DateTime>(
        path: UrlEndpoint.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static DateTime _getUpdatedAt(UrlEndpoint root) => root.updatedAt;

  static UrlEndpoint _setUpdatedAt(UrlEndpoint root, DateTime value) =>
      root.copyWith(updatedAt: value);

  ZorphyLens<UrlEndpoint, int> get version =>
      const ZorphyLens<UrlEndpoint, int>(
        path: UrlEndpoint.versionPointer,
        get: _getVersion,
        set: _setVersion,
      );

  static int _getVersion(UrlEndpoint root) => root.version;

  static UrlEndpoint _setVersion(UrlEndpoint root, int value) =>
      root.copyWith(version: value);

  ZorphyLens<UrlEndpoint, String?> get countryCode =>
      const ZorphyLens<UrlEndpoint, String?>(
        path: UrlEndpoint.countryCodePointer,
        get: _getCountryCode,
        set: _setCountryCode,
      );

  static String? _getCountryCode(UrlEndpoint root) => root.countryCode;

  static UrlEndpoint _setCountryCode(UrlEndpoint root, String? value) =>
      root.copyWith(countryCode: value);

  ZorphyLens<UrlEndpoint, String?> get channelSlug =>
      const ZorphyLens<UrlEndpoint, String?>(
        path: UrlEndpoint.channelSlugPointer,
        get: _getChannelSlug,
        set: _setChannelSlug,
      );

  static String? _getChannelSlug(UrlEndpoint root) => root.channelSlug;

  static UrlEndpoint _setChannelSlug(UrlEndpoint root, String? value) =>
      root.copyWith(channelSlug: value);

  ZorphyLens<UrlEndpoint, List<UrlEndpointVersion>?> get versions =>
      const ZorphyLens<UrlEndpoint, List<UrlEndpointVersion>?>(
        path: UrlEndpoint.versionsPointer,
        get: _getVersions,
        set: _setVersions,
      );

  static List<UrlEndpointVersion>? _getVersions(UrlEndpoint root) =>
      root.versions;

  static UrlEndpoint _setVersions(
    UrlEndpoint root,
    List<UrlEndpointVersion>? value,
  ) => root.copyWith(versions: value);
}

/// Typed field descriptors over [UrlEndpoint] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UrlEndpointFields.all`.
abstract final class UrlEndpointFields {
  static const ZorphyField<UrlEndpoint, String> id =
      ZorphyField<UrlEndpoint, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: UrlEndpoint.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<UrlEndpoint, UrlChannel?> channel =
      ZorphyField<UrlEndpoint, UrlChannel?>(
        name: 'channel',
        jsonKey: 'channel',
        pointer: UrlEndpoint.channelPointer,
        get: _getChannel,
        set: _setChannel,
      );

  static const ZorphyField<UrlEndpoint, int> priority =
      ZorphyField<UrlEndpoint, int>(
        name: 'priority',
        jsonKey: 'priority',
        pointer: UrlEndpoint.priorityPointer,
        get: _getPriority,
        set: _setPriority,
      );

  static const ZorphyField<UrlEndpoint, String> urlPattern =
      ZorphyField<UrlEndpoint, String>(
        name: 'urlPattern',
        jsonKey: 'urlPattern',
        pointer: UrlEndpoint.urlPatternPointer,
        get: _getUrlPattern,
        set: _setUrlPattern,
      );

  static const ZorphyField<UrlEndpoint, UrlPatternType> patternType =
      ZorphyField<UrlEndpoint, UrlPatternType>(
        name: 'patternType',
        jsonKey: 'patternType',
        pointer: UrlEndpoint.patternTypePointer,
        get: _getPatternType,
        set: _setPatternType,
      );

  static const ZorphyField<UrlEndpoint, SpaceEncoding> spaceEncoding =
      ZorphyField<UrlEndpoint, SpaceEncoding>(
        name: 'spaceEncoding',
        jsonKey: 'spaceEncoding',
        pointer: UrlEndpoint.spaceEncodingPointer,
        get: _getSpaceEncoding,
        set: _setSpaceEncoding,
      );

  static const ZorphyField<UrlEndpoint, Object?> parameterMappings =
      ZorphyField<UrlEndpoint, Object?>(
        name: 'parameterMappings',
        jsonKey: 'parameterMappings',
        pointer: UrlEndpoint.parameterMappingsPointer,
        get: _getParameterMappings,
        set: _setParameterMappings,
      );

  static const ZorphyField<UrlEndpoint, Object?> additionalParams =
      ZorphyField<UrlEndpoint, Object?>(
        name: 'additionalParams',
        jsonKey: 'additionalParams',
        pointer: UrlEndpoint.additionalParamsPointer,
        get: _getAdditionalParams,
        set: _setAdditionalParams,
      );

  static const ZorphyField<UrlEndpoint, String?> queryFormat =
      ZorphyField<UrlEndpoint, String?>(
        name: 'queryFormat',
        jsonKey: 'queryFormat',
        pointer: UrlEndpoint.queryFormatPointer,
        get: _getQueryFormat,
        set: _setQueryFormat,
      );

  static const ZorphyField<UrlEndpoint, int?> maxQueryLength =
      ZorphyField<UrlEndpoint, int?>(
        name: 'maxQueryLength',
        jsonKey: 'maxQueryLength',
        pointer: UrlEndpoint.maxQueryLengthPointer,
        get: _getMaxQueryLength,
        set: _setMaxQueryLength,
      );

  static const ZorphyField<UrlEndpoint, bool> isParsedOnClient =
      ZorphyField<UrlEndpoint, bool>(
        name: 'isParsedOnClient',
        jsonKey: 'isParsedOnClient',
        pointer: UrlEndpoint.isParsedOnClientPointer,
        get: _getIsParsedOnClient,
        set: _setIsParsedOnClient,
      );

  static const ZorphyField<UrlEndpoint, String> name =
      ZorphyField<UrlEndpoint, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: UrlEndpoint.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<UrlEndpoint, List<String>?> pathPatterns =
      ZorphyField<UrlEndpoint, List<String>?>(
        name: 'pathPatterns',
        jsonKey: 'pathPatterns',
        pointer: UrlEndpoint.pathPatternsPointer,
        get: _getPathPatterns,
        set: _setPathPatterns,
      );

  static const ZorphyField<UrlEndpoint, bool> requiresHtml =
      ZorphyField<UrlEndpoint, bool>(
        name: 'requiresHtml',
        jsonKey: 'requiresHtml',
        pointer: UrlEndpoint.requiresHtmlPointer,
        get: _getRequiresHtml,
        set: _setRequiresHtml,
      );

  static const ZorphyField<UrlEndpoint, UrlCleaner?> urlCleaner =
      ZorphyField<UrlEndpoint, UrlCleaner?>(
        name: 'urlCleaner',
        jsonKey: 'urlCleaner',
        pointer: UrlEndpoint.urlCleanerPointer,
        get: _getUrlCleaner,
        set: _setUrlCleaner,
      );

  static const ZorphyField<UrlEndpoint, Pagination?> pagination =
      ZorphyField<UrlEndpoint, Pagination?>(
        name: 'pagination',
        jsonKey: 'pagination',
        pointer: UrlEndpoint.paginationPointer,
        get: _getPagination,
        set: _setPagination,
      );

  static const ZorphyField<UrlEndpoint, Object?> filtering =
      ZorphyField<UrlEndpoint, Object?>(
        name: 'filtering',
        jsonKey: 'filtering',
        pointer: UrlEndpoint.filteringPointer,
        get: _getFiltering,
        set: _setFiltering,
      );

  static const ZorphyField<UrlEndpoint, List<Parser>?> parsers =
      ZorphyField<UrlEndpoint, List<Parser>?>(
        name: 'parsers',
        jsonKey: 'parsers',
        pointer: UrlEndpoint.parsersPointer,
        get: _getParsers,
        set: _setParsers,
      );

  static const ZorphyField<UrlEndpoint, HttpClientType?> clientType =
      ZorphyField<UrlEndpoint, HttpClientType?>(
        name: 'clientType',
        jsonKey: 'clientType',
        pointer: UrlEndpoint.clientTypePointer,
        get: _getClientType,
        set: _setClientType,
      );

  static const ZorphyField<UrlEndpoint, UserAgentType?> userAgent =
      ZorphyField<UrlEndpoint, UserAgentType?>(
        name: 'userAgent',
        jsonKey: 'userAgent',
        pointer: UrlEndpoint.userAgentPointer,
        get: _getUserAgent,
        set: _setUserAgent,
      );

  static const ZorphyField<UrlEndpoint, Object?> headers =
      ZorphyField<UrlEndpoint, Object?>(
        name: 'headers',
        jsonKey: 'headers',
        pointer: UrlEndpoint.headersPointer,
        get: _getHeaders,
        set: _setHeaders,
      );

  static const ZorphyField<UrlEndpoint, Object?> globalSlots =
      ZorphyField<UrlEndpoint, Object?>(
        name: 'globalSlots',
        jsonKey: 'globalSlots',
        pointer: UrlEndpoint.globalSlotsPointer,
        get: _getGlobalSlots,
        set: _setGlobalSlots,
      );

  static const ZorphyField<UrlEndpoint, Object?> cookies =
      ZorphyField<UrlEndpoint, Object?>(
        name: 'cookies',
        jsonKey: 'cookies',
        pointer: UrlEndpoint.cookiesPointer,
        get: _getCookies,
        set: _setCookies,
      );

  static const ZorphyField<UrlEndpoint, Object?> body =
      ZorphyField<UrlEndpoint, Object?>(
        name: 'body',
        jsonKey: 'body',
        pointer: UrlEndpoint.bodyPointer,
        get: _getBody,
        set: _setBody,
      );

  static const ZorphyField<UrlEndpoint, RequestType?> requestType =
      ZorphyField<UrlEndpoint, RequestType?>(
        name: 'requestType',
        jsonKey: 'requestType',
        pointer: UrlEndpoint.requestTypePointer,
        get: _getRequestType,
        set: _setRequestType,
      );

  static const ZorphyField<UrlEndpoint, HttpResponseType?> responseType =
      ZorphyField<UrlEndpoint, HttpResponseType?>(
        name: 'responseType',
        jsonKey: 'responseType',
        pointer: UrlEndpoint.responseTypePointer,
        get: _getResponseType,
        set: _setResponseType,
      );

  static const ZorphyField<UrlEndpoint, String?> pageType =
      ZorphyField<UrlEndpoint, String?>(
        name: 'pageType',
        jsonKey: 'pageType',
        pointer: UrlEndpoint.pageTypePointer,
        get: _getPageType,
        set: _setPageType,
      );

  static const ZorphyField<UrlEndpoint, int?> timeout =
      ZorphyField<UrlEndpoint, int?>(
        name: 'timeout',
        jsonKey: 'timeout',
        pointer: UrlEndpoint.timeoutPointer,
        get: _getTimeout,
        set: _setTimeout,
      );

  static const ZorphyField<UrlEndpoint, bool> useSparkUrlForParsing =
      ZorphyField<UrlEndpoint, bool>(
        name: 'useSparkUrlForParsing',
        jsonKey: 'useSparkUrlForParsing',
        pointer: UrlEndpoint.useSparkUrlForParsingPointer,
        get: _getUseSparkUrlForParsing,
        set: _setUseSparkUrlForParsing,
      );

  static const ZorphyField<UrlEndpoint, bool> forceRefresh =
      ZorphyField<UrlEndpoint, bool>(
        name: 'forceRefresh',
        jsonKey: 'forceRefresh',
        pointer: UrlEndpoint.forceRefreshPointer,
        get: _getForceRefresh,
        set: _setForceRefresh,
      );

  static const ZorphyField<UrlEndpoint, HttpPayload?> payloadType =
      ZorphyField<UrlEndpoint, HttpPayload?>(
        name: 'payloadType',
        jsonKey: 'payloadType',
        pointer: UrlEndpoint.payloadTypePointer,
        get: _getPayloadType,
        set: _setPayloadType,
      );

  static const ZorphyField<UrlEndpoint, UrlTemplate?> template =
      ZorphyField<UrlEndpoint, UrlTemplate?>(
        name: 'template',
        jsonKey: 'template',
        pointer: UrlEndpoint.templatePointer,
        get: _getTemplate,
        set: _setTemplate,
      );

  static const ZorphyField<UrlEndpoint, List<Channel>> channels =
      ZorphyField<UrlEndpoint, List<Channel>>(
        name: 'channels',
        jsonKey: 'channels',
        pointer: UrlEndpoint.channelsPointer,
        get: _getChannels,
        set: _setChannels,
      );

  static const ZorphyField<UrlEndpoint, DateTime> createdAt =
      ZorphyField<UrlEndpoint, DateTime>(
        name: 'createdAt',
        jsonKey: 'createdAt',
        pointer: UrlEndpoint.createdAtPointer,
        get: _getCreatedAt,
        set: _setCreatedAt,
      );

  static const ZorphyField<UrlEndpoint, DateTime> updatedAt =
      ZorphyField<UrlEndpoint, DateTime>(
        name: 'updatedAt',
        jsonKey: 'updatedAt',
        pointer: UrlEndpoint.updatedAtPointer,
        get: _getUpdatedAt,
        set: _setUpdatedAt,
      );

  static const ZorphyField<UrlEndpoint, int> version =
      ZorphyField<UrlEndpoint, int>(
        name: 'version',
        jsonKey: 'version',
        pointer: UrlEndpoint.versionPointer,
        get: _getVersion,
        set: _setVersion,
      );

  static const ZorphyField<UrlEndpoint, String?> countryCode =
      ZorphyField<UrlEndpoint, String?>(
        name: 'countryCode',
        jsonKey: 'countryCode',
        pointer: UrlEndpoint.countryCodePointer,
        get: _getCountryCode,
        set: _setCountryCode,
      );

  static const ZorphyField<UrlEndpoint, String?> channelSlug =
      ZorphyField<UrlEndpoint, String?>(
        name: 'channelSlug',
        jsonKey: 'channelSlug',
        pointer: UrlEndpoint.channelSlugPointer,
        get: _getChannelSlug,
        set: _setChannelSlug,
      );

  static const ZorphyField<UrlEndpoint, List<UrlEndpointVersion>?> versions =
      ZorphyField<UrlEndpoint, List<UrlEndpointVersion>?>(
        name: 'versions',
        jsonKey: 'versions',
        pointer: UrlEndpoint.versionsPointer,
        get: _getVersions,
        set: _setVersions,
      );

  static final List<ZorphyField<UrlEndpoint, Object?>> all = List.unmodifiable([
    id.asObject,
    channel.asObject,
    priority.asObject,
    urlPattern.asObject,
    patternType.asObject,
    spaceEncoding.asObject,
    parameterMappings.asObject,
    additionalParams.asObject,
    queryFormat.asObject,
    maxQueryLength.asObject,
    isParsedOnClient.asObject,
    name.asObject,
    pathPatterns.asObject,
    requiresHtml.asObject,
    urlCleaner.asObject,
    pagination.asObject,
    filtering.asObject,
    parsers.asObject,
    clientType.asObject,
    userAgent.asObject,
    headers.asObject,
    globalSlots.asObject,
    cookies.asObject,
    body.asObject,
    requestType.asObject,
    responseType.asObject,
    pageType.asObject,
    timeout.asObject,
    useSparkUrlForParsing.asObject,
    forceRefresh.asObject,
    payloadType.asObject,
    template.asObject,
    channels.asObject,
    createdAt.asObject,
    updatedAt.asObject,
    version.asObject,
    countryCode.asObject,
    channelSlug.asObject,
    versions.asObject,
  ]);

  static String _getId(UrlEndpoint root) => root.id;

  static UrlEndpoint _setId(UrlEndpoint root, String value) =>
      root.copyWith(id: value);

  static UrlChannel? _getChannel(UrlEndpoint root) => root.channel;

  static UrlEndpoint _setChannel(UrlEndpoint root, UrlChannel? value) =>
      root.copyWith(channel: value);

  static int _getPriority(UrlEndpoint root) => root.priority;

  static UrlEndpoint _setPriority(UrlEndpoint root, int value) =>
      root.copyWith(priority: value);

  static String _getUrlPattern(UrlEndpoint root) => root.urlPattern;

  static UrlEndpoint _setUrlPattern(UrlEndpoint root, String value) =>
      root.copyWith(urlPattern: value);

  static UrlPatternType _getPatternType(UrlEndpoint root) => root.patternType;

  static UrlEndpoint _setPatternType(UrlEndpoint root, UrlPatternType value) =>
      root.copyWith(patternType: value);

  static SpaceEncoding _getSpaceEncoding(UrlEndpoint root) =>
      root.spaceEncoding;

  static UrlEndpoint _setSpaceEncoding(UrlEndpoint root, SpaceEncoding value) =>
      root.copyWith(spaceEncoding: value);

  static Object? _getParameterMappings(UrlEndpoint root) =>
      root.parameterMappings;

  static UrlEndpoint _setParameterMappings(UrlEndpoint root, Object? value) =>
      root.copyWith(parameterMappings: value);

  static Object? _getAdditionalParams(UrlEndpoint root) =>
      root.additionalParams;

  static UrlEndpoint _setAdditionalParams(UrlEndpoint root, Object? value) =>
      root.copyWith(additionalParams: value);

  static String? _getQueryFormat(UrlEndpoint root) => root.queryFormat;

  static UrlEndpoint _setQueryFormat(UrlEndpoint root, String? value) =>
      root.copyWith(queryFormat: value);

  static int? _getMaxQueryLength(UrlEndpoint root) => root.maxQueryLength;

  static UrlEndpoint _setMaxQueryLength(UrlEndpoint root, int? value) =>
      root.copyWith(maxQueryLength: value);

  static bool _getIsParsedOnClient(UrlEndpoint root) => root.isParsedOnClient;

  static UrlEndpoint _setIsParsedOnClient(UrlEndpoint root, bool value) =>
      root.copyWith(isParsedOnClient: value);

  static String _getName(UrlEndpoint root) => root.name;

  static UrlEndpoint _setName(UrlEndpoint root, String value) =>
      root.copyWith(name: value);

  static List<String>? _getPathPatterns(UrlEndpoint root) => root.pathPatterns;

  static UrlEndpoint _setPathPatterns(UrlEndpoint root, List<String>? value) =>
      root.copyWith(pathPatterns: value);

  static bool _getRequiresHtml(UrlEndpoint root) => root.requiresHtml;

  static UrlEndpoint _setRequiresHtml(UrlEndpoint root, bool value) =>
      root.copyWith(requiresHtml: value);

  static UrlCleaner? _getUrlCleaner(UrlEndpoint root) => root.urlCleaner;

  static UrlEndpoint _setUrlCleaner(UrlEndpoint root, UrlCleaner? value) =>
      root.copyWith(urlCleaner: value);

  static Pagination? _getPagination(UrlEndpoint root) => root.pagination;

  static UrlEndpoint _setPagination(UrlEndpoint root, Pagination? value) =>
      root.copyWith(pagination: value);

  static Object? _getFiltering(UrlEndpoint root) => root.filtering;

  static UrlEndpoint _setFiltering(UrlEndpoint root, Object? value) =>
      root.copyWith(filtering: value);

  static List<Parser>? _getParsers(UrlEndpoint root) => root.parsers;

  static UrlEndpoint _setParsers(UrlEndpoint root, List<Parser>? value) =>
      root.copyWith(parsers: value);

  static HttpClientType? _getClientType(UrlEndpoint root) => root.clientType;

  static UrlEndpoint _setClientType(UrlEndpoint root, HttpClientType? value) =>
      root.copyWith(clientType: value);

  static UserAgentType? _getUserAgent(UrlEndpoint root) => root.userAgent;

  static UrlEndpoint _setUserAgent(UrlEndpoint root, UserAgentType? value) =>
      root.copyWith(userAgent: value);

  static Object? _getHeaders(UrlEndpoint root) => root.headers;

  static UrlEndpoint _setHeaders(UrlEndpoint root, Object? value) =>
      root.copyWith(headers: value);

  static Object? _getGlobalSlots(UrlEndpoint root) => root.globalSlots;

  static UrlEndpoint _setGlobalSlots(UrlEndpoint root, Object? value) =>
      root.copyWith(globalSlots: value);

  static Object? _getCookies(UrlEndpoint root) => root.cookies;

  static UrlEndpoint _setCookies(UrlEndpoint root, Object? value) =>
      root.copyWith(cookies: value);

  static Object? _getBody(UrlEndpoint root) => root.body;

  static UrlEndpoint _setBody(UrlEndpoint root, Object? value) =>
      root.copyWith(body: value);

  static RequestType? _getRequestType(UrlEndpoint root) => root.requestType;

  static UrlEndpoint _setRequestType(UrlEndpoint root, RequestType? value) =>
      root.copyWith(requestType: value);

  static HttpResponseType? _getResponseType(UrlEndpoint root) =>
      root.responseType;

  static UrlEndpoint _setResponseType(
    UrlEndpoint root,
    HttpResponseType? value,
  ) => root.copyWith(responseType: value);

  static String? _getPageType(UrlEndpoint root) => root.pageType;

  static UrlEndpoint _setPageType(UrlEndpoint root, String? value) =>
      root.copyWith(pageType: value);

  static int? _getTimeout(UrlEndpoint root) => root.timeout;

  static UrlEndpoint _setTimeout(UrlEndpoint root, int? value) =>
      root.copyWith(timeout: value);

  static bool _getUseSparkUrlForParsing(UrlEndpoint root) =>
      root.useSparkUrlForParsing;

  static UrlEndpoint _setUseSparkUrlForParsing(UrlEndpoint root, bool value) =>
      root.copyWith(useSparkUrlForParsing: value);

  static bool _getForceRefresh(UrlEndpoint root) => root.forceRefresh;

  static UrlEndpoint _setForceRefresh(UrlEndpoint root, bool value) =>
      root.copyWith(forceRefresh: value);

  static HttpPayload? _getPayloadType(UrlEndpoint root) => root.payloadType;

  static UrlEndpoint _setPayloadType(UrlEndpoint root, HttpPayload? value) =>
      root.copyWith(payloadType: value);

  static UrlTemplate? _getTemplate(UrlEndpoint root) => root.template;

  static UrlEndpoint _setTemplate(UrlEndpoint root, UrlTemplate? value) =>
      root.copyWith(template: value);

  static List<Channel> _getChannels(UrlEndpoint root) => root.channels;

  static UrlEndpoint _setChannels(UrlEndpoint root, List<Channel> value) =>
      root.copyWith(channels: value);

  static DateTime _getCreatedAt(UrlEndpoint root) => root.createdAt;

  static UrlEndpoint _setCreatedAt(UrlEndpoint root, DateTime value) =>
      root.copyWith(createdAt: value);

  static DateTime _getUpdatedAt(UrlEndpoint root) => root.updatedAt;

  static UrlEndpoint _setUpdatedAt(UrlEndpoint root, DateTime value) =>
      root.copyWith(updatedAt: value);

  static int _getVersion(UrlEndpoint root) => root.version;

  static UrlEndpoint _setVersion(UrlEndpoint root, int value) =>
      root.copyWith(version: value);

  static String? _getCountryCode(UrlEndpoint root) => root.countryCode;

  static UrlEndpoint _setCountryCode(UrlEndpoint root, String? value) =>
      root.copyWith(countryCode: value);

  static String? _getChannelSlug(UrlEndpoint root) => root.channelSlug;

  static UrlEndpoint _setChannelSlug(UrlEndpoint root, String? value) =>
      root.copyWith(channelSlug: value);

  static List<UrlEndpointVersion>? _getVersions(UrlEndpoint root) =>
      root.versions;

  static UrlEndpoint _setVersions(
    UrlEndpoint root,
    List<UrlEndpointVersion>? value,
  ) => root.copyWith(versions: value);
}

/// The reflection-free descriptor for [UrlEndpoint] (issue #251).
final class _UrlEndpointDescriptor
    implements
        ZorphySingleKeyDescriptor<UrlEndpoint>,
        ZorphyPatchWireDecodable<UrlEndpoint>,
        ZorphyKeyMapDigestible<UrlEndpoint>,
        ZorphySingleKeyDigestible<UrlEndpoint> {
  const _UrlEndpointDescriptor._();

  static final List<ZorphyDescriptorField<UrlEndpoint, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'id',
      (entity) => entity.id,
      (entity, value) => entity.copyWith(id: value as String),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'channel',
      (entity) => entity.channel,
      (entity, value) => entity.copyWith(channel: value as UrlChannel?),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'priority',
      (entity) => entity.priority,
      (entity, value) => entity.copyWith(priority: value as int),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'urlPattern',
      (entity) => entity.urlPattern,
      (entity, value) => entity.copyWith(urlPattern: value as String),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'patternType',
      (entity) => entity.patternType,
      (entity, value) => entity.copyWith(patternType: value as UrlPatternType),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'spaceEncoding',
      (entity) => entity.spaceEncoding,
      (entity, value) => entity.copyWith(spaceEncoding: value as SpaceEncoding),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'parameterMappings',
      (entity) => entity.parameterMappings,
      (entity, value) => entity.copyWith(parameterMappings: value),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'additionalParams',
      (entity) => entity.additionalParams,
      (entity, value) => entity.copyWith(additionalParams: value),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'queryFormat',
      (entity) => entity.queryFormat,
      (entity, value) => entity.copyWith(queryFormat: value as String?),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'maxQueryLength',
      (entity) => entity.maxQueryLength,
      (entity, value) => entity.copyWith(maxQueryLength: value as int?),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'isParsedOnClient',
      (entity) => entity.isParsedOnClient,
      (entity, value) => entity.copyWith(isParsedOnClient: value as bool),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'pathPatterns',
      (entity) => entity.pathPatterns,
      (entity, value) => entity.copyWith(pathPatterns: value as List<String>?),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'requiresHtml',
      (entity) => entity.requiresHtml,
      (entity, value) => entity.copyWith(requiresHtml: value as bool),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'urlCleaner',
      (entity) => entity.urlCleaner,
      (entity, value) => entity.copyWith(urlCleaner: value as UrlCleaner?),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'pagination',
      (entity) => entity.pagination,
      (entity, value) => entity.copyWith(pagination: value as Pagination?),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'filtering',
      (entity) => entity.filtering,
      (entity, value) => entity.copyWith(filtering: value),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'parsers',
      (entity) => entity.parsers,
      (entity, value) => entity.copyWith(parsers: value as List<Parser>?),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'clientType',
      (entity) => entity.clientType,
      (entity, value) => entity.copyWith(clientType: value as HttpClientType?),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'userAgent',
      (entity) => entity.userAgent,
      (entity, value) => entity.copyWith(userAgent: value as UserAgentType?),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'headers',
      (entity) => entity.headers,
      (entity, value) => entity.copyWith(headers: value),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'globalSlots',
      (entity) => entity.globalSlots,
      (entity, value) => entity.copyWith(globalSlots: value),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'cookies',
      (entity) => entity.cookies,
      (entity, value) => entity.copyWith(cookies: value),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'body',
      (entity) => entity.body,
      (entity, value) => entity.copyWith(body: value),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'requestType',
      (entity) => entity.requestType,
      (entity, value) => entity.copyWith(requestType: value as RequestType?),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'responseType',
      (entity) => entity.responseType,
      (entity, value) =>
          entity.copyWith(responseType: value as HttpResponseType?),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'pageType',
      (entity) => entity.pageType,
      (entity, value) => entity.copyWith(pageType: value as String?),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'timeout',
      (entity) => entity.timeout,
      (entity, value) => entity.copyWith(timeout: value as int?),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'useSparkUrlForParsing',
      (entity) => entity.useSparkUrlForParsing,
      (entity, value) => entity.copyWith(useSparkUrlForParsing: value as bool),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'forceRefresh',
      (entity) => entity.forceRefresh,
      (entity, value) => entity.copyWith(forceRefresh: value as bool),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'payloadType',
      (entity) => entity.payloadType,
      (entity, value) => entity.copyWith(payloadType: value as HttpPayload?),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'template',
      (entity) => entity.template,
      (entity, value) => entity.copyWith(template: value as UrlTemplate?),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'channels',
      (entity) => entity.channels,
      (entity, value) => entity.copyWith(channels: value as List<Channel>),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'createdAt',
      (entity) => entity.createdAt,
      (entity, value) => entity.copyWith(createdAt: value as DateTime),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'updatedAt',
      (entity) => entity.updatedAt,
      (entity, value) => entity.copyWith(updatedAt: value as DateTime),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'version',
      (entity) => entity.version,
      (entity, value) => entity.copyWith(version: value as int),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'countryCode',
      (entity) => entity.countryCode,
      (entity, value) => entity.copyWith(countryCode: value as String?),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'channelSlug',
      (entity) => entity.channelSlug,
      (entity, value) => entity.copyWith(channelSlug: value as String?),
    )),
    (ZorphyDescriptorField<UrlEndpoint, Object?>(
      'versions',
      (entity) => entity.versions,
      (entity, value) =>
          entity.copyWith(versions: value as List<UrlEndpointVersion>?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UrlEndpoint.idPointer,
    UrlEndpoint.channelPointer,
    UrlEndpoint.priorityPointer,
    UrlEndpoint.urlPatternPointer,
    UrlEndpoint.patternTypePointer,
    UrlEndpoint.spaceEncodingPointer,
    UrlEndpoint.parameterMappingsPointer,
    UrlEndpoint.additionalParamsPointer,
    UrlEndpoint.queryFormatPointer,
    UrlEndpoint.maxQueryLengthPointer,
    UrlEndpoint.isParsedOnClientPointer,
    UrlEndpoint.namePointer,
    UrlEndpoint.pathPatternsPointer,
    UrlEndpoint.requiresHtmlPointer,
    UrlEndpoint.urlCleanerPointer,
    UrlEndpoint.paginationPointer,
    UrlEndpoint.filteringPointer,
    UrlEndpoint.parsersPointer,
    UrlEndpoint.clientTypePointer,
    UrlEndpoint.userAgentPointer,
    UrlEndpoint.headersPointer,
    UrlEndpoint.globalSlotsPointer,
    UrlEndpoint.cookiesPointer,
    UrlEndpoint.bodyPointer,
    UrlEndpoint.requestTypePointer,
    UrlEndpoint.responseTypePointer,
    UrlEndpoint.pageTypePointer,
    UrlEndpoint.timeoutPointer,
    UrlEndpoint.useSparkUrlForParsingPointer,
    UrlEndpoint.forceRefreshPointer,
    UrlEndpoint.payloadTypePointer,
    UrlEndpoint.templatePointer,
    UrlEndpoint.channelsPointer,
    UrlEndpoint.createdAtPointer,
    UrlEndpoint.updatedAtPointer,
    UrlEndpoint.versionPointer,
    UrlEndpoint.countryCodePointer,
    UrlEndpoint.channelSlugPointer,
    UrlEndpoint.versionsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UrlEndpoint.idPointer,
    UrlEndpoint.channelPointer,
    UrlEndpoint.priorityPointer,
    UrlEndpoint.urlPatternPointer,
    UrlEndpoint.patternTypePointer,
    UrlEndpoint.spaceEncodingPointer,
    UrlEndpoint.parameterMappingsPointer,
    UrlEndpoint.additionalParamsPointer,
    UrlEndpoint.queryFormatPointer,
    UrlEndpoint.maxQueryLengthPointer,
    UrlEndpoint.isParsedOnClientPointer,
    UrlEndpoint.namePointer,
    UrlEndpoint.pathPatternsPointer,
    UrlEndpoint.requiresHtmlPointer,
    UrlEndpoint.urlCleanerPointer,
    UrlEndpoint.paginationPointer,
    UrlEndpoint.filteringPointer,
    UrlEndpoint.parsersPointer,
    UrlEndpoint.clientTypePointer,
    UrlEndpoint.userAgentPointer,
    UrlEndpoint.headersPointer,
    UrlEndpoint.globalSlotsPointer,
    UrlEndpoint.cookiesPointer,
    UrlEndpoint.bodyPointer,
    UrlEndpoint.requestTypePointer,
    UrlEndpoint.responseTypePointer,
    UrlEndpoint.pageTypePointer,
    UrlEndpoint.timeoutPointer,
    UrlEndpoint.useSparkUrlForParsingPointer,
    UrlEndpoint.forceRefreshPointer,
    UrlEndpoint.payloadTypePointer,
    UrlEndpoint.templatePointer,
    UrlEndpoint.channelsPointer,
    UrlEndpoint.createdAtPointer,
    UrlEndpoint.updatedAtPointer,
    UrlEndpoint.versionPointer,
    UrlEndpoint.countryCodePointer,
    UrlEndpoint.channelSlugPointer,
    UrlEndpoint.versionsPointer,
  ];

  String get typeName {
    return 'UrlEndpoint';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<ZorphyDescriptorField<UrlEndpoint, Object?>> get principalKeyFields {
    return [
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  ZorphyDescriptorField<UrlEndpoint, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(UrlEndpoint entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(UrlEndpoint entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'UrlEndpoint',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(UrlEndpoint entity) {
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

  Object? keyComponent(UrlEndpoint entity, String field) {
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
          path: UrlEndpoint.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'UrlEndpoint',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<ZorphyDescriptorField<UrlEndpoint, Object?>> get fields {
    return [
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'channel',
        (entity) => entity.channel,
        (entity, value) => entity.copyWith(channel: value as UrlChannel?),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'priority',
        (entity) => entity.priority,
        (entity, value) => entity.copyWith(priority: value as int),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'urlPattern',
        (entity) => entity.urlPattern,
        (entity, value) => entity.copyWith(urlPattern: value as String),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'patternType',
        (entity) => entity.patternType,
        (entity, value) =>
            entity.copyWith(patternType: value as UrlPatternType),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'spaceEncoding',
        (entity) => entity.spaceEncoding,
        (entity, value) =>
            entity.copyWith(spaceEncoding: value as SpaceEncoding),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'parameterMappings',
        (entity) => entity.parameterMappings,
        (entity, value) => entity.copyWith(parameterMappings: value),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'additionalParams',
        (entity) => entity.additionalParams,
        (entity, value) => entity.copyWith(additionalParams: value),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'queryFormat',
        (entity) => entity.queryFormat,
        (entity, value) => entity.copyWith(queryFormat: value as String?),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'maxQueryLength',
        (entity) => entity.maxQueryLength,
        (entity, value) => entity.copyWith(maxQueryLength: value as int?),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'isParsedOnClient',
        (entity) => entity.isParsedOnClient,
        (entity, value) => entity.copyWith(isParsedOnClient: value as bool),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'pathPatterns',
        (entity) => entity.pathPatterns,
        (entity, value) =>
            entity.copyWith(pathPatterns: value as List<String>?),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'requiresHtml',
        (entity) => entity.requiresHtml,
        (entity, value) => entity.copyWith(requiresHtml: value as bool),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'urlCleaner',
        (entity) => entity.urlCleaner,
        (entity, value) => entity.copyWith(urlCleaner: value as UrlCleaner?),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'pagination',
        (entity) => entity.pagination,
        (entity, value) => entity.copyWith(pagination: value as Pagination?),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'filtering',
        (entity) => entity.filtering,
        (entity, value) => entity.copyWith(filtering: value),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'parsers',
        (entity) => entity.parsers,
        (entity, value) => entity.copyWith(parsers: value as List<Parser>?),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'clientType',
        (entity) => entity.clientType,
        (entity, value) =>
            entity.copyWith(clientType: value as HttpClientType?),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'userAgent',
        (entity) => entity.userAgent,
        (entity, value) => entity.copyWith(userAgent: value as UserAgentType?),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'headers',
        (entity) => entity.headers,
        (entity, value) => entity.copyWith(headers: value),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'globalSlots',
        (entity) => entity.globalSlots,
        (entity, value) => entity.copyWith(globalSlots: value),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'cookies',
        (entity) => entity.cookies,
        (entity, value) => entity.copyWith(cookies: value),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'body',
        (entity) => entity.body,
        (entity, value) => entity.copyWith(body: value),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'requestType',
        (entity) => entity.requestType,
        (entity, value) => entity.copyWith(requestType: value as RequestType?),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'responseType',
        (entity) => entity.responseType,
        (entity, value) =>
            entity.copyWith(responseType: value as HttpResponseType?),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'pageType',
        (entity) => entity.pageType,
        (entity, value) => entity.copyWith(pageType: value as String?),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'timeout',
        (entity) => entity.timeout,
        (entity, value) => entity.copyWith(timeout: value as int?),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'useSparkUrlForParsing',
        (entity) => entity.useSparkUrlForParsing,
        (entity, value) =>
            entity.copyWith(useSparkUrlForParsing: value as bool),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'forceRefresh',
        (entity) => entity.forceRefresh,
        (entity, value) => entity.copyWith(forceRefresh: value as bool),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'payloadType',
        (entity) => entity.payloadType,
        (entity, value) => entity.copyWith(payloadType: value as HttpPayload?),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'template',
        (entity) => entity.template,
        (entity, value) => entity.copyWith(template: value as UrlTemplate?),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'channels',
        (entity) => entity.channels,
        (entity, value) => entity.copyWith(channels: value as List<Channel>),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'createdAt',
        (entity) => entity.createdAt,
        (entity, value) => entity.copyWith(createdAt: value as DateTime),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'updatedAt',
        (entity) => entity.updatedAt,
        (entity, value) => entity.copyWith(updatedAt: value as DateTime),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'version',
        (entity) => entity.version,
        (entity, value) => entity.copyWith(version: value as int),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'countryCode',
        (entity) => entity.countryCode,
        (entity, value) => entity.copyWith(countryCode: value as String?),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'channelSlug',
        (entity) => entity.channelSlug,
        (entity, value) => entity.copyWith(channelSlug: value as String?),
      ),
      ZorphyDescriptorField<UrlEndpoint, Object?>(
        'versions',
        (entity) => entity.versions,
        (entity, value) =>
            entity.copyWith(versions: value as List<UrlEndpointVersion>?),
      ),
    ];
  }

  List<ZorphyIndex<UrlEndpoint>> get indexes {
    return const <ZorphyIndex<UrlEndpoint>>[];
  }

  ZorphyPatch<UrlEndpoint> diff(UrlEndpoint previous, UrlEndpoint next) {
    return UrlEndpointPatch.diff(previous, next);
  }

  UrlEndpoint applyPatch(UrlEndpoint entity, ZorphyPatch<UrlEndpoint> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(UrlEndpoint entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UrlEndpoint> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UrlEndpoint.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<UrlEndpoint>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return UrlEndpointPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<UrlEndpoint>>>(
          (value) => BoundaryOk<ZorphyPatch<UrlEndpoint>>(value),
          (error) => BoundaryErr<ZorphyPatch<UrlEndpoint>>(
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

  Object principalKeyOf(UrlEndpoint entity) {
    return entity.id;
  }

  ZorphyDescriptorField<UrlEndpoint, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  Set<String> conflictingPaths(
    ZorphyPatch<UrlEndpoint> a,
    ZorphyPatch<UrlEndpoint> b,
  ) {
    return a.conflictingPaths(b);
  }

  ZorphyPatch<UrlEndpoint> composePatches(
    ZorphyPatch<UrlEndpoint> base,
    ZorphyPatch<UrlEndpoint> next,
  ) {
    return base.compose(next);
  }

  static ZorphyDescriptorField<UrlEndpoint, Object?>? _descriptorByPointer(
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
