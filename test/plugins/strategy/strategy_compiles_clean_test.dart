import 'dart:io';

import 'package:test/test.dart';

import '../../core/builder/factories/locked_zorphy_annotation.dart';

import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/plugins/strategy/strategy_plugin.dart';

import '../../support/emitted_facade_gate.dart';
import '../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the sync-strategy emitter (AGENTS.md rule 15 /
/// rule 4, this issue's `strategy` row).
///
/// The per-plugin suite asserts what the emitter *says*. This gate writes the
/// emitted `<Entity>SyncStrategy` — whose `resolve` calls
/// `local.conflictingPaths(remote)` on a `ZorphyPatch<Product>` — into a real
/// app that resolves the emitted zuraffa facade, the kernel, the annotation
/// pair and the entity library, then runs `dart analyze --fatal-infos`. The
/// entity is the repository's zorphy-generated `Product` fixture (AGENTS.md
/// rule 12 — never hand-written), copied verbatim, so the patch type and the
/// descriptor resolve exactly as a consumer would see them.
void main() {
  late Directory temp;

  setUp(
    () => temp = Directory.systemTemp.createTempSync('zcg_strategy_clean_'),
  );
  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test('the emitted sync strategy compiles against the real zuraffa line', () async {
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      fail(
        'zuraffa_core package root not resolvable from package_config.json '
        '— the compiles-clean gate needs the resolved kernel dependency',
      );
    }

    final facade = emitFacade(workspace: temp, coreRoot: coreRoot);
    final app = Directory('${temp.path}/app')..createSync();
    File('${app.path}/pubspec.yaml').writeAsStringSync(
      '${facadeConsumerPubspec(name: 'zcg_strategy_compiles', emitted: facade, coreRoot: coreRoot, extraDependencies: {'zorphy_annotation': lockedZorphyAnnotation()})}\n'
      'dev_dependencies:\n'
      '  lints: any\n',
    );
    File('${app.path}/analysis_options.yaml').writeAsStringSync(
      'linter:\n'
      '  rules:\n'
      '    - prefer_initializing_formals\n',
    );

    // The zorphy-generated entity the strategy's `ZorphyPatch<Product>` names.
    _copyFixture(
      'test/plugins/repository/fixtures/store_product/entity/product.dart',
      'lib/src/domain/entities/product/product.dart',
      app: app,
    );
    _copyFixture(
      'test/plugins/repository/fixtures/store_product/entity/product.zorphy.dart',
      'lib/src/domain/entities/product/product.zorphy.dart',
      app: app,
    );

    final plan = await StrategyPlugin(entities: [_product()])
        .plan(GenerationContext.create(fileSystem: InMemoryFileSystem()));
    final operation = plan.operations.singleWhere(
      (o) => o.path.endsWith('product_sync_strategy.dart'),
    );
    final emitted = File('${app.path}/${operation.path}')
      ..parent.createSync(recursive: true);
    emitted.writeAsStringSync(operation.content!);

    final environment = <String, String>{
      if (Platform.environment['PUB_CACHE'] case final String cache)
        if (cache.isNotEmpty) 'PUB_CACHE': cache,
    };
    final get = Process.runSync(
      Platform.resolvedExecutable,
      ['pub', 'get'],
      workingDirectory: app.path,
      environment: environment,
    );
    expect(
      get.exitCode,
      0,
      reason: 'dart pub get failed in ${app.path}\n${get.stderr}',
    );
    final analyze = Process.runSync(
      Platform.resolvedExecutable,
      ['analyze', '--fatal-infos'],
      workingDirectory: app.path,
      environment: environment,
    );
    expect(
      analyze.exitCode,
      0,
      reason:
          'the emitted sync strategy does not compile against the real '
          'facade/kernel:\n${analyze.stdout}\n${analyze.stderr}',
    );
  });
}

/// The `Product` descriptor the repository gate uses (`id/name/price`).
EntityDescriptor _product() => EntityDescriptor(
  name: 'Product',
  principalKey: 'id',
  fields: const [
    ResolvedField(name: 'id', valueType: 'String', pointer: '/id'),
    ResolvedField(name: 'name', valueType: 'String', pointer: '/name'),
    ResolvedField(name: 'price', valueType: 'int', pointer: '/price'),
  ],
);

/// Copies [relative] (from the package root) into [app] at [libRelative].
void _copyFixture(
  String relative,
  String libRelative, {
  required Directory app,
}) {
  final source = File(relative);
  expect(source.existsSync(), isTrue, reason: 'missing fixture ${source.path}');
  final target = File('${app.path}/$libRelative')
    ..parent.createSync(recursive: true);
  target.writeAsStringSync(source.readAsStringSync());
}
