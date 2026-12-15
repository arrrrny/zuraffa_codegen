/// Pairs with `lib/src/core/builder/factories/bootstrap_specs.dart`.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/bootstrap_specs.dart';
import 'package:zuraffa_codegen/src/core/builder/factories/durable_storage_factory.dart';

void main() {
  group('BootstrapStorageBackend', () {
    test('maps every durable backend onto its bootstrap spelling', () {
      for (final backend in DurableStorageBackend.values) {
        expect(
          BootstrapStorageBackend.fromDurable(backend).name,
          backend.name,
        );
      }
    });
  });

  group('BootstrapTaskRegistrationSpec', () {
    test('derives the register helper and parameter from the task name', () {
      const spec = BootstrapTaskRegistrationSpec(
        taskName: 'OrderCheckout',
        useCaseType: 'HTTPClient',
      );
      expect(spec.resolvedRegisterFunction, 'registerOrderCheckoutDurableTask');
      expect(spec.resolvedParameterName, 'httpClient');
      expect(spec.factoryParameterName, 'createHttpClient');
    });

    test('an explicit helper and parameter win over the derived names', () {
      const spec = BootstrapTaskRegistrationSpec(
        taskName: 'OrderCheckout',
        useCaseType: 'OrderCheckoutUseCase',
        registerFunction: ' registerCustomTask ',
        parameterName: ' checkout ',
      );
      expect(spec.resolvedRegisterFunction, 'registerCustomTask');
      expect(spec.resolvedParameterName, 'checkout');
      expect(spec.factoryParameterName, 'createCheckout');
    });
  });

  group('BootstrapSpec', () {
    test('defaults to the sqlite backend and the generated storage class', () {
      const spec = BootstrapSpec();
      expect(spec.className, 'AppBootstrap');
      expect(spec.backend, BootstrapStorageBackend.sqlite);
      expect(
        spec.resolvedStorageClassName,
        const DurableStorageFactory().className(
          DurableStorageBackend.sqlite,
        ),
      );
      expect(spec.embeddedBackend, isNull);
    });

    test('an explicit storage class wins over the backend default', () {
      const spec = BootstrapSpec(storageClassName: ' CustomStorage ');
      expect(spec.resolvedStorageClassName, 'CustomStorage');
    });

    test('an in-memory backend opens core storage and embeds nothing', () {
      const spec = BootstrapSpec(
        backend: BootstrapStorageBackend.inMemory,
        embedStorage: true,
      );
      expect(spec.resolvedStorageClassName, 'InMemoryTaskStorage');
      expect(spec.embeddedBackend, isNull);
    });

    test('embedStorage maps the backend onto the durable enum', () {
      const spec = BootstrapSpec(
        backend: BootstrapStorageBackend.jsonl,
        embedStorage: true,
      );
      expect(spec.embeddedBackend, DurableStorageBackend.jsonl);
    });
  });
}
