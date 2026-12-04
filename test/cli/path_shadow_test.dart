import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:zuraffa_codegen/src/cli/path_shadow.dart';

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
