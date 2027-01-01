import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/plugins/sync/sync_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the sync plugin (issue #2099).
///
/// The sync plugin emits a sync/strategy surface per entity through its real
/// `plan` path. Two cases: a three-field entity (happy) and a two-field
/// scalar entity (edge — a scalar principal key; SyncPlugin fails closed on a
/// composite key, so the golden pins the scalar shape).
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
  final String name;
}
''';

  const orderFields = '''
abstract final class OrderFields {
  static const ZorphyField<Order, String> id =
      ZorphyField<Order, String>(name: 'id', pointer: '/id');
  static const ZorphyField<Order, String> name =
      ZorphyField<Order, String>(name: 'name', pointer: '/name');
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

  test('happy path — three-field entity emits its sync surface', () async {
    await recordGoldenPlan(
      plugin: 'sync',
      caseName: 'happy',
      emit: () async =>
          (await SyncPlugin(entities: [product()]).plan(context())).operations,
    );
  });

  test('edge — a two-field scalar entity emits its sync surface', () async {
    await recordGoldenPlan(
      plugin: 'sync',
      caseName: 'edge',
      emit: () async =>
          (await SyncPlugin(entities: [order()]).plan(context())).operations,
    );
  });
}
