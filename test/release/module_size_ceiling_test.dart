/// The module-size ceiling gate.
///
/// A generator file that grows past a few hundred lines stops being reviewable
/// as one unit: its emitters, its helpers and its contracts blur into a single
/// diff surface. This gate puts a hard ceiling on every hand-written source
/// under `lib/` and records the files already over it in
/// `test/release/module_size_baseline.txt`.
///
/// The baseline is a ratchet, exactly like the mutation backlog
/// (`mutationBacklogBudget` in `mutation_scope_inventory_test.dart`):
///
///  * a file not in the baseline must stay at or below [moduleSizeCeiling];
///  * a baseline entry records the file's exact line count, so the file can
///    neither grow (that raises the number) nor shrink without the entry being
///    lowered in the same change (an unbanked gain is a gain the ratchet
///    forgets);
///  * a file that fits the ceiling must leave the baseline;
///  * [moduleSizeBacklogBudget] is the summed excess the baseline may hold, so
///    ANY entry edit moves it too — raising it is a reviewed decision with a
///    reason in the PR body, lowering it is the reward of a decomposition.
///
/// Generated parts (`*.g.dart`, `*.zfa.dart`, `*.zorphy.dart`) are builder
/// output, not hand-written modules, and are exempt.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// The maximum line count a hand-written source under `lib/` may reach.
const int moduleSizeCeiling = 500;

/// The summed excess over [moduleSizeCeiling] the recorded backlog may hold.
///
/// The ratchet: it only moves DOWN. A decomposition that lowers a file's size
/// lowers this constant in the same change; a new or grown entry cannot land
/// without raising it here, which a reviewer sees in the diff.
///
/// Banked at merge time for the large emitters still over the ceiling
/// (`durable_storage_journal_emitters.dart`, `make_runner.dart`);
/// `testing_factory_faults.dart` is a +9 near-miss. Any decomposition lowers
/// this constant in the same PR.
/// The base-repair format pass wrapped five lines across the journal (560→562)
/// and task (658→661) emitters; the exact counts moved with it. Two additions
/// moved entries as well: the #2599 `resetFaults` emitter took
/// `testing_factory_faults.dart` to 509 (+9 excess), and the #2299 AST helper
/// migration grew `emission_helpers.dart` 1136→1395 (+259); both are recorded
/// with the reason inline rather than left to drift. The #2554 `tryAcquire`
/// parked-refusal guards grew `durable_storage_task_emitters.dart` 661→693
/// (+32). The base-repair fixes grew the journal emitters 562→576 (+14, the
/// compactThrough pending-filter fix plus the PR's owner-fence saveCheckpoint banked by the merge) and the task emitters 693→741 (+48, the
/// braced guards that drop the generated curly-brace infos); both banked here.
/// The #2612 file-length splits decomposed `durable_storage_task_emitters.dart`
/// (741) into a 405-line root plus a 340-line idempotency part, and
/// `emission_helpers.dart` (1395) into a thin facade root plus three role-based
/// parts — `emission_helpers_core.dart`, `emission_helpers_sync_push.dart` and
/// `emission_helpers_sync_pull.dart` (no `_Impl` suffix or numeration, per
/// AGENTS.md rule 8); both leave the baseline. The task-emitters split dropped
/// the budget by its 241 excess (1317→1076) and the emission_helpers split by
/// its 895 excess (1076→181). The #2611 (#2605) braced-guard pass across the
/// 11 remaining unbraced guards in `durable_storage_journal_emitters.dart`
/// grew it 576→598 (+22, banked here: 181→203). #2655's WAL-metadata and
/// outbox-cursor work then grew it 598→606 unbanked; this PR's base-green
/// flow split the outbox/cursor emitters into a 402-line role-based sibling
/// `durable_storage_outbox_emitters.dart` (no `_Impl` suffix or numeration,
/// per AGENTS.md rule 8) so both files fit under 500 — the slimmed 203-line
/// journal root and the sibling both leave the baseline, dropping the budget
/// to its 105 floor (make_runner 96 + testing_factory_faults 9).
const int moduleSizeBacklogBudget = 105;

/// The recorded backlog: `<path><TAB><lines>` per line, sorted by path.
const String _baselinePath = 'test/release/module_size_baseline.txt';

/// The three suffixes the builders emit in place (`build_to: source`).
final RegExp _generatedPart = RegExp(r'\.(g|zfa|zorphy)\.dart$');

/// The `wc -l` line count of [source]: newline count, plus one for a final
/// unterminated line.
int lineCount(String source) {
  if (source.isEmpty) return 0;
  final newlines = '\n'.allMatches(source).length;
  return source.endsWith('\n') ? newlines : newlines + 1;
}

/// Every hand-written source under `lib/`, with its line count.
Map<String, int> measureLib() {
  final sizes = <String, int>{};
  for (final entity in Directory('lib').listSync(recursive: true)) {
    if (entity is! File) continue;
    final path = p.posix.joinAll(p.split(p.relative(entity.path)));
    if (!path.endsWith('.dart') || _generatedPart.hasMatch(path)) continue;
    sizes[path] = lineCount(entity.readAsStringSync());
  }
  return sizes;
}

/// The recorded backlog, parsed from [_baselinePath].
///
/// Blank lines and `#` comments are skipped. A malformed line is left out
/// here and named by the format test below, so a hand-edited baseline fails
/// with its own text instead of crashing `main()` with a `RangeError` /
/// `FormatException`.
Map<String, int> readBaseline() {
  final file = File(_baselinePath);
  if (!file.existsSync()) return <String, int>{};
  final entries = <String, int>{};
  for (final line in file.readAsLinesSync()) {
    if (line.trim().isEmpty || line.trimLeft().startsWith('#')) continue;
    final fields = line.split('\t');
    final lines = fields.length == 2 ? int.tryParse(fields[1]) : null;
    if (lines == null) continue;
    entries[fields[0]] = lines;
  }
  return entries;
}

void main() {
  final sizes = measureLib();
  final baseline = readBaseline();

  group('module-size ceiling', () {
    test('every hand-written source outside the baseline fits the ceiling', () {
      final over =
          sizes.entries
              .where((e) => e.value > moduleSizeCeiling)
              .where((e) => !baseline.containsKey(e.key))
              .map((e) => '${e.key}: ${e.value} lines')
              .toList()
            ..sort();
      expect(
        over,
        isEmpty,
        reason:
            'a new module over $moduleSizeCeiling lines must be decomposed, '
            'not added to $_baselinePath',
      );
    });

    test('every baseline entry is a real file still over the ceiling', () {
      for (final entry in baseline.entries) {
        expect(
          sizes.containsKey(entry.key),
          isTrue,
          reason: '${entry.key} is in the baseline but no longer exists',
        );
        expect(
          sizes[entry.key],
          greaterThan(moduleSizeCeiling),
          reason:
              '${entry.key} now fits the $moduleSizeCeiling-line ceiling and '
              'must leave $_baselinePath',
        );
      }
    });

    test('every baseline entry records the exact current size', () {
      for (final entry in baseline.entries) {
        expect(
          sizes[entry.key],
          entry.value,
          reason:
              '${entry.key} is recorded at ${entry.value} lines; a change to '
              'its size must be banked in $_baselinePath (and in '
              'moduleSizeBacklogBudget) in the same PR',
        );
      }
    });

    test('the backlog is exactly the recorded budget', () {
      final excess = baseline.values.fold<int>(
        0,
        (sum, lines) => sum + (lines - moduleSizeCeiling),
      );
      expect(
        excess,
        moduleSizeBacklogBudget,
        reason:
            'the summed excess over the ceiling is the ratchet budget: lower '
            'moduleSizeBacklogBudget when a decomposition lands, and raise it '
            'only with a reviewed reason',
      );
    });

    test('the baseline is sorted and holds no duplicate path', () {
      final lines = File(_baselinePath)
          .readAsLinesSync()
          .where((line) => line.trim().isNotEmpty)
          .toList();
      final paths = lines.map((line) => line.split('\t').first).toList();
      expect(paths.toSet().length, paths.length, reason: 'duplicate entry');
      final sorted = [...paths]..sort();
      expect(paths, sorted, reason: 'the baseline is sorted by path');
    });

    test('every baseline line is <path><TAB><lines>', () {
      final file = File(_baselinePath);
      if (!file.existsSync()) return;
      for (final line in file.readAsLinesSync()) {
        if (line.trim().isEmpty || line.trimLeft().startsWith('#')) continue;
        final fields = line.split('\t');
        expect(fields.length, 2, reason: 'malformed baseline line: $line');
        expect(
          int.tryParse(fields[1]),
          isNotNull,
          reason: 'malformed baseline line: $line',
        );
      }
    });
  });
}
