import 'dart:io';

import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/shared/spec_library.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';

/// Compiles-clean gate for the route emitter (AGENTS.md rule 4/rule 15,
/// issue #125).
///
/// The route plugin's per-plugin suite asserts substrings and
/// `parseString(...).errors.isEmpty` — syntax, never semantics — so
/// `ZfaRoute(path: path, name: name)` passed CI while `ZfaRoute` in
/// `zuraffa_core` took one positional argument and had no `name` at all: every
/// generated route definition in the fleet was uncompilable, and nothing
/// noticed because no app annotates with `@ZfaRoute` yet.
///
/// Two tests, because the surface has two halves:
///
///  1. the **kernel decorator** the emitter calls, probed by name with the
///     emitter's exact argument shape — this must run on every commit, and it
///     catches the drift the gate was built for;
///  2. the **route runtime** the emitted surface also names — `RouteParams`,
///     `ZuraffaRouteState`, `ZuraffaRouteGuard`. The v8 stack has no such types
///     yet (`zuraffa_core` publishes only `ZfaRoute`; the emitted `zuraffa`
///     facade re-exports the kernel allowlist, which carries no route runtime),
///     so this half is skipped rather than silently dropped: the code stays
///     here, the reason names the missing types, and the gate starts judging
///     the moment the kernel ships them.
void main() {
  late Directory temp;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('zcg_route_compiles_');
    final lib = Directory('${temp.path}/lib')..createSync(recursive: true);
    File('${temp.path}/pubspec.yaml').writeAsStringSync(
      'name: zcg_route_compiles\n'
      'environment:\n'
      '  sdk: ^3.11.0\n'
      'dependencies:\n'
      // The gate resolves the kernel by name: `zuraffa` re-exports a curated
      // allowlist of it, and a facade would hide a kernel/value mismatch.
      '  zuraffa_core: ^8.0.0-dev.12\n',
    );
    expect(lib.existsSync(), isTrue);
  });

  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test('the kernel decorator takes the exact arguments the emitter passes', () {
    final lib = Directory('${temp.path}/lib');

    // The one symbol the emission legitimately leaves to the app: the guard the
    // route declares. Everything else in the probe must resolve against the
    // kernel itself.
    File('${lib.path}/signed_in_guard.dart').writeAsStringSync(
      '/// The app-side guard the route declares.\n'
      'class SignedInGuard {\n'
      '  const SignedInGuard();\n'
      '}\n',
    );

    // `RoutePlugin` emits `ZfaRoute(path: path, name: name, middleware: [...])`
    // — this is that call, verbatim, against the kernel's own declaration.
    File('${lib.path}/kernel_route_probe.dart').writeAsStringSync(
      "import 'package:zuraffa_core/zuraffa_core.dart';\n"
      '\n'
      "import 'signed_in_guard.dart';\n"
      '\n'
      '/// The exact call the emitter makes, against the kernel declaration.\n'
      'const ZfaRoute kernelRouteProbe = ZfaRoute(\n'
      "  path: '/products/:id',\n"
      "  name: 'productDetailView',\n"
      '  middleware: <Type>[SignedInGuard],\n'
      ');\n',
    );

    _expectAnalyzesClean(temp);
  });

  test(
    'the emitted route surface compiles against the v8 route runtime',
    () {
      final lib = Directory('${temp.path}/lib');
      final plugin = RoutePlugin();

      // The three units the emitter produces for one route, assembled into one
      // library: typed params, the definition carrying `ZfaRoute(...)`, and the
      // guard adapter. They are emitted together here because the definition
      // references both siblings and neither emitted unit imports the others.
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

      File('${lib.path}/signed_in_guard.dart').writeAsStringSync(
        "import 'package:zuraffa/zuraffa.dart';\n"
        '\n'
        '/// The app-side guard the route declares.\n'
        'class SignedInGuard {\n'
        '  const SignedInGuard();\n'
        '\n'
        '  Future<bool> canActivate(ZuraffaRouteState state) async => true;\n'
        '}\n',
      );

      _expectAnalyzesClean(temp);
    },
    skip:
        'The emitted surface names `RouteParams`, `ZuraffaRouteState` and '
        '`ZuraffaRouteGuard`, and the v8 stack defines none of them: '
        '`zuraffa_core` publishes only the `ZfaRoute` decorator (probed above, '
        'which passes), and the `zuraffa` facade re-exports the kernel '
        'allowlist. The route runtime has to land in the kernel — as the '
        'zorphy value the router boundary needs, per the #2259 ruling that '
        'Layer 1 owns the model — before this half can compile. Tracked in '
        'arrrrny/zuraffa_core#189; the probe above stays mandatory so the '
        'decorator itself can never drift again.',
  );
}

/// `dart pub get` then `dart analyze` in [project], asserting both succeed.
void _expectAnalyzesClean(Directory project) {
  final pubCache = Platform.environment['PUB_CACHE'];
  final get = Process.runSync(
    Platform.resolvedExecutable,
    ['pub', 'get'],
    workingDirectory: project.path,
    environment: {
      if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
    },
  );
  expect(get.exitCode, 0, reason: 'dart pub get failed:\n${get.stderr}');

  final analyze = Process.runSync(Platform.resolvedExecutable, [
    'analyze',
  ], workingDirectory: project.path);
  expect(
    analyze.exitCode,
    0,
    reason: 'the emitted route surface does not compile:\n${analyze.stdout}',
  );
}

/// A route that exercises every argument the emitter passes to `ZfaRoute`.
const _spec = RouteSpec(
  className: 'ProductDetailView',
  path: '/products/:id',
  pathParameters: {'id': 'String'},
  guards: ['SignedInGuard'],
);
