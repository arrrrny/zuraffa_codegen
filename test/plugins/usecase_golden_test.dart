import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_specs.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the usecase emitter (issue #2099).
///
/// The usecase plugin emits a use case per `UseCaseSpec` through its real
/// `plan` path. Two cases: a durable multi-phase use case (happy) and a plain
/// non-durable use case (edge — the non-durable shape).
void main() {
  GenerationContext context() =>
      GenerationContext.create(fileSystem: InMemoryFileSystem());

  test(
    'happy path — durable phased use case emits the implementation',
    () async {
      await recordGoldenPlan(
        plugin: 'usecase',
        caseName: 'happy',
        emit: () async {
          final plugin = UseCasePlugin(
            usecases: [
              UseCaseSpec(
                name: 'CheckoutOrder',
                outputType: 'CheckoutOrderOutput',
                intentType: 'CheckoutOrderIntent',
                kind: UseCaseKind.use,
                dependencies: ['PaymentGatewayService'],
                durable: true,
                version: 2,
                identityFields: ['tenantId', 'orderId'],
                phases: [
                  DurablePhase(
                    name: 'capture_payment',
                    inputType: 'CheckoutOrderIntent',
                    outputType: 'CheckoutOrderOutput',
                    serviceField: '_paymentGatewayService',
                    executeMethod: 'charge',
                    compensateMethod: 'refund',
                  ),
                ],
              ),
            ],
          );
          return (await plugin.plan(context())).operations;
        },
      );
    },
  );

  test('edge — plain non-durable use case', () async {
    await recordGoldenPlan(
      plugin: 'usecase',
      caseName: 'edge',
      emit: () async {
        final plugin = UseCasePlugin(
          usecases: [
            UseCaseSpec(
              name: 'GetProduct',
              outputType: 'Product',
              intentType: 'GetProductIntent',
              kind: UseCaseKind.use,
              dependencies: ['ProductRepository'],
            ),
          ],
        );
        return (await plugin.plan(context())).operations;
      },
    );
  });
}
