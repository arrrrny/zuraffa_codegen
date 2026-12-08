import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/ast/entity_field_resolver.dart';
import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/generation/generation_context.dart';
import 'package:zuraffa_codegen/src/plugins/entity_descriptor.dart';
import 'package:zuraffa_codegen/src/plugins/mock/mock_plugin.dart';

const _productSource = '''
@ZorphyEntity(principalKey: #id)
class \$Product {
  final String id;
  final String name;
  final int price;
}
''';

const _productFields = '''
abstract final class ProductFields {
  static const ZorphyField<Product, String> id =
      ZorphyField<Product, String>(name: 'id', pointer: '/id');
  static const ZorphyField<Product, String> name =
      ZorphyField<Product, String>(name: 'name', pointer: '/name');
  static const ZorphyField<Product, int> price =
      ZorphyField<Product, int>(name: 'price', pointer: '/price');
}
''';

/// The bytes `_product()` (one entity, no capabilities) must emit. Pinned so a
/// change to the emitted shape is a deliberate, reviewed edit rather than an
/// accident — the same rule the skin plugin's golden fixture follows.
const _expectedMockDataSource =
    r'''import 'package:zuraffa/zuraffa.dart' as zfa;
import 'package:zuraffa_core/zuraffa_core.dart';

final class MockProductDataSource {
  MockProductDataSource(this._store) : _backend = _store.backend<Product>();

  final ZfaStore _store;

  late final ZfaBackend<Product> _backend;

  void seed() {
    _backend.seed(ProductMockData.list(count: 10));
  }

  List<ZfaDocument<Product>> query(ZfaQuery<Product> query) {
    return _backend.query(query);
  }

  ZfaDocument<Product> upsert(Product value) {
    return _backend.upsert(value);
  }

  Stream<ZfaDocument<Product>> watch(Object key) {
    return _store
        .watch<Product>(key, () {})
        .map((_) => _store.get<Product>(key)!);
  }
}
''';

/// The bytes a single `Pricing` capability must emit.
const _expectedMockProvider = r'''import 'package:zuraffa/zuraffa.dart' as zfa;

final class MockPricingProvider implements PricingService {
  MockPricingProvider(this._clock, this._latency);

  final VirtualClock _clock;

  final Duration _latency;

  Future<void> simulateLatency() {
    return _clock.advance(_latency);
  }

  AppFailure failWith(Object error) {
    return AppFailure.from(error);
  }

  PricingService asService() {
    return this;
  }
}
''';

EntityDescriptor _product() => EntityDescriptor.fromIntrospection(
  EntityFieldResolver.resolve(_productSource, generatedSource: _productFields)!,
)!;

void main() {
  group('MockPlugin — deterministic Mock data sources', () {
    late InMemoryFileSystem fs;
    late GenerationContext generation;

    setUp(() {
      fs = InMemoryFileSystem();
      generation = GenerationContext.create(fileSystem: fs);
    });

    test('emits Mock<Entity>DataSource backed by ZfaStore.backend', () async {
      final plan = await MockPlugin(entities: [_product()]).plan(generation);
      final content = plan.operations
          .firstWhere((o) => o.path.endsWith('mock_product_data_source.dart'))
          .content!;

      expect(content, contains('class MockProductDataSource'));
      expect(content, contains('ZfaBackend<Product>'));
      expect(content, contains('backend<Product>'));
      expect(content, contains('ProductMockData'));
      // The backend seam is a late final so the constructor body can assign it.
      expect(content, contains('late final ZfaBackend<Product> _backend;'));
      // Zero *Impl suffix (role-descriptive naming, #2196).
      expect(content, isNot(contains('Impl')));
    });

    test('delegates query to the typed ZfaQuery surface', () async {
      final plan = await MockPlugin(entities: [_product()]).plan(generation);
      final content = plan.operations
          .firstWhere((o) => o.path.endsWith('mock_product_data_source.dart'))
          .content!;

      expect(content, contains('ZfaQuery<Product>'));
      expect(content, contains('query('));
    });

    test('emits Mock<Capability>Provider with VirtualClock latency', () async {
      final plan = await MockPlugin(
        entities: [_product()],
        capabilities: ['Pricing'],
      ).plan(generation);
      final content = plan.operations
          .firstWhere((o) => o.path.endsWith('mock_pricing_provider.dart'))
          .content!;

      expect(content, contains('class MockPricingProvider'));
      expect(content, contains('PricingService'));
      expect(content, contains('VirtualClock'));
      expect(content, isNot(contains('Impl')));
    });

    test('emission carries no StringBuffer', () async {
      final plan = await MockPlugin(
        entities: [_product()],
        capabilities: ['Pricing'],
      ).plan(generation);
      for (final op in plan.operations) {
        expect(op.content, isNot(contains('StringBuffer')));
      }
    });

    test('pins the emitted Mock<Entity>DataSource bytes', () async {
      final plan = await MockPlugin(entities: [_product()]).plan(generation);

      expect(plan.operations, hasLength(1));
      expect(
        plan.operations.single.path,
        'lib/src/data/datasources/mock_product_data_source.dart',
      );
      expect(plan.operations.single.content, _expectedMockDataSource);
    });

    test('pins the emitted Mock<Capability>Provider bytes', () async {
      final plan = await MockPlugin(
        entities: const [],
        capabilities: ['Pricing'],
      ).plan(generation);

      expect(plan.operations, hasLength(1));
      expect(
        plan.operations.single.path,
        'lib/src/data/providers/mock_pricing_provider.dart',
      );
      expect(plan.operations.single.content, _expectedMockProvider);
    });

    test(
      'snake-cases the capability into the part path, edges included',
      () async {
        Future<String> plannedPath(String capability) async {
          final plan = await MockPlugin(
            entities: const [],
            capabilities: [capability],
          ).plan(generation);
          return plan.operations.single.path;
        }

        // No interior capital: no separator is inserted at all.
        expect(
          await plannedPath('Pricing'),
          'lib/src/data/providers/mock_pricing_provider.dart',
        );
        // A single-character name: the loop's first-iteration guard.
        expect(
          await plannedPath('Z'),
          'lib/src/data/providers/mock_z_provider.dart',
        );
        // Interior capitals, across the whole `A`-`Z` window: `LoyaltyAdmin`
        // and `ZebraZone` put a capital at the window's lower (0x41) and upper
        // (0x5A) edge, so an inclusive test cannot become exclusive without
        // dropping a separator; `LoyaltyPoints` sits strictly between them.
        expect(
          await plannedPath('LoyaltyPoints'),
          'lib/src/data/providers/mock_loyalty_points_provider.dart',
        );
        expect(
          await plannedPath('LoyaltyAdmin'),
          'lib/src/data/providers/mock_loyalty_admin_provider.dart',
        );
        expect(
          await plannedPath('ZebraZone'),
          'lib/src/data/providers/mock_zebra_zone_provider.dart',
        );
        // Digits and lowercase interior characters are separators only when the
        // `A`-`Z` test says so, in both directions.
        expect(
          await plannedPath('Plan2Go'),
          'lib/src/data/providers/mock_plan2_go_provider.dart',
        );
      },
    );
  });
}
