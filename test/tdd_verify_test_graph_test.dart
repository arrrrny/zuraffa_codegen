// Direct mirrored unit tests for lib/tdd_verify_test_graph.dart — the import
// graph the branch audit uses to resolve which test covers a lib/ source.
// Both cases drive runBranchAudit against real throwaway git repositories, so
// transitive edges and cycles are resolved by the real graph, not a stub.
//
// The graph traverses a test's imports/exports/parts and, from a lib, its
// exports/parts — but NOT a lib's private imports ("a library's private
// imports are not visible to the test"). So the transitive case uses a
// test→helper→source import chain (a shared harness seam), and the cyclic case
// uses a re-export cycle in lib/ — both edge types the graph actually walks.
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/tdd_verify.dart';

void _git(Directory repo, List<String> args) {
  final r = Process.runSync('git', args, workingDirectory: repo.path);
  if (r.exitCode != 0) fail('git ${args.join(' ')} failed: ${r.stderr}');
}

void _write(Directory repo, String path, String content) {
  final file = File(p.join(repo.path, path));
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}

String _commit(Directory repo, String message) {
  _git(repo, ['add', '-A']);
  _git(repo, ['commit', '-q', '-m', message]);
  return Process.runSync('git', [
    'rev-parse',
    'HEAD',
  ], workingDirectory: repo.path).stdout.toString().trim();
}

void main() {
  late Directory repo;
  late String base;
  setUp(() {
    repo = Directory.systemTemp.createTempSync('zfa-graph-mirror-');
    _git(repo, ['init', '-q', '-b', 'main']);
    _git(repo, ['config', 'user.email', 'test@example.com']);
    _git(repo, ['config', 'user.name', 'Test']);
    _write(repo, 'README.md', '# fixture\n');
    base = _commit(repo, 'chore: init');
  });
  tearDown(() {
    if (repo.existsSync()) repo.deleteSync(recursive: true);
  });

  test('resolves transitive test-to-source import edges and breaks cyclic imports '
      'without infinite recursion', () {
    // --- transitive: harness_test -> harness_helper (test) -> a.dart ---------
    // a.dart has no mirror test; the only test covering it is
    // test/harness_test.dart, reached through the shared test helper's import.
    _write(
      repo,
      'test/harness_helper.dart',
      'import "../lib/a.dart";\nint helper() => a();\n',
    );
    _write(
      repo,
      'test/harness_test.dart',
      "import 'harness_helper.dart';\n"
          'void main() { expect(helper(), 1); }\n',
    );
    _commit(repo, 'test: harness transitive');
    _write(repo, 'lib/a.dart', 'int a() => 1;\n');
    _commit(repo, 'feat: a');

    final audit = runBranchAudit(repoRoot: repo.path, base: base);
    final aRow = audit.files.singleWhere((f) => f.source == 'lib/a.dart');
    // Resolved through the transitive test→helper→source edges, not a mirror
    // test/a_test.dart (which does not exist).
    expect(aRow.test, 'test/harness_test.dart');
    expect(aRow.evidence, BranchEvidence.testFirst);
    expect(audit.passed, isTrue);

    // --- cyclic: a.dart <-> b.dart re-export loop, with a real covering test -
    // A fresh repo: the exports cycle must not hang the audit (the graph's
    // seen-set breaks it) and must still resolve both members.
    final cyclic = Directory.systemTemp.createTempSync('zfa-graph-cycle-');
    addTearDown(() {
      if (cyclic.existsSync()) cyclic.deleteSync(recursive: true);
    });
    _git(cyclic, ['init', '-q', '-b', 'main']);
    _git(cyclic, ['config', 'user.email', 'test@example.com']);
    _git(cyclic, ['config', 'user.name', 'Test']);
    _write(cyclic, 'README.md', '# fixture\n');
    final cyclicBase = _commit(cyclic, 'chore: init');
    _write(cyclic, 'lib/a.dart', "export 'b.dart';\nint a() => 1;\n");
    _write(cyclic, 'lib/b.dart', "export 'a.dart';\nint b() => 2;\n");
    _write(
      cyclic,
      'test/a_test.dart',
      'import "../lib/a.dart";\n'
          'void main() { expect(a(), 1); expect(b(), 2); }\n',
    );
    _commit(cyclic, 'feat: cyclic a/b with test');

    // Returns promptly (no infinite recursion) and resolves both cycle members.
    final cyclicAudit = runBranchAudit(repoRoot: cyclic.path, base: cyclicBase);
    final aCyclic = cyclicAudit.files.singleWhere(
      (f) => f.source == 'lib/a.dart',
    );
    final bCyclic = cyclicAudit.files.singleWhere(
      (f) => f.source == 'lib/b.dart',
    );
    expect(aCyclic.evidence, isNot(BranchEvidence.noTest));
    expect(bCyclic.evidence, isNot(BranchEvidence.noTest));
    expect(cyclicAudit.passed, isTrue);
  });
}
