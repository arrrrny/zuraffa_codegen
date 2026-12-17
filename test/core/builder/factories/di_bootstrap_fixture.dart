import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_factory.dart';

/// The two-use-case bootstrap spec shared by the emitter part tests.
const DiBootstrapSpec demoBootstrapSpec = DiBootstrapSpec(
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
      importUris: <String>['package:my_app/domain/sync_catalog_intent.dart'],
    ),
  ],
  externalDependencies: <String, String>{'paymentGateway': 'PaymentGateway'},
);
