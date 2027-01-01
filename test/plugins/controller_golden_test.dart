import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/vpc_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/controller/controller_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the controller emitter (issue #2099).
///
/// The controller plugin emits a `ZfaController` subclass per feature; the
/// golden pins its exact bytes through the plugin's real `emitController`
/// path. Two cases: a two-intent feature (happy) and a single-intent feature
/// with an `entityPath` override (edge — exercises the optional path branch
/// and the minimal intent list).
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

  test('happy path — two-intent feature emits the controller', () {
    recordGoldenSource(
      plugin: 'controller',
      caseName: 'happy',
      emit: () => ControllerPlugin().emitController(happy),
    );
  });

  test(
    'edge — single intent with entityPath override emits the controller',
    () {
      recordGoldenSource(
        plugin: 'controller',
        caseName: 'edge',
        emit: () => ControllerPlugin().emitController(edge),
      );
    },
  );
}
