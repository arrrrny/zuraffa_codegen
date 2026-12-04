import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';

/// `MakeStep` is the one representation a chain, the CLI and the MCP tool all
/// share (zuraffa_codegen#124). These pin the token grammar and the inline-spec
/// decoder.
void main() {
  group('parseStepToken', () {
    test('parses a bare plugin id with no target', () {
      final step = parseStepToken('entity');
      expect(step.plugin, 'entity');
      expect(step.target, isNull);
      expect(step.label, 'entity');
    });

    test('parses a plugin:target token', () {
      final step = parseStepToken('entity:Product');
      expect(step.plugin, 'entity');
      expect(step.target, 'Product');
      expect(step.label, 'entity:Product');
    });

    test('treats an empty target as no target', () {
      final step = parseStepToken('entity:');
      expect(step.target, isNull);
    });

    test('rejects an empty token', () {
      expect(() => parseStepToken(''), throwsFormatException);
    });

    test('rejects a token with more than one colon', () {
      expect(
        () => parseStepToken('entity:Product:Extra'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('malformed make step'),
          ),
        ),
      );
    });

    test('rejects a token with a missing plugin id', () {
      expect(
        () => parseStepToken(':Product'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('missing plugin id'),
          ),
        ),
      );
    });
  });

  group('decodeInlineSpec', () {
    test('decodes a JSON object', () {
      final spec = decodeInlineSpec('{"principalKey":"id"}');
      expect(spec['principalKey'], 'id');
    });

    test('rejects a non-object JSON payload', () {
      expect(
        () => decodeInlineSpec('[1,2,3]'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('must be a JSON object'),
          ),
        ),
      );
    });
  });
}
