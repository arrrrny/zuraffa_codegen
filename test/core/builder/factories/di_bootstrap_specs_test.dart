/// Pairs with `lib/src/core/builder/factories/di_bootstrap_specs.dart`.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/di_bootstrap_specs.dart';

void main() {
  group('DurableUseCaseBindingSpec', () {
    const spec = DurableUseCaseBindingSpec(
      useCaseName: 'OrderCheckoutUseCase',
      fieldName: 'orderCheckout',
      importUri: 'order_checkout_use_case.dart',
    );

    test('mirrors the spec constructor and defaults the argument map', () {
      expect(spec.useCaseName, 'OrderCheckoutUseCase');
      expect(spec.fieldName, 'orderCheckout');
      expect(spec.importUri, 'order_checkout_use_case.dart');
      expect(spec.constructorArgs, isEmpty);
    });

    test('fromTrusted snapshots the argument map it is handed', () {
      final args = <String, String>{'clock': 'ZfaClock()'};
      final trusted = DurableUseCaseBindingSpec.fromTrusted(
        useCaseName: 'OrderCheckoutUseCase',
        fieldName: 'orderCheckout',
        importUri: 'order_checkout_use_case.dart',
        constructorArgs: args,
      );

      args['late'] = 'true';

      expect(trusted.constructorArgs, <String, String>{'clock': 'ZfaClock()'});
      expect(
        () => trusted.constructorArgs['late'] = 'true',
        throwsUnsupportedError,
      );
    });

    test('is a value: equality follows its fields', () {
      const same = DurableUseCaseBindingSpec(
        useCaseName: 'OrderCheckoutUseCase',
        fieldName: 'orderCheckout',
        importUri: 'order_checkout_use_case.dart',
      );
      final other = spec.copyWith(fieldName: 'other');

      expect(spec, equals(same));
      expect(spec.hashCode, equals(same.hashCode));
      expect(spec, isNot(equals(other)));
      expect(other.fieldName, 'other');
      expect(other.useCaseName, 'OrderCheckoutUseCase');
    });

    test('descriptor reads a field by path and refuses an unknown one', () {
      final descriptor = DurableUseCaseBindingSpec.descriptor;
      final field = descriptor.fieldByPath('useCaseName');

      expect(descriptor.typeName, 'DurableUseCaseBindingSpec');
      expect(descriptor.fieldByPath('missing'), isNull);
      expect(field?.name, 'useCaseName');
      expect(field?.getValue?.call(spec), 'OrderCheckoutUseCase');
    });
  });

  group('SupervisedIntentBindingSpec', () {
    test('defaults its import list to empty and snapshots it when trusted', () {
      const spec = SupervisedIntentBindingSpec(
        intentName: 'CheckoutIntent',
        intentType: 'CheckoutRequested',
        outputType: 'CheckoutAccepted',
        useCaseParamName: 'orderCheckout',
        useCaseType: 'OrderCheckoutUseCase',
      );
      expect(spec.importUris, isEmpty);

      final uris = <String>['a.dart'];
      final trusted = SupervisedIntentBindingSpec.fromTrusted(
        intentName: 'CheckoutIntent',
        intentType: 'CheckoutRequested',
        outputType: 'CheckoutAccepted',
        useCaseParamName: 'orderCheckout',
        useCaseType: 'OrderCheckoutUseCase',
        importUris: uris,
      );
      uris.add('b.dart');

      expect(trusted.importUris, <String>['a.dart']);
      expect(() => trusted.importUris.add('b.dart'), throwsUnsupportedError);
    });
  });

  group('ReactionBindingSpec', () {
    const spec = ReactionBindingSpec(
      inputType: 'CheckoutAccepted',
      outputType: 'ReceiptIssued',
      reactionId: 'receipt',
      toIntent: 'IssueReceipt(event.payload)',
      importUri: 'receipt_use_case.dart',
    );

    test('keeps the optional hop bound and retry key nullable', () {
      expect(spec.maxDepth, isNull);
      expect(spec.retryKey, isNull);

      final bounded = spec.copyWith(maxDepth: 3, retryKey: 'attempt');

      expect(bounded.maxDepth, 3);
      expect(bounded.retryKey, 'attempt');
      expect(bounded.inputType, 'CheckoutAccepted');
    });

    test('descriptor exposes every field by path, including the nullables', () {
      final descriptor = ReactionBindingSpec.descriptor;

      expect(descriptor.typeName, 'ReactionBindingSpec');
      expect(descriptor.fields, hasLength(7));
      expect(descriptor.fieldByPath('nope'), isNull);
      expect(
        descriptor.fieldByPath('inputType')?.getValue?.call(spec),
        'CheckoutAccepted',
      );
      expect(descriptor.fieldByPath('maxDepth')?.getValue?.call(spec), isNull);
    });
  });
}
