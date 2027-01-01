/// Pairs with `lib/src/mcp/xray_store_query.dart`.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/mcp/xray_store_query.dart';

void main() {
  group('XrayStoreQuery', () {
    test('parse keeps only the keys the query sets', () {
      final query = XrayStoreQuery.parse({
        'store': 'Product',
        'where': [
          {'field': '/price', 'op': 'lt', 'value': 100},
        ],
        'orderBy': [
          {'field': '/price', 'descending': true},
        ],
        'limit': 10,
        'offset': 2,
      });
      expect(query.store, 'Product');
      expect(query.toToolJson(), {
        'store': 'Product',
        'where': [
          {'field': '/price', 'op': 'lt', 'value': 100},
        ],
        'orderBy': [
          {'field': '/price', 'descending': true},
        ],
        'limit': 10,
        'offset': 2,
      });
    });

    test('a predicate-free query asks for the whole store', () {
      final query = XrayStoreQuery.parse({'store': 'Product'});
      expect(query.toToolJson(), {'store': 'Product'});
      expect(query.where, isEmpty);
      expect(query.orderBy, isEmpty);
    });

    test('parse rejects a missing store name', () {
      expect(
        () => XrayStoreQuery.parse(const {}),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            contains('"store" must be the entity type name'),
          ),
        ),
      );
    });

    test('parse rejects a where entry without a field pointer', () {
      expect(
        () => XrayStoreQuery.parse({
          'store': 'Product',
          'where': [
            {'op': 'eq'},
          ],
        }),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            contains('needs a field JSON pointer'),
          ),
        ),
      );
    });

    test('parse rejects an unknown predicate op', () {
      expect(
        () => XrayStoreQuery.parse({
          'store': 'Product',
          'where': [
            {'field': '/price', 'op': 'between'},
          ],
        }),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            contains('unknown op "between"'),
          ),
        ),
      );
    });

    test('parse rejects a non-boolean descending ordering', () {
      expect(
        () => XrayStoreQuery.parse({
          'store': 'Product',
          'orderBy': [
            {'field': '/price', 'descending': 1},
          ],
        }),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            contains('non-boolean'),
          ),
        ),
      );
    });

    test('parse rejects a negative slice', () {
      expect(
        () => XrayStoreQuery.parse({'store': 'Product', 'limit': -1}),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            contains('"limit" must be a non-negative integer'),
          ),
        ),
      );
    });

    test('parse rejects a where that is not a list', () {
      expect(
        () => XrayStoreQuery.parse({'store': 'Product', 'where': 'nope'}),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            contains('"where" must be a list'),
          ),
        ),
      );
    });
  });

  group('XrayStoreQueryResult', () {
    test('toJson carries the slice count beside the match total', () {
      const result = XrayStoreQueryResult(
        store: 'Product',
        total: 12,
        records: [
          XrayStoreRecord(key: 'p1', value: {'name': 'one'}),
          XrayStoreRecord(key: 'p2', value: {'name': 'two'}),
        ],
      );
      expect(result.toJson(), {
        'store': 'Product',
        'total': 12,
        'count': 2,
        'records': [
          {
            'key': 'p1',
            'value': {'name': 'one'},
          },
          {
            'key': 'p2',
            'value': {'name': 'two'},
          },
        ],
      });
    });
  });

  group('XrayStoreQuery logical predicates (#2144)', () {
    test('parse accepts an and predicate with its filters', () {
      final query = XrayStoreQuery.parse({
        'store': 'Product',
        'where': [
          {
            'op': 'and',
            'filters': [
              {'field': '/price', 'op': 'lt', 'value': 100},
              {'field': '/inStock', 'op': 'eq', 'value': true},
            ],
          },
        ],
      });

      expect(query.where, [
        {
          'op': 'and',
          'filters': [
            {'field': '/price', 'op': 'lt', 'value': 100},
            {'field': '/inStock', 'op': 'eq', 'value': true},
          ],
        },
      ]);
    });

    test('parse accepts or and not predicates with recursive validation', () {
      final query = XrayStoreQuery.parse({
        'store': 'Product',
        'where': [
          {
            'op': 'or',
            'filters': [
              {'field': '/price', 'op': 'gt', 'value': 100},
              {
                'op': 'not',
                'filter': {'field': '/archived', 'op': 'eq', 'value': true},
              },
            ],
          },
        ],
      });

      expect(query.where.single['op'], 'or');
      final filters = query.where.single['filters'] as List;
      expect(filters.length, 2);
      expect((filters[1] as Map<String, Object?>)['op'], 'not');
    });

    test('parse rejects an and with an empty filters list', () {
      expect(
        () => XrayStoreQuery.parse({
          'store': 'Product',
          'where': [
            {'op': 'and', 'filters': <Object?>[]},
          ],
        }),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            contains('"filters" list'),
          ),
        ),
      );
    });

    test('parse rejects an and whose filters are not a list', () {
      expect(
        () => XrayStoreQuery.parse({
          'store': 'Product',
          'where': [
            {
              'op': 'and',
              'filters': {'field': '/price', 'op': 'lt', 'value': 1},
            },
          ],
        }),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            contains('"filters" list'),
          ),
        ),
      );
    });

    test('parse rejects a not whose filter is not an object', () {
      expect(
        () => XrayStoreQuery.parse({
          'store': 'Product',
          'where': [
            {'op': 'not', 'filter': <Object?>[]},
          ],
        }),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            contains('"filter" object'),
          ),
        ),
      );
    });

    test('parse validates nested logical predicates recursively', () {
      // An inner unknown op must surface as such — the recursion validates
      // the whole tree, not just the top entry.
      expect(
        () => XrayStoreQuery.parse({
          'store': 'Product',
          'where': [
            {
              'op': 'and',
              'filters': [
                {'field': '/a', 'op': 'between'},
              ],
            },
          ],
        }),
        throwsA(
          isA<ZfaMisuseError>().having(
            (error) => error.message,
            'message',
            contains('unknown op "between"'),
          ),
        ),
      );
    });
  });
}
