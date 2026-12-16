/// The HTTP-JSON transport's private helper emitters (split out of
/// `SyncFactory`).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/sync_factory.dart';

extension SyncHttpJsonSupportEmitters on SyncFactory {
  /// The transport's private helpers: header resolution, the timed send,
  /// the status mapping and the wire decoders.
  List<Method> httpJsonSupportMethods() => [
    Method(
      (m) => m
        ..name = '_headersFor'
        ..returns = refer('Future<Map<String, String>>')
        ..modifier = MethodModifier.async
        ..docs.addAll([
          '/// The request headers: the caller\'s static set, plus the',
          '/// bearer [authorize] resolves when it is configured.',
          '///',
          '/// [authorize] is called per request, so a token it refreshes',
          '/// is used by the next request without rebuilding the transport.',
        ])
        ..body = Code(
          'final headers = <String, String>{..._headers};\n'
          'final authorize = _authorize;\n'
          'if (authorize != null) {\n'
          '  final token = await authorize();\n'
          '  if (token != null && token.isNotEmpty) {\n'
          '    headers[\'authorization\'] = \'Bearer \$token\';\n'
          '  }\n'
          '}\n'
          'return headers;',
        ),
    ),
    Method(
      (m) => m
        ..name = '_send'
        ..returns = refer('Future<http.Response>')
        ..modifier = MethodModifier.async
        ..docs.addAll([
          '/// Runs [request] with the current headers under [_timeout].',
          '///',
          '/// Header resolution happens INSIDE the timed future, so a',
          '/// hanging token refresh is bounded by the same timeout as the',
          '/// request itself.',
          '///',
          '/// A `401` is retried ONCE after re-resolving the headers, which',
          '/// is where a refreshed token is picked up; a second `401` is',
          '/// returned for the status mapping.',
        ])
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'request'
              ..type = refer(
                'Future<http.Response> Function(Map<String, String> headers)',
              ),
          ),
        )
        ..body = Code(
          'Future<http.Response> attempt() async => request(await _headersFor());\n'
          'var response = await attempt().timeout(_timeout);\n'
          'if (response.statusCode == 401 && _authorize != null) {\n'
          '  response = await attempt().timeout(_timeout);\n'
          '}\n'
          'return response;',
        ),
    ),
    Method(
      (m) => m
        ..name = '_statusFailure'
        ..returns = refer('AppFailure?')
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'response'
              ..type = refer('http.Response'),
          ),
        )
        ..body = Code(
          'final status = response.statusCode;\n'
          'if (status >= 200 && status < 300) return null;\n'
          'final retryAfter = _retryAfter(response);\n'
          'if (status == 429) {\n'
          '  return AppFailure.rateLimit(\n'
          '    message: \'sync endpoint rate-limited the request\',\n'
          '    retryAfter: retryAfter,\n'
          '    scope: _endpoint.host,\n'
          '  );\n'
          '}\n'
          'if (status == 401 || status == 403) {\n'
          '  return AppFailure.unauthenticated(\n'
          '    message: \'sync endpoint rejected the credentials\',\n'
          '    provider: _endpoint.host,\n'
          '  );\n'
          '}\n'
          'if (status == 410) {\n'
          '  return AppFailure.syncCursorRejected(\n'
          '    message: \'sync endpoint no longer holds the cursor\',\n'
          '  );\n'
          '}\n'
          'return AppFailure.network(\n'
          '  message: \'sync endpoint answered \$status\',\n'
          '  statusCode: status,\n'
          '  retryAfter: retryAfter,\n'
          '  requestUri: response.request?.url ?? _endpoint,\n'
          ');',
        ),
    ),
    Method(
      (m) => m
        ..name = '_retryAfter'
        ..returns = refer('Duration?')
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'response'
              ..type = refer('http.Response'),
          ),
        )
        ..docs.addAll([
          '/// The wait a `Retry-After` header asks for, or `null`.',
          '///',
          '/// Both wire forms are accepted: delay-seconds and an HTTP-date.',
          '/// A past date clamps to zero; an unparseable value is `null`.',
        ])
        ..body = Code(
          'final value =\n'
          '    response.headers[\'retry-after\'] ?? response.headers[\'Retry-After\'];\n'
          'if (value == null) return null;\n'
          'final seconds = int.tryParse(value.trim());\n'
          'if (seconds != null) {\n'
          '  return seconds < 0 ? Duration.zero : Duration(seconds: seconds);\n'
          '}\n'
          'final date = _parseHttpDate(value);\n'
          'if (date == null) return null;\n'
          'final wait = date.difference(_clock.now().toUtc());\n'
          'return wait.isNegative ? Duration.zero : wait;',
        ),
    ),
    Method(
      (m) => m
        ..name = '_parseHttpDate'
        ..returns = refer('DateTime?')
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'value'
              ..type = refer('String'),
          ),
        )
        ..docs.addAll([
          '/// Parses an RFC 7231 HTTP-date (IMF-fixdate), or `null`.',
          '///',
          '/// `DateTime.tryParse` accepts ISO-8601 only, so the',
          '/// `Retry-After` date form (`Wed, 21 Oct 2015 07:28:00 GMT`)',
          '/// is decoded here instead of being silently dropped.',
        ])
        ..body = Code(
          'final match = RegExp(\n'
          '  r\'^[A-Za-z]{3},\\s*(\\d{1,2})\\s+([A-Za-z]{3})\\s+(\\d{4})\\s+\'\n'
          '  r\'(\\d{2}):(\\d{2}):(\\d{2})\\s+GMT\$\',\n'
          ').firstMatch(value.trim());\n'
          'if (match == null) return null;\n'
          'const months = <String, int>{\n'
          '  \'Jan\': 1, \'Feb\': 2, \'Mar\': 3, \'Apr\': 4, \'May\': 5,\n'
          '  \'Jun\': 6, \'Jul\': 7, \'Aug\': 8, \'Sep\': 9, \'Oct\': 10,\n'
          '  \'Nov\': 11, \'Dec\': 12,\n'
          '};\n'
          'final month = months[match.group(2)];\n'
          'if (month == null) return null;\n'
          'return DateTime.utc(\n'
          '  int.parse(match.group(3)!),\n'
          '  month,\n'
          '  int.parse(match.group(1)!),\n'
          '  int.parse(match.group(4)!),\n'
          '  int.parse(match.group(5)!),\n'
          '  int.parse(match.group(6)!),\n'
          ');',
        ),
    ),
    Method(
      (m) => m
        ..name = '_keyFromWire'
        ..returns = refer('K?')
        ..docs.addAll([
          '/// Decodes an entry\'s key, or `null` when it does not fit `K`.',
          '///',
          '/// [key] is the encoded key `push` wrote — a scalar, or the',
          '/// composite map — so the round trip is symmetric: what a push',
          '/// encoded is exactly what a pull decodes. A `null` answer is an',
          '/// entry this transport cannot address: a typed pull failure,',
          '/// never a dropped patch and never a thrown exception.',
        ])
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'key'
              ..type = refer('Object?'),
          ),
        )
        ..body = Code('return key is K ? key : null;'),
    ),
    Method(
      (m) => m
        ..name = '_keyFailure'
        ..returns = refer('AppFailure')
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'key'
              ..type = refer('Object?'),
          ),
        )
        ..body = Code(
          'return AppFailure.boundaryViolation(\n'
          '  message: \'sync pull key did not decode to \$K\',\n'
          '  violations: const <FieldViolation>[],\n'
          '  code: \'sync.pull.key\',\n'
          ');',
        ),
    ),
    Method(
      (m) => m
        ..name = 'close'
        ..returns = refer('Future<void>')
        ..modifier = MethodModifier.async
        ..docs.addAll([
          '/// Closes the client when this transport created it.',
          '///',
          '/// An injected client belongs to its caller, so it is left open.',
        ])
        ..body = Code('if (_ownsClient) _client.close();'),
    ),
  ];
}
