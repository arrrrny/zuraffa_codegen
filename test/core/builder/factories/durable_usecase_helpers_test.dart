import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_specs.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_usecase_factory.dart';

void main() {
  group('DurableUseCaseHelpers', () {
    test('a compensating phase emits the compensate call', () {
      final out = CodeBuilderFactory.emit(
        DurableUseCaseFactory.durableUseCase(
          name: 'CheckoutOrder',
          inputType: 'CheckoutIntent',
          outputType: 'Receipt',
          version: 1,
          identityFields: const ['id'],
          dependencies: const ['PaymentGateway'],
          phases: const [
            DurablePhase(
              name: 'charge',
              inputType: 'CheckoutIntent',
              outputType: 'Receipt',
              serviceField: '_paymentGateway',
              executeMethod: 'charge',
              compensateMethod: 'refund',
            ),
          ],
        ),
      );

      expect(out, contains('compensate'));
      expect(out, contains('_paymentGateway.refund('));
    });
  });
}
