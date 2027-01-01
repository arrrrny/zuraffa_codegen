import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/state/state_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the state emitter (issue #2099).
///
/// The state plugin emits the feature's domain state class through its real
/// `emitDomainState` path. Two cases: a two-intent feature (happy) and a
/// single-intent feature with an `entityPath` override (edge).
void main() {
  const happy = VpcFeature(
    entity: 'Product',
    feature: 'product',
    intents: [
      VpcIntent(
        name: 'LoadProduct',
        usecase: 'GetProductUseCase',
        resultType: 'Product',
        slice: 'activeSlice',
      ),
      VpcIntent(
        name: 'SaveProduct',
        usecase: 'UpdateProductUseCase',
        resultType: 'Product',
        slice: 'activeSlice',
      ),
    ],
  );

  const edge = VpcFeature(
    entity: 'Order',
    feature: 'order',
    entityPath: 'domain/entities/order/order.dart',
    intents: [
      VpcIntent(
        name: 'GetOrder',
        usecase: 'GetOrderUseCase',
        resultType: 'Order',
        slice: 'orderSlice',
      ),
    ],
  );

  test('happy path — two-intent feature emits the domain state', () {
    recordGoldenSource(
      plugin: 'state',
      caseName: 'happy',
      emit: () => StatePlugin().emitDomainState(happy),
    );
  });

  test(
    'edge — single intent with entityPath override emits the domain state',
    () {
      recordGoldenSource(
        plugin: 'state',
        caseName: 'edge',
        emit: () => StatePlugin().emitDomainState(edge),
      );
    },
  );
}
