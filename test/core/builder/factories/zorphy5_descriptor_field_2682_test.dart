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
/// `Field<` is the discriminating spelling: `package:code_builder`'s
/// library-field class is non-generic (`Field((f) => ...)`, `<Field>[...]`),
/// and `FieldViolation` never carries a generic argument, so only the
/// descriptor usages match.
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
      final pattern = RegExp(r'\bField<');
      const scannedRoots = <String>[
        'lib',
        'test',
        'bin',
        'example/lib',
        'example/bin',
      ];
      const skippedDirs = <String>{'.dart_tool', 'build', '.git'};
      final offenders = <String>[];
      for (final scanned in scannedRoots) {
        final root = Directory('${repoRoot.path}/$scanned');
        if (!root.existsSync()) continue;
        for (final entity in root.listSync(recursive: true)) {
          if (entity is! File) continue;
          final path = entity.path.replaceAll('\\', '/');
          if (!path.endsWith('.dart')) continue;
          if (path.endsWith('.zorphy.dart') || path.endsWith('.g.dart')) {
            continue;
          }
          if (skippedDirs.any(path.contains)) continue;
          final lines = entity.readAsLinesSync();
          for (var i = 0; i < lines.length; i++) {
            if (pattern.hasMatch(lines[i])) {
              offenders.add('$path:${i + 1}');
            }
          }
        }
      }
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
}
