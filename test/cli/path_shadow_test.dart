import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/path_shadow.dart';
import 'package:zuraffa_codegen/src/cli/process_manager.dart';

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

  test('detect reports a shadow when zfa is not this executable', () {
    final shadowPath = plantZfa(first);
    final shadow = PathShadow(
      environment: {'PATH': first.path},
      shadowedPackage: 'zuraffa',
      shadowedVersion: '7.6.1',
    );
    final finding = shadow.detect();
    expect(finding, isNotNull);
    expect(finding!.path, shadowPath);
    expect(finding.package, 'zuraffa');
    expect(finding.version, '7.6.1');
  });

  test('detect is null when nothing shadows this tool', () {
    final shadow = PathShadow(environment: {'PATH': first.path});
    expect(shadow.detect(), isNull);
  });

  group('the --version probe runs through the seam', () {
    /// A [PathShadow] that reads its shadow's answers from [answer] instead of
    /// running a real shadowing binary.
    PathShadow probeWith(ZfaProcessResult Function() answer) => PathShadow(
      environment: {'PATH': first.path},
      processManager: FakeZfaProcessManager(onRunSync: (_, _, _) => answer()),
    );

    test('a parsed `<package> <version>` answer names the owner', () {
      plantZfa(first);

      final finding = probeWith(
        () => const ZfaProcessResult(exitCode: 0, stdout: 'zuraffa 7.6.1\n'),
      ).detect();

      expect(finding, isNotNull);
      expect(finding!.package, 'zuraffa');
      expect(finding.version, '7.6.1');
    });

    test('an unparseable answer degrades to an owner-less finding', () {
      plantZfa(first);

      final finding = probeWith(
        () => const ZfaProcessResult(exitCode: 0, stdout: 'not a version'),
      ).detect();

      expect(finding, isNotNull);
      expect(finding!.package, isNull);
      expect(finding.version, isNull);
    });

    test('a non-zero exit yields no version', () {
      plantZfa(first);

      final finding = probeWith(
        () => const ZfaProcessResult(exitCode: 1, stdout: 'zuraffa 7.6.1\n'),
      ).detect();

      expect(finding, isNotNull);
      expect(finding!.version, isNull);
      expect(finding.package, isNull);
    });

    test('a probe that cannot start at all does not throw', () {
      plantZfa(first);

      final shadow = PathShadow(
        environment: {'PATH': first.path},
        processManager: FakeZfaProcessManager(
          onRunSync: (_, _, _) => throw ProcessException('zfa', const []),
        ),
      );

      final finding = shadow.detect();
      expect(finding, isNotNull);
      expect(finding!.version, isNull);
      expect(shadow.warning, contains('a different package'));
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
      return file.path;
    }

    /// A probe whose `--version` call would throw: an assertion that reads the
    /// shim header must never execute the shim.
    FakeZfaProcessManager unrunnableProbe() => FakeZfaProcessManager(
      onRunSync: (_, _, _) => throw ProcessException('zfa', const []),
    );

    test('owned by zuraffa_codegen is this tool, not a shadow', () {
      plantShim('zuraffa_codegen', '8.0.0-dev.13');

      final shadow = PathShadow(
        environment: {'PATH': first.path},
        processManager: unrunnableProbe(),
      );

      expect(shadow.detect(), isNull);
      expect(shadow.warning, isNull);
    });

    test('owned by another package names that owner without running it', () {
      final shadowPath = plantShim('zuraffa', '8.0.0-dev.1');
      final probe = unrunnableProbe();

      final finding = PathShadow(
        environment: {'PATH': first.path},
        processManager: probe,
      ).detect();

      expect(finding, isNotNull);
      expect(finding!.path, shadowPath);
      expect(finding.package, 'zuraffa');
      expect(finding.version, '8.0.0-dev.1');
      expect(probe.invocations, isEmpty);
    });
  });

  test('warning names the shadow owner and path when known', () {
    plantZfa(first);
    final shadow = PathShadow(
      environment: {'PATH': first.path},
      shadowedPackage: 'zuraffa',
      shadowedVersion: '7.6.1',
    );
    expect(shadow.warning, contains('zuraffa 7.6.1'));
    expect(shadow.warning, contains(first.path));
  });

  test('warning degrades to a version-agnostic line when owner unknown', () {
    plantZfa(first);
    final shadow = PathShadow(environment: {'PATH': first.path});
    expect(shadow.warning, contains('a different package'));
    expect(shadow.warning, isNot(contains('(')));
  });

  test('warning is null when nothing shadows this tool', () {
    final shadow = PathShadow(environment: {'PATH': first.path});
    expect(shadow.warning, isNull);
  });

  test('fixLine tells the operator how to clear the shadow', () {
    expect(PathShadow.fixLine, contains('dart pub global deactivate zuraffa'));
  });
}
