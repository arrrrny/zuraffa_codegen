import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/di/di_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/version.dart';

import '../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the v8 DI emitter (AGENTS.md rules 4 and 15,
/// zuraffa_codegen#500).
///
/// The unit suite asserts what the emitter *says*. This gate writes the
/// emitter's real output into a throwaway package that resolves the real
/// `zuraffa_core`, copies the zorphy-CLI-generated `Product` entity and the
/// generated `ProductRepository` contract beside it, and runs
/// `dart analyze --fatal-infos` over the result.
///
/// The issue's repro is exactly this shape: `zfa make repository:PoolTask
/// --only` then `zfa make di:PoolTask --only` emitted a generic
/// `registry.register<T>(…)` against a non-generic kernel method, referenced
/// `PoolTask`, the repository and two datasources with no imports, and bound a
/// repository from data sources no step had generated. The analyzed tree below
/// is that repro with `Product` in place of `PoolTask`, so every one of the
/// three regressions is a red gate, not a substring nobody checked.
void main() {
  late Directory project;

  setUp(() {
    project = Directory.systemTemp.createTempSync('zcg_di_compiles_');
  });

  tearDown(() {
    if (project.existsSync()) project.deleteSync(recursive: true);
  });

  test(
    'the emitted DI module compiles against the real zuraffa_core',
    () async {
      final coreRoot = zuraffaCorePackageRoot();
      if (coreRoot == null) {
        markTestSkipped(
          'zuraffa_core package root not resolvable from package_config.json '
          '— the compiles-clean gate needs the resolved zuraffa_core '
          'dependency',
        );
        return;
      }

      final app = Directory('${project.path}/app')..createSync();
      File('${app.path}/pubspec.yaml').writeAsStringSync(
        'name: zcg_di_compiles\n'
        'publish_to: none\n'
        'environment:\n'
        '  sdk: $emittedSdkConstraint\n'
        'dependencies:\n'
        '  zorphy: ^3.6.0\n'
        '  zorphy_annotation: ^3.6.0\n'
        '  zuraffa_core: ^8.0.0-dev.27\n',
      );
      overrideCore(app, coreRoot);
      final zorphyRoots = resolvedZorphyRoots();
      if (zorphyRoots != null) {
        overrideZorphyPair(
          app,
          zorphyRoot: zorphyRoots.zorphy,
          zorphyAnnotationRoot: zorphyRoots.zorphyAnnotation,
        );
      }

      // The entity is the zorphy CLI's own output, checked in verbatim
      // (AGENTS.md rule 12) and shared with the repository gate.
      for (final name in <String>['product.dart', 'product.zorphy.dart']) {
        _copyFixture(
          'entity/$name',
          '${app.path}/lib/src/domain/entities/product/$name',
        );
      }
      // The repository contract a prior `zfa make repository:Product --only`
      // writes. Its presence is what makes the DI module bind it.
      _copyFixture(
        'src_domain_repositories_product_repository.dart.golden',
        '${app.path}/lib/src/domain/repositories/product_repository.dart',
      );

      final context = GenerationContext.create(root: app.path);
      final plan = await DiPlugin(
        entities: const [
          EntityDescriptor(name: 'Product', principalKey: 'id', fields: []),
        ],
      ).plan(context);
      final module = plan.operations.singleWhere(
        (operation) => operation.path.endsWith('product_module.dart'),
      );
      final target = File('${app.path}/${module.path}')
        ..parent.createSync(recursive: true);
      target.writeAsStringSync(module.content!);

      // The kernel method is non-generic, and the module binds only what the
      // tree actually declares.
      expect(module.content, contains('registry.register(Product.descriptor)'));
      expect(
        module.content,
        isNot(contains('registry.register<Product>')),
        reason: 'ZfaTypeRegistry.register takes no type argument',
      );
      // The repository the tree carries is the one binding, against its own
      // contract rather than a data source no step generated.
      expect(module.content, contains('bindProductRepository'));
      expect(
        module.content,
        contains("import '../domain/repositories/product_repository.dart';"),
      );
      for (final phantom in <String>[
        'RemoteProductDataSource',
        'LocalProductDataSource',
        'MockProductDataSource',
      ]) {
        expect(
          module.content,
          isNot(contains(phantom)),
          reason: 'no step in this run generates $phantom',
        );
      }

      _expectAnalyzesClean(app);
    },
  );
}

const String _fixtures = 'test/plugins/repository/fixtures/store_product';

/// Copies [relative] out of the fixture tree into [destination].
void _copyFixture(String relative, String destination) {
  final source = File('$_fixtures/$relative');
  expect(source.existsSync(), isTrue, reason: 'missing fixture ${source.path}');
  final target = File(destination)..parent.createSync(recursive: true);
  target.writeAsStringSync(source.readAsStringSync());
}

/// The environment every subprocess in the throwaway package runs with.
Map<String, String> get _pubEnvironment => <String, String>{
  if (Platform.environment['PUB_CACHE'] case final String cache)
    if (cache.isNotEmpty) 'PUB_CACHE': cache,
};

/// `dart pub get` then `dart analyze --fatal-infos` in [project], asserting
/// both succeed and quoting the analyzer's own diagnostic on failure.
void _expectAnalyzesClean(Directory project) {
  final environment = _pubEnvironment;
  final pubGet = Process.runSync(
    Platform.resolvedExecutable,
    <String>['pub', 'get'],
    workingDirectory: project.path,
    environment: environment,
    runInShell: false,
  );
  expect(
    pubGet.exitCode,
    0,
    reason:
        'dart pub get failed in ${project.path}\n'
        '${pubGet.stdout}\n${pubGet.stderr}',
  );

  final analyze = Process.runSync(
    Platform.resolvedExecutable,
    <String>['analyze', '--fatal-infos'],
    workingDirectory: project.path,
    environment: environment,
    runInShell: false,
  );
  expect(
    analyze.exitCode,
    0,
    reason:
        'the emitted DI module does not compile:\n'
        '${analyze.stdout}\n${analyze.stderr}',
  );
}
