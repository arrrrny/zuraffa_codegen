import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_mutation_gate/zuraffa_mutation_gate.dart';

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
void main() {
  group('mutation-weights.txt describes exactly the scope', () {
    test('every scoped file has a measured mass, and every row names a scoped file', () {
      // Codegen partitions the scope that `mutation-scope.xml` lists; the
      // catalog, di-bootstrap and graphql manifests are swept by their own
      // configs and carry no weights table.
      final scope = File('mutation-scope.xml');
      final weights = File('mutation-weights.txt');
      expect(
        scope.existsSync(),
        isTrue,
        reason: 'mutation-scope.xml is missing',
      );
      expect(
        weights.existsSync(),
        isTrue,
        reason:
            'mutation-weights.txt is missing — the shards partition by it, and '
            'without it they fall back to file counts',
      );

      final scoped = _entries(scope.readAsStringSync(), 'file');
      expect(scoped, isNotEmpty, reason: 'the scope lists no files');

      final table = <String, int>{};
      for (final line in weights.readAsStringSync().split('\n')) {
        final trimmed = line.trim();
        if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
        final parts = trimmed.split(RegExp(r'\s+'));
        if (parts.length < 2) continue;
        table[parts.first] = int.tryParse(parts[1]) ?? 0;
      }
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

      final stale = table.keys.where((String path) => !scoped.contains(path));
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
      final table = _table(File('mutation-weights.txt').readAsStringSync());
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
      final mean = masses.reduce((int a, int b) => a + b) / count;
      final heaviest = masses.reduce((int a, int b) => a > b ? a : b);
      expect(
        heaviest,
        lessThan(2 * mean),
        reason:
            'shard masses $masses: the heaviest shard is $heaviest mutants, '
            'twice the mean ${mean.toStringAsFixed(1)} or more — re-partition '
            'instead of letting one shard set the gate wall time',
      );
    });
  });
}

/// The `<path> <mass>` rows of a weights table, comments skipped.
Map<String, int> _table(String source) {
  final table = <String, int>{};
  for (final line in source.split('\n')) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length < 2) continue;
    table[parts.first] = int.tryParse(parts[1]) ?? 0;
  }
  return table;
}

/// The shard count the mutation workflow declares.
int _shardCount(String workflow) {
  final match = RegExp(r'shard_count:\s*"(\d+)"').firstMatch(workflow);
  if (match == null) {
    throw StateError('mutation-gate.yaml declares no shard_count');
  }
  return int.parse(match.group(1)!);
}

/// The text of every `<tag>…</tag>` in [xml], trimmed.
List<String> _entries(String xml, String tag) {
  final matches = RegExp('<$tag>([^<]*)</$tag>').allMatches(xml);
  return matches.map((RegExpMatch m) => m.group(1)!.trim()).toList()..sort();
}
