/// Pairs with `lib/src/plugins/entity/entity_specs.dart`.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart'
    show ZorphyArchetype;
import 'package:zuraffa_codegen/src/plugins/entity/entity_specs.dart';

void main() {
  group('EntitySpec', () {
    test('defaults to an entity archetype with no path override', () {
      const spec = EntitySpec(name: 'Product');
      expect(spec.archetype, ZorphyArchetype.entity);
      expect(spec.path, isNull);
      expect(spec.fields, isEmpty);
      expect(spec.intents, isEmpty);
      expect(spec.mockSeeds, isEmpty);
    });

    test('outputPath is the legacy snake-case entity path without a path', () {
      const spec = EntitySpec(name: 'ProductCategory');
      expect(
        spec.outputPath,
        'lib/src/domain/entities/product_category/product_category.dart',
      );
    });

    test('an explicit path overrides the legacy output path', () {
      const spec = EntitySpec(
        name: 'NavigationState',
        path: 'lib/src/domain/entities/navigation/navigation.dart',
      );
      expect(
        spec.outputPath,
        'lib/src/domain/entities/navigation/navigation.dart',
      );
    });
  });

  group('IntentSpec', () {
    test('defaults to replay-unsafe with no declared wire name', () {
      const spec = IntentSpec(name: 'CreateProduct', fields: []);
      expect(spec.replaySafe, isFalse);
      expect(spec.intentName, isNull);
      expect(spec.fields, isEmpty);
    });
  });

  group('MockSeed', () {
    test('distinguishes an absent example from an explicit null', () {
      const absent = MockSeed(preset: 'email');
      const explicitNull = MockSeed(hasExample: true);
      expect(absent.hasExample, isFalse);
      expect(explicitNull.hasExample, isTrue);
      expect(explicitNull.example, isNull);
    });
  });
}
