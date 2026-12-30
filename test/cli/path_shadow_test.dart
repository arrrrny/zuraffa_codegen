import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/path_shadow.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';
import 'package:zuraffa_codegen/src/version.dart';

import '../support/fake_zfa_process_manager.dart';

/// PATH-shadowing detection for the `zfa` CLI (issue #130).
///
/// [PathShadow] is a pure function of the environment and the running
/// executable, so a test simulates a shadowing binary by pointing `PATH` at a
/// temp directory that holds a `zfa` file which is not the running tool.
void main() {
  late Directory tmp;
  late Directory first;
  late Directory second;

  /// A `zfa` file in [dir], so [PathShadow.firstZfa] resolves it.
  String plantZfa(Directory dir) {
    final file = File(p.join(dir.path, 'zfa'))
      ..writeAsStringSync('#!/bin/sh\n');
    // Windows resolves `zfa` through extensions, not a mode bit.
    if (!Platform.isWindows) Process.runSync('chmod', ['+x', file.path]);
    return file.path;
  }

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('path_shadow_test');
    first = Directory(p.join(tmp.path, 'first'))..createSync();
    second = Directory(p.join(tmp.path, 'second'))..createSync();
  });

  tearDown(() {
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  });

  test('pathEntries splits PATH in order and drops empties', () {
    final shadow = PathShadow(
      environment: {'PATH': '${first.path}::${second.path}'},
    );
    expect(shadow.pathEntries, [first.path, second.path]);
  });

  test('firstZfa is null when no zfa exists on PATH', () {
    final shadow = PathShadow(environment: {'PATH': first.path});
    expect(shadow.firstZfa, isNull);
  });

  test('firstZfa resolves the first zfa in PATH order', () {
    final wanted = plantZfa(first);
    plantZfa(second);
    final shadow = PathShadow(
      environment: {'PATH': '${first.path}:${second.path}'},
    );
    expect(shadow.firstZfa, wanted);
  });

  test('firstZfa ignores a non-executable zfa on POSIX', () async {
    // A `zfa` without the execute bit is not runnable, so it is not a
    // resolvable `zfa` and must not be reported as a shadow. Windows
    // resolves through executable extensions instead (issue #2052).
    final zfa = File(p.join(first.path, 'zfa'))
      ..writeAsStringSync('#!/bin/sh\n');
    Process.runSync('chmod', ['0644', zfa.path]);
    final shadow = PathShadow(environment: {'PATH': first.path});

    expect(shadow.firstZfa, isNull);
    expect(await shadow.detect(), isNull);
    expect(await shadow.warning, isNull);
  }, skip: Platform.isWindows ? 'POSIX execute bit' : null);

  test('detect reports a shadow when zfa is not this executable', () async {
    final shadowPath = plantZfa(first);
    final shadow = PathShadow(
      environment: {'PATH': first.path},
      shadowedPackage: 'zuraffa',
      shadowedVersion: '7.6.1',
    );
    final finding = await shadow.detect();
    expect(finding, isNotNull);
    expect(finding!.path, shadowPath);
    expect(finding.package, 'zuraffa');
    expect(finding.version, '7.6.1');
  });

  test('detect is null when nothing shadows this tool', () async {
    final shadow = PathShadow(environment: {'PATH': first.path});
    expect(await shadow.detect(), isNull);
  });

  group('the --version probe runs through the seam', () {
    /// A [PathShadow] that reads its shadow's answers from [answer] instead of
    /// running a real shadowing binary.
    PathShadow probeWith(ZfaProcessResult Function() answer) => PathShadow(
      environment: {'PATH': first.path},
      processManager: FakeZfaProcessManager(onRun: (_, _, _) => answer()),
    );

    test('a parsed `<package> <version>` answer names the owner', () async {
      plantZfa(first);

      final finding = await probeWith(
        () => const ZfaProcessResult(exitCode: 0, stdout: 'zuraffa 7.6.1\n'),
      ).detect();

      expect(finding, isNotNull);
      expect(finding!.package, 'zuraffa');
      expect(finding.version, '7.6.1');
    });

    test('an unparseable answer degrades to an owner-less finding', () async {
      plantZfa(first);

      final finding = await probeWith(
        () => const ZfaProcessResult(exitCode: 0, stdout: 'not a version'),
      ).detect();

      expect(finding, isNotNull);
      expect(finding!.package, isNull);
      expect(finding.version, isNull);
    });

    test('a non-zero exit yields no version', () async {
      plantZfa(first);

      final finding = await probeWith(
        () => const ZfaProcessResult(exitCode: 1, stdout: 'zuraffa 7.6.1\n'),
      ).detect();

      expect(finding, isNotNull);
      expect(finding!.version, isNull);
      expect(finding.package, isNull);
    });

    test('a probe that cannot start at all does not throw', () async {
      plantZfa(first);

      final shadow = PathShadow(
        environment: {'PATH': first.path},
        processManager: FakeZfaProcessManager(
          onRun: (_, _, _) => throw ProcessException('zfa', const []),
        ),
      );

      final finding = await shadow.detect();
      expect(finding, isNotNull);
      expect(finding!.version, isNull);
      expect(await shadow.warning, contains('a different package'));
    });

    test('one detect() spawns the shadow once, not twice', () async {
      plantZfa(first);
      final probe = FakeZfaProcessManager(
        onRun: (_, _, _) =>
            const ZfaProcessResult(exitCode: 0, stdout: 'zuraffa 7.6.1\n'),
      );

      final finding = await PathShadow(
        environment: {'PATH': first.path},
        processManager: probe,
      ).detect();

      expect(finding!.package, 'zuraffa');
      expect(finding.version, '7.6.1');
      // The owner and the version come from ONE answer: a compiled shadow used
      // to be executed twice per `zfa --version`.
      expect(probe.invocations, hasLength(1));
    });

    test('a probe that never answers degrades instead of hanging', () async {
      plantZfa(first);
      final probe = FakeZfaProcessManager(
        // A `zfa` that blocks forever (a wrapper waiting on the network): the
        // bounded probe must give up rather than hang `zfa --version`.
        onRun: (_, _, _) => Completer<ZfaProcessResult>().future,
      );

      final finding = await PathShadow(
        environment: {'PATH': first.path},
        processManager: probe,
        probeTimeout: const Duration(milliseconds: 50),
      ).detect();

      expect(finding, isNotNull);
      expect(finding!.package, isNull);
      expect(finding.version, isNull);
    });
  });

  group('a pub global-activation shim', () {
    /// A `zfa` shim carrying the owner header `dart pub global activate`
    /// writes into the shared `~/.pub-cache/bin` (issue #224).
    String plantShim(String package, String version) {
      final file = File(p.join(first.path, 'zfa'))
        ..writeAsStringSync(
          '#!/usr/bin/env sh\n'
          '# This file was created by pub v3.14.0.\n'
          '# Package: $package\n'
          '# Version: $version\n'
          '# Executable: zfa\n'
          'dart "snapshot" "\$@"\n',
        );
      // Windows resolves `zfa` through extensions, not a mode bit.
      if (!Platform.isWindows) Process.runSync('chmod', ['+x', file.path]);
      return file.path;
    }

    /// A probe whose `--version` call would throw: an assertion that reads the
    /// shim header must never execute the shim.
    FakeZfaProcessManager unrunnableProbe() => FakeZfaProcessManager(
      onRun: (_, _, _) => throw ProcessException('zfa', const []),
    );

    test(
      'owned by this package at this version is this tool, not a shadow',
      () async {
        plantShim(zfaPackageName, packageVersion);
        final probe = unrunnableProbe();

        final shadow = PathShadow(
          environment: {'PATH': first.path},
          processManager: probe,
        );

        expect(await shadow.detect(), isNull);
        expect(await shadow.warning, isNull);
        expect(probe.invocations, isEmpty);
      },
    );

    test(
      'owned by another package names that owner without running it',
      () async {
        final shadowPath = plantShim('zuraffa', '8.0.0-dev.1');
        final probe = unrunnableProbe();

        final finding = await PathShadow(
          environment: {'PATH': first.path},
          processManager: probe,
        ).detect();

        expect(finding, isNotNull);
        expect(finding!.path, shadowPath);
        expect(finding.package, 'zuraffa');
        expect(finding.version, '8.0.0-dev.1');
        expect(probe.invocations, isEmpty);
      },
    );

    test(
      'owned by this package at ANOTHER version is a build skew, not silence',
      () async {
        final shadowPath = plantShim(zfaPackageName, '8.0.0-dev.7');
        final probe = unrunnableProbe();

        final shadow = PathShadow(
          environment: {'PATH': first.path},
          processManager: probe,
        );
        final finding = await shadow.detect();

        // A stale activation of THIS package first on PATH still runs the older
        // generator, so it is a shadow whose owner is this very package.
        expect(finding, isNotNull);
        expect(finding!.path, shadowPath);
        expect(finding.package, zfaPackageName);
        expect(finding.version, '8.0.0-dev.7');
        expect(probe.invocations, isEmpty);
        expect(
          await shadow.warning,
          allOf(
            contains('$zfaPackageName 8.0.0-dev.7'),
            contains('not this $zfaPackageName $packageVersion'),
          ),
        );
      },
    );
  });

  test('warning names the shadow owner and path when known', () async {
    plantZfa(first);
    final shadow = PathShadow(
      environment: {'PATH': first.path},
      shadowedPackage: 'zuraffa',
      shadowedVersion: '7.6.1',
    );
    expect(await shadow.warning, contains('zuraffa 7.6.1'));
    expect(await shadow.warning, contains(first.path));
  });

  test(
    'warning degrades to a version-agnostic line when owner unknown',
    () async {
      plantZfa(first);
      final shadow = PathShadow(environment: {'PATH': first.path});
      expect(await shadow.warning, contains('a different package'));
      expect(await shadow.warning, isNot(contains('(')));
    },
  );

  test('warning is null when nothing shadows this tool', () async {
    final shadow = PathShadow(environment: {'PATH': first.path});
    expect(await shadow.warning, isNull);
  });

  group('the fix line is derived from the finding (issue #224 review)', () {
    test('a pub shim is cleared by deactivating its package', () async {
      final shim = File(p.join(first.path, 'zfa'))
        ..writeAsStringSync(
          '#!/usr/bin/env sh\n'
          '# Package: zuraffa\n'
          '# Version: 8.0.0-dev.1\n',
        );
      // A pub shim is executable; a non-executable `zfa` is not resolvable.
      if (!Platform.isWindows) Process.runSync('chmod', ['+x', shim.path]);
      final finding = await PathShadow(environment: {'PATH': first.path})
          .detect();

      expect(
        PathShadow.fixLine(finding!),
        contains('dart pub global deactivate zuraffa'),
      );
    });

    test('a compiled binary gets a path remedy, never a pub command', () {
      // No pub header: this file is not an install pub can remove, which is
      // exactly the `~/.local/bin/zfa` case issue #224 reports.
      final compiled = plantZfa(first);
      final finding = ShadowFinding.fromTrusted(
        path: compiled,
        package: 'zuraffa',
        version: '7.6.1',
      );

      final fixLine = PathShadow.fixLine(finding);
      expect(fixLine, contains('is not a pub install'));
      expect(fixLine, contains(compiled));
      expect(fixLine, isNot(contains('dart pub global deactivate')));
    });
  });
}
