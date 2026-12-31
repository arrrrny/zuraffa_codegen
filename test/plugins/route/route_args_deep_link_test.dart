import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:code_builder/code_builder.dart' show FieldModifier;
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/route_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';

/// Deep-link route-args schema + NotFoundRoute + nested tab shells
/// (ZCG-006 / issue #68).
///
/// The contract under test:
///
///  * every `RouteSpec` binds a `@ZorphyValue` route-args schema whose
///    `fromWire` decodes the deep-link arguments;
///  * a route whose args fail to decode (`BoundaryViolationFailure`) redirects
///    to `NotFoundRoute` — a bad deep-link never reaches the view;
///  * a route that declares nested tabs emits a stateful tab shell that keeps
///    each tab's state alive across switches.
void main() {
  const detail = RouteSpec(
    className: 'ProductDetailView',
    path: '/products/:id',
    pathParameters: {'id': 'String'},
    queryParameters: {'tab': 'int'},
    argsSchema: 'ProductDetailViewArgs',
  );

  group('RoutePlugin — @ZorphyValue route-args schema', () {
    test('emits a @ZorphyValue args schema carrying the typed parameters', () {
      final source = RoutePlugin().emitRouteArgs(detail);

      expect(source, contains('@ZorphyValue'));
      // The abstract schema is `$ProductDetailViewArgs` (AGENTS.md rule 7);
      // zorphy generates the concrete `ProductDetailViewArgs` sibling.
      expect(source, contains('class \$ProductDetailViewArgs'));
      expect(source, contains('final String id;'));
      expect(source, contains('final int tab;'));
    });

    test('the args schema decodes a deep-link map via fromWire', () {
      final source = RoutePlugin().emitRouteArgs(detail);

      expect(source, contains('factory \$ProductDetailViewArgs.fromState('));
      expect(source, contains('ProductDetailViewArgs.fromWire('));
      expect(source, contains("state.pathParameters['id']"));
      expect(source, contains("state.queryParameters['tab']"));
    });

    test('the args schema parses as valid Dart', () {
      expect(
        parseString(content: RoutePlugin().emitRouteArgs(detail)).errors,
        isEmpty,
      );
    });

    test('the default args schema is named from the view', () {
      const noSchema = RouteSpec(className: 'HomeView', path: '/');
      expect(noSchema.argsSchemaClass, 'HomeViewArgs');
    });

    test('declares the zorphy part its concrete schema is generated into', () {
      expect(
        RoutePlugin().emitRouteArgs(detail),
        contains("part 'product_detail_view_route_args.zfa.zorphy.dart';"),
      );
      // The plan's stem is the file stem, so a feature override names the
      // sibling part the plan actually writes beside.
      expect(
        RoutePlugin().emitRouteArgs(detail, stem: 'pool_task'),
        contains("part 'pool_task_route_args.zfa.zorphy.dart';"),
      );
    });
  });

  group('RoutePlugin — NotFoundRoute on bad args', () {
    test('the router decodes the deep-link through the args schema fromState '
        '(the fromWire path), not the lenient paramsFrom', () {
      final source = RoutePlugin().emitRouter(
        const RouterSpec(
          functionName: 'createAppRouter',
          routes: [detail],
          notFoundRoute: 'NotFoundRoute',
        ),
      );

      // The redirect must call the typed args schema's fromState — that is
      // the fromWire decode that actually throws BoundaryViolationFailure on
      // a bad deep-link. The lenient RouteParams.fromState never throws, so a
      // redirect built on paramsFrom would be dead code.
      expect(source, contains('ProductDetailViewArgs.fromState(state: state)'));
      expect(source, contains('NotFoundRoute'));
      expect(source, contains('BoundaryViolationFailure'));
      expect(source, contains('catch'));

      // The redirect body — not the view builder — is what must decode
      // through fromState. paramsFrom survives only in the builder that
      // constructs the view, never inside the redirect's try.
      final redirectStart = source.indexOf('redirect: (state, context) async');
      final redirect = source.substring(
        redirectStart,
        source.indexOf('builder:', redirectStart),
      );
      expect(redirect, isNot(contains('paramsFrom')));
      expect(redirect, contains('ProductDetailViewArgs.fromState('));
    });

    test('the args schema fromState factory decodes through fromWire', () {
      final argsClass = RoutePlugin().routeArgsClass(detail);
      // The args schema is abstract — it is a pure value contract, never
      // instantiated directly. A non-abstract class would let callers build
      // an args object that bypasses the fromWire decode entirely.
      expect(argsClass.abstract, isTrue);
      final fromState = argsClass.constructors.singleWhere(
        (c) => c.name == 'fromState',
      );
      expect(fromState.factory, isTrue);
      final state = fromState.optionalParameters.singleWhere(
        (p) => p.name == 'state',
      );
      expect(state.named, isTrue);
      expect(state.required, isTrue);
      // The fromState body must route through fromWire — the decode that
      // raises BoundaryViolationFailure — carrying the raw deep-link map.
      final emitted = RoutePlugin().emitRouteArgs(detail);
      expect(emitted, contains('ProductDetailViewArgs.fromWire('));
    });

    test('the router parses as valid Dart', () {
      final source = RoutePlugin().emitRouter(
        const RouterSpec(
          functionName: 'createAppRouter',
          routes: [detail],
          notFoundRoute: 'NotFoundRoute',
        ),
      );
      expect(parseString(content: source).errors, isEmpty);
    });

    test('the not-found redirect is deterministic', () {
      const spec = RouterSpec(
        functionName: 'createAppRouter',
        routes: [detail],
        notFoundRoute: 'NotFoundRoute',
      );
      expect(
        RoutePlugin().emitRouter(spec),
        equals(RoutePlugin().emitRouter(spec)),
      );
    });
  });

  group('RoutePlugin — nested tab shells', () {
    const shell = RouteSpec(
      className: 'SettingsView',
      path: '/settings',
      tabs: [
        RouteSpec(className: 'ProfileTab', path: 'profile'),
        RouteSpec(className: 'SecurityTab', path: 'security'),
      ],
    );

    test('a route with tabs reports itself as a shell', () {
      expect(shell.isTabShell, isTrue);
      expect(detail.isTabShell, isFalse);
    });

    test('emits a stateful tab shell that keeps every tab alive', () {
      final source = RoutePlugin().emitTabShell(shell);

      expect(source, contains('class SettingsViewTabShell'));
      // The generated ZfaTabShellNavigator owns the per-tab navigators: the
      // widget hands the mounted shell back instead of rebuilding every tab.
      expect(source, contains('ZfaTabShellNavigator navigationShell'));
      expect(source, contains('return navigationShell;'));
      expect(source, isNot(contains('IndexedStack(')));
    });

    test('the tab shell is const-constructible with a required '
        'navigationShell', () {
      final spec = RoutePlugin().tabShellClass(shell);

      final ctor = spec.constructors.single;
      expect(ctor.constant, isTrue);

      final navigationShell = spec.fields.singleWhere(
        (f) => f.name == 'navigationShell',
      );
      expect(navigationShell.late, isFalse);
      expect(navigationShell.modifier, FieldModifier.final$);

      final param = ctor.optionalParameters.singleWhere(
        (p) => p.name == 'navigationShell',
      );
      expect(param.named, isTrue);
      expect(param.required, isTrue);

      // The router hands the shell the Navigator 2.0 shell it mounts.
      final router = RouteFactory()
          .routerLibrary(
            functionName: 'createAppRouter',
            routeSpecs: const [shell],
          )
          .toString();
      expect(
        router,
        contains('composition.settingsViewTabShell(navigationShell)'),
      );
    });

    test('the tab shell parses as valid Dart', () {
      expect(
        parseString(content: RoutePlugin().emitTabShell(shell)).errors,
        isEmpty,
      );
    });

    test('the router registers a shell with one ZfaTabDestination per tab', () {
      final source = RouteFactory()
          .routerLibrary(
            functionName: 'createAppRouter',
            routeSpecs: const [shell],
          )
          .toString();

      expect(source, contains('ZfaTabDestination('));
      expect(source, contains('SettingsViewTabShell'));
      expect(source, isNot(contains('StatefulShellRoute')));
      expect(source, isNot(contains('StatefulShellBranch')));
      expect(source, contains('ProfileTabRoute.name'));
      expect(source, contains('SecurityTabRoute.name'));
      // A branch route is top-level, so a relative tab path is joined onto
      // the shell's path instead of being mounted relative to it.
      expect(source, contains("path: '/settings/profile'"));
      expect(source, contains("path: '/settings/security'"));
    });
  });

  /// A throwaway consumer root whose `pubspec.lock` pins `zuraffa_core` to
  /// [coreVersion] — the shape `zfa make` reads as the consumer's locked core.
  Directory consumerRootWithLock(String coreVersion) {
    final dir = Directory.systemTemp.createTempSync('zcg_route_lock_');
    addTearDown(() => dir.deleteSync(recursive: true));
    File(p.join(dir.path, 'pubspec.yaml'))
        .writeAsStringSync('name: shop_app\n');
    File(p.join(dir.path, 'pubspec.lock')).writeAsStringSync('''
packages:
  zuraffa_core:
    dependency: "direct main"
    version: "$coreVersion"
version: 1
''');
    return dir;
  }

  group('RoutePlugin.emitRouteArgs — zorphy_annotation gate (issue #1988)', () {
    test('drops the annotation import when the locked core re-exports it '
        '(dev.68)', () {
      final source = RoutePlugin().emitRouteArgs(
        detail,
        coreVersion: '8.0.0-dev.68',
      );
      expect(
        source,
        isNot(contains('package:zorphy_annotation/zorphy_annotation.dart')),
      );
      // The umbrella barrel still supplies @ZorphyValue and the part stays.
      expect(source, contains('package:zuraffa_core/zuraffa_core.dart'));
      expect(
        source,
        contains("part 'product_detail_view_route_args.zfa.zorphy.dart';"),
      );
    });

    test('keeps the annotation import below the reexport (dev.67)', () {
      final source = RoutePlugin().emitRouteArgs(
        detail,
        coreVersion: '8.0.0-dev.67',
      );
      expect(
        source,
        contains('package:zorphy_annotation/zorphy_annotation.dart'),
      );
    });

    test('keeps the annotation import when no locked version is known', () {
      final source = RoutePlugin().emitRouteArgs(detail);
      expect(
        source,
        contains('package:zorphy_annotation/zorphy_annotation.dart'),
      );
    });

    test('plan threads context.lockedCoreVersion: dev.68 drops it', () async {
      final root = consumerRootWithLock('8.0.0-dev.68');
      final plan = await RoutePlugin(route: detail)
          .plan(GenerationContext.create(root: root.path));
      final args = plan.operations.firstWhere(
        (op) => op.path.endsWith('_route_args.zfa.dart'),
      );
      expect(
        args.content!,
        isNot(contains('package:zorphy_annotation/zorphy_annotation.dart')),
      );
    });

    test('plan threads context.lockedCoreVersion: dev.67 keeps it', () async {
      final root = consumerRootWithLock('8.0.0-dev.67');
      final plan = await RoutePlugin(route: detail)
          .plan(GenerationContext.create(root: root.path));
      final args = plan.operations.firstWhere(
        (op) => op.path.endsWith('_route_args.zfa.dart'),
      );
      expect(
        args.content!,
        contains('package:zorphy_annotation/zorphy_annotation.dart'),
      );
    });
  });
}
