import 'dart:io';

import 'package:test/test.dart';

import '../../core/builder/factories/locked_zorphy_annotation.dart';

import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/plugins/sqlite/sqlite_plugin.dart';

import '../../support/emitted_facade_gate.dart';
import '../../support/zuraffa_core_gate.dart';

/// Compiles-clean gate for the typed SQLite data-source emitter
/// (AGENTS.md rule 15 / rule 4, this issue's `sqlite` row).
///
/// The per-plugin suite asserts what the emitter *says*. This gate writes the
/// emitted `Sqlite<Product>DataSource` — whose `upsert`/`get` call
/// `Product.descriptor` through a `ZfaStore` and whose per-column accessors
/// cast the row map to the declared field types — into a real app that resolves
/// the emitted facade, the kernel and the zorphy-generated entity, then runs
/// `dart analyze --fatal-infos`. The entity is the repository's zorphy-generated
/// `Product` fixture (AGENTS.md rule 12), so `Product.descriptor` and the
/// accessor types resolve exactly as a consumer would see them.
void main() {
  late Directory temp;

  setUp(() => temp = Directory.systemTemp.createTempSync('zcg_sqlite_clean_'));
  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  test('the emitted SQLite data source compiles against the real zuraffa line', () async {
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
      '${facadeConsumerPubspec(name: 'zcg_sqlite_compiles', emitted: facade, coreRoot: coreRoot, extraDependencies: {'zorphy_annotation': lockedZorphyAnnotation()})}\n'
      'dev_dependencies:\n'
      '  lints: any\n',
    );
    File('${app.path}/analysis_options.yaml').writeAsStringSync(
      'linter:\n'
      '  rules:\n'
      '    - prefer_initializing_formals\n',
    );

    // The zorphy-generated entity the emitted data source names
    // (`Product.descriptor`, the column types).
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

    final plan = await SqlitePlugin(entities: [_product()])
        .plan(GenerationContext.create(fileSystem: InMemoryFileSystem()));
    final operation = plan.operations.singleWhere(
      (o) => o.path.endsWith('sqlite_product_data_source.dart'),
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
          'the emitted SQLite data source does not compile against the real '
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
