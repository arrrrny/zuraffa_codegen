import 'dart:convert';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/introspection/introspection_client.dart';

IntrospectionTransport transportFor(String body, {int statusCode = 200}) =>
    (endpoint, headers, query) async {
      lastHeaders = headers;
      lastQuery = query;
      return IntrospectionResponse(statusCode, body);
    };

Map<String, String>? lastHeaders;
String? lastQuery;

Map<String, dynamic> validBody() => {
  'data': {
    '__schema': {
      'queryType': {'name': 'Query'},
      'types': [
        {'kind': 'OBJECT', 'name': 'Query'},
      ],
    },
  },
};

void main() {
  setUp(() {
    lastHeaders = null;
    lastQuery = null;
  });

  test(
    'fetch returns the validated data object over the injected transport',
    () async {
      final client = IntrospectionClient(
        transport: transportFor(jsonEncode(validBody())),
      );
      final data = await client.fetch(
        Uri.parse('https://example.test/graphql'),
      );
      expect(data, contains('__schema'));

      expect(lastHeaders, isNotNull);
      expect(lastHeaders!['Content-Type'], 'application/json');
      expect(lastHeaders!['Accept'], 'application/json');
      expect(lastQuery, contains('__schema'));
      expect(lastQuery, contains('possibleTypes'));
      expect(
        IntrospectionClient.introspectionQuery,
        contains('fields(includeDeprecated: true)'),
      );
      expect(
        IntrospectionClient.introspectionQuery,
        contains('enumValues(includeDeprecated: true)'),
      );
    },
  );

  test('a non-200 status throws with the status and a body excerpt', () async {
    final client = IntrospectionClient(
      transport: transportFor('Bad gateway', statusCode: 502),
    );
    await expectLater(
      client.fetch(Uri.parse('https://example.test/graphql')),
      throwsA(
        isA<IntrospectionException>()
            .having((e) => e.statusCode, 'statusCode', 502)
            .having((e) => e.message, 'message', contains('502')),
      ),
    );
  });

  test('a non-JSON body throws with a parse notice', () async {
    final client = IntrospectionClient(
      transport: transportFor('<html>not json</html>'),
    );
    await expectLater(
      client.fetch(Uri.parse('https://example.test/graphql')),
      throwsA(
        isA<IntrospectionException>().having(
          (e) => e.message,
          'message',
          contains('non-JSON body'),
        ),
      ),
    );
  });

  test('server-reported GraphQL errors surface message and path', () async {
    final body = jsonEncode({
      'errors': [
        {
          'message': 'Cannot query field',
          'path': ['__schema', 'types', 'Product', 'fields', 'ghost'],
        },
      ],
    });
    final client = IntrospectionClient(transport: transportFor(body));
    await expectLater(
      client.fetch(Uri.parse('https://example.test/graphql')),
      throwsA(
        isA<IntrospectionException>()
            .having(
              (e) => e.message,
              'message',
              contains('at Product.fields.ghost'),
            )
            .having((e) => e.message, 'message', contains('Cannot query field'))
            .having((e) => e.graphqlErrors, 'graphqlErrors', isNotNull),
      ),
    );
  });

  test('a path that does not start with __schema is reported verbatim', () async {
    // Only a path that OPENS with `__schema` has a mechanical prefix to strip;
    // any other first segment is part of the location.
    final body = jsonEncode({
      'errors': [
        {
          'message': 'Cannot query field',
          'path': ['Product', 'fields', 'ghost'],
        },
      ],
    });
    final client = IntrospectionClient(transport: transportFor(body));
    await expectLater(
      client.fetch(Uri.parse('https://example.test/graphql')),
      throwsA(
        isA<IntrospectionException>().having(
          (e) => e.message,
          'message',
          contains('at Product.fields.ghost'),
        ),
      ),
    );
  });

  test(
    'a __schema path only drops a `types` segment directly under it',
    () async {
      final body = jsonEncode({
        'errors': [
          {
            'message': 'Cannot query field',
            'path': ['__schema', 'queryType', 'name'],
          },
        ],
      });
      final client = IntrospectionClient(transport: transportFor(body));
      await expectLater(
        client.fetch(Uri.parse('https://example.test/graphql')),
        throwsA(
          isA<IntrospectionException>().having(
            (e) => e.message,
            'message',
            contains('at queryType.name'),
          ),
        ),
      );
    },
  );

  test('multiple GraphQL errors report the surplus count', () async {
    final body = jsonEncode({
      'errors': [
        {'message': 'first'},
        {'message': 'second'},
      ],
    });
    final client = IntrospectionClient(transport: transportFor(body));
    await expectLater(
      client.fetch(Uri.parse('https://example.test/graphql')),
      throwsA(
        isA<IntrospectionException>().having(
          (e) => e.message,
          'message',
          contains('(+1 more errors)'),
        ),
      ),
    );
  });

  test('a response without a data object throws', () async {
    final client = IntrospectionClient(transport: transportFor('{}'));
    await expectLater(
      client.fetch(Uri.parse('https://example.test/graphql')),
      throwsA(
        isA<IntrospectionException>().having(
          (e) => e.message,
          'message',
          contains('no data object'),
        ),
      ),
    );
  });

  test('introspection disabled (no __schema) throws', () async {
    final body = jsonEncode({
      'data': {'other': true},
    });
    final client = IntrospectionClient(transport: transportFor(body));
    await expectLater(
      client.fetch(Uri.parse('https://example.test/graphql')),
      throwsA(
        isA<IntrospectionException>().having(
          (e) => e.message,
          'message',
          contains('no __schema'),
        ),
      ),
    );
  });

  test('a missing or unnamed query root throws', () async {
    final noRoot = jsonEncode({
      'data': {
        '__schema': {'queryType': null, 'types': <Object?>[]},
      },
    });
    await expectLater(
      IntrospectionClient(transport: transportFor(noRoot))
          .fetch(Uri.parse('https://example.test/graphql')),
      throwsA(
        isA<IntrospectionException>().having(
          (e) => e.message,
          'message',
          contains('query root'),
        ),
      ),
    );

    final unnamedRoot = jsonEncode({
      'data': {
        '__schema': {
          'queryType': {'name': null},
          'types': <Object?>[],
        },
      },
    });
    await expectLater(
      IntrospectionClient(transport: transportFor(unnamedRoot))
          .fetch(Uri.parse('https://example.test/graphql')),
      throwsA(
        isA<IntrospectionException>().having(
          (e) => e.message,
          'message',
          contains('query root'),
        ),
      ),
    );
  });

  test('a body of exactly the excerpt limit is not abbreviated', () async {
    // `_truncate` abbreviates what is LONGER than the limit; a body that fits
    // exactly must come through whole, with no ellipsis.
    final body = 'x' * 200;
    await expectLater(
      IntrospectionClient(transport: transportFor(body, statusCode: 502))
          .fetch(Uri.parse('https://example.test/graphql')),
      throwsA(
        isA<IntrospectionException>()
            .having((e) => e.message, 'message', contains(body))
            .having((e) => e.message, 'message', isNot(contains('...'))),
      ),
    );
  });

  test('a type entry that is not an object fails validation by name', () async {
    final body = jsonEncode({
      'data': {
        '__schema': {
          'queryType': {'name': 'Query'},
          'types': ['ghost'],
        },
      },
    });
    await expectLater(
      IntrospectionClient(transport: transportFor(body))
          .fetch(Uri.parse('https://example.test/graphql')),
      throwsA(
        isA<IntrospectionException>().having(
          (e) => e.message,
          'message',
          contains('non-object type entry'),
        ),
      ),
    );
  });

  test('unknown type kinds and empty names fail validation', () async {
    final unknownKind = jsonEncode({
      'data': {
        '__schema': {
          'queryType': {'name': 'Query'},
          'types': [
            {'kind': 'WHOOPS', 'name': 'Ghost'},
          ],
        },
      },
    });
    await expectLater(
      IntrospectionClient(transport: transportFor(unknownKind))
          .fetch(Uri.parse('https://example.test/graphql')),
      throwsA(
        isA<IntrospectionException>().having(
          (e) => e.message,
          'message',
          contains('unknown kind "WHOOPS"'),
        ),
      ),
    );

    final emptyName = jsonEncode({
      'data': {
        '__schema': {
          'queryType': {'name': 'Query'},
          'types': [
            {'kind': 'OBJECT', 'name': ''},
          ],
        },
      },
    });
    await expectLater(
      IntrospectionClient(transport: transportFor(emptyName))
          .fetch(Uri.parse('https://example.test/graphql')),
      throwsA(
        isA<IntrospectionException>().having(
          (e) => e.message,
          'message',
          contains('null or empty name'),
        ),
      ),
    );
  });
}
