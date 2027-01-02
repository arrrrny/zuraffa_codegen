import 'dart:io';

import 'package:test/test.dart';

/// The zorphy 5.0.0 descriptor-field migration gate (issue #2682).
///
/// zorphy 5.0.0 removed the bare `Field` descriptor class — its replacement
/// `ZorphyDescriptorField` carries the same const `(name, [getValue,
/// setValue])` surface (zorphy issues #1667/#1746). Every hand-written
/// descriptor surface in this repo — the bootstrap compiles-clean fixture,
/// the container-behavior fixture, the self-host persistence fixtures, the
/// xray seed regression, the use-case compiles-clean fixture — and the doc
/// comments that describe the descriptor surface must name the new class,
/// or the checkout stops compiling the moment the kernel moves to
/// `zuraffa_core 8.0.0-dev.76` / `zorphy ^5.0.0`.
///
/// Generated `*.zorphy.dart` / `*.g.dart` parts are excluded: the zorphy
/// generator owns them (AGENTS.md), and under zorphy 5 it emits
/// `ZorphyDescriptorField` itself.
///
/// The generic descriptor spelling is the discriminating one: `package:code_builder`'s
/// library-field class is non-generic (`Field((f) => ...)`, `<Field>[...]`),
/// and `FieldViolation` never carries a generic argument, so only the
/// descriptor usages match.

// Scan roots and skipped directory names. The skip is component-based: a
// path *containing* `build` (e.g. the `builder` tree this #2682 migration
// lives in) is scanned, while a real `build`/`.dart_tool`/`.git` directory
// is skipped. A substring match (`skippedDirs.any(path.contains)`) exempted
// that whole builder tree from the gate — the false pass this file guards.
const _scannedRoots = <String>[
  'lib',
  'test',
  'bin',
  'example/lib',
  'example/bin',
];
const _skippedDirs = <String>{'.dart_tool', 'build', '.git'};

/// The `path:line` of every hand-written source under [repoRoot]'s scanned
/// roots that still names the bare `Field` descriptor class zorphy 5.0.0
/// removed. Generated `*.zorphy.dart` / `*.g.dart` parts are excluded (the
/// zorphy generator owns them).
List<String> findBareFieldOffenses(String repoRoot) {
  final pattern = RegExp(r'\bField<');
  final offenders = <String>[];
  for (final scanned in _scannedRoots) {
    final root = Directory('$repoRoot/$scanned');
    if (!root.existsSync()) continue;
    for (final entity in root.listSync(recursive: true)) {
      if (entity is! File) continue;
      final path = entity.path.replaceAll('\\', '/');
      if (!path.endsWith('.dart')) continue;
      if (path.endsWith('.zorphy.dart') || path.endsWith('.g.dart')) {
        continue;
      }
      // Component-based skip: only an exact directory component counts, so
      // `.../builder/...` is scanned while `.../build/...` is skipped.
      if (path.split('/').any((s) => _skippedDirs.contains(s))) continue;
      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (pattern.hasMatch(lines[i])) {
          offenders.add('$path:${i + 1}');
        }
      }
    }
  }
  return offenders;
}

void main() {
  test(
    'no hand-written source names the removed bare descriptor Field (#2682)',
    () {
      final repoRoot = Directory.current;
      expect(
        File('${repoRoot.path}/pubspec.yaml').existsSync(),
        isTrue,
        reason:
            'the scan walks the repo from its root; run the suite from '
            'the package root so the hand-written surfaces resolve',
      );
      final offenders = findBareFieldOffenses(repoRoot.path);
      expect(
        offenders,
        isEmpty,
        reason:
            'these hand-written sites still name the bare `Field` '
            'descriptor class zorphy 5.0.0 removed; migrate them to '
            '`ZorphyDescriptorField` (same const constructor surface):\n'
            '${offenders.join('\n')}',
      );
    },
  );

  test('a descriptor-field generic under lib/src/core/builder/ is reported, '
      'while a real build/ directory is skipped (#2682)', () {
    // Regression for the substring skip: `skippedDirs.any(path.contains)`
    // exempted the `builder` tree because `builder` contains `build`.
    // The skip must be component-based, so a probe under
    // lib/src/core/builder/ is reported and one under lib/build/ is not.
    final tmp = Directory.systemTemp.createTempSync('zorphy5_field_2682_');
    addTearDown(() {
      tmp.deleteSync(recursive: true);
    });

    void plant(String relative, String content) {
      final f = File('${tmp.path}/$relative');
      f.parent.createSync(recursive: true);
      f.writeAsStringSync(content);
    }

    // Built from parts so this test file's own source never contains a
    // literal the gate would self-match.
    final fieldGeneric = '${'Field'}<x> y;';
    plant('lib/src/core/builder/zz_probe.dart', fieldGeneric);
    plant('lib/build/zz_probe.dart', fieldGeneric);

    final offenders = findBareFieldOffenses(tmp.path);
    expect(
      offenders.any((o) => o.contains('lib/src/core/builder/zz_probe.dart')),
      isTrue,
      reason:
          'the gate skipped lib/src/core/builder/: a substring match on '
          '`build` exempts `builder`, so the #2682 migration surface is '
          'never scanned',
    );
    expect(
      offenders.any((o) => o.contains('lib/build/zz_probe.dart')),
      isFalse,
      reason:
          'a real build/ directory under a scanned root must still be skipped',
    );
  });
}
