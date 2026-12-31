import 'package:zuraffa_core/zuraffa_core.dart';

import '../domain/entities/order/order.dart';
import '../domain/intents/place_orders.dart';

// WORKAROUND(durable-dda-make-fs): https://github.com/arrrrny/zuraffa_codegen/issues/2470
// The `zfa make` dda.durable wiring builds DurableDdaPlugin without the session
// filesystem, so the emitted use case drops the direct imports of its input/output
// types and only imports this declaration. Re-exporting the intent and the entity
// here keeps this slice green: the emitted use case imports this file and resolves
// both types through the re-exports. Drop the re-exports and import directly once
// #2470 lands (see .workarounds/durable-dda-make-fs/workaround.md).
export '../domain/entities/order/order.dart';
export '../domain/intents/place_orders.dart';

/// One declarative durable task over the generated intent and entity: validate,
/// then persist through the sqlite data source. The identity is the order id, so
/// a retried task is the same task.
@ZfaDurableTask(
  name: 'PlaceOrder',
  version: 1,
  identity: [#orderId],
)
class PlaceOrder {
  @ZfaPhase(name: 'validate')
  Future<Result<Order, AppFailure>> validate(
    PlaceOrderIntent input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}