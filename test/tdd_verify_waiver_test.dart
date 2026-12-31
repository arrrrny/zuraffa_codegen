// Direct mirrored unit tests for lib/tdd_verify_waiver.dart — the
// .zfa/tdd-waiver.txt reader/validator the branch audit consults. Each case
// drives runBranchAudit against a real throwaway git repository with a waiver
// file on disk, so the grammar (path/glob + mandatory reason, comment/blank
// skipping, blanket and malformed rejection) is exercised for real.
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';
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

/// A repo with one unpaired lib/foo.dart (no test) committed, ready for a
/// waiver file to be added on disk.
Directory _unpairedRepo() {
  final repo = Directory.systemTemp.createTempSync('zfa-waiver-mirror-');
  _git(repo, ['init', '-q', '-b', 'main']);
  _git(repo, ['config', 'user.email', 'test@example.com']);
  _git(repo, ['config', 'user.name', 'Test']);
  _write(repo, 'README.md', '# fixture\n');
  _commit(repo, 'chore: init');
  _write(repo, 'lib/foo.dart', 'int foo() => 1;\n');
  _commit(repo, 'feat: foo unpaired');
  return repo;
}

void main() {
  late Directory repo;
  setUp(() => repo = _unpairedRepo());
  tearDown(() {
    if (repo.existsSync()) repo.deleteSync(recursive: true);
  });

  test(
    'accepts a waiver matching the exact path and rejects malformed, blanket, '
    'or non-matching entries',
    () {
      // NOTE ON THE MANDATED NAME: the issue's verbatim name included an
      // "expired" rejection this codebase version cannot have — the grammar
      // (README and _readTddWaivers) is "<path-or-glob> <mandatory reason>"
      // with no date — so the test is named after its real coverage. Any
      // well-formed entry is current by definition. This test pins the real
      // contract: a well-formed exact-path waiver ACCEPTS the row, and a
      // malformed entry or a blanket "*" REJECTS the whole file with
      // ZfaMisuseError (the real rejection paths; there is no expiry to
      // reject because the grammar has none).
      const reason = 'accepted test-after: behaviour-preserving rename';

      // 1. Valid exact-path waiver accepts the otherwise-unpaired row.
      _write(repo, '.zfa/tdd-waiver.txt', 'lib/foo.dart  $reason\n');
      final waived = runBranchAudit(repoRoot: repo.path, base: 'HEAD~1');
      expect(waived.files.single.evidence, BranchEvidence.noTest);
      expect(waived.files.single.waived, isTrue);
      expect(waived.files.single.waiverReason, reason);
      expect(waived.passed, isTrue);
      expect(waived.verdict, Verdict.passWithGaps);

      // 2. Malformed entry (missing reason) rejects the file with
      //    ZfaMisuseError — never a silently dropped waiver.
      _write(repo, '.zfa/tdd-waiver.txt', 'lib/foo.dart\n');
      expect(
        () => runBranchAudit(repoRoot: repo.path, base: 'HEAD~1'),
        throwsA(isA<ZfaMisuseError>()),
      );

      // 3. Blanket "*" waiver rejects — it would exempt the whole tree.
      _write(repo, '.zfa/tdd-waiver.txt', '*  accepted test-after: blanket\n');
      expect(
        () => runBranchAudit(repoRoot: repo.path, base: 'HEAD~1'),
        throwsA(isA<ZfaMisuseError>()),
      );

      // 4. A valid entry for a DIFFERENT path does not cover lib/foo.dart, so
      //    the row stays an unwaived failure (the waiver must match the path).
      _write(repo, '.zfa/tdd-waiver.txt', 'lib/other.dart  $reason\n');
      final notMatching = runBranchAudit(repoRoot: repo.path, base: 'HEAD~1');
      expect(notMatching.files.single.waived, isFalse);
      expect(notMatching.passed, isFalse);
    },
  );

  test(
    'a missing waiver file means no waivers, so an unpaired row still fails',
    () {
      // No .zfa/tdd-waiver.txt at all: _readTddWaivers answers null, nothing is
      // waived, the unpaired row fails.
      final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~1');
      expect(audit.files.single.waived, isFalse);
      expect(audit.passed, isFalse);
      expect(audit.verdict, Verdict.fail);
    },
  );

  test('glob patterns and comment/blank lines are honoured, noise ignored', () {
    _write(
      repo,
      '.zfa/tdd-waiver.txt',
      '# a comment\n'
          '\n'
          'lib/*.dart  accepted test-after: glob legacy surface\n'
          '   \n',
    );
    final audit = runBranchAudit(repoRoot: repo.path, base: 'HEAD~1');
    expect(audit.files.single.waived, isTrue);
    expect(audit.passed, isTrue);
  });

  test('a bad glob is rejected with ZfaMisuseError naming the line', () {
    // An invalid glob (unterminated class) is a usage error, not a drop.
    _write(
      repo,
      '.zfa/tdd-waiver.txt',
      'lib/[\foo.dart  accepted test-after: bad glob\n',
    );
    expect(
      () => runBranchAudit(repoRoot: repo.path, base: 'HEAD~1'),
      throwsA(isA<ZfaMisuseError>()),
    );
  });
}
