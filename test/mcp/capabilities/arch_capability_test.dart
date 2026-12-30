import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/mcp/capabilities/arch_capability.dart';

void main() {
  group('ArchCapability unit (#46)', () {
    late ArchCapability capability;

    setUp(() => capability = ArchCapability());

    test('advertises the three architecture tools', () {
      final names = capability.tools.map((t) => t['name']).toList();
      expect(
        names,
        containsAll(['zfa_make', 'zfa_build', 'zfa_skin_vocabulary']),
      );
    });

    // The description and the fixHint are the whole surface a client reads
    // before it calls the tool, so the sweep grades them operator by operator
    // (`mutation-scope-catalog.xml`): a `+` that quietly became a `-` or a `*`,
    // or an `and/or` that became `and*or`, is a wrong instruction with no
    // behaviour behind it to notice. Pinned verbatim, not by fragment.
    test('zfa_make advertises its stack in words, verbatim', () {
      final tool = capability.tools.firstWhere((t) => t['name'] == 'zfa_make');

      expect(
        tool['description'],
        'Plan a whole v8 architecture stack (entity + service + provider) in '
        'one call and report the planned operations.',
      );
    });

    test('zfa_make with no stack names the three keys it accepts', () async {
      await expectLater(
        capability.call('zfa_make', {}),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                'zfa_make needs at least one of "entity", "service" or '
                    '"provider"',
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                'pass {"entity":{…}} and/or {"service":{…}} and/or '
                    '{"provider":{…}}',
              ),
        ),
      );
    });

    test(
      'zfa_make plans a real entity stack and reports its file paths',
      () async {
        final result = await capability.call('zfa_make', {
          'entity': {
            'name': 'Product',
            'principalKey': 'id',
            'fields': [
              {'name': 'id', 'valueType': 'String'},
            ],
          },
        });

        expect(result['capability'], 'make');
        final operations = (result['operations'] as List).cast<String>();
        // The plan must carry the real emitted paths, not the input keys.
        expect(
          operations,
          contains('lib/src/domain/entities/product/product.dart'),
        );
        expect(
          operations,
          contains('test/domain/entities/product/product_test.dart'),
        );
        expect(operations, isNot(contains('entity')));
      },
    );

    test(
      'zfa_make plans a whole stack and reports every file it plans',
      () async {
        final result = await capability.call('zfa_make', {
          'entity': {
            'name': 'Product',
            'principalKey': 'id',
            'fields': [
              {'name': 'id', 'valueType': 'String'},
            ],
          },
          'service': {'capability': 'Product'},
          'provider': {'driver': 'rest', 'capability': 'Product'},
        });

        final operations = (result['operations'] as List).cast<String>();
        expect(
          operations,
          contains('lib/src/domain/entities/product/product.dart'),
        );
        expect(
          operations,
          contains('lib/src/domain/services/product_service.dart'),
        );
        expect(
          operations,
          contains('lib/src/data/providers/rest_product_provider.dart'),
        );
        expect(operations, isNot(contains('entity')));
        expect(operations, isNot(contains('service')));
        expect(operations, isNot(contains('provider')));
      },
    );

    test('zfa_make plans a service-only stack without an entity', () async {
      final result = await capability.call('zfa_make', {
        'service': {'capability': 'Product'},
      });

      final operations = (result['operations'] as List).cast<String>();
      expect(
        operations,
        contains('lib/src/domain/services/product_service.dart'),
      );
      expect(operations, isNot(contains('service')));
    });

    test('zfa_make plans a provider-only stack without an entity', () async {
      final result = await capability.call('zfa_make', {
        'provider': {'driver': 'rest', 'capability': 'Product'},
      });

      final operations = (result['operations'] as List).cast<String>();
      expect(
        operations,
        contains('lib/src/data/providers/rest_product_provider.dart'),
      );
      expect(operations, isNot(contains('provider')));
    });

    // The Ground truth defect: the stub echoed the input keys for any payload
    // that merely held the keys, including one that named no entity at all.
    test('zfa_make rejects an entity payload that names no entity', () async {
      await expectLater(
        capability.call('zfa_make', {
          'entity': {'garbage': 1},
        }),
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

    test('zfa_make rejects a non-object entity payload', () async {
      await expectLater(
        capability.call('zfa_make', {'entity': 'Product'}),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                '"entity" must be an object',
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('"entity": {"name": "Product"'),
              ),
        ),
      );
    });

    test('zfa_make rejects an entity without a principalKey', () async {
      await expectLater(
        capability.call('zfa_make', {
          'entity': {'name': 'Product'},
        }),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                '"principalKey" is required and must be a non-empty string',
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                'pass "principalKey" as a non-empty string, '
                    'e.g. "principalKey": "id"',
              ),
        ),
      );
    });

    test('zfa_make rejects a whitespace-only entity name', () async {
      await expectLater(
        capability.call('zfa_make', {
          'entity': {
            'name': '   ',
            'principalKey': 'id',
            'fields': [
              {'name': 'id', 'valueType': 'String'},
            ],
          },
        }),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            '"name" is required and must be a non-empty string',
          ),
        ),
      );
    });

    test('zfa_make rejects a field without a valueType', () async {
      await expectLater(
        capability.call('zfa_make', {
          'entity': {
            'name': 'Product',
            'principalKey': 'id',
            'fields': [
              {'name': 'id'},
            ],
          },
        }),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                '"valueType" is required and must be a non-empty string',
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                'pass "valueType" as a non-empty string, '
                    'e.g. "valueType": "String"',
              ),
        ),
      );
    });

    test('zfa_make rejects a non-list fields value', () async {
      await expectLater(
        capability.call('zfa_make', {
          'entity': {'name': 'Product', 'principalKey': 'id', 'fields': 'oops'},
        }),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                '"fields" must be a list',
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('"fields": [{"name": "id", "valueType": "String"}]'),
              ),
        ),
      );
    });

    test('zfa_make rejects an entity with no fields', () async {
      await expectLater(
        capability.call('zfa_make', {
          'entity': {'name': 'Product', 'principalKey': 'id'},
        }),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (error) => error.message,
                'message',
                '"fields" must be a list',
              )
              .having(
                (error) => error.fixHint,
                'fixHint',
                contains('"fields": [{"name": "id", "valueType": "String"}]'),
              ),
        ),
      );
    });

    test('zfa_make with no stack is a misuse error naming the fix', () {
      expect(
        capability.call('zfa_make', {}),
        throwsA(
          isA<ZfaMisuseError>()
              .having(
                (e) => e.message,
                'message',
                'zfa_make needs at least one of "entity", "service" or '
                    '"provider"',
              )
              .having(
                (e) => e.fixHint,
                'fixHint',
                'pass {"entity":{…}} and/or {"service":{…}} and/or '
                    '{"provider":{…}}',
              ),
        ),
      );
    });

    test('zfa_build reports the default contractIds', () async {
      final result = await capability.call('zfa_build', {});
      expect(result['capability'], 'build');
      expect(result['contractIds'], isA<List<Object?>>());
    });

    test('zfa_skin_vocabulary names the exporter contract', () async {
      final result = await capability.call('zfa_skin_vocabulary', {});
      expect(result['contractId'], 'skin.vocabulary');
    });
  });
}
