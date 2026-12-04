import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';

String emit(Spec spec) => CodeBuilderFactory.emit(spec);

void main() {
  group('UseCaseFactory — shared orchestration layer', () {
    test('a use case extends the kernel base and overrides call', () {
      final out = emit(
        UseCaseFactory.useCase(
          name: 'AddToCart',
          outputType: 'Cart',
          intentType: 'AddToCartIntent',
          kind: UseCaseKind.use,
          dependencies: ['CartRepository'],
        ),
      );
      expect(
        out,
        contains('class AddToCart extends UseCase<AddToCartIntent, Cart>'),
      );
      expect(out, contains('Future<Result<Cart, AppFailure>> execute('));
      expect(out, contains('AddToCartIntent intent'));
    });

    test('a sync use case extends SyncUseCase', () {
      final out = emit(
        UseCaseFactory.useCase(
          name: 'Validate',
          outputType: 'bool',
          intentType: 'ValidateIntent',
          kind: UseCaseKind.sync,
          dependencies: const [],
        ),
      );
      expect(
        out,
        contains('class Validate extends SyncUseCase<ValidateIntent, bool>'),
      );
    });

    test('a watch use case extends WatchUseCase', () {
      final out = emit(
        UseCaseFactory.useCase(
          name: 'WatchCart',
          outputType: 'Cart',
          intentType: 'WatchCartIntent',
          kind: UseCaseKind.watch,
          dependencies: const [],
        ),
      );
      expect(
        out,
        contains('class WatchCart extends WatchUseCase<WatchCartIntent, Cart>'),
      );
      expect(out, contains('read('));
    });

    test('constructor accepts only repository and service interfaces', () {
      final out = emit(
        UseCaseFactory.useCase(
          name: 'Checkout',
          outputType: 'Receipt',
          intentType: 'CheckoutIntent',
          kind: UseCaseKind.use,
          dependencies: ['CartRepository', 'PaymentService'],
        ),
      );
      expect(out, contains('CartRepository'));
      expect(out, contains('PaymentService'));
      expect(out, contains('final CartRepository _cartRepository'));
      expect(out, contains('this._cartRepository'));
      expect(out, contains('async'));
      // A concrete DataSource/Provider implementation must never be a dependency.
      expect(out, isNot(contains('DataSource')));
      expect(out, isNot(contains('Provider')));
    });

    test('emission is deterministic', () {
      String make() => emit(
        UseCaseFactory.useCase(
          name: 'AddToCart',
          outputType: 'Cart',
          intentType: 'AddToCartIntent',
          kind: UseCaseKind.use,
          dependencies: ['CartRepository'],
        ),
      );
      expect(make(), equals(make()));
    });

    test('a durable use case forwards the runner to the kernel base', () {
      final out = CodeBuilderFactory.emit(
        UseCaseFactory.durableUseCase(
          name: 'UpdateProduct',
          inputType: 'UpdateProductInput',
          outputType: 'Product',
          version: 1,
          identityFields: const ['id'],
          dependencies: const ['ProductRepository'],
          phases: const [
            DurablePhase(
              name: 'execute',
              inputType: 'UpdateProductInput',
              outputType: 'Product',
              serviceField: '_productRepository',
              executeMethod: 'update',
            ),
          ],
        ),
      );
      expect(
        out,
        contains('class UpdateProductUseCase\n    extends ZfaDurableUseCase'),
      );
      // The runner is a super parameter (`..toSuper = true`), so the emitted
      // constructor reads `super.runner`, never a bare `runner` field.
      expect(out, contains('super.runner'));
      expect(out, isNot(contains('UpdateProductUseCase(runner')));
    });
  });
}
