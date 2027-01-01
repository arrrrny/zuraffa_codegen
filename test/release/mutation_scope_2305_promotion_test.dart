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

/// The budget the #2305 promotion lowered it to: 71 after the #2116 GraphQL
/// barrel exemption, minus the 2 promoted files = 69. The budget has since
/// ratcheted upward with later exemption additions — most recently the #2604
/// split's exempt entry — and now reads 100, which also equals the exempt
/// entry count (the invariant this test locks). The #2305 promotion itself
/// stands: the batch is scoped and not exempt (see the test above).
const int _expectedBudget = 100;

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

    test('the backlog budget matches the exempt backlog', () {
      expect(
        backlogBudget(),
        _expectedBudget,
        reason:
            '#2305: mutationBacklogBudget must equal the current exempt '
            'backlog (ratcheted to $_expectedBudget after the #2604 split '
            'exemption).',
      );
      expect(
        exemptDeclarations(File('mutation-scope-exempt.txt').readAsStringSync())
            .length,
        _expectedBudget,
        reason: '#2305: the exempt entry count must equal the backlog budget.',
      );
    });
  });
}
