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

    test('the removed Hive backend is not emitted as a storage case', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
        coreVersion: '8.0.0-dev.54',
      );

      expect(source, isNot(contains('HiveCePersistenceDescriptor')));
      expect(source, contains('case InMemoryPersistenceDescriptor():'));
      expect(
        source,
        contains('case FileWalPersistenceDescriptor(:final directoryPath):'),
      );
      expect(source, contains('case SqlitePersistenceDescriptor():'));
    });

    test('a kernel declaring the background scheduler port takes it as an '
        'optional run parameter and exposes it on the root (#1166)', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
        coreVersion: '8.0.0-dev.52',
      );

      expect(
        source,
        contains('ZfaBackgroundSchedulerPort? backgroundScheduler'),
      );
      expect(source, contains('backgroundScheduler: backgroundScheduler,'));
    });

    test('a kernel without the port emits no scheduler parameter (#1166)', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      expect(source, isNot(contains('backgroundScheduler')));
      expect(source, isNot(contains('ZfaBackgroundSchedulerPort')));
    });

    test('the host registration runs before the completeness check and '
        'before recovery, and can report the names it registered (#1158)', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      // The hook carries the declared-name set, so a host-registered task
      // name is part of the set completeness is verified against.
      expect(
        source,
        matches(
          RegExp(
            r'registerTasks\?\.call\(\s*container,\s*taskRegistry,\s*'
            r'taskRunner,\s*registeredTaskNames,?\s*\)',
          ),
        ),
      );
      final hook = source.indexOf('registerTasks?.call(');
      final verify = source.indexOf(
        'verifyTaskRegistryCompleteness(registeredTaskNames);',
      );
      final recovery = source.indexOf('switch (recovery)');
      expect(hook, isNonNegative);
      expect(verify, greaterThan(hook));
      expect(recovery, greaterThan(verify));
    });

    test('the runner is wired with connectivity, telemetry and retryPolicy '
        '(#1158)', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      final runStart = source.indexOf(
        'static Future<Result<ZuraffaBootstrap, AppFailure>> run(',
      );
      expect(runStart, isNonNegative);
      final runParameters = source
          .substring(runStart, source.indexOf('async {', runStart))
          .replaceAll(RegExp(r'\s+'), ' ');
      expect(runParameters, contains('ZfaConnectivityService? connectivity'));
      expect(runParameters, contains('TelemetryInstrumentation? telemetry'));
      expect(
        runParameters,
        contains(
          'ZfaTaskRetryPolicy retryPolicy = '
          'const ZfaTaskRetryPolicy.noRetry()',
        ),
      );

      final runnerStart = source.indexOf(
        'final taskRunner = taskRunnerForTeardown = ZfaTaskRunner(',
      );
      expect(runnerStart, isNonNegative);
      final runnerCall = source.substring(
        runnerStart,
        source.indexOf(');', runnerStart),
      );
      expect(runnerCall, contains('connectivity: connectivity'));
      expect(runnerCall, contains('telemetry: telemetry'));
      expect(runnerCall, contains('retryPolicy: retryPolicy'));
    });
  });
}
