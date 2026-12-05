import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/make/chain_file.dart';
import 'package:zuraffa_codegen/src/make/make_step.dart';

/// A saved chain is data, not a new format (zuraffa_codegen#124): `chain.yaml`
/// parses to the same `List<MakeStep>` the CLI builds, and a canonical file
/// round-trips byte-for-byte — the chain's own determinism gate.
void main() {
  group('parseChainYaml', () {
    test('parses plugin/target/spec entries into steps', () {
      final steps = parseChainYaml(
        'steps:\n'
        '  - plugin: entity\n'
        '    target: Product\n'
        '  - plugin: usecase\n'
        '    target: UpdateProduct\n'
        '    spec: {"outputType":"Product"}\n',
      );
      expect(steps, hasLength(2));
      expect(steps.first.plugin, 'entity');
      expect(steps.first.target, 'Product');
      expect(steps.last.spec['outputType'], 'Product');
    });

    test('rejects a document with no steps list', () {
      expect(
        () => parseChainYaml('foo: bar'),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('steps'),
          ),
        ),
      );
    });

    test('rejects an empty steps list', () {
      expect(
        () => parseChainYaml('steps: []'),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('rejects a step with no plugin id', () {
      expect(
        () => parseChainYaml('steps:\n  - target: Product\n'),
        throwsA(
          isA<CliUsageException>().having(
            (e) => e.message,
            'message',
            contains('plugin'),
          ),
        ),
      );
    });
  });

  group('chainToYaml', () {
    test('round-trips a canonical file byte-for-byte', () {
      final file = File('test/fixtures/chain.yaml');
      final original = file.readAsStringSync();
      final steps = parseChainYaml(original);
      expect(chainToYaml(steps), original);
    });

    test('re-parsing the emitted yaml yields the same steps', () {
      const steps = [
        MakeStep(plugin: 'entity', target: 'Product'),
        MakeStep(plugin: 'di', target: 'Product'),
      ];
      final reparsed = parseChainYaml(chainToYaml(steps));
      expect(reparsed.map((s) => s.label), [for (final s in steps) s.label]);
    });

    test(
      'a non-canonical file canonicalizes on re-emit (not byte-for-byte)',
      () {
        // Hand-written spacing does not round-trip byte-for-byte — re-emitting
        // always uses compact JSON — but it canonicalizes to the same steps.
        const spaced =
            'steps:\n  - plugin: usecase\n    target: UpdateProduct\n'
            '    spec: {"outputType": "Product"}\n';
        final steps = parseChainYaml(spaced);
        final emitted = chainToYaml(steps);
        expect(emitted, isNot(spaced));
        expect(emitted, contains('"outputType":"Product"'));
        expect(parseChainYaml(emitted).last.spec['outputType'], 'Product');
      },
    );
  });
}
