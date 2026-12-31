/// The coordinator-module emitters (split out of `SyncFactory`).
///
/// Every member moves here verbatim; `SyncFactory` keeps only its
/// constants, `emit()` orchestration and this extension import set.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/sync_config.dart';
import 'package:zuraffa_codegen/src/self_host/sync_emit_support.dart';

extension SyncCoordinatorEmitters on SyncFactoryTarget {
  /// The coordinator module: one policy over many outboxes.
  Library coordinatorLibrary() => Library(
    (b) => b
      ..directives.addAll([
        Directive.import('dart:async'),
        durableImport(),
        runtimeImport(),
        annotationImport(),
        relativeImport('zfa_sync_report.dart'),
      ])
      ..body.addAll([registrationClass(), coordinatorClass()]),
  );

  /// `ZfaSyncRegistration` — one outbox paired with the worker draining it.
  ///
  /// The coordinator needs the outbox beside the worker: the worker owns the
  /// drain, and the registration is what a caller resolves an entity through.
  Class registrationClass() => Class(
    (b) => b
      ..name = 'ZfaSyncRegistration'
      ..modifier = ClassModifier.final$
      ..types.addAll([entityTypeParam(), keyTypeParam()])
      ..docs.addAll([
        '/// One outbox and the worker draining it, registered under a',
        '/// coordinator key.',
        '///',
        '/// Pairing them in one value keeps the two from drifting: a worker',
        '/// without its outbox cannot report what a tick delivered, and an',
        '/// outbox without its worker has nothing to drain.',
        '///',
        '/// The pairing is a caller contract, not a checked invariant:',
        '/// `ZfaSyncWorker` keeps its outbox private, so a mismatched pair',
        '/// cannot be asserted against until the kernel exposes it.',
      ])
      ..fields.addAll([
        Field(
          (f) => f
            ..name = 'worker'
            ..modifier = FieldModifier.final$
            ..type = refer('ZfaSyncWorker<T, K>')
            ..docs.add('/// The worker draining [outbox].'),
        ),
        Field(
          (f) => f
            ..name = 'outbox'
            ..modifier = FieldModifier.final$
            ..type = refer('ZfaSyncOutbox<T, K>')
            ..docs.addAll([
              '/// The queue [worker] drains.',
              '///',
              '/// Read for its pending keys around a tick: a mixed drain',
              '/// retires the clean keys it pushed, so the key delta is the',
              '/// delivered count the tick\'s `Err` does not carry. Each read',
              '/// is a whole-queue snapshot (`pendingKeys` decodes every',
              '/// pending entry), so a tick costs two full queue reads per',
              '/// entity; the storage contract offers no keyed count to ask',
              '/// instead.',
            ]),
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..constant = true
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'worker'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
              Parameter(
                (p) => p
                  ..name = 'outbox'
                  ..named = true
                  ..required = true
                  ..toThis = true,
              ),
            ]),
        ),
      ),
  );

  /// `ZfaSyncCoordinator` — one drain policy over every registered outbox.
  Class coordinatorClass() => Class(
    (b) => b
      ..name = 'ZfaSyncCoordinator'
      ..docs.addAll([
        '/// Drains many entity outboxes in one bounded tick.',
        '///',
        '/// The kernel\'s `ZfaSyncWorker` drives exactly one outbox, so an',
        '/// application with several synced entity types would hand-wire one',
        '/// worker, one drain policy and one error path per entity — the glue',
        '/// this coordinator replaces with a single map and a single tick.',
        '///',
        '/// `tick` drains every outbox in parallel under a `ZfaPool` and folds',
        '/// each outbox\'s own result into a `ZfaSyncReport`. A failure on one',
        '/// entity never short-circuits another.',
        '///',
        '/// **A mixed tick is counted, not trusted.** Once the kernel reports',
        '/// a conflict beside the drain instead of aborting it, a tick can',
        '/// push clean keys and still answer the conflict `Err` — the pushed',
        '/// subset is in neither the return value nor the failure. The',
        '/// coordinator therefore reads each outbox\'s pending keys around',
        '/// the tick: a key the queue no longer holds is a delivered patch,',
        '/// and the entries a conflict keeps queued leave the delta',
        '/// untouched.',
        '///',
        '/// The delta assumes a quiescent queue for the outbox: one drainer',
        '/// per outbox and no enqueue overlapping the tick. A concurrent',
        '/// drain can retire keys this tick did not push (over-count), and',
        '/// an enqueue that re-queues a key the tick just retired',
        '/// under-counts it; the count is best-effort attribution, never a',
        '/// lease.',
      ])
      ..fields.addAll([
        Field(
          (f) => f
            ..name = '_registrations'
            ..modifier = FieldModifier.final$
            ..type = refer(erasedRegistration)
            ..docs.add(
              '/// The registered outboxes and workers, by entity key.',
            ),
        ),
        Field(
          (f) => f
            ..name = '_pool'
            ..modifier = FieldModifier.final$
            ..type = refer('ZfaPool')
            ..docs.add('/// The admission pool bounding tick concurrency.'),
        ),
        Field(
          (f) => f
            ..name = '_onConflict'
            ..modifier = FieldModifier.final$
            ..type = refer('void Function(ZfaSyncEntityReport)?')
            ..docs.addAll([
              '/// Published once per `failOnConflict` conflict.',
              '///',
              '/// The outbox\'s queue is already kept intact when this fires, so',
              '/// a listener can surface a resolution UI without racing the',
              '/// drain.',
              '///',
              '/// A throwing listener is reported as an uncaught error to the',
              '/// current zone, never rethrown into the tick. A guarded zone',
              '/// receives it and the tick continues; in the root zone the',
              '/// isolate terminates.',
            ]),
        ),
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..docs.addAll([
              '/// Creates a coordinator over [registrations], admitting at',
              '/// most [concurrency] drains at a time.',
              '///',
              '/// Each registration pairs an outbox with the worker draining',
              '/// it, because a mixed tick\'s delivered count is read from the',
              '/// outbox\'s pending delta rather than from the tick\'s answer.',
              '///',
              '/// [concurrency] must be at least 1: `ZfaPool` refuses a smaller',
              '/// bound, and a zero-width pool could never drain anything.',
            ])
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'registrations'
                  ..type = refer(erasedRegistration),
              ),
            )
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'concurrency'
                  ..named = true
                  ..type = refer('int')
                  ..defaultTo = literalNum(2).code,
              ),
              Parameter(
                (p) => p
                  ..name = 'onConflict'
                  ..named = true
                  ..type = refer('void Function(ZfaSyncEntityReport)?'),
              ),
            ])
            ..initializers.addAll([
              Code(
                '_registrations = '
                'Map<String, $erasedRegistrationValue>'
                '.unmodifiable(registrations)',
              ),
              Code('_onConflict = onConflict'),
              Code('_pool = ZfaPool(concurrency)'),
            ]),
        ),
      )
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'tick'
            ..returns = refer('Future<ZfaSyncReport>')
            ..modifier = MethodModifier.async
            ..docs.addAll([
              '/// Drains every registered outbox once and reports each outcome.',
              '///',
              '/// The outboxes drain under `ZfaPool`, so at most the configured',
              '/// concurrency is in flight. They are awaited together rather',
              '/// than through `withResources`, which answers only the first',
              '/// failure and would hide every sibling\'s outcome.',
            ])
            ..body = Code(
              'final entries =\n'
              '    _registrations.entries.toList(growable: false);\n'
              'final reports = await Future.wait(\n'
              '  entries.map(\n'
              '    (entry) => _drainOne(entry.key, entry.value),\n'
              '  ),\n'
              ');\n'
              'return ZfaSyncReport(<String, ZfaSyncEntityReport>{\n'
              '  for (final report in reports) report.entityType: report,\n'
              '});',
            ),
        ),
        Method(
          (m) => m
            ..name = '_drainOne'
            ..returns = refer('Future<ZfaSyncEntityReport>')
            ..modifier = MethodModifier.async
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'name'
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'registration'
                  ..type = refer(erasedRegistrationValue),
              ),
            ])
            ..body = Code(
              '// Fold INSIDE the pool callback: withResource wraps the callback\n'
              '// return in its own Result, so returning a Result here would\n'
              '// double-wrap and fail to compile.\n'
              'final pooled = await _pool.withResource(() async {\n'
              '  // The outbox is read around the tick: a mixed drain retires\n'
              '  // the clean keys it pushed, and the kernel answers that case\n'
              '  // with the conflict Err alone, so the key delta is the only\n'
              '  // delivered count available.\n'
              '  final before =\n'
              '      (await registration.outbox.pendingKeys).toSet();\n'
              '  final result = await registration.worker.tick();\n'
              '  final after =\n'
              '      (await registration.outbox.pendingKeys).toSet();\n'
              '  return _fold(name, result, before.difference(after).length);\n'
              '});\n'
              'final report = switch (pooled) {\n'
              '  Ok<ZfaSyncEntityReport, AppFailure>(:final value) => value,\n'
              '  Err<ZfaSyncEntityReport, AppFailure>(:final failure) =>\n'
              '    ZfaSyncEntityReport(\n'
              '      name,\n'
              '      ZfaSyncOutcome.deferred,\n'
              '      failure: failure,\n'
              '    ),\n'
              '};\n'
              'if (report.outcome == ZfaSyncOutcome.conflicted) {\n'
              '  try {\n'
              '    _onConflict?.call(report);\n'
              '  } on Object catch (error, stackTrace) {\n'
              '    Zone.current.handleUncaughtError(error, stackTrace);\n'
              '  }\n'
              '}\n'
              'return report;',
            ),
        ),
        Method(
          (m) => m
            ..name = '_fold'
            ..returns = refer('Future<ZfaSyncEntityReport>')
            ..modifier = MethodModifier.async
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'name'
                  ..type = refer('String'),
              ),
              Parameter(
                (p) => p
                  ..name = 'result'
                  ..type = refer(tickResult),
              ),
              Parameter(
                (p) => p
                  ..name = 'retired'
                  ..type = refer('int'),
              ),
            ])
            ..body = Code(
              'switch (result) {\n'
              '  case Ok<$tick, AppFailure>(:final value):\n'
              '    // A conflict is reported INSIDE the tick, beside the clean\n'
              '    // keys the drain still pushed: the entry stays queued, so\n'
              '    // the queue and the report never disagree about what\n'
              '    // landed.\n'
              '    if (value.conflicts.isNotEmpty) {\n'
              '      return ZfaSyncEntityReport(\n'
              '        name,\n'
              '        ZfaSyncOutcome.conflicted,\n'
              '        delivered: retired,\n'
              '        conflicts: value.conflicts,\n'
              '      );\n'
              '    }\n'
              '    return ZfaSyncEntityReport(\n'
              '      name,\n'
              '      value.pushed.isEmpty\n'
              '          ? ZfaSyncOutcome.empty\n'
              '          : ZfaSyncOutcome.flushed,\n'
              '      delivered: value.pushed.length,\n'
              '    );\n'
              '  case Err<$tick, AppFailure>(:final failure):\n'
              '    return ZfaSyncEntityReport(\n'
              '      name,\n'
              '      ZfaSyncOutcome.deferred,\n'
              '      delivered: retired,\n'
              '      failure: failure,\n'
              '    );\n'
              '}\n',
            ),
        ),
        Method(
          (m) => m
            ..name = 'close'
            ..returns = refer('Future<void>')
            ..docs.addAll([
              '/// Stops admitting ticks and completes once in-flight drains end.',
              '///',
              '/// Every worker should be disposed by its owner; the coordinator',
              '/// owns only the admission pool.',
            ])
            ..body = Code('return _pool.close();'),
        ),
      ]),
  );
}
