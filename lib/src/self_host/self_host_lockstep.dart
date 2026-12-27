/// The strict half of `zfa self-host --all` (issue #555).
///
/// `zfa self-host emit` writes the two Layer 3 facades and `verify` proves each
/// file is byte-identical to a fresh emission. Neither looks **across** the two
/// packages: a `zuraffa_flutter` pubspec pinning an older `zuraffa`, a facade
/// version that lags the pinned `zuraffa_core`, or a `proof.v2` header naming a
/// kernel the manifest no longer is, all survive a byte-identical verify of
/// their own tree. [SelfHostLockstep] reads the emitted trees and reports those
/// disagreements, so `--all` is a lockstep check and not just two checks in a
/// row.
library;

import 'dart:io';

import 'package:path/path.dart' as p;

import 'package:zuraffa_codegen/src/cli/proof_header_skew.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';

/// One cross-package disagreement in an emitted Layer 3 tree.
final class LockstepFinding {
  /// Creates a finding.
  const LockstepFinding({
    required this.path,
    required this.problem,
    required this.fix,
  });

  /// The `<package>/<path>` the finding is about.
  final String path;

  /// What disagrees, with both values.
  final String problem;

  /// The concrete remediation.
  final String fix;

  @override
  bool operator ==(Object other) =>
      other is LockstepFinding &&
      other.path == path &&
      other.problem == problem &&
      other.fix == fix;

  @override
  // `hashAll` over one list, not `Object.hash(a, b, c)`: the gate mutates an
  // argument order, and a swapped hash is still a valid hash no test can kill.
  int get hashCode => Object.hashAll(<Object>[path, problem, fix]);

  @override
  String toString() => '$path: $problem --> fix: $fix';
}

/// The verdict of one lockstep pass.
final class LockstepReport {
  /// Creates a report.
  const LockstepReport(this.findings);

  /// Every disagreement found, in emission-check order.
  final List<LockstepFinding> findings;

  /// True when the two facades agree with each other and with the kernel pin.
  bool get ok => findings.isEmpty;

  /// The one-line verdict, listing every finding when not ok.
  String get summary {
    if (ok) return 'self-host lockstep: OK';
    return <String>[
      'self-host lockstep: ${findings.length} finding(s)',
      for (final finding in findings) '  $finding',
    ].join('\n');
  }
}

/// Checks the two emitted Layer 3 trees against each other and the pin.
final class SelfHostLockstep {
  /// Creates a lockstep check.
  const SelfHostLockstep();

  /// Reads [zuraffaDir] and [zuraffaFlutterDir] and reports every disagreement
  /// with [manifest]'s pinned `zuraffa_core` version.
  ///
  /// The checks are the three-layer version sync (`zuraffa_core` pin, the two
  /// facade versions, and each facade's `zuraffa_core` lower bound) plus the
  /// `zuraffa_flutter` umbrella-absence check (the facade must not depend on
  /// the umbrella) and the `proof.v2` provenance headers: every header found
  /// must name its own package, layer 3 and the pinned kernel.
  LockstepReport check({
    required Manifest manifest,
    required String zuraffaDir,
    required String zuraffaFlutterDir,
  }) {
    final findings = <LockstepFinding>[];
    final coreVersion = manifest.coreVersion;

    final zuraffaPubspec = _readFile(p.join(zuraffaDir, 'pubspec.yaml'));
    final flutterPubspec = _readFile(p.join(zuraffaFlutterDir, 'pubspec.yaml'));

    String? zuraffaVersion;
    if (zuraffaPubspec == null) {
      findings.add(_missingPubspec('zuraffa'));
    } else {
      zuraffaVersion = _field(zuraffaPubspec, 'version');
      if (zuraffaVersion != coreVersion) {
        findings.add(
          LockstepFinding(
            path: 'zuraffa/pubspec.yaml',
            problem:
                'version ${zuraffaVersion ?? '<none>'} does not match the '
                'pinned zuraffa_core $coreVersion',
            fix: 're-run `zfa self-host emit` against the pinned kernel',
          ),
        );
      }
      final core = _dependency(zuraffaPubspec, 'zuraffa_core');
      final lowerBound = core == null
          ? null
          : RegExp(r'>=\s*([^\s<]+)').firstMatch(core)?.group(1);
      if (lowerBound != coreVersion) {
        findings.add(
          LockstepFinding(
            path: 'zuraffa/pubspec.yaml',
            problem:
                'zuraffa_core lower bound ${lowerBound ?? '<none>'} does not '
                'match the pinned $coreVersion',
            fix: 're-run `zfa self-host emit` against the pinned kernel',
          ),
        );
      }
    }

    if (flutterPubspec == null) {
      findings.add(_missingPubspec('zuraffa_flutter'));
    } else {
      final flutterVersion = _field(flutterPubspec, 'version');
      if (flutterVersion != coreVersion) {
        findings.add(
          LockstepFinding(
            path: 'zuraffa_flutter/pubspec.yaml',
            problem:
                'version ${flutterVersion ?? '<none>'} does not match the '
                'pinned zuraffa_core $coreVersion',
            fix: 're-run `zfa self-host emit` against the pinned kernel',
          ),
        );
      }
      // The facade depends on zuraffa_core, never on the umbrella `zuraffa`:
      // the layer-2 DI and the zorphy re-export live in zuraffa_core's barrel
      // (zuraffa_core#562/#564), so the umbrella is not a runtime dependency
      // (issue #1959).
      if (_dependency(flutterPubspec, 'zuraffa') != null) {
        findings.add(
          LockstepFinding(
            path: 'zuraffa_flutter/pubspec.yaml',
            problem:
                'depends on the umbrella zuraffa; the facade must depend on '
                'zuraffa_core (issue #1959)',
            fix: 're-run `zfa self-host emit` against zuraffa_core',
          ),
        );
      }
      final core = _dependency(flutterPubspec, 'zuraffa_core');
      final lowerBound = core == null
          ? null
          : RegExp(r'>=\s*([^\s<]+)').firstMatch(core)?.group(1) ?? core;
      if (lowerBound != coreVersion) {
        findings.add(
          LockstepFinding(
            path: 'zuraffa_flutter/pubspec.yaml',
            problem:
                'zuraffa_core lower bound ${lowerBound ?? '<none>'} does not '
                'match the pinned $coreVersion',
            fix: 're-run `zfa self-host emit` against the pinned kernel',
          ),
        );
      }
    }

    findings.addAll(
      _headerFindings(
        dir: zuraffaDir,
        package: 'zuraffa',
        coreVersion: coreVersion,
      ),
    );
    findings.addAll(
      _headerFindings(
        dir: zuraffaFlutterDir,
        package: 'zuraffa_flutter',
        coreVersion: coreVersion,
      ),
    );

    return LockstepReport(List<LockstepFinding>.unmodifiable(findings));
  }

  /// A missing Layer 3 pubspec: the tree was never emitted.
  LockstepFinding _missingPubspec(String package) => LockstepFinding(
    path: '$package/pubspec.yaml',
    problem: 'missing',
    fix: 'run `zfa self-host emit` to generate the package',
  );

  /// Every `proof.v2` header under [dir]'s `lib/` that claims to be a facade
  /// header must name [package], layer 3 and `zuraffa_core@[coreVersion]`.
  ///
  /// A source with no header is not reported here: presence is the byte-exact
  /// verify's contract (an emitted file is compared whole), while this check
  /// owns the *skew* a byte-identical tree can still carry. A header naming a
  /// non-facade package (the durable-storage runtime templates ship
  /// `package:host | layer:runtime`) is a different layer's artifact and is
  /// skipped: it is not a claim about the facade.
  Iterable<LockstepFinding> _headerFindings({
    required String dir,
    required String package,
    required String coreVersion,
  }) sync* {
    final lib = Directory(p.join(dir, 'lib'));
    if (!lib.existsSync()) return;
    final files =
        lib
            .listSync(recursive: true, followLinks: false)
            .whereType<File>()
            .map((file) => file.path)
            .where((path) => path.endsWith('.dart'))
            .toList()
          ..sort();
    for (final path in files) {
      final source = _readFile(path);
      if (source == null) continue;
      final lines = source.split('\n');
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (!line.startsWith(proofHeaderMarker)) continue;
        final declared = RegExp(r'package:(\S+) ').firstMatch(line)?.group(1);
        if (declared != 'zuraffa' && declared != 'zuraffa_flutter') continue;
        final rel = '${p.join(package, p.relative(path, from: dir))}:${i + 1}';
        if (declared != package) {
          yield LockstepFinding(
            path: rel,
            problem: 'proof.v2 header names another package: $line',
            fix: 're-emit: the header is written by the package emitter',
          );
        }
        if (!line.contains('layer:3 ')) {
          yield LockstepFinding(
            path: rel,
            problem: 'proof.v2 header is not layer 3: $line',
            fix: 're-emit from the Layer 3 self-host emitter',
          );
        }
        if (!line.contains('$proofSourceMarker$coreVersion')) {
          yield LockstepFinding(
            path: rel,
            problem:
                'proof.v2 header names another kernel than the pinned '
                'zuraffa_core $coreVersion: $line',
            fix: '`dart pub upgrade zuraffa_core`, then `zfa self-host emit`',
          );
        }
      }
    }
  }

  /// Reads [path], or `null` when it does not exist.
  String? _readFile(String path) {
    final file = File(path);
    if (!file.existsSync()) return null;
    return file.readAsStringSync();
  }

  /// The top-level [key] value of a simple pubspec [source], e.g. `version`.
  String? _field(String source, String key) {
    for (final line in source.split('\n')) {
      if (line.startsWith('$key:')) {
        final value = line.substring(key.length + 1).trim();
        return value.isEmpty ? null : value;
      }
    }
    return null;
  }

  /// The dependency [name] declared in a simple pubspec [source], as written
  /// (a constraint, a quoted range or an exact pin).
  String? _dependency(String source, String name) {
    for (final line in source.split('\n')) {
      final trimmed = line.trimRight();
      if (trimmed.startsWith('  $name:')) {
        final value = trimmed.substring(name.length + 3).trim();
        return value.isEmpty ? null : value;
      }
    }
    return null;
  }
}
