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

  group('unified shapes (issue #2045)', () {
    test('accepts a plugin/target map chain through the canonical parser', () {
      final steps = parseChainYaml(
        'steps:\n  - plugin: entity\n    target: Widget\n',
      );
      expect(steps.map((s) => s.label).toList(), ['entity:Widget']);
      expect(steps.single.plugin, 'entity');
      expect(steps.single.target, 'Widget');
    });

    test('accepts a plugin/target map chain with a spec map', () {
      final steps = parseChainYaml(
        'steps:\n'
        '  - plugin: usecase\n'
        '    target: UpdateWidget\n'
        '    spec:\n'
        '      outputType: Widget\n',
      );
      expect(steps.single.plugin, 'usecase');
      expect(steps.single.target, 'UpdateWidget');
      expect(steps.single.spec['outputType'], 'Widget');
    });

    test('rejects a map mixing plugin and step keys', () {
      expect(
        () =>
            parseChainYaml('steps:\n  - plugin: entity\n    step: entity:A\n'),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects a step map with an unknown key', () {
      expect(
        () => parseChainYaml('steps:\n  - step: entity:A\n    bogus: 1\n'),
        throwsA(isA<FormatException>()),
      );
    });

    test('parseChainFile accepts a plugin/target map chain from disk', () {
      final temp = Directory.systemTemp.createTempSync('zfa_chain_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final file = File('${temp.path}/chain.yaml')
        ..writeAsStringSync('steps:\n  - plugin: entity\n    target: Widget\n');
      expect(parseChainFile(file).single.label, 'entity:Widget');
    });
  });
}
