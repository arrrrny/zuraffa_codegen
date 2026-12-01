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
    test(
      'use returns Future<Result<Out, AppFailure>> and takes the intent',
      () {
        final out = emit(
          UseCasePatterns.executeMethod('Cart', 'AddToCart', UseCaseKind.use),
        );
        expect(out, contains('Future<Result<Cart, AppFailure>> execute('));
        expect(out, contains('AddToCart intent'));
        expect(out, contains('ZfaContext ctx'));
      },
    );

    test('sync returns a synchronous Result', () {
      final out = emit(
        UseCasePatterns.executeMethod('bool', 'Validate', UseCaseKind.sync),
      );
      expect(out, contains('Result<bool, AppFailure> execute('));
      expect(out, isNot(contains('Future<Result<bool, AppFailure>>')));
      expect(out, contains('Validate intent'));
    });

    test('watch returns a ZfaReadonlySignal of Out', () {
      final out = emit(
        UseCasePatterns.executeMethod('Cart', 'WatchCart', UseCaseKind.watch),
      );
      expect(out, contains('ZfaReadonlySignal<Cart>'));
      expect(out, contains('WatchCart intent'));
      expect(out, contains('ZfaContext ctx'));
    });

    test(
      'returnType maps use and sync to a Future/Result and watch to a signal',
      () {
        final use =
            UseCasePatterns.returnType('Cart', UseCaseKind.use)
                as TypeReference;
        expect(use.symbol, 'Future');
        final sync =
            UseCasePatterns.returnType('bool', UseCaseKind.sync)
                as TypeReference;
        expect(sync.symbol, 'Result');
        final watch =
            UseCasePatterns.returnType('Cart', UseCaseKind.watch)
                as TypeReference;
        expect(watch.symbol, 'ZfaReadonlySignal');
      },
    );

    test('baseType names the matching kernel archetype', () {
      expect(
        (UseCasePatterns.baseType('Cart', 'Add', UseCaseKind.use)
                as TypeReference)
            .symbol,
        'UseCase',
      );
      expect(
        (UseCasePatterns.baseType('bool', 'Validate', UseCaseKind.sync)
                as TypeReference)
            .symbol,
        'SyncUseCase',
      );
      expect(
        (UseCasePatterns.baseType('Cart', 'Watch', UseCaseKind.watch)
                as TypeReference)
            .symbol,
        'WatchUseCase',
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
  });
}
