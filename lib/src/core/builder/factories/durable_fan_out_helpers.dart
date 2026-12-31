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
  final childMapCall = fanOut.childMapWrapper != null
      ? '${fanOut.childMapWrapper}(${phase.serviceField}, stepInput)'
      : '${phase.serviceField}.${fanOut.childMapMethod}(stepInput)';
  final open = '''(stepInput, runtime) async {
          final children = $childMapCall;''';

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
