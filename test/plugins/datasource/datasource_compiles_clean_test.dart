// Compiles-clean gate for the `datasource` emitter (AGENTS.md rule 15,
// zuraffa_codegen#2476). The emitter used to name the entity, its repository
// contract and the driver backend with no import for them, so the standalone
// file did not compile (`Undefined class` / `isn't a type` under
// `--fatal-infos`). This gate plans the emitter against a throwaway app and
// analyzes the result with the real kernel.
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/datasource/datasource_plugin.dart';

import '../../support/emitter_compiles_clean.dart';
import '../../support/zuraffa_core_gate.dart';

const _entityDir = 'test/plugins/repository/fixtures/store_product/entity/';
const _contract =
    'test/plugins/repository/fixtures/store_product/'
    'src_domain_repositories_product_repository.dart.golden';

void main() {
  test(
    'the emitted remote data source compiles against the real kernel (#2476)',
    () async {
      await runsEmitterCompilesClean(
        name: 'datasource/remote_product',
        // The entity and the driver backend exist (resolved); the repository
        // contract is generated in the same run, so it is absent while
        // planning and the emitter must fall back to its conventional import.
        partialFiles: {
          'lib/src/domain/entities/product/product.dart': File(
            '$_entityDir/product.dart',
          ).readAsStringSync(),
          'lib/src/domain/entities/product/product.zorphy.dart': File(
            '$_entityDir/product.zorphy.dart',
          ).readAsStringSync(),
          'lib/src/data/backends/remote_backend.dart': remoteBackendSource,
        },
        analyzeExtraFiles: {
          'lib/src/domain/repositories/product_repository.dart': File(_contract)
              .readAsStringSync(),
        },
        pubspec: emitterAppPubspecForCurrentRepo(),
        plan: (rooted) async => (await DataSourcePlugin(
          dataSources: [
            const DataSourceSpec(entityType: 'Product', mechanism: 'Remote'),
          ],
        ).plan(rooted)).operations,
      );
    },
  );

  test('falls back to conventional imports for same-run types and resolves the backend (#2476)', () async {
    // A rooted app holding only the driver backend: the entity and the
    // contract are absent, so both must fall back to their conventional
    // imports and the backend must still resolve — and the plan must not
    // throw. (The full compile of that combination is the gate above with the
    // contract on disk.)
    final tmp = await Directory.systemTemp.createTemp('zcg_ds_fallback_');
    final coreRoot = zuraffaCorePackageRoot();
    if (coreRoot == null) {
      fail('zuraffa_core package root not resolvable');
    }
    try {
      writeEmitterAppPubspec(tmp, coreRoot);
      File(p.join(tmp.path, 'lib/src/data/backends/remote_backend.dart'))
        ..createSync(recursive: true)
        ..writeAsStringSync(remoteBackendSource);
      final rooted = GenerationContext.create(
        root: tmp.path,
        fileSystem: FileSystem.create(root: tmp.path),
      );
      final ops = (await DataSourcePlugin(
        dataSources: [
          const DataSourceSpec(entityType: 'Product', mechanism: 'Remote'),
        ],
      ).plan(rooted)).operations;
      final content = ops.single.content!;
      expect(
        content,
        contains('../../domain/entities/product/product.dart'),
        reason: 'the entity falls back to its conventional import',
      );
      expect(
        content,
        contains('../../domain/repositories/product_repository.dart'),
        reason: 'the contract falls back to its conventional import',
      );
      expect(content, contains('import'), reason: 'emits imports');
    } finally {
      if (tmp.existsSync()) tmp.deleteSync(recursive: true);
    }
  });
}
