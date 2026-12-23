part of 'durable_usecase_factory.dart';

/// The `ZfaTask(...)` expression shared by `buildTask` (and, for a fan-out
/// task, `_buildTask`, which adds the lineage pair).
Code _taskBody({
  required String taskName,
  required int version,
  required List<String> identityFields,
  required List<DurablePhase> phases,
  required Map<String, String> typeImports,
  required Reference taskType,
  required Reference outputRef,
  required Reference wireModeRef,
  required Reference phaseRef,
  required Map<String, String> injected,
  required bool lineage,
  DurableInvocation? retryPolicy,
  UseCaseDurableGuardSpec? durableGuard,
}) {
  return Code.scope((a) {
    final retryPolicyRef = refer('ZfaTaskRetryPolicy', SpecUrls.zuraffaCore);
    final retry = retryPolicy == null
        ? ''
        : '\n      retryPolicy: ${renderInvocation(a, retryPolicy, root: retryPolicyRef)},';
    final identityEntries = [
      for (final field in identityFields)
        "      '$field': _zfaIdentityWireValue(input.$field),",
    ].join('\n');
    final phaseEntries = [
      for (final phase in phases)
        _durablePhase(
          a,
          phase,
          typeImports,
          injected: injected,
          identityFields: identityFields,
          durableGuard: durableGuard,
        ),
    ].join('\n');
    return '''
    return ${a(taskType)}(
      name: ${literalString(taskName)},
      version: $version,
      input: input,
      extractIdentity: (input) => <String, Object?>{
$identityEntries
      },
      encodeInitialInput: (value) => value.toWire(),
      decodeFinalOutput: (wire) =>
          ${a(outputRef)}.fromWire(wire, mode: ${a(wireModeRef)}.strict).getOrThrow(),$retry
      phases: <${a(phaseRef)}<Object?, Object?>>[
$phaseEntries
      ],${lineage ? '\n      parentId: parentId,\n      childKey: childKey,' : ''}
    );''';
  });
}

/// One emitted `ZfaTaskPhase` entry.
///
/// Kept as source text rather than nested AST because a phase is a chain of
/// closures; the type references still go through `refer`, so the emitter
/// owns import allocation exactly as it does for the class itself.
String _durablePhase(
  String Function(Reference) a,
  DurablePhase phase,
  Map<String, String> typeImports, {
  required Map<String, String> injected,
  required List<String> identityFields,
  UseCaseDurableGuardSpec? durableGuard,
}) {
  final inRef = refer(phase.inputType, typeImports[phase.inputType]);
  final outRef = refer(phase.outputType, typeImports[phase.outputType]);
  final wireMode = refer('ZorphyWireMode', SpecUrls.zorphyAnnotation);
  final phaseRef = refer('ZfaTaskPhase', SpecUrls.zuraffaCore);
  final resolved = resolvedPhaseCall(phase, injected, identityFields);
  final execute = _executeExpression(
    a,
    phase,
    typeImports: typeImports,
    resolved: resolved,
    durableGuard: durableGuard,
  );
  final compensate = phase.compensateMethod == null
      ? ''
      : _compensateExpression(phase, resolved.call);
  final compensatePending = phase.compensatePendingMethod == null
      ? ''
      : _compensatePendingExpression(phase, resolved.call);
  // `typed<T>` derives all four codecs from one pair, so it is only valid
  // when the phase's input and output are the same wire shape. A fan-out
  // phase keeps the explicit constructor: its execute closure builds
  // children, not one service call.
  final typed = phase.inputType == phase.outputType && phase.fanOut == null;
  if (typed) {
    return '''
        ${a(phaseRef)}.typed<${a(inRef)}>(
          name: ${literalString(phase.name)},
          decodeInput: (wire) =>
              ${a(inRef)}.fromWire(wire, mode: ${a(wireMode)}.strict).getOrThrow(),
          encodeOutput: (value) => value.toWire(),
          execute: $execute,$compensate$compensatePending
        ),''';
  }
  return '''
        ${a(phaseRef)}<${a(inRef)}, ${a(outRef)}>(
          name: ${literalString(phase.name)},
          decodeInput: (wire) =>
              ${a(inRef)}.fromWire(wire, mode: ${a(wireMode)}.strict).getOrThrow(),
          encodeInput: (value) => value.toWire(),
          decodeOutput: (wire) =>
              ${a(outRef)}.fromWire(wire, mode: ${a(wireMode)}.strict).getOrThrow(),
          encodeOutput: (value) => value.toWire(),
          execute: $execute,$compensate$compensatePending
        ),''';
}

/// The `execute` closure of one phase.
///
/// A [DurablePhaseCall.context] phase (a generated repository contract)
/// takes the runtime context as its trailing positional argument; a
/// [DurablePhaseCall.requestIdContext] phase (a hand-written phase service)
/// gets a kernel-derived request id; a
/// [DurablePhaseCall.phaseRuntime] phase (a declarative task method) gets
/// the runtime itself. A memoized phase wraps the call in
/// `ZfaPhaseRuntime.memoize`, keyed by the phase's idempotency key.
String _executeExpression(
  String Function(Reference) a,
  DurablePhase phase, {
  required Map<String, String> typeImports,
  required PhaseCall resolved,
  UseCaseDurableGuardSpec? durableGuard,
}) {
  final service = phase.serviceField;
  final method = phase.executeMethod;
  final fanOut = phase.fanOut;
  if (fanOut != null) {
    if (durableGuard != null) {
      throw ZfaMisuseError(
        'phase "${phase.name}" fans out and declares a durable guard',
        fixHint: 'a guarded phase is one port call; split the fan-out out',
      );
    }
    return _fanOutExecute(a, phase, fanOut, typeImports: typeImports);
  }
  final arguments = [
    ...resolved.arguments,
    ..._conventionTail(resolved.call, 'runtime'),
  ].join(', ');
  final call = '$service.$method($arguments)';
  final outType = phase.outputType;
  final outRef = refer(outType, typeImports[outType]);
  final wireMode = refer('ZorphyWireMode', SpecUrls.zorphyAnnotation);
  final resultRef = refer('Result', SpecUrls.zuraffaCore);
  final failureRef = refer('AppFailure', SpecUrls.zuraffaCore);
  // A thrown object is a failed ATTEMPT, not an answer: the phase converts
  // it to the typed failure the kernel's retry gate reads, so a transient
  // error can retry instead of compensating. `AppFailure.from` keeps a
  // programming error an `UnexpectedFailure` and a timeout retryable.
  final catches =
      '''
          } on ${a(failureRef)} catch (failure) {
            return ${a(resultRef)}<${a(outRef)}, ${a(failureRef)}>.err(failure);
          } on Object catch (error, stackTrace) {
            return ${a(resultRef)}<${a(outRef)}, ${a(failureRef)}>.err(
              ${a(failureRef)}.from(error, stackTrace),
            );
          }''';
  final String attempt;
  if (!phase.memoized) {
    attempt = '''try {
            return await $call;$catches''';
  } else {
    attempt =
        '''try {
            final value = await runtime.memoize<${a(outRef)}>(
              key: runtime.idempotencyKey('memo'),
              toWire: (value) => value.toWire(),
              fromWire: (wire) => ${a(outRef)}.fromWire(
                wire,
                mode: ${a(wireMode)}.strict,
              ).getOrThrow(),
              compute: () async {
                final outcome = await $call;
                return outcome.fold(
                  (value) => value,
                  (failure) => throw failure,
                );
              },
            );
            return ${a(resultRef)}<${a(outRef)}, ${a(failureRef)}>.ok(value);$catches''';
  }
  if (durableGuard == null) {
    return '''(stepInput, runtime) async {
          $attempt
        }''';
  }
  // The guard's action and outer closure each own their closing brace, so
  // [attempt] deliberately stops after the last catch clause.
  return _guardedExecute(
    a,
    phase,
    durableGuard,
    attempt,
    outRef: outRef,
    failureRef: failureRef,
    resultRef: resultRef,
    wireMode: wireMode,
  );
}

/// The pre-call WAL + idempotency barrier around one phase [attempt]
/// (zuraffa_codegen#1167).
///
/// [attempt] is the phase's own try/catch block, answering
/// `Result<Output, AppFailure>`; it runs as the idempotency store's action, so
/// a committed request replays its answer instead of repeating the effect.
/// The journal record is appended BEFORE the barrier and marked committed
/// after it on success (and, when declared, on a terminal failure).
String _guardedExecute(
  String Function(Reference) a,
  DurablePhase phase,
  UseCaseDurableGuardSpec guard,
  String attempt, {
  required Reference outRef,
  required Reference failureRef,
  required Reference resultRef,
  required Reference wireMode,
}) {
  final wal = dependencyFieldName('ZfaWalJournal');
  final idempotency = dependencyFieldName('ZfaIdempotencyStore');
  final replayPolicy = refer('ZfaReplayPolicy', SpecUrls.zuraffaCore);
  final template = guard.idempotencyKeyTemplate?.trim();
  final requestId = template == null || template.isEmpty
      ? 'runtime.idempotencyKey()'
      : template;
  final journal = guard.journalFirst
      ? '''final journal = await $wal.appendWire(
              intentName: ${literalString(phase.inputType)},
              wirePayload: stepInput.toWire(),
              replaySafe: ${guard.replayPolicy == UseCaseReplayPolicy.safe},
            );'''
      : '';
  final commitCondition = guard.commitOnTerminalFailure
      ? 'outcome.isOk || !(outcome.errorOrNull?.isRetryable ?? true)'
      : 'outcome.isOk';
  final commit = guard.journalFirst
      ? '''if ($commitCondition) {
              await $wal.markCommitted(journal.recordId);
            }'''
      : '';
  return '''(stepInput, runtime) async {
          try {
            $journal
            final outcome = await $idempotency.executeOnce<${a(outRef)}>(
              requestId: $requestId,
              context: runtime.context,
              encode: (value) => value.toWire(),
              decode: (wire) => ${a(outRef)}.fromWire(
                wire,
                mode: ${a(wireMode)}.strict,
              ).getOrThrow(),
              replayPolicy: ${a(replayPolicy)}.${guard.replayPolicy.kernelName},
              action: (_) async {
                $attempt
              },
            );
            $commit
            return outcome;
          } on ${a(failureRef)} catch (failure) {
            return ${a(resultRef)}<${a(outRef)}, ${a(failureRef)}>.err(failure);
          } on Object catch (error, stackTrace) {
            return ${a(resultRef)}<${a(outRef)}, ${a(failureRef)}>.err(
              ${a(failureRef)}.from(error, stackTrace),
            );
          }
        }''';
}

/// The `execute` closure of a fan-out phase.
///
/// Every declared child runs through `ZfaPhaseRuntime.childTask` at its
/// deterministic `parentId/childKey` id: re-running the phase after a crash
/// resumes a committed child instead of repeating its work. The committed
/// child outputs are handed to the phase method, which owns the aggregate
/// result.
///
/// [DurableFanOut.concurrency] above one starts the children through a
/// `ZfaPool` and still settles them in child-map order, so a child finishing
/// first never reorders the result. [DurableFanOut.partialFailures] hands the
/// failures to the phase method instead of ending on the first one.
String _fanOutExecute(
  String Function(Reference) a,
  DurablePhase phase,
  DurableFanOut fanOut, {
  required Map<String, String> typeImports,
}) {
  if (fanOut.concurrency < 1) {
    throw ZfaMisuseError(
      'fan-out phase "${phase.name}" declares concurrency '
      '${fanOut.concurrency}',
      fixHint: 'set `concurrency` to 1 (sequential) or more',
    );
  }
  final childInRef = refer(
    fanOut.childInputType,
    typeImports[fanOut.childInputType],
  );
  final childOutRef = refer(
    fanOut.childOutputType,
    typeImports[fanOut.childOutputType],
  );
  final outRef = refer(phase.outputType, typeImports[phase.outputType]);
  final taskRef = refer('ZfaTask', SpecUrls.zuraffaCore);
  final resultRef = refer('Result', SpecUrls.zuraffaCore);
  final failureRef = refer('AppFailure', SpecUrls.zuraffaCore);
  final poolRef = refer('ZfaPool', SpecUrls.zuraffaCore);
  final childResult = '${a(resultRef)}<${a(childOutRef)}, ${a(failureRef)}>';
  final childTask =
      '''runtime
                .childTask<${a(childInRef)}, ${a(childOutRef)}>(
                  childKey: entry.key,
                  build: (parentId, childKey) {
                    final child = entry.value;
                    return ${a(taskRef)}<${a(childInRef)}, ${a(childOutRef)}>(
                      name: child.name,
                      version: child.version,
                      input: child.input,
                      extractIdentity: child.extractIdentity,
                      encodeInitialInput: child.encodeInitialInput,
                      decodeFinalOutput: child.decodeFinalOutput,
                      phases: child.phases,
                      retryPolicy: child.retryPolicy,
                      parentId: parentId,
                      childKey: childKey,
                    );
                  },
                )''';
  final aggregate = fanOut.partialFailures
      ? '''${phase.serviceField}.${phase.executeMethod}(
            stepInput,
            committed,
            failed,
            runtime,
          )'''
      : '''${phase.serviceField}.${phase.executeMethod}(
            stepInput,
            committed,
            runtime,
          )''';
  final open = '''(stepInput, runtime) async {
          final children = ${phase.serviceField}.${fanOut.childMapMethod}(stepInput);''';

  if (fanOut.concurrency == 1) {
    final declarations = fanOut.partialFailures
        ? '''          final committed = <String, ${a(childOutRef)}>{};
          final failed = <String, ${a(failureRef)}>{};'''
        : '''          final committed = <String, ${a(childOutRef)}>{};''';
    final onFailure = fanOut.partialFailures
        ? '''failed[entry.key] = failure;
              continue;'''
        : '''return ${a(resultRef)}<${a(outRef)}, ${a(failureRef)}>.err(failure);''';
    return '''$open
$declarations
          for (final entry in children.entries) {
            final outcome = await $childTask;
            final failure = outcome.errorOrNull;
            if (failure != null) {
              $onFailure
            }
            committed[entry.key] = outcome.valueOrNull!;
          }
          return $aggregate;
        }''';
  }

  final pool =
      '''          final pool = ${a(poolRef)}(${fanOut.concurrency});
          final pending = <String, Future<$childResult>>{
            for (final entry in children.entries)
              entry.key: pool
                  .withResource<$childResult>(
                    () => $childTask,
                  )
                  .then(
                    (outcome) => outcome.fold(
                      (child) => child,
                      (failure) =>
                          ${a(resultRef)}<${a(childOutRef)}, ${a(failureRef)}>.err(
                            failure,
                          ),
                    ),
                  ),
          };
          final settled = <String, $childResult>{};
          for (final entry in children.entries) {
            settled[entry.key] = await pending[entry.key]!;
          }
          await pool.close();''';
  final committed =
      '''          final committed = <String, ${a(childOutRef)}>{};''';
  if (!fanOut.partialFailures) {
    // A sliding window keeps both the bound and the fail-fast: admit at most
    // `concurrency` children, settle them in child order, admit the next only
    // after a success, and on the first failure stop admitting, drain the
    // in-flight ones through `pool.close()`, then return.
    final failFastPool =
        '''          final pool = ${a(poolRef)}(${fanOut.concurrency});
          final entries = children.entries.toList(growable: false);
          final inFlight = <Future<$childResult>>[];
          var next = 0;
          void admit() {
            final entry = entries[next++];
            inFlight.add(
              pool
                  .withResource<$childResult>(
                    () => $childTask,
                  )
                  .then(
                    (outcome) => outcome.fold(
                      (child) => child,
                      (failure) =>
                          ${a(resultRef)}<${a(childOutRef)}, ${a(failureRef)}>.err(
                            failure,
                          ),
                    ),
                  ),
            );
          }
          while (next < entries.length &&
              inFlight.length < ${fanOut.concurrency}) {
            admit();
          }
          final committed = <String, ${a(childOutRef)}>{};
          for (var index = 0; index < entries.length; index++) {
            final outcome = await inFlight.removeAt(0);
            final failure = outcome.errorOrNull;
            if (failure != null) {
              await pool.close();
              return ${a(resultRef)}<${a(outRef)}, ${a(failureRef)}>.err(
                failure,
              );
            }
            committed[entries[index].key] = outcome.valueOrNull!;
            if (next < entries.length) {
              admit();
            }
          }
          await pool.close();''';
    return '''$open
$failFastPool
          return $aggregate;
        }''';
  }
  return '''$open
$pool
$committed
          final failed = <String, ${a(failureRef)}>{};
          for (final entry in children.entries) {
            final outcome = settled[entry.key]!;
            final failure = outcome.errorOrNull;
            if (failure != null) {
              failed[entry.key] = failure;
            } else {
              committed[entry.key] = outcome.valueOrNull!;
            }
          }
          return $aggregate;
        }''';
}

/// The `compensatePending` closure of one phase.
///
/// A failed attempt never committed an output, so the kernel hands this
/// closure the phase's PENDING input instead of the committed result; the
/// method takes that input and the same trailing argument as `execute`.
String _compensatePendingExpression(DurablePhase phase, DurablePhaseCall call) {
  final arguments = [
    'pendingInput',
    ..._conventionTail(call, 'runtime', idempotencySuffix: 'compensatePending'),
  ].join(', ');
  return '''
        compensatePending: (pendingInput, runtime) =>
            ${phase.serviceField}.${phase.compensatePendingMethod}(
              $arguments,
            ),''';
}

/// The `compensate` closure of one phase.
String _compensateExpression(DurablePhase phase, DurablePhaseCall call) {
  final arguments = [
    'committedOutput',
    ..._conventionTail(call, 'runtime', idempotencySuffix: 'compensate'),
  ].join(', ');
  return '''
        compensate: (committedOutput, runtime) =>
            ${phase.serviceField}.${phase.compensateMethod}(
              $arguments,
            ),''';
}

/// The convention's own trailing argument(s) for [call].
///
/// [runtime] is the closure's runtime parameter; [idempotencySuffix] keys the
/// kernel's exactly-once store per call site (`'compensate'`).
List<String> _conventionTail(
  DurablePhaseCall call,
  String runtime, {
  String? idempotencySuffix,
}) => switch (call) {
  DurablePhaseCall.context => ['$runtime.context'],
  DurablePhaseCall.namedContext => ['context: $runtime.context'],
  DurablePhaseCall.requestIdContext => [
    'requestId: $runtime.idempotencyKey('
        '${idempotencySuffix == null ? '' : "'$idempotencySuffix'"})',
    'context: $runtime.context',
  ],
  DurablePhaseCall.phaseRuntime => [runtime],
};

/// The private wire normalizer every generated `extractIdentity` entry runs
/// through.
///
/// It is a static member of the generated task class, never a library-level
/// helper: `register<Name>DurableTask` is the one function a durable library
/// legitimately puts at library scope (ZFC-022 #25), and a second top-level
/// declaration is indistinguishable from an instance member that leaked out
/// of its class.
///
/// An identity field's static type is not visible to the generator: it lives
/// on the task input, a type the annotated declaration only names. So the
/// normalization is by RUNTIME shape, which is also the only form that covers
/// a nullable field without a null check at every entry:
///
///  * `null` stays `null` (a nullable identity component is absent, not a
///    member call on null);
///  * an `Enum` becomes its `name` (an enum has no JSON form of its own);
///  * a Zorphy archetype (`@ZorphyValue`, a union, …) becomes its `toWire()`
///    map, because it is `ZorphyWireEncodable` and has no `toJson`;
///  * a `Map` normalizes every value recursively (a key is stringified by
///    `zfaCanonicalJson` already);
///  * an `Iterable` becomes a `List` of normalized elements, because
///    `zfaCanonicalJson` understands `List` and not an arbitrary `Iterable`
///    (`Set`, a lazy iterable);
///  * every value JSON already understands passes through unchanged.
///
/// `ZfaTask.taskId` is `zfaCanonicalJson(extractIdentity(input))`, so a raw
/// archetype or enum here is a `JsonUnsupportedObjectError` at runtime
/// (zuraffa_codegen#1363).
Method identityWireValue() => Method(
  (m) => m
    ..name = '_zfaIdentityWireValue'
    ..static = true
    ..returns = refer('Object?')
    ..lambda = true
    ..requiredParameters.add(
      Parameter(
        (p) => p
          ..name = 'value'
          ..type = refer('Object?'),
      ),
    )
    ..body = Code.scope(
      (a) =>
          'switch (value) {\n'
          '  null => null,\n'
          '  final Enum enumValue => enumValue.name,\n'
          '  final ${a(refer('ZorphyWireEncodable', SpecUrls.zorphyAnnotation))} encodable => encodable.toWire(),\n'
          '  final Map<Object?, Object?> map => <Object?, Object?>{\n'
          '    for (final entry in map.entries)\n'
          '      entry.key: _zfaIdentityWireValue(entry.value),\n'
          '  },\n'
          '  final Iterable<Object?> values =>\n'
          '      <Object?>[for (final value in values) _zfaIdentityWireValue(value)],\n'
          '  final Object? other => other,\n'
          '}',
    ),
);
