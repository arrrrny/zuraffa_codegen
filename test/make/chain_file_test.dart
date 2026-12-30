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

  group('unified shapes (issue #2045)', () {
    test('accepts a string-token chain through the canonical parser', () {
      final steps = parseChainYaml(
        'steps:\n  - entity:Workout\n  - repository:Workout\n',
      );
      expect(steps.map((s) => s.label).toList(), [
        'entity:Workout',
        'repository:Workout',
      ]);
      expect(steps.first.plugin, 'entity');
      expect(steps.first.target, 'Workout');
    });

    test('accepts a plugin/target map chain with a JSON-string spec', () {
      final steps = parseChainYaml(
        'steps:\n'
        '  - plugin: entity\n'
        '    target: Product\n'
        '    spec: {"outputType":"Product"}\n',
      );
      expect(steps.single.plugin, 'entity');
      expect(steps.single.target, 'Product');
      expect(steps.single.spec['outputType'], 'Product');
    });

    test('rejects a map with an unknown key', () {
      expect(
        () => parseChainYaml('steps:\n  - plugin: entity\n    bogus: 1\n'),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('rejects a map mixing plugin and step keys', () {
      expect(
        () =>
            parseChainYaml('steps:\n  - plugin: entity\n    step: entity:A\n'),
        throwsA(isA<CliUsageException>()),
      );
    });

    test('rejects an empty target string', () {
      expect(
        () => parseChainYaml('steps:\n  - plugin: entity\n    target: ""\n'),
        throwsA(isA<CliUsageException>()),
      );
    });
  });

  group('chainToYaml canonicalization (issue #2045)', () {
    test('terminates with a trailing newline', () {
      expect(chainToYaml([const MakeStep(plugin: 'entity')]), endsWith('\n'));
    });

    test('quotes a YAML-special target and round-trips it', () {
      const steps = [MakeStep(plugin: 'entity', target: 'A: B')];
      final reparsed = parseChainYaml(chainToYaml(steps));
      expect(reparsed.single.target, 'A: B');
    });

    test('quotes YAML-coercible scalars so targets round-trip', () {
      // A bare `null`/`123`/`true` re-parses as a non-string scalar — the
      // string is silently lost or the step throws (📐🟡⚡ round-trip
      // finding). The emitted form must re-parse to the identical step.
      for (final target in [
        'null',
        '~',
        'Null',
        '123',
        '0x1F',
        '1e3',
        'true',
        'false',
      ]) {
        final steps = [MakeStep(plugin: 'entity', target: target)];
        final emitted = chainToYaml(steps);
        expect(
          parseChainYaml(emitted).single.target,
          target,
          reason: 'target "$target" re-parsed from: $emitted',
        );
      }
    });

    test('quotes a YAML-coercible plugin so it round-trips', () {
      const steps = [MakeStep(plugin: '123')];
      final emitted = chainToYaml(steps);
      expect(parseChainYaml(emitted).single.plugin, '123');
    });
  });
}
