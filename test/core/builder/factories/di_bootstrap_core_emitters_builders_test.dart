import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';

import 'di_bootstrap_fixture.dart';

void main() {
  group('DiBootstrapCoreBuilders', () {
    test(
      'emitBootstrap composes the root class (built by the builders extension) '
      'with its durable task-name constant',
      () {
        final source = const DiBootstrapFactory().emitBootstrap(
          demoBootstrapSpec,
        );
        // expectedDurableTaskNames and the bootstrap class body are produced by
        // the builders extension (di_bootstrap_core_emitters_builders.dart).
        expect(source, contains('expectedDurableTaskNames'));
        expect(source, contains('class '));
      },
    );
  });
}
