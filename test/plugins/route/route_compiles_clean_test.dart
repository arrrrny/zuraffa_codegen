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

  test('the emitted route/route_params/route_args for a scalar route compile '
      'as siblings with a concrete schema (issues #2154: dollar-prefixed spec, '
      'route_params import, strict fromState)', () async {
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from '
        'package_config.json',
      );
      return;
    }
    final temp = Directory.systemTemp.createTempSync('zcg_route_emitted_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    final lib = Directory('${temp.path}/lib')..createSync();

    File('${temp.path}/pubspec.yaml').writeAsStringSync(
      'name: zcg_route_emitted\n'
      'publish_to: none\n'
      'environment:\n'
      '  sdk: $emittedSdkConstraint\n'
      'dependencies:\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n',
    );

    // A route with an int query scalar: exercises the $-prefixed abstract
    // spec, the _routeArg parser, the strict fromState, and the route ->
    // route_params sibling import, compiled together with the concrete
    // sibling zorphy generates into the part.
    const route = RouteSpec(
      className: 'ProductDetailView',
      path: '/products/:id',
      pathParameters: {'id': 'String'},
      queryParameters: {'tab': 'int'},
    );
    final plugin = RoutePlugin();
    // Target the dev.68 umbrella surface: from dev.72 the umbrella hides
    // zorphy_annotation.Field and the root imports the annotation package
    // directly (an unrelated #1988 nuance that would trip --fatal-infos here).
    // The #2154 semantic content (the $-spec, the _routeArg parser, the strict
    // fromState, the route_params sibling import, the concrete sibling) is
    // identical across that boundary; the version gating itself is covered by
    // the #1988 unit tests.
    File('${lib.path}/product_detail_route_params.zfa.dart')
        .writeAsStringSync(plugin.emitRouteParams(route));
    File('${lib.path}/product_detail_route.zfa.dart')
        .writeAsStringSync(plugin.emitRoute(route, stem: 'product_detail'));
    File('${lib.path}/product_detail_route_args.zfa.dart').writeAsStringSync(
      plugin.emitRouteArgs(
        route,
        stem: 'product_detail',
        coreVersion: '8.0.0-dev.68',
      ),
    );
    // The concrete sibling zorphy generates into the part; it extends the
    // $-prefixed abstract and provides the fromWire the abstract's fromState
    // decodes through — a non-$ abstract would collide with this class name.
    File(
      '${lib.path}/product_detail_route_args.zfa.zorphy.dart',
    ).writeAsStringSync(
      "part of 'product_detail_route_args.zfa.dart';\n"
      '\n'
      'class ProductDetailViewArgs extends \$ProductDetailViewArgs {\n'
      '  ProductDetailViewArgs({required super.id, required super.tab});\n'
      '\n'
      '  static ProductDetailViewArgs fromWire(Map<String, Object?> json) =>\n'
      '      ProductDetailViewArgs(\n'
      "        id: json['id']! as String,\n"
      "        tab: json['tab']! as int,\n"
      '      );\n'
      '}\n',
    );

    final get = await Process.run(Platform.resolvedExecutable, [
      'pub',
      'get',
      '--offline',
    ], workingDirectory: temp.path);
    expect(
      get.exitCode,
      0,
      reason: 'dart pub get failed:\n${get.stdout}\n${get.stderr}',
    );
    final ana = await Process.run(Platform.resolvedExecutable, [
      'analyze',
      '--fatal-infos',
      'lib',
    ], workingDirectory: temp.path);
    expect(
      ana.exitCode,
      0,
      reason:
          'the emitted route/route_params/route_args do not compile as '
          'siblings with a concrete schema:\n${ana.stdout}\n${ana.stderr}',
    );
  }, timeout: toolchainTimeout);

  // Behavioral regression for the review finding on #2391: the args-schema
  // fromState used to strip the nullable suffix and throw (→ NotFoundRoute
  // 404) when a nullable scalar was absent, while RouteParams._read yielded
  // null. This runs the REAL emitted schema against a concrete zorphy-style
  // sibling and asserts absent→null, present→parsed, non-nullable→still throws.
  test('the args schema fromState yields null for an absent nullable scalar, '
      'parses present values, and keeps non-nullables strict (issue #2154 '
      'review)', () async {
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from package_config.json',
      );
      return;
    }
    final temp = Directory.systemTemp.createTempSync('zcg_schema_nullable_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
    final lib = Directory('${temp.path}/lib')..createSync();
    final bin = Directory('${temp.path}/bin')..createSync();

    File('${temp.path}/pubspec.yaml').writeAsStringSync(
      'name: zcg_schema_nullable\n'
      'publish_to: none\n'
      'environment:\n'
      '  sdk: $emittedSdkConstraint\n'
      'dependencies:\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n',
    );

    // Nullable schema: int?/double?/bool? query params — the fromState path
    // that used to throw on an absent nullable.
    const nullableRoute = RouteSpec(
      className: 'SettingsView',
      path: '/settings',
      queryParameters: {'retry': 'int?', 'ratio': 'double?', 'flag': 'bool?'},
    );
    File('${lib.path}/settings_route_args.zfa.dart').writeAsStringSync(
      RoutePlugin().emitRouteArgs(
        nullableRoute,
        stem: 'settings',
        coreVersion: '8.0.0-dev.68',
      ),
    );
    // The concrete sibling zorphy generates into the part: a nullable field
    // yields null when the decoded map value is null, else the typed value.
    File('${lib.path}/settings_route_args.zfa.zorphy.dart').writeAsStringSync(
      "part of 'settings_route_args.zfa.dart';\n"
      '\n'
      'class SettingsViewArgs extends \$SettingsViewArgs {\n'
      '  SettingsViewArgs({required super.retry, required super.ratio, required super.flag});\n'
      '\n'
      '  static SettingsViewArgs fromWire(Map<String, Object?> json) => SettingsViewArgs(\n'
      "    retry: json['retry'] as int?,\n"
      "    ratio: json['ratio'] as double?,\n"
      "    flag: json['flag'] as bool?,\n"
      '  );\n'
      '}\n',
    );

    // Non-nullable control: strict — an absent required int must still throw.
    const countRoute = RouteSpec(
      className: 'CountView',
      path: '/count',
      queryParameters: {'count': 'int'},
    );
    File('${lib.path}/count_route_args.zfa.dart').writeAsStringSync(
      RoutePlugin().emitRouteArgs(
        countRoute,
        stem: 'count',
        coreVersion: '8.0.0-dev.68',
      ),
    );
    File('${lib.path}/count_route_args.zfa.zorphy.dart').writeAsStringSync(
      "part of 'count_route_args.zfa.dart';\n"
      '\n'
      'class CountViewArgs extends \$CountViewArgs {\n'
      '  CountViewArgs({required super.count});\n'
      '\n'
      '  static CountViewArgs fromWire(Map<String, Object?> json) =>\n'
      "      CountViewArgs(count: json['count'] as int);\n"
      '}\n',
    );

    File('${bin.path}/runner.dart').writeAsStringSync(r'''
import 'dart:io';

import 'package:zuraffa_core/zuraffa_core.dart';

import '../lib/settings_route_args.zfa.dart';
import '../lib/count_route_args.zfa.dart';

void fail(String message) {
  stderr.writeln('FAIL: $message');
  exit(1);
}

ZfaRouteState state(Map<String, String> query) => ZfaRouteState(
      location: '/',
      path: '/',
      matchedLocation: '/',
      queryParameters: query,
    );

void main() {
  // The fix: an absent nullable yields null, no throw (was: boundaryViolation
  // → NotFoundRoute 404).
  final absent = $SettingsViewArgs.fromState(
    state: state(const <String, String>{}),
  );
  if (absent.retry != null || absent.ratio != null || absent.flag != null) {
    fail('absent nullable should be null, got retry=${absent.retry} '
        'ratio=${absent.ratio} flag=${absent.flag}');
  }

  // No regression: present nullable still parses.
  final present = $SettingsViewArgs.fromState(
    state: state(const {'retry': '5', 'ratio': '1.5', 'flag': 'true'}),
  );
  if (present.retry != 5 || present.ratio != 1.5 || present.flag != true) {
    fail('present nullable should parse, got retry=${present.retry} '
        'ratio=${present.ratio} flag=${present.flag}');
  }

  // No regression: non-nullable absent still throws (strict 404 preserved).
  var threw = false;
  try {
    $CountViewArgs.fromState(state: state(const <String, String>{}));
  } catch (_) {
    threw = true;
  }
  if (!threw) fail('non-nullable absent did not throw (strictness lost)');

  print('OK: nullable absent->null, present->parsed, non-nullable absent->throws');
}
''');

    final get = await Process.run(Platform.resolvedExecutable, [
      'pub',
      'get',
      '--offline',
    ], workingDirectory: temp.path);
    expect(
      get.exitCode,
      0,
      reason: 'dart pub get failed:\n${get.stdout}\n${get.stderr}',
    );

    final run = await Process.run(Platform.resolvedExecutable, [
      'run',
      'bin/runner.dart',
    ], workingDirectory: temp.path);
    expect(
      run.exitCode,
      0,
      reason:
          'the emitted schema fromState did not behave correctly:\n'
          'stdout:\n${run.stdout}\nstderr:\n${run.stderr}',
    );
    expect(run.stdout, contains('OK:'));
  }, timeout: toolchainTimeout);
}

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
