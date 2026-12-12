import 'package:zuraffa_codegen/src/version.dart';

import 'dart:io';

import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/route_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';

/// Compiles-clean gate for the route emitter (AGENTS.md rules 4 and 15 /
/// arrrrny/zuraffa_codegen#125, #239, #551).
///
/// The route plugin's per-plugin suite asserts substrings and
/// `parseString(...).errors.isEmpty` — syntax, never semantics. This gate
/// writes the emitter's real output into a throwaway Flutter package with a
/// real `pubspec.yaml`, resolves the real `go_router`, Flutter SDK and the
/// facade this generator emits, and runs `dart analyze --fatal-infos` over it.
///
/// What it pins (issue #551):
///
/// - `<View>RouteParams extends ZfaRouteParams` and the `@ZfaRoute`
///   definition, against the kernel's route contract;
/// - `<View>Guard extends ZfaRouteGuard` with `ZfaContext`-bearing members and
///   constructor-injected guards;
/// - `createAppRouter(observers:, initialLocation:, navigatorKey:)` over an
///   `AppComposition`;
/// - `GoRouterNavigationAdapter implements ZfaNavigationPort`, including the
///   `GoError` → `NotFoundFailure` boundary.
void main() {
  const toolchainTimeout = Timeout(Duration(minutes: 5));

  test('the emitted route surface compiles against the facade', () async {
    final flutterRoot = _flutterRoot();
    if (flutterRoot == null) {
      markTestSkipped(
        'Flutter SDK not found (neither FLUTTER_ROOT nor a flutter on PATH) — '
        'the router names package:flutter',
      );
      return;
    }
    final temp = Directory.systemTemp.createTempSync('zcg_route_compiles_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    // A consumer application: the emitted route surface plus the app-side
    // guard, args schema, view and composition the generator legitimately
    // does not emit.
    final app = Directory('${temp.path}/app')..createSync();
    File('${app.path}/pubspec.yaml').writeAsStringSync(
      'name: zcg_route_compiles\n'
      'publish_to: none\n'
      'environment:\n'
      '  sdk: $emittedSdkConstraint\n'
      'dependencies:\n'
      '  flutter:\n'
      '    sdk: flutter\n'
      '  go_router: ^18.2.0\n'
      // The kernel release carrying ZfaNavigationPort (zuraffa_core#291).
      // The route contract is kernel-level now, so this gate needs no
      // `zuraffa` facade at all (issue #551).
      '  zuraffa_core: ^8.0.0-dev.34\n',
    );

    final lib = Directory('${app.path}/lib')..createSync(recursive: true);

    // One library assembling every unit the emitter produces for one route:
    // typed params, the definition carrying `ZfaRoute(...)`, the guard adapter
    // and the router (composition, `createAppRouter`, the navigation adapter).
    final plugin = RoutePlugin();
    final router = RouteFactory().routerLibrary(
      functionName: 'createAppRouter',
      routeSpecs: const [_spec],
    );
    File('${lib.path}/app_router.dart').writeAsStringSync(
      CodeBuilderFactory.emit(
        Library(
          (b) => b
            ..directives.addAll([
              Directive.import('dart:async'),
              Directive.import(SpecUrls.zuraffaCore),
              Directive.import(SpecUrls.goRouter),
              Directive.import(SpecUrls.flutterWidgets),
              Directive.import('not_found_route.dart'),
              Directive.import('product_detail_args.dart'),
              Directive.import('product_detail_view.dart'),
              Directive.import('signed_in_guard.dart'),
            ])
            ..body.addAll([
              plugin.routeParamsClass(_spec),
              plugin.routeDefinition(_spec),
              plugin.guardedActivationClass(_spec),
              ...router.body,
            ]),
        ),
      ),
    );

    // The guard the route declares, written against the kernel contract.
    File('${lib.path}/signed_in_guard.dart').writeAsStringSync(
      "import 'package:zuraffa_core/zuraffa_core.dart';\n"
      '\n'
      '/// The app-side guard the route declares.\n'
      'class SignedInGuard extends ZfaRouteGuard {\n'
      '  const SignedInGuard();\n'
      '\n'
      '  @override\n'
      '  Future<bool> canActivate(ZfaRouteState state, ZfaContext context) async {\n'
      '    context.throwIfCancelled();\n'
      '    return true;\n'
      '  }\n'
      '\n'
      '  @override\n'
      '  Future<String?> onRejected(ZfaRouteState state, ZfaContext context) async => "/";\n'
      '}\n',
    );

    // The typed args schema the emitted redirect decodes a deep link through.
    File('${lib.path}/product_detail_args.dart').writeAsStringSync(
      "import 'package:zuraffa_core/zuraffa_core.dart';\n"
      '\n'
      'class ProductDetailViewArgs {\n'
      '  static void fromState({required ZfaRouteState state}) {\n'
      "    if (state.pathParameters['id'] == null) {\n"
      '      throw BoundaryViolationFailure(\n'
      "        message: 'missing id',\n"
      '        violations: const <FieldViolation>[],\n'
      '      );\n'
      '    }\n'
      '  }\n'
      '}\n',
    );

    // The fallback route a bad deep link redirects to.
    File('${lib.path}/not_found_route.dart').writeAsStringSync(
      'class NotFoundRoute {\n'
      "  static const String path = '/not-found';\n"
      '}\n',
    );

    // The view the composition builds, a real widget because `GoRoute.builder`
    // must return one.
    File('${lib.path}/product_detail_view.dart').writeAsStringSync(
      "import 'package:flutter/widgets.dart';\n"
      "import 'app_router.dart';\n"
      '\n'
      'class ProductDetailView extends StatelessWidget {\n'
      '  const ProductDetailView({super.key, required this.params});\n'
      '\n'
      '  final ProductDetailViewRouteParams params;\n'
      '\n'
      '  @override\n'
      '  Widget build(BuildContext context) => const SizedBox.shrink();\n'
      '}\n',
    );

    // The composition the app implements and the router consumes, exercising
    // every createAppRouter parameter and every ZfaNavigationPort member.
    File('${lib.path}/app_composition.dart').writeAsStringSync(
      "import 'dart:async';\n"
      "import 'package:flutter/widgets.dart';\n"
      "import 'package:go_router/go_router.dart';\n"
      "import 'package:zuraffa_core/zuraffa_core.dart';\n"
      '\n'
      "import 'app_router.dart';\n"
      "import 'product_detail_view.dart';\n"
      "import 'signed_in_guard.dart';\n"
      '\n'
      'class AppCompositionImpl implements AppComposition {\n'
      '  const AppCompositionImpl();\n'
      '\n'
      '  @override\n'
      '  SignedInGuard get signedInGuard => const SignedInGuard();\n'
      '\n'
      '  @override\n'
      '  ProductDetailView productDetailView(ProductDetailViewRouteParams params) =>\n'
      '      ProductDetailView(params: params);\n'
      '}\n'
      '\n'
      'Future<void> boot() async {\n'
      '  final ZfaContext context = ZfaContext.root();\n'
      '  final GoRouter router = createAppRouter(\n'
      '    composition: const AppCompositionImpl(),\n'
      '    context: context,\n'
      '    observers: const <NavigatorObserver>[],\n'
      "    initialLocation: '/products/1',\n"
      '    navigatorKey: GlobalKey<NavigatorState>(),\n'
      '  );\n'
      '  final GoRouterNavigationAdapter adapter =\n'
      '      GoRouterNavigationAdapter(router);\n'
      '  final List<Result<void, AppFailure>> results = <Result<void, AppFailure>>[\n'
      '    await adapter.goNamed(\n'
      "      'productDetailView',\n"
      "      pathParameters: const <String, String>{'id': '1'},\n"
      "      queryParameters: const <String, String>{'tab': '2'},\n"
      '      context: context,\n'
      '    ),\n'
      '    await adapter.pushNamed(\n'
      "      'productDetailView',\n"
      "      pathParameters: const <String, String>{'id': '1'},\n"
      '      context: context,\n'
      '    ),\n'
      '    await adapter.replaceNamed(\n'
      "      'productDetailView',\n"
      "      pathParameters: const <String, String>{'id': '1'},\n"
      '      context: context,\n'
      '    ),\n'
      '    await adapter.pop(context),\n'
      '  ];\n'
      '  final ZfaRouteState state = adapter.currentState;\n'
      '  final StreamSubscription<ZfaRouteState> subscription =\n'
      '      adapter.stateStream.listen((_) {});\n'
      '  await subscription.cancel();\n'
      '  await adapter.dispose();\n'
      '  results\n'
      '    ..map((result) => result.isOk || state.matchedLocation.isNotEmpty)\n'
      '    ..toList();\n'
      '}\n',
    );

    // The kernel's own decorator, probed with the exact argument shape the
    // emitter passes. The barrel re-export above proves reachability; this file
    // binds `package:zuraffa_core` by name so a kernel-side constructor change
    // cannot hide behind it.
    File('${lib.path}/kernel_route_probe.dart').writeAsStringSync(
      "import 'package:zuraffa_core/zuraffa_core.dart';\n"
      '\n'
      "import 'signed_in_guard.dart';\n"
      '\n'
      '/// The exact call the emitter makes, against the kernel decorator.\n'
      'const ZfaRoute kernelRouteProbe = ZfaRoute(\n'
      "  path: '/products/:id',\n"
      "  name: 'productDetailView',\n"
      '  middleware: <Type>[SignedInGuard],\n'
      ');\n',
    );

    final pubCache = Platform.environment['PUB_CACHE'];
    final get = await Process.run(
      Platform.resolvedExecutable,
      const ['pub', 'get'],
      workingDirectory: app.path,
      environment: {
        'FLUTTER_ROOT': flutterRoot.path,
        if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
      },
    );
    expect(
      get.exitCode,
      0,
      reason: 'dart pub get failed:\n${get.stdout}\n${get.stderr}',
    );

    final analyze = await Process.run(Platform.resolvedExecutable, const [
      'analyze',
      '--fatal-infos',
    ], workingDirectory: app.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'the emitted route surface does not compile against the emitted '
          'facade and go_router:\n${analyze.stdout}',
    );
  }, timeout: toolchainTimeout);
}

/// A route that exercises every argument the emitter passes to `ZfaRoute`.
const _spec = RouteSpec(
  className: 'ProductDetailView',
  path: '/products/:id',
  pathParameters: {'id': 'String'},
  guards: ['SignedInGuard'],
);

/// The Flutter SDK root, from `FLUTTER_ROOT` or the `flutter` on `PATH`, or
/// `null` when this host has no Flutter SDK.
Directory? _flutterRoot() {
  final fromEnv = Platform.environment['FLUTTER_ROOT'];
  if (fromEnv != null && fromEnv.isNotEmpty) {
    final directory = Directory(fromEnv);
    if (directory.existsSync()) return directory;
  }
  for (final entry in (Platform.environment['PATH'] ?? '').split(':')) {
    if (entry.isEmpty) continue;
    final flutter = File('$entry/flutter');
    if (!flutter.existsSync()) continue;
    final root = Directory(flutter.resolveSymbolicLinksSync()).parent.parent;
    if (File('${root.path}/packages/flutter/pubspec.yaml').existsSync()) {
      return root;
    }
  }
  return null;
}
