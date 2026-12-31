import 'package:zuraffa_core/zuraffa_core.dart';

import '../domain/entities/order/order.dart';
import '../domain/intents/place_order_intent.dart';

/// Places an order: a durable task taking a generated intent and producing the
/// generated `Order` entity. The emitted use case must import the entity library
/// to resolve `Order` (zuraffa_codegen#2470).
@ZfaDurableTask(name: 'PlaceOrder', version: 1, identity: [#orderId])
final class PlaceOrderTask {
  @ZfaPhase(name: 'place')
  Future<Result<Order, AppFailure>> place(
    PlaceOrderIntent input,
    ZfaPhaseRuntime runtime,
  ) async => throw UnimplementedError();
}
