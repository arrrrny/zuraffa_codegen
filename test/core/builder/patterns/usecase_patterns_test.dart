import 'package:code_builder/code_builder.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/core/builder/patterns/usecase_patterns.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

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

  group('UseCasePatterns.typeReference — Dart 3 records, generic function types and prefixes', () {
    test('a named record type emits and imports its field types', () {
      final ref = UseCasePatterns.typeReference('({String a, Foo b})', const {
        'Foo': 'package:app/foo.dart',
      });
      expect(ref, isA<RecordType>());
      final named = (ref as RecordType).namedFieldTypes['b'];
      expect(named, isNotNull);
      expect(named!.url, 'package:app/foo.dart');
      final out = StringBuffer();
      ref.accept(DartEmitter(), out);
      expect(out.toString(), contains('Foo'));
    });

    test('a positional record type emits its field types', () {
      final ref = UseCasePatterns.typeReference('(int?, String)', const {});
      expect(ref, isA<RecordType>());
      final record = ref as RecordType;
      expect(record.positionalFieldTypes, hasLength(2));
      expect(record.positionalFieldTypes[0].symbol, 'int');
      expect(
        (record.positionalFieldTypes[0] as TypeReference).isNullable,
        isTrue,
      );
      expect(record.positionalFieldTypes[1].symbol, 'String');
      final out = StringBuffer();
      // The repo's real emitter is null-safe (code_builder_factory.dart);
      // a bare DartEmitter drops `?` and would hide a real regression.
      ref.accept(DartEmitter(useNullSafetySyntax: true), out);
      expect(out.toString(), contains('int?'));
      expect(out.toString(), contains('String'));
    });

    test('a generic function type keeps its type parameters', () {
      final ref = UseCasePatterns.typeReference(
        'T Function<T>(T value)',
        const {},
      );
      expect(ref, isA<FunctionType>());
      final fn = ref as FunctionType;
      expect(fn.types.map((t) => t.symbol), ['T']);
      final out = StringBuffer();
      ref.accept(DartEmitter(), out);
      expect(out.toString(), 'T Function<T>(T)');
    });

    test('a generic function type bound is preserved and imported', () {
      final ref = UseCasePatterns.typeReference(
        'T Function<T extends Comparable<T>>(T value)',
        const {'Comparable': 'dart:collection'},
      );
      final fn = ref as FunctionType;
      expect(fn.types.single.symbol, 'T');
      expect((fn.types.single as TypeReference).bound?.url, 'dart:collection');
      final out = StringBuffer();
      ref.accept(DartEmitter(), out);
      expect(out.toString(), contains('extends Comparable'));
    });

    test('an import prefix is preserved on a named type', () {
      final ref = UseCasePatterns.typeReference('pkg.Foo', const {});
      expect((ref as TypeReference).symbol, 'pkg.Foo');
    });

    test('malformed type syntax throws ZfaMisuseError instead of a silent wrong type', () {
      expect(
        () => UseCasePatterns.typeReference('Foo Bar', const {}),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('namedTypesIn reads a record field type', () {
      expect(
        UseCasePatterns.namedTypesIn('({String a, Foo b})'),
        contains('Foo'),
      );
    });
  });
}
