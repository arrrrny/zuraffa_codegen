import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';

import 'di_bootstrap_fixture.dart';

/// Whitespace-collapsed window around [anchor] in [source], so assertions do
/// not depend on DartFormatter's line breaking.
String _window(String source, String anchor, int before, int after) {
  final i = source.indexOf(anchor);
  expect(i, greaterThanOrEqualTo(0), reason: 'anchor not found: $anchor');
  final start = (i - before).clamp(0, source.length);
  final end = (i + after).clamp(0, source.length);
  return source.substring(start, end).replaceAll(RegExp(r'\s+'), ' ');
}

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
      final norm = source.replaceAll(RegExp(r'\s+'), ' ');
      expect(norm, contains('InMemoryPersistenceDescriptor('));
      expect(norm, contains('FileWalPersistenceDescriptor('));
      expect(norm, contains('SqlitePersistenceDescriptor('));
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
        // dev.51 is the last kernel without the background scheduler port
        // (it ships for > dev.51), so this is the negative case (#1166).
        coreVersion: '8.0.0-dev.51',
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

    test('dispose drains the producers before the task runner and does it '
        'before the module and transport teardown', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      final dispose = source.indexOf('Future<void> dispose() async {');
      expect(dispose, isNonNegative);
      final reactionDrain = source.indexOf(
        'await _container.reactionBus',
        dispose,
      );
      final supervisorDrain = source.indexOf('await supervisor', dispose);
      final taskDrain = source.indexOf(
        'await taskRunner.drainAndClose(',
        dispose,
      );
      final moduleStop = source.indexOf(
        'for (final module in _startedModules.reversed) {',
        dispose,
      );
      final transport = source.indexOf('_closeSyncTransport = null;', dispose);
      final containerDispose = source.indexOf(
        'await _container.dispose();',
        dispose,
      );
      final runnerDispose = source.indexOf('taskRunner.dispose();', dispose);
      final storage = source.indexOf('await _closeStorage();', dispose);
      // Producers first, sink last: a reaction hop or a dispatch accepted
      // before its own drain can still submit a task while the runner accepts.
      expect(reactionDrain, greaterThan(dispose));
      expect(supervisorDrain, greaterThan(reactionDrain));
      expect(taskDrain, greaterThan(supervisorDrain));
      // The drain runs BEFORE the module and sync-transport teardown, so an
      // in-flight task never finishes against torn-down dependencies.
      expect(moduleStop, greaterThan(taskDrain));
      expect(transport, greaterThan(moduleStop));
      expect(containerDispose, greaterThan(transport));
      expect(runnerDispose, greaterThan(containerDispose));
      expect(storage, greaterThan(runnerDispose));
    });

    test('dispose shares ONE deadline across the three drains', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      final dispose = source.indexOf('Future<void> dispose() async {');
      final started = source.indexOf('Stopwatch()..start()', dispose);
      final helper = source.indexOf('Duration remainingDrain()', dispose);
      final reaction = source.indexOf('reactionBus.drainAndClose', dispose);
      final supervisor = source.indexOf('supervisor.drainAndClose', dispose);
      final task = source.indexOf('taskRunner.drainAndClose', dispose);
      expect(started, greaterThan(dispose));
      expect(helper, greaterThan(started));
      expect(reaction, greaterThan(helper));
      // Every seam reads the same elapsed budget: three full timeouts in
      // sequence would make shutdown take 3 x drainTimeout.
      expect(
        source.substring(reaction, reaction + 120),
        contains('remainingDrain()'),
      );
      expect(
        source.substring(supervisor, supervisor + 120),
        contains('remainingDrain()'),
      );
      expect(source.substring(task, task + 120), contains('remainingDrain()'));
    });

    test('dispose records a timed-out drain instead of dropping it', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      expect(source, contains('bool drainTimedOut = false;'));
      expect(source, contains('drainTimedOut ='));
      expect(source, contains('reactionDrain == ZfaDrainOutcome.timedOut ||'));
      expect(
        source,
        contains('supervisorDrain == ZfaDrainOutcome.timedOut ||'),
      );
      expect(source, contains('taskDrain == ZfaDrainOutcome.timedOut;'));
    });

    test('drainTimedOut documents that a failed container drain keeps the '
        'storage lock', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      expect(source, isNot(contains('The storage close proceeds either')));
      expect(source, contains('The storage close proceeds unless the'));
      expect(source, contains('container drain fails'));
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
        'registrars before the module starts and registers the module '
        'schedules', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
        coreVersion: '8.0.0-dev.61',
      );

      final registrars = source.indexOf(
        'for (final registrar in moduleBuilder.taskRegistrars)',
      );
      final moduleStart = source.indexOf(
        'final started = await module.start(effectiveContext);',
      );
      final verify = source.indexOf(
        'verifyTaskRegistryCompleteness(registeredTaskNames);',
      );
      expect(registrars, isNonNegative);
      expect(moduleStart, isNonNegative);
      expect(source, contains('registrar(taskRegistry, taskRunner);'));
      // A module that submits one of its own durable tasks from start()
      // needs the hydrator its registrar installs to exist first.
      expect(moduleStart, greaterThan(registrars));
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
      // The schedules are registered after the modules started, so a wakeup
      // cannot reach a half-started module.
      final schedules = source.indexOf('moduleBuilder.backgroundSchedules');
      expect(schedules, greaterThan(moduleStart));
    });

    test('a failed module schedule cancels the registrations it already '
        'made', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
        coreVersion: '8.0.0-dev.61',
      );

      final failed = source.indexOf('if (scheduled.isErr) {');
      final cancel = source.indexOf('withoutCancellation', failed);
      final thrown = source.indexOf('throw scheduled.errorOrNull!;', failed);
      expect(failed, isNonNegative);
      expect(cancel, greaterThan(failed));
      expect(thrown, greaterThan(cancel));
    });

    test('a startup failure after the module schedules are armed cancels '
        'them in the outer catch before the module teardown', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
        coreVersion: '8.0.0-dev.61',
      );

      final schedules = source.indexOf('moduleBuilder.backgroundSchedules');
      final armed = source.indexOf('moduleSchedulesRegistered = true;');
      expect(schedules, isNonNegative);
      expect(armed, greaterThan(schedules));

      // The outer catch is the one after run()'s success return: the storage
      // switch, the module start loop and dispose() each carry their own.
      final okReturn = source.indexOf(
        'return Ok<ZuraffaBootstrap, AppFailure>(',
      );
      expect(okReturn, isNonNegative);
      final outerCatch = source.indexOf(
        '} on Object catch (error, stackTrace) {',
        okReturn,
      );
      final guarded = source.indexOf(
        'if (moduleSchedulesRegistered) {',
        outerCatch,
      );
      final cancel = source.indexOf('withoutCancellation', outerCatch);
      final teardown = source.indexOf(
        'await _teardownModules(startedModules, hydratedAdapters, closeStorage);',
        outerCatch,
      );
      expect(outerCatch, isNonNegative);
      expect(guarded, greaterThan(outerCatch));
      expect(cancel, greaterThan(guarded));
      // A wakeup must not reach a module that is already being stopped.
      expect(teardown, greaterThan(cancel));
    });

    test('dispose cancels the module background schedules through a cleanup '
        'context derived from the run context it retains', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
        coreVersion: '8.0.0-dev.61',
      );

      expect(source, contains('final ZfaContext _runContext;'));
      expect(source, contains('this._runContext,'));
      final dispose = source.indexOf('Future<void> dispose() async {');
      // #1452: dispose derives a non-cancellable cleanup context from the
      // retained run context and cancels through it (not the live/abortable
      // _runContext), and handles the cancelAll Result as isolated.
      final cleanup = source.indexOf(
        '_runContext.withoutCancellation()',
        dispose,
      );
      final cancel = source.indexOf('withoutCancellation', dispose);
      final drain = source.indexOf('drainStartedAt', dispose);
      expect(cleanup, greaterThanOrEqualTo(0));
      expect(cleanup, lessThan(cancel));
      expect(cancel, greaterThan(dispose));
      // Schedules are producers: cancel them before the drain waits.
      expect(drain, greaterThan(cancel));
    });

    test(
      'a kernel without the scheduler port emits no schedule cancellation',
      () {
        final source = const DiBootstrapFactory().emitBootstrap(
          demoBootstrapSpec,
          coreVersion: '8.0.0-dev.51',
        );

        expect(source, isNot(contains('_runContext')));
        expect(source, isNot(contains('cancelAll')));
      },
    );

    // The current kernel wires module registrations intentionally
    // (bbd150f1/4d2cd3b2; they ship for > dev.60), so the negative is tested
    // with a kernel that lacks them (dev.60), not the default.
    test('a kernel without module registrations emits no module registration wiring', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
        coreVersion: '8.0.0-dev.60',
      );

      expect(source, isNot(contains('moduleBuilder.taskRegistrars')));
      expect(source, isNot(contains('moduleBuilder.backgroundSchedules')));
    });

    test('the startup-rollback catch guards cancelAll and _teardownModules so '
        'a throwing cancelAll still yields the typed Err and runs the teardown', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );
      final catchIdx = source.indexOf('on Object catch (error, stackTrace)');
      expect(catchIdx, greaterThanOrEqualTo(0));
      final region = source.substring(catchIdx).replaceAll(RegExp(r'\s+'), ' ');

      // cancelAll is isolated: a try { wraps it and } on Object { closes
      // it, inside the catch, so a throwing scheduler cannot escape the
      // catch before the typed Err.
      // Valid Dart: the null-aware cancelAll result is captured first and
      // awaited only when non-null (`await backgroundScheduler?.cancelAll(...)`
      // is not parseable), still isolated inside the catch's try/on Object.
      expect(
        region,
        contains('final cancelFuture = backgroundScheduler?.cancelAll('),
      );
      expect(region, contains('if (cancelFuture != null)'));
      expect(region, contains('final cancelResult = await cancelFuture'));
      expect(region, contains('effectiveContext.withoutCancellation()'));
      expect(region, contains('if (cancelResult.isErr)'));
      expect(region, contains('throw cancelResult.errorOrNull!;'));
      expect(region, contains('} on Object {'));
      // _teardownModules is isolated the same way and still runs.
      expect(
        region,
        contains(
          'try { await _teardownModules(startedModules, hydratedAdapters, '
          'closeStorage); } on Object {',
        ),
      );
      // the typed Err is still returned after the guarded teardown.
      expect(region, contains('return Err<'));
    });

    group('issue #2227 emitter regressions', () {
      test(
        'F1: both task-recovery sites emit failureWire: failure.toWire()',
        () {
          final source = const DiBootstrapFactory().emitBootstrap(
            demoBootstrapSpec,
          );
          // The hand-built {'message','code'} map is gone; both recovery rows
          // (sweep and due half) carry the kernel's own wire codec so
          // appFailureFromWireChecked decodes them.
          expect(source, isNot(contains('failureWire: <String, Object?>{')));
          expect(
            source.split('failureWire: failure.toWire(),').length - 1,
            2,
            reason: 'both the sweep and the due half must use toWire()',
          );
        },
      );

      test('F2: registerDescriptors/configure throwing yields typed Err', () {
        final source = const DiBootstrapFactory().emitBootstrap(
          demoBootstrapSpec,
        );
        // Each pre-store module phase sits in a try/on Object that returns a
        // typed Err, so a throwing hook escapes run as Err(AppFailure), not
        // a raw throw (issue #2227).
        final reg = _window(
          source,
          'module.registerDescriptors(registry);',
          300,
          700,
        );
        expect(reg, contains('try {'));
        expect(reg, contains('on Object catch (error, stackTrace)'));
        expect(reg, contains('return Err<'));
        expect(reg, contains('AppFailure.from(error, stackTrace)'));

        final cfg = _window(
          source,
          'module.configure(moduleBuilder);',
          300,
          700,
        );
        expect(cfg, contains('try {'));
        expect(cfg, contains('on Object catch (error, stackTrace)'));
        expect(cfg, contains('return Err<'));
        expect(cfg, contains('AppFailure.from(error, stackTrace)'));
      });

      test('F3: a module start failure disposes the runner and owned store', () {
        final source = const DiBootstrapFactory().emitBootstrap(
          demoBootstrapSpec,
        );
        // The bootstrap tracks the store it constructed (ownedStore ctor arg
        // -> _ownedStore field) and never disposes a caller-supplied store.
        final bs = _window(source, 'final bootstrapStore', 0, 400);
        expect(bs, contains('EagerSingletonPolicy'));
        expect(bs, contains('store == null'));
        expect(bs, contains('ZfaStore(registry: registry)'));
        expect(source, contains('ownedStore: bootstrapStore,'));
        expect(source, contains('final ZfaStore? _ownedStore;'));

        // Both startup failure paths release the owned store. The runner is
        // non-null in the inner (module-start) catch — it is built before the
        // module loop — so it is called directly there, and defensively
        // (optional) in the outer catch, which can also fire before the runner
        // exists; both then return the typed Err.
        expect(
          source.split('taskRunnerForTeardown.dispose();').length - 1,
          1,
          reason: 'inner catch: runner is non-null there',
        );
        expect(
          source.split('taskRunnerForTeardown?.dispose();').length - 1,
          1,
          reason: 'outer catch: defensive optional dispose',
        );
        expect(
          source.split('bootstrapStore?.dispose();').length - 1,
          2,
          reason: 'both startup failure paths release the owned store',
        );
        final inner = _window(
          source,
          'module.start(effectiveContext);',
          200,
          900,
        );
        expect(inner, contains('_teardownModules('));
        expect(inner, contains('taskRunnerForTeardown.dispose();'));
        expect(inner, contains('bootstrapStore?.dispose();'));
        expect(inner, contains('return Err<'));
      });

      test('F5: non-default persistence fields fail closed', () {
        final source = const DiBootstrapFactory().emitBootstrap(
          demoBootstrapSpec,
        );
        // FileWal: schemaVersion is destructured and a non-default value
        // rejects with a typed AppFailure instead of being silently dropped.
        final fw = _window(source, 'FileWalPersistenceDescriptor(', 0, 500);
        expect(fw, contains(':final directoryPath'));
        expect(fw, contains(':final schemaVersion'));
        expect(source, contains('if (schemaVersion != 1)'));
        expect(source, contains('bootstrap.persistence_schema_version'));
        // Sqlite: the five table names are destructured; non-default names
        // reject rather than silently writing to the default tables.
        final sq = _window(source, 'SqlitePersistenceDescriptor(', 0, 1200);
        expect(sq, contains(':final tasksTable'));
        expect(sq, contains(':final checkpointsTable'));
        expect(sq, contains(':final idempotencyTable'));
        expect(sq, contains(':final journalTable'));
        expect(sq, contains(':final outboxTable'));
        expect(source, contains('bootstrap.persistence_table_names'));
        expect(
          source.replaceAll(RegExp(r'\s+'), ' '),
          contains('zfa_task_checkpoints'),
        );
      });
    });

    test('the inner module.start catch disposes the task runner before '
        'teardown (#2094)', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );

      // Anchor on the module loop's inner catch: a failing module.start()
      // must dispose the teardown runner before tearing the started modules
      // down, so the connectivity listener wired into ZfaTaskRunner is not
      // leaked (issue #2094).
      final moduleStart = source.indexOf(
        'final started = await module.start(effectiveContext);',
      );
      expect(moduleStart, isNonNegative);
      final innerCatch = source.indexOf(
        '} on Object catch (error, stackTrace) {',
        moduleStart,
      );
      expect(innerCatch, greaterThan(moduleStart));
      // The emitted teardown call is multi-line at this nesting depth (the
      // single line exceeds the formatter width), so match it with a
      // whitespace-insensitive regex.
      final innerRegion = source.substring(innerCatch, innerCatch + 600);
      final dispose = innerRegion.indexOf('taskRunnerForTeardown.dispose();');
      expect(
        dispose,
        greaterThanOrEqualTo(0),
        reason:
            'inner module.start catch does not dispose taskRunnerForTeardown',
      );
      final teardown = RegExp(
        r'_teardownModules\(\s*startedModules,\s*hydratedAdapters,\s*'
        r'closeStorage,\s*\)',
      ).firstMatch(innerRegion.substring(dispose));
      expect(
        teardown,
        isNotNull,
        reason:
            'inner module.start catch does not tear down modules after '
            'disposing the runner',
      );
    });
  });

  group('ZfaBackgroundShutdownPolicy emission (#2100)', () {
    // dev.61 ships the background scheduler port (it is > dev.51, the last
    // kernel without it), so the policy enum, the defaulted run parameter, the
    // constructor field and the exhaustive dispose switch are all emitted.
    const recent = '8.0.0-dev.61';
    // dev.51 is the last kernel WITHOUT the port: none of the new surface may
    // appear, so the pre-#2100 output is unchanged for old kernels.
    const legacy = '8.0.0-dev.51';

    test('emits ZfaBackgroundShutdownPolicy and the defaulted run parameter '
        'when the kernel ships the scheduler port (#2100)', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
        coreVersion: recent,
      );

      // The policy enum, both values, declared in the emitted library.
      expect(source, contains('enum ZfaBackgroundShutdownPolicy'));
      expect(source, contains('cancelAll'));
      expect(source, contains('preserveScheduled'));

      // ZFA007: a policy VALUE with a default, never a bool flag. The run
      // parameter is optional and defaults to cancelAll, preserving #1452.
      // The formatter wraps the long default across lines, so compare
      // whitespace-normalized (as the lease/drain knob assertions do).
      final flat = source.replaceAll(RegExp(r'\s+'), ' ');
      expect(
        flat,
        contains(
          'ZfaBackgroundShutdownPolicy backgroundShutdown = '
          'ZfaBackgroundShutdownPolicy.cancelAll',
        ),
      );
    });

    test('dispose switches exhaustively on the policy and only cancels on '
        'cancelAll (#2100)', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
        coreVersion: recent,
      );

      final disposeStart = source.indexOf('Future<void> dispose() async {');
      expect(disposeStart, isNonNegative);
      final dispose = source.substring(disposeStart);
      // The policy switch sits in the scheduler block, before the drain.
      final switchStart = dispose.indexOf('switch (_backgroundShutdownPolicy)');
      expect(switchStart, greaterThanOrEqualTo(0));
      final drainStart = dispose.indexOf('drainStartedAt', switchStart);
      expect(drainStart, greaterThan(switchStart));
      final switchRegion = dispose.substring(switchStart, drainStart);

      // Exhaustive: both cases, no default.
      expect(
        switchRegion,
        contains('case ZfaBackgroundShutdownPolicy.cancelAll:'),
      );
      expect(
        switchRegion,
        contains('case ZfaBackgroundShutdownPolicy.preserveScheduled:'),
      );
      expect(switchRegion, isNot(contains('default:')));

      // cancelAll cancels; the preserveScheduled branch does not.
      final cancelCase = switchRegion.indexOf(
        'case ZfaBackgroundShutdownPolicy.cancelAll:',
      );
      final preserveCase = switchRegion.indexOf(
        'case ZfaBackgroundShutdownPolicy.preserveScheduled:',
      );
      expect(cancelCase, greaterThanOrEqualTo(0));
      expect(preserveCase, greaterThan(cancelCase));
      expect(
        switchRegion.substring(cancelCase, preserveCase),
        contains('scheduler.cancelAll'),
      );
      expect(
        switchRegion.substring(preserveCase),
        isNot(contains('scheduler.cancelAll')),
      );
    });

    test('the constructor stores the policy on a private field and the run '
        'body passes it (#2100)', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
        coreVersion: recent,
      );

      // The private final field the dispose switch reads.
      expect(source, contains('_backgroundShutdownPolicy'));
      // The run body forwards the parameter into the private constructor.
      expect(source, contains('backgroundShutdown: backgroundShutdown,'));
      // The constructor binds the public parameter to the private field.
      expect(
        source,
        contains('_backgroundShutdownPolicy = backgroundShutdown'),
      );
    });

    test('a kernel without the scheduler port emits neither the enum, the '
        'field nor the parameter (#2100)', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
        coreVersion: legacy,
      );

      expect(source, isNot(contains('ZfaBackgroundShutdownPolicy')));
      expect(source, isNot(contains('_backgroundShutdownPolicy')));
      expect(source, isNot(contains('backgroundShutdown')));
      // The old dispose has no scheduler block at all on dev.51 (#1452
      // negative), so no cancelAll is emitted either.
      expect(source, isNot(contains('cancelAll')));
    });

    test('the startup-failure rollback still cancels partial registrations '
        'regardless of the policy (#2100, AC2)', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
        coreVersion: recent,
      );

      // The run body (before dispose) contains the rollback; the policy switch
      // lives only in dispose, so the run body must not carry it.
      final runStart = source.indexOf(
        'static Future<Result<ZuraffaBootstrap, AppFailure>> run(',
      );
      final disposeStart = source.indexOf('Future<void> dispose() async {');
      expect(runStart, isNonNegative);
      expect(disposeStart, greaterThan(runStart));
      final runBody = source.substring(runStart, disposeStart);

      // The rollback cancels the armed module schedules...
      expect(runBody, contains('moduleSchedulesRegistered'));
      expect(runBody, contains('backgroundScheduler?.cancelAll'));
      // ...and is NOT wrapped in the new policy switch, so it stays
      // unconditional even when the policy is preserveScheduled.
      expect(runBody, isNot(contains('switch (_backgroundShutdownPolicy)')));
    });
    test('the due-recovery half times resumeDue on the context clock and '
        'reports the measured elapsedMillis for a failed due outcome (#2136)', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );
      final flat = source.replaceAll(RegExp(r'\s+'), ' ');

      // The due half is timed on the context clock around the resumeDue call...
      expect(
        flat,
        contains('final dueStartedAt = effectiveContext.clock.now;'),
      );
      expect(flat, contains('final dueElapsedRaw'));
      expect(flat, contains('.difference(dueStartedAt)'));
      expect(flat, contains('.inMilliseconds'));
      // ...and the elapsed is clamped to >= 0 before it reaches the report.
      expect(flat, contains('final dueElapsedMillis'));
      expect(flat, contains('dueElapsedRaw < 0 ? 0 : dueElapsedRaw'));

      // The dueOutcomes failure row reports the measured elapsed, not a
      // literal 0 — the reported bug (#2136).
      final dueLoopStart = source.indexOf(
        'for (final outcome in dueOutcomes) {',
      );
      expect(dueLoopStart, isNonNegative);
      final dueLoop = source
          .substring(dueLoopStart)
          .replaceAll(RegExp(r'\s+'), ' ');
      expect(
        dueLoop,
        contains(
          'durationMillis: durationsMillis[outcome.taskId] ?? dueElapsedMillis',
        ),
      );
      // Negative control: the old literal-0 fallback is gone from the due path.
      expect(dueLoop, isNot(contains('durationsMillis[outcome.taskId] ?? 0')));
    });
  });

  group('#2280 startup-failure resource leaks (regression)', () {
    test('the self-created ZfaPool is closed in a finally, so a throwing '
        'resumeDue() cannot leak it', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );
      final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

      final poolCreate = normalized.indexOf(
        'final pool = recoveryPool ?? ZfaPool(resumeConcurrency);',
      );
      expect(
        poolCreate,
        isNonNegative,
        reason: 'the resume pool must be created',
      );

      // The close must sit in a finally that also guards the throwing resume
      // sweep — not as a bare statement after it that a throw skips.
      expect(
        normalized,
        contains(
          '} finally { if (recoveryPool == null) { await pool.close(); } }',
        ),
        reason:
            'the self-created pool must be closed in a finally, not as a bare '
            'statement after the sweep that a throwing resumeDue() skips',
      );

      // resumeDue (which can throw) is inside the guarded try, before the finally.
      final resumeDue = normalized.indexOf(
        'resumeDue(effectiveContext, pool: pool)',
        poolCreate,
      );
      final fin = normalized.indexOf(
        '} finally { if (recoveryPool == null)',
        poolCreate,
      );
      expect(resumeDue, isNonNegative);
      expect(resumeDue, lessThan(fin));
    });

    test('a failing module.start() disposes taskRunnerForTeardown before '
        'returning Err', () {
      final source = const DiBootstrapFactory().emitBootstrap(
        demoBootstrapSpec,
      );
      final normalized = source.replaceAll(RegExp(r'\s+'), ' ');

      final startIdx = normalized.indexOf(
        'final started = await module.start(effectiveContext);',
      );
      expect(
        startIdx,
        isNonNegative,
        reason: 'the module start loop must be emitted',
      );

      final catchIdx = normalized.indexOf(
        '} on Object catch (error, stackTrace) {',
        startIdx,
      );
      expect(
        catchIdx,
        greaterThan(startIdx),
        reason: 'the per-module failure catch must follow module.start',
      );

      final blockEnd = normalized.indexOf('return Err<', catchIdx);
      final block = normalized.substring(catchIdx, blockEnd);
      expect(
        block,
        contains('taskRunnerForTeardown.dispose();'),
        reason: 'the module-start failure teardown must dispose taskRunnerForTeardown',
      );
    });
  });
}
