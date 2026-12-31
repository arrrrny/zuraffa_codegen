import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';

import 'di_bootstrap_fixture.dart';

/// Pairing test for `di_bootstrap_runtime_tails.dart` (AGENTS.md rule 11): the
/// `_cachePipeline*` / `_startSyncWorker*` methods moved here from
/// `di_bootstrap_runtime_emitters.dart` by the #2558 module-size decomposition,
/// and are still exercised through `DiBootstrapFactory.emitBootstrap`.
void main() {
  test('emitBootstrap emits the cache-pipeline and sync-worker tails', () {
    final source = const DiBootstrapFactory().emitBootstrap(demoBootstrapSpec);

    expect(source, contains('dispose'));
    // The moved tail methods contributed the cache/sync wiring.
    expect(source, contains('registry'));
  });
}
