/// The Day-1 CI health check behind `zfa doctor` (zuraffa_codegen#760).
///
/// It reads a tree and answers three questions the scaffold guarantees:
///
/// - every GitHub Actions workflow references its actions by full commit SHA
///   and declares a least-privilege `permissions:` block;
/// - a `zuraffa_ci` caller (in any workflow file at the repository root), the
///   local gate (`scripts/local_ci.sh`) and the hooksman hook sources are
///   present;
/// - a mutation caller (in any workflow file at the repository root) runs the
///   shared mutation gate, and the pubspec declares `zuraffa_ci` /
///   `zuraffa_mutation_gate`.
///
/// The workflows are read from the repository root, not from the package
/// directory: GitHub loads `.github/workflows` only from the root of a
/// checkout, so a package nested in a monorepo must be checked against the
/// root that owns the wiring (zuraffa_codegen#1348).
///
/// It is a pure function of the tree: no network, no subprocess, no clock.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../proof/mutation_gate_wiring.dart';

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

/// Checks one package for the Day-1 CI wiring.
class CiHealth {
  const CiHealth({required this.root});

  /// The package directory to read.
  ///
  /// The local gate, the hooks and the pubspec are read here first; the
  /// repository root is their fallback.
  final String root;

  /// The one-line fix hint printed with the findings.
  static String fixLine() =>
      '--> fix: re-run the scaffold (`zfa init`, `zfa app`, `zfa plugin ci`) '
      'or `zci init --profile <profile>`, then commit the wiring';

  /// The repository root owning [from], or [from] itself outside a checkout.
  ///
  /// The nearest ancestor holding a `.git` entry is the root: a directory in a
  /// normal checkout, a file in a worktree or a submodule (whose worktree root
  /// is still the directory holding the file). It is a plain filesystem walk,
  /// so the check stays a pure function of the tree.
  static String findRepositoryRoot(String from) {
    final start = p.normalize(p.absolute(from));
    var directory = start;
    while (true) {
      if (FileSystemEntity.typeSync(p.join(directory, '.git')) !=
          FileSystemEntityType.notFound) {
        return directory;
      }
      final parent = p.dirname(directory);
      if (parent == directory) return start;
      directory = parent;
    }
  }

  /// Every finding, in deterministic path order.
  List<CiHealthFinding> findings() {
    final findings = <CiHealthFinding>[];
    final repository = findRepositoryRoot(root);
    // The package is the primary location of the local artifacts; a monorepo
    // may keep them at the repository root instead, so that is the fallback.
    final bases = <String>[root, if (repository != root) repository];

    final workflowsDirectory = Directory(
      p.join(repository, '.github', 'workflows'),
    );
    final workflows = <String, String>{};
    if (!workflowsDirectory.existsSync()) {
      findings.add(
        const CiHealthFinding(
          '.github/workflows',
          'no GitHub workflows: Day-1 CI is not wired',
        ),
      );
    } else {
      final files =
          workflowsDirectory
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
            .relative(file.path, from: repository)
            .replaceAll('\\', '/');
        final text = file.readAsStringSync();
        workflows[relative] = text;
        findings.addAll(_auditWorkflow(relative, text));
      }
    }

    // The caller may be any workflow file: a monorepo names it after the
    // package it gates (`ci-v8.yml`), not after the scaffold's `ci.yml`.
    const ciCaller = 'arrrrny/zuraffa_ci/.github/workflows/';
    if (!workflows.values.any((text) => text.contains(ciCaller))) {
      findings.add(
        workflows.containsKey('.github/workflows/ci.yml')
            ? const CiHealthFinding(
                '.github/workflows/ci.yml',
                'does not call a zuraffa_ci reusable workflow',
              )
            : const CiHealthFinding(
                '.github/workflows/ci.yml',
                'missing: no zuraffa_ci caller',
              ),
      );
    }

    const mutationCaller =
        'arrrrny/zuraffa_mutation_gate/.github/workflows/reusable-mutation.yml';
    final mutationCallers = <String>[
      for (final text in workflows.values)
        if (text.contains(mutationCaller)) text,
    ];
    if (mutationCallers.isEmpty) {
      findings.add(
        workflows.containsKey('.github/workflows/mutation.yml')
            ? const CiHealthFinding(
                '.github/workflows/mutation.yml',
                'does not call the reusable mutation gate',
              )
            : const CiHealthFinding(
                '.github/workflows/mutation.yml',
                'missing: no mutation caller',
              ),
      );
    } else if (!mutationCallers.any((text) {
      final document = loadYaml(text);
      final workflow = document is YamlMap ? document : null;
      return mutationGateWiringGap(workflow, root: repository) == null;
    })) {
      findings.add(
        const CiHealthFinding(
          '.github/workflows/mutation.yml',
          'does not run the gate in a wired mode: diff, or sharded with a scope manifest',
        ),
      );
    }

    if (!_existsIn(bases, 'scripts/local_ci.sh')) {
      findings.add(
        const CiHealthFinding('scripts/local_ci.sh', 'missing: no local gate'),
      );
    }

    for (final hook in <String>['hooks/pre_commit', 'hooks/pre_push']) {
      if (!_existsIn(bases, '$hook.sh') && !_existsIn(bases, '$hook.dart')) {
        findings.add(
          CiHealthFinding('$hook.sh', 'missing: the hook is not wired'),
        );
      }
    }

    var hasPubspec = false;
    final declared = <String>{};
    for (final base in bases) {
      final pubspec = _readAt(base, 'pubspec.yaml');
      if (pubspec == null) continue;
      hasPubspec = true;
      declared.addAll(_devDependencyNames(pubspec));
    }
    if (hasPubspec) {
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

  /// [relative]'s file content under [base], or `null` when it does not exist.
  String? _readAt(String base, String relative) {
    final file = File(p.join(base, relative));
    return file.existsSync() ? file.readAsStringSync() : null;
  }

  /// Whether [relative] exists under any of [bases].
  bool _existsIn(List<String> bases, String relative) => bases.any(
    (base) =>
        FileSystemEntity.typeSync(p.join(base, relative)) !=
        FileSystemEntityType.notFound,
  );
}
