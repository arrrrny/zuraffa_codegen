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
      // The rebuilt child is the SAME declaration at a lineage id: a child
      // that declares a retry schedule must not lose it (issue #1363).
      expect(out, contains('retryPolicy: child.retryPolicy,'));
    });

    test('identity entries are wire-normalized and null-safe', () {
      final out = CodeBuilderFactory.emit(
        DurableUseCaseFactory.durableUseCase(
          name: 'Scrape',
          inputType: 'ScrapeIntent',
          outputType: 'ScrapeReceipt',
          version: 1,
          identityFields: const ['target', 'maybeTarget', 'mode', 'plain'],
          dependencies: const ['ScrapeRepository'],
          phases: const [
            DurablePhase(
              name: 'fetch',
              inputType: 'ScrapeIntent',
              outputType: 'ScrapeReceipt',
              serviceField: '_scrapeRepository',
              executeMethod: 'fetch',
            ),
          ],
        ),
      );
      // A @ZorphyValue / Enum identity value has no JSON form of its own:
      // every entry goes through the one wire normalizer, which also keeps a
      // nullable identity field null instead of calling a member on null.
      expect(out, contains("'target': _zfaIdentityWireValue(input.target),"));
      expect(
        out,
        contains("'maybeTarget': _zfaIdentityWireValue(input.maybeTarget),"),
      );
      expect(out, contains("'mode': _zfaIdentityWireValue(input.mode),"));
      expect(out, contains("'plain': _zfaIdentityWireValue(input.plain),"));
      expect(
        out,
        contains('static Object? _zfaIdentityWireValue(Object? value)'),
      );
      expect(out, contains('final Enum enumValue => enumValue.name,'));
      expect(
        out,
        contains('final ZorphyWireEncodable encodable => encodable.toWire(),'),
      );
      // A collection identity is legal, and its elements need the same
      // normalization as a top-level value: `zfaCanonicalJson` understands a
      // List, not a Set, and never looks inside an unnormalized element.
      expect(out, contains('final Map<Object?, Object?> map =>'));
      expect(out, contains('_zfaIdentityWireValue(entry.value)'));
      expect(out, contains('final Iterable<Object?> values =>'));
      expect(
        out,
        contains('for (final value in values) _zfaIdentityWireValue(value),'),
      );
      expect(
        out.indexOf('final Map<Object?, Object?> map'),
        lessThan(out.indexOf('final Iterable<Object?> values')),
      );
      expect(out, contains('final Object? other => other,'));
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
