import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:code_builder/code_builder.dart'
    show ClassModifier, FieldModifier;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/route_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/capability.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';

/// `RoutePlugin` + `RouteFactory` — typed `@ZfaRoute` / `RouteParams` /
/// `ZfaAppRouter` emission (ZCG-006 / issue #40).
///
/// The contract under test:
///
///  * a `RouteParams` subclass per route with one typed field per path /
///    query parameter and a `fromState` factory;
///  * a `@ZfaRoute`-annotated definition carrying the path and guard hooks;
///  * a `ZfaAppRouter` configuration whose destination table registers every
///    typed route — all through `package:code_builder`.
void main() {
  const route = RouteSpec(
    className: 'ProductDetailView',
    path: '/products/:id',
    pathParameters: {'id': 'String'},
    queryParameters: {'tab': 'int'},
    guards: ['AuthGuard'],
  );

  group('RoutePlugin — descriptor', () {
    test('provides the route capability and depends on state', () {
      final plugin = RoutePlugin();
      expect(plugin.id, 'route');
      expect(plugin.provides, contains(Capability.route));
      expect(plugin.provides, isNot(contains(Capability.ui)));
      expect(plugin.dependsOn, contains(Capability.state));
    });
  });

  group('RoutePlugin — typed RouteParams', () {
    test('emits a typed RouteParams subclass with a fromState factory', () {
      final source = RoutePlugin().emitRouteParams(route);

      expect(source, contains('class ProductDetailViewRouteParams'));
      expect(source, contains('extends ZfaRouteParams'));
      expect(source, contains('final String id;'));
      expect(source, contains('final int tab;'));
      expect(
        source,
        contains('factory ProductDetailViewRouteParams.fromState('),
      );
      expect(source, contains("state.pathParameters['id']"));
      expect(source, contains("state.queryParameters['tab']"));
    });

    test('casts a non-String parameter to its declared type', () {
      final source = RoutePlugin().emitRouteParams(route);
      expect(source, contains('int.tryParse('));
    });

    test('decodes a bool parameter as == true, not != true', () {
      final source = RoutePlugin().emitRouteParams(
        const RouteSpec(
          className: 'SettingsView',
          path: '/settings',
          queryParameters: {'enabled': 'bool'},
        ),
      );
      // `!= 'true'` inverts the flag on every deep link — the kind of edit that
      // still compiles and still parses.
      expect(source, contains("state.queryParameters['enabled'] == 'true'"));
      expect(
        source,
        isNot(contains("state.queryParameters['enabled'] != 'true'")),
      );
    });

    test(
      'paramsFrom delegates to the typed decoder with the state passed on',
      () {
        final source = RoutePlugin().emitRoute(route);
        expect(
          source,
          contains(
            'return ProductDetailViewRouteParams.fromState(state: state);',
          ),
        );
      },
    );

    test('parses as valid Dart', () {
      expect(
        parseString(content: RoutePlugin().emitRouteParams(route)).errors,
        isEmpty,
      );
    });
  });

  group('RoutePlugin — @ZfaRoute definition + guard hooks', () {
    test('emits the annotated route definition', () {
      final source = RoutePlugin().emitRoute(route);

      expect(source, contains('abstract final class ProductDetailViewRoute'));
      expect(source, contains("static const String path = '/products/:id';"));
      expect(source, contains('static const ZfaRoute route'));
      expect(source, contains('ProductDetailViewRouteParams paramsFrom('));
      expect(source, contains('extends ZfaRouteGuard'));
      expect(source, contains('AuthGuard'));
    });

    test('the guard wrapper canActivate consults every declared guard', () {
      final source = RoutePlugin().emitGuardedActivation(route);
      expect(source, contains('Future<bool> canActivate('));
      expect(source, contains('ZfaRouteState state, ZfaContext context'));
      expect(source, contains('AuthGuard'));
      expect(source, contains('return false'));
    });

    test('the guard wrapper injects its guards, never constructs them', () {
      final source = RoutePlugin().emitGuardedActivation(route);
      expect(source, contains('const ProductDetailViewGuard(this.authGuard);'));
      expect(source, contains('final AuthGuard authGuard;'));
      expect(source, isNot(contains('AuthGuard()')));
      expect(
        source,
        contains('if (!await authGuard.canActivate(state, context))'),
      );
    });

    test('imports every guard library it references', () {
      const withImports = RouteSpec(
        className: 'ProductDetailView',
        path: '/products/:id',
        guards: ['AuthGuard', 'AdminGuard'],
        guardImports: {
          'AuthGuard': 'package:app/guards/auth_guard.dart',
          'AdminGuard': 'package:app/guards/admin_guard.dart',
        },
      );
      final routeSource = RoutePlugin().emitRoute(withImports);
      expect(
        routeSource,
        contains("import 'package:app/guards/auth_guard.dart';"),
      );
      expect(
        routeSource,
        contains("import 'package:app/guards/admin_guard.dart';"),
      );
      expect(
        RoutePlugin().emitGuardedActivation(withImports),
        contains("import 'package:app/guards/auth_guard.dart';"),
      );
    });

    test('onRejected carries the context and answers a nullable path', () {
      final source = RoutePlugin().emitGuardedActivation(route);
      expect(source, contains('Future<String?> onRejected('));
      expect(source, contains('ZfaRouteState state, ZfaContext context'));
    });
  });

  group('RoutePlugin — ZfaAppRouter configuration', () {
    test('emits a ZfaAppRouter with every route registered', () {
      final source = RoutePlugin().emitRouter(
        const RouterSpec(functionName: 'createAppRouter', routes: [route]),
      );

      expect(source, contains('ZfaAppRouter createAppRouter('));
      expect(source, contains('ZfaDestination('));
      // The router reads the path off the typed route definition — no literal
      // path string is repeated at the router layer.
      expect(source, contains('path: ProductDetailViewRoute.path'));
      expect(source, contains('ProductDetailViewRoute.paramsFrom(state)'));
      expect(source, contains('redirect:'));
      expect(source, isNot(contains('go_router')));
      expect(source, isNot(contains('GoRoute(')));
    });

    test('parses as valid Dart', () {
      final source = RoutePlugin().emitRouter(
        const RouterSpec(functionName: 'createAppRouter', routes: [route]),
      );
      final result = parseString(content: source);
      expect(result.errors, isEmpty);
      expect(
        result.unit.declarations.whereType<FunctionDeclaration>(),
        isNotEmpty,
      );
    });

    test('is deterministic', () {
      const spec = RouterSpec(functionName: 'createAppRouter', routes: [route]);
      expect(
        RoutePlugin().emitRouter(spec),
        equals(RoutePlugin().emitRouter(spec)),
      );
    });
  });

  group('RouteFactory — shell', () {
    test('builds the router library spec', () {
      final spec = RouteFactory().routerLibrary(
        functionName: 'createAppRouter',
        routeSpecs: const [],
      );
      expect(spec, isNotNull);
    });
  });

  group('RoutePlugin — emitted declaration flags', () {
    // Each flag below is load-bearing: flip it and the emitted code either
    // stops being a compile-time constant (path/name/route) or stops being a
    // factory/required/named parameter (fromState, state), which the parse
    // check would catch — these assert the flag itself, not its effect.
    test('the typed route definition members are all static const', () {
      final spec = RoutePlugin().routeDefinition(route);
      expect(spec.abstract, isTrue);
      expect(spec.modifier, ClassModifier.final$);
      final statics = spec.fields.where((f) => f.static).map((f) => f.name);
      expect(statics, containsAll(['path', 'name', 'route']));
      expect(
        spec.fields.every((f) => f.modifier == FieldModifier.constant),
        isTrue,
      );
    });

    test('paramsFrom is a static method', () {
      final spec = RoutePlugin().routeDefinition(route);
      final paramsFrom = spec.methods.singleWhere(
        (m) => m.name == 'paramsFrom',
      );
      expect(paramsFrom.static, isTrue);
    });

    test('the fromState factory is a factory constructor', () {
      final spec = RoutePlugin().routeParamsClass(route);
      final fromState = spec.constructors.singleWhere(
        (c) => c.name == 'fromState',
      );
      expect(fromState.factory, isTrue);
    });

    test('the fromState state parameter is named and required', () {
      final spec = RoutePlugin().routeParamsClass(route);
      final fromState = spec.constructors.singleWhere(
        (c) => c.name == 'fromState',
      );
      final state = fromState.optionalParameters.singleWhere(
        (p) => p.name == 'state',
      );
      expect(state.named, isTrue);
      expect(state.required, isTrue);
    });

    test('the route params fields are named required parameters', () {
      final spec = RoutePlugin().routeParamsClass(route);
      final params = spec.constructors.first.optionalParameters;
      // Both the path and the query parameter are named and required — the
      // fields are non-nullable, so an omitted argument would not compile.
      expect(params.map((p) => p.name), containsAll(['id', 'tab']));
      expect(params.every((p) => p.named), isTrue);
      expect(params.every((p) => p.required), isTrue);
    });
  });

  group('RoutePlugin — route-args schema + route file wiring (issue #2154)', () {
    // `route` has no explicit argsSchema, so argsSchemaClass is the derived
    // `ProductDetailViewArgs`; the fix must emit it as the abstract
    // `$ProductDetailViewArgs` spec (AGENTS.md rule 7) so zorphy generates the
    // concrete sibling instead of colliding.
    test('the args schema is emitted as a dollar-prefixed abstract spec', () {
      final source = RoutePlugin().emitRouteArgs(route);

      expect(source, contains('abstract class \$ProductDetailViewArgs'));
      expect(
        source,
        isNot(contains('abstract class ProductDetailViewArgs')),
        reason:
            'the abstract schema must not carry the concrete name verbatim '
            '(it would collide with the class zorphy generates)',
      );
    });

    test('emitRoute imports the generated route_params library the '
        'paramsFrom factory references', () {
      final source = RoutePlugin().emitRoute(route);

      expect(
        source,
        contains(RegExp(r"import '[^']*route_params\.zfa\.dart'")),
        reason:
            'routeDefinition.paramsFrom returns ProductDetailViewRouteParams, '
            'which lives in the sibling product_detail_route_params.zfa.dart; '
            'without the import the emitted route file does not compile',
      );
    });

    test('the guard adapter overrides canActivate and onRejected', () {
      final source = RoutePlugin().emitGuardedActivation(route);

      // Both members implement ZfaRouteGuard's contract and must carry
      // @override (annotate_overrides); the emitted class previously omitted it.
      expect(source, contains('@override'));
      expect(
        RegExp(r'@override\s+Future<bool> canActivate\(').hasMatch(source),
        isTrue,
        reason: 'canActivate must be annotated @override',
      );
      expect(
        RegExp(r'@override\s+Future<String\?> onRejected\(').hasMatch(source),
        isTrue,
        reason: 'onRejected must be annotated @override',
      );
    });

    test('the args schema fromState parses scalar strings before fromWire '
        'and throws a boundary violation on bad input', () {
      final source = RoutePlugin().emitRouteArgs(route);

      // `tab` is an int query parameter: it must be parsed before fromWire,
      // and a bad/missing value must surface as a boundary violation (which
      // the router turns into the NotFoundRoute redirect), not a raw pass-through.
      expect(source, contains('AppFailure.boundaryViolation'));
      expect(source, contains('fromWire'));
      expect(
        source,
        contains(RegExp(r'tryParse|parse\(')),
        reason: 'the int query parameter must be parsed before fromWire',
      );
    });
  });
}
