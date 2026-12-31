import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_specs.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_usecase_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/usecase_template_specs.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

/// Counts [needle] occurrences in [source] (emitted-shape assertions).
int _count(String source, String needle) => source.split(needle).length - 1;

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

    test('a task without a fan-out phase still emits lineage', () {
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

      expect(out, contains('return _buildTask(input);'));
      expect(
        out,
        contains('ZfaTask<UpdateProductInput, Product> buildChildTask('),
      );
      expect(
        out,
        contains(
          'return _buildTask(input, parentId: parentId, childKey: childKey);',
        ),
      );
      expect(out, contains('parentId: parentId,'));
      expect(out, contains('childKey: childKey,'));
      expect(out, contains('buildTask: useCase.buildTask,'));
      expect(out, contains('buildChildTask: useCase.buildChildTask,'));
    });

    test('task and phase codecs replace every hardcoded default', () {
      final out = CodeBuilderFactory.emit(
        DurableUseCaseFactory.durableUseCase(
          name: 'Scrape',
          inputType: 'ScrapeIntent',
          outputType: 'Object?',
          version: 1,
          identityFields: const ['id'],
          dependencies: const ['ScrapeDecl'],
          decodeInitialInput: const DurableCodec('decodeIntent'),
          encodeInitialInput: const DurableCodec('encodeIntent'),
          decodeFinalOutput: const DurableCodec(
            'decodeFinal',
            receiver: '_scrapeDecl',
          ),
          phases: const [
            DurablePhase(
              name: 'project',
              inputType: 'ScrapeIntent',
              outputType: 'Object?',
              serviceField: '_scrapeDecl',
              executeMethod: 'project',
              decodeInput: DurableCodec('decodeIntent'),
              encodeInput: DurableCodec('encodeIntent'),
              decodeOutput: DurableCodec(
                'decodeProject',
                receiver: '_scrapeDecl',
              ),
              encodeOutput: DurableCodec(
                'encodeProject',
                receiver: '_scrapeDecl',
              ),
            ),
          ],
        ),
      );
      final flat = out.replaceAll(RegExp(r'\s+'), ' ');

      expect(flat, contains('decodeInput: (wire) => decodeIntent(wire)'));
      expect(flat, contains('encodeInput: (value) => encodeIntent(value)'));
      expect(
        flat,
        contains(
          'decodeOutput: (wire) => _scrapeDecl.decodeProject(input, wire)',
        ),
      );
      expect(
        flat,
        contains(
          'encodeOutput: (value) => _scrapeDecl.encodeProject(input, value)',
        ),
      );
      expect(
        flat,
        contains('encodeInitialInput: (value) => encodeIntent(value)'),
      );
      expect(
        flat,
        contains(
          'decodeFinalOutput: (wire) => _scrapeDecl.decodeFinal(input, wire)',
        ),
      );
      expect(
        flat,
        contains('decodeInitialInput: (wire) => decodeIntent(wire)'),
      );
      expect(out, isNot(contains('Object?.fromWire')));
      expect(out, isNot(contains('(value) => value.toWire()')));
    });

    test('a top-level codec is imported from its declaring library', () {
      final out = CodeBuilderFactory.emit(
        DurableUseCaseFactory.durableUseCase(
          name: 'Scrape',
          inputType: 'ScrapeIntent',
          outputType: 'Receipt',
          version: 1,
          identityFields: const ['id'],
          dependencies: const ['ScrapeRepository'],
          decodeFinalOutput: const DurableCodec(
            'decodeReceipt',
            importUri: 'codecs.dart',
          ),
          phases: const [
            DurablePhase(
              name: 'fetch',
              inputType: 'ScrapeIntent',
              outputType: 'Receipt',
              serviceField: '_scrapeRepository',
              executeMethod: 'fetch',
              executeWrapper: null,
            ),
          ],
        ),
      );
      final flat = out.replaceAll(RegExp(r'\s+'), ' ');

      expect(out, contains("import 'codecs.dart';"));
      expect(
        flat,
        contains('decodeFinalOutput: (wire) => decodeReceipt(wire)'),
      );
    });

    test('a non-wire output type without a codec is refused', () {
      expect(
        () => DurableUseCaseFactory.durableUseCase(
          name: 'Dynamic',
          inputType: 'DynamicIntent',
          outputType: 'Object?',
          version: 1,
          identityFields: const ['id'],
          dependencies: const ['DynamicDecl'],
          phases: const [
            DurablePhase(
              name: 'run',
              inputType: 'DynamicIntent',
              outputType: 'Object?',
              serviceField: '_dynamicDecl',
              executeMethod: 'run',
            ),
          ],
        ),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.fixHint,
            'fixHint',
            contains('decodeOutput on @ZfaPhase "run"'),
          ),
        ),
      );
    });

    test(
      'a phase output typed as a non-wire SDK type is refused without a codec',
      () {
        // Issue #2290: these six built-ins were missing from
        // _nonWireTypeNames, so a phase output of one without a custom codec
        // emitted uncompilable `<Type>.fromWire(...)`. (The issue also names
        // Function/void/dynamic; they are refused today by dartReservedWords.)
        const blocked = <String>[
          'BigInt',
          'Uint8List',
          'Record',
          'FutureOr',
          'StreamSubscription',
          'Completer',
        ];
        for (final type in blocked) {
          expect(
            () => DurableUseCaseFactory.durableUseCase(
              name: 'Run',
              inputType: 'RunInput',
              outputType: 'RunReceipt',
              version: 1,
              identityFields: const ['id'],
              dependencies: const ['RunRepository'],
              phases: [
                DurablePhase(
                  name: 'run',
                  inputType: 'RunInput',
                  outputType: type,
                  serviceField: '_runRepository',
                  executeMethod: 'execute',
                ),
              ],
            ),
            throwsA(
              isA<ZfaMisuseError>().having(
                (error) => error.fixHint,
                'fixHint',
                allOf(
                  contains('decodeOutput on @ZfaPhase "run"'),
                  contains(type),
                ),
              ),
            ),
            reason: 'phase output "$type" without a codec must be refused',
          );
        }
      },
    );

    test('a phase output typed as a non-wire SDK type is allowed with a codec', () {
      // Negative control for the refusal above: AC1 refuses "without a custom
      // codec", so a method codec on the output sidesteps the default codec and
      // BigInt must still be accepted.
      final out = CodeBuilderFactory.emit(
        DurableUseCaseFactory.durableUseCase(
          name: 'Run',
          inputType: 'RunInput',
          outputType: 'BigInt',
          decodeFinalOutput: const DurableCodec(
            'decodeBigInt',
            receiver: '_runRepository',
          ),
          version: 1,
          identityFields: const ['id'],
          dependencies: const ['RunRepository'],
          phases: [
            DurablePhase(
              name: 'run',
              inputType: 'RunInput',
              outputType: 'BigInt',
              serviceField: '_runRepository',
              executeMethod: 'execute',
              decodeOutput: const DurableCodec(
                'decodeBigInt',
                receiver: '_runRepository',
              ),
              encodeOutput: const DurableCodec(
                'encodeBigInt',
                receiver: '_runRepository',
              ),
            ),
          ],
        ),
      );
      final flat = out.replaceAll(RegExp(r'\s+'), ' ');
      expect(flat, contains('_runRepository.decodeBigInt(input, wire)'));
      expect(flat, contains('_runRepository.encodeBigInt(input, value)'));
    });
    test(
      'a durableGuard overlapping a declared dependency is not duplicated',
      () {
        // Issue #2212: the guard injects ZfaIdempotencyStore and ZfaWalJournal;
        // when the consumer declared them as dependencies, the old code emitted
        // each twice as a field and constructor parameter.
        final out = CodeBuilderFactory.emit(
          DurableUseCaseFactory.durableUseCase(
            name: 'ShipOrder',
            inputType: 'ShipIntent',
            outputType: 'ShipReceipt',
            version: 1,
            identityFields: const ['id'],
            dependencies: const [
              'ShippingRepository',
              'ZfaIdempotencyStore',
              'ZfaWalJournal',
            ],
            phases: const [
              DurablePhase(
                name: 'ship',
                inputType: 'ShipIntent',
                outputType: 'ShipReceipt',
                serviceField: '_shippingRepository',
                executeMethod: 'ship',
              ),
            ],
            durableGuard: const UseCaseDurableGuardSpec(),
          ),
        );
        // Each overlapping kernel dependency is declared once: one field, one
        // constructor parameter — not duplicated by the guard.
        expect(
          _count(out, 'final ZfaIdempotencyStore _zfaIdempotencyStore'),
          1,
        );
        expect(_count(out, 'this._zfaIdempotencyStore'), 1);
        expect(_count(out, 'final ZfaWalJournal _zfaWalJournal'), 1);
        expect(_count(out, 'this._zfaWalJournal'), 1);
      },
    );

    test(
      'a durableGuard without overlap still injects its kernel fields once',
      () {
        // Negative control: with no overlapping dependency the guard's own two
        // fields are still declared exactly once each.
        final out = CodeBuilderFactory.emit(
          DurableUseCaseFactory.durableUseCase(
            name: 'ShipOrder',
            inputType: 'ShipIntent',
            outputType: 'ShipReceipt',
            version: 1,
            identityFields: const ['id'],
            dependencies: const ['ShippingRepository'],
            phases: const [
              DurablePhase(
                name: 'ship',
                inputType: 'ShipIntent',
                outputType: 'ShipReceipt',
                serviceField: '_shippingRepository',
                executeMethod: 'ship',
              ),
            ],
            durableGuard: const UseCaseDurableGuardSpec(),
          ),
        );
        expect(
          _count(out, 'final ZfaIdempotencyStore _zfaIdempotencyStore'),
          1,
        );
        expect(_count(out, 'this._zfaIdempotencyStore'), 1);
        expect(_count(out, 'final ZfaWalJournal _zfaWalJournal'), 1);
        expect(_count(out, 'this._zfaWalJournal'), 1);
      },
    );
  });
}
