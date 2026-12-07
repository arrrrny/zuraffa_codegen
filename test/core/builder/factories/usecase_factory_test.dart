import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';

String emit(Spec spec) => CodeBuilderFactory.emit(spec);

void main() {
  group('UseCaseFactory — shared orchestration layer', () {
    test('a use case extends the v8 kernel base and overrides execute', () {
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
        contains('class AddToCart extends ZfaUseCase<AddToCartIntent, Cart>'),
      );
      expect(out, contains('Future<Cart> execute('));
      expect(out, contains('AddToCartIntent intent'));
      // The stub body touches every injected dependency — so the field is not
      // reported unused — and throws a stub named after the intent. An emptied
      // body still compiles into an `execute` that silently does nothing.
      expect(out, contains('final _ = _cartRepository;'));
      expect(
        out,
        contains(
          "throw UnimplementedError('wire the AddToCartIntent use case body')",
        ),
      );
    });

    test('a sync use case extends ZfaSyncUseCase', () {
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
        contains('class Validate extends ZfaSyncUseCase<ValidateIntent, bool>'),
      );
    });

    test('a watch use case extends ZfaStreamUseCase', () {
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
        contains(
          'class WatchCart extends ZfaStreamUseCase<WatchCartIntent, Cart>',
        ),
      );
      expect(out, contains('Stream<Cart> execute('));
      // The v8 stream base has no `read`; the emitter must not emit one.
      expect(out, isNot(contains('read(')));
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

      // The task type carries both axes: a `ZfaTask` with no type arguments
      // erases the input and output at the scheduler boundary.
      expect(out, contains('ZfaTask<UpdateProductInput, Product>'));
    });

    test('a durable name already ending in UseCase is not doubled', () {
      // zuraffa_codegen#171: the factory used to append the suffix blindly, so
      // a caller passing the class name got `UpdateProductUseCaseUseCase` and
      // `registerUpdateProductUseCaseDurableTask`.
      final out = CodeBuilderFactory.emit(
        UseCaseFactory.durableUseCase(
          name: 'UpdateProductUseCase',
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
      expect(out, isNot(contains('UpdateProductUseCaseUseCase')));
      expect(out, contains('void registerUpdateProductDurableTask('));
      expect(out, isNot(contains('registerUpdateProductUseCaseDurableTask')));
      // The task id is the class name without its suffix, so both spellings of
      // the same use case resume the same task.
      expect(out, contains("taskName: 'UpdateProduct',"));
      expect(out, isNot(contains("taskName: 'UpdateProductUseCase'")));
    });
  });
}
