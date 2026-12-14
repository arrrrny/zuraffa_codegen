import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_specs.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

void main() {
  group('DurableUseCaseFactory', () {
    test('emits the durable class, its phases and the registry helper', () {
      final out = CodeBuilderFactory.emit(
        DurableUseCaseFactory.durableUseCase(
          name: 'UpdateProduct',
          inputType: 'UpdateProductInput',
          outputType: 'Product',
          version: 2,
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
      expect(out, contains('class UpdateProductUseCase'));
      expect(
        out,
        contains('extends ZfaDurableUseCase<UpdateProductInput, Product>'),
      );
      expect(out, contains('ZfaTaskPhase'));
      expect(out, contains('registerUpdateProductDurableTask'));
      expect(out, contains('_productRepository.update('));
    });

    test('a fan-out phase emits the lineage pair and a child hydrator', () {
      final out = CodeBuilderFactory.emit(
        DurableUseCaseFactory.durableUseCase(
          name: 'ShipOrder',
          inputType: 'ShipIntent',
          outputType: 'ShipReceipt',
          version: 1,
          identityFields: const ['orderId'],
          dependencies: const ['ShipRepository'],
          phases: const [
            DurablePhase(
              name: 'ship',
              inputType: 'ShipIntent',
              outputType: 'ShipReceipt',
              serviceField: '_shipRepository',
              executeMethod: 'aggregate',
              fanOut: DurableFanOut(
                childMapMethod: 'children',
                childInputType: 'ShipIntent',
                childOutputType: 'ShipReceipt',
              ),
            ),
          ],
        ),
      );
      expect(out, contains('return _buildTask(input);'));
      expect(out, contains('buildChildTask'));
      expect(out, contains('parentId: parentId'));
      expect(out, contains('childKey: childKey'));
    });

    test('a phase naming no injected dependency is refused', () {
      expect(
        () => DurableUseCaseFactory.durableUseCase(
          name: 'UpdateProduct',
          inputType: 'UpdateProductInput',
          outputType: 'Product',
          version: 1,
          identityFields: const ['id'],
          dependencies: const ['ProductRepository', 'OrderRepository'],
          phases: const [
            DurablePhase(
              name: 'execute',
              inputType: 'UpdateProductInput',
              outputType: 'Product',
              serviceField: 'missingRepository',
              executeMethod: 'update',
            ),
          ],
        ),
        throwsA(isA<ZfaMisuseError>()),
      );
    });
  });
}
