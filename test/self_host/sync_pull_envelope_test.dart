/// Pairs with `lib/src/self_host/sync_pull_envelope.dart`.
library;

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/self_host/sync_pull_envelope.dart';

/// The key-decode block the HTTP transport emits, passed through the shared
/// builder to prove the parameter is inserted verbatim between the entry map
/// and the patch decode.
const String _httpKeySetup =
    "  final key = entry['key'];\n"
    '  final decodedKey = _keyFromWire(key);\n'
    '  if (decodedKey == null) {\n'
    '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
    '      _keyFailure(key),\n'
    '    );\n'
    '  }\n';

void main() {
  group('pullEnvelopeCode', () {
    test(
      'HTTP dialect: sync.pull codes, _keyFromWire key setup, elements var',
      () {
        final body = pullEnvelopeCode(
          payloadVar: 'decoded',
          messagePrefix: 'sync pull',
          codePrefix: 'sync.pull',
          entriesErrorCode: 'sync.pull.body',
          entriesVar: 'elements',
          keySetup: _httpKeySetup,
          keyVar: 'decodedKey',
        );
        expect(body, contains("final elements = envelope['entries'];"));
        expect(body, contains("message: 'sync pull cursor is not a string'"));
        expect(body, contains("code: 'sync.pull.cursor'"));
        expect(body, contains("code: 'sync.pull.body'"));
        expect(body, contains("code: 'sync.pull.entry'"));
        expect(body, contains("code: 'sync.pull.patch'"));
        expect(body, contains("code: 'sync.pull.duplicate'"));
        // The key setup is inserted verbatim, before the patch decode.
        expect(body, contains(_httpKeySetup));
        expect(
          body.indexOf('final decodedKey = _keyFromWire(key);'),
          lessThan(body.indexOf('final ZorphyPatch<T> patch;')),
        );
        // The loop stores under the caller's key variable.
        expect(body, contains('patches[decodedKey] = patch;'));
        expect(body, contains('if (patches.containsKey(decodedKey))'));
        // The result closes the envelope.
        expect(
          body,
          contains(
            'return Ok<ZfaSyncPull<T, K>, AppFailure>(\n'
            '  ZfaSyncPull<T, K>(patches: patches, cursor: next as String?),',
          ),
        );
      },
    );

    test(
      'GraphQL dialect: sync.graphql codes, _decodeKey key setup, entries var',
      () {
        final body = pullEnvelopeCode(
          payloadVar: 'payload',
          messagePrefix: 'syncPull',
          codePrefix: 'sync.graphql',
          entriesErrorCode: 'sync.graphql.pull',
          entriesVar: 'entries',
          keySetup: _graphqlKeySetup,
          keyVar: 'key',
        );
        expect(body, contains("final entries = envelope['entries'];"));
        expect(body, contains("message: 'syncPull cursor is not a string'"));
        expect(body, contains("code: 'sync.graphql.cursor'"));
        expect(body, contains("code: 'sync.graphql.pull'"));
        expect(body, contains("code: 'sync.graphql.duplicate'"));
        expect(body, contains(_graphqlKeySetup));
        expect(body, contains('patches[key] = patch;'));
        expect(body, contains('if (patches.containsKey(key))'));
      },
    );

    test('the payload variable is the only thing the envelope line reads', () {
      final body = pullEnvelopeCode(
        payloadVar: 'payload',
        messagePrefix: 'm',
        codePrefix: 'c',
        entriesErrorCode: 'c.e',
        entriesVar: 'entries',
        keySetup: '',
        keyVar: 'k',
      );
      expect(
        body,
        contains('final envelope = Map<String, Object?>.from(payload);'),
      );
      expect(body, isNot(contains('.from(decoded);')));
    });
  });
}

/// The GraphQL key-decode block, for the dialect test.
const String _graphqlKeySetup =
    "  final decodedKey = entry['key'];\n"
    '  final decodeKey = _decodeKey;\n'
    '  final K? key;\n'
    '  try {\n'
    '    key = decodeKey == null\n'
    '        ? (decodedKey is K ? decodedKey : null)\n'
    '        : decodeKey(decodedKey);\n'
    '  } on Object catch (error) {\n'
    '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
    '      AppFailure.boundaryViolation(\n'
    "        message: 'syncPull key did not decode: \$error',\n"
    '        violations: const <FieldViolation>[],\n'
    "        code: 'sync.graphql.key',\n"
    '      ),\n'
    '    );\n'
    '  }\n'
    '  if (key == null) {\n'
    '    return Err<ZfaSyncPull<T, K>, AppFailure>(\n'
    '      AppFailure.boundaryViolation(\n'
    "        message: 'syncPull key did not decode to \$K',\n"
    '        violations: const <FieldViolation>[],\n'
    "        code: 'sync.graphql.key',\n"
    '      ),\n'
    '    );\n'
    '  }\n';
