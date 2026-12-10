import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/route_runtime_factory.dart';

/// The Layer 3 route-runtime factory (issue #239).
///
/// `RoutePlugin` emits code that names `ZfaRoute` (the kernel decorator),
/// `ZuraffaRouteState`, `ZuraffaRouteGuard` and `RouteParams`. The pre-v8
/// hand-written `zuraffa` carried the last three in
/// `lib/src/dda/plugins/route/route_annotation.dart`; the generated v8 facade
/// never did, so every `zuraffa 8.0.0-dev.13+` left the emitted route surface
/// uncompilable. This factory is where a guard's state type lives now, and this
/// suite pins its bytes and its shape (AGENTS.md rule 4: a golden plus a
/// compiles-clean gate — the latter is
/// `test/plugins/route/route_compiles_clean_test.dart`).
void main() {
  final emitted = const RouteRuntimeFactory()
      .emit(coreVersion: '8.0.0-dev.14')
      .single;

  CompilationUnit unit() => parseString(content: emitted.content!).unit;

  /// The declaration named [name], as a class.
  ClassDeclaration classNamed(String name) => unit().declarations
      .whereType<ClassDeclaration>()
      .singleWhere((d) => d.namePart.typeName.lexeme == name);

  test('emits exactly one module, at the facade route path', () {
    final ops = const RouteRuntimeFactory().emit(coreVersion: '8.0.0-dev.14');
    expect(ops, hasLength(1));
    expect(ops.single.path, RouteRuntimeFactory.modulePath);
    expect(RouteRuntimeFactory.modulePath, 'lib/src/route/route_runtime.dart');
  });

  test('the module parses clean', () {
    expect(parseString(content: emitted.content!).errors, isEmpty);
  });

  test('it imports nothing — the module adds no facade dependency', () {
    expect(
      unit().directives.whereType<ImportDirective>(),
      isEmpty,
      reason:
          'the route runtime is the app-facing contract; an import would add '
          'a dependency the emitted pubspec does not declare (#128)',
    );
  });

  test('carries the three route contract types', () {
    final names = unit().declarations
        .whereType<ClassDeclaration>()
        .map((d) => d.namePart.typeName.lexeme)
        .toList();
    expect(names, <String>[
      'ZuraffaRouteState',
      'ZuraffaRouteGuard',
      'RouteParams',
    ]);
  });

  test(
    'ZuraffaRouteState is the const value type the router adapter builds',
    () {
      final state = classNamed('ZuraffaRouteState');
      expect(
        state.abstractKeyword,
        isNull,
        reason: 'the adapter constructs one',
      );

      final fields = <String, String>{
        for (final field in state.body.members.whereType<FieldDeclaration>())
          for (final variable in field.fields.variables)
            variable.name.lexeme: field.fields.type?.toSource() ?? '',
      };
      expect(fields, <String, String>{
        'location': 'String',
        'path': 'String',
        'matchedLocation': 'String',
        'queryParameters': 'Map<String, String>',
        'pathParameters': 'Map<String, String>',
        'extra': 'Object?',
      });

      final constructor = state.body.members
          .whereType<ConstructorDeclaration>()
          .single;
      expect(constructor.constKeyword, isNotNull);
      final initializing = constructor.parameters.parameters
          .map((parameter) => parameter.toSource())
          .toList();
      expect(initializing, <String>[
        'required this.location',
        'required this.path',
        'required this.matchedLocation',
        'required this.queryParameters',
        'required this.pathParameters',
        'this.extra',
      ]);
    },
  );

  test('ZuraffaRouteGuard is the abstract base the app guard extends', () {
    final guard = classNamed('ZuraffaRouteGuard');
    expect(guard.abstractKeyword, isNotNull);

    final methods = <String, String>{
      for (final method in guard.body.members.whereType<MethodDeclaration>())
        method.name.lexeme:
            '${method.returnType?.toSource() ?? ''}'
            '(${method.parameters?.parameters.map((p) => p.toSource()).join(', ') ?? ''})',
    };
    expect(methods, <String, String>{
      'canActivate': 'Future<bool>(ZuraffaRouteState state)',
      'onRejected': 'String(ZuraffaRouteState state)',
    });
  });

  test('RouteParams is the abstract base the generated params extend', () {
    final params = classNamed('RouteParams');
    expect(params.abstractKeyword, isNotNull);
    // The base declares no members of its own: a generated
    // `<View>RouteParams extends RouteParams` supplies the typed fields.
    expect(params.body.members.whereType<MethodDeclaration>(), isEmpty);
    // A generated `<View>RouteParams extends RouteParams` calls `super()`, so
    // the base must declare that constructor.
    expect(
      params.body.members
          .whereType<ConstructorDeclaration>()
          .single
          .constKeyword,
      isNotNull,
    );
  });

  test('golden: the route runtime module is pinned byte-for-byte', () {
    expect(emitted.content, r'''
// GENERATED BY zuraffa_codegen — DO NOT EDIT
// proof.v2 | package:zuraffa | layer:3 | source:zuraffa_core@8.0.0-dev.14

/// Pure-Dart route state passed to [ZuraffaRouteGuard] callbacks.
///
/// The platform-agnostic counterpart to `go_router`'s `GoRouterState`,
/// so a guard is implementable in pure Dart. The generated router
/// builds one from `GoRouterState` before any guard is consulted.
final class ZuraffaRouteState {
  const ZuraffaRouteState({
    required this.location,
    required this.path,
    required this.matchedLocation,
    required this.queryParameters,
    required this.pathParameters,
    this.extra,
  });

  /// The current location, e.g. `/products/42`.
  final String location;

  /// The route template, e.g. `/products/:id`.
  final String path;

  /// The matched URI location.
  final String matchedLocation;

  /// The URI query parameters.
  final Map<String, String> queryParameters;

  /// The path parameters the pattern matched.
  final Map<String, String> pathParameters;

  /// The `extra` object forwarded with the navigation.
  final Object? extra;
}

/// Base class for route guards.
///
/// A guard is consulted before its route activates: a `false` from
/// [canActivate] sends the navigation to [onRejected] instead of
/// building the view.
abstract class ZuraffaRouteGuard {
  /// Whether the route may activate for [state].
  Future<bool> canActivate(ZuraffaRouteState state);

  /// The path to redirect to when activation is refused.
  String onRejected(ZuraffaRouteState state);
}

/// Base class for generated route-parameter classes.
///
/// One generated `<View>RouteParams` subclass carries a typed field per
/// path / query parameter, so a view never reads an untyped map.
abstract class RouteParams {
  const RouteParams();
}
''');
  });

  test('emission is byte-deterministic and version-stamped', () {
    expect(
      const RouteRuntimeFactory()
          .emit(coreVersion: '8.0.0-dev.14')
          .single
          .content,
      emitted.content,
    );
    expect(
      const RouteRuntimeFactory()
          .emit(coreVersion: '8.0.0-dev.15')
          .single
          .content,
      contains('source:zuraffa_core@8.0.0-dev.15'),
    );
  });
}
