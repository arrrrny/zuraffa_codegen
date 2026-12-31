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
///
/// Every emitted closure carries the phase boundary (a thrown `AppFailure` or
/// object becomes the typed `Result` failure) and, for a pooled run, closes
/// its `ZfaPool` in a `finally` so no pool leaks (issue #2212).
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
    // Sequential: no ZfaPool, so there is nothing to close. The phase boundary
    // below still wraps the loop, and the committed output goes through the Ok
    // pattern, so a nullable/void child output never hits a null assertion
    // (issue #2212).
    return _fanOutEnclosed(
      a: a,
      open: open,
      resultRef: resultRef,
      outRef: outRef,
      failureRef: failureRef,
      poolDeclaration: null,
      body: fanOut.partialFailures
          ? '''final committed = <String, ${a(childOutRef)}>{};
final failed = <String, ${a(failureRef)}>{};
for (final entry in children.entries) {
  final outcome = await $childTask;
  final failure = outcome.errorOrNull;
  if (failure != null) {
    failed[entry.key] = failure;
    continue;
  }
  switch (outcome) {
    case Ok(:final value):
      committed[entry.key] = value;
    case Err():
      break;
  }
}
return await $aggregate;'''
          : '''final committed = <String, ${a(childOutRef)}>{};
for (final entry in children.entries) {
  final outcome = await $childTask;
  final failure = outcome.errorOrNull;
  if (failure != null) {
    return ${a(resultRef)}<${a(outRef)}, ${a(failureRef)}>.err(failure);
  }
  switch (outcome) {
    case Ok(:final value):
      committed[entry.key] = value;
    case Err():
      break;
  }
}
return await $aggregate;''',
    );
  }

  final poolDeclaration = 'final pool = ${a(poolRef)}(${fanOut.concurrency});';

  if (!fanOut.partialFailures) {
    // Fail-fast sliding window: admit at most `concurrency` children, settle
    // them in child order, admit the next only after a success, and on the
    // first failure stop admitting; the envelope's finally closes the pool on
    // every exit path, including this early return.
    return _fanOutEnclosed(
      a: a,
      open: open,
      resultRef: resultRef,
      outRef: outRef,
      failureRef: failureRef,
      poolDeclaration: poolDeclaration,
      body:
          '''final entries = children.entries.toList(growable: false);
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
    return ${a(resultRef)}<${a(outRef)}, ${a(failureRef)}>.err(failure);
  }
  switch (outcome) {
    case Ok(:final value):
      committed[entries[index].key] = value;
    case Err():
      break;
  }
  if (next < entries.length) {
    admit();
  }
}
return await $aggregate;''',
    );
  }

  // Partial failures, pooled: settle every child through the pool, keep the
  // committed and failed maps, and hand both to the phase method. The pool is
  // closed in the envelope's finally; each committed value goes through the Ok
  // pattern without a null assertion (issue #2212).
  return _fanOutEnclosed(
    a: a,
    open: open,
    resultRef: resultRef,
    outRef: outRef,
    failureRef: failureRef,
    poolDeclaration:
        '''$poolDeclaration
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
}''',
    body:
        '''final committed = <String, ${a(childOutRef)}>{};
final failed = <String, ${a(failureRef)}>{};
for (final entry in children.entries) {
  final outcome = settled[entry.key]!;
  final failure = outcome.errorOrNull;
  if (failure != null) {
    failed[entry.key] = failure;
  } else {
    switch (outcome) {
      case Ok(:final value):
        committed[entry.key] = value;
      case Err():
        break;
    }
  }
}
return await $aggregate;''',
  );
}

/// Wraps a fan-out phase [body] in the phase boundary and, for a pooled run,
/// a `finally` that closes the [ZfaPool] on every exit path (issue #2212).
///
/// The boundary converts a thrown `AppFailure` or object into the typed
/// `Result` failure the kernel's retry gate reads, mirroring the non-fan-out
/// phases; the `finally` closes the pool even when the aggregate call or a
/// child throws, so no pool leaks. Every line of [body] and
/// [poolDeclaration] is indented one level (the closure body's 10 spaces) here,
/// so the raw emission is whitespace-stable; the emitted library is formatted.
String _fanOutEnclosed({
  required String Function(Reference) a,
  required String open,
  required Reference resultRef,
  required Reference outRef,
  required Reference failureRef,
  required String body,
  required String? poolDeclaration,
}) {
  String indent(String block) =>
      block.split('\n').map((line) => '          $line').join('\n');
  final buffer = StringBuffer(open);
  if (poolDeclaration != null) buffer.write('\n${indent(poolDeclaration)}');
  buffer.write('\n        try {\n${indent(body)}');
  buffer.write('\n        } on ${a(failureRef)} catch (failure) {\n');
  buffer.write(
    '          return ${a(resultRef)}<${a(outRef)}, ${a(failureRef)}>.err(failure);\n',
  );
  buffer.write('        } on Object catch (error, stackTrace) {\n');
  buffer.write(
    '          return ${a(resultRef)}<${a(outRef)}, ${a(failureRef)}>.err(\n',
  );
  buffer.write('            ${a(failureRef)}.from(error, stackTrace),\n');
  buffer.write('          );\n');
  buffer.write('        }\n'); // the Object catch block
  if (poolDeclaration != null) {
    buffer.write('        finally {\n');
    buffer.write('          await pool.close();\n');
    buffer.write('        }\n');
  }
  buffer.write('        }'); // the async closure
  return buffer.toString();
}
