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
}) {
  return Code.scope((a) {
    final retryPolicyRef = refer('ZfaTaskRetryPolicy', SpecUrls.zuraffaCore);
    final retry = retryPolicy == null
        ? ''
        : '\n      retryPolicy: ${renderInvocation(a, retryPolicy, root: retryPolicyRef)},';
    final identityEntries = [
      for (final field in identityFields) "      '$field': input.$field,",
    ].join('\n');
    final phaseEntries = [
      for (final phase in phases)
        _durablePhase(
          a,
          phase,
          typeImports,
          injected: injected,
          identityFields: identityFields,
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
  );
  final compensate = phase.compensateMethod == null
      ? ''
      : _compensateExpression(phase, resolved.call);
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
          execute: $execute,$compensate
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
          execute: $execute,$compensate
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
}) {
  final service = phase.serviceField;
  final method = phase.executeMethod;
  final fanOut = phase.fanOut;
  if (fanOut != null) {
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
  if (!phase.memoized) {
    return '''(stepInput, runtime) async {
          try {
            return await $call;$catches
        }''';
  }

  return '''(stepInput, runtime) async {
          try {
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
            return ${a(resultRef)}<${a(outRef)}, ${a(failureRef)}>.ok(value);$catches
        }''';
}

/// The `execute` closure of a fan-out phase.
///
/// Every declared child runs through `ZfaPhaseRuntime.childTask` at its
/// deterministic `parentId/childKey` id: re-running the phase after a crash
/// resumes a committed child instead of repeating its work. The committed
/// child outputs are handed to the phase method, which owns the aggregate
/// result.
String _fanOutExecute(
  String Function(Reference) a,
  DurablePhase phase,
  DurableFanOut fanOut, {
  required Map<String, String> typeImports,
}) {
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
  return '''(stepInput, runtime) async {
          final children = ${phase.serviceField}.${fanOut.childMapMethod}(stepInput);
          final committed = <String, ${a(childOutRef)}>{};
          for (final entry in children.entries) {
            final outcome = await runtime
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
                      parentId: parentId,
                      childKey: childKey,
                    );
                  },
                );
            final failure = outcome.errorOrNull;
            if (failure != null) {
              return ${a(resultRef)}<${a(outRef)}, ${a(failureRef)}>.err(failure);
            }
            committed[entry.key] = outcome.valueOrNull!;
          }
          return ${phase.serviceField}.${phase.executeMethod}(
            stepInput,
            committed,
            runtime,
          );
        }''';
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
  DurablePhaseCall.requestIdContext => [
    'requestId: $runtime.idempotencyKey('
        '${idempotencySuffix == null ? '' : "'$idempotencySuffix'"})',
    'context: $runtime.context',
  ],
  DurablePhaseCall.phaseRuntime => [runtime],
};
