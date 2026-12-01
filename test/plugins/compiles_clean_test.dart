import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/controller/controller_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/route/route_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/state/state_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/view/view_plugin.dart';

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

      final temp = Directory.systemTemp.createTempSync('zcg_compiles_clean_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });

      final lib = Directory('${temp.path}/lib')..createSync(recursive: true);
      File('${temp.path}/pubspec.yaml').writeAsStringSync(
        'name: zcg_compiles_clean\n'
        'environment:\n'
        '  sdk: ^3.11.0\n'
        'dependencies:\n'
        '  zuraffa:\n'
        '    path: ${zuraffaRoot.path}\n',
      );
      File('${lib.path}/fixture.dart').writeAsStringSync(_fixtureSource());

      final pubCache = Platform.environment['PUB_CACHE'];
      final get = Process.runSync(
        Platform.resolvedExecutable,
        ['pub', 'get', '--offline'],
        workingDirectory: temp.path,
        environment: {
          if (pubCache != null && pubCache.isNotEmpty) 'PUB_CACHE': pubCache,
        },
      );
      expect(
        get.exitCode,
        0,
        reason: 'dart pub get --offline failed:\n${get.stderr}',
      );

      final analyze = Process.runSync(Platform.resolvedExecutable, [
        'analyze',
      ], workingDirectory: temp.path);
      expect(
        analyze.exitCode,
        0,
        reason: 'emitted output does not compile:\n${analyze.stdout}',
      );
    },
  );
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
/// `package_config.json` (the parent of the `zuraffa_core` git checkout), or
/// `null` when it cannot be found.
Directory? _zuraffaPackageRoot() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;
  String? coreRoot;
  for (final entry in packages) {
    if (entry is Map && entry['name'] == 'zuraffa_core') {
      coreRoot = entry['rootUri'] as String?;
      break;
    }
  }
  if (coreRoot == null) return null;
  var uri = coreRoot;
  if (uri.startsWith('file://')) {
    uri = uri.substring('file://'.length);
  }
  // zuraffa_core lives at <zuraffa-root>/zuraffa_core.
  final root = Directory(uri).parent;
  return root.existsSync() ? root : null;
}
