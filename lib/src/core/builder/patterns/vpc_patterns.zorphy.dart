// dart format width=80
part of 'vpc_patterns.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class RouteSpec implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const RouteSpec({
    required this.className,
    required this.path,
    this.pathParameters = const {},
    this.queryParameters = const {},
    this.guards = const [],
    this.guardImports = const {},
    this.argsSchema,
    this.tabs = const [],
  });

  RouteSpec.fromTrusted({
    required this.className,
    required this.path,
    Map<String, String> pathParameters = const {},
    Map<String, String> queryParameters = const {},
    List<String> guards = const [],
    Map<String, String> guardImports = const {},
    this.argsSchema,
    List<RouteSpec> tabs = const [],
  }) : pathParameters = Map<String, String>.unmodifiable(pathParameters),
       queryParameters = Map<String, String>.unmodifiable(queryParameters),
       guards = List<String>.unmodifiable(guards),
       guardImports = Map<String, String>.unmodifiable(guardImports),
       tabs = List<RouteSpec>.unmodifiable(tabs);

  final String className;

  final String path;

  final Map<String, String> pathParameters;

  final Map<String, String> queryParameters;

  final List<String> guards;

  final Map<String, String> guardImports;

  final String? argsSchema;

  final List<RouteSpec> tabs;

  static const RouteSpecLenses lenses = RouteSpecLenses();

  static const ZorphyValueDescriptor<RouteSpec> descriptor =
      _RouteSpecDescriptor._();

  static const String classNamePointer = '/className';

  static const String pathPointer = '/path';

  static const String pathParametersPointer = '/pathParameters';

  static const String queryParametersPointer = '/queryParameters';

  static const String guardsPointer = '/guards';

  static const String guardImportsPointer = '/guardImports';

  static const String argsSchemaPointer = '/argsSchema';

  static const String tabsPointer = '/tabs';

  RouteSpecCopyWith get copyWith => _RouteSpecCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RouteSpec &&
        this.className == other.className &&
        this.path == other.path &&
        ZorphyCollections.equals(this.pathParameters, other.pathParameters) &&
        ZorphyCollections.equals(this.queryParameters, other.queryParameters) &&
        ZorphyCollections.equals(this.guards, other.guards) &&
        ZorphyCollections.equals(this.guardImports, other.guardImports) &&
        this.argsSchema == other.argsSchema &&
        ZorphyCollections.equals(this.tabs, other.tabs);
  }

  @override
  int get hashCode => Object.hashAll([
    className,
    path,
    ZorphyCollections.hash(pathParameters),
    ZorphyCollections.hash(queryParameters),
    ZorphyCollections.hash(guards),
    ZorphyCollections.hash(guardImports),
    argsSchema,
    ZorphyCollections.hash(tabs),
  ]);

  @override
  String toString() =>
      'RouteSpec(className: ${className}, path: ${path}, pathParameters: ${pathParameters}, queryParameters: ${queryParameters}, guards: ${guards}, guardImports: ${guardImports}, argsSchema: ${argsSchema}, tabs: ${tabs})';

  static ZorphyBoundaryResult<RouteSpec> fromWire(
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
      return BoundaryErr<RouteSpec>(
        targetType: 'RouteSpec',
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
          'className',
          'path',
          'pathParameters',
          'queryParameters',
          'guards',
          'guardImports',
          'argsSchema',
          'tabs',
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
    final Object? raw_className = rawMap['className'];
    final String? _className = _boundaryAs<String>(
      raw_className,
      classNamePointer,
      violations,
    );
    final Object? raw_path = rawMap['path'];
    final String? _path = _boundaryAs<String>(
      raw_path,
      pathPointer,
      violations,
    );
    final Object? raw_pathParameters = rawMap['pathParameters'];
    Map<String, String>? _pathParameters;
    if (rawMap.containsKey('pathParameters')) {
      final map_pathParameters = _boundaryObject(
        raw_pathParameters,
        pathParametersPointer,
        violations,
      );
      if (map_pathParameters != null) {
        final decoded_pathParameters = <String, String>{};
        for (final entry in map_pathParameters.entries) {
          final path_pathParameters =
              pathParametersPointer +
              '/' +
              ZorphyPatchWire.pointerToken(entry.key);
          final element_pathParameters = _boundaryAs<String>(
            map_pathParameters[entry.key],
            path_pathParameters,
            violations,
          );
          if (element_pathParameters != null) {
            decoded_pathParameters[entry.key] = element_pathParameters;
          }
        }
        _pathParameters = decoded_pathParameters;
      }
    }
    final Object? raw_queryParameters = rawMap['queryParameters'];
    Map<String, String>? _queryParameters;
    if (rawMap.containsKey('queryParameters')) {
      final map_queryParameters = _boundaryObject(
        raw_queryParameters,
        queryParametersPointer,
        violations,
      );
      if (map_queryParameters != null) {
        final decoded_queryParameters = <String, String>{};
        for (final entry in map_queryParameters.entries) {
          final path_queryParameters =
              queryParametersPointer +
              '/' +
              ZorphyPatchWire.pointerToken(entry.key);
          final element_queryParameters = _boundaryAs<String>(
            map_queryParameters[entry.key],
            path_queryParameters,
            violations,
          );
          if (element_queryParameters != null) {
            decoded_queryParameters[entry.key] = element_queryParameters;
          }
        }
        _queryParameters = decoded_queryParameters;
      }
    }
    final Object? raw_guards = rawMap['guards'];
    List<String>? _guards;
    if (rawMap.containsKey('guards')) {
      final list_guards = _boundaryList(raw_guards, guardsPointer, violations);
      if (list_guards != null) {
        final decoded_guards = <String>[];
        for (var i = 0; i < list_guards.length; i++) {
          final path_guards = guardsPointer + '[$i]';
          final element_guards = _boundaryAs<String>(
            list_guards[i],
            path_guards,
            violations,
          );
          if (element_guards != null) {
            decoded_guards.add(element_guards);
          }
        }
        _guards = decoded_guards;
      }
    }
    final Object? raw_guardImports = rawMap['guardImports'];
    Map<String, String>? _guardImports;
    if (rawMap.containsKey('guardImports')) {
      final map_guardImports = _boundaryObject(
        raw_guardImports,
        guardImportsPointer,
        violations,
      );
      if (map_guardImports != null) {
        final decoded_guardImports = <String, String>{};
        for (final entry in map_guardImports.entries) {
          final path_guardImports =
              guardImportsPointer +
              '/' +
              ZorphyPatchWire.pointerToken(entry.key);
          final element_guardImports = _boundaryAs<String>(
            map_guardImports[entry.key],
            path_guardImports,
            violations,
          );
          if (element_guardImports != null) {
            decoded_guardImports[entry.key] = element_guardImports;
          }
        }
        _guardImports = decoded_guardImports;
      }
    }
    final Object? raw_argsSchema = rawMap['argsSchema'];
    String? _argsSchema;
    if (raw_argsSchema != null) {
      _argsSchema = _boundaryAs<String>(
        raw_argsSchema,
        argsSchemaPointer,
        violations,
      );
    }
    final Object? raw_tabs = rawMap['tabs'];
    List<RouteSpec>? _tabs;
    if (rawMap.containsKey('tabs')) {
      final list_tabs = _boundaryList(raw_tabs, tabsPointer, violations);
      if (list_tabs != null) {
        final decoded_tabs = <RouteSpec>[];
        for (var i = 0; i < list_tabs.length; i++) {
          final path_tabs = tabsPointer + '[$i]';
          final element_tabs = _boundaryObject(
            list_tabs[i],
            path_tabs,
            violations,
          );
          if (element_tabs != null) {
            RouteSpec.fromWire(
              element_tabs,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_tabs.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_tabs),
              ),
            );
          }
        }
        _tabs = decoded_tabs;
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<RouteSpec>(
        targetType: 'RouteSpec',
        violations: violations,
      );
    }
    return BoundaryOk<RouteSpec>(
      RouteSpec.fromTrusted(
        className: _className!,
        path: _path!,
        pathParameters: rawMap.containsKey('pathParameters')
            ? _pathParameters!
            : _zorphyDefault_pathParameters(),
        queryParameters: rawMap.containsKey('queryParameters')
            ? _queryParameters!
            : _zorphyDefault_queryParameters(),
        guards: rawMap.containsKey('guards')
            ? _guards!
            : _zorphyDefault_guards(),
        guardImports: rawMap.containsKey('guardImports')
            ? _guardImports!
            : _zorphyDefault_guardImports(),
        argsSchema: _argsSchema,
        tabs: rawMap.containsKey('tabs') ? _tabs! : _zorphyDefault_tabs(),
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RouteSpec',
      );
    }
    final map = <String, Object?>{};
    map['className'] = this.className;
    map['path'] = this.path;
    map['pathParameters'] = this.pathParameters;
    map['queryParameters'] = this.queryParameters;
    map['guards'] = this.guards;
    map['guardImports'] = this.guardImports;
    final _argsSchema = this.argsSchema;
    if (_argsSchema != null) {
      map['argsSchema'] = _argsSchema;
    }
    map['tabs'] = this.tabs
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    return map;
  }

  static Map<String, String> _zorphyDefault_pathParameters() {
    return const {};
  }

  static Map<String, String> _zorphyDefault_queryParameters() {
    return const {};
  }

  static List<String> _zorphyDefault_guards() {
    return const [];
  }

  static Map<String, String> _zorphyDefault_guardImports() {
    return const {};
  }

  static List<RouteSpec> _zorphyDefault_tabs() {
    return const [];
  }

  static ZorphyBoundaryResult<RouteSpec> fromJson(Map<String, dynamic> json) {
    return RouteSpec.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RouteSpec].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RouteSpec, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      classNamePointer => ZorphyLens<RouteSpec, Object?>(
        path: classNamePointer,
        get: (root) => root.className,
        set: (root, value) => root.copyWith(className: value as String),
      ),
      pathPointer => ZorphyLens<RouteSpec, Object?>(
        path: pathPointer,
        get: (root) => root.path,
        set: (root, value) => root.copyWith(path: value as String),
      ),
      pathParametersPointer => ZorphyLens<RouteSpec, Object?>(
        path: pathParametersPointer,
        get: (root) => root.pathParameters,
        set: (root, value) =>
            root.copyWith(pathParameters: value as Map<String, String>),
      ),
      queryParametersPointer => ZorphyLens<RouteSpec, Object?>(
        path: queryParametersPointer,
        get: (root) => root.queryParameters,
        set: (root, value) =>
            root.copyWith(queryParameters: value as Map<String, String>),
      ),
      guardsPointer => ZorphyLens<RouteSpec, Object?>(
        path: guardsPointer,
        get: (root) => root.guards,
        set: (root, value) => root.copyWith(guards: value as List<String>),
      ),
      guardImportsPointer => ZorphyLens<RouteSpec, Object?>(
        path: guardImportsPointer,
        get: (root) => root.guardImports,
        set: (root, value) =>
            root.copyWith(guardImports: value as Map<String, String>),
      ),
      argsSchemaPointer => ZorphyLens<RouteSpec, Object?>(
        path: argsSchemaPointer,
        get: (root) => root.argsSchema,
        set: (root, value) => root.copyWith(argsSchema: value as String?),
      ),
      tabsPointer => ZorphyLens<RouteSpec, Object?>(
        path: tabsPointer,
        get: (root) => root.tabs,
        set: (root, value) => root.copyWith(tabs: value as List<RouteSpec>),
      ),
      _ => null,
    };
  }
}

abstract interface class RouteSpecCopyWith {
  RouteSpec call({
    String? className,
    String? path,
    Map<String, String>? pathParameters,
    Map<String, String>? queryParameters,
    List<String>? guards,
    Map<String, String>? guardImports,
    Object? argsSchema = _sentinel,
    List<RouteSpec>? tabs,
  });
}

final class _RouteSpecCopyWith implements RouteSpecCopyWith {
  const _RouteSpecCopyWith(this._value);

  final RouteSpec _value;

  @override
  RouteSpec call({
    Object? className,
    Object? path,
    Object? pathParameters,
    Object? queryParameters,
    Object? guards,
    Object? guardImports,
    Object? argsSchema = _sentinel,
    Object? tabs,
  }) {
    _value;
    return RouteSpec.fromTrusted(
      className: className == null ? _value.className : className as String,
      path: path == null ? _value.path : path as String,
      pathParameters: pathParameters == null
          ? _value.pathParameters
          : pathParameters as Map<String, String>,
      queryParameters: queryParameters == null
          ? _value.queryParameters
          : queryParameters as Map<String, String>,
      guards: guards == null ? _value.guards : guards as List<String>,
      guardImports: guardImports == null
          ? _value.guardImports
          : guardImports as Map<String, String>,
      argsSchema: _zorphyCopyWithIdentical(argsSchema, _sentinel)
          ? _value.argsSchema
          : argsSchema as String?,
      tabs: tabs == null ? _value.tabs : tabs as List<RouteSpec>,
    );
  }
}

class RouteSpecMockData {
  RouteSpecMockData._();

  static RouteSpec single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'RouteSpecMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RouteSpec.fromTrusted(
      className: 'classname-${seed}',
      path: 'path-${seed}',
      pathParameters: {'pathparameters-${seed}': 'pathparameters-${seed}'},
      queryParameters: {'queryparameters-${seed}': 'queryparameters-${seed}'},
      guards: ['guards-${seed}'],
      guardImports: {'guardimports-${seed}': 'guardimports-${seed}'},
      argsSchema: 'argsschema-${seed}',
      tabs: [?RouteSpecMockData.maybeSingle(seed: seed, depth: depth + 1)],
    );
  }

  static RouteSpec? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RouteSpec> list({int count = 10}) {
    return List<RouteSpec>.generate(count, (index) => single(seed: index));
  }
}

class RouteSpecWireFixtures {
  RouteSpecWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RouteSpecMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('className'));
    maps.add(Map<String, Object?>.of(base)..['className'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('path'));
    maps.add(Map<String, Object?>.of(base)..['path'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['pathParameters'] = 'not-a-map');
    maps.add(Map<String, Object?>.of(base)..['queryParameters'] = 'not-a-map');
    maps.add(Map<String, Object?>.of(base)..['guards'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['guardImports'] = 'not-a-map');
    maps.add(Map<String, Object?>.of(base)..['argsSchema'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['tabs'] = 'not-a-list');
    return maps;
  }
}

final class RouterSpec implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const RouterSpec({
    required this.functionName,
    this.routes = const [],
    this.notFoundRoute = 'NotFoundRoute',
  });

  RouterSpec.fromTrusted({
    required this.functionName,
    List<RouteSpec> routes = const [],
    this.notFoundRoute = 'NotFoundRoute',
  }) : routes = List<RouteSpec>.unmodifiable(routes);

  final String functionName;

  final List<RouteSpec> routes;

  final String notFoundRoute;

  static const RouterSpecLenses lenses = RouterSpecLenses();

  static const ZorphyValueDescriptor<RouterSpec> descriptor =
      _RouterSpecDescriptor._();

  static const String functionNamePointer = '/functionName';

  static const String routesPointer = '/routes';

  static const String notFoundRoutePointer = '/notFoundRoute';

  RouterSpecCopyWith get copyWith => _RouterSpecCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RouterSpec &&
        this.functionName == other.functionName &&
        ZorphyCollections.equals(this.routes, other.routes) &&
        this.notFoundRoute == other.notFoundRoute;
  }

  @override
  int get hashCode => Object.hashAll([
    functionName,
    ZorphyCollections.hash(routes),
    notFoundRoute,
  ]);

  @override
  String toString() =>
      'RouterSpec(functionName: ${functionName}, routes: ${routes}, notFoundRoute: ${notFoundRoute})';

  static ZorphyBoundaryResult<RouterSpec> fromWire(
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
      return BoundaryErr<RouterSpec>(
        targetType: 'RouterSpec',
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
          'functionName',
          'routes',
          'notFoundRoute',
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
    final Object? raw_functionName = rawMap['functionName'];
    final String? _functionName = _boundaryAs<String>(
      raw_functionName,
      functionNamePointer,
      violations,
    );
    final Object? raw_routes = rawMap['routes'];
    List<RouteSpec>? _routes;
    if (rawMap.containsKey('routes')) {
      final list_routes = _boundaryList(raw_routes, routesPointer, violations);
      if (list_routes != null) {
        final decoded_routes = <RouteSpec>[];
        for (var i = 0; i < list_routes.length; i++) {
          final path_routes = routesPointer + '[$i]';
          final element_routes = _boundaryObject(
            list_routes[i],
            path_routes,
            violations,
          );
          if (element_routes != null) {
            RouteSpec.fromWire(
              element_routes,
              mode: mode,
              depth: depth + 1,
              maxDepth: maxDepth,
            ).fold(
              (value) => decoded_routes.add(value),
              (error) => violations.addAll(
                _boundaryPrefix(error.violations, path_routes),
              ),
            );
          }
        }
        _routes = decoded_routes;
      }
    }
    final Object? raw_notFoundRoute = rawMap['notFoundRoute'];
    String? _notFoundRoute;
    if (rawMap.containsKey('notFoundRoute')) {
      _notFoundRoute = _boundaryAs<String>(
        raw_notFoundRoute,
        notFoundRoutePointer,
        violations,
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<RouterSpec>(
        targetType: 'RouterSpec',
        violations: violations,
      );
    }
    return BoundaryOk<RouterSpec>(
      RouterSpec.fromTrusted(
        functionName: _functionName!,
        routes: rawMap.containsKey('routes')
            ? _routes!
            : _zorphyDefault_routes(),
        notFoundRoute: rawMap.containsKey('notFoundRoute')
            ? _notFoundRoute!
            : _zorphyDefault_notFoundRoute(),
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RouterSpec',
      );
    }
    final map = <String, Object?>{};
    map['functionName'] = this.functionName;
    map['routes'] = this.routes
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['notFoundRoute'] = this.notFoundRoute;
    return map;
  }

  static List<RouteSpec> _zorphyDefault_routes() {
    return const [];
  }

  static String _zorphyDefault_notFoundRoute() {
    return 'NotFoundRoute';
  }

  static ZorphyBoundaryResult<RouterSpec> fromJson(Map<String, dynamic> json) {
    return RouterSpec.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RouterSpec].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RouterSpec, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      functionNamePointer => ZorphyLens<RouterSpec, Object?>(
        path: functionNamePointer,
        get: (root) => root.functionName,
        set: (root, value) => root.copyWith(functionName: value as String),
      ),
      routesPointer => ZorphyLens<RouterSpec, Object?>(
        path: routesPointer,
        get: (root) => root.routes,
        set: (root, value) => root.copyWith(routes: value as List<RouteSpec>),
      ),
      notFoundRoutePointer => ZorphyLens<RouterSpec, Object?>(
        path: notFoundRoutePointer,
        get: (root) => root.notFoundRoute,
        set: (root, value) => root.copyWith(notFoundRoute: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class RouterSpecCopyWith {
  RouterSpec call({
    String? functionName,
    List<RouteSpec>? routes,
    String? notFoundRoute,
  });
}

final class _RouterSpecCopyWith implements RouterSpecCopyWith {
  const _RouterSpecCopyWith(this._value);

  final RouterSpec _value;

  @override
  RouterSpec call({
    Object? functionName,
    Object? routes,
    Object? notFoundRoute,
  }) {
    _value;
    return RouterSpec.fromTrusted(
      functionName: functionName == null
          ? _value.functionName
          : functionName as String,
      routes: routes == null ? _value.routes : routes as List<RouteSpec>,
      notFoundRoute: notFoundRoute == null
          ? _value.notFoundRoute
          : notFoundRoute as String,
    );
  }
}

class RouterSpecMockData {
  RouterSpecMockData._();

  static RouterSpec single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'RouterSpecMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RouterSpec.fromTrusted(
      functionName: 'functionname-${seed}',
      routes: [?RouteSpecMockData.maybeSingle(seed: seed, depth: depth + 1)],
      notFoundRoute: 'notfoundroute-${seed}',
    );
  }

  static RouterSpec? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RouterSpec> list({int count = 10}) {
    return List<RouterSpec>.generate(count, (index) => single(seed: index));
  }
}

class RouterSpecWireFixtures {
  RouterSpecWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RouterSpecMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('functionName'));
    maps.add(Map<String, Object?>.of(base)..['functionName'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['routes'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..['notFoundRoute'] = 12345);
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

/// Typed lenses over [RouteSpec] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RouteSpec.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RouteSpecLenses {
  const RouteSpecLenses();

  ZorphyLens<RouteSpec, String> get className =>
      const ZorphyLens<RouteSpec, String>(
        path: RouteSpec.classNamePointer,
        get: _getClassName,
        set: _setClassName,
      );

  static String _getClassName(RouteSpec root) => root.className;

  static RouteSpec _setClassName(RouteSpec root, String value) =>
      root.copyWith(className: value);

  ZorphyLens<RouteSpec, String> get path => const ZorphyLens<RouteSpec, String>(
    path: RouteSpec.pathPointer,
    get: _getPath,
    set: _setPath,
  );

  static String _getPath(RouteSpec root) => root.path;

  static RouteSpec _setPath(RouteSpec root, String value) =>
      root.copyWith(path: value);

  ZorphyLens<RouteSpec, Map<String, String>> get pathParameters =>
      const ZorphyLens<RouteSpec, Map<String, String>>(
        path: RouteSpec.pathParametersPointer,
        get: _getPathParameters,
        set: _setPathParameters,
      );

  static Map<String, String> _getPathParameters(RouteSpec root) =>
      root.pathParameters;

  static RouteSpec _setPathParameters(
    RouteSpec root,
    Map<String, String> value,
  ) => root.copyWith(pathParameters: value);

  ZorphyLens<RouteSpec, Map<String, String>> get queryParameters =>
      const ZorphyLens<RouteSpec, Map<String, String>>(
        path: RouteSpec.queryParametersPointer,
        get: _getQueryParameters,
        set: _setQueryParameters,
      );

  static Map<String, String> _getQueryParameters(RouteSpec root) =>
      root.queryParameters;

  static RouteSpec _setQueryParameters(
    RouteSpec root,
    Map<String, String> value,
  ) => root.copyWith(queryParameters: value);

  ZorphyLens<RouteSpec, List<String>> get guards =>
      const ZorphyLens<RouteSpec, List<String>>(
        path: RouteSpec.guardsPointer,
        get: _getGuards,
        set: _setGuards,
      );

  static List<String> _getGuards(RouteSpec root) => root.guards;

  static RouteSpec _setGuards(RouteSpec root, List<String> value) =>
      root.copyWith(guards: value);

  ZorphyLens<RouteSpec, Map<String, String>> get guardImports =>
      const ZorphyLens<RouteSpec, Map<String, String>>(
        path: RouteSpec.guardImportsPointer,
        get: _getGuardImports,
        set: _setGuardImports,
      );

  static Map<String, String> _getGuardImports(RouteSpec root) =>
      root.guardImports;

  static RouteSpec _setGuardImports(
    RouteSpec root,
    Map<String, String> value,
  ) => root.copyWith(guardImports: value);

  ZorphyLens<RouteSpec, String?> get argsSchema =>
      const ZorphyLens<RouteSpec, String?>(
        path: RouteSpec.argsSchemaPointer,
        get: _getArgsSchema,
        set: _setArgsSchema,
      );

  static String? _getArgsSchema(RouteSpec root) => root.argsSchema;

  static RouteSpec _setArgsSchema(RouteSpec root, String? value) =>
      root.copyWith(argsSchema: value);

  ZorphyLens<RouteSpec, List<RouteSpec>> get tabs =>
      const ZorphyLens<RouteSpec, List<RouteSpec>>(
        path: RouteSpec.tabsPointer,
        get: _getTabs,
        set: _setTabs,
      );

  static List<RouteSpec> _getTabs(RouteSpec root) => root.tabs;

  static RouteSpec _setTabs(RouteSpec root, List<RouteSpec> value) =>
      root.copyWith(tabs: value);
}

/// Typed lenses over [RouterSpec] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RouterSpec.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RouterSpecLenses {
  const RouterSpecLenses();

  ZorphyLens<RouterSpec, String> get functionName =>
      const ZorphyLens<RouterSpec, String>(
        path: RouterSpec.functionNamePointer,
        get: _getFunctionName,
        set: _setFunctionName,
      );

  static String _getFunctionName(RouterSpec root) => root.functionName;

  static RouterSpec _setFunctionName(RouterSpec root, String value) =>
      root.copyWith(functionName: value);

  ZorphyLens<RouterSpec, List<RouteSpec>> get routes =>
      const ZorphyLens<RouterSpec, List<RouteSpec>>(
        path: RouterSpec.routesPointer,
        get: _getRoutes,
        set: _setRoutes,
      );

  static List<RouteSpec> _getRoutes(RouterSpec root) => root.routes;

  static RouterSpec _setRoutes(RouterSpec root, List<RouteSpec> value) =>
      root.copyWith(routes: value);

  ZorphyLens<RouterSpec, String> get notFoundRoute =>
      const ZorphyLens<RouterSpec, String>(
        path: RouterSpec.notFoundRoutePointer,
        get: _getNotFoundRoute,
        set: _setNotFoundRoute,
      );

  static String _getNotFoundRoute(RouterSpec root) => root.notFoundRoute;

  static RouterSpec _setNotFoundRoute(RouterSpec root, String value) =>
      root.copyWith(notFoundRoute: value);
}

/// Typed field descriptors over [RouteSpec] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RouteSpecFields.all`.
abstract final class RouteSpecFields {
  static const ZorphyField<RouteSpec, String> className =
      ZorphyField<RouteSpec, String>(
        name: 'className',
        jsonKey: 'className',
        pointer: RouteSpec.classNamePointer,
        get: _getClassName,
        set: _setClassName,
      );

  static const ZorphyField<RouteSpec, String> path =
      ZorphyField<RouteSpec, String>(
        name: 'path',
        jsonKey: 'path',
        pointer: RouteSpec.pathPointer,
        get: _getPath,
        set: _setPath,
      );

  static const ZorphyField<RouteSpec, Map<String, String>> pathParameters =
      ZorphyField<RouteSpec, Map<String, String>>(
        name: 'pathParameters',
        jsonKey: 'pathParameters',
        pointer: RouteSpec.pathParametersPointer,
        get: _getPathParameters,
        set: _setPathParameters,
      );

  static const ZorphyField<RouteSpec, Map<String, String>> queryParameters =
      ZorphyField<RouteSpec, Map<String, String>>(
        name: 'queryParameters',
        jsonKey: 'queryParameters',
        pointer: RouteSpec.queryParametersPointer,
        get: _getQueryParameters,
        set: _setQueryParameters,
      );

  static const ZorphyField<RouteSpec, List<String>> guards =
      ZorphyField<RouteSpec, List<String>>(
        name: 'guards',
        jsonKey: 'guards',
        pointer: RouteSpec.guardsPointer,
        get: _getGuards,
        set: _setGuards,
      );

  static const ZorphyField<RouteSpec, Map<String, String>> guardImports =
      ZorphyField<RouteSpec, Map<String, String>>(
        name: 'guardImports',
        jsonKey: 'guardImports',
        pointer: RouteSpec.guardImportsPointer,
        get: _getGuardImports,
        set: _setGuardImports,
      );

  static const ZorphyField<RouteSpec, String?> argsSchema =
      ZorphyField<RouteSpec, String?>(
        name: 'argsSchema',
        jsonKey: 'argsSchema',
        pointer: RouteSpec.argsSchemaPointer,
        get: _getArgsSchema,
        set: _setArgsSchema,
      );

  static const ZorphyField<RouteSpec, List<RouteSpec>> tabs =
      ZorphyField<RouteSpec, List<RouteSpec>>(
        name: 'tabs',
        jsonKey: 'tabs',
        pointer: RouteSpec.tabsPointer,
        get: _getTabs,
        set: _setTabs,
      );

  static final List<ZorphyField<RouteSpec, Object?>> all = List.unmodifiable([
    className.asObject,
    path.asObject,
    pathParameters.asObject,
    queryParameters.asObject,
    guards.asObject,
    guardImports.asObject,
    argsSchema.asObject,
    tabs.asObject,
  ]);

  static String _getClassName(RouteSpec root) => root.className;

  static RouteSpec _setClassName(RouteSpec root, String value) =>
      root.copyWith(className: value);

  static String _getPath(RouteSpec root) => root.path;

  static RouteSpec _setPath(RouteSpec root, String value) =>
      root.copyWith(path: value);

  static Map<String, String> _getPathParameters(RouteSpec root) =>
      root.pathParameters;

  static RouteSpec _setPathParameters(
    RouteSpec root,
    Map<String, String> value,
  ) => root.copyWith(pathParameters: value);

  static Map<String, String> _getQueryParameters(RouteSpec root) =>
      root.queryParameters;

  static RouteSpec _setQueryParameters(
    RouteSpec root,
    Map<String, String> value,
  ) => root.copyWith(queryParameters: value);

  static List<String> _getGuards(RouteSpec root) => root.guards;

  static RouteSpec _setGuards(RouteSpec root, List<String> value) =>
      root.copyWith(guards: value);

  static Map<String, String> _getGuardImports(RouteSpec root) =>
      root.guardImports;

  static RouteSpec _setGuardImports(
    RouteSpec root,
    Map<String, String> value,
  ) => root.copyWith(guardImports: value);

  static String? _getArgsSchema(RouteSpec root) => root.argsSchema;

  static RouteSpec _setArgsSchema(RouteSpec root, String? value) =>
      root.copyWith(argsSchema: value);

  static List<RouteSpec> _getTabs(RouteSpec root) => root.tabs;

  static RouteSpec _setTabs(RouteSpec root, List<RouteSpec> value) =>
      root.copyWith(tabs: value);
}

/// Typed field descriptors over [RouterSpec] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RouterSpecFields.all`.
abstract final class RouterSpecFields {
  static const ZorphyField<RouterSpec, String> functionName =
      ZorphyField<RouterSpec, String>(
        name: 'functionName',
        jsonKey: 'functionName',
        pointer: RouterSpec.functionNamePointer,
        get: _getFunctionName,
        set: _setFunctionName,
      );

  static const ZorphyField<RouterSpec, List<RouteSpec>> routes =
      ZorphyField<RouterSpec, List<RouteSpec>>(
        name: 'routes',
        jsonKey: 'routes',
        pointer: RouterSpec.routesPointer,
        get: _getRoutes,
        set: _setRoutes,
      );

  static const ZorphyField<RouterSpec, String> notFoundRoute =
      ZorphyField<RouterSpec, String>(
        name: 'notFoundRoute',
        jsonKey: 'notFoundRoute',
        pointer: RouterSpec.notFoundRoutePointer,
        get: _getNotFoundRoute,
        set: _setNotFoundRoute,
      );

  static final List<ZorphyField<RouterSpec, Object?>> all = List.unmodifiable([
    functionName.asObject,
    routes.asObject,
    notFoundRoute.asObject,
  ]);

  static String _getFunctionName(RouterSpec root) => root.functionName;

  static RouterSpec _setFunctionName(RouterSpec root, String value) =>
      root.copyWith(functionName: value);

  static List<RouteSpec> _getRoutes(RouterSpec root) => root.routes;

  static RouterSpec _setRoutes(RouterSpec root, List<RouteSpec> value) =>
      root.copyWith(routes: value);

  static String _getNotFoundRoute(RouterSpec root) => root.notFoundRoute;

  static RouterSpec _setNotFoundRoute(RouterSpec root, String value) =>
      root.copyWith(notFoundRoute: value);
}

/// The reflection-free value descriptor for [RouteSpec] (arrrrny/zorphy#1167).
final class _RouteSpecDescriptor implements ZorphyValueDescriptor<RouteSpec> {
  const _RouteSpecDescriptor._();

  static final List<ZorphyDescriptorField<RouteSpec, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<RouteSpec, Object?>(
      'className',
      (entity) => entity.className,
      (entity, value) => entity.copyWith(className: value as String),
    )),
    (ZorphyDescriptorField<RouteSpec, Object?>(
      'path',
      (entity) => entity.path,
      (entity, value) => entity.copyWith(path: value as String),
    )),
    (ZorphyDescriptorField<RouteSpec, Object?>(
      'pathParameters',
      (entity) => entity.pathParameters,
      (entity, value) =>
          entity.copyWith(pathParameters: value as Map<String, String>),
    )),
    (ZorphyDescriptorField<RouteSpec, Object?>(
      'queryParameters',
      (entity) => entity.queryParameters,
      (entity, value) =>
          entity.copyWith(queryParameters: value as Map<String, String>),
    )),
    (ZorphyDescriptorField<RouteSpec, Object?>(
      'guards',
      (entity) => entity.guards,
      (entity, value) => entity.copyWith(guards: value as List<String>),
    )),
    (ZorphyDescriptorField<RouteSpec, Object?>(
      'guardImports',
      (entity) => entity.guardImports,
      (entity, value) =>
          entity.copyWith(guardImports: value as Map<String, String>),
    )),
    (ZorphyDescriptorField<RouteSpec, Object?>(
      'argsSchema',
      (entity) => entity.argsSchema,
      (entity, value) => entity.copyWith(argsSchema: value as String?),
    )),
    (ZorphyDescriptorField<RouteSpec, Object?>(
      'tabs',
      (entity) => entity.tabs,
      (entity, value) => entity.copyWith(tabs: value as List<RouteSpec>),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RouteSpec.classNamePointer,
    RouteSpec.pathPointer,
    RouteSpec.pathParametersPointer,
    RouteSpec.queryParametersPointer,
    RouteSpec.guardsPointer,
    RouteSpec.guardImportsPointer,
    RouteSpec.argsSchemaPointer,
    RouteSpec.tabsPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RouteSpec.classNamePointer,
    RouteSpec.pathPointer,
    RouteSpec.pathParametersPointer,
    RouteSpec.queryParametersPointer,
    RouteSpec.guardsPointer,
    RouteSpec.guardImportsPointer,
    RouteSpec.argsSchemaPointer,
    RouteSpec.tabsPointer,
  ];

  String get typeName {
    return 'RouteSpec';
  }

  List<ZorphyDescriptorField<RouteSpec, Object?>> get fields {
    return [
      ZorphyDescriptorField<RouteSpec, Object?>(
        'className',
        (entity) => entity.className,
        (entity, value) => entity.copyWith(className: value as String),
      ),
      ZorphyDescriptorField<RouteSpec, Object?>(
        'path',
        (entity) => entity.path,
        (entity, value) => entity.copyWith(path: value as String),
      ),
      ZorphyDescriptorField<RouteSpec, Object?>(
        'pathParameters',
        (entity) => entity.pathParameters,
        (entity, value) =>
            entity.copyWith(pathParameters: value as Map<String, String>),
      ),
      ZorphyDescriptorField<RouteSpec, Object?>(
        'queryParameters',
        (entity) => entity.queryParameters,
        (entity, value) =>
            entity.copyWith(queryParameters: value as Map<String, String>),
      ),
      ZorphyDescriptorField<RouteSpec, Object?>(
        'guards',
        (entity) => entity.guards,
        (entity, value) => entity.copyWith(guards: value as List<String>),
      ),
      ZorphyDescriptorField<RouteSpec, Object?>(
        'guardImports',
        (entity) => entity.guardImports,
        (entity, value) =>
            entity.copyWith(guardImports: value as Map<String, String>),
      ),
      ZorphyDescriptorField<RouteSpec, Object?>(
        'argsSchema',
        (entity) => entity.argsSchema,
        (entity, value) => entity.copyWith(argsSchema: value as String?),
      ),
      ZorphyDescriptorField<RouteSpec, Object?>(
        'tabs',
        (entity) => entity.tabs,
        (entity, value) => entity.copyWith(tabs: value as List<RouteSpec>),
      ),
    ];
  }

  Map<String, Object?> toWire(RouteSpec entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RouteSpec> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RouteSpec.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RouteSpec, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RouteSpec, Object?>? _descriptorByPointer(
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

/// The reflection-free value descriptor for [RouterSpec] (arrrrny/zorphy#1167).
final class _RouterSpecDescriptor implements ZorphyValueDescriptor<RouterSpec> {
  const _RouterSpecDescriptor._();

  static final List<ZorphyDescriptorField<RouterSpec, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<RouterSpec, Object?>(
      'functionName',
      (entity) => entity.functionName,
      (entity, value) => entity.copyWith(functionName: value as String),
    )),
    (ZorphyDescriptorField<RouterSpec, Object?>(
      'routes',
      (entity) => entity.routes,
      (entity, value) => entity.copyWith(routes: value as List<RouteSpec>),
    )),
    (ZorphyDescriptorField<RouterSpec, Object?>(
      'notFoundRoute',
      (entity) => entity.notFoundRoute,
      (entity, value) => entity.copyWith(notFoundRoute: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    RouterSpec.functionNamePointer,
    RouterSpec.routesPointer,
    RouterSpec.notFoundRoutePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    RouterSpec.functionNamePointer,
    RouterSpec.routesPointer,
    RouterSpec.notFoundRoutePointer,
  ];

  String get typeName {
    return 'RouterSpec';
  }

  List<ZorphyDescriptorField<RouterSpec, Object?>> get fields {
    return [
      ZorphyDescriptorField<RouterSpec, Object?>(
        'functionName',
        (entity) => entity.functionName,
        (entity, value) => entity.copyWith(functionName: value as String),
      ),
      ZorphyDescriptorField<RouterSpec, Object?>(
        'routes',
        (entity) => entity.routes,
        (entity, value) => entity.copyWith(routes: value as List<RouteSpec>),
      ),
      ZorphyDescriptorField<RouterSpec, Object?>(
        'notFoundRoute',
        (entity) => entity.notFoundRoute,
        (entity, value) => entity.copyWith(notFoundRoute: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(RouterSpec entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<RouterSpec> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return RouterSpec.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<RouterSpec, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<RouterSpec, Object?>? _descriptorByPointer(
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
