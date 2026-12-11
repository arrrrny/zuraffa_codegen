import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/make/plugin_from_step.dart';

/// Golden pins for the store-binding axes (zuraffa_codegen#231).
///
/// The acceptance is a **3-field entity** emitted with
/// `--store --persistence=sqlite --sync`, byte-deterministic. The entity below
/// is that fixture: `id` / `name` / `price`, the principal key `id`. The three
/// files the `repository` step plans are pinned against the checked-in copies
/// under `test/plugins/repository/fixtures/store_product/`.
///
/// A golden, not a `contains(...)` suite: the per-factory tests assert
/// fragments, and a fragment suite is exactly how an emitter ships a body that
/// names a member the kernel does not have (AGENTS.md rule 15). These bytes are
/// the ones the compiles-clean gate then analyzes.
const Map<String, Object?> threeFieldEntity = <String, Object?>{
  'principalKey': 'id',
  'fields': <String, Object?>{'id': 'String', 'name': 'String', 'price': 'int'},
};

/// The step the acceptance command line produces:
/// `zfa make repository:Product --store --persistence=sqlite --sync`.
final MakeStep acceptanceStep = MakeStep(
  plugin: 'repository',
  target: 'Product',
  spec: const <String, Object?>{
    ...threeFieldEntity,
    'store': true,
    'persistence': 'sqlite',
    'sync': true,
  },
);

Future<List<FileOperation>> emitProduct() async {
  final plugin = pluginFromStep(acceptanceStep);
  final plan = await plugin.plan(
    GenerationContext.create(fileSystem: InMemoryFileSystem()),
  );
  return plan.operations;
}

/// The fixture file a generated path is pinned against.
///
/// The golden carries a `.golden` extension, not `.dart`: `test/**` is analyzed
/// by the repo gate (`dart analyze lib bin test --fatal-infos`), and emitted
/// output names the app's own entity, repository and adapter types — inside this
/// package every one of those is an unresolved identifier. The bytes are the
/// deliverable; the compiles-clean gate is what proves they compile, against a
/// throwaway package that really provides those types.
String fixtureFor(String path) =>
    'test/plugins/repository/fixtures/store_product/'
    '${path.split('/').skip(1).join('_')}.golden';

void main() {
  test('the three-field entity fixture declares the three fields it names', () {
    expect(threeFieldEntity['fields'], hasLength(3));
  });

  test('the acceptance step emits the contract, the data source and the '
      'registration', () async {
    final operations = await emitProduct();

    expect(operations.map((FileOperation op) => op.path), <String>[
      'lib/src/domain/repositories/product_repository.dart',
      'lib/src/data/datasources/store_product_data_source.dart',
      'lib/src/sync/product_outbox_codec.dart',
      'lib/src/di/product_registration.dart',
    ]);
  });

  test(
    'every emitted file matches its checked-in golden byte for byte',
    () async {
      final operations = await emitProduct();

      for (final operation in operations) {
        final golden = File(fixtureFor(operation.path));
        expect(
          golden.existsSync(),
          isTrue,
          reason: 'no golden pinned for ${operation.path} (${golden.path})',
        );
        expect(
          operation.content,
          golden.readAsStringSync(),
          reason:
              'the emission of ${operation.path} drifted from ${golden.path}; '
              'only re-pin the golden when the change is the one you mean',
        );
      }
    },
  );

  test('re-emitting the same step is byte-identical (deterministic)', () async {
    final first = await emitProduct();
    final second = await emitProduct();

    expect(second.length, first.length);
    for (var i = 0; i < first.length; i++) {
      expect(second[i].path, first[i].path);
      expect(second[i].content, first[i].content);
    }
  });

  test(
    'the golden directory carries no file the emitter stopped producing',
    () async {
      final emitted = {
        for (final operation in await emitProduct()) fixtureFor(operation.path),
      };
      final pinned = Directory('test/plugins/repository/fixtures/store_product')
          .listSync()
          .whereType<File>()
          .map((File file) => p.normalize(file.path))
          .where((String path) => path.endsWith('.golden'))
          .toSet();

      expect(
        pinned.difference(emitted.map(p.normalize).toSet()),
        isEmpty,
        reason:
            'a pinned golden is no longer emitted — delete it in the same PR',
      );
    },
  );
}
