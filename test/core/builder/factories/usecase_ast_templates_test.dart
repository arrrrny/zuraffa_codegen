import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';

void main() {
  final emitter = UseCaseAstEmitter();

  group('UseCaseAstEmitter templates (zuraffa_codegen#1167)', () {
    test('streaming emits the stream archetype and the pool', () {
      final out = emitter.emit(
        UseCaseEmissionSpec(
          name: 'CompareOffers',
          inputType: 'CompareOffersIntent',
          outputType: 'OfferComparison',
          dependencies: const [
            UseCaseDependencySpec(type: 'OfferService', name: '_offerService'),
          ],
          streaming: const UseCaseStreamingSpec(
            serviceField: '_offerService',
            sourceMethod: 'watchOffers',
            itemMethod: 'compare',
          ),
        ),
      );

      expect(
        out,
        contains(
          'extends ZfaStreamUseCase<CompareOffersIntent, OfferComparison>',
        ),
      );
      expect(out, contains('Stream<OfferComparison> execute('));
      expect(
        out,
        contains('execute(CompareOffersIntent intent, ZfaContext ctx)'),
      );
      expect(out, contains('final pool = ZfaPool(4);'));
      expect(
        out,
        contains('StreamBackpressurePolicy.dropOldest(capacity: 16)'),
      );
    });

    test('store freshness reads and patches through a ZfaStore', () {
      final out = emitter.emit(
        UseCaseEmissionSpec(
          name: 'HydratePrice',
          inputType: 'HydratePriceIntent',
          outputType: 'Price',
          dependencies: const [
            UseCaseDependencySpec(type: 'PricePort', name: '_pricePort'),
            UseCaseDependencySpec(type: 'ZfaStore', name: '_zfaStore'),
          ],
          storeFreshness: const UseCaseStoreFreshnessSpec(
            serviceField: '_pricePort',
            portMethod: 'fetch',
            keyExpression: 'intent.listingId',
            freshnessWindow: Duration(minutes: 5),
          ),
        ),
      );

      expect(out, contains("import 'package:zuraffa_core/durable.dart';"));
      expect(out, contains('extends ZfaUseCase<HydratePriceIntent, Price>'));
      expect(
        out,
        contains('execute(HydratePriceIntent intent, ZfaContext ctx)'),
      );
      expect(out, contains('_zfaStore.read<Price>(Price.descriptor, key)'));
      expect(out, contains('_zfaStore.patch<Price>('));
    });

    test('a padded dependency type still resolves the store', () {
      final out = emitter.emit(
        UseCaseEmissionSpec(
          name: 'HydratePrice',
          inputType: 'HydratePriceIntent',
          outputType: 'Price',
          dependencies: const [
            UseCaseDependencySpec(type: 'PricePort', name: '_pricePort'),
            UseCaseDependencySpec(type: ' ZfaStore ', name: '_store'),
          ],
          storeFreshness: const UseCaseStoreFreshnessSpec(
            serviceField: '_pricePort',
            portMethod: 'fetch',
            keyExpression: 'intent.listingId',
            freshnessWindow: Duration(minutes: 5),
          ),
        ),
      );

      expect(out, contains('_store.read<Price>(Price.descriptor, key)'));
    });

    test('store freshness without a ZfaStore dependency is refused', () {
      expect(
        () => emitter.emit(
          UseCaseEmissionSpec(
            name: 'HydratePrice',
            inputType: 'HydratePriceIntent',
            outputType: 'Price',
            dependencies: const [
              UseCaseDependencySpec(type: 'PricePort', name: '_pricePort'),
            ],
            storeFreshness: const UseCaseStoreFreshnessSpec(
              serviceField: '_pricePort',
              portMethod: 'fetch',
              keyExpression: 'intent.listingId',
              freshnessWindow: Duration(minutes: 5),
            ),
          ),
        ),
        throwsArgumentError,
      );
    });

    test('a durable guard wraps the phase execute', () {
      final out = emitter.emit(
        UseCaseEmissionSpec(
          name: 'VerifyReceipt',
          inputType: 'VerifyReceiptIntent',
          outputType: 'Receipt',
          isDurable: true,
          identityFields: const ['receiptId'],
          dependencies: const [
            UseCaseDependencySpec(
              type: 'ReceiptService',
              name: '_receiptService',
            ),
            UseCaseDependencySpec(type: 'ZfaWalJournal', name: '_wal'),
            UseCaseDependencySpec(
              type: 'ZfaIdempotencyStore',
              name: '_idempotency',
            ),
          ],
          phases: const [
            DurablePhaseSpec(
              name: 'verify',
              inputType: 'VerifyReceiptIntent',
              outputType: 'Receipt',
              executeExpression: 'Result.ok(Receipt())',
            ),
          ],
          durableGuard: const UseCaseDurableGuardSpec(
            replayPolicy: UseCaseReplayPolicy.safe,
            idempotencyKeyTemplate: "runtime.idempotencyKey('verify')",
          ),
        ),
      );

      expect(out, contains('_wal.appendWire('));
      expect(out, contains("intentName: 'VerifyReceiptIntent'"));
      expect(out, contains('replaySafe: true'));
      expect(out, contains('_idempotency.executeOnce<Receipt>('));
      expect(out, contains("requestId: runtime.idempotencyKey('verify')"));
      expect(out, contains('ZfaReplayPolicy.safe'));
      expect(out, contains('_wal.markCommitted(journal.recordId)'));
      expect(
        out,
        contains('outcome.isOk || !(outcome.errorOrNull?.isRetryable ?? true)'),
      );
    });

    test('journalFirst: false needs no ZfaWalJournal dependency', () {
      // zuraffa_codegen#1171: the WAL lookup ran before `journalFirst` was
      // consulted, so a guard that never appends or commits still demanded
      // the dependency and threw ArgumentError.
      final out = emitter.emit(
        UseCaseEmissionSpec(
          name: 'VerifyReceipt',
          inputType: 'VerifyReceiptIntent',
          outputType: 'Receipt',
          isDurable: true,
          identityFields: const ['receiptId'],
          dependencies: const [
            UseCaseDependencySpec(
              type: 'ReceiptService',
              name: '_receiptService',
            ),
            UseCaseDependencySpec(
              type: 'ZfaIdempotencyStore',
              name: '_idempotency',
            ),
          ],
          phases: const [
            DurablePhaseSpec(
              name: 'verify',
              inputType: 'VerifyReceiptIntent',
              outputType: 'Receipt',
              executeExpression: 'Result.ok(Receipt())',
            ),
          ],
          durableGuard: const UseCaseDurableGuardSpec(journalFirst: false),
        ),
      );

      expect(out, contains('_idempotency.executeOnce<Receipt>('));
      expect(out, isNot(contains('appendWire')));
      expect(out, isNot(contains('markCommitted')));
    });

    test('the guard binds stepInput and honors custom phase output codecs', () {
      // zuraffa_codegen#2167: the guard wrapper bound `(phaseInput, runtime)`
      // (the phase closure's parameter) instead of the documented guard scope
      // `stepInput`, and its executeOnce hardcoded the default codecs instead
      // of the phase's encodeOutputExpression/decodeOutputExpression.
      final out = emitter.emit(
        UseCaseEmissionSpec(
          name: 'VerifyReceipt',
          inputType: 'VerifyReceiptIntent',
          outputType: 'Receipt',
          isDurable: true,
          identityFields: const ['receiptId'],
          dependencies: const [
            UseCaseDependencySpec(
              type: 'ReceiptService',
              name: '_receiptService',
            ),
            UseCaseDependencySpec(type: 'ZfaWalJournal', name: '_wal'),
            UseCaseDependencySpec(
              type: 'ZfaIdempotencyStore',
              name: '_idempotency',
            ),
          ],
          phases: const [
            DurablePhaseSpec(
              name: 'verify',
              inputType: 'VerifyReceiptIntent',
              outputType: 'Receipt',
              encodeOutputExpression: 'value.wire',
              decodeOutputExpression: 'Receipt.decode(wire)',
              executeExpression: 'Result.ok(phaseInput)',
            ),
          ],
          durableGuard: const UseCaseDurableGuardSpec(
            idempotencyKeyTemplate: 'stepInput.tenantId',
          ),
        ),
      );

      // The guard scope is the documented `stepInput`, so the journal and the
      // idempotency key resolve in it (not the phase closure's `phaseInput`).
      expect(out, contains('(stepInput, runtime) async {'));
      expect(out, contains('wirePayload: stepInput.toWire()'));
      expect(out, contains('requestId: stepInput.tenantId'));
      // The guard's executeOnce uses the phase's custom output codecs, not the
      // toWire/fromWire defaults. The phase constructor's entries are keyed
      // encodeOutput:/decodeOutput: — the guard's are encode:/decode:.
      expect(out, contains('encode: (value) => value.wire,'));
      expect(out, contains('decode: (wire) => Receipt.decode(wire),'));
    });

    test('a phase execute body with an inner lambda is wrapped, not treated as a closure', () {
      // zuraffa_codegen#2167: `.contains('=>')` mistook an inner lambda for a
      // top-level closure, so the body was emitted verbatim and never wrapped
      // as the `(phaseInput, runtime) async` execute the kernel expects.
      final out = emitter.emit(
        UseCaseEmissionSpec(
          name: 'ProcessRefund',
          inputType: 'RefundIntent',
          outputType: 'RefundReceipt',
          isDurable: true,
          identityFields: const ['refundId'],
          dependencies: const [
            UseCaseDependencySpec(type: 'RefundLedger', name: 'ledger'),
          ],
          phases: const [
            DurablePhaseSpec(
              name: 'issue_refund',
              inputType: 'RefundRequest',
              outputType: 'RefundReceipt',
              executeExpression:
                  'ledger.post((item) => item, phaseInput, runtime.context)',
            ),
          ],
        ),
      );

      // Top-level is an invocation (a body): wrapped as the async two-param
      // lambda, with the inner lambda preserved intact.
      expect(out, contains('(phaseInput, runtime) async =>'));
      expect(
        out,
        contains('ledger.post((item) => item, phaseInput, runtime.context)'),
      );
    });

    test('a block-bodied phase execute closure is emitted verbatim, not re-wrapped', () {
      // zuraffa_codegen#2167: a block-bodied closure has no `=>`, so
      // `.contains('=>')` classed it as a body and wrapped it a second time.
      final out = emitter.emit(
        UseCaseEmissionSpec(
          name: 'ProcessRefund',
          inputType: 'RefundIntent',
          outputType: 'RefundReceipt',
          isDurable: true,
          identityFields: const ['refundId'],
          dependencies: const [
            UseCaseDependencySpec(type: 'RefundLedger', name: 'ledger'),
          ],
          phases: const [
            DurablePhaseSpec(
              name: 'issue_refund',
              inputType: 'RefundRequest',
              outputType: 'RefundReceipt',
              executeExpression:
                  '(phaseInput, runtime) async { final r = '
                  'await ledger.post(phaseInput, runtime.context); '
                  'return Result.ok(r); }',
            ),
          ],
        ),
      );

      final squeeze = out.replaceAll(RegExp(r'\s+'), '');
      // Emitted verbatim as the execute value — never wrapped a second time.
      expect(
        squeeze,
        contains(
          'execute:(phaseInput,runtime)async{finalr=awaitledger.post('
          'phaseInput,runtime.context);returnResult.ok(r);}',
        ),
      );
      expect(
        squeeze,
        isNot(contains('async=>(phaseInput,runtime)async{finalr=await')),
        reason: 'a block-bodied closure must not be re-wrapped in an arrow',
      );
    });
  });
}
