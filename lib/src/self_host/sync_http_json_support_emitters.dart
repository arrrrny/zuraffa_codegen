/// The HTTP-JSON transport's private helper emitters (split out of
/// `SyncFactory`).
library;

import 'package:code_builder/code_builder.dart';

import 'package:zuraffa_codegen/src/self_host/sync_config.dart';

extension SyncHttpJsonSupportEmitters on SyncFactoryTarget {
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
          '    headers.removeWhere((key, _) => key.toLowerCase() == '
          '\'authorization\');\n'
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
          'Future<http.Response> attempt() async {\n'
          '  final headers = await _headersFor();\n'
          '  _rejectCleartextCredentials(headers);\n'
          '  return request(headers);\n'
          '}\n'
          'var response = await attempt().timeout(_timeout);\n'
          'if (response.statusCode == 401 && _authorize != null) {\n'
          '  // Bound the callback so it cannot outlive/delay the retry (#2713 finding 10).\n'
          '  await _onUnauthorized?.call().timeout(_timeout);\n'
          '  response = await attempt().timeout(_timeout);\n'
          '}\n'
          'return response;',
        ),
    ),
    Method(
      (m) => m
        ..name = '_dispatch'
        ..returns = refer('Future<http.Response>')
        ..modifier = MethodModifier.async
        ..docs.addAll([
          '/// Sends [request] with [headers] through [_client].',
          '///',
          '/// A redirect is followed ONLY when the request carries no',
          '/// credentials: the default client follows one automatically',
          '/// and copies configured headers onto the new origin, which',
          '/// would hand an `X-API-Key` or a bearer token to an',
          '/// attacker-controlled host. HTTPS alone does not prevent',
          '/// that. Benign headers are not credentials, so they keep the',
          '/// redirect policy on; a `userInfo` in the endpoint URL is a',
          '/// credential wherever it appears.',
        ])
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'request'
              ..type = refer('http.Request'),
          ),
        )
        ..optionalParameters.add(
          Parameter(
            (p) => p
              ..name = 'headers'
              ..named = true
              ..required = true
              ..type = refer('Map<String, String>'),
          ),
        )
        ..body = Code(
          'request.headers.addAll(headers);\n'
          'request.followRedirects = !_carriesCredentials(headers);\n'
          'final streamed = await _client.send(request);\n'
          'return http.Response.fromStream(streamed);',
        ),
    ),
    Method(
      (m) => m
        ..name = '_rejectCleartextCredentials'
        ..returns = refer('void')
        ..docs.addAll([
          '/// Rejects a credential-bearing request to a cleartext endpoint.',
          '///',
          '/// Over `http://` everything travels in the open, so a credential',
          '/// header, a resolved bearer token or an endpoint `userInfo` is',
          '/// refused BEFORE the request leaves the process. A request',
          '/// carrying no credentials is still allowed over HTTP for a',
          '/// plain local endpoint, and a merely benign header never makes',
          '/// a request credential-bearing.',
        ])
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'headers'
              ..type = refer('Map<String, String>'),
          ),
        )
        ..body = Code(
          'if (_endpoint.scheme == \'https\' || !_carriesCredentials(headers)) {\n'
          '  return;\n'
          '}\n'
          'throw AppFailure.unexpected(\n'
          '  message:\n'
          '      \'refusing to send credentials to a cleartext '
          '\${_endpoint.scheme} endpoint\',\n'
          '  code: \'sync.transport.cleartext\',\n'
          ');',
        ),
    ),
    Method(
      (m) => m
        ..name = '_carriesCredentials'
        ..returns = refer('bool')
        ..docs.addAll([
          '/// Whether [headers] or the endpoint itself carries a credential.',
          '///',
          '/// The endpoint\'s `userInfo` is a credential wherever it appears.',
          '/// A header is one unless its name is a known benign name',
          '/// ([_benignHeaders], case-insensitively) with a non-empty value:',
          '/// a denylist of credential names can never be complete',
          '/// (`X-Token`, `Private-Token`, `X-Goog-Api-Key`, …), so an',
          '/// unknown name is treated as a credential.',
        ])
        ..requiredParameters.add(
          Parameter(
            (p) => p
              ..name = 'headers'
              ..type = refer('Map<String, String>'),
          ),
        )
        ..body = Code(
          'if (_endpoint.userInfo.isNotEmpty) return true;\n'
          'return headers.entries.any(\n'
          '  (entry) =>\n'
          '      entry.value.trim().isNotEmpty &&\n'
          '      !_benignHeaders.contains(entry.key.toLowerCase()),\n'
          ');',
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
          'if (status == 401) {\n'
          '  return AppFailure.unauthenticated(\n'
          '    message: \'sync endpoint rejected the credentials\',\n'
          '    provider: _endpoint.host,\n'
          '  );\n'
          '}\n'
          'if (status == 403) {\n'
          '  return AppFailure.policyDenied(\n'
          '    message: \'sync endpoint denied the request\',\n'
          '    code: \'sync.transport.forbidden\',\n'
          '  );\n'
          '}\n'
          'if (status == 410) {\n'
          '  return AppFailure.syncCursorRejected(\n'
          '    message: \'sync endpoint no longer holds the cursor\',\n'
          '  );\n'
          '}\n'
          'if (status == 408) {\n'
          '  return AppFailure.timeout(\n'
          '    message: \'sync endpoint timed out the request\',\n'
          '  );\n'
          '}\n'
          'if (status >= 300 && status < 400) {\n'
          '  return AppFailure.unexpected(\n'
          '    message: \'sync endpoint redirected \$status without following credentials\',\n'
          '    code: \'sync.transport.redirect\',\n'
          '  );\n'
          '}\n'
          'if (status >= 400 && status < 500) {\n'
          '  return AppFailure.unexpected(\n'
          '    message: \'sync endpoint rejected the request \$status\',\n'
          '    code: \'sync.transport.client\',\n'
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
          '///',
          '/// `DateTime.utc` ROLLS OVER an impossible value (`31 Feb` is',
          '/// `3 Mar`, `25:00` is the next day), so the constructed date is',
          '/// read back field by field: anything that moved is not a date',
          '/// the header meant, and answers `null` rather than a wrong',
          '/// wait.',
          '///',
          '/// The one legal rollover is a leap second: RFC 7231 allows',
          '/// `23:59:60`, which `DateTime.utc` normalizes to the next day.',
          '/// Validate that case as `:59` and add the second back; `:60`',
          '/// anywhere else is still rejected.',
        ])
        ..body = Code(
          'final match = _httpDatePattern.firstMatch(value.trim());\n'
          'if (match == null) return null;\n'
          'const months = <String, int>{\n'
          '  \'Jan\': 1, \'Feb\': 2, \'Mar\': 3, \'Apr\': 4, \'May\': 5,\n'
          '  \'Jun\': 6, \'Jul\': 7, \'Aug\': 8, \'Sep\': 9, \'Oct\': 10,\n'
          '  \'Nov\': 11, \'Dec\': 12,\n'
          '};\n'
          'final month = months[match.group(2)];\n'
          'if (month == null) return null;\n'
          'final year = int.parse(match.group(3)!);\n'
          'final day = int.parse(match.group(1)!);\n'
          'final hour = int.parse(match.group(4)!);\n'
          'final minute = int.parse(match.group(5)!);\n'
          'final second = int.parse(match.group(6)!);\n'
          'final isLeapSecond = second == 60 && hour == 23 && minute == 59;\n'
          'final checkedSecond = isLeapSecond ? 59 : second;\n'
          'final date = DateTime.utc(\n'
          '    year, month, day, hour, minute, checkedSecond);\n'
          'if (date.year != year ||\n'
          '    date.month != month ||\n'
          '    date.day != day ||\n'
          '    date.hour != hour ||\n'
          '    date.minute != minute ||\n'
          '    date.second != checkedSecond) {\n'
          '  return null;\n'
          '}\n'
          'return isLeapSecond ? date.add(const Duration(seconds: 1)) : date;',
        ),
    ),
    Method(
      (m) => m
        ..name = '_keyFromWire'
        ..returns = refer('K?')
        ..docs.addAll([
          '/// Decodes an entry\'s key, or `null` when it does not fit `K`.',
          '///',
          '/// When the transport was built with a [decodeKey] hook, the wire',
          '/// value is decoded by it first — that is what lets a non-primitive',
          '/// key (composite, enum, `DateTime`, `Uri`) round trip after `push`',
          '/// encoded it. Without the hook the key must already be a `K`.',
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
        ..body = Code(
          'final decodeKey = _decodeKey;\n'
          'if (decodeKey != null) return decodeKey(key);\n'
          'return key is K ? key : null;',
        ),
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
