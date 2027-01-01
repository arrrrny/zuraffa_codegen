import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_http_json_emitters.dart';

/// Pairing test for [SyncHttpJsonEmitters] (AGENTS.md rule 11): the extension is the
/// HTTP-JSON module's only source, so its members are asserted directly and
/// tied back to the module [SyncFactory.emit] writes.
void main() {
  const factory = SyncFactory();
  const version = '9.9.9';

  String moduleBody() {
    final content = factory
        .emit(coreVersion: version)
        .singleWhere((op) => op.path == SyncFactory.httpJsonPath)
        .content!;
    return content.substring(content.indexOf('\n\n') + 2);
  }

  test('httpJsonLibrary is exactly the emitted HTTP-JSON module body', () {
    expect(moduleBody(), CodeBuilderFactory.emit(factory.httpJsonLibrary()));
  });

  test('the HTTP-JSON module declares the types the members build', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    expect(body, contains('HttpJsonSyncTransport'));
    expect(factory.httpJsonClass().name, 'HttpJsonSyncTransport');
    expect(body, contains('Duration(seconds: 30)'));
    expect(body, contains("message: 'sync pull answered a non-list entries',"));
  });

  test('the HTTP-JSON module narrows the cleartext refusal to credentials', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    // An allowlist, not a denylist: an unknown header name is a credential.
    expect(body, contains('static const Set<String> _benignHeaders'));
    expect(body, isNot(contains('_credentialHeaders')));
    expect(body, contains("'accept',"));
    expect(body, contains("'accept-language',"));
    expect(body, contains("'content-type',"));
    expect(body, contains("'idempotency-key',"));
    expect(body, contains("'user-agent',"));
    expect(body, contains("'x-request-id',"));
    expect(body, contains('_endpoint.userInfo.isNotEmpty'));
    expect(body, contains('entry.value.trim().isNotEmpty'));
    expect(body, contains('!_benignHeaders.contains(entry.key.toLowerCase())'));
    // Finding 8: the eight names the base emitted are restored beside the two
    // new ones, so a conditional request or trace header never reads as a
    // credential and rejects a cleartext pull/push before sending.
    for (final name in <String>[
      'content-language',
      'if-match',
      'if-modified-since',
      'if-none-match',
      'pragma',
      'traceparent',
      'tracestate',
      'x-correlation-id',
    ]) {
      expect(body, contains("'$name',"), reason: '$name is a benign header');
    }
    expect(
      body,
      contains('request.followRedirects = !_carriesCredentials(headers);'),
    );
    expect(body, isNot(contains('request.followRedirects = headers.isEmpty;')));
  });

  test('the HTTP-JSON module hoists and validates the HTTP-date pattern', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    expect(body, contains('static final RegExp _httpDatePattern'));
    expect(
      body,
      contains('final match = _httpDatePattern.firstMatch(value.trim());'),
    );
    expect(body, isNot(contains('final match = RegExp(')));
    expect(body, contains('date.month != month'));
    expect(body, contains('date.day != day'));
    expect(body, contains('date.hour != hour'));
  });

  test('the HTTP-JSON module keeps repeated query parameters', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    expect(body, contains('queryParameters: <String, Object>{'));
    expect(body, contains('..._endpoint.queryParametersAll,'));
    expect(body, contains("'cursor': <String>[cursor],"));
    expect(body, isNot(contains('..._endpoint.queryParameters,')));
  });

  test('the HTTP-JSON module rejects a duplicate pull key', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    expect(body, contains('if (patches.containsKey(decodedKey)) {'));
    expect(body, contains("code: 'sync.pull.duplicate',"));
  });

  test('the HTTP-JSON module catches both push encoders', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    expect(body, contains('encodedKey = _encodeKey(entry.key);'));
    expect(body, contains("code: 'sync.push.key',"));
    expect(body, contains('encodedPatch = _encodePatch(entry.value);'));
    expect(body, contains("code: 'sync.push.patch',"));
  });

  test('the HTTP-JSON push request declares its JSON content type', () {
    // A mutation survivor (issue #1542): `builtin.arith.sub_0` turned the
    // emitted header name into `content+type` and the suite still passed —
    // nothing asserted the push request's headers. Pin the whole header map
    // so a renamed header cannot slip through silently.
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    expect(
      body,
      contains(
        '            ..headers.addAll(<String, String>{\n'
        "              'content-type': 'application/json',\n"
        "              'idempotency-key': idempotencyKey,\n"
        '            })',
      ),
      reason: 'the push request must send JSON under the content-type header',
    );
  });

  test('the default clock is the shared capability provider (ZFA002)', () {
    // A private `ClockService` implementation emitted beside the transport
    // was a ZFA002 finding: a concrete provider must live under a
    // `providers/` segment (arrrrny/zuraffa_codegen#1179). The transport now
    // reuses the capability axis' provider instead of declaring its own.
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    expect(body, isNot(contains('_SystemClock')));
    expect(
      body,
      contains("import '../data/providers/system_clock_provider.dart';"),
    );
    expect(body, contains('_clock = clock ?? const SystemClockProvider()'));
  });

  // #2039: the transport gains an optional named onUnauthorized callback,
  // keeping authorize()'s existing type/signature backwards compatible.
  test('the HTTP-JSON transport declares an optional onUnauthorized hook', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    // Constructor: an optional named callback of the void-taking shape.
    expect(
      body,
      contains('Future<void> Function()? onUnauthorized'),
      reason: 'the constructor must take an optional named onUnauthorized',
    );
    // Field: the callback is stored beside _authorize.
    expect(
      body,
      contains('final Future<void> Function()? _onUnauthorized'),
      reason: 'the class must hold an _onUnauthorized field',
    );
    // Initializer: the constructor parameter is wired to the field.
    expect(
      body,
      contains('_onUnauthorized = onUnauthorized'),
      reason:
          'the constructor must initialize _onUnauthorized from the parameter',
    );
    // Backwards compatibility: authorize keeps its exact type.
    expect(
      body,
      contains('Future<String?> Function()? authorize'),
      reason: 'authorize keeps its existing Future<String?> Function()? type',
    );
  });

  // #2129: the transport gains an optional decodeKey hook so a non-primitive
  // key (composite, enum, DateTime, Uri) round-trips on pull after push
  // encoded it; omitting it keeps the `key is K` behavior.
  test('the HTTP-JSON transport declares an optional decodeKey hook', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    // Constructor: an optional named callback — not required, so every
    // existing caller compiles unchanged.
    expect(
      body,
      contains('K? Function(Object? json)? decodeKey'),
      reason: 'the constructor must take an optional named decodeKey',
    );
    expect(
      body,
      isNot(contains('required K? Function(Object? json)? decodeKey')),
      reason: 'decodeKey must stay optional',
    );
    // Field: the hook is stored beside _encodeKey.
    expect(
      body,
      contains('final K? Function(Object? json)? _decodeKey'),
      reason: 'the class must hold an _decodeKey field',
    );
    // Initializer: the constructor parameter is wired to the field.
    expect(
      body,
      contains('_decodeKey = decodeKey'),
      reason: 'the constructor must initialize _decodeKey from the parameter',
    );
    // Backwards compatibility: encodeKey keeps its exact required type.
    expect(
      body,
      contains('required Object? Function(K key) encodeKey'),
      reason: 'encodeKey keeps its exact required type',
    );
  });

  test('the emitted pull loop catches a throwing decodeKey and answers sync.pull.key', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    // The pull loop must route the key decode through _keyFromWire inside a
    // try, so a throwing decodeKey never escapes remotePatches: it becomes
    // the typed boundaryViolation with code 'sync.pull.key'.
    expect(
      body,
      contains('decodedKey = _keyFromWire(key);'),
      reason: 'the pull loop must decode the entry key through _keyFromWire',
    );
    expect(
      body,
      contains('} on Object {'),
      reason: 'the pull loop must catch a throwing _keyFromWire',
    );
    expect(
      body,
      contains('if (decodedKey == null) {'),
      reason: 'a null decode stays a typed pull failure',
    );
    expect(
      body,
      contains("code: 'sync.pull.key',"),
      reason: 'the key failure keeps the sync.pull.key code',
    );
  });

  test('the emitted pull decodes the body as UTF-8 via bodyBytes', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    // #2187: Response.body falls back to latin1 when the server omits
    // `; charset=utf-8`, corrupting non-ASCII UTF-8. The generated pull
    // must decode the bytes as UTF-8 explicitly.
    expect(
      body,
      contains('jsonDecode(utf8.decode(response.bodyBytes))'),
      reason: 'the generated pull must decode UTF-8 via bodyBytes',
    );
    expect(
      body,
      isNot(contains('jsonDecode(response.body)')),
      reason: 'the latin1 Response.body decode must be gone',
    );
  });

  test(
    'the emitted bearer replaces a differently-cased static Authorization',
    () {
      final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
      // #2187: the static header set is copied first; assigning
      // `headers['authorization']` without stripping a differently-cased
      // existing key would send two Authorization values joined by a comma.
      expect(
        body,
        contains(
          "removeWhere((key, _) => key.toLowerCase() == 'authorization')",
        ),
        reason:
            'the bearer must strip a case-insensitive existing authorization',
      );
      expect(
        body,
        contains("headers['authorization'] = 'Bearer \$token';"),
        reason: 'the bearer assignment itself stays',
      );
    },
  );
}
