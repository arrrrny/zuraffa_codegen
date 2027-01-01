import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/plugins/mock/mock_plugin.dart';

import '../support/plugin_golden_harness.dart';

/// Golden test for the mock plugin (issue #2099).
///
/// The mock plugin emits a mock data source per entity through its real
/// `plan` path. Two cases: a plain entity mock (happy) and a mock with an
/// extra capability provider (edge — the `capabilities` argument).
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

  EntityDescriptor product() => EntityDescriptor.fromIntrospection(
    EntityFieldResolver.resolve(productSource, generatedSource: productFields)!,
  )!;

  GenerationContext context() =>
      GenerationContext.create(fileSystem: InMemoryFileSystem());

  test('happy path — a plain entity emits its mock data source', () async {
    await recordGoldenPlan(
      plugin: 'mock',
      caseName: 'happy',
      emit: () async =>
          (await MockPlugin(entities: [product()]).plan(context())).operations,
    );
  });

  test('edge — a mock with a capability emits the provider too', () async {
    await recordGoldenPlan(
      plugin: 'mock',
      caseName: 'edge',
      emit: () async => (await MockPlugin(
        entities: [product()],
        capabilities: ['Pricing'],
      ).plan(context())).operations,
    );
  });
}
