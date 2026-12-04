/// The self-host byte-determinism verifier (ZCG-011 / issue #45).
///
/// [SelfHostVerifier] re-emits both Layer 3 packages into a private temp tree,
/// hashes every emitted file with SHA-256, and diffs those hashes against the
/// target `zuraffa` and `zuraffa_flutter` checkouts. Any missing file or manual
/// drift in an **emitted** path makes [VerifyResult.ok] false and names the
/// offending file, which is the signal `zfa self-host verify` turns into a
/// non-zero exit. A target that is **not a v8 Layer 3 checkout** (its pubspec
/// is not on the `8.x` line, e.g. a v7 tree) is refused up front with
/// [VerifyOutcome.notLayered] — diffing v8 output against a non-v8 tree can only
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

import 'package:zuraffa_codegen/src/self_host/package_manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_flutter_package_emitter.dart';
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

  /// The class of verdict (issue #129): [VerifyOutcome.notLayered] short-circuits
  /// before any diff when a target is not a v8 Layer 3 checkout.
  final VerifyOutcome outcome;

  /// The `<package>/<path>` of every missing or drifted file, sorted.
  final List<String> drifted;

  /// The human-readable reason for a [VerifyOutcome.notLayered] refusal.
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
      : outcome == VerifyOutcome.notLayered
      ? 'VerifyResult(notLayered: $message)'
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
  notLayered,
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
  /// When [strict] is true, files under a target package's `lib/` that the
  /// emitter never produced are also reported as drift (the "any manual edit /
  /// missing / **extra** file under `zuraffa/lib/` fails CI" contract). When
  /// false (the default), only emitted paths are checked.
  Future<VerifyResult> verify({
    required ZfaPackageManifest manifest,
    required String zuraffaDir,
    required String zuraffaFlutterDir,
    bool strict = false,
  }) async {
    // A target that is not a v8 Layer 3 checkout (e.g. a v7 tree) can only ever
    // produce permanent false drift against v8 output, so refuse before diffing
    // (issue #129). The target declares itself Layer 3 by a pubspec on the `8.x`
    // line — the version the emitter itself stamps.
    final notLayered =
        _nonLayeredTarget(zuraffaDir, 'zuraffa') ??
        _nonLayeredTarget(zuraffaFlutterDir, 'zuraffa_flutter');
    if (notLayered != null) {
      return VerifyResult(
        ok: false,
        outcome: VerifyOutcome.notLayered,
        drifted: const <String>[],
        message: notLayered,
      );
    }
    final emitted = _emit(manifest);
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
            if (entity is! File) continue;
            final relPath = p.relative(entity.path, from: libDir.path);
            // Placeholder files (e.g. `.gitkeep`, added by #589) are never
            // emitted but must not fail the gate on a clean checkout.
            if (p.basename(relPath).startsWith('.')) continue;
            final key = '$pkg/lib/$relPath';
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
  String? _nonLayeredTarget(String targetDir, String package) {
    final pubspec = File(p.join(targetDir, 'pubspec.yaml'));
    if (!pubspec.existsSync()) {
      return '$package target ($targetDir) is not a v8 Layer 3 checkout '
          '(no pubspec.yaml)';
    }
    String? version;
    for (final line in pubspec.readAsStringSync().split('\n')) {
      final trimmed = line.trim();
      if (trimmed.startsWith('version:')) {
        version = trimmed.substring('version:'.length).trim();
        break;
      }
    }
    final major = version?.split('.').first;
    if (major != '8') {
      return '$package target ($targetDir) is not a v8 Layer 3 checkout '
          '(version ${version ?? 'absent'})';
    }
    return null;
  }

  /// The `<package>/<path>` -> content map of both emitted packages.
  Map<String, String> _emit(ZfaPackageManifest manifest) {
    final emitted = <String, String>{};
    for (final op in ZuraffaPackageEmitter().emit(manifest)) {
      emitted['zuraffa/${op.path}'] = op.content!;
    }
    for (final op in ZuraffaFlutterPackageEmitter().emit(manifest)) {
      emitted['zuraffa_flutter/${op.path}'] = op.content!;
    }
    return emitted;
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
