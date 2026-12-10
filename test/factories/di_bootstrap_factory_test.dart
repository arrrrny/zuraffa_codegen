import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/factories/di_bootstrap_factory.dart';

const _twoTaskSpec = DiBootstrapSpec(
  className: 'ZuraffaBootstrap',
  durableUseCases: <DurableUseCaseBindingSpec>[
    DurableUseCaseBindingSpec(
      useCaseName: 'CheckoutOrder',
      fieldName: 'checkoutOrder',
      importUri: 'package:my_app/application/checkout_order_usecase.dart',
      constructorArgs: <String, String>{'paymentGateway': 'paymentGateway'},
    ),
    DurableUseCaseBindingSpec(
      useCaseName: 'FulfillShipment',
      fieldName: 'fulfillShipment',
      importUri: 'package:my_app/application/fulfill_shipment_usecase.dart',
    ),
  ],
  supervisedIntents: <SupervisedIntentBindingSpec>[
    SupervisedIntentBindingSpec(
      intentName: 'SyncCatalogIntent',
      intentType: 'SyncCatalogIntent',
      outputType: 'int',
      useCaseParamName: 'syncCatalogUseCase',
      useCaseType: 'ZfaUseCase<SyncCatalogIntent, int>',
      replaySafe: true,
      importUris: <String>['package:my_app/domain/sync_catalog_intent.dart'],
    ),
  ],
  externalDependencies: <String, String>{'paymentGateway': 'PaymentGateway'},
);

void main() {
  group('DiBootstrapFactory (#106)', () {
    test('emits syntactically valid ZuraffaBootstrap wiring storage, registry, '
        'idempotency, supervisor and recovery', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(_twoTaskSpec);

      final parsed = parseString(content: emitted);
      expect(parsed.errors, isEmpty);

      final classes = parsed.unit.declarations.whereType<ClassDeclaration>();
      expect(classes.single.namePart.typeName.lexeme, 'ZuraffaBootstrap');

      // Exhaustive sealed ZfaPersistenceDescriptor wiring.
      expect(
        emitted,
        contains('case FileWalPersistenceDescriptor(:final directoryPath):'),
      );
      expect(emitted, contains('JsonlDurableStorage.open(jsonlFile)'));
      expect(emitted, contains('case SqlitePersistenceDescriptor():'));
      expect(emitted, contains('SqliteDurableStorage.open(dbFile)'));
      expect(emitted, contains('case InMemoryPersistenceDescriptor():'));
      expect(
        emitted,
        contains('case HiveCePersistenceDescriptor(:final boxName):'),
      );

      // Durable task registration and the completeness gate. The const list
      // is asserted whitespace-tolerantly: `dart format` wraps it across
      // lines once it exceeds the page width, and the shape test must pin
      // the declared names, not the formatter's line breaking.
      expect(
        emitted,
        matches(
          RegExp(
            r'static const List<String> expectedDurableTaskNames = '
            r'<String>\[\s*["\x27]CheckoutOrder["\x27],\s*'
            r'["\x27]FulfillShipment["\x27],?\s*\];',
          ),
        ),
      );
      expect(
        emitted,
        contains(
          'registerCheckoutOrderDurableTask(taskRegistry, checkoutOrder);',
        ),
      );
      expect(
        emitted,
        contains(
          'registerFulfillShipmentDurableTask(taskRegistry, '
          'fulfillShipment);',
        ),
      );
      expect(
        emitted,
        contains('verifyTaskRegistryCompleteness(registeredTaskNames);'),
      );

      // Idempotency TTL sweep, supervised intent binding, WAL recovery and
      // the task resume sweep.
      expect(emitted, contains('idempotencyStore.compactOlderThan('));
      expect(emitted, contains("intentName: 'SyncCatalogIntent'"));
      expect(emitted, contains('replaySafe: true'));
      expect(emitted, contains('supervisor.recover(effectiveContext)'));
      expect(emitted, contains('taskRunner.resumeAll('));

      // Storage lock cleanup on initialization error and dispose().
      expect(emitted, contains('await closeStorage();'));
      expect(emitted, contains('await _closeStorage();'));

      // Never emits `Impl`.
      expect(emitted, isNot(contains('Impl')));
    });

    test(
      'a suffixed useCaseName binds one class, one helper, one task name',
      () {
        // zuraffa_codegen#171: this spec used to concatenate both names, so a
        // binding built from the class-name spelling emitted
        // `UpdateProductUseCaseUseCase` and `registerUpdateProductUseCaseDurableTask`
        // — neither of which `usecases/update_product.dart` declares.
        const suffixed = DiBootstrapSpec(
          className: 'ZuraffaBootstrap',
          durableUseCases: <DurableUseCaseBindingSpec>[
            DurableUseCaseBindingSpec(
              useCaseName: 'UpdateProductUseCase',
              fieldName: 'updateProduct',
              importUri: 'package:my_app/usecases/update_product.dart',
            ),
          ],
        );
        final emitted = const DiBootstrapFactory().emitBootstrap(suffixed);

        expect(parseString(content: emitted).errors, isEmpty);
        expect(
          emitted,
          contains('final updateProduct = UpdateProductUseCase('),
        );
        expect(
          emitted,
          contains(
            'registerUpdateProductDurableTask(taskRegistry, updateProduct);',
          ),
        );
        expect(
          emitted,
          matches(
            RegExp(
              r'static const List<String> expectedDurableTaskNames = '
              r'<String>\[\s*["\x27]UpdateProduct["\x27],?\s*\];',
            ),
          ),
        );
        expect(emitted, contains("registeredTaskNames.add('UpdateProduct');"));
        expect(emitted, isNot(contains('UpdateProductUseCaseUseCase')));
        expect(
          emitted,
          isNot(contains('registerUpdateProductUseCaseDurableTask')),
        );
      },
    );

    test('threads an optional ownerId into the emitted initialize, defaulting '
        'to this process id', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(_twoTaskSpec);

      expect(emitted, contains('String? ownerId'));
      expect(emitted, contains('ownerId: ownerId ?? pid.toString()'));
    });

    test('emits empty expectedDurableTaskNames with no durable use cases', () {
      final emitted = const DiBootstrapFactory().emitBootstrap(
        const DiBootstrapSpec(),
      );

      final parsed = parseString(content: emitted);
      expect(parsed.errors, isEmpty);
      expect(
        emitted,
        matches(
          RegExp(
            r'static const List<String> expectedDurableTaskNames = '
            r'<String>\[\s*\];',
          ),
        ),
      );
    });
  });
}
