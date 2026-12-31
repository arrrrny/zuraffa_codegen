import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_mutation_gate/zuraffa_mutation_gate.dart';

import '../support/file_matchers.dart';

/// The committed partition table must describe the committed scope.
///
/// `mutation-weights.txt` is the mutant mass each scoped file contributes, and
/// `--emit-shard-config` fills slices from it. Nothing about that is self-
/// correcting in a way a human would notice: a file added to `mutation-scope.xml`
/// without a row here sweeps with mass **0**, so it lands in whichever slice has
/// room — usually the last — and the shard that owns it is the one that finishes
/// last. A table row for a file no longer in the scope is dead weight that makes
/// the partition look balanced while it is not.
///
/// This is the census check, cheap: it reads two text files. Re-measure with
/// `bash scripts/mutation_gate.sh --measure-weights mutation-weights.txt`.
///
/// It checks the table's FILE SET, not its masses: both tests read the masses
/// from the table under test, so a row whose path is unchanged and whose mass
/// drifted stays green here. Mass freshness has one source of truth, a census
/// pass (`--measure-weights`), and belongs to a scheduled job that re-measures
/// the scope and diffs the committed table.
void main() {
  group('mutation-weights.txt describes exactly the scope', () {
    test('every scoped file has a measured mass, and every row names a scoped file', () {
      // Codegen partitions the scope that `mutation-scope.xml` lists; the
      // catalog, di-bootstrap and graphql manifests are swept by their own
      // configs and carry no weights table.
      final scope = File('mutation-scope.xml');
      final weights = File('mutation-weights.txt');
      expect(scope, isFile, reason: 'mutation-scope.xml is missing');
      expect(
        weights,
        isFile,
        reason:
            'mutation-weights.txt is missing — the shards partition by it, and '
            'without it they fall back to file counts',
      );

      final scoped = _entries(
        scope.readAsStringSync(),
        'file',
      ).map(MutationScope.normalizePath);
      expect(scoped, isNotEmpty, reason: 'the scope lists no files');

      final table = MutationWeights.parse(weights.readAsStringSync()).byPath;
      expect(table, isNotEmpty, reason: 'the weights table lists no rows');

      final unmeasured = scoped.where(
        (String path) => !table.containsKey(path),
      );
      expect(
        unmeasured,
        isEmpty,
        reason:
            'these scoped files sweep with mass 0 (re-measure the table):\n'
            '${unmeasured.join('\n')}',
      );

      final scopedSet = scoped.toSet();
      final stale = table.keys.where(
        (String path) => !scopedSet.contains(path),
      );
      expect(
        stale,
        isEmpty,
        reason:
            'these table rows name files the scope no longer judges (re-measure '
            'the table):\n${stale.join('\n')}',
      );
    });

    test('the shards the workflow runs are a balanced slice of that mass', () {
      final scoped = _entries(
        File('mutation-scope.xml').readAsStringSync(),
        'file',
      );
      final table = MutationWeights.parse(
        File('mutation-weights.txt').readAsStringSync(),
      ).byPath;
      final count = _shardCount(
        File('.github/workflows/mutation-gate.yaml').readAsStringSync(),
      );

      // The same partition `--emit-shard-config i/n` derives, from the same
      // package, so this cannot prove a partition CI does not run.
      final plan = ShardPlan.partition(
        files: scoped,
        count: count,
        weights: table,
      );
      // Contract documentation, not a table guard: `ShardPlan.partition`
      // assigns every input file to exactly one shard by construction, so this
      // holds for ANY weights map. The balance check below is the assertion
      // that actually grades the table.
      expect(
        plan.assigned,
        scoped,
        reason: 'the shards must cover the scope exactly once',
      );

      final masses = <int>[
        for (final shard in plan.shards)
          shard.fold<int>(
            0,
            (int sum, String file) => sum + (table[file] ?? 0),
          ),
      ];
      final heaviest = masses.reduce((int a, int b) => a > b ? a : b);
      // The heaviest single file: one shard sweeps it whole, so no partition
      // can make the heaviest shard lighter than it.
      final heaviestFile = plan.assigned
          .map((String file) => table[file] ?? 0)
          .reduce((int a, int b) => a > b ? a : b);
      final limit = _heaviestShardLimit(
        masses: masses,
        heaviestFile: heaviestFile,
      );
      expect(
        heaviest,
        lessThan(limit),
        reason:
            'shard masses $masses: the heaviest shard is $heaviest mutants, '
            'past the ${limit.toStringAsFixed(1)} limit (the heaviest file '
            'carries $heaviestFile mutants, so the mean alone is not a floor '
            'any partition can meet) — re-partition instead of letting one '
            'shard set the gate wall time',
      );
    });
  });

  // Issue #2201: the table must be a duplicate-free list. A repeated row
  // inflates that file's mass (the parser accumulates) and skews the shard
  // partition, and the workflow's `sort -u` used to hide the duplicate from
  // the file-set diff, so neither the census nor CI caught it.
  group('the weights table is a duplicate-free list (issue #2201)', () {
    test('no row is repeated', () {
      final rows = File('mutation-weights.txt')
          .readAsStringSync()
          .split('\n')
          .map((line) => line.trimRight())
          .where((line) => line.isNotEmpty && !line.trimLeft().startsWith('#'))
          .toList();
      final seen = <String>{};
      final duplicates = <String>[];
      for (final row in rows) {
        if (!seen.add(row)) duplicates.add(row);
      }
      expect(
        duplicates,
        isEmpty,
        reason:
            'A repeated row inflates that file\'s mass (the parser accumulates) '
            'and skews the shard partition; delete the duplicate rows:\n'
            '${duplicates.join('\n')}',
      );
    });

    test('the workflow does not sort the weight paths away before diffing', () {
      final workflow = File('.github/workflows/mutation-gate.yaml')
          .readAsStringSync();
      expect(
        workflow,
        isNot(contains('sort -u > weighted.txt')),
        reason:
            'The file-set diff must see a repeated row: `sort -u` would collapse '
            'it and let a duplicate table describe the scope (issue #2201).',
      );
    });
  });

  // The bound's own contract (issue #308): one file above 1.6x the mean makes
  // the historical assertion unsatisfiable for EVERY partition, so it must
  // grade the partition against the floor that file imposes instead.
  group('the heaviest-shard limit accounts for an indivisible file', () {
    // The masses the committed table produces over 14 shards: one 148-mutant
    // file, one 51, then 38s and 37s.
    const reported = <int>[
      148,
      51,
      38,
      38,
      38,
      38,
      38,
      38,
      38,
      38,
      37,
      37,
      37,
      37,
    ];

    test(
      'the mean-based bound was unsatisfiable for it (the reported bug)',
      () {
        final mean = reported.reduce((int a, int b) => a + b) / reported.length;
        expect(
          reported.reduce((int a, int b) => a > b ? a : b),
          greaterThanOrEqualTo(1.6 * mean),
          reason: 'without a dominant file this test proves nothing',
        );
      },
    );

    test(
      'the reported partition passes once the heaviest file is the floor',
      () {
        expect(
          reported.reduce((int a, int b) => a > b ? a : b),
          lessThan(_heaviestShardLimit(masses: reported, heaviestFile: 148)),
        );
      },
    );

    test('a table with no dominant file keeps the 1.6x-mean bound', () {
      const masses = <int>[40, 41, 42, 43];
      expect(
        _heaviestShardLimit(masses: masses, heaviestFile: 40),
        closeTo(1.6 * 41.5, 1e-9),
      );
    });

    test('stacking a second heavy file on the heaviest shard is still red', () {
      // 148 + 51 in one shard: the shape the balance check exists to catch.
      const stacked = <int>[
        199,
        38,
        38,
        38,
        38,
        38,
        38,
        38,
        38,
        38,
        37,
        37,
        37,
        37,
      ];
      expect(
        stacked.reduce((int a, int b) => a > b ? a : b),
        greaterThanOrEqualTo(
          _heaviestShardLimit(masses: stacked, heaviestFile: 148),
        ),
      );
    });
  });

  // The census above calls the producer's parser, so the guards that make a bad
  // row fail closed live in `zuraffa_mutation_gate` — and the census is only as
  // safe as they are. These pin the contract it depends on from here: a row that
  // cannot be read as a mass throws, it never reads as 0 (issue #130). A silent 0
  // puts that file in whichever slice has room, the imbalance this table exists to
  // prevent, and it fails the gate nowhere.
  group('the parser the census reads fails closed', () {
    test('a non-numeric mass throws instead of reading as 0', () {
      expect(
        () => MutationWeights.parse('lib/src/a.dart n/a\n'),
        throwsA(
          isA<FormatException>().having(
            (FormatException e) => e.message,
            'message',
            contains('non-numeric mass'),
          ),
        ),
      );
    });

    test('a negative mass throws instead of shrinking the partition', () {
      // `int.tryParse('-3')` is -3, not null, so the non-numeric guard above does
      // not catch this: without the sign check the row lands as negative mass and
      // the slice it names is planned as *lighter* than it is.
      expect(
        () => MutationWeights.parse('lib/src/a.dart -3\n'),
        throwsA(
          isA<FormatException>().having(
            (FormatException e) => e.message,
            'message',
            contains('non-numeric mass'),
          ),
        ),
      );
    });

    test('a row with no mass at all throws', () {
      expect(
        () => MutationWeights.parse('lib/src/a.dart\n'),
        throwsA(
          isA<FormatException>().having(
            (FormatException e) => e.message,
            'message',
            contains('is not "<path> <count>"'),
          ),
        ),
      );
    });

    test('the error names the offending line', () {
      // The one moment a human reads this message, it has to point at the row
      // they have to fix.
      expect(
        () => MutationWeights.parse('lib/src/a.dart 1\nlib/src/b.dart n/a\n'),
        throwsA(
          isA<FormatException>().having(
            (FormatException e) => e.message,
            'message',
            contains('line 2'),
          ),
        ),
      );
    });
  });

  group('the parser reads the producer, not a format of our own', () {
    /// The exact text `zuraffa_mutation_gate`'s `MutationWeights.encode` writes:
    /// two comment lines, then one `<path> <count>` row per scoped file. The
    /// fixture below is that shape rather than bare rows, because a parser that
    /// only ever sees bare rows is untested against what the producer emits —
    /// the two `#` lines would be scheduled as phantom mass-0 files (issue #130).
    const producer =
        '# Mutant-mass weights for zmutation_gate\n'
        '# <repo-relative path> <mutant count>\n'
        'lib/src/a.dart 27\n'
        'lib/src/b.dart 0\n';

    test("the producer's header lines are comments, never rows", () {
      expect(MutationWeights.parse(producer).byPath, {
        'lib/src/a.dart': 27,
        'lib/src/b.dart': 0,
      });
    });

    test('the committed table parses as the producer writes it', () {
      final committed = File('mutation-weights.txt').readAsStringSync();
      expect(
        committed.split('\n').take(2),
        [
          '# Mutant-mass weights for zmutation_gate',
          '# <repo-relative path> <mutant count>',
        ],
        reason: 'the header moved; the parser below is pinned to the producer',
      );
      expect(MutationWeights.parse(committed).byPath, isNotEmpty);
    });

    test('a repeated path accumulates, it does not overwrite', () {
      // "The file is line oriented so a CI step can append to it without a
      // parser" — so an appended or merge-unioned table is legal, and a last-wins
      // read computes a mass smaller than the one the gate partitions by. That is
      // the silent under-count this census exists to catch, one layer up.
      expect(
        MutationWeights.parse('lib/src/a.dart 27\nlib/src/a.dart 3\n').byPath,
        {'lib/src/a.dart': 30},
      );
    });

    test('a path holding a space is one row, not a malformed one', () {
      // The producer splits on the LAST space; a `\s+` split would reject this
      // row and blame the table for a legal path.
      expect(MutationWeights.parse('lib/src/a b.dart 5\n').byPath, {
        'lib/src/a b.dart': 5,
      });
    });

    test('a path is normalized, so `./` and `\\` name the same file', () {
      // `MutationScope.normalizePath` is what the producer applies and what the
      // census applies to the scope, so a legal `./lib/src/a.dart` row names the
      // file the manifest names rather than a second, unmeasured key.
      expect(MutationWeights.parse('./lib/src/a.dart 7\n').byPath, {
        'lib/src/a.dart': 7,
      });
      expect(MutationWeights.parse('lib\\src\\a.dart 7\n').byPath, {
        'lib/src/a.dart': 7,
      });
    });
  });
}

/// The shard count the mutation workflow declares.
int _shardCount(String workflow) {
  final document = loadYaml(workflow);
  final env = document is Map ? document['env'] : null;
  final count = env is Map ? env['shard_count'] : null;
  if (count == null) {
    throw StateError('mutation-gate.yaml declares no shard_count');
  }
  return int.parse('$count');
}

/// The heaviest shard mass a balanced partition of [masses] may reach.
///
/// A file's mass is indivisible across shards: the shard that sweeps the
/// [heaviestFile]-mutant file cannot be lighter than that file, however the
/// partition is drawn. `1.6 * mean` ignores that floor, so once one file
/// outweighs the mean the assertion is unsatisfiable for every partition and
/// grades the table's shape rather than the partition (issue #308). The bound
/// is the achievable floor (`max(heaviestFile, mean)`) plus the historical
/// `0.6 * mean` of slack: exactly `1.6 * mean` while no file dominates, and
/// still red when heavy files are stacked onto one shard.
double _heaviestShardLimit({
  required List<int> masses,
  required int heaviestFile,
}) {
  final mean = masses.reduce((int a, int b) => a + b) / masses.length;
  final floor = heaviestFile > mean ? heaviestFile.toDouble() : mean;
  return floor + 0.6 * mean;
}

/// The text of every `<tag>…</tag>` in [xml], trimmed.
List<String> _entries(String xml, String tag) {
  final matches = RegExp('<$tag>([^<]*)</$tag>').allMatches(xml);
  return matches.map((RegExpMatch m) => m.group(1)!.trim()).toList()..sort();
}
