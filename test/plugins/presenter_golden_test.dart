import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/presenter/presenter_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the presenter emitter (issue #2099).
///
/// The presenter plugin emits a presenter class per feature through its real
/// `emitPresenter` path. Two cases: a two-intent feature (happy) and a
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

  test('happy path — two-intent feature emits the presenter', () {
    recordGoldenSource(
      plugin: 'presenter',
      caseName: 'happy',
      emit: () => PresenterPlugin().emitPresenter(happy),
    );
  });

  test('edge — single intent with entityPath override emits the presenter', () {
    recordGoldenSource(
      plugin: 'presenter',
      caseName: 'edge',
      emit: () => PresenterPlugin().emitPresenter(edge),
    );
  });
}
