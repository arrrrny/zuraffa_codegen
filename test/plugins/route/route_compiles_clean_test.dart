import 'dart:convert';
import 'dart:io';

import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';

/// Compiles-clean gate for the route emitter (AGENTS.md rule 4 / issue #125).
///
/// The route plugin's per-plugin suite asserts substrings and
/// `parseString(...).errors.isEmpty` — syntax, never semantics — so
/// `ZfaRoute(path: path, name: name)` passed CI while `ZfaRoute` in
/// `zuraffa_core` took one positional argument and had no `name` at all: every
/// generated route definition in the fleet was uncompilable, and nothing
/// noticed because no app annotates with `@ZfaRoute` yet.
///
/// This gate writes the emitted route surface into a real package that depends
/// on `zuraffa_core` and runs `dart analyze` over it, so the annotation's
/// constructor and the emitter's call shape cannot drift again.
void main() {
  test('emitted route surface compiles against the kernel annotation', () {
    final zuraffaRoot = _zuraffaPackageRoot();
    if (zuraffaRoot == null) {
      markTestSkipped(
        'zuraffa package root not resolvable from package_config.json — the '
        'compiles-clean gate needs the resolved zuraffa dependency',
      );
      return;
    }

    final temp = Directory.systemTemp.createTempSync('zcg_route_compiles_');
    addTearDown(() {
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });

    final lib = Directory('${temp.path}/lib')..createSync(recursive: true);
    File('${temp.path}/pubspec.yaml').writeAsStringSync(
      'name: zcg_route_compiles\n'
      'environment:\n'
      '  sdk: ^3.11.0\n'
      'dependencies:\n'
      '  zuraffa:\n'
      '    path: ${zuraffaRoot.path}\n'
      // `ZfaRoute` is Layer 1's decorator: `zuraffa` re-exports the kernel, but
      // the fixture declares it directly so the gate resolves the exact version
      // whose constructor it is proving.
      '  zuraffa_core: ^8.0.0-dev.12\n',
    );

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
    // route declares. Everything else in the output must resolve against the
    // kernel itself.
    File('${lib.path}/signed_in_guard.dart').writeAsStringSync(
      "import 'package:zuraffa/zuraffa.dart';\n"
      "\n"
      "/// The app-side guard the route declares.\n"
      "class SignedInGuard {\n"
      "  const SignedInGuard();\n"
      "\n"
      "  Future<bool> canActivate(ZuraffaRouteState state) async => true;\n"
      "}\n",
    );

    // The kernel's own decorator, probed with the exact argument shape the
    // emitter passes. `zuraffa` re-exports the kernel, but a generated file that
    // reached `zuraffa`'s legacy pre-v8 annotation would hide a kernel/value
    // mismatch, so this file binds `package:zuraffa_core` by name.
    File('${lib.path}/kernel_route_probe.dart').writeAsStringSync(
      "import 'package:zuraffa_core/zuraffa_core.dart';\n"
      "\n"
      "import 'signed_in_guard.dart';\n"
      "\n"
      "/// The exact call the emitter makes, against the kernel's decorator.\n"
      "const ZfaRoute kernelRouteProbe = ZfaRoute(\n"
      "  path: '/products/:id',\n"
      "  name: 'productDetailView',\n"
      "  middleware: <Type>[SignedInGuard],\n"
      ");\n",
    );

    final pubCache = Platform.environment['PUB_CACHE'];
    final get = Process.runSync(
      Platform.resolvedExecutable,
      ['pub', 'get'],
      workingDirectory: temp.path,
      environment: {
        if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
      },
    );
    expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

    final analyze = Process.runSync(Platform.resolvedExecutable, [
      'analyze',
    ], workingDirectory: temp.path);
    expect(
      analyze.exitCode,
      0,
      reason: 'emitted route does not compile:\n${analyze.stdout}',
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

/// Resolves the `zuraffa` package root from this package's `package_config`.
Directory? _zuraffaPackageRoot() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync()) as Map<String, Object?>;
  final packages = decoded['packages'] as List<Object?>? ?? const <Object?>[];
  for (final entry in packages) {
    final package = entry as Map<String, Object?>;
    if (package['name'] != 'zuraffa') continue;
    final rootUri = package['rootUri'] as String?;
    if (rootUri == null) return null;
    final base = config.parent.parent.uri;
    final resolved = base.resolve(rootUri);
    if (resolved.scheme != 'file') return null;
    return Directory.fromUri(resolved);
  }
  return null;
}
