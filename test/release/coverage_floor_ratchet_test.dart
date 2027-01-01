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
    // The floor is enforced by the local coverage adapter in the standard
    // job's single suite run (#2223 replaced the reusable workflow's
    // coverage-min input with these local steps), so the gate is a live
    // `run:` line invoking the adapter with the committed floor — anchored to
    // a live run: so a commented-out step cannot false-pass it.
    expect(
      workflow,
      matches(
        RegExp(
          r'^\s*run:.*check_coverage\.sh --min "\$\(cat coverage-floor\.txt\)"\s*$',
          multiLine: true,
        ),
      ),
      reason:
          'the floor is only a gate while the suite run invokes the adapter',
    );
    expect(File('scripts/check_coverage.sh').existsSync(), isTrue);
  });
}
