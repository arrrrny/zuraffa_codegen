import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
import 'package:zuraffa_codegen/src/graphql/cache/schema_cache.dart';
import 'package:zuraffa_codegen/src/graphql/introspection/introspection_client.dart';
import 'package:zuraffa_codegen/src/graphql/types/graphql_type.dart';

import '../../support/file_matchers.dart';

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

    expect(File('${cache.cacheDir}/shop/shop.schema.json'), isFile);
    expect(File('${cache.cacheDir}/shop/shop.schema.graphql'), isFile);
    expect(
      File('${cache.cacheDir}/shop.schema.json'),
      isFile,
      reason: 'flat compatibility copy exists',
    );
    expect(
      File('${cache.cacheDir}/shop.schema.graphql'),
      isFile,
      reason: 'flat compatibility SDL copy exists beside the flat JSON copy',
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

  test(
    'the live transport forwards caller headers and closes its client',
    () async {
      final received = <String, String?>{};
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        received['x-api-key'] = request.headers.value('x-api-key');
        await request.drain<void>();
        request.response
          ..statusCode = 200
          ..headers.contentType = ContentType.json
          ..write(jsonEncode(fixtureEnvelope()));
        await request.response.close();
      });
      addTearDown(() => server.close(force: true));

      final endpoint = Uri(
        scheme: 'http',
        host: server.address.host,
        port: server.port,
        path: '/graphql',
      );
      await cache.pull(
        'shop',
        endpoint: endpoint,
        headers: {'X-Api-Key': 's3cret'},
      );

      expect(
        received['x-api-key'],
        's3cret',
        reason: 'the transport applies the caller headers to the request',
      );

      // The transport closes its HttpClient in a `finally`. An unclosed client
      // parks the connection in its keep-alive pool, which the server still
      // counts as a live connection long after the fetch returned.
      var connections = server.connectionsInfo().total;
      for (var attempt = 0; attempt < 200 && connections != 0; attempt++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        connections = server.connectionsInfo().total;
      }
      expect(
        connections,
        0,
        reason: 'the request-scoped client is closed when the fetch ends',
      );
    },
  );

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
    File('${cache.cacheDir}/broken/broken.schema.json')
        .writeAsStringSync('{not json');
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
    File('${cache.cacheDir}/wrong/wrong.schema.json')
        .writeAsStringSync('{"unrelated": 1}');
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
    final artifact = previous!;
    expect(
      artifact.jsonFile.path,
      '${cache.cacheDir}/shop/shop.schema.prev.json',
      reason:
          'the previous artifact lives in the per-name directory, '
          'beside the current one',
    );
    final currency = artifact.schema.getType('Currency')! as GraphQLEnumType;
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

  test('write rejects a data value that is not an object', () {
    // The envelope extraction must classify `data` by what it IS: a
    // non-object `data` is not an envelope, so the failure surfaces as the
    // typed SchemaCacheError rather than a raw member lookup on the value.
    expect(
      cache.write('weird', {'data': 'not-an-object'}),
      throwsA(
        isA<SchemaCacheError>().having(
          (e) => e.message,
          'message',
          contains('no data.__schema'),
        ),
      ),
    );
  });

  test('listSchemas returns the sorted, de-duplicated names', () async {
    await cache.write('zeta', fixtureEnvelope());
    await cache.write('alpha', fixtureEnvelope());
    expect(cache.listSchemas(), ['alpha', 'zeta']);
  });

  test('listSchemas counts per-name directories and flat JSON files', () {
    // A per-name directory with no artifacts inside it: only the directory
    // branch can report this name.
    Directory('${cache.cacheDir}/dirOnly').createSync(recursive: true);
    // A flat compatibility copy with no per-name directory: only the
    // `.schema.json` branch can report this name.
    Directory(cache.cacheDir).createSync(recursive: true);
    File('${cache.cacheDir}/flatOnly.schema.json').writeAsStringSync('{}');
    // A flat SDL copy is not a schema of its own.
    File('${cache.cacheDir}/flatOnly.schema.graphql').writeAsStringSync('');

    expect(cache.listSchemas(), ['dirOnly', 'flatOnly']);
  });

  test('hasSchema is false for unknown names', () async {
    expect(await cache.hasSchema('nope'), isFalse);
  });

  group('rejects unsafe schema names (path traversal)', () {
    test('write rejects ../evil with ZfaMisuseError before writing', () async {
      await expectLater(
        cache.write('../evil', fixtureEnvelope()),
        throwsA(isA<ZfaMisuseError>()),
      );
      // Nothing may be written outside the per-name directory.
      expect(
        File('${tempDir.path}/evil/evil.schema.json'),
        isNot(isFile),
        reason: 'a traversal name must not create artifacts outside the cache',
      );
    });

    test('write rejects a/b with ZfaMisuseError before writing', () async {
      await expectLater(
        cache.write('a/b', fixtureEnvelope()),
        throwsA(isA<ZfaMisuseError>()),
      );
    });

    test('read rejects ../evil with ZfaMisuseError', () async {
      await expectLater(cache.read('../evil'), throwsA(isA<ZfaMisuseError>()));
    });

    test('read rejects a/b with ZfaMisuseError', () async {
      await expectLater(cache.read('a/b'), throwsA(isA<ZfaMisuseError>()));
    });
  });

  group('default transport timeout', () {
    test('a wedged endpoint fails fast instead of hanging', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        await request.drain<void>();
        // Deliberately slow: longer than the client's short requestTimeout,
        // so only a wired-up client timeout can fail this fast. Without the
        // timeout the pull would succeed after the delay and fail here.
        await Future<void>.delayed(const Duration(seconds: 2));
        try {
          request.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(jsonEncode(fixtureEnvelope()));
          await request.response.close();
        } catch (_) {
          // The client already gave up; the late write is moot.
        }
      });
      addTearDown(() => server.close(force: true));

      final fastCache = SchemaCache(
        cacheDir: '${tempDir.path}/.zfa/graphql-fast',
        requestTimeout: const Duration(milliseconds: 300),
      );
      final endpoint = Uri(
        scheme: 'http',
        host: server.address.host,
        port: server.port,
        path: '/graphql',
      );

      await expectLater(
        fastCache.pull('shop', endpoint: endpoint),
        throwsA(anything),
        reason:
            'the default transport must bound the request at requestTimeout',
      );
    });
  });
}
