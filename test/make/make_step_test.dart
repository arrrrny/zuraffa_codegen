import 'dart:convert';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';

/// The atomic unit of a `zfa make` run (zuraffa_codegen#124).
///
/// A [MakeStep] names a plugin, an optional target and a spec payload; the
/// token grammar and the inline-spec decoder are the surface the CLI, the MCP
/// tool and the `build.yaml` builder all share.
void main() {
  group('MakeStep', () {
    test('labels a targeted step as plugin:target', () {
      const step = MakeStep(plugin: 'entity', target: 'Product');
      expect(step.label, 'entity:Product');
      expect(step.spec, isEmpty);
    });

    test('labels an untargeted step as the bare plugin', () {
      const step = MakeStep(plugin: 'di');
      expect(step.label, 'di');
    });
  });

  group('parseStepToken', () {
    test('splits plugin and target', () {
      final step = parseStepToken('entity:Product');
      expect(step.plugin, 'entity');
      expect(step.target, 'Product');
    });

    test('treats an empty target as untargeted', () {
      final step = parseStepToken('entity:');
      expect(step.plugin, 'entity');
      expect(step.target, isNull);
    });

    test('rejects an empty token', () {
      expect(() => parseStepToken(''), throwsFormatException);
    });

    test('rejects more than one colon', () {
      expect(
        () => parseStepToken('a:b:c'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('malformed make step'),
          ),
        ),
      );
    });

    test('rejects a missing plugin id', () {
      expect(() => parseStepToken(':Product'), throwsFormatException);
    });
  });

  group('decodeInlineSpec', () {
    test('decodes a JSON object', () {
      final spec = decodeInlineSpec('{"principalKey":"sku"}');
      expect(spec['principalKey'], 'sku');
    });

    test('rejects a non-object payload', () {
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

    test('round-trips through jsonEncode', () {
      final spec = decodeInlineSpec(
        jsonEncode({
          'fields': {'id': 'String'},
        }),
      );
      expect(spec['fields'], {'id': 'String'});
    });
  });
}
