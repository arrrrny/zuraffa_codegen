import 'package:test/test.dart';

import 'package:zuraffa_codegen/src/core/builder/code_builder_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_factory.dart';
import 'package:zuraffa_codegen/src/self_host/sync_http_json_emitters.dart';
import 'package:zuraffa_codegen/src/self_host/sync_http_json_support_emitters.dart';

/// Pairing test for [SyncHttpJsonSupportEmitters] (AGENTS.md rule 11): the
/// extension holds the transport's private helpers, and the module must render
/// every one of them.
void main() {
  const factory = SyncFactory();

  test('the support methods are the transport private helpers', () {
    expect(
      factory.httpJsonSupportMethods().map((m) => m.name).toList(),
      <String>[
        '_headersFor',
        '_send',
        '_dispatch',
        '_rejectCleartextCredentials',
        '_carriesCredentials',
        '_statusFailure',
        '_retryAfter',
        '_parseHttpDate',
        '_keyFromWire',
        '_keyFailure',
        'close',
      ],
    );
  });

  test('every support method is rendered into the HTTP-JSON module', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    for (final method in factory.httpJsonSupportMethods()) {
      expect(body, contains('${method.name}('.trim()));
    }
  });

  /// The survivors the secondary mutation sweep filed for this part, each
  /// pinned by its exact emitted fragment.
  test(
    'the support methods pin their guards, header names and month table',
    () {
      final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());

      expect(
        body,
        contains(
          "response.headers['retry-after'] ?? "
          "response.headers['Retry-After'];",
        ),
      );
      expect(body, contains("'Oct': 10,"));
      expect(body, contains("'Nov': 11,"));
      expect(body, contains("'Dec': 12,"));
    },
  );

  test('the HTTP-JSON module preserves a legal leap second only at 23:59', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());
    expect(
      body,
      contains(
        'final isLeapSecond = second == 60 && hour == 23 && minute == 59;',
      ),
    );
    expect(body, contains('final checkedSecond = isLeapSecond ? 59 : second;'));
    expect(
      body,
      contains('DateTime.utc(year, month, day, hour, minute, checkedSecond)'),
    );
    expect(body, contains('date.second != checkedSecond'));
    expect(
      body,
      contains(
        'return isLeapSecond ? date.add(const Duration(seconds: 1)) : date;',
      ),
    );
  });

  /// Issue #1159: a status is classified by what it means, so a permanent
  /// client error is never retried and a 403 is not read as an expired login.
  test('the status mapping separates auth, policy and permanent 4xx', () {
    final body = CodeBuilderFactory.emit(factory.httpJsonLibrary());

    // 401 alone is the authentication answer; 403 is authorization.
    expect(body, contains('if (status == 401) {'));
    expect(body, contains('return AppFailure.unauthenticated('));
    expect(body, contains('if (status == 403) {'));
    expect(body, contains('return AppFailure.policyDenied('));

    // 408 is the one retryable 4xx timeout; 429 is handled before it.
    expect(body, contains('if (status == 408) {'));
    expect(body, contains('return AppFailure.timeout('));

    // Every other 4xx is permanent: retrying cannot change the request.
    expect(body, contains('if (status >= 400 && status < 500) {'));
    expect(body, contains('return AppFailure.unexpected('));
    expect(body, contains("code: 'sync.transport.client',"));

    // Order is part of the contract: each special 4xx must be matched
    // before the generic branch, or it degrades to a permanent failure.
    final generic = body.indexOf('if (status >= 400 && status < 500) {');
    expect(generic, isNonNegative);
    for (final special in <String>[
      'if (status == 429) {',
      'if (status == 410) {',
      'if (status == 408) {',
    ]) {
      expect(
        body.indexOf(special),
        allOf(isNonNegative, lessThan(generic)),
        reason: '$special must be emitted before the generic 4xx branch',
      );
    }
  });
}
