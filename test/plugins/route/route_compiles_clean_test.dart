import 'package:zuraffa_codegen/src/version.dart';

import 'dart:io';

import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/route_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';
import 'package:zuraffa_codegen/src/self_host/flutter_navigation.dart';

import '../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the route emitter (AGENTS.md rules 4 and 15 /
/// arrrrny/zuraffa_codegen#125, #239, #551, #769).
///
/// The route plugin's per-plugin suite asserts substrings and
/// `parseString(...).errors.isEmpty` — syntax, never semantics. This gate
/// writes the emitter's real output into a throwaway Flutter workspace with a
/// real `pubspec.yaml`, resolves the real Flutter SDK, the kernel and the
/// emitted `zuraffa_flutter` navigation engine, and runs
/// `dart analyze --fatal-infos` over it.
///
/// What it pins (issues #551 and #769):
///
/// - `<View>RouteParams extends ZfaRouteParams` and the `@ZfaRoute`
///   definition, against the kernel's route contract;
/// - `<View>Guard extends ZfaRouteGuard` with `ZfaContext`-bearing members and
///   constructor-injected guards;
/// - `createAppRouter(...)` returning `ZfaAppRouter` over
///   `ZfaRouterDelegate` / `ZfaRouteInformationParser`, with zero `go_router`;
/// - the strict `<Args>.fromState` deep-link decode and the guard redirect.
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
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from package_config.json — '
        'the compiles-clean gate needs the resolved kernel',
      );
      return;
    }
    final temp = Directory.systemTemp.createTempSync('zcg_route_compiles_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    // The emitted zuraffa_flutter: the navigation engine plus the barrel the
    // app router imports. It is a real package so `package:zuraffa_flutter/`
    // resolves exactly as a consumer receives it.
    final layer3 = Directory('${temp.path}/zuraffa_flutter')..createSync();
    File('${layer3.path}/pubspec.yaml').writeAsStringSync(
      'name: zuraffa_flutter\n'
      'publish_to: none\n'
      'environment:\n'
      '  sdk: $emittedSdkConstraint\n'
      'dependencies:\n'
      '  flutter:\n'
      '    sdk: flutter\n'
      '  zuraffa: ^8.0.0-dev.38\n',
    );
    final layer3Lib = Directory('${layer3.path}/lib')..createSync();
    final navigation = flutterNavigationFiles().single;
    File('${layer3Lib.path}/zuraffa_flutter.dart').writeAsStringSync(
      "export 'package:zuraffa/zuraffa.dart';\n"
      "export 'src/navigation/zfa_navigation.dart';\n",
    );
    // Issue #1865: the facade is a parent plus part siblings, each <=600 LOC.
    // Write all of them (parent + parts with the `part of` edge) so the
    // compiles-clean gate analyzes the real split, not a single-file rebuild.
    File('${layer3.path}/${navigation.path}')
      ..createSync(recursive: true)
      ..writeAsStringSync(CodeBuilderFactory.emit(navigation.split.parent));
    for (final part in navigation.split.parts) {
      File('${layer3.path}/${part.path}')
        ..createSync(recursive: true)
        ..writeAsStringSync(
          "part of 'zfa_navigation.dart';\n\n"
          '${CodeBuilderFactory.emit(navigation.split.partLibrary(part))}',
        );
    }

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
      '  zuraffa_core: ^8.0.0-dev.38\n'
      '  zuraffa_flutter:\n'
      '    path: ../zuraffa_flutter\n'
      'dependency_overrides:\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n',
    );

    final lib = Directory('${app.path}/lib')..createSync(recursive: true);

    // One library assembling every unit the emitter produces for one route:
    // typed params, the definition carrying `ZfaRoute(...)`, the guard adapter
    // and the router (composition and `createAppRouter`).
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
              Directive.import(SpecUrls.zuraffaFlutter),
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

    // The view the composition builds.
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
      "import 'package:zuraffa_flutter/zuraffa_flutter.dart';\n"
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
      '  final ZfaAppRouter router = createAppRouter(\n'
      '    composition: const AppCompositionImpl(),\n'
      '    context: context,\n'
      '    observers: const <NavigatorObserver>[],\n'
      "    initialLocation: '/products/1',\n"
      '    navigatorKey: GlobalKey<NavigatorState>(),\n'
      '  );\n'
      '  final ZfaNavigationPort port = router.navigationPort;\n'
      '  final List<Result<void, AppFailure>> results = <Result<void, AppFailure>>[\n'
      '    await port.goNamed(\n'
      "      'productDetailView',\n"
      "      pathParameters: const <String, String>{'id': '1'},\n"
      "      queryParameters: const <String, String>{'tab': '2'},\n"
      '      context: context,\n'
      '    ),\n'
      '    await port.pushNamed(\n'
      "      'productDetailView',\n"
      "      pathParameters: const <String, String>{'id': '1'},\n"
      '      context: context,\n'
      '    ),\n'
      '    await port.replaceNamed(\n'
      "      'productDetailView',\n"
      "      pathParameters: const <String, String>{'id': '1'},\n"
      '      context: context,\n'
      '    ),\n'
      '    await port.pop(context),\n'
      '  ];\n'
      '  final ZfaRouteState state = port.currentState;\n'
      '  final StreamSubscription<ZfaRouteState> subscription =\n'
      '      port.stateStream.listen((_) {});\n'
      '  await subscription.cancel();\n'
      '  await port.dispose();\n'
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
          'facade and navigation engine:\n${analyze.stdout}',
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
