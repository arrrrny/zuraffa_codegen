import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_specs.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_template_bodies.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_template_specs.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

void main() {
  group('streamingExecuteBody', () {
    test('bounds the fan-out with a pool and the declared policy', () {
      final body = streamingExecuteBody(
        className: 'CompareOffers',
        outputType: 'OfferComparison',
        serviceField: '_offerService',
        spec: const UseCaseStreamingSpec(
          serviceField: '_offerService',
          sourceMethod: 'watchOffers',
          itemMethod: 'compare',
          poolSize: 3,
          capacity: 8,
          perItemTimeoutMs: 2000,
        ),
      );

      expect(body, contains('final pool = ZfaPool(3);'));
      expect(body, contains('StreamBackpressurePolicy.dropOldest('));
      expect(body, contains('capacity: 8'));
      expect(
        body,
        contains(
          '_offerService.watchOffers(intent, requestId: ctx.traceId, '
          'context: ctx)',
        ),
      );
      expect(
        body,
        contains(
          '_offerService.compare(item, requestId: child.traceId, '
          'context: child)',
        ),
      );
      expect(
        body,
        contains(
          "metadata: const <String, Object>{'useCase': 'CompareOffers'}",
        ),
      );
      expect(body, contains('.timeout(const Duration(milliseconds: 2000))'));
      expect(body, contains('Stream<OfferComparison> source() async* {'));
      expect(body, contains('pool.withResource<OfferComparison>'));
      expect(body, contains('await pool.close();'));
      expect(body, contains('return policy.pipe(source());'));
      expect(body, contains('case Ok<OfferComparison, AppFailure>'));
      expect(body, contains('case Err<OfferComparison, AppFailure>'));
    });

    test('keeps up to poolSize items in flight and yields in source order', () {
      // zuraffa_codegen#1171: awaiting each withResource before pulling the
      // next item serialized the fan-out, so poolSize never bound anything.
      final body = streamingExecuteBody(
        className: 'CompareOffers',
        outputType: 'OfferComparison',
        serviceField: '_offerService',
        spec: const UseCaseStreamingSpec(
          serviceField: '_offerService',
          sourceMethod: 'watchOffers',
          itemMethod: 'compare',
          poolSize: 3,
        ),
      );

      expect(
        body,
        contains(
          'final pending = '
          '<Future<Result<OfferComparison, AppFailure>>>[];',
        ),
      );
      expect(body, contains('pending.add(pool.withResource<OfferComparison>('));
      expect(body, contains('if (pending.length >= 3) {'));
      expect(body, contains('yield await settle(pending.removeAt(0));'));
      expect(body, contains('for (final future in pending) {'));
      // The window is settled in FIFO order, so results keep source order.
      expect(
        body.indexOf('pending.add('),
        lessThan(body.indexOf('yield await settle(pending.removeAt(0));')),
      );
    });

    test('a context call passes the context positionally', () {
      final body = streamingExecuteBody(
        className: 'WatchPrices',
        outputType: 'Price',
        serviceField: '_store',
        spec: const UseCaseStreamingSpec(
          serviceField: '_store',
          sourceMethod: 'watchPrices',
          itemMethod: 'reprice',
          call: DurablePhaseCall.context,
        ),
      );

      expect(body, contains('_store.watchPrices(intent, ctx)'));
      expect(body, contains('_store.reprice(item, child)'));
    });

    test('an absent timeout leaves the item call unbounded', () {
      final body = streamingExecuteBody(
        className: 'WatchPrices',
        outputType: 'Price',
        serviceField: '_store',
        spec: const UseCaseStreamingSpec(
          serviceField: '_store',
          sourceMethod: 'watchPrices',
          itemMethod: 'reprice',
        ),
      );

      expect(body, isNot(contains('.timeout(')));
    });

    test('the buffer and error names reach their kernel factories', () {
      String bodyFor(UseCaseBackpressure backpressure) => streamingExecuteBody(
        className: 'WatchPrices',
        outputType: 'Price',
        serviceField: '_store',
        spec: UseCaseStreamingSpec(
          serviceField: '_store',
          sourceMethod: 'watchPrices',
          itemMethod: 'reprice',
          backpressure: backpressure,
        ),
      );

      expect(
        bodyFor(UseCaseBackpressure.dropLatest),
        contains('StreamBackpressurePolicy.dropLatest('),
      );
      expect(
        bodyFor(UseCaseBackpressure.failOnOverflow),
        contains('StreamBackpressurePolicy.failOnOverflow('),
      );
    });
  });

  group('storeFreshnessExecuteBody', () {
    test('short-circuits a fresh row and patches the refreshed one', () {
      final body = storeFreshnessExecuteBody(
        outputType: 'Price',
        serviceField: '_pricePort',
        storeField: '_zfaStore',
        spec: const UseCaseStoreFreshnessSpec(
          serviceField: '_pricePort',
          portMethod: 'fetch',
          keyExpression: 'intent.listingId',
          freshnessWindow: Duration(minutes: 5),
        ),
      );

      expect(body, contains('final key = intent.listingId;'));
      expect(body, contains('_zfaStore.read<Price>(Price.descriptor, key)'));
      expect(body, contains('ctx.clock.now.difference(cached.updatedAt)'));
      expect(body, contains('const Duration('));
      expect(body, contains('milliseconds: 300000'));
      expect(
        body,
        contains(
          'if (cached != null &&\n'
          '      ctx.clock.now.difference(cached.updatedAt) <=',
        ),
      );
      expect(body, contains(') <=\n'));
      expect(body, contains('return cached;'));
      expect(body, contains('if (current == null) {'));
      expect(body, contains('} else {'));
      expect(
        body,
        contains(
          '_pricePort.fetch(intent, requestId: ctx.traceId, context: ctx)',
        ),
      );
      expect(
        body,
        contains('_zfaStore.upsert<Price>(Price.descriptor, value)'),
      );
      expect(body, contains('Price.descriptor.diff(current, value)'));
    });

    test('honours an explicit store type and freshness field', () {
      final body = storeFreshnessExecuteBody(
        outputType: 'PriceView',
        serviceField: '_port',
        storeField: '_store',
        spec: const UseCaseStoreFreshnessSpec(
          serviceField: '_port',
          portMethod: 'refresh',
          keyExpression: 'intent.id',
          freshnessWindow: Duration(seconds: 30),
          storeType: 'Price',
          freshField: 'syncedAt',
        ),
      );

      expect(body, contains('_store.read<Price>(Price.descriptor, key)'));
      expect(body, contains('cached.syncedAt'));
      expect(body, contains('_store.patch<Price>('));
    });
  });

  group('templateContextTail', () {
    test('context is positional and requestIdContext is named', () {
      expect(templateContextTail(DurablePhaseCall.context, 'ctx'), ['ctx']);
      expect(templateContextTail(DurablePhaseCall.requestIdContext, 'child'), [
        'requestId: child.traceId',
        'context: child',
      ]);
    });

    test('namedContext is named without a request id', () {
      expect(templateContextTail(DurablePhaseCall.namedContext, 'ctx'), [
        'context: ctx',
      ]);
    });

    test('phaseRuntime needs a durable runtime and is refused', () {
      expect(
        () => templateContextTail(DurablePhaseCall.phaseRuntime, 'ctx'),
        throwsA(isA<ZfaMisuseError>()),
      );
    });
  });
}
