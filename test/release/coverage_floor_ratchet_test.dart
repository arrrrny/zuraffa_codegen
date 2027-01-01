/// The coverage-floor ratchet.
///
/// `coverage-floor.txt` is the line-coverage floor CI gates on
/// (`bash scripts/check_coverage.sh --min "$(cat coverage-floor.txt)"`), and
/// this test is what stops it sliding down: the file may never read lower than
/// [coverageFloor], the highest floor ever committed. Coverage only moves one
/// way, so raising the number means raising the file and this constant in the
/// same PR; lowering it is a reviewed decision the PR body has to argue for.
///
/// `mutationBacklogBudget` in `mutation_scope_inventory_test.dart` is the same
/// discipline pointed the other way: a ceiling that only lowers, a floor that
/// only rises.
library;

import 'dart:io';

import 'package:test/test.dart';

/// The highest line-coverage floor ever committed.
///
/// Raise it in the PR that raises `coverage-floor.txt`; never lower it to make
/// a red gate green.
const double coverageFloor = 95;

/// The CI step that enforces the floor, as written in the workflow.
const String _ciGate =
    'bash scripts/check_coverage.sh --min "\$(cat coverage-floor.txt)"';

void main() {
  test('coverage-floor.txt holds one percentage', () {
    final file = File('coverage-floor.txt');
    expect(
      file.existsSync(),
      isTrue,
      reason: 'the floor CI reads must be committed',
    );
    final entries = file
        .readAsStringSync()
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .toList();
    expect(entries, hasLength(1), reason: 'one number, nothing else');
    final value = double.tryParse(entries.single.trim());
    expect(value, isNotNull, reason: '"${entries.single}" is not a number');
    expect(value, inInclusiveRange(0, 100));
  });

  test('the floor only rises', () {
    final value = double.parse(
      File('coverage-floor.txt').readAsStringSync().trim(),
    );
    expect(
      value,
      greaterThanOrEqualTo(coverageFloor),
      reason:
          'the floor is a ratchet: raise coverage, never lower the bar. '
          'A deliberate lowering must lower coverageFloor too, and the PR '
          'body must say why.',
    );
  });

  test('CI gates the suite through the coverage adapter', () {
    final workflow = File('.github/workflows/ci.yaml').readAsStringSync();
    final floorFile = File('coverage-floor.txt');
    final floor = floorFile.readAsStringSync().trim();
    // The suite runs once through the pinned reusable workflow (issue #1859)
    // with the committed floor as `coverage-min`; that workflow's `zci
    // coverage` step drives the adapter `scripts/check_coverage.sh` against it.
    // Accept either the inline adapter line or the reusable-workflow wiring
    // that carries the floor — both leave the gate live, a commented-out step
    // does not.
    final inlineGate = RegExp(
      r'^\s*run: ' + RegExp.escape(_ciGate) + r'$',
      multiLine: true,
    );
    final reusableGate = RegExp(
      r'coverage-min:\s*' + RegExp.escape(floor) + r'\b',
      multiLine: true,
    );
    expect(
      inlineGate.hasMatch(workflow) || reusableGate.hasMatch(workflow),
      isTrue,
      reason:
          'the floor is only a gate while the suite runs it — either the '
          'inline adapter step or the reusable workflow\'s coverage-min',
    );
    expect(File('scripts/check_coverage.sh').existsSync(), isTrue);
  });
}
