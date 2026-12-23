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

    test('run exposes the lease and drain knobs and forwards the lease to '
        'the task runner', () {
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
      expect(
        runParameters,
        contains('Duration leaseDuration = const Duration(seconds: 30)'),
      );
      expect(
        runParameters,
        contains('Duration drainTimeout = const Duration(seconds: 10)'),
      );

      final runnerStart = source.indexOf(
        'final taskRunner = taskRunnerForTeardown = ZfaTaskRunner(',
      );
      expect(runnerStart, isNonNegative);
      final runnerCall = source.substring(
        runnerStart,
        source.indexOf(');', runnerStart),
      );
      expect(runnerCall, contains('leaseDuration: leaseDuration'));
    });

    test('dispose drains the task runner, the supervisor and the reaction bus '
        'before closing storage', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      final dispose = source.indexOf('Future<void> dispose() async {');
      expect(dispose, isNonNegative);
      final taskDrain = source.indexOf(
        'await taskRunner.drainAndClose(drainTimeout);',
        dispose,
      );
      final supervisorDrain = source.indexOf(
        'await supervisor.drainAndClose(',
        dispose,
      );
      final reactionDrain = source.indexOf(
        'await _container.reactionBus.drainAndClose(',
        dispose,
      );
      final containerDispose = source.indexOf(
        'await _container.dispose();',
        dispose,
      );
      final runnerDispose = source.indexOf('taskRunner.dispose();', dispose);
      final storage = source.indexOf('await _closeStorage();', dispose);
      expect(taskDrain, greaterThan(dispose));
      expect(supervisorDrain, greaterThan(taskDrain));
      expect(reactionDrain, greaterThan(supervisorDrain));
      expect(containerDispose, greaterThan(reactionDrain));
      expect(runnerDispose, greaterThan(containerDispose));
      expect(storage, greaterThan(runnerDispose));
    });

    test('dispose records a timed-out drain instead of dropping it', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      expect(source, contains('bool drainTimedOut = false;'));
      expect(source, contains('drainTimedOut ='));
      expect(source, contains('taskDrain == ZfaDrainOutcome.timedOut ||'));
      expect(
        source,
        contains('supervisorDrain == ZfaDrainOutcome.timedOut ||'),
      );
      expect(source, contains('reactionDrain == ZfaDrainOutcome.timedOut;'));
    });

    test('a kernel without the coordinated drain emits no drain call', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
        coreVersion: '8.0.0-dev.40',
      );

      expect(source, isNot(contains('drainAndClose')));
      expect(source, isNot(contains('ZfaDrainOutcome')));
      // The budget field stays: it is a plain Duration, not a kernel member.
      expect(source, contains('final Duration drainTimeout;'));
    });

    test('a kernel carrying the module registrations invokes the task '
        'registrars before the completeness check and registers the module '
        'schedules', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
        coreVersion: '8.0.0-dev.61',
      );

      final registrars = source.indexOf(
        'for (final registrar in moduleBuilder.taskRegistrars)',
      );
      final verify = source.indexOf(
        'verifyTaskRegistryCompleteness(registeredTaskNames);',
      );
      expect(registrars, isNonNegative);
      expect(source, contains('registrar(taskRegistry, taskRunner);'));
      expect(verify, greaterThan(registrars));
      expect(source, contains('moduleBuilder.backgroundSchedules'));
      expect(
        source,
        matches(
          RegExp(
            r'scheduler\.schedulePeriodic\(\s*schedule,\s*effectiveContext,',
          ),
        ),
      );
    });

    test('the current kernel emits no module registration wiring', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      expect(source, isNot(contains('moduleBuilder.taskRegistrars')));
      expect(source, isNot(contains('moduleBuilder.backgroundSchedules')));
    });
  });
}
