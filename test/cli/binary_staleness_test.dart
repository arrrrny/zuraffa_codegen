import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/binary_staleness.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';

import '../support/fake_zfa_process_manager.dart';

/// A git probe that answers [head] for any `git rev-parse HEAD` call.
FakeZfaProcessManager headProbe(String? head, {int exitCode = 0}) {
  return FakeZfaProcessManager(
    onRun: (executable, args, workingDirectory) async {
      if (exitCode != 0 || head == null) {
        return ZfaProcessResult(exitCode: exitCode, stderr: 'not a git repo');
      }
      return ZfaProcessResult(exitCode: 0, stdout: head);
    },
  );
}

void main() {
  group('isVmExecutableName', () {
    test('recognizes Dart VM and harness shapes', () {
      for (final name in [
        'dart',
        'dart.exe',
        'dartaotruntime',
        'dartvm',
        'flutter_tester',
      ]) {
        expect(isVmExecutableName(name), isTrue, reason: name);
      }
    });

    test('does not treat a compiled zfa as a VM', () {
      for (final name in ['zfa', 'zfa_exe', 'zfa-1.2.3']) {
        expect(isVmExecutableName(name), isFalse, reason: name);
      }
    });
  });

  group('StalenessReport', () {
    test('is stale only when both commits are known and differ', () {
      const stale = StalenessReport(
        binaryDir: '/bin',
        buildCommit: 'aaaa',
        checkoutRoot: '/src',
        checkoutHead: 'bbbb',
      );
      expect(stale.isStale, isTrue);
      expect(stale.warning, contains('older than this checkout'));
      expect(stale.warning, contains('aaaa'));
      expect(stale.warning, contains('bbbb'));
    });

    test('is not stale when the commits agree', () {
      const same = StalenessReport(
        binaryDir: '/bin',
        buildCommit: 'aaaa',
        checkoutRoot: '/src',
        checkoutHead: 'aaaa',
      );
      expect(same.isStale, isFalse);
      expect(same.warning, isNull);
    });

    test('an empty commit is never proof of staleness', () {
      const unknown = StalenessReport(
        binaryDir: '/bin',
        buildCommit: '',
        checkoutRoot: '/src',
        checkoutHead: 'bbbb',
      );
      expect(unknown.isStale, isFalse);
      expect(unknown.warning, isNull);
    });
  });

  group('BinaryStaleness', () {
    late Directory tmp;

    setUp(() => tmp = Directory.systemTemp.createTempSync('staleness-'));
    tearDown(() => tmp.deleteSync(recursive: true));

    test('readBuildCommit returns the trimmed marker', () {
      File('${tmp.path}/$zfaBuildCommitMarker').writeAsStringSync(' abc123 \n');
      expect(BinaryStaleness().readBuildCommit(tmp.path), 'abc123');
    });

    test('readBuildCommit is null without a marker', () {
      expect(BinaryStaleness().readBuildCommit(tmp.path), isNull);
    });

    test('readBuildCommit is null for an empty marker', () {
      File('${tmp.path}/$zfaBuildCommitMarker').writeAsStringSync('   \n');
      expect(BinaryStaleness().readBuildCommit(tmp.path), isNull);
    });

    test('readBuildCommit is null for a null directory', () {
      expect(BinaryStaleness().readBuildCommit(null), isNull);
    });

    test('findCheckout walks up to the zuraffa pubspec', () {
      final repo = Directory('${tmp.path}/repo')..createSync();
      File('${repo.path}/pubspec.yaml').writeAsStringSync('name: zuraffa\n');
      final nested = Directory('${repo.path}/lib/src/deep')
        ..createSync(recursive: true);

      expect(BinaryStaleness.findCheckout(nested.path), repo.path);
    });

    test('findCheckout finds a zuraffa_codegen checkout', () {
      final repo = Directory('${tmp.path}/repo')..createSync();
      File('${repo.path}/pubspec.yaml')
          .writeAsStringSync('name: zuraffa_codegen\n');
      final nested = Directory('${repo.path}/lib/src/deep')
        ..createSync(recursive: true);

      expect(BinaryStaleness.findCheckout(nested.path), repo.path);
    });

    test(
      'findCheckout matches a quoted zuraffa_codegen name with a comment',
      () {
        final repo = Directory('${tmp.path}/quoted')..createSync();
        File('${repo.path}/pubspec.yaml')
            .writeAsStringSync("name: 'zuraffa_codegen' # the codegen tool\n");
        final nested = Directory('${repo.path}/lib')..createSync();

        expect(BinaryStaleness.findCheckout(nested.path), repo.path);
      },
    );

    test('findCheckout ignores a foreign pubspec and keeps walking', () {
      final repo = Directory('${tmp.path}/repo')..createSync();
      File('${repo.path}/pubspec.yaml').writeAsStringSync('name: other\n');
      File('${tmp.path}/pubspec.yaml').writeAsStringSync('name: zuraffa\n');

      expect(BinaryStaleness.findCheckout(repo.path), tmp.path);
    });

    test('findCheckout is null outside any zuraffa worktree', () {
      final dir = Directory('${tmp.path}/plain')..createSync();
      expect(BinaryStaleness.findCheckout(dir.path), isNull);
    });

    test('checkoutHead is null when git fails', () async {
      final probe = BinaryStaleness(
        processManager: headProbe(null, exitCode: 128),
      );
      expect(await probe.checkoutHead(tmp.path), isNull);
    });

    test('checkoutHead is null when git answers empty', () async {
      final probe = BinaryStaleness(processManager: headProbe(''));
      expect(await probe.checkoutHead(tmp.path), isNull);
    });

    test('probe is null for a source run (no binary dir)', () async {
      final probe = BinaryStaleness(processManager: headProbe('abc'));
      expect(await probe.probe(cwd: tmp.path), isNull);
      expect(
        (await probe.probeDetailed(cwd: tmp.path)).skipReason,
        StalenessSkipReason.sourceRun,
      );
    });

    test('probeDetailed names a missing marker', () async {
      final probe = BinaryStaleness(binaryDir: tmp.path);
      expect(
        (await probe.probeDetailed(cwd: tmp.path)).skipReason,
        StalenessSkipReason.noMarker,
      );
    });

    test('probeDetailed names a missing checkout', () async {
      File('${tmp.path}/$zfaBuildCommitMarker').writeAsStringSync('abc');
      final plain = Directory('${tmp.path}/plain')..createSync();
      final probe = BinaryStaleness(binaryDir: tmp.path);
      expect(
        (await probe.probeDetailed(cwd: plain.path)).skipReason,
        StalenessSkipReason.noCheckout,
      );
    });

    test('probeDetailed names an unresolvable HEAD', () async {
      File('${tmp.path}/pubspec.yaml').writeAsStringSync('name: zuraffa\n');
      File('${tmp.path}/$zfaBuildCommitMarker').writeAsStringSync('abc');
      final probe = BinaryStaleness(
        binaryDir: tmp.path,
        processManager: headProbe(null, exitCode: 1),
      );
      expect(
        (await probe.probeDetailed(cwd: tmp.path)).skipReason,
        StalenessSkipReason.noHead,
      );
    });

    test('probe reports the two commits when everything resolves', () async {
      File('${tmp.path}/pubspec.yaml').writeAsStringSync('name: zuraffa\n');
      File('${tmp.path}/$zfaBuildCommitMarker').writeAsStringSync('old');
      final probe = BinaryStaleness(
        binaryDir: tmp.path,
        processManager: headProbe('new'),
      );

      final report = await probe.probe(cwd: tmp.path);

      expect(report, isNotNull);
      expect(report!.buildCommit, 'old');
      expect(report.checkoutHead, 'new');
      expect(report.isStale, isTrue);
      expect(await probe.warningFor(cwd: tmp.path), contains('older than'));
    });

    test('warningFor is null when the commits agree', () async {
      File('${tmp.path}/pubspec.yaml').writeAsStringSync('name: zuraffa\n');
      File('${tmp.path}/$zfaBuildCommitMarker').writeAsStringSync('same');
      final probe = BinaryStaleness(
        binaryDir: tmp.path,
        processManager: headProbe('same'),
      );
      expect(await probe.warningFor(cwd: tmp.path), isNull);
    });

    test('shortCommit truncates to twelve characters and keeps short ones', () {
      expect(BinaryStaleness.shortCommit('abcdefghijklmnop'), 'abcdefghijkl');
      expect(BinaryStaleness.shortCommit('abc'), 'abc');
    });
  });
}
