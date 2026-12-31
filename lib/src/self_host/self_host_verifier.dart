/// The self-host byte-determinism verifier (ZCG-011 / issue #45).
///
/// [SelfHostVerifier] re-emits both Layer 3 packages into a private temp tree,
/// hashes every emitted file with SHA-256, and diffs those hashes against the
/// target `zuraffa` and `zuraffa_flutter` checkouts. Any missing file or manual
/// drift in an **emitted** path makes [VerifyResult.ok] false and names the
/// offending file, which is the signal `zfa self-host verify` turns into a
/// non-zero exit. A target that is **not a v8 Layer 3 checkout** (its pubspec
/// is not on the `8.x` line, e.g. a v7 tree) is refused up front with
/// [VerifyOutcome.notV8Target] — diffing v8 output against a non-v8 tree can only
/// ever be permanent false drift (issue #129). By default the check covers
/// emitted paths only: a file hand-added to a target checkout that the emitter
/// never produces is not flagged. Passing `strict: true` (the
/// `zfa self-host verify --strict` gate) additionally flags any **extra** file
/// under a target `lib/` the emitter never produced, so "any manual edit /
/// missing / extra file under `zuraffa/lib/` fails CI" holds. Hashing is over
/// raw bytes, so the gate is byte-exact and never normalizes whitespace.
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:pub_semver/pub_semver.dart';
import 'package:yaml/yaml.dart';

import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/self_host_axes.dart';
import 'package:zuraffa_codegen/src/skew/pubspec_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_flutter_package_emitter.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_flutter_testing.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

/// The verdict of one verification pass.
class VerifyResult {
  /// Creates a verdict.
  const VerifyResult({
    required this.ok,
    required this.outcome,
    required this.drifted,
    this.message,
  });

  /// True when every emitted file matches its target byte-for-byte.
  final bool ok;

  /// The class of verdict (issue #129): [VerifyOutcome.notV8Target] short-circuits
  /// before any diff when a target is not a v8 Layer 3 checkout.
  final VerifyOutcome outcome;

  /// The `<package>/<path>` of every missing or drifted file, sorted.
  final List<String> drifted;

  /// The human-readable reason for a [VerifyOutcome.notV8Target] refusal.
  final String? message;

  @override
  bool operator ==(Object other) =>
      other is VerifyResult &&
      other.ok == ok &&
      other.outcome == outcome &&
      other.message == message &&
      _eq(other.drifted, drifted);

  @override
  int get hashCode =>
      Object.hash(ok, outcome, message, Object.hashAll(drifted));

  @override
  String toString() => ok
      ? 'VerifyResult(ok)'
      : outcome == VerifyOutcome.notV8Target
      ? 'VerifyResult(notV8Target: $message)'
      : 'VerifyResult(drifted: ${drifted.join(', ')})';
}

/// The class of verdict a [SelfHostVerifier] run produced.
enum VerifyOutcome {
  /// Every emitted file matches its target byte-for-byte.
  ok,

  /// A target file is missing or drifted from the emission.
  drift,

  /// A target is not a v8 Layer 3 checkout (its pubspec is not on the `8.x`
  /// line), so a diff could only ever be permanent false drift — the verifier
  /// refuses before diffing (issue #129).
  notV8Target,
}

/// Re-emits and diffs the Layer 3 packages.
final class SelfHostVerifier {
  /// Creates a verifier.
  const SelfHostVerifier();

  /// Re-emits [manifest] and diffs it against the two target checkouts.
  ///
  /// The emission is written into a private temp tree first (so the real file
  /// write path is exercised), then each file's SHA-256 is compared to the
  /// target's. The temp tree is always removed.
  ///
  /// [axes] is the selection graded: only the files those axes emit are
  /// expected, and only they are byte-compared (issue #201). A file an
  /// unselected axis owns is neither expected nor drift, so a per-axis pin move
  /// verifies the axis it moved instead of the whole facade. The default is
  /// every axis, which keeps the whole-tree contract unchanged.
  ///
  /// When [strict] is true, files under a target package's `lib/` that the
  /// emitter never produced are also reported as drift (the "any manual edit /
  /// missing / **extra** file under `zuraffa/lib/` fails CI" contract), except
  /// for the paths an unselected axis owns. When false (the default), only
  /// emitted paths are checked.
  Future<VerifyResult> verify({
    required Manifest manifest,
    required String zuraffaDir,
    required String zuraffaFlutterDir,
    bool strict = false,
    Set<SelfHostAxis> axes = SelfHostAxis.all,
    List<PersistenceMechanism> persistenceMechanisms =
        PersistenceMechanism.values,
  }) async {
    // A target that is not a v8 Layer 3 checkout (e.g. a v7 tree) can only ever
    // produce permanent false drift against v8 output, so refuse before diffing
    // (issue #129). The target declares itself Layer 3 by a pubspec on the `8.x`
    // line — the version the emitter itself stamps.
    final notV8Target =
        _nonV8Target(zuraffaDir, 'zuraffa') ??
        _nonV8Target(zuraffaFlutterDir, 'zuraffa_flutter');
    if (notV8Target != null) {
      return VerifyResult(
        ok: false,
        outcome: VerifyOutcome.notV8Target,
        drifted: const <String>[],
        message: notV8Target,
      );
    }
    final emitted = _emit(manifest, axes, persistenceMechanisms);
    final temp = await Directory.systemTemp.createTemp('zcg_selfhost_verify_');
    try {
      for (final entry in emitted.entries) {
        final file = File(p.join(temp.path, entry.key));
        await file.parent.create(recursive: true);
        await file.writeAsBytes(utf8.encode(entry.value));
      }
      final drifted = <String>[];
      for (final entry in emitted.entries) {
        final pkg = entry.key.split('/').first;
        final relPath = entry.key.substring(pkg.length + 1);
        final targetDir = pkg == 'zuraffa' ? zuraffaDir : zuraffaFlutterDir;
        final targetFile = File(p.join(targetDir, relPath));
        final expected = _sha256(utf8.encode(entry.value));
        if (!targetFile.existsSync()) {
          drifted.add(entry.key);
          continue;
        }
        final actual = _sha256(await targetFile.readAsBytes());
        if (actual != expected) drifted.add(entry.key);
      }
      if (strict) {
        final emittedPaths = emitted.keys.toSet();
        final unselectedPaths = _unselectedPaths(
          manifest,
          axes,
          persistenceMechanisms,
        );
        for (final pkg in const ['zuraffa', 'zuraffa_flutter']) {
          final targetDir = pkg == 'zuraffa' ? zuraffaDir : zuraffaFlutterDir;
          final libDir = Directory(p.join(targetDir, 'lib'));
          if (!libDir.existsSync()) continue;
          // `followLinks: false` keeps the strict gate deterministic: a symlink
          // under `lib/` pointing outside the tree is reported by its own path
          // rather than being stat-ed as its target (which could be silently
          // skipped if it happens to resolve to an emitted path).
          await for (final entity in libDir.list(
            recursive: true,
            followLinks: false,
          )) {
            if (entity is Link) {
              // Issue #2189: a symlink under lib/ is not an emitted file (the
              // emitter never writes links), so the strict gate reports it by
              // its own path instead of silently skipping it as a non-File.
              // `followLinks: false` keeps the gate deterministic: the link is
              // judged at its own path, never stat-ed as its target.
              final linkRel = p
                  .relative(entity.path, from: libDir.path)
                  .replaceAll(r'\', '/');
              // Placeholder symlinks (e.g. a `.gitkeep` link) are never emitted
              // but must not fail the gate on a clean checkout.
              if (p.basename(linkRel).startsWith('.')) continue;
              final linkKey = '$pkg/lib/$linkRel';
              // A link of an axis outside the stated selection is neither
              // expected nor drift (issue #201).
              if (unselectedPaths.contains(linkKey)) continue;
              drifted.add(linkKey);
              continue;
            }
            if (entity is! File) continue;
            final relPath = p
                .relative(entity.path, from: libDir.path)
                .replaceAll(r'\', '/');
            // Placeholder files (e.g. `.gitkeep`, added by #589) are never
            // emitted but must not fail the gate on a clean checkout.
            if (p.basename(relPath).startsWith('.')) continue;
            final key = '$pkg/lib/$relPath';
            // A file of an axis outside the stated selection is neither
            // expected nor drift (issue #201).
            if (unselectedPaths.contains(key)) continue;
            // Issue #1998: a `*.zorphy.dart` is a ZORPHY build output, not
            // emitter source — the emitter owns the archetype spec that
            // generates it, and `zfa self-host emit` runs the build in the
            // target so the generated part is present and compiles. Its content
            // is deterministic from the spec (repo rule 3) and is validated by
            // the emit build, the compile gate and the archetype integration
            // test, so the strict source diff must not flag the generated
            // sibling as an extra file.
            if (p.basename(relPath).endsWith('.zorphy.dart')) continue;
            if (!emittedPaths.contains(key)) drifted.add(key);
          }
        }
      }
      drifted.sort();
      return VerifyResult(
        ok: drifted.isEmpty,
        outcome: drifted.isEmpty ? VerifyOutcome.ok : VerifyOutcome.drift,
        drifted: drifted,
      );
    } finally {
      if (temp.existsSync()) await temp.delete(recursive: true);
    }
  }

  /// Returns a refusal message when [targetDir] is not a v8 Layer 3 checkout,
  /// or `null` when it declares itself on the `8.x` line.
  ///
  /// The marker is the target's own `pubspec.yaml` `version:` — the emitter
  /// stamps it with the manifest's `coreVersion` (`8.0.0-dev.N`), so a v7 tree
  /// (`7.x`) is rejected here instead of producing permanent false drift.
  String? _nonV8Target(String targetDir, String package) {
    final pubspec = File(p.join(targetDir, 'pubspec.yaml'));
    if (!pubspec.existsSync()) {
      return '$package target ($targetDir) is not a v8 Layer 3 checkout '
          '(no pubspec.yaml)';
    }
    // Issue #2058: read the version through [ZfaPubspec] (YAML, top-level
    // `version`), never a line scan — a quoted `version: "8.0.0-dev.70"` or a
    // nested `version:` key misparses in a line scanner. Fail closed on a
    // pubspec that does not parse or does not carry a valid semver.
    Version? version;
    try {
      version = ZfaPubspec.load(targetDir).version;
    } on YamlException catch (e) {
      return '$package target ($targetDir) is not a v8 Layer 3 checkout '
          '(invalid pubspec.yaml: ${e.message})';
    } on FormatException catch (e) {
      return '$package target ($targetDir) is not a v8 Layer 3 checkout '
          '(version ${e.message})';
    }
    if (version?.major != 8) {
      return '$package target ($targetDir) is not a v8 Layer 3 checkout '
          '(version ${version ?? 'absent'})';
    }
    return null;
  }

  /// The `<package>/<path>` -> content map of both emitted packages.
  Map<String, String> _emit(
    Manifest manifest,
    Set<SelfHostAxis> axes,
    List<PersistenceMechanism> persistenceMechanisms,
  ) {
    final emitted = <String, String>{};
    for (final op in ZuraffaPackageEmitter().emit(
      manifest,
      axes: axes,
      persistenceMechanisms: persistenceMechanisms,
    )) {
      emitted['zuraffa/${op.path}'] = op.content!;
    }
    for (final op in ZuraffaFlutterPackageEmitter().emit(manifest)) {
      emitted['zuraffa_flutter/${op.path}'] = op.content!;
    }
    // Issue 2079: the E2E drivers live in the dev-only companion package,
    // emitted beside the facade under zuraffa_flutter_testing/.
    for (final op in const ZuraffaFlutterTestingEmitter().emitCompanionPackage(
      manifest,
    )) {
      emitted['zuraffa_flutter/zuraffa_flutter_testing/${op.path}'] =
          op.content!;
    }
    return emitted;
  }

  /// The `zuraffa/<path>` keys the axes **outside** [axes] own.
  ///
  /// Strict mode grades the stated selection only (issue #201), so a capability
  /// selection must tolerate the persistence file a previous pin left on disk.
  /// The set is derived by emitting the complement rather than by naming paths,
  /// so it cannot drift from the factories themselves. The complement also
  /// emits the two selections' shared derived files (the barrel, the pubspec
  /// and the smoke test), which are keys of the graded emission too and are
  /// therefore still byte-compared.
  Set<String> _unselectedPaths(
    Manifest manifest,
    Set<SelfHostAxis> axes,
    List<PersistenceMechanism> persistenceMechanisms,
  ) {
    final unselected = <SelfHostAxis>{
      for (final axis in SelfHostAxis.ordered)
        if (!axes.contains(axis)) axis,
    };
    final paths = <String>{
      if (unselected.isNotEmpty)
        for (final op in ZuraffaPackageEmitter().emit(
          manifest,
          axes: unselected,
        ))
          'zuraffa/${op.path}',
    };
    // A persistence backend outside the selection owns its store adapter and
    // (for sqlite / file_wal) its durable storage file, exactly like an axis
    // outside the selection. Diffing the all-backend emission against the
    // selected one under the SAME axes names those paths without a second
    // hand-maintained list (zuraffa_codegen#619).
    final selectedSet = persistenceMechanisms.toSet();
    if (selectedSet.length != PersistenceMechanism.values.length) {
      final selectedPaths = <String>{
        for (final op in ZuraffaPackageEmitter().emit(
          manifest,
          axes: axes,
          persistenceMechanisms: persistenceMechanisms,
        ))
          'zuraffa/${op.path}',
      };
      for (final op in ZuraffaPackageEmitter().emit(manifest, axes: axes)) {
        final key = 'zuraffa/${op.path}';
        if (!selectedPaths.contains(key)) paths.add(key);
      }
    }
    return paths;
  }

  /// The lowercase hex SHA-256 of [bytes].
  String _sha256(List<int> bytes) => sha256.convert(bytes).toString();
}

/// Whether two lists are element-wise equal.
bool _eq<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
