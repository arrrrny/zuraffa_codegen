/// The `execute` bodies of the v8 use-case templates (zuraffa_codegen#1167).
///
/// Shared by the `code_builder` factory and the pure AST emitter so both
/// paths emit one shape: the make grammar parses the same template specs, and
/// the two emitters only differ in how they wrap the body in a class.
library;

import '../../errors/zfa_misuse_error.dart';
import 'durable_specs.dart';
import 'usecase_template_specs.dart';

/// The pooled-stream `execute` body.
///
/// One `ZfaPool` bounds the per-item fan-out: item calls start as the source
/// yields and at most [UseCaseStreamingSpec.poolSize] run at once (a FIFO of
/// in-flight futures, the oldest awaited as the window fills), with results
/// yielded in source order. The source stream is piped through the declared
/// `StreamBackpressurePolicy`, and every item runs on a child context inside
/// a pool slot. A per-item timeout is applied to the item call: the locked
/// kernel's `ZfaContext.child` takes no `deadline` parameter, so the deadline
/// is expressed on the future instead.
String streamingExecuteBody({
  required String className,
  required String outputType,
  required String serviceField,
  required UseCaseStreamingSpec spec,
}) {
  final sourceTail = templateContextTail(spec.call, 'ctx');
  final itemTail = templateContextTail(spec.call, 'child');
  final source =
      '$serviceField.${spec.sourceMethod}(intent'
      '${sourceTail.isEmpty ? '' : ', ${sourceTail.join(', ')}'})';
  final item =
      '$serviceField.${spec.itemMethod}(item'
      '${itemTail.isEmpty ? '' : ', ${itemTail.join(', ')}'})';
  final timeout = spec.perItemTimeoutMs == null
      ? ''
      : '.timeout(const Duration('
            'milliseconds: ${spec.perItemTimeoutMs}))';
  return '''
  final pool = ZfaPool(${spec.poolSize});
  final policy = StreamBackpressurePolicy.${spec.backpressure.factoryName}(
    capacity: ${spec.capacity},
  );
  Stream<$outputType> source() async* {
    Future<$outputType> settle(
      Future<Result<$outputType, AppFailure>> pending,
    ) async {
      final outcome = await pending;
      switch (outcome) {
        case Ok<$outputType, AppFailure>(:final value):
          return value;
        case Err<$outputType, AppFailure>(:final failure):
          throw failure;
      }
    }
    final pending = <Future<Result<$outputType, AppFailure>>>[];
    try {
      await for (final item in $source) {
        final child = ctx.child(
          metadata: const <String, Object>{'useCase': '$className'},
        );
        pending.add(pool.withResource<$outputType>(() async {
          final result = await $item$timeout;
          return result.fold((value) => value, (failure) => throw failure);
        }));
        if (pending.length >= ${spec.poolSize}) {
          yield await settle(pending.removeAt(0));
        }
      }
      for (final future in pending) {
        yield await settle(future);
      }
    } finally {
      await pool.close();
    }
  }
  return policy.pipe(source());''';
}

/// The store-freshness `execute` body.
///
/// A cached row younger than the freshness window is returned without
/// touching the port; otherwise the port refreshes it and the result is
/// committed back into `ZfaStore` as a patch (an upsert when no row exists).
String storeFreshnessExecuteBody({
  required String outputType,
  required String serviceField,
  required String storeField,
  required UseCaseStoreFreshnessSpec spec,
}) {
  final storeType = spec.storeType ?? outputType;
  final tail = templateContextTail(spec.call, 'ctx');
  final call =
      '$serviceField.${spec.portMethod}(intent'
      '${tail.isEmpty ? '' : ', ${tail.join(', ')}'})';
  return '\n  final key = ${spec.keyExpression};\n  final cached = $storeField.read<$storeType>($storeType.descriptor, key);\n  if (cached != null &&\n      ctx.clock.now.difference(cached.${spec.freshField}) <=\n          const Duration(\n            milliseconds: ${spec.freshnessWindow.inMilliseconds},\n          )) {\n    return cached;\n  }\n  final outcome = await $call;\n  final value = outcome.fold((value) => value, (failure) => throw failure);\n  final current = $storeField.read<$storeType>($storeType.descriptor, key);\n  if (current == null) {\n    $storeField.upsert<$storeType>($storeType.descriptor, value);\n  } else {\n    $storeField.patch<$storeType>(\n      $storeType.descriptor,\n      key,\n      $storeType.descriptor.diff(current, value),\n    );\n  }\n  return value;';
}

/// The trailing convention arguments for [call], with [context] as the context
/// expression.
List<String> templateContextTail(DurablePhaseCall call, String context) =>
    switch (call) {
      DurablePhaseCall.context => [context],
      DurablePhaseCall.namedContext => ['context: $context'],
      DurablePhaseCall.requestIdContext => [
        'requestId: $context.traceId',
        'context: $context',
      ],
      DurablePhaseCall.phaseRuntime => throw ZfaMisuseError(
        '"phaseRuntime" needs the durable runtime, which an ephemeral '
        'template does not have',
        fixHint: 'name "call": ${DurablePhaseCall.ephemeralHint}',
      ),
    };
