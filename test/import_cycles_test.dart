import 'dart:io';

import 'package:test/test.dart';

/// Regression test for arrrrny/zuraffa_codegen#2298.
///
/// The package carried 4 cross-library import cycles spanning 21 files:
/// `cli/` (version_command <-> zfa_runner <-> cli_runner),
/// `core/transaction/` (conflict_detector <-> file_operation),
/// `self_host/sync_*` (sync_factory and its emitters) and
/// `self_host/persistence_*` (persistence_factory and its emitters).
///
/// This test recomputes the Tarjan strongly-connected components of the
/// cross-library import graph over `lib/` and fails if any component holds
/// more than one library. It is the acceptance criterion for #2298 — "Tarjan
/// SCC check over `lib/` cross-library imports reports `0` cycles" — kept as a
/// permanent guard so a reintroduced cycle fails here, not in review.
void main() {
  group('cross-library import graph', () {
    test('lib/ has no import cycles (#2298)', () {
      final lib = Directory('lib');
      expect(
        lib.existsSync(),
        isTrue,
        reason: 'run from the package root (dart test sets cwd to it)',
      );

      final files = <String>[];
      void walk(String dir) {
        for (final e in Directory(dir).listSync()) {
          if (e is Directory) {
            walk(e.path);
          } else if (e.path.endsWith('.dart')) {
            files.add(e.path);
          }
        }
      }

      walk('lib');
      expect(files, isNotEmpty, reason: 'lib/ scan returned no files');

      final edges = <String, Set<String>>{};
      final importRe = RegExp(r"^import\s+'([^']+)';", multiLine: true);
      for (final f in files) {
        final out = <String>{};
        for (final m in importRe.allMatches(File(f).readAsStringSync())) {
          final spec = m.group(1)!;
          String? target;
          if (spec.startsWith('package:')) {
            final rest = spec.substring('package:'.length); // '<pkg>/<path>'
            final slash = rest.indexOf('/');
            final pkg = slash < 0 ? rest : rest.substring(0, slash);
            final path = slash < 0 ? '' : rest.substring(slash + 1);
            if (pkg == 'zuraffa_codegen') {
              final cand = path.startsWith('src/') ? path : 'src/$path';
              final t = 'lib/$cand';
              target = File(t).existsSync()
                  ? t
                  : (File('$t.dart').existsSync() ? '$t.dart' : null);
            }
          } else if (!spec.startsWith('dart:')) {
            final dir = f.substring(0, f.lastIndexOf('/') + 1);
            final t = dir + spec;
            target = File(t).existsSync()
                ? t
                : (File('$t.dart').existsSync() ? '$t.dart' : null);
          }
          if (target != null) out.add(target);
        }
        edges[f] = out;
      }

      final cycles = tarjan(files, edges).where((c) => c.length > 1).toList();
      expect(
        cycles,
        isEmpty,
        reason: cycles.isEmpty
            ? 'no cycles'
            : 'cross-library import cycles: '
                  '${cycles.fold<int>(0, (n, c) => n + c.length)} files in '
                  '${cycles.length} cycle(s):\n'
                  '${cycles.map((c) => c.join('\n  ')).join('\n---\n')}',
      );
    });
  });
}

/// Tarjan's SCC algorithm; returns every strongly-connected component.
List<List<String>> tarjan(List<String> nodes, Map<String, Set<String>> edges) {
  final index = <String, int>{};
  final lowlink = <String, int>{};
  final onStack = <String, bool>{};
  final stack = <String>[];
  final sccs = <List<String>>[];
  var idx = 0;

  void strongConnect(String v) {
    index[v] = idx;
    lowlink[v] = idx;
    idx++;
    stack.add(v);
    onStack[v] = true;
    for (final w in edges[v] ?? const <String>{}) {
      if (!index.containsKey(w)) {
        strongConnect(w);
        if (lowlink[w]! < lowlink[v]!) {
          lowlink[v] = lowlink[w]!;
        }
      } else if (onStack[w]! && lowlink[w]! < lowlink[v]!) {
        lowlink[v] = lowlink[w]!;
      }
    }
    if (lowlink[v] == index[v]) {
      final comp = <String>[];
      String? w;
      do {
        w = stack.removeLast();
        onStack[w] = false;
        comp.add(w);
      } while (w != v);
      sccs.add(comp);
    }
  }

  for (final f in nodes) {
    if (!index.containsKey(f)) strongConnect(f);
  }
  return sccs;
}
