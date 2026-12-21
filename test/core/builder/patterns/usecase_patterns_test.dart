import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';

String emit(Method method) => CodeBuilderFactory.emit(
  Class(
    (b) => b
      ..name = 'Contract'
      ..abstract = true
      ..modifier = ClassModifier.interface
      ..methods.add(method),
  ),
);

void main() {
  group('UseCasePatterns — call methods for the three use-case archetypes', () {
    test('use returns Future<Out> (cancellation owned by the kernel call)', () {
      final out = emit(
        UseCasePatterns.executeMethod('Cart', 'AddToCart', UseCaseKind.use),
      );
      expect(out, contains('Future<Cart> execute('));
      expect(out, isNot(contains('Result<Cart, AppFailure>')));
      expect(out, contains('AddToCart intent'));
      expect(out, contains('ZfaContext ctx'));
    });

    test('sync returns the output value synchronously', () {
      final out = emit(
        UseCasePatterns.executeMethod('bool', 'Validate', UseCaseKind.sync),
      );
      expect(out, contains('bool execute('));
      expect(out, isNot(contains('Result<bool, AppFailure>')));
      expect(out, isNot(contains('Future<bool>')));
      expect(out, contains('Validate intent'));
    });

    test('watch returns a Stream of Out', () {
      final out = emit(
        UseCasePatterns.executeMethod('Cart', 'WatchCart', UseCaseKind.watch),
      );
      expect(out, contains('Stream<Cart>'));
      expect(out, contains('WatchCart intent'));
      expect(out, contains('ZfaContext ctx'));
    });

    test(
      'returnType maps use to Future, sync to the value, watch to a Stream',
      () {
        final use = UseCasePatterns.returnType('Cart', UseCaseKind.use);
        expect(use.symbol, 'Future');
        final sync = UseCasePatterns.returnType('bool', UseCaseKind.sync);
        expect(sync.symbol, 'bool');
        final watch = UseCasePatterns.returnType('Cart', UseCaseKind.watch);
        expect(watch.symbol, 'Stream');
      },
    );

    test('baseType names the matching v8 kernel archetype', () {
      expect(
        (UseCasePatterns.baseType(
          'Cart',
          'Add',
          UseCaseKind.use,
        ) as TypeReference).symbol,
        'ZfaUseCase',
      );
      expect(
        (UseCasePatterns.baseType(
          'bool',
          'Validate',
          UseCaseKind.sync,
        ) as TypeReference).symbol,
        'ZfaSyncUseCase',
      );
      expect(
        (UseCasePatterns.baseType(
          'Cart',
          'Watch',
          UseCaseKind.watch,
        ) as TypeReference).symbol,
        'ZfaStreamUseCase',
      );
    });

    test('the context parameter is always last', () {
      final method = UseCasePatterns.executeMethod(
        'Cart',
        'Add',
        UseCaseKind.use,
      );
      expect(method.requiredParameters.last.name, 'ctx');
    });

    test('typeImports reach the execute return and parameters', () {
      // zuraffa_codegen#486: without these references the emitted ephemeral
      // use case named types it never imported.
      final out = emit(
        UseCasePatterns.executeMethod(
          'Cart',
          'AddToCart',
          UseCaseKind.use,
          typeImports: const {
            'Cart': 'package:app/cart.dart',
            'AddToCart': 'package:app/intents.dart',
          },
        ),
      );
      expect(out, contains("import 'package:app/cart.dart';"));
      expect(out, contains("import 'package:app/intents.dart';"));
      expect(out, contains('Future<Cart> execute(AddToCart intent'));
    });

    test('background returns Future<Out> over the background archetype', () {
      // zuraffa_codegen#1326: the consumer's telemetry sink is a
      // ZfaBackgroundUseCase, and no kind named it.
      final out = emit(
        UseCasePatterns.executeMethod(
          'void',
          'RecordScanTelemetry',
          UseCaseKind.background,
        ),
      );
      expect(out, contains('Future<void> execute('));
      expect(
        (UseCasePatterns.baseType(
          'void',
          'RecordScanTelemetry',
          UseCaseKind.background,
        ) as TypeReference).symbol,
        'ZfaBackgroundUseCase',
      );
      expect(
        UseCasePatterns.returnType('void', UseCaseKind.background).symbol,
        'Future',
      );
    });

    test('plain declares no archetype base', () {
      // zuraffa_codegen#1326: a consumer class that extends nothing.
      expect(
        UseCasePatterns.baseType(
          'ReceiptVerdict',
          'VerifyReceipt',
          UseCaseKind.plain,
        ),
        isNull,
      );
    });

    test('typeImports reach the base type arguments', () {
      final base = UseCasePatterns.baseType(
        'Cart',
        'Add',
        UseCaseKind.use,
        typeImports: const {
          'Cart': 'package:app/cart.dart',
          'Add': 'package:app/intents.dart',
        },
      ) as TypeReference;
      expect(base.types.map((type) => type.url).toList(), [
        'package:app/intents.dart',
        'package:app/cart.dart',
      ]);
    });
  });

  group('UseCasePatterns.typeReference', () {
    test('a named type carries its import', () {
      final ref = UseCasePatterns.typeReference('Cart', const {
        'Cart': 'package:app/cart.dart',
      });
      expect(ref, isA<TypeReference>());
      expect(ref.url, 'package:app/cart.dart');
    });

    test('a generic type resolves each argument', () {
      final ref = UseCasePatterns.typeReference(
        'Future<Result<Receipt, AppFailure>>',
        const {'Receipt': 'package:app/receipt.dart'},
      );
      final out = StringBuffer();
      ref.accept(DartEmitter(), out);
      expect(out.toString(), 'Future<Result<Receipt,AppFailure>>');
    });

    test('a function type keeps its shape and imports what it names', () {
      // zuraffa_codegen#1326: the telemetry sink is
      // `void Function(RecordScanTelemetryIntent event)`.
      final ref = UseCasePatterns.typeReference(
        'void Function(RecordScanTelemetryIntent event)',
        const {'RecordScanTelemetryIntent': 'package:app/intents.dart'},
      );
      expect(ref, isA<FunctionType>());
      final out = StringBuffer();
      ref.accept(DartEmitter(), out);
      expect(out.toString(), 'void Function(RecordScanTelemetryIntent)');
      expect(
        (ref as FunctionType).requiredParameters.single.url,
        'package:app/intents.dart',
      );
    });

    test('namedTypesIn reads every type a source names', () {
      expect(
        UseCasePatterns.namedTypesIn(
          'void Function(RecordScanTelemetryIntent event)',
        ),
        {'RecordScanTelemetryIntent'},
      );
      expect(
        UseCasePatterns.namedTypesIn(
          'Future<Result<VerifiedReceipt, AppFailure>>',
        ),
        {'Future', 'Result', 'VerifiedReceipt', 'AppFailure'},
      );
      expect(UseCasePatterns.namedTypesIn('int'), {'int'});
    });
  });
}
