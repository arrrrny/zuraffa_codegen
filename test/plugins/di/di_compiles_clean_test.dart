import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/common_patterns.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/service_patterns.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_interface.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/di/di_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/plugins/provider/provider_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/service/service_plugin.dart';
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
      final layerRoots = resolvedLayerLineRoots();
      if (coreRoot == null || layerRoots == null) {
        markTestSkipped(
          'zuraffa_core/zuraffa package root not resolvable from '
          'package_config.json '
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
        '  zuraffa: any\n'
        '  zuraffa_core: any\n',
      );
      overrideCore(app, coreRoot);
      overrideLayerLine(
        app,
        zuraffaRoot: layerRoots.zuraffa,
        zuraffaCoreRoot: layerRoots.zuraffaCore,
      );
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
      final composition = plan.operations.singleWhere(
        (operation) => operation.path.endsWith('app_composition.dart'),
      );
      for (final operation in [module, composition]) {
        final target = File('${app.path}/${operation.path}')
          ..parent.createSync(recursive: true);
        target.writeAsStringSync(operation.content!);
      }

      // The kernel method is non-generic, and the module registers only the
      // descriptor it knows.
      expect(module.content, contains('registry.register(Product.descriptor)'));
      expect(
        module.content,
        isNot(contains('registry.register<Product>')),
        reason: 'ZfaTypeRegistry.register takes no type argument',
      );
      // The repository port lives in the composition, typed, instead of a
      // no-op identity bind in the module.
      expect(module.content, isNot(contains('bindProductRepository')));
      expect(composition.content, contains('final ProductRepository'));
      expect(
        composition.content,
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

  test('a capability (di + service + provider) compiles with its contract '
      're-exported — review finding 2', () async {
    final coreRoot = zuraffaCorePackageRoot();
    final layerRoots = resolvedLayerLineRoots();
    if (coreRoot == null || layerRoots == null) {
      markTestSkipped(
        'zuraffa_core/zuraffa package root not resolvable from '
        'package_config.json — the compiles-clean gate needs the resolved '
        'zuraffa_core dependency',
      );
      return;
    }

    final app = Directory('${project.path}/capability')..createSync();
    File('${app.path}/pubspec.yaml').writeAsStringSync(
      'name: zcg_di_capability_compiles\n'
      'publish_to: none\n'
      'environment:\n'
      '  sdk: $emittedSdkConstraint\n'
      'dependencies:\n'
      '  zorphy: ^3.6.0\n'
      '  zorphy_annotation: ^3.6.0\n'
      '  zuraffa: any\n'
      '  zuraffa_core: any\n',
    );
    overrideCore(app, coreRoot);
    overrideLayerLine(
      app,
      zuraffaRoot: layerRoots.zuraffa,
      zuraffaCoreRoot: layerRoots.zuraffaCore,
    );
    final zorphyRoots = resolvedZorphyRoots();
    if (zorphyRoots != null) {
      overrideZorphyPair(
        app,
        zorphyRoot: zorphyRoots.zorphy,
        zorphyAnnotationRoot: zorphyRoots.zorphyAnnotation,
      );
    }

    // The capability contract: the intent/result types the service method
    // signatures and the DI reaction reference. The service re-exports it,
    // so the DI module and provider resolve it through their service import.
    File('${app.path}/lib/src/domain/services/pricing_contract.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync(
        'class PricingIntent {\n'
        '  const PricingIntent(this.amount);\n'
        '  final int amount;\n'
        '}\n'
        '\n'
        'class PricingResult {\n'
        '  const PricingResult(this.total);\n'
        '  final int total;\n'
        '}\n',
      );
    // The driver backend the provider injects.
    File('${app.path}/lib/src/data/providers/stripe_backend.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync(
        "import '../../domain/services/pricing_contract.dart';\n"
        '\n'
        'class StripeBackend {\n'
        '  Future<PricingResult> quote(PricingIntent intent) async =>\n'
        '      PricingResult(intent.amount);\n'
        '}\n',
      );

    final context = GenerationContext.create(root: app.path);
    final methods = [
      ServiceMethodSpec(
        name: 'quote',
        inputs: [const PatternField(name: 'intent', type: 'PricingIntent')],
        outputType: 'PricingResult',
        kind: ServiceReturnKind.future,
      ),
    ];
    final di = DiPlugin(
      entities: const [],
      capabilities: const [
        CapabilityBinding(name: 'Pricing', driver: 'Stripe'),
      ],
    );
    final service = ServicePlugin(
      services: [
        ServiceSpec(
          capability: 'Pricing',
          contractImportUri: 'pricing_contract.dart',
          methods: methods,
        ),
      ],
    );
    final provider = ProviderPlugin(
      providers: [
        ProviderSpec(
          driver: 'Stripe',
          capability: 'Pricing',
          backendImportUri: 'stripe_backend.dart',
          methods: methods,
        ),
      ],
    );

    for (final plugin in <ZuraffaCodegenPlugin>[di, service, provider]) {
      for (final operation in (await plugin.plan(context)).operations) {
        final target = File('${app.path}/${operation.path}')
          ..parent.createSync(recursive: true);
        target.writeAsStringSync(operation.content!);
      }
    }

    // The DI capability reaction, the service contract re-export and the
    // provider backend must all resolve — the exact class of bug #2207
    // fixed in the emission, now compile-verified for a capability.
    _expectAnalyzesClean(app);
  });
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
