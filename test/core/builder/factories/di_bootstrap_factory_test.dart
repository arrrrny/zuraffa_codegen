import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import 'di_bootstrap_api_helpers.dart';

const _twoTaskSpec = DiBootstrapSpec(
  className: 'ZuraffaBootstrap',
  durableUseCases: <DurableUseCaseBindingSpec>[
    DurableUseCaseBindingSpec(
      useCaseName: 'CheckoutOrder',
      fieldName: 'checkoutOrder',
      importUri: 'package:my_app/application/checkout_order_usecase.dart',
      constructorArgs: <String, String>{'paymentGateway': 'paymentGateway'},
    ),
    DurableUseCaseBindingSpec(
      useCaseName: 'FulfillShipment',
      fieldName: 'fulfillShipment',
      importUri: 'package:my_app/application/fulfill_shipment_usecase.dart',
    ),
  ],
  supervisedIntents: <SupervisedIntentBindingSpec>[
    SupervisedIntentBindingSpec(
      intentName: 'SyncCatalogIntent',
      intentType: 'SyncCatalogIntent',
      outputType: 'int',
      useCaseParamName: 'syncCatalogUseCase',
      useCaseType: 'ZfaUseCase<SyncCatalogIntent, int>',
      importUris: <String>['package:my_app/domain/sync_catalog_intent.dart'],
    ),
  ],
  externalDependencies: <String, String>{'paymentGateway': 'PaymentGateway'},
);

/// The real-shaped spec: the zuraffa bootstrap has NO durable use cases
/// (`expectedDurableTaskNames` is empty in the emitted package file), so the
/// ≤600-LOC root ceiling is asserted on a spec without use cases. Mirrors the
/// `DiBootstrapFactory.emit` spec construction (includeContainer false, the
/// storage/process-owner imports, the default policies, every backend).
const _plainSpec = DiBootstrapSpec(
  includeContainer: false,
  processOwnerImport:
      '../data/providers/process_idempotency_owner_provider.dart',
  jsonlStorageImport: '../infrastructure/durable/jsonl_durable_storage.dart',
  sqliteStorageImport: '../infrastructure/durable/sqlite_durable_storage.dart',
);

int _lineCount(String source) => source.split('\n').length;

/// The public API of [ZuraffaBootstrap] + [ZfaModule] + [ZfaStartupReport]
/// in a single-file library.
Set<String> _singlePublicApi(CompilationUnit u) {
  final out = <String>{};
  for (final name in ['ZuraffaBootstrap', 'ZfaModule', 'ZfaStartupReport']) {
    final c = bootstrapClassNamed(u, name);
    if (c != null) out.addAll(bootstrapMembersOfClass(c));
  }
  return out;
}

/// The public API of the same three types in the #1866 root+facade+part
/// emission (#2020 adds the facade part): the facade part's `ZuraffaBootstrap`
/// members plus `ZfaModule`/`ZfaStartupReport` (top-level in the root) compose
/// `ZuraffaBootstrap`; the lifecycle part holds only the private top-level
/// `_runBootstrap`. (#1866/#2020)
Set<String> _splitPublicApi(
  CompilationUnit root,
  CompilationUnit facade,
  CompilationUnit part,
) {
  final rootClass = bootstrapClassNamed(facade, 'ZuraffaBootstrap')!;
  final out = <String>{...bootstrapMembersOfClass(rootClass)};
  for (final name in ['ZfaModule', 'ZfaStartupReport']) {
    final c = bootstrapClassNamed(root, name);
    if (c != null) out.addAll(bootstrapMembersOfClass(c));
  }
  expect(
    bootstrapHasTopLevelFunction(part, '_runBootstrap'),
    isTrue,
    reason: 'part must declare the top-level _runBootstrap',
  );
  return out;
}

void main() {
  group('DiBootstrapFactory (#106)', () {
    test('emits syntactically valid ZuraffaBootstrap wiring storage, registry, '
        'idempotency, supervisor and recovery', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(_twoTaskSpec);

      final parsed = parseString(content: emitted);
      expect(parsed.errors, isEmpty);

      final classes = parsed.unit.declarations.whereType<ClassDeclaration>();
      // The library carries the bootstrap and its private process-owner
      // helper (#347); the composition root is the named one.
      expect(
        classes
            .singleWhere(
              (c) => c.namePart.typeName.lexeme == 'ZuraffaBootstrap',
            )
            .namePart
            .typeName
            .lexeme,
        'ZuraffaBootstrap',
      );

      // Exhaustive sealed ZfaPersistenceDescriptor wiring. issue #2227:
      // the FileWal arm destructures schemaVersion and the Sqlite arm
      // destructures the five table names, both fail-closed.
      expect(emitted, contains('schemaVersion != 1'));
      expect(emitted, contains('bootstrap.persistence_schema_version'));
      expect(emitted, contains(':final tasksTable'));
      expect(emitted, contains('bootstrap.persistence_table_names'));
      expect(emitted, contains('JsonlDurableStorage.open(jsonlFile)'));
      expect(emitted, contains('SqliteDurableStorage.open('));
      expect(emitted, contains('database: sqliteDatabase,'));
      expect(emitted, contains('case InMemoryPersistenceDescriptor():'));
      expect(emitted, isNot(contains('HiveCePersistenceDescriptor')));

      // Durable task registration and the completeness gate. The const list
      // is asserted whitespace-tolerantly: `dart format` wraps it across
      // lines once it exceeds the page width, and the shape test must pin
      // the declared names, not the formatter's line breaking.
      expect(
        emitted,
        matches(
          RegExp(
            r'static const List<String> expectedDurableTaskNames = '
            r'<String>\[\s*["\x27]CheckoutOrder["\x27],\s*'
            r'["\x27]FulfillShipment["\x27],?\s*\];',
          ),
        ),
      );
      expect(
        emitted,
        contains(
          'registerCheckoutOrderDurableTask(taskRegistry, checkoutOrder);',
        ),
      );
      expect(
        emitted,
        contains(
          'registerFulfillShipmentDurableTask(taskRegistry, '
          'fulfillShipment);',
        ),
      );
      expect(
        emitted,
        contains('verifyTaskRegistryCompleteness(registeredTaskNames);'),
      );

      // Idempotency TTL sweep, supervised intent binding, WAL recovery and
      // the task resume sweep.
      expect(emitted, contains('idempotencyStore.compactOlderThan('));
      expect(emitted, contains("intentName: 'SyncCatalogIntent'"));
      // ZFC-D1: replay safety is the intent archetype's decision, so the
      // emitted binding carries no call-site flag.
      expect(emitted, isNot(contains('replaySafe')));
      expect(emitted, contains('supervisor.recover(effectiveContext)'));
      // #233: the resume sweep is bounded per task, never the unbounded
      // sequential resumeAll.
      expect(emitted, contains('.resumeOne(record, taskContext)'));
      expect(emitted, isNot(contains('taskRunner.resumeAll(')));
      expect(emitted, contains('pool.withResource<ZfaTaskResumeOutcome>('));

      // The runner's owner identity is host-supplied, defaulting to the
      // generated process-owner capability (#877) — applied ONCE, into
      // the one owner id both lease-holding seams read (#347). The identity
      // is a plain string: a private `*Service` implementation emitted in
      // the bootstrap was a ZFA002 finding (arrrrny/zuraffa_codegen#1179).
      expect(emitted, contains('String? ownerId,'));
      expect(emitted, isNot(contains('_ProcessOwner')));
      expect(
        emitted,
        matches(
          RegExp(
            r'final processOwnerId =\s+'
            r'ownerId \?\? ProcessIdempotencyOwnerProvider\(\)\.ownerId;',
          ),
        ),
      );
      expect(emitted, isNot(contains('owner.ownerId')));
      expect(emitted, isNot(contains('pid.toString()')));

      // Recovery durations come from the context clock, so a ZfaVirtualClock
      // drives them; assert the reads themselves, not the doc text that names
      // the clock (#493 review). No Stopwatch/Timer is emitted for recovery.
      // The ONE real-time read is dispose()'s shared drain deadline (the
      // kernel's own drainAndClose times its budget the same way), so the
      // assertion is scoped to everything before dispose. Whitespace is
      // tolerated because the emitter formats its output.
      expect(
        emitted,
        contains('final startedAt = effectiveContext.clock.now;'),
      );
      expect(
        emitted,
        matches(RegExp(r'clock\.now\s*\.difference\(taskStartedAt\)')),
      );
      expect(
        emitted,
        matches(RegExp(r'clock\.now\s*\.difference\(startedAt\)')),
      );
      final beforeDispose = emitted.substring(
        0,
        emitted.indexOf('Future<void> dispose() async {'),
      );
      expect(beforeDispose, isNot(contains('Stopwatch()')));
      expect(beforeDispose, isNot(contains('Timer(')));
      // A masked/unreadable procfs entry and the wall-clock fallback are the
      // process-owner capability's ladder now (#877): the bootstrap consumes
      // its identity and derives nothing itself.
      expect(emitted, isNot(contains('FileSystemException')));
      expect(emitted, isNot(contains('microsecondsSinceEpoch')));
      // A backward clock step cannot report a negative duration.
      expect(
        emitted,
        matches(
          RegExp(r'taskElapsedMillis < 0\s*\?\s*0\s*:\s*taskElapsedMillis'),
        ),
      );
      expect(
        emitted,
        matches(RegExp(r'elapsedMillis < 0\s*\?\s*0\s*:\s*elapsedMillis')),
      );

      // Storage lock cleanup on initialization error and dispose().
      expect(emitted, contains('await closeStorage();'));
      expect(emitted, contains('await _closeStorage();'));

      // Never emits `Impl`.
      expect(emitted, isNot(contains('Impl')));
    });

    test('a module that fails to start is torn down with the started ones '
        '(#597)', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(_twoTaskSpec);

      expect(parseString(content: emitted).errors, isEmpty);
      // The module joins the teardown list BEFORE its start result is checked:
      // a failed start may still have acquired resources, and `stop()` is
      // documented idempotent and safe after a partial start (zuraffa_core's
      // module contract).
      expect(
        emitted,
        matches(
          RegExp(
            r'startedModules\.add\(module\);\s*'
            r'final started = await module\.start\(effectiveContext\);',
          ),
        ),
      );
      // Both failure paths run ONE teardown helper, so the start-failure catch
      // and the outer catch cannot drift.
      expect(
        emitted,
        matches(
          RegExp(
            r'Future<void> _teardownModules\(\s*'
            r'List<ZfaModule> startedModules,\s*'
            r'List<ZfaStoreAdapter> hydratedAdapters,\s*'
            r'Future<void> Function\(\) closeStorage,\s*'
            r'\) async \{\s*'
            r'for \(final startedModule in startedModules\.reversed\) \{',
          ),
        ),
      );
      // The adapters hydrated before the failure own live handles too: they
      // are disposed in reverse, each isolated, before the storage lock goes.
      expect(
        emitted,
        matches(
          RegExp(
            r'for \(final hydratedAdapter in hydratedAdapters\.reversed\) \{\s*'
            r'try \{\s*'
            r'await hydratedAdapter\.dispose\(\);\s*'
            r'\} on Object \{\s*'
            r'// Isolated: one failing adapter must not skip the rest\.',
          ),
        ),
      );
      expect(
        RegExp(
          r'await _teardownModules\(\s*startedModules,\s*hydratedAdapters,\s*closeStorage,?\s*\)',
        ).allMatches(emitted),
        hasLength(2),
      );
      // Declared beside startedModules: a list declared inside the try is out
      // of the outer catch's scope, and so is the runner handle the catch must
      // dispose (zuraffa#2540 finding 3).
      expect(
        emitted,
        matches(
          RegExp(
            r'final startedModules = <ZfaModule>\[\];\s*'
            r'final hydratedAdapters = <ZfaStoreAdapter>\[\];\s*'
            r'ZfaTaskRunner\? taskRunnerForTeardown;\s*'
            // #1434/#2574 legitimately arm module schedules before the main
            // try, and #2227 adds the bootstrap-owned store handle, so the
            // teardown handles and the store handle stay outside it either
            // way; the extra lines are tolerated (zuraffa#2540 scoping holds).
            r'(?:var moduleSchedulesRegistered = false;\s*)?'
            r'(?:final bootstrapStore =[\s\S]*?\:\s*null;\s*)?'
            r'try \{',
          ),
        ),
      );
    });

    test('the sync transport is typed Object?, never dynamic (#2515)', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(_twoTaskSpec);

      expect(parseString(content: emitted).errors, isEmpty);
      // `Object?` is the same top type without opting the public surface out
      // of type checking.
      expect(
        emitted,
        contains(
          'final ZfaSyncTransport<ZorphyEntityBase<Object?>, Object?>? '
          'syncTransport;',
        ),
      );
      expect(
        emitted,
        contains('ZfaSyncTransport<ZorphyEntityBase<Object?>, Object?>? sync,'),
      );
      expect(emitted, isNot(contains('ZorphyEntityBase<dynamic>')));
    });

    test('run accepts the caller store so the container never resolves a '
        'second ZfaStore (zuraffa_codegen#521)', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(_twoTaskSpec);

      expect(parseString(content: emitted).errors, isEmpty);
      // The store the caller's adapters were hydrated into is the ONLY store
      // the container may expose: accepting it is what makes the identity hold
      // without duplicating references by hand.
      expect(emitted, contains('ZfaStore? store,'));
      // issue #2227: the bootstrap tracks the store it constructed itself
      // and reuses the caller's store instead of resolving a second ZfaStore
      // (#521) — the eager arm builds only when no store was supplied.
      expect(
        emitted,
        matches(
          RegExp(
            r'final bootstrapStore\s*=\s*singletons is EagerSingletonPolicy\s*'
            r'&&\s*store\s*==\s*null',
          ),
        ),
      );
      expect(
        emitted,
        matches(
          RegExp(r'final containerStore\s*=\s*store\s*\?\?\s*bootstrapStore;'),
        ),
      );
      expect(emitted, contains('store: containerStore,'));
      expect(
        emitted,
        isNot(
          contains('EagerSingletonPolicy() => ZfaStore(registry: registry)'),
        ),
      );
    });

    test('recovery resumes due retries and reports what is still waiting', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(_twoTaskSpec);

      expect(parseString(content: emitted).errors, isEmpty);
      // A parked retry is resumed by its due instant, never by the immediate
      // incomplete-task sweep, which would defeat the backoff.
      expect(emitted, contains('record.status != ZfaTaskStatus.waiting'));
      expect(emitted, contains('taskRunner.resumeDue('));
      expect(emitted, contains('pool: pool'));
      // A due retry is classified like the sweep: a success counts toward
      // recoveredTasks and a failure becomes a report row, never a silent drop.
      expect(emitted, contains('for (final outcome in dueOutcomes) {'));
      expect(
        emitted,
        matches(
          RegExp(
            r'durationMillis:\s*'
            r'durationsMillis\[outcome\.taskId\] \?\? dueElapsedMillis',
          ),
        ),
      );
      expect(emitted, contains('waitingTasks: waitingTasks'));
      expect(emitted, contains('final int waitingTasks;'));
    });

    test('run accepts a registerTasks hook invoked after the container exists '
        'and before recovery', () {
      // arrrrny/zuraffa_codegen#782 (2): a host registers its durable task
      // hydrators INSIDE run, before WAL recovery and the resume sweep, so an
      // interrupted durable task is resumed by recovery instead of waiting
      // for a registration that only happens after run returns.
      final emitted = const DiBootstrapFactory().emitBootstrap(_twoTaskSpec);

      expect(parseString(content: emitted).errors, isEmpty);
      // The hook's contract: the container, the registry and the runner, as
      // an OPTIONAL named parameter a host that has nothing to register omits.
      final runStart = emitted.indexOf(
        'static Future<Result<ZuraffaBootstrap, AppFailure>> run(',
      );
      expect(runStart, isNonNegative);
      // The formatter reflows a long function type, so collapse its line
      // breaks the way the formatter itself would before matching.
      final runParameters = emitted
          .substring(runStart, emitted.indexOf('async {', runStart))
          .replaceAll(RegExp(r'\s+'), ' ')
          .replaceAll(RegExp(r'\(\s+'), '(')
          .replaceAll(RegExp(r',\s+\)'), ')')
          .replaceAll(RegExp(r'\s+\)'), ')');
      expect(
        runParameters,
        contains(
          'void Function(ZfaContainer container, ZfaTaskRegistry registry, '
          'ZfaTaskRunner runner, Set<String> registeredTaskNames)? '
          'registerTasks',
        ),
      );
      expect(runParameters, isNot(contains('required void Function')));
      expect(
        emitted,
        matches(
          RegExp(
            r'registerTasks\?\.call\(\s*container,\s*taskRegistry,\s*'
            r'taskRunner,\s*registeredTaskNames,?\s*\)',
          ),
        ),
      );
      final container = emitted.indexOf('final container = ZfaContainer(');
      final hookCall = emitted.indexOf('registerTasks?.call(');
      // #1158: the hook runs BEFORE completeness is verified, so a name it
      // registers satisfies the check; recovery stays after both.
      final verify = emitted.indexOf(
        'verifyTaskRegistryCompleteness(registeredTaskNames);',
      );
      final recovery = emitted.indexOf('switch (recovery)');
      expect(container, isNonNegative);
      expect(hookCall, greaterThan(container));
      expect(verify, greaterThan(hookCall));
      expect(recovery, greaterThan(verify));
    });

    test('run threads an optional caller-owned SQLite connection into the '
        'durable storage (#782)', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(_twoTaskSpec);

      expect(parseString(content: emitted).errors, isEmpty);
      // One connection for the host's rows store and the durable runtime:
      // the host opens it, hands it in, and both write through it.
      expect(emitted, contains('Database? sqliteDatabase'));
      // The formatter wraps the call, so match the argument, not the line.
      expect(emitted, contains('SqliteDurableStorage.open('));
      expect(emitted, contains('database: sqliteDatabase,'));
      // The type is named in the bootstrap library, so sqlite3 is imported
      // from the same package the durable storage itself imports.
      expect(emitted, contains("import 'package:sqlite3/sqlite3.dart';"));
    });

    test(
      'a suffixed useCaseName binds one class, one helper, one task name',
      () {
        // zuraffa_codegen#171: this spec used to concatenate both names, so a
        // binding built from the class-name spelling emitted
        // `UpdateProductUseCaseUseCase` and `registerUpdateProductUseCaseDurableTask`
        // — neither of which `usecases/update_product.dart` declares.
        const suffixed = DiBootstrapSpec(
          className: 'ZuraffaBootstrap',
          durableUseCases: <DurableUseCaseBindingSpec>[
            DurableUseCaseBindingSpec(
              useCaseName: 'UpdateProductUseCase',
              fieldName: 'updateProduct',
              importUri: 'package:my_app/usecases/update_product.dart',
            ),
          ],
        );
        final emitted = const DiBootstrapFactory().emitBootstrap(suffixed);

        expect(parseString(content: emitted).errors, isEmpty);
        expect(
          emitted,
          contains('final updateProduct = UpdateProductUseCase('),
        );
        expect(
          emitted,
          contains(
            'registerUpdateProductDurableTask(taskRegistry, updateProduct);',
          ),
        );
        expect(
          emitted,
          matches(
            RegExp(
              r'static const List<String> expectedDurableTaskNames = '
              r'<String>\[\s*["\x27]UpdateProduct["\x27],?\s*\];',
            ),
          ),
        );
        expect(emitted, contains("registeredTaskNames.add('UpdateProduct');"));
        expect(emitted, isNot(contains('UpdateProductUseCaseUseCase')));
        expect(
          emitted,
          isNot(contains('registerUpdateProductUseCaseDurableTask')),
        );
      },
    );

    test('threads an optional ownerId into the emitted run, defaulting to '
        'this process id', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(_twoTaskSpec);

      expect(emitted, contains('String? ownerId'));
      // One owner, built from the host value with the generated process-owner
      // capability as the fallback; the task runner and the idempotency store
      // then BOTH read `owner.ownerId`, so a process can never lease under two
      // identities (#347, #877).
      expect(emitted, isNot(contains('_ProcessOwner')));
      expect(
        emitted,
        matches(
          RegExp(
            r'final processOwnerId =\s+'
            r'ownerId \?\? ProcessIdempotencyOwnerProvider\(\)\.ownerId;',
          ),
        ),
      );
      final consumers = RegExp(r'ownerId: ([^,\n]+),')
          .allMatches(emitted)
          .map((match) => match.group(1)!.trim())
          .toList();
      expect(consumers, hasLength(2));
      expect(consumers.every((value) => value == 'processOwnerId'), isTrue);
    });

    test('emits empty expectedDurableTaskNames with no durable use cases', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(
        const DiBootstrapSpec(),
      );

      final parsed = parseString(content: emitted);
      expect(parsed.errors, isEmpty);
      expect(
        emitted,
        matches(
          RegExp(
            r'static const List<String> expectedDurableTaskNames = '
            r'<String>\[\s*\];',
          ),
        ),
      );
    });

    test('omits the vacuous registry-completeness throw when the spec '
        'declares no durable use cases (#1918)', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(
        const DiBootstrapSpec(),
      );

      // No durable task is declared, so the completeness check has nothing
      // to verify: the throwing branch must not be emitted — it would be an
      // unreachable throw and a structurally dead coverage gap
      // (zuraffa_codegen#1918).
      expect(
        emitted,
        isNot(contains('Incomplete ZfaTaskRegistry registration')),
      );
      // The check still exists and the run body still calls it unconditionally,
      // so removing the method would break compilation; it must be a no-op.
      expect(emitted, contains('static void verifyTaskRegistryCompleteness'));
      expect(
        emitted,
        contains('verifyTaskRegistryCompleteness(registeredTaskNames);'),
      );
    });

    test('keeps the registry-completeness throw when the spec declares '
        'durable use cases (#1918)', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(_twoTaskSpec);

      // The throwing branch stays reachable for a kernel that actually
      // declares durable tasks — the no-op is empty-spec only (#1918).
      expect(emitted, contains('Incomplete ZfaTaskRegistry registration'));
      expect(emitted, contains('bootstrap.task_registry_incomplete'));
    });

    test('declares ZfaContainer beside the bootstrap by default', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(
        const DiBootstrapSpec(),
      );

      expect(emitted, contains('final class ZfaContainer'));
      expect(emitted, isNot(contains('show ZfaContainer')));
    });

    test('imports ZfaContainer, and never re-declares it, when the container '
        'lives in another library', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(
        const DiBootstrapSpec(includeContainer: false),
      );

      // One type, one declaration: the bootstrap consumes the container the
      // other library owns (arrrrny/zuraffa#2437).
      expect(
        emitted,
        contains("import 'zfa_container.dart' show ZfaContainer;"),
      );
      expect(emitted, isNot(contains('final class ZfaContainer')));
    });

    test('the container import URI is the spec\'s, so a consumer can point it '
        'at the kernel barrel', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(
        const DiBootstrapSpec(
          includeContainer: false,
          containerImport: 'package:zuraffa/zuraffa.dart',
        ),
      );

      expect(emitted, contains("import 'package:zuraffa/zuraffa.dart'"));
      // ONE import carries both types: the spec's container URI is also the
      // process-owner capability's, so the show lists union.
      expect(
        emitted,
        contains('show ProcessIdempotencyOwnerProvider, ZfaContainer;'),
      );
    });

    test('registers each declared reaction on the bus, typed and bounded', () {
      const spec = DiBootstrapSpec(
        reactions: <ReactionBindingSpec>[
          ReactionBindingSpec(
            inputType: 'ScrapeRunCompleted',
            outputType: 'ScrapeRunOutcome',
            reactionId: "refresh's_next",
            toIntent: 'RefreshListingsIntent(attempt: outcome.attempt)',
            importUri: 'package:my_app/reactions.dart',
            maxDepth: 3,
            retryKey: 'outcome.attempt',
          ),
          ReactionBindingSpec(
            inputType: 'EchoEvent',
            outputType: 'EchoOutcome',
            reactionId: 'echo_again',
            toIntent: 'EchoEvent()',
            importUri: 'package:my_app/reactions.dart',
          ),
        ],
      );
      final emitted = const DiBootstrapFactory().emitBootstrap(spec);

      expect(parseString(content: emitted).errors, isEmpty);
      expect(emitted, contains("import 'package:my_app/reactions.dart';"));
      expect(
        emitted,
        contains(
          'reactionBus.onSuccess<ScrapeRunCompleted, ScrapeRunOutcome>(',
        ),
      );
      // The reaction id is a Dart string literal, so a quote in it cannot
      // break the emitted source.
      expect(emitted, contains(r"reactionId: 'refresh\'s_next',"));
      expect(emitted, contains('maxDepth: 3,'));
      expect(
        emitted,
        contains('retryKey: (event, outcome) => outcome.attempt,'),
      );
      // A reaction that declares neither bound emits neither argument.
      expect(
        emitted,
        contains(
          'reactionBus.onSuccess<EchoEvent, EchoOutcome>(\n'
          '        (event, outcome) => EchoEvent(),\n'
          "        reactionId: 'echo_again',\n"
          '      );',
        ),
      );
    });

    test('leases tasks and idempotency under ONE owner, read from '
        'IdempotencyOwnerService and supplied by the host (#347)', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(_twoTaskSpec);
      expect(parseString(content: emitted).errors, isEmpty);

      // No emitted bootstrap passes the startup trace id as an owner: the
      // trace is per-operation, the owner is per-process.
      expect(emitted, isNot(matches(RegExp(r'ownerId:\s*[^,\n]*traceId'))));

      // The host supplies the identity, and both lease-holding seams read
      // the SAME expression, so one process can never lease under two.
      expect(emitted, matches(RegExp(r'String\?\s+ownerId')));
      final owners = RegExp(r'ownerId: ([^,\n]+),')
          .allMatches(emitted)
          .map((match) => match.group(1)!.trim())
          .toList();
      expect(owners, hasLength(2));
      expect(owners[0], owners[1]);
      expect(owners[0], 'processOwnerId');

      // The identity comes from the kernel's owner port, and its default is
      // the generated capability's own identity rather than a per-call
      // invention (#877).
      expect(emitted, isNot(contains('implements IdempotencyOwnerService')));
      expect(emitted, contains('ProcessIdempotencyOwnerProvider().ownerId'));
    });
  });

  group('DiBootstrapSpec field propagation (review finding on #358)', () {
    const original = DiBootstrapSpec(
      className: 'CustomBootstrap',
      jsonlStorageImport: 'custom_jsonl_storage.dart',
      sqliteStorageImport: 'custom_sqlite_storage.dart',
      durableUseCases: <DurableUseCaseBindingSpec>[
        DurableUseCaseBindingSpec(
          useCaseName: 'CheckoutOrder',
          fieldName: 'checkoutOrder',
          importUri: 'package:my_app/checkout_order.dart',
          constructorArgs: <String, String>{'paymentGateway': 'paymentGateway'},
        ),
      ],
      supervisedIntents: <SupervisedIntentBindingSpec>[
        SupervisedIntentBindingSpec(
          intentName: 'SyncCatalogIntent',
          intentType: 'SyncCatalogIntent',
          outputType: 'int',
          useCaseParamName: 'syncCatalogUseCase',
          useCaseType: 'ZfaUseCase<SyncCatalogIntent, int>',
          importUris: <String>['package:my_app/sync_catalog_intent.dart'],
        ),
      ],
      externalDependencies: <String, String>{
        'paymentGateway': 'PaymentGateway',
      },
      extraImports: <String>['package:my_app/extra.dart'],
      reactions: <ReactionBindingSpec>[
        ReactionBindingSpec(
          inputType: 'ScrapeRunCompleted',
          outputType: 'ScrapeRunOutcome',
          reactionId: 'ScheduleNextRefresh',
          toIntent: 'RefreshListingsIntent(attempt: outcome.attempt)',
          importUri: 'package:my_app/reactions.dart',
          maxDepth: 3,
          retryKey: 'outcome.attempt',
        ),
      ],
      defaultIdempotencyTtl: Duration(minutes: 5),
      singletonPolicy: ZfaSingletonPolicy.lazy(),
      recoveryPolicy: ZfaRecoveryPolicy.deferRecovery(),
      includeContainer: false,
      containerImport: 'custom_container.dart',
      processOwnerImport: 'custom_process_owner.dart',
    );
    const contract = ZfaDiBootstrapDescriptor(
      entrypoint: 'main',
      singletonPolicy: ZfaSingletonPolicy.eager(),
      recoveryPolicy: ZfaRecoveryPolicy.recoverOnStartup(),
    );

    void expectEveryFieldOf(
      DiBootstrapSpec result,
      DiBootstrapSpec source, {
      required ZfaSingletonPolicy singletonPolicy,
      required ZfaRecoveryPolicy recoveryPolicy,
    }) {
      expect(result.className, source.className);
      expect(result.jsonlStorageImport, source.jsonlStorageImport);
      expect(result.sqliteStorageImport, source.sqliteStorageImport);
      expect(result.durableUseCases, source.durableUseCases);
      expect(result.supervisedIntents, source.supervisedIntents);
      expect(result.reactions, source.reactions);
      expect(result.externalDependencies, source.externalDependencies);
      expect(result.extraImports, source.extraImports);
      expect(result.defaultIdempotencyTtl, source.defaultIdempotencyTtl);
      expect(result.includeContainer, source.includeContainer);
      expect(result.containerImport, source.containerImport);
      expect(result.processOwnerImport, source.processOwnerImport);
      expect(result.singletonPolicy, singletonPolicy);
      expect(result.recoveryPolicy, recoveryPolicy);
    }

    test('copyWith() with no argument preserves every field', () {
      expectEveryFieldOf(
        original.copyWith(),
        original,
        singletonPolicy: original.singletonPolicy,
        recoveryPolicy: original.recoveryPolicy,
      );
    });

    test('dispose releases the sync transport hook, the container and then '
        'the storage lock (#739, #2515)', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(_twoTaskSpec);

      expect(parseString(content: emitted).errors, isEmpty);
      // The transport is passed in typed as the kernel's ZfaSyncTransport,
      // which declares no close; the closer is an explicit hook.
      expect(emitted, contains('this._closeSyncTransport,'));
      expect(
        emitted,
        contains('final closeSyncTransport = _closeSyncTransport;'),
      );
      expect(emitted, contains('await closeSyncTransport();'));
      // The container is the ONE owner of the hydrated adapters (and of
      // anything registered on it later): dispose it, never the adapter list
      // directly, so an adapter cannot be disposed twice.
      expect(emitted, contains('await _container.dispose();'));
      expect(
        emitted,
        isNot(contains('for (final adapter in _storeAdapters) {')),
      );
      // The adapter list is teardown state, not a bootstrap field: the
      // container owns the adapters, so the constructor no longer takes them.
      // The private container ctor takes the closers as positional formals;
      // _runContext may precede the named params when the core ships the
      // background scheduler port (core_emitters.dart), and the adapter list
      // is not a constructor parameter (asserted below). (zuraffa#739/#2515)
      expect(
        emitted,
        matches(
          RegExp(
            r'    this\._closeSyncTransport,\n'
            r'    this\._startedModules,\n'
            r'(?:    this\._runContext,\s*)?'
            r'\s*\{',
          ),
        ),
      );
      expect(emitted, isNot(contains('this._storeAdapters,')));
      // Order matters: the transport stops before the container and the
      // storage lock it could still be writing through.
      final dispose = emitted.indexOf('Future<void> dispose() async {');
      final transport = emitted.indexOf('await closeSyncTransport();', dispose);
      final container = emitted.indexOf('await _container.dispose();', dispose);
      final storage = emitted.indexOf('await _closeStorage();', dispose);
      expect(transport, greaterThan(dispose));
      expect(container, greaterThan(transport));
      expect(storage, greaterThan(container));
    });

    test('the bootstrap derives no boot identity: the process-owner '
        'capability is the one source (#877)', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(_twoTaskSpec);

      expect(parseString(content: emitted).errors, isEmpty);
      expect(emitted, contains('ProcessIdempotencyOwnerProvider().ownerId'));
      // The provider owns the ladder; a second derivation here is exactly
      // the disagreement #877 removes.
      expect(emitted, isNot(contains('_cachedBootId')));
      expect(emitted, isNot(contains('/proc/sys/kernel/random/boot_id')));
      expect(emitted, isNot(contains('kern.bootsessionuuid')));
      expect(emitted, isNot(contains('DateTime.now().microsecondsSinceEpoch')));
    });

    test('every emitted container/bootstrap method declares its return type '
        '(#739)', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(_twoTaskSpec);

      expect(parseString(content: emitted).errors, isEmpty);
      expect(emitted, contains('void registerUseCase<'));
      expect(emitted, contains('void registerStoreAdapter<'));
      expect(emitted, contains('void registerSyncOutbox<'));
    });

    test('the container is a scoped locator: typed services, profile child '
        'scopes and an owning dispose (#739)', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(_twoTaskSpec);

      expect(parseString(content: emitted).errors, isEmpty);
      expect(
        emitted,
        contains('factory ZfaContainer.child(ZfaContainer parent)'),
      );
      expect(emitted, contains('void register<T extends Object>(T service)'));
      expect(emitted, contains('T? resolve<T extends Object>()'));
      expect(emitted, contains('T require<T extends Object>()'));
      expect(emitted, contains('void unregister<T extends Object>()'));
      // A child resolves through its parent, and registers only into its own
      // overlay.
      expect(emitted, contains('return parent?.resolve<T>();'));
      expect(emitted, contains('return parent?.storeAdapter<T>(descriptor);'));
      expect(emitted, contains('return parent?.syncOutbox<T, K>(descriptor);'));
      // Every accepted adapter joins the disposal list, and dispose walks it
      // in reverse registration order: the map keeps one adapter per type
      // name, so without the list a replaced adapter would never be released.
      expect(emitted, contains('_storeAdapterDisposals.add(adapter);'));
      expect(emitted, contains('if (identical(previous, adapter)) {'));

      final unit = parseString(content: emitted).unit;
      final container = unit.declarations
          .whereType<ClassDeclaration>()
          .singleWhere(
            (declaration) =>
                declaration.namePart.typeName.lexeme == 'ZfaContainer',
          );
      final dispose = container.body.members
          .whereType<MethodDeclaration>()
          .singleWhere((member) => member.name.lexeme == 'dispose');
      final source = dispose.toSource();

      // A completed or overlapping drain returns before entering the guard.
      // A failed adapter stays queued and the aggregate throw leaves the scope
      // retryable; only a complete drain marks it disposed (#2540 finding 2).
      // The in-flight guard is reset in a finally AFTER the success path, so
      // a failed drain stays retryable and an unexpected error cannot leave
      // the container disabled (#1902 defect 3).
      final guard = source.indexOf('if (_disposed || _disposing) {');
      final entered = source.indexOf('_disposing = true;', guard);
      final drain = source.indexOf(
        'for (final adapter in _storeAdapterDisposals.reversed) {',
        entered,
      );
      final adapterDispose = source.indexOf('await adapter.dispose();', drain);
      final failed = source.indexOf('failed.add(adapter);', adapterDispose);
      final failures = source.indexOf('failures.add(error);', failed);
      final requeued = source.indexOf('..addAll(failed.reversed);', failures);
      final failureBranch = source.indexOf(
        'if (failures.isNotEmpty) {',
        requeued,
      );
      final thrown = source.indexOf('throw AppFailure.storage(', failureBranch);
      final disposed = source.indexOf('_disposed = true;', thrown);
      final clearedAdapters = source.indexOf(
        '_storeAdapters.clear();',
        disposed,
      );
      final clearedOutboxes = source.indexOf(
        '_syncOutboxes.clear();',
        clearedAdapters,
      );
      final clearedServices = source.indexOf(
        '_services.clear();',
        clearedOutboxes,
      );
      final finallyOpen = source.indexOf('finally {', disposed);
      final resetInFinally = source.indexOf('_disposing = false;', finallyOpen);

      expect(guard, greaterThanOrEqualTo(0));
      expect(entered, greaterThan(guard));
      expect(drain, greaterThan(entered));
      expect(adapterDispose, greaterThan(drain));
      expect(failed, greaterThan(adapterDispose));
      expect(failures, greaterThan(failed));
      expect(requeued, greaterThan(failures));
      expect(failureBranch, greaterThan(requeued));
      // The aggregate throw is inside the drain (inside the try), the scope is
      // only marked disposed on the success path, and the in-flight guard is
      // reset in a finally AFTER the success path — a failed drain stays
      // retryable and an unexpected error cannot leave it disabled.
      expect(thrown, greaterThan(failureBranch));
      expect(disposed, greaterThan(thrown));
      expect(
        source.indexOf('_disposed = true;'),
        disposed,
        reason: 'no eager disposal may precede the successful drain',
      );
      expect(clearedAdapters, greaterThan(disposed));
      expect(clearedOutboxes, greaterThan(clearedAdapters));
      expect(clearedServices, greaterThan(clearedOutboxes));
      expect(finallyOpen, greaterThan(clearedServices));
      expect(resetInFinally, greaterThan(finallyOpen));
      expect(
        source.substring(failureBranch, disposed),
        isNot(contains('_disposed = true;')),
      );
    });

    test('withContract replaces only the two policies', () {
      expectEveryFieldOf(
        original.withContract(contract),
        original,
        singletonPolicy: contract.singletonPolicy,
        recoveryPolicy: contract.recoveryPolicy,
      );
    });

    test('zuraffa_bootstrap emits root + part files, each <=600 LOC, with the '
        'single-file public API preserved (pure move, #1866)', () {
      const coreVersion = '8.0.0-dev.6';
      // The real zuraffa bootstrap has no durable use cases
      // (expectedDurableTaskNames is empty), so the <=600-LOC root ceiling is
      // asserted on the no-use-case shape; _plainSpec mirrors the package
      // emitter's spec construction.
      final spec = _plainSpec;
      final split = const DiBootstrapFactory().emitBootstrapFiles(
        spec,
        coreVersion: coreVersion,
      );
      final root = split['lib/src/di/zuraffa_bootstrap.dart']!;
      final facade = split['lib/src/di/zuraffa_bootstrap/facade.dart']!;
      final part = split['lib/src/di/zuraffa_bootstrap/lifecycle.dart']!;
      final single = const DiBootstrapFactory().emitBootstrap(
        spec,
        coreVersion: coreVersion,
      );

      // Structure: the package path emits a root + facade + lifecycle parts,
      // not one file; the root no longer declares the facade class (#2020) and
      // every file is under the 600-LOC ceiling.
      expect(root, contains("part 'zuraffa_bootstrap/lifecycle.dart';"));
      expect(root, contains("part 'zuraffa_bootstrap/facade.dart';"));
      expect(facade, contains("part of '../zuraffa_bootstrap.dart';"));
      expect(facade, contains('class ZuraffaBootstrap'));
      expect(root, isNot(contains('class ZuraffaBootstrap')));
      expect(part, contains("part of '../zuraffa_bootstrap.dart';"));
      expect(
        _lineCount(root),
        lessThanOrEqualTo(600),
        reason: 'root is ${_lineCount(root)} LOC',
      );
      expect(
        _lineCount(part),
        lessThanOrEqualTo(600),
        reason: 'lifecycle part is ${_lineCount(part)} LOC',
      );

      // Pure move: the public API of the three public types is identical
      // between the single emission and the #1866/#2020 root+facade+part
      // split. The facade part carries the ZuraffaBootstrap members; the root
      // carries ZfaModule/ZfaStartupReport; the lifecycle part holds only the
      // private top-level `_runBootstrap`; no public type or member is added,
      // dropped or renamed.
      expect(
        _splitPublicApi(
          parseString(content: root).unit,
          parseString(content: facade).unit,
          parseString(content: part).unit,
        ).difference(_singlePublicApi(parseString(content: single).unit)),
        isEmpty,
        reason: 'split adds public members not in the single',
      );
      expect(
        _singlePublicApi(parseString(content: single).unit).difference(
          _splitPublicApi(
            parseString(content: root).unit,
            parseString(content: facade).unit,
            parseString(content: part).unit,
          ),
        ),
        isEmpty,
        reason: 'split drops public members from the single',
      );
    });

    test('the split with durable use cases preserves the public API too '
        '(pure move, #1866)', () {
      const coreVersion = '8.0.0-dev.6';
      final spec = _twoTaskSpec;
      final split = const DiBootstrapFactory().emitBootstrapFiles(
        spec,
        coreVersion: coreVersion,
      );
      final root = split['lib/src/di/zuraffa_bootstrap.dart']!;
      final facade = split['lib/src/di/zuraffa_bootstrap/facade.dart']!;
      final part = split['lib/src/di/zuraffa_bootstrap/lifecycle.dart']!;
      final single = const DiBootstrapFactory().emitBootstrap(
        spec,
        coreVersion: coreVersion,
      );
      // Use cases add fields/params to the bootstrap; the #1866/#2020 split
      // must keep the public API identical (the use-case fields are on the
      // facade part's ZuraffaBootstrap, the run registrations are root
      // methods; the lifecycle part holds only the private top-level
      // `_runBootstrap`).
      expect(
        _splitPublicApi(
          parseString(content: root).unit,
          parseString(content: facade).unit,
          parseString(content: part).unit,
        ),
        _singlePublicApi(parseString(content: single).unit),
      );
    });
  });
}
