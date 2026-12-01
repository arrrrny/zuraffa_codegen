import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/graphql/cache/schema_cache.dart';
import 'package:zuraffa_codegen/src/graphql/introspection/introspection_client.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

Map<String, dynamic> fixtureEnvelope({String currency = 'USD'}) => {
  'data': {
    '__schema': {
      'queryType': {'name': 'Query'},
      'types': [
        {'kind': 'SCALAR', 'name': 'String'},
        {
          'kind': 'ENUM',
          'name': 'Currency',
          'enumValues': [
            {'name': currency},
          ],
        },
      ],
    },
  },
};

IntrospectionTransport transportFixture() =>
    (endpoint, headers, query) async =>
        IntrospectionResponse(200, jsonEncode(fixtureEnvelope()));

void main() {
  late Directory tempDir;
  late SchemaCache cache;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('zfa-schema-cache-test-');
    cache = SchemaCache(cacheDir: '${tempDir.path}/.zfa/graphql');
  });

  tearDown(() {
    tempDir.deleteSync(recursive: true);
  });

  test('pull persists both artifacts from the injected transport', () async {
    final cached = await cache.pull('shop', transport: transportFixture());

    expect(cached.name, 'shop');
    expect(cached.schema.getType('Currency'), isNotNull);
    expect(cached.jsonFile.path, endsWith('shop/shop.schema.json'));
    expect(cached.sdlFile, isNotNull);
    expect(cached.sdlFile!.path, endsWith('shop/shop.schema.graphql'));

    expect(
      File('${cache.cacheDir}/shop/shop.schema.json').existsSync(),
      isTrue,
    );
    expect(
      File('${cache.cacheDir}/shop/shop.schema.graphql').existsSync(),
      isTrue,
    );
    expect(
      File('${cache.cacheDir}/shop.schema.json').existsSync(),
      isTrue,
      reason: 'flat compatibility copy exists',
    );
    final persisted = jsonDecode(
      File('${cache.cacheDir}/shop/shop.schema.json').readAsStringSync(),
    );
    expect(persisted, contains('data'), reason: 'persisted in envelope form');
  });

  test('pull without an endpoint or transport fails loudly', () {
    expect(
      cache.pull('shop'),
      throwsA(
        isA<SchemaCacheError>().having(
          (e) => e.message,
          'message',
          contains('--endpoint'),
        ),
      ),
    );
  });

  test('pull with only an endpoint wires a live HTTP transport', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      await request.drain<void>();
      final body = jsonEncode(fixtureEnvelope());
      request.response
        ..statusCode = 200
        ..headers.contentType = ContentType.json
        ..write(body);
      await request.response.close();
    });
    addTearDown(() => server.close(force: true));

    final endpoint = Uri(
      scheme: 'http',
      host: server.address.host,
      port: server.port,
      path: '/graphql',
    );
    final cached = await cache.pull('shop', endpoint: endpoint);

    expect(cached.name, 'shop');
    expect(cached.schema.getType('Currency'), isNotNull);
  });

  test('write accepts the envelope or the bare data map', () async {
    await cache.write('shop', fixtureEnvelope());
    final bare = fixtureEnvelope()['data']! as Map<String, dynamic>;
    await cache.write('bare', bare);

    expect(await cache.hasSchema('shop'), isTrue);
    expect(await cache.hasSchema('bare'), isTrue);
    final read = await cache.read('bare');
    expect(read.schema.getType('Currency'), isNotNull);
  });

  test('read round-trips the persisted schema', () async {
    await cache.write('shop', fixtureEnvelope());
    final cached = await cache.read('shop');
    final currency = cached.schema.getType('Currency')! as GraphQLEnumType;
    expect(currency.values, ['USD']);
    expect(cached.sdlFile, isNotNull);
  });

  test('read on an unknown name throws SchemaCacheError naming the path', () {
    expect(
      cache.read('missing'),
      throwsA(
        isA<SchemaCacheError>().having(
          (e) => e.message,
          'message',
          contains("No cached schema named 'missing'"),
        ),
      ),
    );
  });

  test('read on a corrupted artifact throws SchemaCacheError', () async {
    Directory('${cache.cacheDir}/broken').createSync(recursive: true);
    File(
      '${cache.cacheDir}/broken/broken.schema.json',
    ).writeAsStringSync('{not json');
    expect(
      cache.read('broken'),
      throwsA(
        isA<SchemaCacheError>().having(
          (e) => e.message,
          'message',
          contains('corrupted'),
        ),
      ),
    );
  });

  test('read refuses JSON without data.__schema', () async {
    Directory('${cache.cacheDir}/wrong').createSync(recursive: true);
    File(
      '${cache.cacheDir}/wrong/wrong.schema.json',
    ).writeAsStringSync('{"unrelated": 1}');
    expect(
      cache.read('wrong'),
      throwsA(
        isA<SchemaCacheError>().having(
          (e) => e.message,
          'message',
          contains('no data.__schema'),
        ),
      ),
    );
  });

  test('the previous version rotates on every new write', () async {
    await cache.write('shop', fixtureEnvelope(currency: 'USD'));
    await cache.write('shop', fixtureEnvelope(currency: 'EUR'));

    final previous = await cache.readPrevious('shop');
    expect(previous, isNotNull);
    final currency = previous!.schema.getType('Currency')! as GraphQLEnumType;
    expect(currency.values, ['USD'], reason: 'previous holds the old version');

    final current = await cache.read('shop');
    expect((current.schema.getType('Currency')! as GraphQLEnumType).values, [
      'EUR',
    ]);
  });

  test('readPrevious is null before the first rotation', () async {
    await cache.write('shop', fixtureEnvelope());
    expect(await cache.readPrevious('shop'), isNull);
  });

  test('listSchemas returns the sorted, de-duplicated names', () async {
    await cache.write('zeta', fixtureEnvelope());
    await cache.write('alpha', fixtureEnvelope());
    expect(cache.listSchemas(), ['alpha', 'zeta']);
  });

  test('hasSchema is false for unknown names', () async {
    expect(await cache.hasSchema('nope'), isFalse);
  });
}
