import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/plugins/strategy/strategy_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the strategy plugin (issue #2099).
///
/// The strategy plugin emits a conflict-resolution strategy per entity through
/// its real `plan` path. Two cases: a two-field entity (happy) and a
/// three-field entity with an int value (edge — a different field/type set).
void main() {
  const productSource = '''
@ZorphyEntity(principalKey: #id)
class \$Product {
  final String id;
  final String name;
}
''';

  const productFields = '''
abstract final class ProductFields {
  static const ZorphyField<Product, String> id =
      ZorphyField<Product, String>(name: 'id', pointer: '/id');
  static const ZorphyField<Product, String> name =
      ZorphyField<Product, String>(name: 'name', pointer: '/name');
}
''';

  const orderSource = '''
@ZorphyEntity(principalKey: #id)
class \$Order {
  final String id;
  final String name;
  final int price;
}
''';

  const orderFields = '''
abstract final class OrderFields {
  static const ZorphyField<Order, String> id =
      ZorphyField<Order, String>(name: 'id', pointer: '/id');
  static const ZorphyField<Order, String> name =
      ZorphyField<Order, String>(name: 'name', pointer: '/name');
  static const ZorphyField<Order, int> price =
      ZorphyField<Order, int>(name: 'price', pointer: '/price');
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

  test('happy path — two-field entity emits its sync strategy', () async {
    await recordGoldenPlan(
      plugin: 'strategy',
      caseName: 'happy',
      emit: () async =>
          (await StrategyPlugin(entities: [product()]).plan(context()))
              .operations,
    );
  });

  test(
    'edge — three-field entity with an int emits its sync strategy',
    () async {
      await recordGoldenPlan(
        plugin: 'strategy',
        caseName: 'edge',
        emit: () async =>
            (await StrategyPlugin(entities: [order()]).plan(context()))
                .operations,
      );
    },
  );
}
