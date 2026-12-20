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

    test('a startup failure disposes the constructed task runner', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      // The handle is declared beside the hydrated adapters (outside the
      // try) so the outer failure catch can reach a runner the try built
      // (zuraffa#2540 finding 3).
      expect(
        source,
        contains('final taskRunner = taskRunnerForTeardown = ZfaTaskRunner('),
      );
      expect(source, contains('ZfaTaskRunner? taskRunnerForTeardown;'));
      expect(source, contains('taskRunnerForTeardown?.dispose();'));
    });

    test('dispose propagates an incomplete container drain', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      // A container that could not drain every adapter must not have its
      // storage closed under a still-running accepted write: the failure is
      // propagated and the container stays retryable (zuraffa#2540 finding 3).
      expect(
        source,
        isNot(
          contains('// Isolated: a failing container must not skip the task'),
        ),
      );
      expect(source, contains('Object? containerError;'));
      expect(
        source,
        contains('Error.throwWithStackTrace(containerError, containerStack!);'),
      );
      final dispose = source.indexOf('Future<void> dispose() async {');
      final thrown = source.indexOf('Error.throwWithStackTrace', dispose);
      final storage = source.indexOf('await _closeStorage();', dispose);
      expect(thrown, greaterThan(dispose));
      expect(storage, greaterThan(thrown));
    });
  });
}
