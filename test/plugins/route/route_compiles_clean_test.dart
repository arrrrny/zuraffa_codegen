import 'dart:convert';
import 'dart:io';

import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

/// Compiles-clean gate for the route emitter (AGENTS.md rules 4 and 15 /
/// arrrrny/zuraffa_codegen#125, #239).
///
/// The route plugin's per-plugin suite asserts substrings and
/// `parseString(...).errors.isEmpty` — syntax, never semantics — so
/// `ZfaRoute(path: path, name: name)` passed CI while `ZfaRoute` in
/// `zuraffa_core` took one positional argument and had no `name` at all: every
/// generated route definition in the fleet was uncompilable, and nothing
/// noticed because no app annotates with `@ZfaRoute` yet.
///
/// **What this gate analyzes, and why it is the emitted facade (#239).** The
/// route surface is app-facing Layer 3 code: it names `ZfaRoute` (kernel
/// decorator), plus `ZuraffaRouteState`, `ZuraffaRouteGuard` and `RouteParams`
/// (the facade's own route runtime, `lib/src/route/route_runtime.dart`). The
/// gate therefore builds the facade the generator emits and compiles a consumer
/// that imports **only** `package:zuraffa/zuraffa.dart` against it — the same
/// shape `test/self_host/zuraffa_facade_consumer_compiles_clean_test.dart`
/// uses. That is what makes the assertion falsifiable in both directions: a
/// barrel that stops re-exporting `ZfaRoute`, and a route runtime that drops a
/// guard contract the emitter names, each fail here. Analyzing a *published*
/// `zuraffa` would instead measure whatever the last release happened to carry
/// — the pre-v8 hand-written package this generator has already replaced, whose
/// route annotation surface `8.0.0-dev.13+` does not have at all.
///
/// A direct `package:zuraffa_core` probe stays alongside it, with the exact
/// argument shape the emitter passes, so a kernel-side constructor drift cannot
/// hide behind the facade's re-export.
void main() {
  test('the emitted route surface compiles against the emitted facade', () {
    final coreRoot = _zuraffaCorePackageRoot();
    if (coreRoot == null) {
      markTestSkipped(
        'zuraffa_core package root not resolvable from package_config.json — '
        'the compiles-clean gate needs the resolved zuraffa_core dependency',
      );
      return;
    }

    final manifest = ManifestReader(
      coreBarrelPath: '${coreRoot.path}/lib/zuraffa_core.dart',
    ).read();

    final temp = Directory.systemTemp.createTempSync('zcg_route_compiles_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    // The facade the generator emits — the package the route surface targets.
    final facade = Directory('${temp.path}/zuraffa')..createSync();
    for (final op in ZuraffaPackageEmitter().emit(manifest)) {
      final file = File('${facade.path}/${op.path}');
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(op.content!);
    }
    _overrideCore(facade, coreRoot);

    // A consumer application: the emitted route surface plus the app-side
    // guard and stub the generator legitimately does not emit.
    final app = Directory('${temp.path}/app')..createSync();
    File('${app.path}/pubspec.yaml').writeAsStringSync(
      'name: zcg_route_compiles\n'
      'publish_to: none\n'
      'environment:\n'
      '  sdk: ^3.11.0\n'
      'dependencies:\n'
      '  zuraffa:\n'
      '    path: ${facade.path}\n'
      // Named directly by the kernel probe below, so it is a real dependency.
      '  zuraffa_core: ^${manifest.coreVersion}\n'
      'dependency_overrides:\n'
      '  zuraffa_core:\n'
      '    path: ${coreRoot.path}\n',
    );

    final lib = Directory('${app.path}/lib')..createSync(recursive: true);

    // The three units the emitter produces for one route, assembled into one
    // library: typed params, the definition carrying `ZfaRoute(...)`, and the
    // guard adapter. They are emitted together here because the definition
    // references both siblings and neither emitted unit imports the others.
    final plugin = RoutePlugin();
    File('${lib.path}/product_detail_route.dart').writeAsStringSync(
      CodeBuilderFactory.emit(
        Library(
          (b) => b
            ..directives.addAll([
              Directive.import(SpecUrls.zuraffa),
              Directive.import('signed_in_guard.dart'),
            ])
            ..body.addAll([
              plugin.routeParamsClass(_spec),
              plugin.routeDefinition(_spec),
              plugin.guardedActivationClass(_spec),
            ]),
        ),
      ),
    );

    // The one symbol the emission legitimately leaves to the app: the guard the
    // route declares. It is written against the facade barrel alone, so the
    // guard contract (`ZuraffaRouteGuard` / `ZuraffaRouteState`) has to be
    // reachable through `package:zuraffa` for this to compile.
    File('${lib.path}/signed_in_guard.dart').writeAsStringSync(
      "import 'package:zuraffa/zuraffa.dart';\n"
      '\n'
      '/// The app-side guard the route declares.\n'
      'class SignedInGuard extends ZuraffaRouteGuard {\n'
      '  SignedInGuard();\n'
      '\n'
      '  @override\n'
      '  Future<bool> canActivate(ZuraffaRouteState state) async => true;\n'
      '\n'
      '  @override\n'
      '  String onRejected(ZuraffaRouteState state) => "/";\n'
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
    final get = Process.runSync(
      Platform.resolvedExecutable,
      ['pub', 'get'],
      workingDirectory: app.path,
      environment: {
        if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
      },
    );
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

    final analyze = Process.runSync(Platform.resolvedExecutable, [
      'analyze',
      '--fatal-infos',
    ], workingDirectory: app.path);
    expect(
      analyze.exitCode,
      0,
      reason:
          'the emitted route surface does not compile against the emitted '
          'facade:\n${analyze.stdout}',
    );
  });
}

/// A route that exercises every argument the emitter passes to `ZfaRoute`.
const _spec = RouteSpec(
  className: 'ProductDetailView',
  path: '/products/:id',
  pathParameters: {'id': 'String'},
  guards: ['SignedInGuard'],
);

/// Appends a `dependency_overrides` block resolving `zuraffa_core` to
/// [coreRoot] in the emitted facade's pubspec, so the gate measures the emitted
/// code against the kernel the manifest was read from.
void _overrideCore(Directory facade, Directory coreRoot) {
  final pubspec = File('${facade.path}/pubspec.yaml');
  pubspec.writeAsStringSync(
    '${pubspec.readAsStringSync()}'
    'dependency_overrides:\n'
    '  zuraffa_core:\n'
    '    path: ${coreRoot.path}\n',
  );
}

/// Resolves the `zuraffa_core` package root from this package's resolved
/// `package_config.json`, or `null` when it cannot be found.
Directory? _zuraffaCorePackageRoot() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  try {
    final decoded = jsonDecode(config.readAsStringSync());
    if (decoded is! Map) return null;
    final packages = decoded['packages'];
    if (packages is! List) return null;
    for (final entry in packages) {
      if (entry is Map && entry['name'] == 'zuraffa_core') {
        final uri = entry['rootUri'] as String?;
        if (uri == null) return null;
        final base = config.parent.parent.uri;
        final resolved = base.resolve(uri);
        if (resolved.scheme != 'file') return null;
        final dir = Directory.fromUri(resolved);
        return dir.existsSync() ? dir : null;
      }
    }
  } on FormatException {
    return null;
  }
  return null;
}
