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

    test('dispose exposes a seam that fails after the real storage close', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      // #1325: a consumer needs a bootstrap whose dispose() reaches the
      // durable-storage close and then fails, while the real close (and the
      // single-owner lock release) still runs.
      expect(
        source,
        contains('Future<void> Function()? closeStorageOverride,'),
      );
      expect(
        source,
        contains('final Future<void> Function()? _closeStorageOverride;'),
      );
      final dispose = source.indexOf('Future<void> dispose() async {');
      final storage = source.indexOf('await _closeStorage();', dispose);
      final override = source.indexOf('await closeStorageOverride();', dispose);
      final disposed = source.indexOf('_disposed = true;', dispose);
      expect(storage, greaterThan(dispose));
      expect(override, greaterThan(storage));
      expect(disposed, greaterThan(override));
    });

    test('a retried dispose repeats no teardown step', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      // The in-flight guard makes an overlapping call a no-op, and the
      // modules / sync transport are released once even when the container
      // drain fails and the caller retries: a retry cannot stop a module or
      // close the transport twice.
      expect(source, contains('bool _disposing = false;'));
      expect(source, contains('if (_disposed || _disposing) {'));
      final dispose = source.indexOf('Future<void> dispose() async {');
      final modules = source.indexOf(
        'for (final module in _startedModules.reversed) {',
        dispose,
      );
      final cleared = source.indexOf('_startedModules.clear();', dispose);
      final transport = source.indexOf('_closeSyncTransport = null;', dispose);
      expect(cleared, greaterThan(modules));
      expect(transport, greaterThan(cleared));
    });

    test('dispose cancels schedules through a withoutCancellation cleanup '
        'context and handles the cancelAll Result instead of _runContext', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );
      final dispose = source.indexOf('Future<void> dispose() async {');
      expect(dispose, greaterThanOrEqualTo(0));
      final region = source.substring(dispose).replaceAll(RegExp(r'\s+'), ' ');

      // A cleanup context derived without cancellation replaces the live
      // one, and the cancelAll Result is handled (Err isolated) rather
      // than discarded or allowed to escape.
      expect(region, contains('_runContext.withoutCancellation()'));
      expect(
        region,
        contains('final cancelResult = await scheduler.cancelAll('),
      );
      expect(region, contains('if (cancelResult.isErr)'));
      expect(region, contains('throw cancelResult.errorOrNull!;'));
      // The live context is no longer passed to cancelAll in dispose.
      expect(region, isNot(contains('scheduler.cancelAll(_runContext)')));
    });
  });
}
