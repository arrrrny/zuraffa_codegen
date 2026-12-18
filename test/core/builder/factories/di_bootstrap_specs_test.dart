/// Pairs with `lib/src/core/builder/factories/di_bootstrap_specs.dart`.
///
/// The generated contract suite
/// (`test/contracts/src/core/builder/factories/di_bootstrap_specs_zorphy_contract_test.dart`)
/// covers the archetypes' generated surface; this file covers what the split
/// itself owns: the derived-name extension, the collection snapshotting
/// `fromTrusted` promises, the wire round trip, and the invariant the split
/// exists for — the regenerated part resolves in a library that imports no
/// `code_builder` (zuraffa_codegen#1012).
library;

import 'dart:io';

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_specs.dart';

void main() {
  group('DurableUseCaseBindingNames', () {
    test('derives the class, register helper and task name', () {
      const binding = DurableUseCaseBindingSpec(
        useCaseName: 'UpdateProductUseCase',
        fieldName: 'updateProductUseCase',
        importUri: 'package:app/update_product.dart',
      );
      expect(binding.useCaseClassName, 'UpdateProductUseCase');
      expect(binding.taskName, 'UpdateProduct');
      expect(binding.registerFunctionName, 'registerUpdateProductDurableTask');
    });

    test(
      'a bare spelling names the same class and task as the suffixed one',
      () {
        const bare = DurableUseCaseBindingSpec(
          useCaseName: 'UpdateProduct',
          fieldName: 'updateProduct',
          importUri: 'package:app/update_product.dart',
        );
        expect(bare.useCaseClassName, 'UpdateProductUseCase');
        expect(bare.taskName, 'UpdateProduct');
        expect(bare.registerFunctionName, 'registerUpdateProductDurableTask');
      },
    );
  });

  group('the spec constructors', () {
    test('fromTrusted snapshots every collection', () {
      final args = <String, String>{'repo': 'productRepository'};
      final binding = DurableUseCaseBindingSpec.fromTrusted(
        useCaseName: 'UpdateProduct',
        fieldName: 'updateProduct',
        importUri: 'package:app/update_product.dart',
        constructorArgs: args,
      );
      args['extra'] = 'mutated after construction';
      expect(binding.constructorArgs, <String, String>{
        'repo': 'productRepository',
      });
      expect(
        () => binding.constructorArgs['mutated'] = 'rejected',
        throwsUnsupportedError,
      );

      final uris = <String>['package:app/a.dart'];
      final intent = SupervisedIntentBindingSpec.fromTrusted(
        intentName: 'CheckoutIntent',
        intentType: 'CheckoutIntent',
        outputType: 'Receipt',
        useCaseParamName: 'checkout',
        useCaseType: 'CheckoutUseCase',
        importUris: uris,
      );
      uris.add('package:app/b.dart');
      expect(intent.importUris, <String>['package:app/a.dart']);
      expect(
        () => intent.importUris.add('package:app/c.dart'),
        throwsUnsupportedError,
      );
    });

    test('the wire round trip preserves every field', () {
      const reaction = ReactionBindingSpec(
        inputType: 'OrderPlaced',
        outputType: 'OrderConfirmed',
        reactionId: 'confirm-order',
        toIntent: 'ConfirmOrder(event.id)',
        importUri: 'package:app/orders.dart',
        maxDepth: 3,
        retryKey: 'event.id',
      );
      final decoded = ReactionBindingSpec.fromWire(
        reaction.toWire(),
        mode: ZorphyWireMode.strict,
      );
      expect(decoded.isOk, isTrue);
      expect(decoded.getOrThrow(), reaction);
    });
  });

  group('the regenerated part', () {
    File spec() =>
        File('lib/src/core/builder/factories/di_bootstrap_specs.dart');
    File part() =>
        File('lib/src/core/builder/factories/di_bootstrap_specs.zorphy.dart');

    test('belongs to a library that imports no code_builder', () {
      expect(
        spec().readAsStringSync(),
        isNot(contains("import 'package:code_builder")),
      );
      expect(
        part().readAsStringSync(),
        contains("part of 'di_bootstrap_specs.dart';"),
      );
    });

    test('declares the three value types and their descriptors', () {
      final source = part().readAsStringSync();
      for (final name in <String>[
        'DurableUseCaseBindingSpec',
        'SupervisedIntentBindingSpec',
        'ReactionBindingSpec',
      ]) {
        expect(source, contains('final class $name'));
        expect(source, contains('final class _${name}Descriptor'));
      }
    });

    test('keeps the descriptor rows on zorphy generic Field', () {
      // The 8.0.0-dev.48 break: the regenerated part emitted zorphy's generic
      // `Field<A, B>` rows into a library where code_builder's non-generic
      // `Field` won. Here the bare name is zorphy's, so every row resolves.
      final source = part().readAsStringSync();
      expect(source, contains('List<Field<'));
      expect(source, contains('Field<ReactionBindingSpec, Object?>('));
    });
  });
}
