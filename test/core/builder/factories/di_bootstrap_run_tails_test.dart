import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';

import 'di_bootstrap_fixture.dart';

/// Pairing test for `di_bootstrap_run_tails.dart` (AGENTS.md rule 11): the
/// `_durableUseCaseStatements` / `_supervisedIntentStatements` /
/// `_reactionStatements` methods moved here from `di_bootstrap_run_emitters.dart`
/// by the #2558 module-size decomposition, and are still exercised through
/// `DiBootstrapFactory.emitBootstrap`.
void main() {
  test(
    'emitBootstrap emits the durable/supervised/reaction statement tails',
    () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      expect(
        source,
        contains('static Future<Result<ZuraffaBootstrap, AppFailure>> run('),
      );
      // The moved tail methods contributed their statement groups to the body.
      expect(source, contains('sortedModules'));
      expect(source, contains('dispose'));
    },
  );
}
