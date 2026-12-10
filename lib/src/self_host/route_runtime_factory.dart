/// The Layer 3 route-runtime factory (issue #239).
///
/// [RouteRuntimeFactory] emits the one module that owns the *app-facing* route
/// contract of the generated facade, `lib/src/route/route_runtime.dart`:
///
/// - [ZuraffaRouteState] — the pure-Dart state a guard receives, constructed by
///   the emitted router's `GoRouterState` adapter, so a guard never depends on
///   `go_router` (and therefore never on Flutter);
/// - [ZuraffaRouteGuard] — the base class an application's guard extends;
/// - [RouteParams] — the base class a generated `<View>RouteParams` extends.
///
/// **Why the facade owns them (issue #239).** `RoutePlugin` emits code that
/// names all three, and the pre-v8 hand-written Layer 3 carried them in
/// `lib/src/dda/plugins/route/route_annotation.dart`. The v8 facade is
/// generated, so that file never crossed the boundary: adopting any
/// `zuraffa 8.0.0-dev.13+` left the emitted route surface referencing three
/// symbols no package publishes, and the route compiles-clean gate failed with
/// `undefined_class`. The kernel is deliberately not the home — Layer 1 owns the
/// *decorator* (`ZfaRoute`) and nothing else about a route (AGENTS.md rule 1),
/// and `zuraffa_core` publishes no route state, guard or params type. Settling
/// them here keeps one owner for the contract the generator emits and keeps
/// every consumer resolving them through `package:zuraffa` alone.
///
/// Emission is 100% `package:code_builder` (zero `StringBuffer`) and
/// byte-deterministic; the module imports nothing, so it adds no dependency to
/// the emitted pubspec.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';

/// The deterministic Layer 3 route-runtime factory (issue #239).
final class RouteRuntimeFactory {
  /// Creates a route-runtime factory.
  const RouteRuntimeFactory();

  /// The facade-relative path of the one module this factory emits.
  static const String modulePath = 'lib/src/route/route_runtime.dart';

  /// Plans the route-runtime module of the `package:zuraffa` facade.
  List<FileOperation> emit({required String coreVersion}) => [
    FileOperation.create(
      path: modulePath,
      content:
          '${_header(coreVersion)}\n\n${CodeBuilderFactory.emit(_library())}',
    ),
  ];

  /// The module itself: state, guard, params — in that fixed order, so the
  /// bytes are stable.
  Library _library() => Library(
    (b) => b
      ..body.addAll([_routeStateClass(), _guardClass(), _routeParamsClass()]),
  );

  /// `ZuraffaRouteState` — the platform-agnostic counterpart to
  /// `GoRouterState` the emitted router adapter builds.
  Class _routeStateClass() => Class(
    (b) => b
      ..name = 'ZuraffaRouteState'
      ..modifier = ClassModifier.final$
      ..docs.addAll([
        '/// Pure-Dart route state passed to [ZuraffaRouteGuard] callbacks.',
        '///',
        '/// The platform-agnostic counterpart to `go_router`\'s `GoRouterState`,',
        '/// so a guard is implementable in pure Dart. The generated router',
        '/// builds one from `GoRouterState` before any guard is consulted.',
      ])
      ..fields.addAll([
        _stringField('location', 'The current location, e.g. `/products/42`.'),
        _stringField('path', 'The route template, e.g. `/products/:id`.'),
        _stringField('matchedLocation', 'The matched URI location.'),
        _mapField('queryParameters', 'The URI query parameters.'),
        _mapField('pathParameters', 'The path parameters the pattern matched.'),
        Field(
          (f) => f
            ..name = 'extra'
            ..modifier = FieldModifier.final$
            ..type = refer('Object?')
            ..docs.add('/// The `extra` object forwarded with the navigation.'),
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..constant = true
            ..optionalParameters.addAll([
              _thisParameter('location'),
              _thisParameter('path'),
              _thisParameter('matchedLocation'),
              _thisParameter('queryParameters'),
              _thisParameter('pathParameters'),
              _thisParameter('extra', required: false),
            ]),
        ),
      ),
  );

  /// `ZuraffaRouteGuard` — the base class an application's guard extends.
  Class _guardClass() => Class(
    (b) => b
      ..name = 'ZuraffaRouteGuard'
      ..abstract = true
      ..docs.addAll([
        '/// Base class for route guards.',
        '///',
        '/// A guard is consulted before its route activates: a `false` from',
        '/// [canActivate] sends the navigation to [onRejected] instead of',
        '/// building the view.',
      ])
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'canActivate'
            ..returns = refer('Future<bool>')
            ..requiredParameters.add(_stateParameter())
            ..docs.add('/// Whether the route may activate for [state].'),
        ),
        Method(
          (m) => m
            ..name = 'onRejected'
            ..returns = refer('String')
            ..requiredParameters.add(_stateParameter())
            ..docs.add(
              '/// The path to redirect to when activation is refused.',
            ),
        ),
      ]),
  );

  /// `RouteParams` — the base class a generated `<View>RouteParams` extends.
  Class _routeParamsClass() => Class(
    (b) => b
      ..name = 'RouteParams'
      ..abstract = true
      ..docs.addAll([
        '/// Base class for generated route-parameter classes.',
        '///',
        '/// One generated `<View>RouteParams` subclass carries a typed field per',
        '/// path / query parameter, so a view never reads an untyped map.',
      ])
      ..constructors.add(Constructor((c) => c..constant = true)),
  );

  /// A `final String` field named [name].
  Field _stringField(String name, String doc) => Field(
    (f) => f
      ..name = name
      ..modifier = FieldModifier.final$
      ..type = refer('String')
      ..docs.add('/// $doc'),
  );

  /// A `final Map<String, String>` field named [name].
  Field _mapField(String name, String doc) => Field(
    (f) => f
      ..name = name
      ..modifier = FieldModifier.final$
      ..type = refer('Map<String, String>')
      ..docs.add('/// $doc'),
  );

  /// A named initializing-formal parameter for the field of the same [name].
  Parameter _thisParameter(String name, {bool required = true}) => Parameter(
    (p) => p
      ..name = name
      ..named = true
      ..required = required
      ..toThis = true,
  );

  /// The `ZuraffaRouteState state` parameter both guard methods take.
  Parameter _stateParameter() => Parameter(
    (p) => p
      ..name = 'state'
      ..type = refer('ZuraffaRouteState'),
  );

  String _header(String coreVersion) =>
      '// GENERATED BY zuraffa_codegen — DO NOT EDIT\n'
      '// proof.v2 | package:zuraffa | layer:3 | '
      'source:zuraffa_core@$coreVersion';
}
