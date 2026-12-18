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

      expect(body, contains('if (status == 401 || status == 403) {'));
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
}
