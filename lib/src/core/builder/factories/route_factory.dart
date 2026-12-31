/// The `ZfaAppRouter` library factory the route plugin emits through
/// (ZCG-006 / issue #40, unified on the kernel route contract in #551, and
/// moved off `go_router` onto the generated Navigator 2.0 engine in #769).
///
/// The factory owns the router's fixed shape — one `ZfaAppRouter` whose
/// destination table is built from the typed route definitions, plus the typed
/// composition the app supplies and the `ZfaRouterDelegate` that is both the
/// `RouterDelegate` and the kernel's `ZfaNavigationPort` — so the route plugin
/// only decides which routes are registered, never how a router is assembled.
library;

import 'package:code_builder/code_builder.dart';

import '../../errors/zfa_misuse_error.dart';
import '../shared/spec_library.dart';
import '../patterns/vpc_patterns.dart';

/// Builds the router library from a route table.
class RouteFactory {
  /// The `ZfaAppRouter` factory library for [routeSpecs].
  ///
  /// The emitted library carries two units:
  ///
  /// - `AppComposition` — the typed composition the app implements: one getter
  ///   per guard and one provider per view, so nothing the router builds is a
  ///   zero-argument constructor;
  /// - `createAppRouter(...)` — the `ZfaAppRouter`, accepting the composition,
  ///   the caller's `ZfaContext`, `observers`, `initialLocation`, `navigatorKey`,
  ///   `isReady`, `refreshListenable` and `homePath`.
  ///
  /// Each route is registered as a typed `ZfaDestination`. A route that names
  /// guards carries its own `redirect` that receives the `ZfaRouteState` and
  /// the `ZfaContext`, awaits every injected guard's `canActivate`, and falls
  /// back to its `onRejected`.
  ///
  /// A route that binds a route-args schema (ZCG-006) decodes its deep-link
  /// arguments inside the `redirect`: a `BoundaryViolationFailure` — a bad
  /// deep-link — redirects to [notFoundRoute] instead of building a view from
  /// malformed args. A route that declares nested tabs is registered as a
  /// `ZfaDestination` hosting a `ZfaTabShellNavigator`, so each tab keeps its
  /// own back stack across switches.
  Library routerLibrary({
    required String functionName,
    required List<RouteSpec> routeSpecs,
    String notFoundRoute = 'NotFoundRoute',
  }) {
    final flat = _flatten(routeSpecs);
    final guards = <String>{for (final route in flat) ...route.guards}.toList()
      ..sort();
    final providers = _providers(flat);
    _validateRouteTable(routeSpecs, guards, providers);
    final needsNotFound = flat.any(
      (route) => route.guards.isNotEmpty || route.hasParameters,
    );
    return Library(
      (b) => b
        ..directives.addAll([
          // The kernel types (`ZfaContext`, `ZfaRouteState`, `Result`, …)
          // reach the router through the zuraffa_flutter barrel, which
          // re-exports `package:zuraffa/zuraffa.dart`: importing zuraffa_core a
          // second time is an `unnecessary_import`.
          Directive.import(SpecUrls.zuraffaFlutter),
          Directive.import(SpecUrls.flutterWidgets),
        ])
        ..body.addAll([
          _compositionClass(guards, providers),
          _routerFunction(
            functionName,
            routeSpecs,
            notFoundRoute,
            needsNotFound: needsNotFound,
          ),
        ]),
    );
  }

  /// Every route in [specs], depth-first, including nested tab routes.
  static List<RouteSpec> _flatten(List<RouteSpec> specs) => [
    for (final spec in specs) ...[spec, ..._flatten(spec.tabs)],
  ];

  /// The view provider each route needs, deduplicated by member name.
  static List<RouteSpec> _providers(List<RouteSpec> flat) {
    final seen = <String>{};
    return [
      for (final route in flat)
        if (seen.add(_viewMember(route))) route,
    ];
  }

  /// The `AppComposition` member that builds [route]'s view.
  static String _viewMember(RouteSpec route) =>
      _lowerCamel(route.isTabShell ? route.tabShellClass : route.className);

  Method _routerFunction(
    String functionName,
    List<RouteSpec> routeSpecs,
    String notFoundRoute, {
    required bool needsNotFound,
  }) => Method(
    (m) => m
      ..name = functionName
      ..returns = refer('ZfaAppRouter')
      ..optionalParameters.addAll([
        Parameter(
          (p) => p
            ..name = 'composition'
            ..named = true
            ..required = true
            ..type = refer('AppComposition'),
        ),
        Parameter(
          (p) => p
            ..name = 'context'
            ..named = true
            ..required = true
            ..type = refer('ZfaContext'),
        ),
        Parameter(
          (p) => p
            ..name = 'observers'
            ..named = true
            ..type = refer('List<NavigatorObserver>')
            ..defaultTo = const Code('const <NavigatorObserver>[]'),
        ),
        Parameter(
          (p) => p
            ..name = 'initialLocation'
            ..named = true
            ..type = refer('String?'),
        ),
        Parameter(
          (p) => p
            ..name = 'navigatorKey'
            ..named = true
            ..type = refer('GlobalKey<NavigatorState>?'),
        ),
        Parameter(
          (p) => p
            ..name = 'isReady'
            ..named = true
            ..type = refer('bool Function()?'),
        ),
        Parameter(
          (p) => p
            ..name = 'refreshListenable'
            ..named = true
            ..type = refer('Listenable?'),
        ),
        Parameter(
          (p) => p
            ..name = 'homePath'
            ..named = true
            ..type = refer('String')
            ..defaultTo = const Code("'/'"),
        ),
      ])
      ..body = Code(
        'final delegate = ZfaRouterDelegate(\n'
        '  context: context,\n'
        '  observers: observers,\n'
        '  initialLocation: initialLocation,\n'
        '  navigatorKey: navigatorKey,\n'
        '  isReady: isReady,\n'
        '  refreshListenable: refreshListenable,\n'
        '  homePath: homePath,\n'
        '${needsNotFound ? '  notFoundPath: $notFoundRoute.path,\n' : ''}'
        '  destinations: <ZfaDestination>[\n'
        '${routeSpecs.map((route) => _destination(route, notFoundRoute)).join('\n')}\n'
        '  ],\n'
        ');\n'
        'return ZfaAppRouter(\n'
        '  routerDelegate: delegate,\n'
        '  routeInformationParser: const ZfaRouteInformationParser(),\n'
        '  navigationPort: delegate,\n'
        ');',
      ),
  );

  /// The typed composition the app implements and `createAppRouter` requires.
  ///
  /// One getter per distinct guard and one provider per view: the router never
  /// calls a zero-argument constructor, so every dependency a guard or view
  /// needs arrives through this one injected seam.
  Class _compositionClass(
    List<String> guards,
    List<RouteSpec> providers,
  ) => Class(
    (b) => b
      ..name = 'AppComposition'
      ..abstract = true
      ..modifier = ClassModifier.interface
      ..docs.addAll([
        '/// The app-supplied composition `createAppRouter` injects.',
        '///',
        '/// Guards and views are resolved from here, never constructed with',
        '/// no arguments, so an implementation owns their dependencies.',
      ])
      ..methods.addAll([
        for (final guard in guards)
          Method(
            (m) => m
              ..name = _lowerCamel(guard)
              ..type = MethodType.getter
              ..returns = refer(guard),
          ),
        for (final route in providers)
          if (route.isTabShell)
            Method(
              (m) => m
                ..name = _viewMember(route)
                ..returns = refer(route.tabShellClass)
                ..requiredParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'navigationShell'
                      ..type = refer('ZfaTabShellNavigator'),
                  ),
                ),
            )
          else if (route.hasParameters)
            Method(
              (m) => m
                ..name = _viewMember(route)
                ..returns = refer(route.className)
                ..requiredParameters.add(
                  Parameter(
                    (p) => p
                      ..name = 'params'
                      ..type = refer(route.paramsClass),
                  ),
                ),
            )
          else
            Method(
              (m) => m
                ..name = _viewMember(route)
                ..type = MethodType.getter
                ..returns = refer(route.className),
            ),
      ]),
  );

  /// One `ZfaDestination(...)` entry for [route] and, for a shell, its tabs.
  String _destination(
    RouteSpec route,
    String notFoundRoute, {
    String? pathOverride,
  }) {
    if (route.isTabShell) {
      final basePath = route.path == '/'
          ? ''
          : route.path.replaceFirst(RegExp(r'/+$'), '');
      final tabs = route.tabs
          .map((tab) {
            final tabPath = tab.path.startsWith('/')
                ? tab.path
                : '$basePath/${tab.path}';
            return _destinationEntry(
              tab,
              notFoundRoute,
              pathExpression: "'$tabPath'",
              type: 'ZfaTabDestination',
            );
          })
          .join('\n');
      return '    ZfaDestination(\n'
          '      name: ${route.className}Route.name,\n'
          '      path: ${route.className}Route.path,\n'
          '      tabShellBuilder: (navigationShell) =>\n'
          '          composition.${_viewMember(route)}(navigationShell),\n'
          '${_redirect(route, notFoundRoute)}'
          '      tabs: <ZfaTabDestination>[\n'
          '$tabs\n'
          '      ],\n'
          '    ),';
    }
    return _destinationEntry(
      route,
      notFoundRoute,
      pathExpression: pathOverride == null
          ? '${route.className}Route.path'
          : "'$pathOverride'",
      type: 'ZfaDestination',
    );
  }

  /// One destination entry of [type] (`ZfaDestination` or
  /// `ZfaTabDestination`).
  String _destinationEntry(
    RouteSpec route,
    String notFoundRoute, {
    required String pathExpression,
    required String type,
  }) {
    final builder = route.hasParameters
        ? 'composition.${_viewMember(route)}('
              '${route.className}Route.paramsFrom(state))'
        : 'composition.${_viewMember(route)}';
    return '    $type(\n'
        '      name: ${route.className}Route.name,\n'
        '      path: $pathExpression,\n'
        '${_redirect(route, notFoundRoute)}'
        '      builder: (state) => $builder,\n'
        '    ),';
  }

  /// The per-destination `redirect` that decodes the deep-link args (ZCG-006)
  /// and consults every guard the route names, or an empty string when the
  /// route is neither parameterised nor guarded.
  ///
  /// A parameterised route decodes its args through the bound args schema's
  /// `fromState` (the `fromWire` path) inside a `try`: a
  /// `BoundaryViolationFailure` — a bad deep-link — returns [notFoundRoute]'s
  /// path so the malformed link never reaches the view. The lenient
  /// `RouteParams.fromState` is deliberately NOT used here — it defaults a bad
  /// value (`int.tryParse(raw) ?? 0`) instead of throwing, which would make
  /// the `catch` dead.
  String _redirect(RouteSpec route, String notFoundRoute) {
    if (route.guards.isEmpty && !route.hasParameters) return '';
    final guardArgument = route.guards.isEmpty
        ? ''
        : route.guards
              .map((guard) => 'composition.${_lowerCamel(guard)}')
              .join(', ');
    final checks = <String>[
      if (route.guards.isNotEmpty)
        'final guard = ${route.className}Guard($guardArgument);\n'
            '          if (!await guard.canActivate(state, context)) {\n'
            '            return guard.onRejected(state, context);\n'
            '          }',
      if (route.hasParameters)
        'try {\n'
            '            ${route.argsSchemaClass}.fromState(state: state);\n'
            '          } on BoundaryViolationFailure catch (_) {\n'
            '            return $notFoundRoute.path;\n'
            '          }',
    ];
    return '      redirect: (state, context) async {\n'
        '${checks.map((check) => '        $check').join('\n')}\n'
        '        return null;\n'
        '      },\n';
  }

  static String _lowerCamel(String name) =>
      '${name[0].toLowerCase()}${name.substring(1)}';

  /// Rejects the route tables the emitted router cannot compile, before any
  /// emission: a tab shell nested inside another tab shell would emit a
  /// `ZfaDestination` where a `ZfaTabDestination` is expected, and a guard
  /// whose `AppComposition` member collides with a view member would emit a
  /// duplicate interface member. Both are reported as [ZfaMisuseError] with
  /// the remediation, never as uncompilable output.
  static void _validateRouteTable(
    List<RouteSpec> routes,
    List<String> guards,
    List<RouteSpec> providers,
  ) {
    _validateTabShells(routes);
    _validateCompositionMembers(guards, providers);
  }

  /// Throws when a tab shell hosts a tab shell.
  static void _validateTabShells(List<RouteSpec> routes) {
    for (final route in routes) {
      if (!route.isTabShell) continue;
      for (final tab in route.tabs) {
        if (tab.isTabShell) {
          throw ZfaMisuseError(
            'Tab shell "${tab.className}" nested inside tab shell '
            '"${route.className}": a tab shell cannot host tabs, and the '
            'emitted destination would be a ZfaDestination where a '
            'ZfaTabDestination is expected.',
            fixHint:
                'Flatten "${tab.className}" into a plain route under '
                '"${route.className}" or hoist it to the top level.',
          );
        }
      }
      _validateTabShells(route.tabs);
    }
  }

  /// Throws when a guard or route member name appears twice in the emitted
  /// `AppComposition`: guard getters and view members share one namespace.
  static void _validateCompositionMembers(
    List<String> guards,
    List<RouteSpec> providers,
  ) {
    final claimants = <String, String>{};
    void claim(String member, String claimant) {
      final previous = claimants[member];
      if (previous != null) {
        throw ZfaMisuseError(
          'AppComposition member "$member" is claimed by both $previous and '
          '$claimant: guard getters and route members share one namespace '
          'and cannot collide.',
          fixHint:
              'Rename the guard or the route so their AppComposition '
              'members differ.',
        );
      }
      claimants[member] = claimant;
    }

    for (final guard in guards) {
      claim(_lowerCamel(guard), 'guard $guard');
    }
    for (final route in providers) {
      claim(_viewMember(route), 'view of "${route.className}"');
    }
  }
}
