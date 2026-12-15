import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import '../support/file_matchers.dart';

/// The `.zorphy.dart` freshness gate is not advisory (zuraffa_codegen#761).
///
/// A committed part that no longer matches `zorphy build` under the locked
/// zorphy still compiles: it carries a stale wire codec, `copyWith` and
/// boundary guard that no other test can see. `scripts/check_zorphy_parts.sh`
/// is the gate, and this inventory keeps it honest the same way
/// `consumer_fixtures_gate_test.dart` keeps the compiled-consumer gate honest:
///
/// - the script regenerates with the locked builder and fails on the diff;
/// - the gate stays wired into CI, because an unwired gate is a script
///   nobody runs.
void main() {
  File file(String path) => File('${Directory.current.path}/$path');

  group('zorphy parts freshness gate inventory', () {
    test('the script regenerates the parts and diffs them', () {
      final script = file('scripts/check_zorphy_parts.sh');
      expect(script, isFile);
      final source = script.readAsStringSync();
      expect(source, contains('set -euo pipefail'));
      for (final required in [
        // The locked builder is the only author of a part (AGENTS.md rule 12):
        // `dart run` resolves it from pubspec.lock, never a global latest.
        'dart run zorphy:zorphy_cli build',
        // The verdict is the working-tree diff of every surface the build
        // writes: the colocated parts AND the generated contract tests.
        "git status --porcelain -- '*.zorphy.dart' 'test/contracts/**/*.dart'",
      ]) {
        expect(
          source,
          contains(required),
          reason: 'the zorphy parts gate must keep running `$required`',
        );
      }
    });

    test('the gate is wired into ci.yaml', () {
      final runs = _runSteps(file('.github/workflows/ci.yaml'))
          .where((run) => run.contains('check_zorphy_parts.sh'));
      expect(
        runs,
        isNotEmpty,
        reason:
            'ci.yaml must run scripts/check_zorphy_parts.sh: an unwired gate '
            'blocks no merge',
      );
    });
  });
}

/// Every `run:` command in a workflow file.
List<String> _runSteps(File workflow) {
  final doc = loadYaml(workflow.readAsStringSync());
  expect(doc, isA<YamlMap>());
  final jobs = (doc as YamlMap)['jobs'];
  expect(jobs, isA<YamlMap>());
  final runs = <String>[];
  void walk(Object? node) {
    if (node is YamlMap) {
      for (final entry in node.entries) {
        if ('${entry.key}' == 'run' && entry.value is String) {
          runs.add(entry.value as String);
        } else {
          walk(entry.value);
        }
      }
    } else if (node is YamlList) {
      for (final item in node) {
        walk(item);
      }
    }
  }

  walk(jobs);
  return runs;
}
