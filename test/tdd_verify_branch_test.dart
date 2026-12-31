// Direct mirrored unit tests for lib/tdd_verify_branch.dart (the branch
// test-first audit). Every case builds a real throwaway git repository and
// drives runBranchAudit with the default process manager, so the git ordering
// and the waiver read are exercised for real, never through a stub.
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/tdd_verify.dart';

Directory? _repo;

void _git(Directory repo, List<String> args) {
  final r = Process.runSync('git', args, workingDirectory: repo.path);
  if (r.exitCode != 0) {
    fail('git ${args.join(' ')} failed: ${r.stderr}');
  }
}

void _write(Directory repo, String path, String content) {
  final file = File(p.join(repo.path, path));
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(content);
}

String _commit(Directory repo, String message) {
  _git(repo, ['add', '-A']);
  _git(repo, ['commit', '-q', '-m', message]);
  final r = Process.runSync('git', [
    'rev-parse',
    'HEAD',
  ], workingDirectory: repo.path);
  return r.stdout.toString().trim();
}

void _initRepo() {
  _repo = Directory.systemTemp.createTempSync('zfa-branch-mirror-');
  _git(_repo!, ['init', '-q', '-b', 'main']);
  _git(_repo!, ['config', 'user.email', 'test@example.com']);
  _git(_repo!, ['config', 'user.name', 'Test']);
  _write(_repo!, 'README.md', '# fixture\n');
  _commit(_repo!, 'chore: init');
}

void main() {
  setUp(_initRepo);
  tearDown(() {
    if (_repo != null && _repo!.existsSync()) {
      _repo!.deleteSync(recursive: true);
    }
    _repo = null;
  });

  test('fails branch when modified lib/ file has no paired test diff and no '
      'valid waiver', () {
    // An unpaired production diff: the behaviour lands with no test and no
    // waiver on disk, so the row must grade NO_TEST and fail the branch.
    _write(_repo!, 'lib/foo.dart', 'int foo() => 1;\n');
    final sha = _commit(_repo!, 'feat: foo');

    final audit = runBranchAudit(repoRoot: _repo!.path, base: 'HEAD~1');

    expect(audit.files, hasLength(1));
    final file = audit.files.single;
    expect(file.source, 'lib/foo.dart');
    expect(file.evidence, BranchEvidence.noTest);
    expect(
      file.test,
      'test/foo_test.dart',
      reason: 'the mirror pair is expected',
    );
    expect(file.sourceCommit, sha.substring(0, file.sourceCommit.length));
    expect(
      sha.startsWith(file.sourceCommit),
      isTrue,
      reason: 'the audit records short shas; the fixture sha is full',
    );
    expect(file.testCommit, isNull);
    expect(audit.passed, isFalse);
    expect(audit.verdict, Verdict.fail);
    expect(audit.evidenceLine, contains('FAIL'));
  });

  test('passes branch when paired test file is modified in same diff', () {
    // The paired test lands in the same commit as the behaviour: SAME_COMMIT,
    // a gap that passes (PASS_WITH_GAPS), never a failure.
    _write(_repo!, 'lib/foo.dart', 'int foo() => 1;\n');
    _write(
      _repo!,
      'test/foo_test.dart',
      'import "package:zuraffa_codegen/tdd_verify.dart";\n'
          'void main() { expect(foo(), 1); }\n',
    );
    _commit(_repo!, 'feat: foo with its test');

    final audit = runBranchAudit(repoRoot: _repo!.path, base: 'HEAD~1');

    expect(audit.files, hasLength(1));
    final file = audit.files.single;
    expect(file.source, 'lib/foo.dart');
    expect(file.test, 'test/foo_test.dart');
    expect(file.evidence, BranchEvidence.sameCommit);
    expect(audit.passed, isTrue);
    expect(audit.verdict, Verdict.passWithGaps);
  });

  test('a valid waiver accepts an otherwise unpaired row, so no-waiver fails '
      'and waived passes', () {
    // Control for the two mandated cases: the same unpaired diff passes once a
    // waiver names the exact path — the waiver is what the "no valid waiver"
    // case lacks.
    _write(_repo!, 'lib/foo.dart', 'int foo() => 1;\n');
    _commit(_repo!, 'feat: foo');
    _write(
      _repo!,
      '.zfa/tdd-waiver.txt',
      'lib/foo.dart  accepted test-after: behaviour-preserving rename\n',
    );

    final audited = runBranchAudit(repoRoot: _repo!.path, base: 'HEAD~1');

    expect(audited.files.single.evidence, BranchEvidence.noTest);
    expect(audited.files.single.waived, isTrue);
    expect(
      audited.files.single.waiverReason,
      contains('behaviour-preserving rename'),
    );
    expect(audited.passed, isTrue);
    expect(audited.verdict, Verdict.passWithGaps);
  });
}
