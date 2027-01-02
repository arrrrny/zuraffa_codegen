import 'dart:io';

import 'package:pub_semver/pub_semver.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import '../support/package_versions.dart';

/// Gate for the `zuraffa` facade lock (issue #408).
///
/// `zuraffa`, `zuraffa_core` and this generator publish on one lockstep
/// `8.0.0-dev.N` line, so a lock where the facade trails the kernel is drift,
/// not a choice: the compiles-clean gates (AGENTS.md rule 4) would then analyze
/// emitted output against a facade three releases behind the kernel it emits
/// for. This gate reads the committed `pubspec.yaml` / `pubspec.lock` and fails
/// when the two locked lines disagree.
///
/// A deliberate hold is the one exception, and it must be explicit: an entry in
/// [_heldFacadeVersions], justified by a comment on the dependency in
/// `pubspec.yaml`. An entry that no longer matches the lock is a ghost and
/// fails, so the allowlist cannot quietly outlive its hold.
void main() {
  final pubspec = loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;
  final lock =
      (loadYaml(File('pubspec.lock').readAsStringSync()) as YamlMap)['packages']
          as YamlMap;

  String locked(String package) =>
      ((lock[package] as YamlMap)['version'] as String);

  String declared(String section, String package) =>
      ((pubspec[section] as YamlMap)[package] as String);

  test('the locked zuraffa resolves on the same 8.0.0-dev.N line as '
      'zuraffa_core', () {
    final facade = locked('zuraffa');
    final kernel = locked('zuraffa_core');
    final held = _heldFacadeVersions['zuraffa'];
    if (held != facade) {
      expect(
        _devLine(facade),
        _devLine(kernel),
        reason:
            'zuraffa ($facade) and zuraffa_core ($kernel) publish in lockstep '
            'on the 8.0.0-dev.N line, so a gap between the locks is drift. '
            'Move the lock with `dart pub upgrade zuraffa`, or record a '
            'deliberate hold in _heldFacadeVersions with a pubspec.yaml '
            'comment explaining it.',
      );
    }
  });

  test('an allowlisted hold is a real hold, not a stale entry', () {
    for (final entry in _heldFacadeVersions.entries) {
      expect(
        locked(entry.key),
        entry.value,
        reason:
            '${entry.key} is allowlisted at ${entry.value} but the lock pins '
            '${locked(entry.key)}: remove the stale allowlist entry (and its '
            'pubspec.yaml comment) or re-pin the hold.',
      );
    }
  });

  test('the declared zuraffa_core floor tracks the locked kernel line', () {
    final constraint = VersionConstraint.parse(
      declared('dependencies', 'zuraffa_core'),
    );
    expect(constraint is VersionRange, isTrue);
    final floor = (constraint as VersionRange).min;
    expect(floor, isNotNull, reason: 'the kernel constraint needs a floor');
    expect(
      _devLine(floor.toString()),
      _devLine(locked('zuraffa_core')),
      reason:
          'pubspec.yaml declares zuraffa_core $constraint but the lock pins '
          '${locked('zuraffa_core')}: the declared floor must track the '
          'published line the lock resolves.',
    );
    expect(
      constraint.allows(Version.parse(locked('zuraffa_core'))),
      isTrue,
      reason: 'the committed zuraffa_core lock must satisfy its own floor',
    );
  });

  test('the declared zuraffa constraint admits the locked facade', () {
    final constraint = VersionConstraint.parse(
      declared('dev_dependencies', 'zuraffa'),
    );
    expect(
      constraint.allows(Version.parse(locked('zuraffa'))),
      isTrue,
      reason:
          'the committed zuraffa lock (${locked('zuraffa')}) must satisfy the '
          'declared dev-dependency constraint ($constraint)',
    );
  });
}

/// Deliberate holds, keyed by package and valued by the exact held version.
///
/// An entry is only legitimate when the dependency in `pubspec.yaml` carries a
/// comment saying why the hold exists; this list is the reviewed record the
/// test can read. An empty list would mean no hold is sanctioned; this repo
/// holds the facade, so the list is not empty.
///
// The single hold is the #2682 facade hold: `zuraffa` stays at .72 until
// zuraffa publishes a zorphy-5 release on the 5.0.0 descriptor line.
const _heldFacadeVersions = <String, String>{
  // Issue #2682: the kernel moved to the zorphy-5 line (zuraffa_core
  // 8.0.0-dev.76) while the facade train has not published a zorphy-5
  // release yet — the facade stays locked at .72 until zuraffa publishes
  // on the 5.0.0 descriptor line. Justified by the pubspec.yaml comment on
  // the `zuraffa` dependency.
  'zuraffa': '8.0.0-dev.72',
};

final _devLinePattern = RegExp(
  '^${RegExp.escape(packageVersionLine)}'
  r'-dev\.(\d+)$',
);

/// The `N` of a `<package line>.dev.N` version, asserting the version is on
/// the line this package publishes on (AGENTS.md version policy).
int _devLine(String version) {
  final match = _devLinePattern.firstMatch(version);
  expect(
    match,
    isNotNull,
    reason:
        '$version is not on the 8.0.0-dev.N line this package publishes on '
        '(AGENTS.md version policy)',
  );
  return int.parse(match!.group(1)!);
}
