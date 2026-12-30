/// The HTTP-JSON transport emitters (split out of `SyncFactory`).
///
/// Every member moves here verbatim; `SyncFactory` keeps only its
/// constants, `emit()` orchestration and this extension import set.
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/sync_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_emit_support.dart';
import 'package:zuraffa_codegen/src/self_host/sync_http_json_support_emitters.dart';

extension SyncHttpJsonEmitters on SyncFactory {
  /// The HTTP-JSON transport module.
  Library httpJsonLibrary() => Library(
    (b) => b
      ..directives.addAll([
        Directive.import('dart:async'),
        Directive.import('dart:convert'),
        Directive.import('package:http/http.dart', as: 'http'),
        // The default clock is the capability axis' provider: a private
        // `ClockService` implementation declared here was a ZFA002 finding
        // on the generated facade (arrrrny/zuraffa_codegen#1179).
        Directive.import('../data/providers/system_clock_provider.dart'),
        durableImport(),
        runtimeImport(),
        annotationImport(),
      ])
      ..body.addAll([httpJsonClass()]),
  );

  /// `HttpJsonSyncTransport<T, K>` — REST sync against a JSON endpoint.
  Class httpJsonClass() => Class(
    (b) => b
      ..name = 'HttpJsonSyncTransport'
      ..types.addAll([entityTypeParam(), keyTypeParam()])
      ..implements.add(refer('ZfaSyncTransport<T, K>'))
      ..docs.addAll([
        '/// A REST `ZfaSyncTransport` speaking JSON over `package:http`.',
        '///',
        '/// Both operations address the same endpoint, [baseUri] resolved with',
        '/// [resource]: a `GET` answers the remote patches since the requested',
        '/// cursor, a `POST` pushes the merged batch under its idempotency key.',
        '///',
        '/// The pull envelope is `{"cursor": <string|null>, "entries":',
        '/// [{"key": …, "patch": …}]}`; the cursor is sent back as the `cursor`',
        '/// query parameter, and a `410 Gone` answers',
        '/// `SyncCursorRejectedFailure`. A `429` answers `RateLimitFailure`',
        '/// carrying `Retry-After`, a `401` answers `UnauthenticatedFailure`,',
        '/// a `403` answers `PolicyDeniedFailure` (authorization, not an',
        '/// expired login), a `408` answers `TimeoutFailure`, and every other',
        '/// 4xx answers a non-retryable client failure — retrying a `400` or',
        '/// `422` can never change the answer. Every 5xx answers',
        '/// `NetworkFailure` carrying the status, retry-after and request URI.',
        '///',
        '/// The body shape is the caller\'s, through [encodePatch] and',
        '/// [decodePatch]. Routing the encoding through supplied functions',
        '/// keeps the transport free of per-entity wire logic, which is what',
        '/// lets one adapter serve every entity.',
      ])
      ..constructors.add(
        Constructor(
          (c) => c
            ..docs.addAll([
              '/// Creates a transport over [baseUri] and [resource].',
              '///',
              '/// [client] defaults to a fresh `http.Client`; pass one to reuse',
              '/// a connection pool or to inject a test double. A rate limit,',
              '/// an authentication rejection and a stale cursor become their',
              '/// own failure kinds, so `ZfaSyncWorker` backs off, asks for a',
              '/// login or drops the cursor instead of retrying blindly.',
              '///',
              '/// Pass [decodeKey] to decode a non-primitive key (a composite,',
              '/// an enum, a `DateTime` or a `Uri`) on pull; without it the',
              '/// key must already be a `K`.',
            ])
            ..requiredParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'baseUri'
                  ..type = refer('Uri'),
              ),
              Parameter(
                (p) => p
                  ..name = 'resource'
                  ..type = refer('String'),
              ),
            ])
            ..optionalParameters.addAll([
              Parameter(
                (p) => p
                  ..name = 'client'
                  ..named = true
                  ..type = refer('http.Client?'),
              ),
              Parameter(
                (p) => p
                  ..name = 'headers'
                  ..named = true
                  ..type = refer('Map<String, String>')
                  ..defaultTo = const Code('const <String, String>{}'),
              ),
              Parameter(
                (p) => p
                  ..name = 'timeout'
                  ..named = true
                  ..type = refer('Duration')
                  ..defaultTo = const Code('const Duration(seconds: 30)'),
              ),
              Parameter(
                (p) => p
                  ..name = 'clock'
                  ..named = true
                  ..type = refer('ClockService?'),
              ),
              Parameter(
                (p) => p
                  ..name = 'authorize'
                  ..named = true
                  ..type = refer('Future<String?> Function()?'),
              ),
              Parameter(
                (p) => p
                  ..name = 'onUnauthorized'
                  ..named = true
                  ..type = refer('Future<void> Function()?'),
              ),
              Parameter(
                (p) => p
                  ..name = 'encodeKey'
                  ..named = true
                  ..required = true
                  ..type = refer('Object? Function(K key)'),
              ),
              Parameter(
                (p) => p
                  ..name = 'decodeKey'
                  ..named = true
                  ..type = refer('K? Function(Object? json)?'),
              ),
              Parameter(
                (p) => p
                  ..name = 'encodePatch'
                  ..named = true
                  ..required = true
                  ..type = refer('Object? Function(ZorphyPatch<T> patch)'),
              ),
              Parameter(
                (p) => p
                  ..name = 'decodePatch'
                  ..named = true
                  ..required = true
                  ..type = refer('ZorphyPatch<T> Function(Object? json)'),
              ),
            ])
            ..initializers.addAll([
              Code('_endpoint = baseUri.resolve(resource)'),
              Code('_ownsClient = client == null'),
              Code('_client = client ?? http.Client()'),
              Code('_headers = Map<String, String>.unmodifiable(headers)'),
              Code('_timeout = timeout'),
              Code('_clock = clock ?? const SystemClockProvider()'),
              Code('_authorize = authorize'),
              Code('_onUnauthorized = onUnauthorized'),
              Code('_encodeKey = encodeKey'),
              Code('_decodeKey = decodeKey'),
              Code('_encodePatch = encodePatch'),
              Code('_decodePatch = decodePatch'),
            ]),
        ),
      )
      ..fields.addAll([
        Field(
          (f) => f
            ..name = '_endpoint'
            ..modifier = FieldModifier.final$
            ..type = refer('Uri'),
        ),
        Field(
          (f) => f
            ..name = '_client'
            ..modifier = FieldModifier.final$
            ..type = refer('http.Client'),
        ),
        Field(
          (f) => f
            ..name = '_ownsClient'
            ..modifier = FieldModifier.final$
            ..type = refer('bool'),
        ),
        Field(
          (f) => f
            ..name = '_headers'
            ..modifier = FieldModifier.final$
            ..type = refer('Map<String, String>'),
        ),
        Field(
          (f) => f
            ..name = '_timeout'
            ..modifier = FieldModifier.final$
            ..type = refer('Duration'),
        ),
        Field(
          (f) => f
            ..name = '_clock'
            ..modifier = FieldModifier.final$
            ..type = refer('ClockService'),
        ),
        Field(
          (f) => f
            ..name = '_authorize'
            ..modifier = FieldModifier.final$
            ..type = refer('Future<String?> Function()?'),
        ),
        Field(
          (f) => f
            ..name = '_onUnauthorized'
            ..modifier = FieldModifier.final$
            ..type = refer('Future<void> Function()?'),
        ),
        Field(
          (f) => f
            ..name = '_encodeKey'
            ..modifier = FieldModifier.final$
            ..type = refer('Object? Function(K key)'),
        ),
        Field(
          (f) => f
            ..name = '_decodeKey'
            ..modifier = FieldModifier.final$
            ..type = refer('K? Function(Object? json)?'),
        ),
        Field(
          (f) => f
            ..name = '_encodePatch'
            ..modifier = FieldModifier.final$
            ..type = refer('Object? Function(ZorphyPatch<T> patch)'),
        ),
        Field(
          (f) => f
            ..name = '_decodePatch'
            ..modifier = FieldModifier.final$
            ..type = refer('ZorphyPatch<T> Function(Object? json)'),
        ),
        // Compiled once: a per-call RegExp pays the pattern compile on
        // every Retry-After parse.
        Field(
          (f) => f
            ..name = '_httpDatePattern'
            ..static = true
            ..modifier = FieldModifier.final$
            ..type = refer('RegExp')
            ..assignment = const Code(
              'RegExp(\n'
              "  r'^[A-Za-z]{3},\\s*(\\d{1,2})\\s+([A-Za-z]{3})\\s+(\\d{4})\\s+'\n"
              "  r'(\\d{2}):(\\d{2}):(\\d{2})\\s+GMT\$',\n"
              ')',
            ),
        ),
        // The header names that never carry a credential. Every OTHER
        // name is treated as one: a denylist of credential names can
        // never be complete (`X-Token`, `Private-Token`, `X-Goog-Api-Key`,
        // …), and refusing a cleartext request or disabling redirects on
        // a benign header is far cheaper than replaying a secret to
        // another origin.
        Field(
          (f) => f
            ..name = '_benignHeaders'
            ..static = true
            ..modifier = FieldModifier.constant
            ..type = refer('Set<String>')
            ..assignment = const Code(
              '<String>{\n'
              "  'accept',\n"
              "  'accept-encoding',\n"
              "  'accept-language',\n"
              "  'cache-control',\n"
              "  'content-language',\n"
              "  'content-type',\n"
              "  'idempotency-key',\n"
              "  'if-match',\n"
              "  'if-modified-since',\n"
              "  'if-none-match',\n"
              "  'pragma',\n"
              "  'traceparent',\n"
              "  'tracestate',\n"
              "  'user-agent',\n"
              "  'x-correlation-id',\n"
              "  'x-request-id',\n"
              '}',
            ),
        ),
      ])
      ..methods.addAll([
        Method(
          (m) => m
            ..name = 'remotePatches'
            ..returns = refer('Future<Result<ZfaSyncPull<T, K>, AppFailure>>')
            ..modifier = MethodModifier.async
            ..annotations.add(refer('override'))
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'cursor'
                  ..named = true
                  ..type = refer('String?'),
              ),
            )
            ..body = Code(
              'final target = cursor == null\n'
              '    ? _endpoint\n'
              '    : _endpoint.replace(\n'
              '        queryParameters: <String, Object>{\n'
              '          ..._endpoint.queryParametersAll,\n'
              '          \'cursor\': <String>[cursor],\n'
              '        },\n'
              '      );\n'
              'final http.Response response;\n'
              'try {\n'
              '  response = await _send(\n'
              '    (headers) => _dispatch(\n'
              '      http.Request(\'GET\', target),\n'
              '      headers: headers,\n'
              '    ),\n'
              '  );\n'
              '} on TimeoutException {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '    AppFailure.timeout(\n'
              '      message: \'sync pull timed out after \${_timeout.inSeconds}s\',\n'
              '    ),\n'
              '  );\n'
              '} on Object catch (error, stackTrace) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '    AppFailure.from(error, stackTrace),\n'
              '  );\n'
              '}\n'
              'final failure = _statusFailure(response);\n'
              'if (failure != null) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(failure);\n'
              '}\n'
              'final Object? decoded;\n'
              'try {\n'
              '  decoded = jsonDecode(response.body);\n'
              '} on FormatException catch (error) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '    AppFailure.boundaryViolation(\n'
              '      message: \'sync pull answered invalid JSON: \$error\',\n'
              '      violations: const <FieldViolation>[],\n'
              '      code: \'sync.pull.body\',\n'
              '    ),\n'
              '  );\n'
              '}\n'
              'if (decoded is! Map) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '    AppFailure.boundaryViolation(\n'
              '      message: \'sync pull answered a non-object body\',\n'
              '      violations: const <FieldViolation>[],\n'
              '      code: \'sync.pull.body\',\n'
              '    ),\n'
              '  );\n'
              '}\n'
              'final envelope = Map<String, Object?>.from(decoded);\n'
              'final next = envelope[\'cursor\'];\n'
              'if (next != null && next is! String) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '    AppFailure.boundaryViolation(\n'
              '      message: \'sync pull cursor is not a string\',\n'
              '      violations: const <FieldViolation>[],\n'
              '      code: \'sync.pull.cursor\',\n'
              '    ),\n'
              '  );\n'
              '}\n'
              'final elements = envelope[\'entries\'];\n'
              'if (elements is! List) {\n'
              '  return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '    AppFailure.boundaryViolation(\n'
              '      message: \'sync pull answered a non-list entries\',\n'
              '      violations: const <FieldViolation>[],\n'
              '      code: \'sync.pull.body\',\n'
              '    ),\n'
              '  );\n'
              '}\n'
              'final patches = <K, ZorphyPatch<T>>{};\n'
              'for (final element in elements) {\n'
              '  if (element is! Map) {\n'
              '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '      AppFailure.boundaryViolation(\n'
              '        message: \'sync pull entry is not a JSON object\',\n'
              '        violations: const <FieldViolation>[],\n'
              '        code: \'sync.pull.entry\',\n'
              '      ),\n'
              '    );\n'
              '  }\n'
              '  final entry = Map<String, Object?>.from(element);\n'
              '  final key = entry[\'key\'];\n'
              '  final K? decodedKey;\n'
              '  try {\n'
              '    decodedKey = _keyFromWire(key);\n'
              '  } on Object catch (error) {\n'
              '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '      _keyFailure(key),\n'
              '    );\n'
              '  }\n'
              '  if (decodedKey == null) {\n'
              '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '      _keyFailure(key),\n'
              '    );\n'
              '  }\n'
              '  final ZorphyPatch<T> patch;\n'
              '  try {\n'
              '    patch = _decodePatch(entry[\'patch\']);\n'
              '  } on Object catch (error) {\n'
              '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '      AppFailure.boundaryViolation(\n'
              '        message: \'sync pull patch is corrupt: \$error\',\n'
              '        violations: const <FieldViolation>[],\n'
              '        code: \'sync.pull.patch\',\n'
              '      ),\n'
              '    );\n'
              '  }\n'
              '  if (patches.containsKey(decodedKey)) {\n'
              '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
              '      AppFailure.boundaryViolation(\n'
              '        message: \'sync pull entry repeats a key\',\n'
              '        violations: const <FieldViolation>[],\n'
              '        code: \'sync.pull.duplicate\',\n'
              '      ),\n'
              '    );\n'
              '  }\n'
              '  patches[decodedKey] = patch;\n'
              '}\n'
              'return Ok<ZfaSyncPull<T, K>, AppFailure>(\n'
              '  ZfaSyncPull<T, K>(patches: patches, cursor: next as String?),\n'
              ');',
            ),
        ),
        Method(
          (m) => m
            ..name = 'push'
            ..returns = refer('Future<Result<void, AppFailure>>')
            ..modifier = MethodModifier.async
            ..annotations.add(refer('override'))
            ..requiredParameters.add(
              Parameter(
                (p) => p
                  ..name = 'patches'
                  ..type = refer('Map<K, ZorphyPatch<T>>'),
              ),
            )
            ..optionalParameters.add(
              Parameter(
                (p) => p
                  ..name = 'idempotencyKey'
                  ..named = true
                  ..required = true
                  ..type = refer('String'),
              ),
            )
            ..body = Code(
              'final body = <Map<String, Object?>>[];\n'
              'for (final entry in patches.entries) {\n'
              '  final Object? encodedKey;\n'
              '  try {\n'
              '    encodedKey = _encodeKey(entry.key);\n'
              '  } on Object catch (error) {\n'
              '    return Err<void, AppFailure>(\n'
              '      AppFailure.boundaryViolation(\n'
              '        message: \'sync push key could not be encoded: \$error\',\n'
              '        violations: const <FieldViolation>[],\n'
              '        code: \'sync.push.key\',\n'
              '      ),\n'
              '    );\n'
              '  }\n'
              '  final Object? encodedPatch;\n'
              '  try {\n'
              '    encodedPatch = _encodePatch(entry.value);\n'
              '  } on Object catch (error) {\n'
              '    return Err<void, AppFailure>(\n'
              '      AppFailure.boundaryViolation(\n'
              '        message: \'sync push patch could not be encoded: \$error\',\n'
              '        violations: const <FieldViolation>[],\n'
              '        code: \'sync.push.patch\',\n'
              '      ),\n'
              '    );\n'
              '  }\n'
              '  body.add(<String, Object?>{\'key\': encodedKey, \'patch\': encodedPatch});\n'
              '}\n'
              'final http.Response response;\n'
              'try {\n'
              '  response = await _send(\n'
              '    (headers) => _dispatch(\n'
              '      http.Request(\'POST\', _endpoint)\n'
              '        ..headers.addAll(<String, String>{\n'
              '          \'content-type\': \'application/json\',\n'
              '          \'idempotency-key\': idempotencyKey,\n'
              '        })\n'
              '        ..body = jsonEncode(body),\n'
              '      headers: headers,\n'
              '    ),\n'
              '  );\n'
              '} on TimeoutException {\n'
              '  return Err<void, AppFailure>(\n'
              '    AppFailure.timeout(\n'
              '      message: \'sync push timed out after \${_timeout.inSeconds}s\',\n'
              '    ),\n'
              '  );\n'
              '} on Object catch (error, stackTrace) {\n'
              '  return Err<void, AppFailure>(AppFailure.from(error, stackTrace));\n'
              '}\n'
              'final failure = _statusFailure(response);\n'
              'if (failure != null) return Err<void, AppFailure>(failure);\n'
              'return const Ok<void, AppFailure>(null);',
            ),
        ),
        ...httpJsonSupportMethods(),
      ]),
  );
}
