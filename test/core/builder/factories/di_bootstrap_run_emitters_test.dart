import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';

import 'di_bootstrap_fixture.dart';

void main() {
  group('DiBootstrapFactory run emitters', () {
    test('emit the run body with registry verification and recovery', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      expect(
        source,
        contains('static Future<Result<ZuraffaBootstrap, AppFailure>> run('),
      );
      expect(
        source,
        contains('verifyTaskRegistryCompleteness(registeredTaskNames);'),
      );
      expect(source, contains('final sortedModules = _sortModules(modules);'));
    });
  });
}
