part of 'durable_usecase_factory.dart';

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
      'runtime\n                .childTask<${a(childInRef)}, ${a(childOutRef)}>(\n                  childKey: entry.key,\n                  build: (parentId, childKey) {\n                    final child = entry.value;\n                    return ${a(taskRef)}<${a(childInRef)}, ${a(childOutRef)}>(\n                      name: child.name,\n                      version: child.version,\n                      input: child.input,\n                      extractIdentity: child.extractIdentity,\n                      encodeInitialInput: child.encodeInitialInput,\n                      decodeFinalOutput: child.decodeFinalOutput,\n                      phases: child.phases,\n                      retryPolicy: child.retryPolicy,\n                      parentId: parentId,\n                      childKey: childKey,\n                    );\n                  },\n                )';
  final aggregate = fanOut.partialFailures
      ? '${phase.serviceField}.${phase.executeMethod}(\n            stepInput,\n            committed,\n            failed,\n            runtime,\n          )'
      : '${phase.serviceField}.${phase.executeMethod}(\n            stepInput,\n            committed,\n            runtime,\n          )';
  final childMapCall = fanOut.childMapWrapper != null
      ? '${fanOut.childMapWrapper}(${phase.serviceField}, stepInput)'
      : '${phase.serviceField}.${fanOut.childMapMethod}(stepInput)';
  final open =
      '(stepInput, runtime) async {\n          final children = $childMapCall;';

  if (fanOut.concurrency == 1) {
    final declarations = fanOut.partialFailures
        ? '          final committed = <String, ${a(childOutRef)}>{};\n          final failed = <String, ${a(failureRef)}>{};'
        : '          final committed = <String, ${a(childOutRef)}>{};';
    final onFailure = fanOut.partialFailures
        ? 'failed[entry.key] = failure;\n              continue;'
        : 'return ${a(resultRef)}<${a(outRef)}, ${a(failureRef)}>.err(failure);';
    return '$open\n$declarations\n          for (final entry in children.entries) {\n            final outcome = await $childTask;\n            final failure = outcome.errorOrNull;\n            if (failure != null) {\n              $onFailure\n            }\n            committed[entry.key] = outcome.valueOrNull!;\n          }\n          return $aggregate;\n        }';
  }

  final pool =
      '          final pool = ${a(poolRef)}(${fanOut.concurrency});\n          final pending = <String, Future<$childResult>>{\n            for (final entry in children.entries)\n              entry.key: pool\n                  .withResource<$childResult>(\n                    () => $childTask,\n                  )\n                  .then(\n                    (outcome) => outcome.fold(\n                      (child) => child,\n                      (failure) =>\n                          ${a(resultRef)}<${a(childOutRef)}, ${a(failureRef)}>.err(\n                            failure,\n                          ),\n                    ),\n                  ),\n          };\n          final settled = <String, $childResult>{};\n          for (final entry in children.entries) {\n            settled[entry.key] = await pending[entry.key]!;\n          }\n          await pool.close();';
  final committed =
      '          final committed = <String, ${a(childOutRef)}>{};';
  if (!fanOut.partialFailures) {
    // A sliding window keeps both the bound and the fail-fast: admit at most
    // `concurrency` children, settle them in child order, admit the next only
    // after a success, and on the first failure stop admitting, drain the
    // in-flight ones through `pool.close()`, then return.
    final failFastPool =
        '          final pool = ${a(poolRef)}(${fanOut.concurrency});\n          final entries = children.entries.toList(growable: false);\n          final inFlight = <Future<$childResult>>[];\n          var next = 0;\n          void admit() {\n            final entry = entries[next++];\n            inFlight.add(\n              pool\n                  .withResource<$childResult>(\n                    () => $childTask,\n                  )\n                  .then(\n                    (outcome) => outcome.fold(\n                      (child) => child,\n                      (failure) =>\n                          ${a(resultRef)}<${a(childOutRef)}, ${a(failureRef)}>.err(\n                            failure,\n                          ),\n                    ),\n                  ),\n            );\n          }\n          while (next < entries.length &&\n              inFlight.length < ${fanOut.concurrency}) {\n            admit();\n          }\n          final committed = <String, ${a(childOutRef)}>{};\n          for (var index = 0; index < entries.length; index++) {\n            final outcome = await inFlight.removeAt(0);\n            final failure = outcome.errorOrNull;\n            if (failure != null) {\n              await pool.close();\n              return ${a(resultRef)}<${a(outRef)}, ${a(failureRef)}>.err(\n                failure,\n              );\n            }\n            committed[entries[index].key] = outcome.valueOrNull!;\n            if (next < entries.length) {\n              admit();\n            }\n          }\n          await pool.close();';
    return '$open\n$failFastPool\n          return $aggregate;\n        }';
  }
  return '$open\n$pool\n$committed\n          final failed = <String, ${a(failureRef)}>{};\n          for (final entry in children.entries) {\n            final outcome = settled[entry.key]!;\n            final failure = outcome.errorOrNull;\n            if (failure != null) {\n              failed[entry.key] = failure;\n            } else {\n              committed[entry.key] = outcome.valueOrNull!;\n            }\n          }\n          return $aggregate;\n        }';
}
