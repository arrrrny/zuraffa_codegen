/// Up-front `mutation_gate` (ZCG-001 / issue #35).
///
/// One fail-closed capability: **TDD file-pairing** — every hand-written source
/// under a configured `lib/**` tree (top-level `lib/*.dart` and `lib/src/**`)
/// has a paired `test/**_test.dart` mirror. Generated parts and `part of` files
/// are not pairing units, and pure export barrels are excluded by an explicit
/// allowlist. `tool/mutation_gate.dart` is the CLI over it.
///
/// The sweep itself is not here. This repo used to carry its own textual mutant
/// runner (apply a mutation, run the suite, count survivors) — a third engine
/// beside `zorphy`'s and `zuraffa_core`'s, with its own scope resolver and its
/// own report model. It is deleted: `zuraffa_mutation_gate` +
/// `mutation_test` supply the engine, the scope resolver and the xunit grading
/// for all three repos, and `scripts/mutation_gate.sh` is this repo's adapter
/// over them.
///
/// The module is pure-Dart and emits no code, so it holds no `StringBuffer`:
/// the no_string_buffer conformance gate scans all of `lib/`.
library;

import 'dart:io';

import 'package:path/path.dart' as p;

/// The three suffixes the builders emit in place (`build_to: source`).
final RegExp _generatedPart = RegExp(r'\.(g|zfa|zorphy)\.dart$');

/// Rewrites [path] to forward slashes.
///
/// A pairing report is checked in and diffed, so a Windows walk and a POSIX
/// walk have to produce the same string. Kept as its own seam because the
/// separator only differs on one platform: asserted directly, it is gradeable
/// everywhere; inlined into a walk, the POSIX run cannot tell it apart from a
/// cosmic-ray edit.
String normalizeSeparators(String path) => path.replaceAll('\\', '/');

/// Whether [path] is a generated part rather than hand-written source.
///
/// A generated part is neither mutated nor paired: `*.zorphy.dart` is emitted
/// by the zorphy builder and pinned by its own generated
/// `test/contracts/**` suite, and `*.g.dart` / `*.zfa.dart` are emitted output —
/// mutating them would grade the generator through a file nobody edits, and
/// pairing them would demand a hand-written test for a generated file.
bool isGeneratedPart(String path) => _generatedPart.hasMatch(path);

/// The required test path for a source, or `null` when it is not a pairing
/// unit: a generated part ([isGeneratedPart]), a non-`lib/` path, a
/// `lib/<subdir>/` other than `lib/src/`, or a non-Dart file.
///
/// `lib/src/a/b.dart` -> `test/a/b_test.dart` and the top-level
/// `lib/foo.dart` -> `test/foo_test.dart` (issue #2047 — top-level libraries
/// used to be silently skipped). A pure export barrel is excluded from
/// `findUnpairedSources` by its explicit allowlist, not by a null here.
String? pairedTestPath(String sourcePath) {
  final norm = normalizeSeparators(sourcePath);
  if (isGeneratedPart(norm)) return null;
  if (!norm.startsWith('lib/')) return null;
  final afterLib = norm.substring('lib/'.length);
  final String rel;
  if (afterLib.startsWith('src/')) {
    // lib/src/<stem>.dart -> test/<stem>_test.dart (the lib/src/ prefix drops).
    rel = afterLib.substring('src/'.length);
  } else if (!afterLib.contains('/')) {
    // Top-level lib/<file>.dart -> test/<file>_test.dart (#2047).
    rel = afterLib;
  } else {
    // Any other lib/<subdir>/ that is not lib/src/ is not a pairing unit.
    return null;
  }
  if (!rel.endsWith('.dart')) return null;
  final stem = rel.substring(0, rel.length - '.dart'.length);
  return 'test/${stem}_test.dart';
}

/// The `part of` directive: a part file is not a standalone library, so it is
/// not its own pairing unit — the test of the library it belongs to covers it.
final RegExp _partOfDirective = RegExp(r'^part\s+of\b');

/// Whether [absolutePath] is a `part` of another library rather than a
/// standalone library. The first non-comment line of a part file is its
/// `part of` directive; a library never has one (issue #2047 — the five
/// `tdd_verify_*.dart` parts of `tdd_verify.dart` must not each demand a
/// separate test).
bool _isPartFile(String absolutePath) {
  final handle = File(absolutePath).openSync();
  String head = '';
  try {
    // Read only the header (bounded): a part directive is the first
    // meaningful line, well within the first chunk of any source file.
    head = String.fromCharCodes(handle.readSync(4096));
  } finally {
    handle.closeSync();
  }
  for (final raw in head.split('\n').take(30)) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('//')) continue;
    return _partOfDirective.hasMatch(line);
  }
  return false;
}

/// The sources under [sourceDirs] (relative to [repoRoot]) that have no paired
/// test, sorted for a deterministic report.
///
/// An entry may be a directory (walked recursively) or a single file — the
/// latter is how a shard manifest declares its own slice, so a sharded run
/// pairs exactly the files it mutates.
///
/// [allowlist] names repo-relative sources to skip explicitly (a pure export
/// barrel, say); the exclusion is documented and passed by the caller, never
/// implicit. Generated parts and `part of` files are not pairing units and are
/// skipped without needing an entry. Top-level `lib/*.dart` sources are held to
/// pairing like `lib/src/**` (issue #2047).
List<String> findUnpairedSources(
  String repoRoot,
  List<String> sourceDirs, {
  Set<String> allowlist = const <String>{},
}) {
  final allowed = allowlist.map(normalizeSeparators).toSet();
  final unpaired = <String>[];
  for (final entry in sourceDirs) {
    final type = FileSystemEntity.typeSync(p.join(repoRoot, entry));
    if (type == FileSystemEntityType.directory) {
      final root = Directory(p.join(repoRoot, entry));
      for (final entity in root.listSync(recursive: true)) {
        if (entity is! File) continue;
        final rel = normalizeSeparators(
          p.relative(entity.path, from: repoRoot),
        );
        if (allowed.contains(rel)) continue;
        if (_isPartFile(entity.path)) continue;
        final test = pairedTestPath(rel);
        if (test == null) continue;
        if (!File(p.join(repoRoot, test)).existsSync()) unpaired.add(rel);
      }
      continue;
    }
    if (type != FileSystemEntityType.file) continue;
    final rel = normalizeSeparators(entry);
    if (allowed.contains(rel)) continue;
    if (_isPartFile(p.join(repoRoot, rel))) continue;
    final test = pairedTestPath(rel);
    if (test == null) continue;
    if (!File(p.join(repoRoot, test)).existsSync()) unpaired.add(rel);
  }
  unpaired.sort();
  return unpaired;
}
