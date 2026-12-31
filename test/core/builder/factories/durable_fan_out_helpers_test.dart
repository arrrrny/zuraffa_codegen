import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_specs.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

/// Emits one durable use case whose single phase fans out over
/// [fanOut].
String _emitFanOut(DurableFanOut fanOut) => CodeBuilderFactory.emit(
  DurableUseCaseFactory.durableUseCase(
    name: 'ShipOrder',
    inputType: 'ShipIntent',
    outputType: 'ShipReceipt',
    version: 1,
    identityFields: const ['id'],
    dependencies: const ['ShippingRepository'],
    phases: [
      DurablePhase(
        name: 'fanOut',
        inputType: 'ShipIntent',
        outputType: 'ShipReceipt',
        serviceField: '_shippingRepository',
        executeMethod: 'shipEach',
        fanOut: fanOut,
      ),
    ],
  ),
);

/// The `execute:` closure of the emitted fan-out phase, without the phase
/// entry's closing parenthesis.
String _executeBlock(String source) {
  const start = 'execute: (stepInput, runtime) async {';
  final from = source.indexOf(start);
  expect(
    from,
    isNonNegative,
    reason: 'the fan-out phase must emit an execute closure:\n$source',
  );
  final to = source.indexOf('\n        ),', from);
  expect(to, isNonNegative, reason: 'the phase entry must close:\n$source');
  return source.substring(from, to);
}

/// The fan-out execute closure emitted before #1400.
///
/// The new metadata is optional and defaults to this shape: a field with a
/// default value must leave every existing caller's output byte-identical,
/// so this is pinned as an exact block, not a set of substrings.
const _defaultExecute = r'''execute: (stepInput, runtime) async {
            final children = _shippingRepository.shipEachTask(stepInput);
            try {
              final committed = <String, ShipLineReceipt>{};
              for (final entry in children.entries) {
                final outcome = await runtime
                    .childTask<ShipLineIntent, ShipLineReceipt>(
                      childKey: entry.key,
                      build: (parentId, childKey) {
                        final child = entry.value;
                        return ZfaTask<ShipLineIntent, ShipLineReceipt>(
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
                    );
                final failure = outcome.errorOrNull;
                if (failure != null) {
                  return Result<ShipReceipt, AppFailure>.err(failure);
                }
                switch (outcome) {
                  case Ok(:final value):
                    committed[entry.key] = value;
                  case Err():
                    break;
                }
              }
              return await _shippingRepository.shipEach(
                stepInput,
                committed,
                runtime,
              );
            } on AppFailure catch (failure) {
              return Result<ShipReceipt, AppFailure>.err(failure);
            } on Object catch (error, stackTrace) {
              return Result<ShipReceipt, AppFailure>.err(
                AppFailure.from(error, stackTrace),
              );
            }
          },''';

const _children = DurableFanOut(
  childMapMethod: 'shipEachTask',
  childInputType: 'ShipLineIntent',
  childOutputType: 'ShipLineReceipt',
);

/// The source with every run of whitespace collapsed to one space, so an
/// assertion names the emitted call without pinning dart_style's wrapping.
String _flat(String source) => source.replaceAll(RegExp(r'\s+'), ' ');

void main() {
  group('DurableFanOutHelpers', () {
    test('a fan-out phase emits the lineage pair and a child hydrator', () {
      final out = _emitFanOut(_children);

      expect(out, contains('buildChildTask('));
      expect(out, contains('childKey: entry.key,'));
      expect(out, contains('_buildTask(input, parentId: parentId'));
    });

    test('the default fan-out emission is byte-identical', () {
      expect(_executeBlock(_emitFanOut(_children)), _defaultExecute);
      // Spelling the defaults out changes nothing either.
      expect(
        _executeBlock(
          _emitFanOut(
            const DurableFanOut(
              childMapMethod: 'shipEachTask',
              childInputType: 'ShipLineIntent',
              childOutputType: 'ShipLineReceipt',
              concurrency: 1,
              partialFailures: false,
            ),
          ),
        ),
        _defaultExecute,
      );
    });

    test('concurrency > 1 bounds the children through a ZfaPool', () {
      final out = _emitFanOut(
        const DurableFanOut(
          childMapMethod: 'shipEachTask',
          childInputType: 'ShipLineIntent',
          childOutputType: 'ShipLineReceipt',
          concurrency: 4,
        ),
      );

      expect(out, contains('final pool = ZfaPool(4);'));
      expect(
        out,
        contains('.withResource<Result<ShipLineReceipt, AppFailure>>('),
      );
      // A sliding window keeps both the bound and the fail-fast: at most
      // `concurrency` children are admitted, they settle in the child map's
      // own order (the result order never depends on which child finishes
      // first), and no further child is admitted after the first failure.
      final flat = _flat(out);
      expect(flat, contains('void admit() {'));
      expect(
        flat,
        contains('while (next < entries.length && inFlight.length < 4) {'),
      );
      expect(flat, contains('final outcome = await inFlight.removeAt(0);'));
      expect(flat, contains('await pool.close();'));
      // Fail-fast keeps the pre-existing verdict: the first failure in child
      // order aborts the phase after every started child has settled.
      expect(
        out,
        contains('return Result<ShipReceipt, AppFailure>.err(failure);'),
      );
    });

    test('partial failures hand committed and failed maps to the phase', () {
      final out = _emitFanOut(
        const DurableFanOut(
          childMapMethod: 'shipEachTask',
          childInputType: 'ShipLineIntent',
          childOutputType: 'ShipLineReceipt',
          partialFailures: true,
        ),
      );

      expect(out, contains('final failed = <String, AppFailure>{};'));
      expect(
        _flat(out),
        contains(
          '_shippingRepository.shipEach( stepInput, committed, failed, '
          'runtime, );',
        ),
      );
      // No short-circuit: a failed child is recorded, and its siblings keep
      // running.
      expect(out, contains('failed[entry.key] = failure;'));
      expect(out, contains('continue;'));
      // A failed child continues to the next child — no fail-fast return in
      // the loop (the catch boundary's err(failure) is for THROWN failures,
      // a different path).
      expect(_flat(out), contains('failed[entry.key] = failure; continue;'));
    });

    test('concurrency and partial failures compose', () {
      final out = _emitFanOut(
        const DurableFanOut(
          childMapMethod: 'shipEachTask',
          childInputType: 'ShipLineIntent',
          childOutputType: 'ShipLineReceipt',
          concurrency: 2,
          partialFailures: true,
        ),
      );

      expect(out, contains('final pool = ZfaPool(2);'));
      expect(out, contains('final failed = <String, AppFailure>{};'));
      expect(out, contains('await pool.close();'));
      expect(out, contains('failed[entry.key] = failure;'));
      expect(
        _flat(out),
        contains(
          '_shippingRepository.shipEach( stepInput, committed, failed, '
          'runtime, );',
        ),
      );
    });

    test('a concurrency below one is refused', () {
      expect(
        () => _emitFanOut(
          const DurableFanOut(
            childMapMethod: 'shipEachTask',
            childInputType: 'ShipLineIntent',
            childOutputType: 'ShipLineReceipt',
            concurrency: 0,
          ),
        ),
        throwsA(isA<ZfaMisuseError>()),
      );
    });
    test('the hardened sequential emission has no null assertion and pattern-matches Ok', () {
      final flat = _flat(_executeBlock(_emitFanOut(_children)));
      // A nullable/void child output must be committed through the Ok pattern
      // (issue #2212), never through a null assertion on valueOrNull.
      expect(flat, isNot(contains('valueOrNull!')));
      expect(flat, contains('case Ok(:final value):'));
      // The phase boundary: a thrown AppFailure or object becomes the typed
      // Result failure, like the non-fan-out phases.
      expect(flat, contains('} on AppFailure catch (failure) {'));
      expect(flat, contains('} on Object catch (error, stackTrace) {'));
      expect(flat, contains('AppFailure.from(error, stackTrace)'));
      // Sequential runs no pool.
      expect(flat, isNot(contains('ZfaPool')));
    });

    test('pooled emissions close the pool in a finally on every exit path', () {
      for (final fanOut in [
        const DurableFanOut(
          childMapMethod: 'shipEachTask',
          childInputType: 'ShipLineIntent',
          childOutputType: 'ShipLineReceipt',
          concurrency: 4,
        ),
        const DurableFanOut(
          childMapMethod: 'shipEachTask',
          childInputType: 'ShipLineIntent',
          childOutputType: 'ShipLineReceipt',
          concurrency: 2,
          partialFailures: true,
        ),
      ]) {
        final flat = _flat(_executeBlock(_emitFanOut(fanOut)));
        // No null assertion on the committed value (issue #2212).
        expect(flat, isNot(contains('valueOrNull!')));
        expect(flat, contains('case Ok(:final value):'));
        // The pool close lives in a finally, so every exit path — including an
        // early fail-fast return or a throwing aggregate — closes the pool.
        expect(flat, contains('} finally { await pool.close(); }'));
        // And the phase boundary wraps the body.
        expect(flat, contains('} on AppFailure catch (failure) {'));
        expect(flat, contains('} on Object catch (error, stackTrace) {'));
      }
    });

    test('a nullable child output emits without a null assertion', () {
      final out = _emitFanOut(
        const DurableFanOut(
          childMapMethod: 'shipEachTask',
          childInputType: 'ShipLineIntent',
          childOutputType: 'ShipLineReceipt?',
        ),
      );
      final flat = _flat(out);
      // The committed map is nullable and the value goes through the Ok
      // pattern — no `!` that would throw on a legitimate null (issue #2212).
      expect(flat, contains('<String, ShipLineReceipt?>{}'));
      expect(flat, isNot(contains('valueOrNull!')));
      expect(flat, contains('case Ok(:final value):'));
    });
  });
}
