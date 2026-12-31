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

    test('dispose memoizes the shutdown and repeats no teardown step', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      // issue #2227: the shutdown is memoized in _disposeFuture, so an
      // overlapping or repeated dispose awaits the SAME future, and the
      // teardown steps live once in _shutdown — a retried dispose repeats
      // none of them. The owned store is released after the container,
      // before the storage lock, and a failed shutdown clears the memo.
      expect(source, contains('Future<void>? _disposeFuture;'));
      expect(source, contains('final pending = _disposeFuture;'));
      expect(source, contains('final future = _shutdown();'));
      expect(source, contains('_disposeFuture = future;'));
      expect(source, contains('_ownedStore?.dispose();'));
      // The bootstrap dispose wrapper must not use the old in-flight flag
      // (the emitted ZfaContainer legitimately has its own _disposing).
      final wrapperStart = source.indexOf('final pending = _disposeFuture;');
      expect(wrapperStart, greaterThanOrEqualTo(0));
      expect(
        source.substring(wrapperStart - 40, wrapperStart + 400),
        isNot(contains('_disposing')),
      );
      final shutdown = source.indexOf('Future<void> _shutdown()');
      expect(shutdown, greaterThanOrEqualTo(0));
      final modules = source.indexOf(
        'for (final module in _startedModules.reversed) {',
        shutdown,
      );
      final cleared = source.indexOf('_startedModules.clear();', shutdown);
      final transport = source.indexOf('_closeSyncTransport = null;', shutdown);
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
