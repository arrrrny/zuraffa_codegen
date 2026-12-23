import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_specs.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

/// Emits one durable use case whose single phase fans out over [fanOut].
///
/// The fan-out execute closure is a part of `durable_usecase_factory`'s
/// library, so it is only reachable through the public factory; the emitted
/// source is the observable.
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
    test('the sequential default runs children in child-map order', () {
      final out = _emitFanOut(_children);
      final flat = _flat(out);

      // No pool at concurrency 1: one awaited child at a time, in order.
      expect(out, isNot(contains('ZfaPool(')));
      expect(flat, contains('for (final entry in children.entries) {'));
      expect(flat, contains('committed[entry.key] = outcome.valueOrNull!;'));
      expect(flat, contains('_shippingRepository.shipEach('));
    });

    test('each bounded concurrency is the pool capacity it declares', () {
      for (final bound in [2, 4]) {
        final out = _emitFanOut(
          DurableFanOut(
            childMapMethod: 'shipEachTask',
            childInputType: 'ShipLineIntent',
            childOutputType: 'ShipLineReceipt',
            concurrency: bound,
          ),
        );
        final flat = _flat(out);

        expect(out, contains('final pool = ZfaPool($bound);'));
        expect(
          flat,
          contains(
            'while (next < entries.length && inFlight.length < $bound) {',
          ),
        );
        // Settling by removal from the head keeps the child-map order even
        // when a later child finishes first.
        expect(flat, contains('final outcome = await inFlight.removeAt(0);'));
        expect(flat, contains('await pool.close();'));
      }
    });

    test('partial failures keep every sibling and hand over both maps', () {
      final out = _emitFanOut(
        const DurableFanOut(
          childMapMethod: 'shipEachTask',
          childInputType: 'ShipLineIntent',
          childOutputType: 'ShipLineReceipt',
          concurrency: 2,
          partialFailures: true,
        ),
      );
      final flat = _flat(out);

      expect(out, contains('final failed = <String, AppFailure>{};'));
      expect(out, contains('failed[entry.key] = failure;'));
      expect(out, contains('committed[entry.key] = outcome.valueOrNull!;'));
      expect(
        flat,
        contains(
          '_shippingRepository.shipEach( stepInput, committed, failed, '
          'runtime, );',
        ),
      );
      // No fail-fast return in partial-failure mode.
      expect(
        out,
        isNot(contains('return Result<ShipReceipt, AppFailure>.err(failure);')),
      );
    });

    test('a concurrency below one is refused, naming the phase', () {
      expect(
        () => _emitFanOut(
          const DurableFanOut(
            childMapMethod: 'shipEachTask',
            childInputType: 'ShipLineIntent',
            childOutputType: 'ShipLineReceipt',
            concurrency: 0,
          ),
        ),
        throwsA(
          isA<ZfaMisuseError>().having(
            (e) => e.message,
            'message',
            contains('fan-out phase "fanOut"'),
          ),
        ),
      );
    });
  });
}
