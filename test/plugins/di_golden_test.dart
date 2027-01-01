import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/di/di_plugin.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the di plugin (issue #2099).
///
/// The di plugin emits the DI module registering the described entities
/// through its real `plan` path. Two cases: a single entity (happy) and a
/// two-entity plan (edge — multiple registrations in one module).
void main() {
  const productSource = '''
@ZorphyEntity(principalKey: #id)
class \$Product {
  final String id;
  final String name;
  final int price;
}
''';

  const productFields = '''
abstract final class ProductFields {
  static const ZorphyField<Product, String> id =
      ZorphyField<Product, String>(name: 'id', pointer: '/id');
  static const ZorphyField<Product, String> name =
      ZorphyField<Product, String>(name: 'name', pointer: '/name');
  static const ZorphyField<Product, int> price =
      ZorphyField<Product, int>(name: 'price', pointer: '/price');
}
''';

  const orderSource = '''
@ZorphyEntity(principalKey: #id)
class \$Order {
  final String id;
  final String sku;
}
''';

  const orderFields = '''
abstract final class OrderFields {
  static const ZorphyField<Order, String> id =
      ZorphyField<Order, String>(name: 'id', pointer: '/id');
  static const ZorphyField<Order, String> sku =
      ZorphyField<Order, String>(name: 'sku', pointer: '/sku');
}
''';

  EntityDescriptor product() => EntityDescriptor.fromIntrospection(
    EntityFieldResolver.resolve(productSource, generatedSource: productFields)!,
  )!;

  EntityDescriptor order() => EntityDescriptor.fromIntrospection(
    EntityFieldResolver.resolve(orderSource, generatedSource: orderFields)!,
  )!;

  GenerationContext context() =>
      GenerationContext.create(fileSystem: InMemoryFileSystem());

  test('happy path — single entity emits the DI module', () async {
    await recordGoldenPlan(
      plugin: 'di',
      caseName: 'happy',
      emit: () async =>
          (await DiPlugin(entities: [product()]).plan(context())).operations,
    );
  });

  test(
    'edge — two entities emit the DI module with both registrations',
    () async {
      await recordGoldenPlan(
        plugin: 'di',
        caseName: 'edge',
        emit: () async =>
            (await DiPlugin(entities: [product(), order()]).plan(context()))
                .operations,
      );
    },
  );
}
