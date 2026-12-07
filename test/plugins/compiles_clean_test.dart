import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/controller/controller_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/state/state_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/view/view_plugin.dart';

import '../support/fake_zfa_process_manager.dart';

/// Compiles-clean gate for the pure-Dart v8 emitters (AGENTS.md rule 4).
///
/// The plugin suites assert substrings and `parseString(...).errors.isEmpty` —
/// syntax, never semantics — which is why five emitted-code compile blockers
/// (super-call ordering, `Result.success<…>`, nullable `sliceFor`, non-required
/// `RouteParams`, the self-recursive view getter) all passed CI. This gate runs
/// the real analyzer over the emitters' actual output.
///
/// The emitted units reference the feature's own domain types (the entity, its
/// use case/intents, the concrete state classes zorphy generates, the view
/// widgets and the guards), so the fixture supplies minimal stubs for exactly
/// those and resolves every framework symbol from the real `zuraffa` package.
///
/// **Scope.** The router emitter is excluded: a `GoRoute` builder must return a
/// Flutter `Widget`, so its output cannot be analyzed in this pure-Dart package
/// (which has no Flutter SDK dependency). The five emitters covered here are the
/// ones that produced the reported blockers.
void main() {
  late Directory temp;

  setUp(
    () => temp = Directory.systemTemp.createTempSync('zcg_compiles_clean_'),
  );
  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test(
    'state, controller, view, route-params and route emit compilable Dart',
    () {
      final zuraffaRoot = _zuraffaPackageRoot();
      if (zuraffaRoot == null) {
        markTestSkipped(
          'zuraffa package root not resolvable from package_config.json — '
          'the compiles-clean gate needs the resolved zuraffa dependency',
        );
        return;
      }

      // The positive control (issue #159): the gate keeps one test that really
      // runs the analyzer over the emitted unit, so the fake below can never
      // become the only path this behaviour is checked on.
      final gate = _runGate(
        const LocalZfaProcessManager(),
        temp,
        zuraffaRoot: zuraffaRoot,
      );

      expect(
        gate.pubGet.exitCode,
        0,
        reason: 'dart pub get failed:\n${gate.pubGet.stderr}',
      );
      expect(
        gate.analyze.exitCode,
        0,
        reason: 'emitted output does not compile:\n${gate.analyze.stdout}',
      );
    },
  );

  test(
    'the gate runs end to end on FakeZfaProcessManager, spawning nothing',
    () {
      final fake = FakeZfaProcessManager.succeeding();

      final gate = _runGate(fake, temp, zuraffaRoot: Directory(temp.path));

      // The seam is what makes this suite hermetic: both toolchain steps were
      // issued, in order, in the fixture directory — and no `dart` was spawned.
      expect(fake.commands, [
        [Platform.resolvedExecutable, 'pub', 'get'],
        [Platform.resolvedExecutable, 'analyze'],
      ]);
      expect(
        fake.invocations.map((i) => i.workingDirectory),
        everyElement(temp.path),
      );
      expect(gate.pubGet.exitCode, 0);
      expect(gate.analyze.exitCode, 0);
    },
  );

  test('a failing analyzer answer fails the gate, on the fake too', () {
    final fake = FakeZfaProcessManager(
      onRunSync: (executable, arguments, workingDirectory) =>
          arguments.first == 'analyze'
          ? const ZfaProcessResult(
              exitCode: 1,
              stdout:
                  'lib/fixture.dart:1:1 error - emitted code does not compile',
            )
          : const ZfaProcessResult(exitCode: 0),
    );

    final gate = _runGate(fake, temp, zuraffaRoot: Directory(temp.path));

    expect(gate.pubGet.exitCode, 0);
    expect(gate.analyze.exitCode, 1);
    expect(gate.analyze.stdout, contains('does not compile'));
  });
}

/// The gate's two toolchain steps, run through [processes].
///
/// Split out of the test body so the same steps can be driven by the real
/// manager (the positive control) and by [FakeZfaProcessManager] (the hermetic
/// lane). The order is the contract: dependencies resolve before the analyzer
/// reads the fixture.
({ZfaProcessResult pubGet, ZfaProcessResult analyze}) _runGate(
  ZfaProcessManager processes,
  Directory project, {
  required Directory zuraffaRoot,
}) {
  final lib = Directory('${project.path}/lib')..createSync(recursive: true);
  File('${project.path}/pubspec.yaml').writeAsStringSync(
    'name: zcg_compiles_clean\n'
    'environment:\n'
    '  sdk: ^3.11.0\n'
    'dependencies:\n'
    '  zuraffa:\n'
    '    path: ${zuraffaRoot.path}\n',
  );
  File('${lib.path}/fixture.dart').writeAsStringSync(_fixtureSource());

  final pubCache = Platform.environment['PUB_CACHE'];
  final pubGet = processes.runSync(
    Platform.resolvedExecutable,
    ['pub', 'get'],
    workingDirectory: project.path,
    environment: {
      if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
    },
  );
  final analyze = processes.runSync(Platform.resolvedExecutable, [
    'analyze',
  ], workingDirectory: project.path);
  return (pubGet: pubGet, analyze: analyze);
}

const _feature = VpcFeature(
  entity: 'Product',
  feature: 'product',
  intents: [
    VpcIntent(
      name: 'LoadProduct',
      usecase: 'GetProductUseCase',
      resultType: 'Product',
      slice: 'activeSlice',
    ),
  ],
);

const _route = RouteSpec(
  className: 'ProductDetailView',
  path: '/products/:id',
  pathParameters: {'id': 'String'},
  queryParameters: {'tab': 'int'},
  guards: ['AuthGuard'],
);

/// The combined compilation unit: every pure-Dart emitter's real output plus
/// the feature-specific stubs the generator does not emit.
String _fixtureSource() {
  final parts = <String>[
    StatePlugin().emitDomainState(_feature),
    StatePlugin().emitUiState(_feature),
    ControllerPlugin().emitController(_feature),
    ViewPlugin().emitView(_feature),
    RoutePlugin().emitRouteParams(_route),
    RoutePlugin().emitRoute(_route),
  ];

  final imports = <String>{};
  final body = <String>[];
  for (final part in parts) {
    for (final line in part.split('\n')) {
      if (line.startsWith('import ')) {
        imports.add(line);
      } else {
        body.add(line);
      }
    }
    body.add('');
  }

  return [...imports, '', ...body, _stubs].join('\n');
}

/// Minimal stand-ins for the symbols the generator expects the host app (or a
/// sibling generator) to provide. They carry no behaviour — just the shapes the
/// emitted code touches — so the analyzer can type-check the output.
const _stubs = r'''
// ===== Feature-specific stubs (not emitted by these plugins) =====
class Product {
  const Product();
  static const _Descriptor descriptor = _Descriptor();
}

class _Descriptor {
  const _Descriptor();
  Object principalKeyOf(Product product) => 'id';
}

class ProductDomainState extends ZfaFeatureState implements ZorphyStateBase {}

class ProductUiState implements ZorphyStateBase {
  ProductUiState copyWith({AsyncSlice<Product>? activeSlice}) => this;
  AsyncSlice<Product> get activeSlice =>
      AsyncSlice<Product>.ready(const Product());
  AsyncSlice<void> get submitSlice => AsyncSlice<void>.ready(null);
  ZorphyPatch<Product>? get editDraft => null;
}

class GetProductUseCase {
  Future<Result<Product, AppFailure>> call(
    LoadProductIntent intent,
    ZfaContext ctx,
  ) async => Result<Product, AppFailure>.success(const Product());
}

class LoadProductIntent implements ZorphyIntentBase {
  const LoadProductIntent();
}

class AuthGuard extends ZuraffaRouteGuard {
  @override
  Future<bool> canActivate(ZuraffaRouteState state) async => true;
  @override
  String onRejected(ZuraffaRouteState state) => '/';
}
''';

/// Resolves the `zuraffa` package root from this package's resolved
/// `package_config.json`, or `null` when it cannot be found.
///
/// A hosted `zuraffa` dependency resolves straight from its own
/// `package_config.json` entry. In the monorepo git checkout the generator
/// consumes, `zuraffa` is not a direct dependency — it is the parent of the
/// `zuraffa_core` checkout — so that layout is the fallback. When neither
/// resolves, the caller decides: the gate must hold in CI, never silently skip.
Directory? _zuraffaPackageRoot() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;

  String? rootUriFor(String name) {
    for (final entry in packages) {
      if (entry is Map && entry['name'] == name) {
        return entry['rootUri'] as String?;
      }
    }
    return null;
  }

  Directory? asDirectory(String? uri) {
    if (uri == null) return null;
    var path = uri;
    if (path.startsWith('file://')) {
      path = path.substring('file://'.length);
    }
    final dir = Directory(path);
    return dir.existsSync() ? dir : null;
  }

  // A hosted `zuraffa` dependency: its own package_config entry.
  final direct = asDirectory(rootUriFor('zuraffa'));
  if (direct != null && _isZuraffaPackage(direct)) return direct;

  // The monorepo git checkout: `zuraffa` is the parent of `zuraffa_core`. The
  // parent must actually BE the package — a hosted `zuraffa_core` has a parent
  // too (the pub cache directory), which exists but is no package at all, and
  // a `path:` dependency on it fails `dart pub get` with a confusing
  // "No pubspec.yaml found for package zuraffa".
  final coreRoot = asDirectory(rootUriFor('zuraffa_core'));
  if (coreRoot != null && _isZuraffaPackage(coreRoot.parent)) {
    return coreRoot.parent;
  }
  return null;
}

/// Whether [dir] is the `zuraffa` package itself — a `pubspec.yaml` declaring
/// `name: zuraffa`. Existence of the directory is not enough.
bool _isZuraffaPackage(Directory dir) {
  final pubspec = File('${dir.path}/pubspec.yaml');
  if (!pubspec.existsSync()) return false;
  return pubspec.readAsStringSync().contains(
    RegExp(r'^name:\s*zuraffa\s*$', multiLine: true),
  );
}
