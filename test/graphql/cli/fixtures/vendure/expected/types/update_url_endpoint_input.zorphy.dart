// dart format width=80
part of 'update_url_endpoint_input.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class UpdateUrlEndpointInput
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  UpdateUrlEndpointInput.fromTrusted({
    this.channel,
    this.priority,
    this.urlPattern,
    this.patternType,
    this.spaceEncoding,
    this.parameterMappings,
    this.additionalParams,
    this.queryFormat,
    this.maxQueryLength,
    this.isParsedOnClient,
    this.name,
    List<String>? pathPatterns,
    this.requiresHtml,
    this.urlCleaner,
    this.pagination,
    this.filtering,
    List<ParserInput>? parsers,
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
    this.useSparkUrlForParsing,
    this.forceRefresh,
    this.payloadType,
    this.isRequired,
    this.domain,
  }) : pathPatterns = pathPatterns == null
           ? null
           : List<String>.unmodifiable(pathPatterns),
       parsers = parsers == null
           ? null
           : List<ParserInput>.unmodifiable(parsers);

  final UrlChannel? channel;

  final int? priority;

  final String? urlPattern;

  final UrlPatternType? patternType;

  final SpaceEncoding? spaceEncoding;

  final Object? parameterMappings;

  final Object? additionalParams;

  final String? queryFormat;

  final int? maxQueryLength;

  final bool? isParsedOnClient;

  final String? name;

  final List<String>? pathPatterns;

  final bool? requiresHtml;

  final UrlCleanerInput? urlCleaner;

  final PaginationInput? pagination;

  final Object? filtering;

  final List<ParserInput>? parsers;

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

  final bool? useSparkUrlForParsing;

  final bool? forceRefresh;

  final HttpPayload? payloadType;

  final bool? isRequired;

  final String? domain;

  static const UpdateUrlEndpointInputLenses lenses =
      UpdateUrlEndpointInputLenses();

  static const ZorphyValueDescriptor<UpdateUrlEndpointInput> descriptor =
      _UpdateUrlEndpointInputDescriptor._();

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

  static const String isRequiredPointer = '/isRequired';

  static const String domainPointer = '/domain';

  UpdateUrlEndpointInputCopyWith get copyWith =>
      _UpdateUrlEndpointInputCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateUrlEndpointInput &&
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
        this.isRequired == other.isRequired &&
        this.domain == other.domain;
  }

  @override
  int get hashCode => Object.hashAll([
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
    isRequired,
    domain,
  ]);

  @override
  String toString() =>
      'UpdateUrlEndpointInput(channel: ${channel}, priority: ${priority}, urlPattern: ${urlPattern}, patternType: ${patternType}, spaceEncoding: ${spaceEncoding}, parameterMappings: ${parameterMappings}, additionalParams: ${additionalParams}, queryFormat: ${queryFormat}, maxQueryLength: ${maxQueryLength}, isParsedOnClient: ${isParsedOnClient}, name: ${name}, pathPatterns: ${pathPatterns}, requiresHtml: ${requiresHtml}, urlCleaner: ${urlCleaner}, pagination: ${pagination}, filtering: ${filtering}, parsers: ${parsers}, clientType: ${clientType}, userAgent: ${userAgent}, headers: ${headers}, globalSlots: ${globalSlots}, cookies: ${cookies}, body: ${body}, requestType: ${requestType}, responseType: ${responseType}, pageType: ${pageType}, timeout: ${timeout}, useSparkUrlForParsing: ${useSparkUrlForParsing}, forceRefresh: ${forceRefresh}, payloadType: ${payloadType}, isRequired: ${isRequired}, domain: ${domain})';

  static ZorphyBoundaryResult<UpdateUrlEndpointInput> fromWire(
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
      return BoundaryErr<UpdateUrlEndpointInput>(
        targetType: 'UpdateUrlEndpointInput',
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
          'isRequired',
          'domain',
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
    int? _priority;
    if (raw_priority != null) {
      _priority = _boundaryAs<int>(raw_priority, priorityPointer, violations);
    }
    final Object? raw_urlPattern = rawMap['urlPattern'];
    String? _urlPattern;
    if (raw_urlPattern != null) {
      _urlPattern = _boundaryAs<String>(
        raw_urlPattern,
        urlPatternPointer,
        violations,
      );
    }
    final Object? raw_patternType = rawMap['patternType'];
    UrlPatternType? _patternType;
    if (raw_patternType != null) {
      _patternType = _boundaryEnumFromWire<UrlPatternType>(
        UrlPatternType.values,
        raw_patternType,
        (v) => UrlPatternType.fromWire(v),
        patternTypePointer,
        violations,
        mode: mode,
      );
    }
    final Object? raw_spaceEncoding = rawMap['spaceEncoding'];
    SpaceEncoding? _spaceEncoding;
    if (raw_spaceEncoding != null) {
      _spaceEncoding = _boundaryEnumFromWire<SpaceEncoding>(
        SpaceEncoding.values,
        raw_spaceEncoding,
        (v) => SpaceEncoding.fromWire(v),
        spaceEncodingPointer,
        violations,
        mode: mode,
      );
    }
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
    bool? _isParsedOnClient;
    if (raw_isParsedOnClient != null) {
      _isParsedOnClient = _boundaryAs<bool>(
        raw_isParsedOnClient,
        isParsedOnClientPointer,
        violations,
      );
    }
    final Object? raw_name = rawMap['name'];
    String? _name;
    if (raw_name != null) {
      _name = _boundaryAs<String>(raw_name, namePointer, violations);
    }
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
    bool? _requiresHtml;
    if (raw_requiresHtml != null) {
      _requiresHtml = _boundaryAs<bool>(
        raw_requiresHtml,
        requiresHtmlPointer,
        violations,
      );
    }
    final Object? raw_urlCleaner = rawMap['urlCleaner'];
    UrlCleanerInput? _urlCleaner;
    if (raw_urlCleaner != null) {
      final map_urlCleaner = _boundaryObject(
        raw_urlCleaner,
        urlCleanerPointer,
        violations,
      );
      if (map_urlCleaner != null) {
        UrlCleanerInput.fromWire(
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
    PaginationInput? _pagination;
    if (raw_pagination != null) {
      final map_pagination = _boundaryObject(
        raw_pagination,
        paginationPointer,
        violations,
      );
      if (map_pagination != null) {
        PaginationInput.fromWire(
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
    List<ParserInput>? _parsers;
    if (raw_parsers != null) {
      final list_parsers = _boundaryList(
        raw_parsers,
        parsersPointer,
        violations,
      );
      if (list_parsers != null) {
        final decoded_parsers = <ParserInput>[];
        for (var i = 0; i < list_parsers.length; i++) {
          final path_parsers = parsersPointer + '[$i]';
          final element_parsers = _boundaryObject(
            list_parsers[i],
            path_parsers,
            violations,
          );
          if (element_parsers != null) {
            ParserInput.fromWire(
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
    bool? _useSparkUrlForParsing;
    if (raw_useSparkUrlForParsing != null) {
      _useSparkUrlForParsing = _boundaryAs<bool>(
        raw_useSparkUrlForParsing,
        useSparkUrlForParsingPointer,
        violations,
      );
    }
    final Object? raw_forceRefresh = rawMap['forceRefresh'];
    bool? _forceRefresh;
    if (raw_forceRefresh != null) {
      _forceRefresh = _boundaryAs<bool>(
        raw_forceRefresh,
        forceRefreshPointer,
        violations,
      );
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
    final Object? raw_isRequired = rawMap['isRequired'];
    bool? _isRequired;
    if (raw_isRequired != null) {
      _isRequired = _boundaryAs<bool>(
        raw_isRequired,
        isRequiredPointer,
        violations,
      );
    }
    final Object? raw_domain = rawMap['domain'];
    String? _domain;
    if (raw_domain != null) {
      _domain = _boundaryAs<String>(raw_domain, domainPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UpdateUrlEndpointInput>(
        targetType: 'UpdateUrlEndpointInput',
        violations: violations,
      );
    }
    return BoundaryOk<UpdateUrlEndpointInput>(
      UpdateUrlEndpointInput.fromTrusted(
        channel: _channel,
        priority: _priority,
        urlPattern: _urlPattern,
        patternType: _patternType,
        spaceEncoding: _spaceEncoding,
        parameterMappings: _parameterMappings,
        additionalParams: _additionalParams,
        queryFormat: _queryFormat,
        maxQueryLength: _maxQueryLength,
        isParsedOnClient: _isParsedOnClient,
        name: _name,
        pathPatterns: _pathPatterns,
        requiresHtml: _requiresHtml,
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
        useSparkUrlForParsing: _useSparkUrlForParsing,
        forceRefresh: _forceRefresh,
        payloadType: _payloadType,
        isRequired: _isRequired,
        domain: _domain,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UpdateUrlEndpointInput',
      );
    }
    final map = <String, Object?>{};
    final _channel = this.channel;
    if (_channel != null) {
      map['channel'] = _channel.toWire();
    }
    final _priority = this.priority;
    if (_priority != null) {
      map['priority'] = _priority;
    }
    final _urlPattern = this.urlPattern;
    if (_urlPattern != null) {
      map['urlPattern'] = _urlPattern;
    }
    final _patternType = this.patternType;
    if (_patternType != null) {
      map['patternType'] = _patternType.toWire();
    }
    final _spaceEncoding = this.spaceEncoding;
    if (_spaceEncoding != null) {
      map['spaceEncoding'] = _spaceEncoding.toWire();
    }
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
    final _isParsedOnClient = this.isParsedOnClient;
    if (_isParsedOnClient != null) {
      map['isParsedOnClient'] = _isParsedOnClient;
    }
    final _name = this.name;
    if (_name != null) {
      map['name'] = _name;
    }
    final _pathPatterns = this.pathPatterns;
    if (_pathPatterns != null) {
      map['pathPatterns'] = _pathPatterns;
    }
    final _requiresHtml = this.requiresHtml;
    if (_requiresHtml != null) {
      map['requiresHtml'] = _requiresHtml;
    }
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
    final _useSparkUrlForParsing = this.useSparkUrlForParsing;
    if (_useSparkUrlForParsing != null) {
      map['useSparkUrlForParsing'] = _useSparkUrlForParsing;
    }
    final _forceRefresh = this.forceRefresh;
    if (_forceRefresh != null) {
      map['forceRefresh'] = _forceRefresh;
    }
    final _payloadType = this.payloadType;
    if (_payloadType != null) {
      map['payloadType'] = _payloadType.toWire();
    }
    final _isRequired = this.isRequired;
    if (_isRequired != null) {
      map['isRequired'] = _isRequired;
    }
    final _domain = this.domain;
    if (_domain != null) {
      map['domain'] = _domain;
    }
    return map;
  }

  static ZorphyBoundaryResult<UpdateUrlEndpointInput> fromJson(
    Map<String, dynamic> json,
  ) {
    return UpdateUrlEndpointInput.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UpdateUrlEndpointInput].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UpdateUrlEndpointInput, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      channelPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: channelPointer,
        get: (root) => root.channel,
        set: (root, value) => root.copyWith(channel: value as UrlChannel?),
      ),
      priorityPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: priorityPointer,
        get: (root) => root.priority,
        set: (root, value) => root.copyWith(priority: value as int?),
      ),
      urlPatternPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: urlPatternPointer,
        get: (root) => root.urlPattern,
        set: (root, value) => root.copyWith(urlPattern: value as String?),
      ),
      patternTypePointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: patternTypePointer,
        get: (root) => root.patternType,
        set: (root, value) =>
            root.copyWith(patternType: value as UrlPatternType?),
      ),
      spaceEncodingPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: spaceEncodingPointer,
        get: (root) => root.spaceEncoding,
        set: (root, value) =>
            root.copyWith(spaceEncoding: value as SpaceEncoding?),
      ),
      parameterMappingsPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: parameterMappingsPointer,
        get: (root) => root.parameterMappings,
        set: (root, value) => root.copyWith(parameterMappings: value),
      ),
      additionalParamsPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: additionalParamsPointer,
        get: (root) => root.additionalParams,
        set: (root, value) => root.copyWith(additionalParams: value),
      ),
      queryFormatPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: queryFormatPointer,
        get: (root) => root.queryFormat,
        set: (root, value) => root.copyWith(queryFormat: value as String?),
      ),
      maxQueryLengthPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: maxQueryLengthPointer,
        get: (root) => root.maxQueryLength,
        set: (root, value) => root.copyWith(maxQueryLength: value as int?),
      ),
      isParsedOnClientPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: isParsedOnClientPointer,
        get: (root) => root.isParsedOnClient,
        set: (root, value) => root.copyWith(isParsedOnClient: value as bool?),
      ),
      namePointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String?),
      ),
      pathPatternsPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: pathPatternsPointer,
        get: (root) => root.pathPatterns,
        set: (root, value) =>
            root.copyWith(pathPatterns: value as List<String>?),
      ),
      requiresHtmlPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: requiresHtmlPointer,
        get: (root) => root.requiresHtml,
        set: (root, value) => root.copyWith(requiresHtml: value as bool?),
      ),
      urlCleanerPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: urlCleanerPointer,
        get: (root) => root.urlCleaner,
        set: (root, value) =>
            root.copyWith(urlCleaner: value as UrlCleanerInput?),
      ),
      paginationPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: paginationPointer,
        get: (root) => root.pagination,
        set: (root, value) =>
            root.copyWith(pagination: value as PaginationInput?),
      ),
      filteringPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: filteringPointer,
        get: (root) => root.filtering,
        set: (root, value) => root.copyWith(filtering: value),
      ),
      parsersPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: parsersPointer,
        get: (root) => root.parsers,
        set: (root, value) =>
            root.copyWith(parsers: value as List<ParserInput>?),
      ),
      clientTypePointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: clientTypePointer,
        get: (root) => root.clientType,
        set: (root, value) =>
            root.copyWith(clientType: value as HttpClientType?),
      ),
      userAgentPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: userAgentPointer,
        get: (root) => root.userAgent,
        set: (root, value) => root.copyWith(userAgent: value as UserAgentType?),
      ),
      headersPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: headersPointer,
        get: (root) => root.headers,
        set: (root, value) => root.copyWith(headers: value),
      ),
      globalSlotsPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: globalSlotsPointer,
        get: (root) => root.globalSlots,
        set: (root, value) => root.copyWith(globalSlots: value),
      ),
      cookiesPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: cookiesPointer,
        get: (root) => root.cookies,
        set: (root, value) => root.copyWith(cookies: value),
      ),
      bodyPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: bodyPointer,
        get: (root) => root.body,
        set: (root, value) => root.copyWith(body: value),
      ),
      requestTypePointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: requestTypePointer,
        get: (root) => root.requestType,
        set: (root, value) => root.copyWith(requestType: value as RequestType?),
      ),
      responseTypePointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: responseTypePointer,
        get: (root) => root.responseType,
        set: (root, value) =>
            root.copyWith(responseType: value as HttpResponseType?),
      ),
      pageTypePointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: pageTypePointer,
        get: (root) => root.pageType,
        set: (root, value) => root.copyWith(pageType: value as String?),
      ),
      timeoutPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: timeoutPointer,
        get: (root) => root.timeout,
        set: (root, value) => root.copyWith(timeout: value as int?),
      ),
      useSparkUrlForParsingPointer =>
        ZorphyLens<UpdateUrlEndpointInput, Object?>(
          path: useSparkUrlForParsingPointer,
          get: (root) => root.useSparkUrlForParsing,
          set: (root, value) =>
              root.copyWith(useSparkUrlForParsing: value as bool?),
        ),
      forceRefreshPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: forceRefreshPointer,
        get: (root) => root.forceRefresh,
        set: (root, value) => root.copyWith(forceRefresh: value as bool?),
      ),
      payloadTypePointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: payloadTypePointer,
        get: (root) => root.payloadType,
        set: (root, value) => root.copyWith(payloadType: value as HttpPayload?),
      ),
      isRequiredPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: isRequiredPointer,
        get: (root) => root.isRequired,
        set: (root, value) => root.copyWith(isRequired: value as bool?),
      ),
      domainPointer => ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: domainPointer,
        get: (root) => root.domain,
        set: (root, value) => root.copyWith(domain: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class UpdateUrlEndpointInputCopyWith {
  UpdateUrlEndpointInput call({
    Object? channel = _sentinel,
    Object? priority = _sentinel,
    Object? urlPattern = _sentinel,
    Object? patternType = _sentinel,
    Object? spaceEncoding = _sentinel,
    Object? parameterMappings = _sentinel,
    Object? additionalParams = _sentinel,
    Object? queryFormat = _sentinel,
    Object? maxQueryLength = _sentinel,
    Object? isParsedOnClient = _sentinel,
    Object? name = _sentinel,
    Object? pathPatterns = _sentinel,
    Object? requiresHtml = _sentinel,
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
    Object? useSparkUrlForParsing = _sentinel,
    Object? forceRefresh = _sentinel,
    Object? payloadType = _sentinel,
    Object? isRequired = _sentinel,
    Object? domain = _sentinel,
  });
}

final class _UpdateUrlEndpointInputCopyWith
    implements UpdateUrlEndpointInputCopyWith {
  const _UpdateUrlEndpointInputCopyWith(this._value);

  final UpdateUrlEndpointInput _value;

  @override
  UpdateUrlEndpointInput call({
    Object? channel = _sentinel,
    Object? priority = _sentinel,
    Object? urlPattern = _sentinel,
    Object? patternType = _sentinel,
    Object? spaceEncoding = _sentinel,
    Object? parameterMappings = _sentinel,
    Object? additionalParams = _sentinel,
    Object? queryFormat = _sentinel,
    Object? maxQueryLength = _sentinel,
    Object? isParsedOnClient = _sentinel,
    Object? name = _sentinel,
    Object? pathPatterns = _sentinel,
    Object? requiresHtml = _sentinel,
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
    Object? useSparkUrlForParsing = _sentinel,
    Object? forceRefresh = _sentinel,
    Object? payloadType = _sentinel,
    Object? isRequired = _sentinel,
    Object? domain = _sentinel,
  }) {
    _value;
    return UpdateUrlEndpointInput.fromTrusted(
      channel: _zorphyCopyWithIdentical(channel, _sentinel)
          ? _value.channel
          : channel as UrlChannel?,
      priority: _zorphyCopyWithIdentical(priority, _sentinel)
          ? _value.priority
          : priority as int?,
      urlPattern: _zorphyCopyWithIdentical(urlPattern, _sentinel)
          ? _value.urlPattern
          : urlPattern as String?,
      patternType: _zorphyCopyWithIdentical(patternType, _sentinel)
          ? _value.patternType
          : patternType as UrlPatternType?,
      spaceEncoding: _zorphyCopyWithIdentical(spaceEncoding, _sentinel)
          ? _value.spaceEncoding
          : spaceEncoding as SpaceEncoding?,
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
      isParsedOnClient: _zorphyCopyWithIdentical(isParsedOnClient, _sentinel)
          ? _value.isParsedOnClient
          : isParsedOnClient as bool?,
      name: _zorphyCopyWithIdentical(name, _sentinel)
          ? _value.name
          : name as String?,
      pathPatterns: _zorphyCopyWithIdentical(pathPatterns, _sentinel)
          ? _value.pathPatterns
          : pathPatterns as List<String>?,
      requiresHtml: _zorphyCopyWithIdentical(requiresHtml, _sentinel)
          ? _value.requiresHtml
          : requiresHtml as bool?,
      urlCleaner: _zorphyCopyWithIdentical(urlCleaner, _sentinel)
          ? _value.urlCleaner
          : urlCleaner as UrlCleanerInput?,
      pagination: _zorphyCopyWithIdentical(pagination, _sentinel)
          ? _value.pagination
          : pagination as PaginationInput?,
      filtering: _zorphyCopyWithIdentical(filtering, _sentinel)
          ? _value.filtering
          : filtering,
      parsers: _zorphyCopyWithIdentical(parsers, _sentinel)
          ? _value.parsers
          : parsers as List<ParserInput>?,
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
      useSparkUrlForParsing:
          _zorphyCopyWithIdentical(useSparkUrlForParsing, _sentinel)
          ? _value.useSparkUrlForParsing
          : useSparkUrlForParsing as bool?,
      forceRefresh: _zorphyCopyWithIdentical(forceRefresh, _sentinel)
          ? _value.forceRefresh
          : forceRefresh as bool?,
      payloadType: _zorphyCopyWithIdentical(payloadType, _sentinel)
          ? _value.payloadType
          : payloadType as HttpPayload?,
      isRequired: _zorphyCopyWithIdentical(isRequired, _sentinel)
          ? _value.isRequired
          : isRequired as bool?,
      domain: _zorphyCopyWithIdentical(domain, _sentinel)
          ? _value.domain
          : domain as String?,
    );
  }
}

class UpdateUrlEndpointInputMockData {
  UpdateUrlEndpointInputMockData._();

  static UpdateUrlEndpointInput single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'UpdateUrlEndpointInputMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UpdateUrlEndpointInput.fromTrusted(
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
      urlCleaner: UrlCleanerInputMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      pagination: PaginationInputMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      parsers: [?ParserInputMockData.maybeSingle(seed: seed, depth: depth + 1)],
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
      isRequired: (seed + 913) % 2 == 0,
      domain: 'domain-${seed}',
    );
  }

  static UpdateUrlEndpointInput? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UpdateUrlEndpointInput> list({int count = 10}) {
    return List<UpdateUrlEndpointInput>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UpdateUrlEndpointInputWireFixtures {
  UpdateUrlEndpointInputWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UpdateUrlEndpointInputMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['priority'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..['urlPattern'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['queryFormat'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['maxQueryLength'] = 'not-an-int');
    maps.add(
      Map<String, Object?>.of(base)..['isParsedOnClient'] = 'not-a-bool',
    );
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['pathPatterns'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['requiresHtml'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['parsers'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['pageType'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['timeout'] = 'not-an-int');
    maps.add(
      Map<String, Object?>.of(base)..['useSparkUrlForParsing'] = 'not-a-bool',
    );
    maps.add(Map<String, Object?>.of(base)..['forceRefresh'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['isRequired'] = 'not-a-bool');
    maps.add(Map<String, Object?>.of(base)..['domain'] = 12345);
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

/// Typed lenses over [UpdateUrlEndpointInput] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UpdateUrlEndpointInput.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UpdateUrlEndpointInputLenses {
  const UpdateUrlEndpointInputLenses();

  ZorphyLens<UpdateUrlEndpointInput, UrlChannel?> get channel =>
      const ZorphyLens<UpdateUrlEndpointInput, UrlChannel?>(
        path: UpdateUrlEndpointInput.channelPointer,
        get: _getChannel,
        set: _setChannel,
      );

  static UrlChannel? _getChannel(UpdateUrlEndpointInput root) => root.channel;

  static UpdateUrlEndpointInput _setChannel(
    UpdateUrlEndpointInput root,
    UrlChannel? value,
  ) => root.copyWith(channel: value);

  ZorphyLens<UpdateUrlEndpointInput, int?> get priority =>
      const ZorphyLens<UpdateUrlEndpointInput, int?>(
        path: UpdateUrlEndpointInput.priorityPointer,
        get: _getPriority,
        set: _setPriority,
      );

  static int? _getPriority(UpdateUrlEndpointInput root) => root.priority;

  static UpdateUrlEndpointInput _setPriority(
    UpdateUrlEndpointInput root,
    int? value,
  ) => root.copyWith(priority: value);

  ZorphyLens<UpdateUrlEndpointInput, String?> get urlPattern =>
      const ZorphyLens<UpdateUrlEndpointInput, String?>(
        path: UpdateUrlEndpointInput.urlPatternPointer,
        get: _getUrlPattern,
        set: _setUrlPattern,
      );

  static String? _getUrlPattern(UpdateUrlEndpointInput root) => root.urlPattern;

  static UpdateUrlEndpointInput _setUrlPattern(
    UpdateUrlEndpointInput root,
    String? value,
  ) => root.copyWith(urlPattern: value);

  ZorphyLens<UpdateUrlEndpointInput, UrlPatternType?> get patternType =>
      const ZorphyLens<UpdateUrlEndpointInput, UrlPatternType?>(
        path: UpdateUrlEndpointInput.patternTypePointer,
        get: _getPatternType,
        set: _setPatternType,
      );

  static UrlPatternType? _getPatternType(UpdateUrlEndpointInput root) =>
      root.patternType;

  static UpdateUrlEndpointInput _setPatternType(
    UpdateUrlEndpointInput root,
    UrlPatternType? value,
  ) => root.copyWith(patternType: value);

  ZorphyLens<UpdateUrlEndpointInput, SpaceEncoding?> get spaceEncoding =>
      const ZorphyLens<UpdateUrlEndpointInput, SpaceEncoding?>(
        path: UpdateUrlEndpointInput.spaceEncodingPointer,
        get: _getSpaceEncoding,
        set: _setSpaceEncoding,
      );

  static SpaceEncoding? _getSpaceEncoding(UpdateUrlEndpointInput root) =>
      root.spaceEncoding;

  static UpdateUrlEndpointInput _setSpaceEncoding(
    UpdateUrlEndpointInput root,
    SpaceEncoding? value,
  ) => root.copyWith(spaceEncoding: value);

  ZorphyLens<UpdateUrlEndpointInput, Object?> get parameterMappings =>
      const ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: UpdateUrlEndpointInput.parameterMappingsPointer,
        get: _getParameterMappings,
        set: _setParameterMappings,
      );

  static Object? _getParameterMappings(UpdateUrlEndpointInput root) =>
      root.parameterMappings;

  static UpdateUrlEndpointInput _setParameterMappings(
    UpdateUrlEndpointInput root,
    Object? value,
  ) => root.copyWith(parameterMappings: value);

  ZorphyLens<UpdateUrlEndpointInput, Object?> get additionalParams =>
      const ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: UpdateUrlEndpointInput.additionalParamsPointer,
        get: _getAdditionalParams,
        set: _setAdditionalParams,
      );

  static Object? _getAdditionalParams(UpdateUrlEndpointInput root) =>
      root.additionalParams;

  static UpdateUrlEndpointInput _setAdditionalParams(
    UpdateUrlEndpointInput root,
    Object? value,
  ) => root.copyWith(additionalParams: value);

  ZorphyLens<UpdateUrlEndpointInput, String?> get queryFormat =>
      const ZorphyLens<UpdateUrlEndpointInput, String?>(
        path: UpdateUrlEndpointInput.queryFormatPointer,
        get: _getQueryFormat,
        set: _setQueryFormat,
      );

  static String? _getQueryFormat(UpdateUrlEndpointInput root) =>
      root.queryFormat;

  static UpdateUrlEndpointInput _setQueryFormat(
    UpdateUrlEndpointInput root,
    String? value,
  ) => root.copyWith(queryFormat: value);

  ZorphyLens<UpdateUrlEndpointInput, int?> get maxQueryLength =>
      const ZorphyLens<UpdateUrlEndpointInput, int?>(
        path: UpdateUrlEndpointInput.maxQueryLengthPointer,
        get: _getMaxQueryLength,
        set: _setMaxQueryLength,
      );

  static int? _getMaxQueryLength(UpdateUrlEndpointInput root) =>
      root.maxQueryLength;

  static UpdateUrlEndpointInput _setMaxQueryLength(
    UpdateUrlEndpointInput root,
    int? value,
  ) => root.copyWith(maxQueryLength: value);

  ZorphyLens<UpdateUrlEndpointInput, bool?> get isParsedOnClient =>
      const ZorphyLens<UpdateUrlEndpointInput, bool?>(
        path: UpdateUrlEndpointInput.isParsedOnClientPointer,
        get: _getIsParsedOnClient,
        set: _setIsParsedOnClient,
      );

  static bool? _getIsParsedOnClient(UpdateUrlEndpointInput root) =>
      root.isParsedOnClient;

  static UpdateUrlEndpointInput _setIsParsedOnClient(
    UpdateUrlEndpointInput root,
    bool? value,
  ) => root.copyWith(isParsedOnClient: value);

  ZorphyLens<UpdateUrlEndpointInput, String?> get name =>
      const ZorphyLens<UpdateUrlEndpointInput, String?>(
        path: UpdateUrlEndpointInput.namePointer,
        get: _getName,
        set: _setName,
      );

  static String? _getName(UpdateUrlEndpointInput root) => root.name;

  static UpdateUrlEndpointInput _setName(
    UpdateUrlEndpointInput root,
    String? value,
  ) => root.copyWith(name: value);

  ZorphyLens<UpdateUrlEndpointInput, List<String>?> get pathPatterns =>
      const ZorphyLens<UpdateUrlEndpointInput, List<String>?>(
        path: UpdateUrlEndpointInput.pathPatternsPointer,
        get: _getPathPatterns,
        set: _setPathPatterns,
      );

  static List<String>? _getPathPatterns(UpdateUrlEndpointInput root) =>
      root.pathPatterns;

  static UpdateUrlEndpointInput _setPathPatterns(
    UpdateUrlEndpointInput root,
    List<String>? value,
  ) => root.copyWith(pathPatterns: value);

  ZorphyLens<UpdateUrlEndpointInput, bool?> get requiresHtml =>
      const ZorphyLens<UpdateUrlEndpointInput, bool?>(
        path: UpdateUrlEndpointInput.requiresHtmlPointer,
        get: _getRequiresHtml,
        set: _setRequiresHtml,
      );

  static bool? _getRequiresHtml(UpdateUrlEndpointInput root) =>
      root.requiresHtml;

  static UpdateUrlEndpointInput _setRequiresHtml(
    UpdateUrlEndpointInput root,
    bool? value,
  ) => root.copyWith(requiresHtml: value);

  ZorphyLens<UpdateUrlEndpointInput, UrlCleanerInput?> get urlCleaner =>
      const ZorphyLens<UpdateUrlEndpointInput, UrlCleanerInput?>(
        path: UpdateUrlEndpointInput.urlCleanerPointer,
        get: _getUrlCleaner,
        set: _setUrlCleaner,
      );

  static UrlCleanerInput? _getUrlCleaner(UpdateUrlEndpointInput root) =>
      root.urlCleaner;

  static UpdateUrlEndpointInput _setUrlCleaner(
    UpdateUrlEndpointInput root,
    UrlCleanerInput? value,
  ) => root.copyWith(urlCleaner: value);

  ZorphyLens<UpdateUrlEndpointInput, PaginationInput?> get pagination =>
      const ZorphyLens<UpdateUrlEndpointInput, PaginationInput?>(
        path: UpdateUrlEndpointInput.paginationPointer,
        get: _getPagination,
        set: _setPagination,
      );

  static PaginationInput? _getPagination(UpdateUrlEndpointInput root) =>
      root.pagination;

  static UpdateUrlEndpointInput _setPagination(
    UpdateUrlEndpointInput root,
    PaginationInput? value,
  ) => root.copyWith(pagination: value);

  ZorphyLens<UpdateUrlEndpointInput, Object?> get filtering =>
      const ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: UpdateUrlEndpointInput.filteringPointer,
        get: _getFiltering,
        set: _setFiltering,
      );

  static Object? _getFiltering(UpdateUrlEndpointInput root) => root.filtering;

  static UpdateUrlEndpointInput _setFiltering(
    UpdateUrlEndpointInput root,
    Object? value,
  ) => root.copyWith(filtering: value);

  ZorphyLens<UpdateUrlEndpointInput, List<ParserInput>?> get parsers =>
      const ZorphyLens<UpdateUrlEndpointInput, List<ParserInput>?>(
        path: UpdateUrlEndpointInput.parsersPointer,
        get: _getParsers,
        set: _setParsers,
      );

  static List<ParserInput>? _getParsers(UpdateUrlEndpointInput root) =>
      root.parsers;

  static UpdateUrlEndpointInput _setParsers(
    UpdateUrlEndpointInput root,
    List<ParserInput>? value,
  ) => root.copyWith(parsers: value);

  ZorphyLens<UpdateUrlEndpointInput, HttpClientType?> get clientType =>
      const ZorphyLens<UpdateUrlEndpointInput, HttpClientType?>(
        path: UpdateUrlEndpointInput.clientTypePointer,
        get: _getClientType,
        set: _setClientType,
      );

  static HttpClientType? _getClientType(UpdateUrlEndpointInput root) =>
      root.clientType;

  static UpdateUrlEndpointInput _setClientType(
    UpdateUrlEndpointInput root,
    HttpClientType? value,
  ) => root.copyWith(clientType: value);

  ZorphyLens<UpdateUrlEndpointInput, UserAgentType?> get userAgent =>
      const ZorphyLens<UpdateUrlEndpointInput, UserAgentType?>(
        path: UpdateUrlEndpointInput.userAgentPointer,
        get: _getUserAgent,
        set: _setUserAgent,
      );

  static UserAgentType? _getUserAgent(UpdateUrlEndpointInput root) =>
      root.userAgent;

  static UpdateUrlEndpointInput _setUserAgent(
    UpdateUrlEndpointInput root,
    UserAgentType? value,
  ) => root.copyWith(userAgent: value);

  ZorphyLens<UpdateUrlEndpointInput, Object?> get headers =>
      const ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: UpdateUrlEndpointInput.headersPointer,
        get: _getHeaders,
        set: _setHeaders,
      );

  static Object? _getHeaders(UpdateUrlEndpointInput root) => root.headers;

  static UpdateUrlEndpointInput _setHeaders(
    UpdateUrlEndpointInput root,
    Object? value,
  ) => root.copyWith(headers: value);

  ZorphyLens<UpdateUrlEndpointInput, Object?> get globalSlots =>
      const ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: UpdateUrlEndpointInput.globalSlotsPointer,
        get: _getGlobalSlots,
        set: _setGlobalSlots,
      );

  static Object? _getGlobalSlots(UpdateUrlEndpointInput root) =>
      root.globalSlots;

  static UpdateUrlEndpointInput _setGlobalSlots(
    UpdateUrlEndpointInput root,
    Object? value,
  ) => root.copyWith(globalSlots: value);

  ZorphyLens<UpdateUrlEndpointInput, Object?> get cookies =>
      const ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: UpdateUrlEndpointInput.cookiesPointer,
        get: _getCookies,
        set: _setCookies,
      );

  static Object? _getCookies(UpdateUrlEndpointInput root) => root.cookies;

  static UpdateUrlEndpointInput _setCookies(
    UpdateUrlEndpointInput root,
    Object? value,
  ) => root.copyWith(cookies: value);

  ZorphyLens<UpdateUrlEndpointInput, Object?> get body =>
      const ZorphyLens<UpdateUrlEndpointInput, Object?>(
        path: UpdateUrlEndpointInput.bodyPointer,
        get: _getBody,
        set: _setBody,
      );

  static Object? _getBody(UpdateUrlEndpointInput root) => root.body;

  static UpdateUrlEndpointInput _setBody(
    UpdateUrlEndpointInput root,
    Object? value,
  ) => root.copyWith(body: value);

  ZorphyLens<UpdateUrlEndpointInput, RequestType?> get requestType =>
      const ZorphyLens<UpdateUrlEndpointInput, RequestType?>(
        path: UpdateUrlEndpointInput.requestTypePointer,
        get: _getRequestType,
        set: _setRequestType,
      );

  static RequestType? _getRequestType(UpdateUrlEndpointInput root) =>
      root.requestType;

  static UpdateUrlEndpointInput _setRequestType(
    UpdateUrlEndpointInput root,
    RequestType? value,
  ) => root.copyWith(requestType: value);

  ZorphyLens<UpdateUrlEndpointInput, HttpResponseType?> get responseType =>
      const ZorphyLens<UpdateUrlEndpointInput, HttpResponseType?>(
        path: UpdateUrlEndpointInput.responseTypePointer,
        get: _getResponseType,
        set: _setResponseType,
      );

  static HttpResponseType? _getResponseType(UpdateUrlEndpointInput root) =>
      root.responseType;

  static UpdateUrlEndpointInput _setResponseType(
    UpdateUrlEndpointInput root,
    HttpResponseType? value,
  ) => root.copyWith(responseType: value);

  ZorphyLens<UpdateUrlEndpointInput, String?> get pageType =>
      const ZorphyLens<UpdateUrlEndpointInput, String?>(
        path: UpdateUrlEndpointInput.pageTypePointer,
        get: _getPageType,
        set: _setPageType,
      );

  static String? _getPageType(UpdateUrlEndpointInput root) => root.pageType;

  static UpdateUrlEndpointInput _setPageType(
    UpdateUrlEndpointInput root,
    String? value,
  ) => root.copyWith(pageType: value);

  ZorphyLens<UpdateUrlEndpointInput, int?> get timeout =>
      const ZorphyLens<UpdateUrlEndpointInput, int?>(
        path: UpdateUrlEndpointInput.timeoutPointer,
        get: _getTimeout,
        set: _setTimeout,
      );

  static int? _getTimeout(UpdateUrlEndpointInput root) => root.timeout;

  static UpdateUrlEndpointInput _setTimeout(
    UpdateUrlEndpointInput root,
    int? value,
  ) => root.copyWith(timeout: value);

  ZorphyLens<UpdateUrlEndpointInput, bool?> get useSparkUrlForParsing =>
      const ZorphyLens<UpdateUrlEndpointInput, bool?>(
        path: UpdateUrlEndpointInput.useSparkUrlForParsingPointer,
        get: _getUseSparkUrlForParsing,
        set: _setUseSparkUrlForParsing,
      );

  static bool? _getUseSparkUrlForParsing(UpdateUrlEndpointInput root) =>
      root.useSparkUrlForParsing;

  static UpdateUrlEndpointInput _setUseSparkUrlForParsing(
    UpdateUrlEndpointInput root,
    bool? value,
  ) => root.copyWith(useSparkUrlForParsing: value);

  ZorphyLens<UpdateUrlEndpointInput, bool?> get forceRefresh =>
      const ZorphyLens<UpdateUrlEndpointInput, bool?>(
        path: UpdateUrlEndpointInput.forceRefreshPointer,
        get: _getForceRefresh,
        set: _setForceRefresh,
      );

  static bool? _getForceRefresh(UpdateUrlEndpointInput root) =>
      root.forceRefresh;

  static UpdateUrlEndpointInput _setForceRefresh(
    UpdateUrlEndpointInput root,
    bool? value,
  ) => root.copyWith(forceRefresh: value);

  ZorphyLens<UpdateUrlEndpointInput, HttpPayload?> get payloadType =>
      const ZorphyLens<UpdateUrlEndpointInput, HttpPayload?>(
        path: UpdateUrlEndpointInput.payloadTypePointer,
        get: _getPayloadType,
        set: _setPayloadType,
      );

  static HttpPayload? _getPayloadType(UpdateUrlEndpointInput root) =>
      root.payloadType;

  static UpdateUrlEndpointInput _setPayloadType(
    UpdateUrlEndpointInput root,
    HttpPayload? value,
  ) => root.copyWith(payloadType: value);

  ZorphyLens<UpdateUrlEndpointInput, bool?> get isRequired =>
      const ZorphyLens<UpdateUrlEndpointInput, bool?>(
        path: UpdateUrlEndpointInput.isRequiredPointer,
        get: _getIsRequired,
        set: _setIsRequired,
      );

  static bool? _getIsRequired(UpdateUrlEndpointInput root) => root.isRequired;

  static UpdateUrlEndpointInput _setIsRequired(
    UpdateUrlEndpointInput root,
    bool? value,
  ) => root.copyWith(isRequired: value);

  ZorphyLens<UpdateUrlEndpointInput, String?> get domain =>
      const ZorphyLens<UpdateUrlEndpointInput, String?>(
        path: UpdateUrlEndpointInput.domainPointer,
        get: _getDomain,
        set: _setDomain,
      );

  static String? _getDomain(UpdateUrlEndpointInput root) => root.domain;

  static UpdateUrlEndpointInput _setDomain(
    UpdateUrlEndpointInput root,
    String? value,
  ) => root.copyWith(domain: value);
}

/// Typed field descriptors over [UpdateUrlEndpointInput] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UpdateUrlEndpointInputFields.all`.
abstract final class UpdateUrlEndpointInputFields {
  static const ZorphyField<UpdateUrlEndpointInput, UrlChannel?> channel =
      ZorphyField<UpdateUrlEndpointInput, UrlChannel?>(
        name: 'channel',
        jsonKey: 'channel',
        pointer: UpdateUrlEndpointInput.channelPointer,
        get: _getChannel,
        set: _setChannel,
      );

  static const ZorphyField<UpdateUrlEndpointInput, int?> priority =
      ZorphyField<UpdateUrlEndpointInput, int?>(
        name: 'priority',
        jsonKey: 'priority',
        pointer: UpdateUrlEndpointInput.priorityPointer,
        get: _getPriority,
        set: _setPriority,
      );

  static const ZorphyField<UpdateUrlEndpointInput, String?> urlPattern =
      ZorphyField<UpdateUrlEndpointInput, String?>(
        name: 'urlPattern',
        jsonKey: 'urlPattern',
        pointer: UpdateUrlEndpointInput.urlPatternPointer,
        get: _getUrlPattern,
        set: _setUrlPattern,
      );

  static const ZorphyField<UpdateUrlEndpointInput, UrlPatternType?>
  patternType = ZorphyField<UpdateUrlEndpointInput, UrlPatternType?>(
    name: 'patternType',
    jsonKey: 'patternType',
    pointer: UpdateUrlEndpointInput.patternTypePointer,
    get: _getPatternType,
    set: _setPatternType,
  );

  static const ZorphyField<UpdateUrlEndpointInput, SpaceEncoding?>
  spaceEncoding = ZorphyField<UpdateUrlEndpointInput, SpaceEncoding?>(
    name: 'spaceEncoding',
    jsonKey: 'spaceEncoding',
    pointer: UpdateUrlEndpointInput.spaceEncodingPointer,
    get: _getSpaceEncoding,
    set: _setSpaceEncoding,
  );

  static const ZorphyField<UpdateUrlEndpointInput, Object?> parameterMappings =
      ZorphyField<UpdateUrlEndpointInput, Object?>(
        name: 'parameterMappings',
        jsonKey: 'parameterMappings',
        pointer: UpdateUrlEndpointInput.parameterMappingsPointer,
        get: _getParameterMappings,
        set: _setParameterMappings,
      );

  static const ZorphyField<UpdateUrlEndpointInput, Object?> additionalParams =
      ZorphyField<UpdateUrlEndpointInput, Object?>(
        name: 'additionalParams',
        jsonKey: 'additionalParams',
        pointer: UpdateUrlEndpointInput.additionalParamsPointer,
        get: _getAdditionalParams,
        set: _setAdditionalParams,
      );

  static const ZorphyField<UpdateUrlEndpointInput, String?> queryFormat =
      ZorphyField<UpdateUrlEndpointInput, String?>(
        name: 'queryFormat',
        jsonKey: 'queryFormat',
        pointer: UpdateUrlEndpointInput.queryFormatPointer,
        get: _getQueryFormat,
        set: _setQueryFormat,
      );

  static const ZorphyField<UpdateUrlEndpointInput, int?> maxQueryLength =
      ZorphyField<UpdateUrlEndpointInput, int?>(
        name: 'maxQueryLength',
        jsonKey: 'maxQueryLength',
        pointer: UpdateUrlEndpointInput.maxQueryLengthPointer,
        get: _getMaxQueryLength,
        set: _setMaxQueryLength,
      );

  static const ZorphyField<UpdateUrlEndpointInput, bool?> isParsedOnClient =
      ZorphyField<UpdateUrlEndpointInput, bool?>(
        name: 'isParsedOnClient',
        jsonKey: 'isParsedOnClient',
        pointer: UpdateUrlEndpointInput.isParsedOnClientPointer,
        get: _getIsParsedOnClient,
        set: _setIsParsedOnClient,
      );

  static const ZorphyField<UpdateUrlEndpointInput, String?> name =
      ZorphyField<UpdateUrlEndpointInput, String?>(
        name: 'name',
        jsonKey: 'name',
        pointer: UpdateUrlEndpointInput.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<UpdateUrlEndpointInput, List<String>?> pathPatterns =
      ZorphyField<UpdateUrlEndpointInput, List<String>?>(
        name: 'pathPatterns',
        jsonKey: 'pathPatterns',
        pointer: UpdateUrlEndpointInput.pathPatternsPointer,
        get: _getPathPatterns,
        set: _setPathPatterns,
      );

  static const ZorphyField<UpdateUrlEndpointInput, bool?> requiresHtml =
      ZorphyField<UpdateUrlEndpointInput, bool?>(
        name: 'requiresHtml',
        jsonKey: 'requiresHtml',
        pointer: UpdateUrlEndpointInput.requiresHtmlPointer,
        get: _getRequiresHtml,
        set: _setRequiresHtml,
      );

  static const ZorphyField<UpdateUrlEndpointInput, UrlCleanerInput?>
  urlCleaner = ZorphyField<UpdateUrlEndpointInput, UrlCleanerInput?>(
    name: 'urlCleaner',
    jsonKey: 'urlCleaner',
    pointer: UpdateUrlEndpointInput.urlCleanerPointer,
    get: _getUrlCleaner,
    set: _setUrlCleaner,
  );

  static const ZorphyField<UpdateUrlEndpointInput, PaginationInput?>
  pagination = ZorphyField<UpdateUrlEndpointInput, PaginationInput?>(
    name: 'pagination',
    jsonKey: 'pagination',
    pointer: UpdateUrlEndpointInput.paginationPointer,
    get: _getPagination,
    set: _setPagination,
  );

  static const ZorphyField<UpdateUrlEndpointInput, Object?> filtering =
      ZorphyField<UpdateUrlEndpointInput, Object?>(
        name: 'filtering',
        jsonKey: 'filtering',
        pointer: UpdateUrlEndpointInput.filteringPointer,
        get: _getFiltering,
        set: _setFiltering,
      );

  static const ZorphyField<UpdateUrlEndpointInput, List<ParserInput>?> parsers =
      ZorphyField<UpdateUrlEndpointInput, List<ParserInput>?>(
        name: 'parsers',
        jsonKey: 'parsers',
        pointer: UpdateUrlEndpointInput.parsersPointer,
        get: _getParsers,
        set: _setParsers,
      );

  static const ZorphyField<UpdateUrlEndpointInput, HttpClientType?> clientType =
      ZorphyField<UpdateUrlEndpointInput, HttpClientType?>(
        name: 'clientType',
        jsonKey: 'clientType',
        pointer: UpdateUrlEndpointInput.clientTypePointer,
        get: _getClientType,
        set: _setClientType,
      );

  static const ZorphyField<UpdateUrlEndpointInput, UserAgentType?> userAgent =
      ZorphyField<UpdateUrlEndpointInput, UserAgentType?>(
        name: 'userAgent',
        jsonKey: 'userAgent',
        pointer: UpdateUrlEndpointInput.userAgentPointer,
        get: _getUserAgent,
        set: _setUserAgent,
      );

  static const ZorphyField<UpdateUrlEndpointInput, Object?> headers =
      ZorphyField<UpdateUrlEndpointInput, Object?>(
        name: 'headers',
        jsonKey: 'headers',
        pointer: UpdateUrlEndpointInput.headersPointer,
        get: _getHeaders,
        set: _setHeaders,
      );

  static const ZorphyField<UpdateUrlEndpointInput, Object?> globalSlots =
      ZorphyField<UpdateUrlEndpointInput, Object?>(
        name: 'globalSlots',
        jsonKey: 'globalSlots',
        pointer: UpdateUrlEndpointInput.globalSlotsPointer,
        get: _getGlobalSlots,
        set: _setGlobalSlots,
      );

  static const ZorphyField<UpdateUrlEndpointInput, Object?> cookies =
      ZorphyField<UpdateUrlEndpointInput, Object?>(
        name: 'cookies',
        jsonKey: 'cookies',
        pointer: UpdateUrlEndpointInput.cookiesPointer,
        get: _getCookies,
        set: _setCookies,
      );

  static const ZorphyField<UpdateUrlEndpointInput, Object?> body =
      ZorphyField<UpdateUrlEndpointInput, Object?>(
        name: 'body',
        jsonKey: 'body',
        pointer: UpdateUrlEndpointInput.bodyPointer,
        get: _getBody,
        set: _setBody,
      );

  static const ZorphyField<UpdateUrlEndpointInput, RequestType?> requestType =
      ZorphyField<UpdateUrlEndpointInput, RequestType?>(
        name: 'requestType',
        jsonKey: 'requestType',
        pointer: UpdateUrlEndpointInput.requestTypePointer,
        get: _getRequestType,
        set: _setRequestType,
      );

  static const ZorphyField<UpdateUrlEndpointInput, HttpResponseType?>
  responseType = ZorphyField<UpdateUrlEndpointInput, HttpResponseType?>(
    name: 'responseType',
    jsonKey: 'responseType',
    pointer: UpdateUrlEndpointInput.responseTypePointer,
    get: _getResponseType,
    set: _setResponseType,
  );

  static const ZorphyField<UpdateUrlEndpointInput, String?> pageType =
      ZorphyField<UpdateUrlEndpointInput, String?>(
        name: 'pageType',
        jsonKey: 'pageType',
        pointer: UpdateUrlEndpointInput.pageTypePointer,
        get: _getPageType,
        set: _setPageType,
      );

  static const ZorphyField<UpdateUrlEndpointInput, int?> timeout =
      ZorphyField<UpdateUrlEndpointInput, int?>(
        name: 'timeout',
        jsonKey: 'timeout',
        pointer: UpdateUrlEndpointInput.timeoutPointer,
        get: _getTimeout,
        set: _setTimeout,
      );

  static const ZorphyField<UpdateUrlEndpointInput, bool?>
  useSparkUrlForParsing = ZorphyField<UpdateUrlEndpointInput, bool?>(
    name: 'useSparkUrlForParsing',
    jsonKey: 'useSparkUrlForParsing',
    pointer: UpdateUrlEndpointInput.useSparkUrlForParsingPointer,
    get: _getUseSparkUrlForParsing,
    set: _setUseSparkUrlForParsing,
  );

  static const ZorphyField<UpdateUrlEndpointInput, bool?> forceRefresh =
      ZorphyField<UpdateUrlEndpointInput, bool?>(
        name: 'forceRefresh',
        jsonKey: 'forceRefresh',
        pointer: UpdateUrlEndpointInput.forceRefreshPointer,
        get: _getForceRefresh,
        set: _setForceRefresh,
      );

  static const ZorphyField<UpdateUrlEndpointInput, HttpPayload?> payloadType =
      ZorphyField<UpdateUrlEndpointInput, HttpPayload?>(
        name: 'payloadType',
        jsonKey: 'payloadType',
        pointer: UpdateUrlEndpointInput.payloadTypePointer,
        get: _getPayloadType,
        set: _setPayloadType,
      );

  static const ZorphyField<UpdateUrlEndpointInput, bool?> isRequired =
      ZorphyField<UpdateUrlEndpointInput, bool?>(
        name: 'isRequired',
        jsonKey: 'isRequired',
        pointer: UpdateUrlEndpointInput.isRequiredPointer,
        get: _getIsRequired,
        set: _setIsRequired,
      );

  static const ZorphyField<UpdateUrlEndpointInput, String?> domain =
      ZorphyField<UpdateUrlEndpointInput, String?>(
        name: 'domain',
        jsonKey: 'domain',
        pointer: UpdateUrlEndpointInput.domainPointer,
        get: _getDomain,
        set: _setDomain,
      );

  static final List<ZorphyField<UpdateUrlEndpointInput, Object?>> all =
      List.unmodifiable([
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
        isRequired.asObject,
        domain.asObject,
      ]);

  static UrlChannel? _getChannel(UpdateUrlEndpointInput root) => root.channel;

  static UpdateUrlEndpointInput _setChannel(
    UpdateUrlEndpointInput root,
    UrlChannel? value,
  ) => root.copyWith(channel: value);

  static int? _getPriority(UpdateUrlEndpointInput root) => root.priority;

  static UpdateUrlEndpointInput _setPriority(
    UpdateUrlEndpointInput root,
    int? value,
  ) => root.copyWith(priority: value);

  static String? _getUrlPattern(UpdateUrlEndpointInput root) => root.urlPattern;

  static UpdateUrlEndpointInput _setUrlPattern(
    UpdateUrlEndpointInput root,
    String? value,
  ) => root.copyWith(urlPattern: value);

  static UrlPatternType? _getPatternType(UpdateUrlEndpointInput root) =>
      root.patternType;

  static UpdateUrlEndpointInput _setPatternType(
    UpdateUrlEndpointInput root,
    UrlPatternType? value,
  ) => root.copyWith(patternType: value);

  static SpaceEncoding? _getSpaceEncoding(UpdateUrlEndpointInput root) =>
      root.spaceEncoding;

  static UpdateUrlEndpointInput _setSpaceEncoding(
    UpdateUrlEndpointInput root,
    SpaceEncoding? value,
  ) => root.copyWith(spaceEncoding: value);

  static Object? _getParameterMappings(UpdateUrlEndpointInput root) =>
      root.parameterMappings;

  static UpdateUrlEndpointInput _setParameterMappings(
    UpdateUrlEndpointInput root,
    Object? value,
  ) => root.copyWith(parameterMappings: value);

  static Object? _getAdditionalParams(UpdateUrlEndpointInput root) =>
      root.additionalParams;

  static UpdateUrlEndpointInput _setAdditionalParams(
    UpdateUrlEndpointInput root,
    Object? value,
  ) => root.copyWith(additionalParams: value);

  static String? _getQueryFormat(UpdateUrlEndpointInput root) =>
      root.queryFormat;

  static UpdateUrlEndpointInput _setQueryFormat(
    UpdateUrlEndpointInput root,
    String? value,
  ) => root.copyWith(queryFormat: value);

  static int? _getMaxQueryLength(UpdateUrlEndpointInput root) =>
      root.maxQueryLength;

  static UpdateUrlEndpointInput _setMaxQueryLength(
    UpdateUrlEndpointInput root,
    int? value,
  ) => root.copyWith(maxQueryLength: value);

  static bool? _getIsParsedOnClient(UpdateUrlEndpointInput root) =>
      root.isParsedOnClient;

  static UpdateUrlEndpointInput _setIsParsedOnClient(
    UpdateUrlEndpointInput root,
    bool? value,
  ) => root.copyWith(isParsedOnClient: value);

  static String? _getName(UpdateUrlEndpointInput root) => root.name;

  static UpdateUrlEndpointInput _setName(
    UpdateUrlEndpointInput root,
    String? value,
  ) => root.copyWith(name: value);

  static List<String>? _getPathPatterns(UpdateUrlEndpointInput root) =>
      root.pathPatterns;

  static UpdateUrlEndpointInput _setPathPatterns(
    UpdateUrlEndpointInput root,
    List<String>? value,
  ) => root.copyWith(pathPatterns: value);

  static bool? _getRequiresHtml(UpdateUrlEndpointInput root) =>
      root.requiresHtml;

  static UpdateUrlEndpointInput _setRequiresHtml(
    UpdateUrlEndpointInput root,
    bool? value,
  ) => root.copyWith(requiresHtml: value);

  static UrlCleanerInput? _getUrlCleaner(UpdateUrlEndpointInput root) =>
      root.urlCleaner;

  static UpdateUrlEndpointInput _setUrlCleaner(
    UpdateUrlEndpointInput root,
    UrlCleanerInput? value,
  ) => root.copyWith(urlCleaner: value);

  static PaginationInput? _getPagination(UpdateUrlEndpointInput root) =>
      root.pagination;

  static UpdateUrlEndpointInput _setPagination(
    UpdateUrlEndpointInput root,
    PaginationInput? value,
  ) => root.copyWith(pagination: value);

  static Object? _getFiltering(UpdateUrlEndpointInput root) => root.filtering;

  static UpdateUrlEndpointInput _setFiltering(
    UpdateUrlEndpointInput root,
    Object? value,
  ) => root.copyWith(filtering: value);

  static List<ParserInput>? _getParsers(UpdateUrlEndpointInput root) =>
      root.parsers;

  static UpdateUrlEndpointInput _setParsers(
    UpdateUrlEndpointInput root,
    List<ParserInput>? value,
  ) => root.copyWith(parsers: value);

  static HttpClientType? _getClientType(UpdateUrlEndpointInput root) =>
      root.clientType;

  static UpdateUrlEndpointInput _setClientType(
    UpdateUrlEndpointInput root,
    HttpClientType? value,
  ) => root.copyWith(clientType: value);

  static UserAgentType? _getUserAgent(UpdateUrlEndpointInput root) =>
      root.userAgent;

  static UpdateUrlEndpointInput _setUserAgent(
    UpdateUrlEndpointInput root,
    UserAgentType? value,
  ) => root.copyWith(userAgent: value);

  static Object? _getHeaders(UpdateUrlEndpointInput root) => root.headers;

  static UpdateUrlEndpointInput _setHeaders(
    UpdateUrlEndpointInput root,
    Object? value,
  ) => root.copyWith(headers: value);

  static Object? _getGlobalSlots(UpdateUrlEndpointInput root) =>
      root.globalSlots;

  static UpdateUrlEndpointInput _setGlobalSlots(
    UpdateUrlEndpointInput root,
    Object? value,
  ) => root.copyWith(globalSlots: value);

  static Object? _getCookies(UpdateUrlEndpointInput root) => root.cookies;

  static UpdateUrlEndpointInput _setCookies(
    UpdateUrlEndpointInput root,
    Object? value,
  ) => root.copyWith(cookies: value);

  static Object? _getBody(UpdateUrlEndpointInput root) => root.body;

  static UpdateUrlEndpointInput _setBody(
    UpdateUrlEndpointInput root,
    Object? value,
  ) => root.copyWith(body: value);

  static RequestType? _getRequestType(UpdateUrlEndpointInput root) =>
      root.requestType;

  static UpdateUrlEndpointInput _setRequestType(
    UpdateUrlEndpointInput root,
    RequestType? value,
  ) => root.copyWith(requestType: value);

  static HttpResponseType? _getResponseType(UpdateUrlEndpointInput root) =>
      root.responseType;

  static UpdateUrlEndpointInput _setResponseType(
    UpdateUrlEndpointInput root,
    HttpResponseType? value,
  ) => root.copyWith(responseType: value);

  static String? _getPageType(UpdateUrlEndpointInput root) => root.pageType;

  static UpdateUrlEndpointInput _setPageType(
    UpdateUrlEndpointInput root,
    String? value,
  ) => root.copyWith(pageType: value);

  static int? _getTimeout(UpdateUrlEndpointInput root) => root.timeout;

  static UpdateUrlEndpointInput _setTimeout(
    UpdateUrlEndpointInput root,
    int? value,
  ) => root.copyWith(timeout: value);

  static bool? _getUseSparkUrlForParsing(UpdateUrlEndpointInput root) =>
      root.useSparkUrlForParsing;

  static UpdateUrlEndpointInput _setUseSparkUrlForParsing(
    UpdateUrlEndpointInput root,
    bool? value,
  ) => root.copyWith(useSparkUrlForParsing: value);

  static bool? _getForceRefresh(UpdateUrlEndpointInput root) =>
      root.forceRefresh;

  static UpdateUrlEndpointInput _setForceRefresh(
    UpdateUrlEndpointInput root,
    bool? value,
  ) => root.copyWith(forceRefresh: value);

  static HttpPayload? _getPayloadType(UpdateUrlEndpointInput root) =>
      root.payloadType;

  static UpdateUrlEndpointInput _setPayloadType(
    UpdateUrlEndpointInput root,
    HttpPayload? value,
  ) => root.copyWith(payloadType: value);

  static bool? _getIsRequired(UpdateUrlEndpointInput root) => root.isRequired;

  static UpdateUrlEndpointInput _setIsRequired(
    UpdateUrlEndpointInput root,
    bool? value,
  ) => root.copyWith(isRequired: value);

  static String? _getDomain(UpdateUrlEndpointInput root) => root.domain;

  static UpdateUrlEndpointInput _setDomain(
    UpdateUrlEndpointInput root,
    String? value,
  ) => root.copyWith(domain: value);
}

/// The reflection-free value descriptor for [UpdateUrlEndpointInput] (arrrrny/zorphy#1167).
final class _UpdateUrlEndpointInputDescriptor
    implements ZorphyValueDescriptor<UpdateUrlEndpointInput> {
  const _UpdateUrlEndpointInputDescriptor._();

  static final List<ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'channel',
      (entity) => entity.channel,
      (entity, value) => entity.copyWith(channel: value as UrlChannel?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'priority',
      (entity) => entity.priority,
      (entity, value) => entity.copyWith(priority: value as int?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'urlPattern',
      (entity) => entity.urlPattern,
      (entity, value) => entity.copyWith(urlPattern: value as String?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'patternType',
      (entity) => entity.patternType,
      (entity, value) => entity.copyWith(patternType: value as UrlPatternType?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'spaceEncoding',
      (entity) => entity.spaceEncoding,
      (entity, value) =>
          entity.copyWith(spaceEncoding: value as SpaceEncoding?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'parameterMappings',
      (entity) => entity.parameterMappings,
      (entity, value) => entity.copyWith(parameterMappings: value),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'additionalParams',
      (entity) => entity.additionalParams,
      (entity, value) => entity.copyWith(additionalParams: value),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'queryFormat',
      (entity) => entity.queryFormat,
      (entity, value) => entity.copyWith(queryFormat: value as String?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'maxQueryLength',
      (entity) => entity.maxQueryLength,
      (entity, value) => entity.copyWith(maxQueryLength: value as int?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'isParsedOnClient',
      (entity) => entity.isParsedOnClient,
      (entity, value) => entity.copyWith(isParsedOnClient: value as bool?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'pathPatterns',
      (entity) => entity.pathPatterns,
      (entity, value) => entity.copyWith(pathPatterns: value as List<String>?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'requiresHtml',
      (entity) => entity.requiresHtml,
      (entity, value) => entity.copyWith(requiresHtml: value as bool?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'urlCleaner',
      (entity) => entity.urlCleaner,
      (entity, value) => entity.copyWith(urlCleaner: value as UrlCleanerInput?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'pagination',
      (entity) => entity.pagination,
      (entity, value) => entity.copyWith(pagination: value as PaginationInput?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'filtering',
      (entity) => entity.filtering,
      (entity, value) => entity.copyWith(filtering: value),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'parsers',
      (entity) => entity.parsers,
      (entity, value) => entity.copyWith(parsers: value as List<ParserInput>?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'clientType',
      (entity) => entity.clientType,
      (entity, value) => entity.copyWith(clientType: value as HttpClientType?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'userAgent',
      (entity) => entity.userAgent,
      (entity, value) => entity.copyWith(userAgent: value as UserAgentType?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'headers',
      (entity) => entity.headers,
      (entity, value) => entity.copyWith(headers: value),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'globalSlots',
      (entity) => entity.globalSlots,
      (entity, value) => entity.copyWith(globalSlots: value),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'cookies',
      (entity) => entity.cookies,
      (entity, value) => entity.copyWith(cookies: value),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'body',
      (entity) => entity.body,
      (entity, value) => entity.copyWith(body: value),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'requestType',
      (entity) => entity.requestType,
      (entity, value) => entity.copyWith(requestType: value as RequestType?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'responseType',
      (entity) => entity.responseType,
      (entity, value) =>
          entity.copyWith(responseType: value as HttpResponseType?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'pageType',
      (entity) => entity.pageType,
      (entity, value) => entity.copyWith(pageType: value as String?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'timeout',
      (entity) => entity.timeout,
      (entity, value) => entity.copyWith(timeout: value as int?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'useSparkUrlForParsing',
      (entity) => entity.useSparkUrlForParsing,
      (entity, value) => entity.copyWith(useSparkUrlForParsing: value as bool?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'forceRefresh',
      (entity) => entity.forceRefresh,
      (entity, value) => entity.copyWith(forceRefresh: value as bool?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'payloadType',
      (entity) => entity.payloadType,
      (entity, value) => entity.copyWith(payloadType: value as HttpPayload?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'isRequired',
      (entity) => entity.isRequired,
      (entity, value) => entity.copyWith(isRequired: value as bool?),
    )),
    (ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
      'domain',
      (entity) => entity.domain,
      (entity, value) => entity.copyWith(domain: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UpdateUrlEndpointInput.channelPointer,
    UpdateUrlEndpointInput.priorityPointer,
    UpdateUrlEndpointInput.urlPatternPointer,
    UpdateUrlEndpointInput.patternTypePointer,
    UpdateUrlEndpointInput.spaceEncodingPointer,
    UpdateUrlEndpointInput.parameterMappingsPointer,
    UpdateUrlEndpointInput.additionalParamsPointer,
    UpdateUrlEndpointInput.queryFormatPointer,
    UpdateUrlEndpointInput.maxQueryLengthPointer,
    UpdateUrlEndpointInput.isParsedOnClientPointer,
    UpdateUrlEndpointInput.namePointer,
    UpdateUrlEndpointInput.pathPatternsPointer,
    UpdateUrlEndpointInput.requiresHtmlPointer,
    UpdateUrlEndpointInput.urlCleanerPointer,
    UpdateUrlEndpointInput.paginationPointer,
    UpdateUrlEndpointInput.filteringPointer,
    UpdateUrlEndpointInput.parsersPointer,
    UpdateUrlEndpointInput.clientTypePointer,
    UpdateUrlEndpointInput.userAgentPointer,
    UpdateUrlEndpointInput.headersPointer,
    UpdateUrlEndpointInput.globalSlotsPointer,
    UpdateUrlEndpointInput.cookiesPointer,
    UpdateUrlEndpointInput.bodyPointer,
    UpdateUrlEndpointInput.requestTypePointer,
    UpdateUrlEndpointInput.responseTypePointer,
    UpdateUrlEndpointInput.pageTypePointer,
    UpdateUrlEndpointInput.timeoutPointer,
    UpdateUrlEndpointInput.useSparkUrlForParsingPointer,
    UpdateUrlEndpointInput.forceRefreshPointer,
    UpdateUrlEndpointInput.payloadTypePointer,
    UpdateUrlEndpointInput.isRequiredPointer,
    UpdateUrlEndpointInput.domainPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UpdateUrlEndpointInput.channelPointer,
    UpdateUrlEndpointInput.priorityPointer,
    UpdateUrlEndpointInput.urlPatternPointer,
    UpdateUrlEndpointInput.patternTypePointer,
    UpdateUrlEndpointInput.spaceEncodingPointer,
    UpdateUrlEndpointInput.parameterMappingsPointer,
    UpdateUrlEndpointInput.additionalParamsPointer,
    UpdateUrlEndpointInput.queryFormatPointer,
    UpdateUrlEndpointInput.maxQueryLengthPointer,
    UpdateUrlEndpointInput.isParsedOnClientPointer,
    UpdateUrlEndpointInput.namePointer,
    UpdateUrlEndpointInput.pathPatternsPointer,
    UpdateUrlEndpointInput.requiresHtmlPointer,
    UpdateUrlEndpointInput.urlCleanerPointer,
    UpdateUrlEndpointInput.paginationPointer,
    UpdateUrlEndpointInput.filteringPointer,
    UpdateUrlEndpointInput.parsersPointer,
    UpdateUrlEndpointInput.clientTypePointer,
    UpdateUrlEndpointInput.userAgentPointer,
    UpdateUrlEndpointInput.headersPointer,
    UpdateUrlEndpointInput.globalSlotsPointer,
    UpdateUrlEndpointInput.cookiesPointer,
    UpdateUrlEndpointInput.bodyPointer,
    UpdateUrlEndpointInput.requestTypePointer,
    UpdateUrlEndpointInput.responseTypePointer,
    UpdateUrlEndpointInput.pageTypePointer,
    UpdateUrlEndpointInput.timeoutPointer,
    UpdateUrlEndpointInput.useSparkUrlForParsingPointer,
    UpdateUrlEndpointInput.forceRefreshPointer,
    UpdateUrlEndpointInput.payloadTypePointer,
    UpdateUrlEndpointInput.isRequiredPointer,
    UpdateUrlEndpointInput.domainPointer,
  ];

  String get typeName {
    return 'UpdateUrlEndpointInput';
  }

  List<ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>> get fields {
    return [
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'channel',
        (entity) => entity.channel,
        (entity, value) => entity.copyWith(channel: value as UrlChannel?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'priority',
        (entity) => entity.priority,
        (entity, value) => entity.copyWith(priority: value as int?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'urlPattern',
        (entity) => entity.urlPattern,
        (entity, value) => entity.copyWith(urlPattern: value as String?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'patternType',
        (entity) => entity.patternType,
        (entity, value) =>
            entity.copyWith(patternType: value as UrlPatternType?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'spaceEncoding',
        (entity) => entity.spaceEncoding,
        (entity, value) =>
            entity.copyWith(spaceEncoding: value as SpaceEncoding?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'parameterMappings',
        (entity) => entity.parameterMappings,
        (entity, value) => entity.copyWith(parameterMappings: value),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'additionalParams',
        (entity) => entity.additionalParams,
        (entity, value) => entity.copyWith(additionalParams: value),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'queryFormat',
        (entity) => entity.queryFormat,
        (entity, value) => entity.copyWith(queryFormat: value as String?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'maxQueryLength',
        (entity) => entity.maxQueryLength,
        (entity, value) => entity.copyWith(maxQueryLength: value as int?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'isParsedOnClient',
        (entity) => entity.isParsedOnClient,
        (entity, value) => entity.copyWith(isParsedOnClient: value as bool?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'pathPatterns',
        (entity) => entity.pathPatterns,
        (entity, value) =>
            entity.copyWith(pathPatterns: value as List<String>?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'requiresHtml',
        (entity) => entity.requiresHtml,
        (entity, value) => entity.copyWith(requiresHtml: value as bool?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'urlCleaner',
        (entity) => entity.urlCleaner,
        (entity, value) =>
            entity.copyWith(urlCleaner: value as UrlCleanerInput?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'pagination',
        (entity) => entity.pagination,
        (entity, value) =>
            entity.copyWith(pagination: value as PaginationInput?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'filtering',
        (entity) => entity.filtering,
        (entity, value) => entity.copyWith(filtering: value),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'parsers',
        (entity) => entity.parsers,
        (entity, value) =>
            entity.copyWith(parsers: value as List<ParserInput>?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'clientType',
        (entity) => entity.clientType,
        (entity, value) =>
            entity.copyWith(clientType: value as HttpClientType?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'userAgent',
        (entity) => entity.userAgent,
        (entity, value) => entity.copyWith(userAgent: value as UserAgentType?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'headers',
        (entity) => entity.headers,
        (entity, value) => entity.copyWith(headers: value),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'globalSlots',
        (entity) => entity.globalSlots,
        (entity, value) => entity.copyWith(globalSlots: value),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'cookies',
        (entity) => entity.cookies,
        (entity, value) => entity.copyWith(cookies: value),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'body',
        (entity) => entity.body,
        (entity, value) => entity.copyWith(body: value),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'requestType',
        (entity) => entity.requestType,
        (entity, value) => entity.copyWith(requestType: value as RequestType?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'responseType',
        (entity) => entity.responseType,
        (entity, value) =>
            entity.copyWith(responseType: value as HttpResponseType?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'pageType',
        (entity) => entity.pageType,
        (entity, value) => entity.copyWith(pageType: value as String?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'timeout',
        (entity) => entity.timeout,
        (entity, value) => entity.copyWith(timeout: value as int?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'useSparkUrlForParsing',
        (entity) => entity.useSparkUrlForParsing,
        (entity, value) =>
            entity.copyWith(useSparkUrlForParsing: value as bool?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'forceRefresh',
        (entity) => entity.forceRefresh,
        (entity, value) => entity.copyWith(forceRefresh: value as bool?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'payloadType',
        (entity) => entity.payloadType,
        (entity, value) => entity.copyWith(payloadType: value as HttpPayload?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'isRequired',
        (entity) => entity.isRequired,
        (entity, value) => entity.copyWith(isRequired: value as bool?),
      ),
      ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>(
        'domain',
        (entity) => entity.domain,
        (entity, value) => entity.copyWith(domain: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(UpdateUrlEndpointInput entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UpdateUrlEndpointInput> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UpdateUrlEndpointInput.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UpdateUrlEndpointInput, Object?>?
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
