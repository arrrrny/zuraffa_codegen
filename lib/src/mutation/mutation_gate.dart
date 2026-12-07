/// Up-front `mutation_gate` (ZCG-001 / issue #35).
///
/// Two fail-closed capabilities the v8 epic's acceptance criteria name:
///
///   1. **TDD file-pairing** — every hand-written source under a configured
///      `lib/src/**` tree has a paired `test/**_test.dart` mirror.
///   2. **A bounded, deterministic mutation runner** — driven by
///      `mutation-scope.xml`, it applies one textual mutation at a time to the
///      configured target files, runs the configured test command, and counts a
///      mutant as *survived* when the suite still passes. `--strict` succeeds
///      only at `survivedCount == 0`.
///
/// The module is pure-Dart and emits no code, so it holds no `StringBuffer`:
/// the no_string_buffer conformance gate scans all of `lib/`.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'mutation_gate.zorphy.dart';


/// The three suffixes the builders emit in place (`build_to: source`).
final RegExp _generatedPart = RegExp(r'\.(g|zfa|zorphy)\.dart$');

/// Whether [path] is a generated part rather than hand-written source.
///
/// A generated part is neither mutated nor paired: `*.zorphy.dart` is emitted
/// by the zorphy builder and pinned by its own generated
/// `test/contracts/**` suite, and `*.g.dart` / `*.zfa.dart` are emitted output —
/// mutating them would grade the generator through a file nobody edits, and
/// pairing them would demand a hand-written test for a generated file.
bool isGeneratedPart(String path) => _generatedPart.hasMatch(path);

/// The required test path for a `lib/src` source, or `null` when the source is
/// not under `lib/src/` (only `lib/src/**` is held to pairing) or is a
/// generated part ([isGeneratedPart]).
///
/// `lib/src/a/b.dart` -> `test/a/b_test.dart`.
String? pairedTestPath(String sourcePath) {
  final norm = sourcePath.replaceAll('\\', '/');
  const prefix = 'lib/src/';
  if (!norm.startsWith(prefix)) return null;
  final rest = norm.substring(prefix.length);
  if (!rest.endsWith('.dart')) return null;
  if (isGeneratedPart(norm)) return null;
  final stem = rest.substring(0, rest.length - '.dart'.length);
  return 'test/${stem}_test.dart';
}

/// The sources under [sourceDirs] (relative to [repoRoot]) that have no paired
/// test, sorted for a deterministic report.
///
/// An entry may be a directory (walked recursively) or a single file — the
/// latter is how a shard manifest declares its own slice, so a sharded run
/// pairs exactly the files it mutates.
List<String> findUnpairedSources(String repoRoot, List<String> sourceDirs) {
  final unpaired = <String>[];
  for (final entry in sourceDirs) {
    final type = FileSystemEntity.typeSync(p.join(repoRoot, entry));
    if (type == FileSystemEntityType.directory) {
      final root = Directory(p.join(repoRoot, entry));
      for (final entity in root.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final rel = p
            .relative(entity.path, from: repoRoot)
            .replaceAll('\\', '/');
        final test = pairedTestPath(rel);
        if (test == null) continue;
        if (!File(p.join(repoRoot, test)).existsSync()) unpaired.add(rel);
      }
      continue;
    }
    if (type != FileSystemEntityType.file) continue;
    final rel = entry.replaceAll('\\', '/');
    final test = pairedTestPath(rel);
    if (test == null) continue;
    if (!File(p.join(repoRoot, test)).existsSync()) unpaired.add(rel);
  }
  unpaired.sort();
  return unpaired;
}
