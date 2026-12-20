import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';

import 'di_bootstrap_fixture.dart';

void main() {
  group('DiBootstrapFactory runtime emitters', () {
    test('emit the registry check, module ordering and teardown', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      expect(source, contains('verifyTaskRegistryCompleteness'));
      expect(source, contains('_sortModules'));
      expect(source, contains('dispose'));
    });

    test('dispose releases the task runner before the storage lock', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      final dispose = source.indexOf('Future<void> dispose() async {');
      final runner = source.indexOf('taskRunner.dispose();', dispose);
      final storage = source.indexOf('await _closeStorage();', dispose);

      expect(dispose, greaterThanOrEqualTo(0));
      expect(runner, greaterThan(dispose));
      expect(storage, greaterThan(runner));
    });
  });
}
