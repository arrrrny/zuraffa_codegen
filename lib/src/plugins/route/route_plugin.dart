/// Typed route emission: `@ZfaRoute` definitions, `RouteParams` classes and a
/// `GoRouter` configuration (ZCG-006 / issue #40).
///
/// The v8 route contract is typed end to end, so a path parameter reaches the
/// view as its declared Dart type, never as a raw `String`:
///
///  * `<View>RouteParams extends ZfaRouteParams` — one typed field per path /
///    query parameter plus a `fromState` factory that reads them off the
///    `ZfaRouteState` a guard already receives (the kernel's route contract,
///    `zuraffa_core`);
///  * a `@ZfaRoute`-annotated definition carrying the path and its guard list;
///  * one `GoRouter` factory whose `routes` list registers every typed route
///    behind a single `redirect` that consults the guards.
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/builder/factories/route_factory.dart';
import '../../core/builder/patterns/vpc_patterns.dart';
import '../../core/builder/shared/naming.dart';
import '../../core/builder/shared/spec_library.dart';
import '../../core/generation/generation_context.dart';
import '../../core/plugin_system/capability.dart';
import '../../core/plugin_system/plugin_interface.dart';
import '../../core/transaction/file_operation.dart';

/// Emits the typed route surface for one application.
class RoutePlugin extends ZuraffaCodegenPlugin {
  /// Creates a route plugin, optionally bound to one [route].
  ///
  /// Without a route it is the registry's catalog-only entry and [plan] emits
  /// nothing. [feature] names the directory the artifacts are colocated in;
  /// it defaults to the snake-case route class name.
  RoutePlugin({this.route, this.feature});

  /// The route [plan] emits the typed surface for.
  final RouteSpec? route;

  /// The feature directory stem, e.g. `pool_task`.
  final String? feature;

  @override
  String get id => 'route';

  @override
  String get name => 'Route plugin (typed @ZfaRoute, RouteParams, GoRouter)';

  /// The `route` capability, distinct from `ui`: a route is a navigation edge,
  /// not a widget, so a feature may ship views without a route (or a route
  /// table with no feature views of its own).
  @override
  Set<Capability> get provides => const {Capability.route};

  @override
  Set<Capability> get dependsOn => const {Capability.state};

  @override
  Future<GenerationPlan> plan(GenerationContext context) async {
    final target = route;
    if (target == null) return const GenerationPlan();
    final stem = feature ?? snakeCase(target.className);
    final directory = 'lib/src/routes/$stem';
    return GenerationPlan(
      operations: [
        FileOperation.create(
          path: '$directory/${stem}_route_params.zfa.dart',
          content: emitRouteParams(target),
        ),
        FileOperation.create(
          path: '$directory/${stem}_route.zfa.dart',
          content: emitRoute(target),
        ),
        FileOperation.create(
          path: '$directory/${stem}_route_args.zfa.dart',
          content: emitRouteArgs(target, stem: stem),
        ),
        if (target.isTabShell)
          FileOperation.create(
            path: '$directory/${stem}_tab_shell.zfa.dart',
            content: emitTabShell(target),
          ),
      ],
    );
  }

  /// The `<View>RouteParams extends ZfaRouteParams` class: one typed field per
  /// declared parameter, plus the `fromState` factory that reads them off a
  /// `ZfaRouteState`.
  Class routeParamsClass(RouteSpec route) {
    final fields = <Field>[
      for (final entry in route.pathParameters.entries)
        _finalField(entry.key, refer(entry.value)),
      for (final entry in route.queryParameters.entries)
        _finalField(entry.key, refer(entry.value)),
    ];
    return Class(
      (b) => b
        ..name = route.paramsClass
        ..extend = refer('ZfaRouteParams')
        ..constructors.add(_parametersConstructor(route))
        ..constructors.add(_fromStateFactory(route))
        ..fields.addAll(fields),
    );
  }

  /// The typed `@ZfaRoute` definition for [route].
  ///
  /// One `abstract final class <View>Route` carries the path, the `ZfaRoute`
  /// value itself and a typed [routeParamsClass] accessor, so nothing in the
  /// router or the view handles an untyped parameter map.
  Class routeDefinition(RouteSpec route) {
    final definitionName = '${route.className}Route';
    return Class(
      (b) => b
        ..name = definitionName
        ..abstract = true
        ..modifier = ClassModifier.final$
        ..docs.addAll(['/// The typed `@ZfaRoute` for [${route.className}].'])
        ..fields.add(
          Field(
            (f) => f
              ..name = 'path'
              ..static = true
              ..modifier = FieldModifier.constant
              ..type = refer('String')
              ..assignment = Code(_dartString(route.path)),
          ),
        )
        ..fields.add(
          Field(
            (f) => f
              ..name = 'name'
              ..static = true
              ..modifier = FieldModifier.constant
              ..type = refer('String')
              ..assignment = Code(_dartString(_lowerCamel(route.className))),
          ),
        )
        ..fields.add(
          Field(
            (f) => f
              ..name = 'route'
              ..static = true
              ..modifier = FieldModifier.constant
              ..type = refer('ZfaRoute')
              ..assignment = refer('ZfaRoute').call([], {
                'path': refer('path'),
                'name': refer('name'),
                if (route.guards.isNotEmpty)
                  'middleware': literalList(route.guards.map(refer)),
              }).code,
          ),
        )
        ..methods.add(
          Method(
            (m) => m
              ..name = 'paramsFrom'
              ..static = true
              ..returns = refer(route.paramsClass)
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'state'
                    ..type = refer('ZfaRouteState'),
                ),
              )
              ..body = Code(
                'return ${route.paramsClass}.fromState(state: state);',
              ),
          ),
        ),
    );
  }

  /// The guard adapter: `canActivate` consults every declared guard in order
  /// and rejects the route as soon as one says no.
  ///
  /// The guards are **constructor-injected** (issue #551): the adapter holds
  /// each one as a typed field, so the router hands it the app's composition
  /// instead of the emission instantiating a guard with no dependencies of its
  /// own. Both members carry the caller's [ZfaContext], the kernel's
  /// `ZfaRouteGuard` contract.
  Class guardedActivationClass(RouteSpec route) {
    final guards = route.guards;
    final fields = [
      for (final guard in guards) (name: _guardField(guard), type: guard),
    ];
    return Class(
      (b) => b
        ..name = '${route.className}Guard'
        ..extend = refer('ZfaRouteGuard')
        ..constructors.add(
          Constructor(
            (c) => c
              ..constant = true
              ..requiredParameters.addAll([
                for (final field in fields)
                  Parameter(
                    (p) => p
                      ..name = field.name
                      ..toThis = true,
                  ),
              ]),
          ),
        )
        ..fields.addAll([
          for (final field in fields)
            Field(
              (f) => f
                ..name = field.name
                ..modifier = FieldModifier.final$
                ..type = refer(field.type),
            ),
        ])
        ..methods.add(
          Method(
            (m) => m
              ..name = 'canActivate'
              ..returns = refer('Future<bool>')
              ..modifier = MethodModifier.async
              ..requiredParameters.addAll([
                Parameter(
                  (p) => p
                    ..name = 'state'
                    ..type = refer('ZfaRouteState'),
                ),
                Parameter(
                  (p) => p
                    ..name = 'context'
                    ..type = refer('ZfaContext'),
                ),
              ])
              ..body = Code(
                [
                  for (final field in fields)
                    'if (!await ${field.name}.canActivate(state, context)) '
                        'return false;',
                  'return true;',
                ].join('\n'),
              ),
          ),
        )
        ..methods.add(
          Method(
            (m) => m
              ..name = 'onRejected'
              ..returns = refer('Future<String?>')
              ..modifier = MethodModifier.async
              ..requiredParameters.addAll([
                Parameter(
                  (p) => p
                    ..name = 'state'
                    ..type = refer('ZfaRouteState'),
                ),
                Parameter(
                  (p) => p
                    ..name = 'context'
                    ..type = refer('ZfaContext'),
                ),
              ])
              ..body = const Code("return '/';"),
          ),
        ),
    );
  }

  /// Emits only the `RouteParams` class, as a standalone compilation unit.
  String emitRouteParams(RouteSpec route) => CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..directives.add(Directive.import(SpecUrls.zuraffaCore))
        ..body.add(routeParamsClass(route)),
    ),
  );

  /// Emits only the `@ZfaRoute` definition, as a standalone compilation unit.
  String emitRoute(RouteSpec route) => CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..directives.addAll([
          Directive.import(SpecUrls.zuraffaCore),
          ..._guardLibraries(route),
        ])
        ..body.addAll([routeDefinition(route), guardedActivationClass(route)]),
    ),
  );

  /// Emits only the guard adapter, as a standalone compilation unit.
  String emitGuardedActivation(RouteSpec route) => CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..directives.addAll([
          Directive.import(SpecUrls.zuraffaCore),
          ..._guardLibraries(route),
        ])
        ..body.add(guardedActivationClass(route)),
    ),
  );

  /// The imports that make every guard type [route] references resolvable,
  /// one per distinct library URI.
  Iterable<Directive> _guardLibraries(RouteSpec route) sync* {
    final seen = <String>{};
    for (final guard in route.guards) {
      final uri = route.guardImports[guard];
      if (uri != null && seen.add(uri)) yield Directive.import(uri);
    }
  }

  /// Emits the `GoRouter` factory registering every route in [spec].
  String emitRouter(RouterSpec spec) => CodeBuilderFactory.emit(
    RouteFactory().routerLibrary(
      functionName: spec.functionName,
      routeSpecs: spec.routes,
      notFoundRoute: spec.notFoundRoute,
    ),
  );

  /// Emits the `@ZorphyValue` route-args schema for [route] (ZCG-006).
  ///
  /// The schema carries one typed field per path / query parameter and a
  /// `fromState` factory that decodes the deep-link arguments through the
  /// schema's own `fromWire` — so a malformed deep-link surfaces as a
  /// `BoundaryViolationFailure` the router turns into a `NotFoundRoute`
  /// redirect, never a view built from bad args.
  Class routeArgsClass(RouteSpec route) {
    final fields = <Field>[
      for (final entry in route.pathParameters.entries)
        _finalField(entry.key, refer(entry.value)),
      for (final entry in route.queryParameters.entries)
        _finalField(entry.key, refer(entry.value)),
    ];
    return Class(
      (b) => b
        ..name = route.argsSchemaClass
        ..abstract = true
        ..annotations.add(
          refer('ZorphyValue', SpecUrls.zorphyAnnotation).call([]),
        )
        ..constructors.add(_parametersConstructor(route))
        ..constructors.add(_argsFromStateFactory(route))
        ..fields.addAll(fields),
    );
  }

  /// Emits only the `@ZorphyValue` route-args schema, as a standalone unit.
  ///
  /// [stem] is the file stem the plan writes beside it
  /// (`<stem>_route_args.zfa.dart`). Zorphy names its colocated output by
  /// replacing only the final extension, so the generated part is
  /// `<stem>_route_args.zfa.zorphy.dart` and the `part` directive names it
  /// exactly. It defaults to the snake-case route class name, which is the
  /// plan's stem when no feature overrides it.
  String emitRouteArgs(RouteSpec route, {String? stem}) {
    final file = stem ?? snakeCase(route.className);
    return CodeBuilderFactory.emit(
      Library(
        (b) => b
          ..directives.addAll([
            Directive.import(SpecUrls.zuraffaCore),
            Directive.import(SpecUrls.zorphyAnnotation),
            // The schema is a `@ZorphyValue` root: its concrete class is
            // generated into the colocated part.
            Directive.part('${file}_route_args.zfa.zorphy.dart'),
          ])
          ..body.add(routeArgsClass(route)),
      ),
    );
  }

  /// Emits the stateful tab shell for a route that declares [route.tabs]
  /// (ZCG-006).
  ///
  /// `StatefulShellRoute.indexedStack` owns the per-branch navigators and keeps
  /// each tab alive across switches, so the shell no longer builds a manual
  /// [IndexedStack] over freshly constructed tab views (which rebuilt every tab
  /// from scratch and referenced a `ZfaTabShell` base the facade never
  /// declared). This widget is the app's seam over the
  /// [StatefulNavigationShell] the router hands it: it can style, scaffold or
  /// wrap it, and the default returns it unchanged.
  Class tabShellClass(RouteSpec route) => Class(
    (b) => b
      ..name = route.tabShellClass
      ..extend = refer('StatelessWidget')
      ..docs.addAll([
        '/// The stateful shell for ${route.className}\'s tabs (ZCG-006).',
        '///',
        '/// The router mounts this through',
        '/// `StatefulShellRoute.indexedStack`, which keeps every branch',
        '/// navigator alive; [navigationShell] is that mounted shell.',
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..constant = true
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'key'
                  ..named = true
                  ..toSuper = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'navigationShell'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
            ]),
        ),
      )
      ..fields.add(
        Field(
          (f) => f
            ..name = 'navigationShell'
            ..modifier = FieldModifier.final$
            ..type = refer('StatefulNavigationShell'),
        ),
      )
      ..methods.add(
        Method(
          (m) => m
            ..name = 'build'
            ..annotations.add(refer('override'))
            ..returns = refer('Widget')
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'context'
                  ..type = refer('BuildContext'),
              ),
            )
            ..body = const Code('return navigationShell;'),
        ),
      ),
  );

  /// Emits only the tab shell, as a standalone compilation unit.
  String emitTabShell(RouteSpec route) => CodeBuilderFactory.emit(
    Library(
      (b) => b
        ..directives.addAll([
          Directive.import(SpecUrls.goRouter),
          Directive.import(SpecUrls.flutterWidgets),
        ])
        ..body.add(tabShellClass(route)),
    ),
  );

  /// The shared named-parameter constructor both the `RouteParams` class and
  /// the `@ZorphyValue` args schema carry: one required named parameter per
  /// path / query parameter, each initializing its field. The two used to be
  /// byte-identical copies; they now share this one builder so they cannot
  /// drift.
  Constructor _parametersConstructor(RouteSpec route) => Constructor(
    (c) => c
      ..optionalParameters.addAll([
        for (final entry in route.pathParameters.entries)
          _named(entry.key, refer(entry.value)),
        for (final entry in route.queryParameters.entries)
          _named(entry.key, refer(entry.value)),
      ])
      ..initializers.addAll([
        for (final entry in route.pathParameters.entries)
          refer(entry.key).assign(refer(entry.key)).code,
        for (final entry in route.queryParameters.entries)
          refer(entry.key).assign(refer(entry.key)).code,
      ]),
  );

  /// The args schema's `fromState` factory: it builds the raw deep-link map
  /// from the `ZfaRouteState` and decodes it through the schema's own
  /// `fromWire`, so a malformed deep-link throws the kernel's
  /// `BoundaryViolationFailure` the router catches to redirect to the
  /// not-found route.
  Constructor _argsFromStateFactory(RouteSpec route) => Constructor(
    (c) => c
      ..name = 'fromState'
      ..factory = true
      ..optionalParameters.add(
        Parameter(
          (p) => p
            ..name = 'state'
            ..named = true
            ..required = true
            ..type = refer('ZfaRouteState'),
        ),
      )
      ..body = Code(
        'return ${route.argsSchemaClass}.fromWire(<String, Object?>{\n'
        '${[for (final entry in route.pathParameters.entries) "  '${entry.key}': state.pathParameters['${entry.key}'],", for (final entry in route.queryParameters.entries) "  '${entry.key}': state.queryParameters['${entry.key}'],"].join('\n')}\n'
        '});',
      ),
  );

  Constructor _fromStateFactory(RouteSpec route) => Constructor(
    (c) => c
      ..name = 'fromState'
      ..factory = true
      ..optionalParameters.add(
        Parameter(
          (p) => p
            ..name = 'state'
            ..named = true
            ..required = true
            ..type = refer('ZfaRouteState'),
        ),
      )
      ..body = Code(
        'return ${route.paramsClass}(\n'
        '${[for (final entry in route.pathParameters.entries) '  ${entry.key}: ${_read(entry.key, entry.value, 'pathParameters')},', for (final entry in route.queryParameters.entries) '  ${entry.key}: ${_read(entry.key, entry.value, 'queryParameters')},'].join('\n')}\n'
        ');',
      ),
  );

  /// Reads one parameter off [source] and converts it to [type].
  static String _read(String name, String type, String source) {
    final raw = "state.$source['$name']";
    return switch (type) {
      'String' => "$raw ?? ''",
      'int' => "int.tryParse($raw ?? '') ?? 0",
      'double' => "double.tryParse($raw ?? '') ?? 0",
      'bool' => "$raw == 'true'",
      _ => '${refer(type).symbol}.fromWire($raw)',
    };
  }

  static Parameter _named(String name, Reference type) => Parameter(
    (p) => p
      ..name = name
      ..named = true
      ..required = true
      ..type = type,
  );

  static Field _finalField(String name, Reference type) => Field(
    (b) => b
      ..name = name
      ..type = type
      ..modifier = FieldModifier.final$,
  );

  /// The field name a guard type is injected under (`AuthGuard` → `authGuard`).
  static String _guardField(String guard) => _lowerCamel(guard);

  static String _lowerCamel(String name) =>
      '${name[0].toLowerCase()}${name.substring(1)}';

  static String _dartString(String value) =>
      "'${value.replaceAll(r'\', r'\\').replaceAll("'", r"\'")}'";
}
