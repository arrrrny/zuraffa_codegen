/// The Day-1 CI health check behind `zfa doctor` (zuraffa_codegen#760).
///
/// It reads a tree and answers three questions the scaffold guarantees:
///
/// - every GitHub Actions workflow references its actions by full commit SHA
///   and declares a least-privilege `permissions:` block;
/// - the `zuraffa_ci` caller (`.github/workflows/ci.yml`), the local gate
///   (`scripts/local_ci.sh`) and the hooksman hook sources are present;
/// - the mutation caller (`.github/workflows/mutation.yml`) runs the shared
///   mutation gate, and the pubspec declares `zuraffa_ci` /
///   `zuraffa_mutation_gate`.
///
/// It is a pure function of the tree: no network, no subprocess, no clock.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// One CI health diagnostic: where it was found and what is wrong.
class CiHealthFinding {
  const CiHealthFinding(this.path, this.message);

  /// The path the finding is about, relative to the checked root.
  final String path;

  /// The diagnostic, including the remediation where it is short.
  final String message;

  @override
  String toString() => '$path: $message';
}

/// Checks one tree for the Day-1 CI wiring.
class CiHealth {
  const CiHealth({required this.root});

  /// The directory to read.
  final String root;

  /// The one-line fix hint printed with the findings.
  static String fixLine() =>
      '--> fix: re-run the scaffold (`zfa init`, `zfa app`, `zfa plugin ci`) '
      'or `zci init --profile <profile>`, then commit the wiring';

  /// Every finding, in deterministic path order.
  List<CiHealthFinding> findings() {
    final findings = <CiHealthFinding>[];

    final workflows = Directory(p.join(root, '.github', 'workflows'));
    if (!workflows.existsSync()) {
      findings.add(
        const CiHealthFinding(
          '.github/workflows',
          'no GitHub workflows: Day-1 CI is not wired',
        ),
      );
    } else {
      final files =
          workflows
              .listSync()
              .whereType<File>()
              .where(
                (file) =>
                    file.path.endsWith('.yml') || file.path.endsWith('.yaml'),
              )
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path));
      for (final file in files) {
        final relative = p
            .relative(file.path, from: root)
            .replaceAll('\\', '/');
        findings.addAll(_auditWorkflow(relative, file.readAsStringSync()));
      }
    }

    final ci = _read('.github/workflows/ci.yml');
    if (ci == null) {
      findings.add(
        const CiHealthFinding(
          '.github/workflows/ci.yml',
          'missing: no zuraffa_ci caller',
        ),
      );
    } else if (!ci.contains('arrrrny/zuraffa_ci/.github/workflows/')) {
      findings.add(
        const CiHealthFinding(
          '.github/workflows/ci.yml',
          'does not call a zuraffa_ci reusable workflow',
        ),
      );
    }

    final mutation = _read('.github/workflows/mutation.yml');
    if (mutation == null) {
      findings.add(
        const CiHealthFinding(
          '.github/workflows/mutation.yml',
          'missing: no mutation caller',
        ),
      );
    } else if (!mutation.contains(
      'arrrrny/zuraffa_mutation_gate/.github/workflows/reusable-mutation.yml',
    )) {
      findings.add(
        const CiHealthFinding(
          '.github/workflows/mutation.yml',
          'does not call the reusable mutation gate',
        ),
      );
    } else if (!mutation.contains('mode: diff')) {
      findings.add(
        const CiHealthFinding(
          '.github/workflows/mutation.yml',
          'does not run the gate in diff mode',
        ),
      );
    }

    if (!_exists('scripts/local_ci.sh')) {
      findings.add(
        const CiHealthFinding('scripts/local_ci.sh', 'missing: no local gate'),
      );
    }

    for (final hook in <String>['hooks/pre_commit', 'hooks/pre_push']) {
      if (!_exists('$hook.sh') && !_exists('$hook.dart')) {
        findings.add(
          CiHealthFinding('$hook.sh', 'missing: the hook is not wired'),
        );
      }
    }

    final pubspec = _read('pubspec.yaml');
    if (pubspec != null) {
      final declared = _devDependencyNames(pubspec);
      for (final package in <String>['zuraffa_ci', 'zuraffa_mutation_gate']) {
        if (!declared.contains(package)) {
          findings.add(
            CiHealthFinding(
              'pubspec.yaml',
              'dev_dependencies does not declare $package',
            ),
          );
        }
      }
    }

    return findings;
  }

  /// The names declared under `dev_dependencies:` in [pubspec].
  ///
  /// The section is read as YAML, not as an indented `name:` anywhere: a
  /// `dependency_overrides:` entry satisfies a bare regex but is not a declared
  /// development dependency. An unparseable pubspec declares none.
  static Set<String> _devDependencyNames(String pubspec) {
    final Object? document;
    try {
      document = loadYaml(pubspec);
    } on YamlException {
      return const <String>{};
    }
    if (document is! Map) return const <String>{};
    final devDependencies = document['dev_dependencies'];
    if (devDependencies is! Map) return const <String>{};
    return <String>{for (final name in devDependencies.keys) '$name'};
  }

  /// The pin and privilege rules every workflow file must satisfy.
  List<CiHealthFinding> _auditWorkflow(String path, String text) {
    final findings = <CiHealthFinding>[];
    for (final match in RegExp(
      r'^\s*-?\s*uses:\s*(\S+)',
      multiLine: true,
    ).allMatches(text)) {
      final action = match.group(1)!;
      // Local composite actions and container images are not repository refs.
      if (action.startsWith('./') || action.startsWith('docker://')) continue;
      if (!RegExp(r'@[0-9a-f]{40}$').hasMatch(action)) {
        findings.add(
          CiHealthFinding(
            path,
            'unpinned action "$action": pin a full commit SHA',
          ),
        );
      }
    }
    // `permissions:` is valid at workflow level and per job, so any indentation
    // counts; only its absence or `write-all` is a finding.
    if (!RegExp(r'^[ \t]*permissions:', multiLine: true).hasMatch(text)) {
      findings.add(
        CiHealthFinding(path, 'missing a least-privilege `permissions:` block'),
      );
    } else if (RegExp(
      r'^[ \t]*permissions:\s*write-all',
      multiLine: true,
    ).hasMatch(text)) {
      findings.add(
        CiHealthFinding(
          path,
          '`permissions: write-all` is not least privilege',
        ),
      );
    }
    return findings;
  }

  /// [relative]'s file content, or `null` when it does not exist.
  String? _read(String relative) {
    final file = File(p.join(root, relative));
    return file.existsSync() ? file.readAsStringSync() : null;
  }

  /// Whether [relative] exists under [root].
  bool _exists(String relative) =>
      FileSystemEntity.typeSync(p.join(root, relative)) !=
      FileSystemEntityType.notFound;
}
