import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/code_capability.dart';

void main() {
  group('CodeCapability unit (#46)', () {
    late CodeCapability capability;

    setUp(() => capability = CodeCapability());

    test('advertises the three create tools', () {
      final names = capability.tools.map((t) => t['name']).toList();
      expect(
        names,
        containsAll([
          'zfa_entity_create',
          'zfa_service_create',
          'zfa_provider_create',
        ]),
      );
    });

    test('zfa_entity_create plans an entity file', () async {
      final result = await capability.call('zfa_entity_create', {
        'name': 'Product',
        'principalKey': 'id',
        'fields': [
          {'name': 'id', 'valueType': 'String'},
        ],
      });

      expect(result['capability'], 'entity');
      final operations = (result['operations'] as List).cast<String>();
      expect(
        operations,
        contains('lib/src/domain/entities/product/product.dart'),
      );
      expect(
        operations,
        contains('test/domain/entities/product/product_test.dart'),
      );
    });

    test('zfa_entity_create without a name is a misuse error', () {
      expect(
        capability.call('zfa_entity_create', {}),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                '"name" is required and must be a non-empty string',
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                'pass "name" as a non-empty string, e.g. "name": "Product"',
              ),
        ),
      );
    });

    test('zfa_service_create plans a service file', () async {
      final result = await capability.call('zfa_service_create', {
        'capability': 'ProductService',
      });

      expect(result['contractId'], 'service');
      expect(result['operations'], isA<List<Object?>>());
    });

    test('zfa_provider_create plans a provider file', () async {
      final result = await capability.call('zfa_provider_create', {
        'driver': 'rest',
        'capability': 'ProductService',
      });

      expect(result['contractId'], 'provider');
    });
  });
}
