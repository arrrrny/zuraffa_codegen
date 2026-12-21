/// Pairs with `lib/src/plugins/usecase/usecase_spec.dart`.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';
import 'package:zuraffa_codegen/src/plugins/usecase/usecase_plugin.dart';

const _durable = UseCaseSpec(
  name: 'CheckoutOrder',
  outputType: 'CheckoutOrderOutput',
  intentType: 'CheckoutOrderIntent',
  kind: UseCaseKind.use,
  dependencies: [],
  durable: true,
  identityFields: ['orderId'],
  phases: [
    DurablePhase(
      name: 'capture_payment',
      inputType: 'CheckoutOrderIntent',
      outputType: 'CheckoutOrderOutput',
      serviceField: '_paymentGatewayService',
      executeMethod: 'charge',
    ),
  ],
);

void main() {
  group('UseCaseSpec', () {
    test('resolves one class name for every spelling of the suffix', () {
      const bare = UseCaseSpec(
        name: 'CheckoutOrder',
        outputType: 'O',
        intentType: 'I',
        kind: UseCaseKind.use,
        dependencies: [],
      );
      const suffixed = UseCaseSpec(
        name: 'CheckoutOrderUseCase',
        outputType: 'O',
        intentType: 'I',
        kind: UseCaseKind.use,
        dependencies: [],
      );

      expect(bare.resolvedClassName, 'CheckoutOrderUseCase');
      expect(suffixed.resolvedClassName, bare.resolvedClassName);
      expect(bare.resolvedTaskName, 'CheckoutOrder');
    });

    test('derives the output path and the test root', () {
      const bare = UseCaseSpec(
        name: 'CheckoutOrder',
        outputType: 'O',
        intentType: 'I',
        kind: UseCaseKind.use,
        dependencies: [],
      );
      expect(
        bare.resolvedOutputPath,
        'lib/src/domain/usecases/checkout_order.dart',
      );
      expect(bare.resolvedTestRoot, 'test');

      const pinned = UseCaseSpec(
        name: 'CheckoutOrder',
        outputType: 'O',
        intentType: 'I',
        kind: UseCaseKind.use,
        dependencies: [],
        outputPath: 'lib/elsewhere/order.dart',
        testRoot: 'test/plugins/ ',
      );
      expect(pinned.resolvedOutputPath, 'lib/elsewhere/order.dart');
      expect(pinned.resolvedTestRoot, 'test/plugins');
    });

    test('names every reason a durable spec cannot be emitted', () {
      expect(_durable.problems, isEmpty);

      const incomplete = UseCaseSpec(
        name: 'CheckoutOrder',
        outputType: 'O',
        intentType: 'I',
        kind: UseCaseKind.use,
        dependencies: [],
        durable: true,
      );
      expect(
        incomplete.problems.join('\n'),
        allOf(
          contains('declares no identityFields'),
          contains('declares no phases'),
        ),
      );
    });

    test('refuses an output path that escapes the package', () {
      const escaping = UseCaseSpec(
        name: 'CheckoutOrder',
        outputType: 'O',
        intentType: 'I',
        kind: UseCaseKind.use,
        dependencies: [],
        outputPath: '../outside/order.dart',
      );
      expect(escaping.problems.join('\n'), contains('outputPath'));
    });
  });
}
