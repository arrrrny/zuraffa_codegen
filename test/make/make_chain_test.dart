import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/make/make_chain.dart';

/// `chain.yaml` parsing for `zfa make --from chain.yaml` (issue #131 / L2-004).
///
/// A chain file is the replayable form of a make run: the same `List<MakeStep>`
/// the CLI assembles from `--then`, so `zfa make --all --from chain.yaml`
/// reproduces exactly the tree `zfa init` seeded (issue #131 acceptance).
void main() {
  group('parseChainYaml', () {
    test('reads a steps list of plugin[:Target] tokens', () {
      final steps = parseChainYaml('''
steps:
  - entity:Workout
  - repository:Workout
''');
      expect(steps.map((s) => s.label).toList(), [
        'entity:Workout',
        'repository:Workout',
      ]);
      expect(steps.first.plugin, 'entity');
      expect(steps.first.target, 'Workout');
    });

    test('reads a step with an inline spec map', () {
      final steps = parseChainYaml('''
steps:
  - step: entity:Product
    spec:
      fields:
        id: String
        sku: String
''');
      expect(steps, hasLength(1));
      expect(steps.single.plugin, 'entity');
      expect(steps.single.target, 'Product');
      expect(steps.single.spec['fields'], {'id': 'String', 'sku': 'String'});
    });

    test('an empty chain is a usage error', () {
      expect(
        () => parseChainYaml('steps: []'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'chain.yaml declares no steps',
          ),
        ),
      );
    });

    test('a non-map document names the expected shape', () {
      expect(
        () => parseChainYaml('- 1'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'chain.yaml must be a mapping with a steps list',
          ),
        ),
      );
    });

    test('a non-map spec names the expected shape', () {
      expect(
        () => parseChainYaml('steps:\n  - step: entity:Product\n    spec: 5\n'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'a chain step `spec` must be a mapping',
          ),
        ),
      );
    });

    test('a file with no steps key names the expected shape', () {
      expect(
        () => parseChainYaml('other: 1'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'chain.yaml has no steps list (expected `steps:\\n  - entity:Workout`)',
          ),
        ),
      );
    });

    test('a spec step without a step key names the expected shape', () {
      expect(
        () => parseChainYaml('steps:\n  - spec:\n      fields: {}\n'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'a chain step with a spec must name it as `- step: plugin:Target`',
          ),
        ),
      );
    });

    test('a malformed step names the expected shapes', () {
      expect(
        () => parseChainYaml('steps:\n  - 42\n'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'malformed chain step (expected `plugin:Target` or `- step: plugin:Target`)',
          ),
        ),
      );
    });
  });

  group('parseChainFile', () {
    test('reads and parses a chain.yaml from disk', () {
      final temp = Directory.systemTemp.createTempSync('zfa_chain_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final file = File('${temp.path}/chain.yaml')
        ..writeAsStringSync('''
steps:
  - entity:Workout
  - repository:Workout
''');
      expect(parseChainFile(file).map((s) => s.label).toList(), [
        'entity:Workout',
        'repository:Workout',
      ]);
    });
  });
}
