/// Regression for #2305: the promotion batch stands in the mutation scope and
/// out of the exempt registry, and `mutationBacklogBudget` was lowered with it.
///
/// Before this promotion the batch files were exempt-only and the budget still
/// read 70, so this test fails on the pre-promotion tree. It locks the promotion
/// in so a revert cannot quietly re-exempt the files.
///
/// The batch is the two files the #2305 sweep proved clean (0 surviving
/// mutants). `check_sandbox.dart` and `ast_helper.dart` were evaluated in the
/// same sweep and left exempt: they carry survivors (2/10 and 4/13 mutants not
/// detected by their paired suites) and promoting them would need assertion
/// work beyond this promotion.
library;

import 'dart:io';

import 'package:test/test.dart';

/// The two standalone, zero-survivor files promoted by #2305.
const List<String> _promotedBatch = <String>[
  'lib/src/core/builder/shared/spec_library.dart',
  'lib/src/core/builder/shared/naming.dart',
];

/// The budget the promotion lowered it to: 71 after the #2116 GraphQL barrel
/// exemption, minus the 2 promoted files = 69.
///
/// Later bookkeeping growth moved the registry on: #2504's decomposition of
/// `durable_type_syntax.dart` into two exempt parts (+2), #2118's two new
/// hand-written GraphQL files awaiting measurement (+2, per the inventory
/// doc), and the #2558 decomposition batch's new parts of swept parents (+5)
/// — every entry the same kind as the inventory doc's #1160/#1160/#1440
/// bookkeeping: a new part of an already-exempt library, or new unswept code,
/// so the survivor backlog is unchanged and only the exempt entry count moves.
/// The budget tracks that exempt count (the inventory test enforces it as a
/// ceiling; this test pins the equality), and the first test above still pins
/// that the #2305 batch itself stayed scoped. The registry currently stands
/// at 104 — the #2664 outbox/cursor split part joins it (+1) per the same
/// new-part-of-an-exempt-library bookkeeping — and the assertion follows that
/// live count rather than a stale snapshot.

/// The `<file>` entries a manifest declares, literal paths only.
Set<String> scopedTargets(String manifestXml) =>
    RegExp(r'<file>([^<]+)</file>')
        .allMatches(manifestXml)
        .map((m) => m.group(1)!.trim())
        .toSet();

/// `path<TAB>reason` declarations from the exemption registry.
Map<String, String> exemptDeclarations(String registrySource) {
  final declared = <String, String>{};
  for (final raw in registrySource.split('\n')) {
    final line = raw.trimRight();
    if (line.isEmpty || line.trimLeft().startsWith('#')) continue;
    final tab = line.indexOf('\t');
    if (tab < 0) {
      declared[line.trim()] = '';
      continue;
    }
    declared[line.substring(0, tab).trim()] = line.substring(tab + 1).trim();
  }
  return declared;
}

/// The `mutationBacklogBudget` constant, read out of the inventory test.
int backlogBudget() {
  final source = File('test/release/mutation_scope_inventory_test.dart')
      .readAsStringSync();
  final match = RegExp(r'const int mutationBacklogBudget = (\d+);')
      .firstMatch(source);
  expect(match, isNotNull, reason: 'mutationBacklogBudget constant not found');
  return int.parse(match!.group(1)!);
}

void main() {
  group('mutation-scope promotion (#2305)', () {
    test('the promotion batch is scoped and not exempt', () {
      final scope = File('mutation-scope.xml').readAsStringSync();
      final exempt = exemptDeclarations(
        File('mutation-scope-exempt.txt').readAsStringSync(),
      );

      for (final path in _promotedBatch) {
        expect(
          scopedTargets(scope),
          contains(path),
          reason:
              '#2305: $path must be in mutation-scope.xml after the promotion.',
        );
        expect(
          exempt,
          isNot(contains(path)),
          reason: '#2305: $path must not remain in mutation-scope-exempt.txt.',
        );
      }
    });

    test('the backlog budget matches the exempt registry', () {
      final exemptCount = exemptDeclarations(
        File('mutation-scope-exempt.txt').readAsStringSync(),
      ).length;
      expect(
        backlogBudget(),
        exemptCount,
        reason:
            '#2305: the budget must equal the exempt entry count ($exemptCount). '
            'The #2305 promotion lowered it 71 -> 69; subsequent decomposition '
            'bookkeeping (#2504, #2118, #2558) grew the registry, and the '
            'budget follows it (the inventory test enforces the ceiling).',
      );
    });
  });
}
