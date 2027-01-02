import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';
import 'package:zuraffa_codegen/src/ci/ci_scaffold.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_plugin_spec.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_workspace_emitter.dart';

/// Unit tests for the Day-1 CI scaffold (zuraffa_codegen#760).
///
/// [ciScaffoldFiles] is a pure function of its profile: the same profile
/// produces byte-identical files (AGENTS.md rule 3), every caller is a thin
/// SHA-pinned reference to a reusable workflow, and the hook scripts carry the
/// profile's manifest contract.
void main() {
  group('CiProfile', () {
    test('every profile names a reusable workflow in zuraffa_ci', () {
      for (final profile in CiProfile.values) {
        expect(
          profile.reusableWorkflow,
          endsWith('.yml'),
          reason: profile.wireName,
        );
        expect(
          profile.reusableWorkflow,
          startsWith('reusable-'),
          reason: profile.wireName,
        );
      }
    });

    test('the profile vocabulary is exactly the zci one', () {
      expect(
        CiProfile.values.map((profile) => profile.wireName).toList(),
        <String>[
          'ecosystem-dart',
          'ecosystem-flutter',
          'federated-plugin',
          'app',
        ],
      );
    });

    test('only the package profiles pass a manifest profile', () {
      expect(CiProfile.ecosystemDart.manifestProfile, 'ecosystem-dart');
      expect(CiProfile.ecosystemFlutter.manifestProfile, 'ecosystem-flutter');
      expect(CiProfile.federatedPlugin.manifestProfile, isNull);
      expect(CiProfile.app.manifestProfile, isNull);
    });
  });

  group('ciScaffoldFiles', () {
    final expectedPaths = <String>[
      '.github/workflows/ci.yml',
      '.github/workflows/mutation.yml',
      'scripts/local_ci.sh',
      'scripts/install_hooks.sh',
      'hooks/pre_commit.sh',
      'hooks/pre_push.sh',
    ];

    test('every profile writes the full wiring set', () {
      for (final profile in CiProfile.values) {
        expect(
          ciScaffoldFiles(profile).map((file) => file.path).toList(),
          expectedPaths,
          reason: profile.wireName,
        );
      }
    });

    test('is deterministic: same profile, same bytes', () {
      for (final profile in CiProfile.values) {
        final first = ciScaffoldFiles(profile);
        final second = ciScaffoldFiles(profile);
        for (var index = 0; index < first.length; index++) {
          expect(
            second[index].content,
            first[index].content,
            reason: '${profile.wireName}: ${first[index].path}',
          );
        }
      }
    });

    test('the caller is one pinned job, never a moving ref', () {
      for (final profile in CiProfile.values) {
        final content = ciScaffoldFiles(profile)
            .firstWhere((file) => file.path == '.github/workflows/ci.yml')
            .content;
        expect(content, contains('name: CI'));
        expect(content, contains('pull_request:'));
        expect(content, contains('permissions:\n  contents: read'));
        expect(
          content,
          contains(
            'uses: arrrrny/zuraffa_ci/.github/workflows/'
            '${profile.reusableWorkflow}@$zuraffaCiWorkflowRef',
          ),
        );
        expect(content, contains('test-concurrency: 2'));
        final manifestProfile = profile.manifestProfile;
        if (manifestProfile == null) {
          expect(content, isNot(contains('manifest-profile')));
        } else {
          expect(content, contains('manifest-profile: $manifestProfile'));
        }
        expect(content, isNot(contains('@latest')));
        expect(content, isNot(contains('@master')));
        expect(content, isNot(contains('dart test')));
        expect(content, isNot(contains('dart analyze')));
      }
    });

    test('the ci pin is a full commit SHA', () {
      expect(zuraffaCiWorkflowRef, matches(RegExp(r'^[0-9a-f]{40}$')));
      expect(
        zuraffaMutationGateWorkflowRef,
        matches(RegExp(r'^[0-9a-f]{40}$')),
      );
    });

    test('the mutation caller runs the shared gate in diff mode', () {
      for (final profile in CiProfile.values) {
        final content = ciScaffoldFiles(profile)
            .firstWhere((file) => file.path == '.github/workflows/mutation.yml')
            .content;
        expect(content, contains('name: mutation'));
        expect(content, contains('pull_request'));
        expect(content, contains('permissions:\n  contents: read'));
        expect(
          content,
          contains(
            'uses: arrrrny/zuraffa_mutation_gate/.github/workflows/'
            'reusable-mutation.yml@$zuraffaMutationGateWorkflowRef',
          ),
        );
        expect(content, contains('mode: diff'));
        expect(content, contains('auto-scope: true'));
        expect(content, contains('auto-workspace: true'));
      }
    });

    test('local_ci.sh execs the fleet adapter', () {
      final content = ciScaffoldFiles(CiProfile.app)
          .firstWhere((file) => file.path == 'scripts/local_ci.sh')
          .content;
      expect(content, startsWith('#!/usr/bin/env sh'));
      expect(content, contains('exec dart run zuraffa_ci:local_ci "\$@"'));
    });

    test('pre_push.sh does not forward Git remote args to the local gate', () {
      for (final profile in CiProfile.values) {
        final prePush = ciScaffoldFiles(profile)
            .firstWhere((file) => file.path == 'hooks/pre_push.sh')
            .content;
        expect(
          prePush,
          contains('exec sh scripts/local_ci.sh'),
          reason: profile.wireName,
        );
        expect(
          prePush,
          isNot(contains('\$@')),
          reason:
              '${profile.wireName}: pre_push.sh must drop Git\'s '
              '<remote-name> <remote-url> arguments so they cannot reach the '
              'gate as CLI flags (mirrors arrrrny/zuraffa_ci#317)',
        );
      }
    });

    test('local_ci.sh still forwards args for manual invocation', () {
      // Negative control: the adapter keeps "$@" so a manual
      // `sh scripts/local_ci.sh <flags>` still works; only the hook drops it.
      for (final profile in CiProfile.values) {
        final localCi = ciScaffoldFiles(profile)
            .firstWhere((file) => file.path == 'scripts/local_ci.sh')
            .content;
        expect(
          localCi,
          contains('exec dart run zuraffa_ci:local_ci "\$@"'),
          reason: profile.wireName,
        );
      }
    });

    test('install_hooks.sh falls back to the real git hooks directory', () {
      final content = ciScaffoldFiles(CiProfile.app)
          .firstWhere((file) => file.path == 'scripts/install_hooks.sh')
          .content;
      expect(content, contains('hooksman register'));
      expect(content, contains('git rev-parse --git-path hooks'));
      expect(content, contains('cp hooks/pre_commit.sh'));
      expect(content, contains('cp hooks/pre_push.sh'));
    });

    test('the hooks carry the profile contract and the integrity guard', () {
      for (final profile in CiProfile.values) {
        final files = ciScaffoldFiles(profile);
        final preCommit = files
            .firstWhere((file) => file.path == 'hooks/pre_commit.sh')
            .content;
        expect(preCommit, startsWith('#!/usr/bin/env bash'));
        expect(preCommit, contains('git diff --cached'));
        expect(preCommit, contains('dart format --output=none'));
        expect(preCommit, contains('dart analyze --fatal-infos'));
        expect(
          preCommit,
          contains(
            'dart run zuraffa_ci:zci manifest-check --profile '
            '${profile.wireName}',
          ),
        );

        final prePush = files
            .firstWhere((file) => file.path == 'hooks/pre_push.sh')
            .content;
        expect(prePush, contains('git merge-base --is-ancestor'));
        expect(prePush, contains('stacked-PR integrity'));
        expect(prePush, contains('exec sh scripts/local_ci.sh'));
      }
    });
  });

  group('emitted files are well formed', () {
    test('every emitted YAML parses', () {
      for (final profile in CiProfile.values) {
        for (final file in ciScaffoldFiles(profile)) {
          if (!file.path.endsWith('.yml')) continue;
          expect(
            () => loadYaml(file.content),
            returnsNormally,
            reason: '${profile.wireName}: ${file.path} is not valid YAML',
          );
        }
      }
    });

    test('every emitted script passes its shell syntax check', () {
      final temp = Directory.systemTemp.createTempSync('zcg_ci_scripts_');
      addTearDown(() {
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });
      for (final profile in CiProfile.values) {
        for (final file in ciScaffoldFiles(profile)) {
          if (!file.path.endsWith('.sh')) continue;
          final path = p.join(temp.path, profile.wireName, file.path);
          File(path)
            ..parent.createSync(recursive: true)
            ..writeAsStringSync(file.content);
          final shell = file.content.startsWith('#!/usr/bin/env bash')
              ? 'bash'
              : 'sh';
          final result = Process.runSync(shell, ['-n', path]);
          expect(
            result.exitCode,
            0,
            reason:
                '${profile.wireName}: ${file.path} does not parse:\n'
                '${result.stderr}',
          );
        }
      }
    });
  });

  group('federatedCiWorkflow', () {
    test('a Flutter workspace adds the Flutter gate on the app package', () {
      final content = federatedCiWorkflow(
        flutter: true,
        appFacingPackage: 'share',
      );
      expect(
        content,
        contains(
          'uses: arrrrny/zuraffa_ci/.github/workflows/'
          'reusable-flutter.yml@$zuraffaCiWorkflowRef',
        ),
      );
      expect(content, contains('working-directory: packages/share'));
      final jobs = (loadYaml(content) as Map)['jobs'] as Map;
      expect(jobs.keys, containsAll(<String>['ci', 'flutter']));
    });

    test('a pure-Dart workspace emits only the federated caller', () {
      final content = federatedCiWorkflow(
        flutter: false,
        appFacingPackage: 'ffi_bridge',
      );
      expect(content, isNot(contains('reusable-flutter.yml')));
      final jobs = (loadYaml(content) as Map)['jobs'] as Map;
      expect(jobs.keys, <String>['ci']);
    });
  });

  group('ciDevDependencies', () {
    test('names the two gate packages and the mutation engine', () {
      expect(ciDevDependencies['zuraffa_ci'], zuraffaCiConstraint);
      expect(
        ciDevDependencies['zuraffa_mutation_gate'],
        zuraffaMutationGateConstraint,
      );
      expect(
        ciDevDependencies['zuraffa_mutation_test'],
        mutationTestConstraint,
      );
    });

    test('the constraints are caret lines, never a path or git source', () {
      for (final constraint in ciDevDependencies.values) {
        expect(constraint, startsWith('^'));
      }
    });

    test('the published Zuraffa mutation stack is emitted together', () {
      expect(zuraffaCiConstraint, '^1.5.15');
      expect(zuraffaMutationGateConstraint, '^0.20.6');
      expect(ciDevDependencies['zuraffa_mutation_test'], '^2.0.13');
      expect(ciDevDependencies, isNot(contains('mutation_test')));
      expect(zuraffaCiWorkflowRef, 'e71a8df69904b12087016970b49d3de02d982f7d');
      expect(
        zuraffaMutationGateWorkflowRef,
        '6cef21a211b726be95096deb9c0c3356ee8182c7',
      );
    });
  });

  group('pubspec parity', () {
    /// The constraint pubspec.yaml declares for [key], or a test failure.
    String pubspecConstraint(String key) {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final pattern = r'^\s*' + RegExp.escape(key) + r':\s*(\S+)\s*$';
      final match = RegExp(pattern, multiLine: true).firstMatch(pubspec);
      expect(match, isNotNull, reason: 'pubspec.yaml declares no $key');
      return match!.group(1)!;
    }

    test('the three scaffold constraints match pubspec.yaml', () {
      expect(zuraffaCiConstraint, pubspecConstraint('zuraffa_ci'));
      expect(
        zuraffaMutationGateConstraint,
        pubspecConstraint('zuraffa_mutation_gate'),
      );
      expect(
        mutationTestConstraint,
        pubspecConstraint('zuraffa_mutation_test'),
      );
    });

    test('the four scripts default zuraffa_ci to the pubspec floor', () {
      final floor = pubspecConstraint('zuraffa_ci');
      for (final script in <String>[
        'scripts/check_coverage.sh',
        'scripts/local_ci.sh',
        'scripts/ci_queue_janitor.sh',
        'scripts/zci_engine.sh',
      ]) {
        final text = File(script).readAsStringSync();
        final match = RegExp(r'\$\{ZURAFFA_CI_VERSION:[-=](\^[^\}]*)\}')
            .firstMatch(text);
        expect(
          match,
          isNotNull,
          reason: '$script does not default ZURAFFA_CI_VERSION',
        );
        expect(
          match!.group(1),
          floor,
          reason: '$script defaults ${match.group(1)}, pubspec floor is $floor',
        );
      }
    });

    test(
      'the federated workspace interpolates the constraints, not literals',
      () {
        final root = FederatedWorkspaceEmitter(
          spec: const FederatedPluginSpec(name: 'share'),
        ).rootPubspec().content!;
        final deps = (loadYaml(root) as Map)['dev_dependencies'] as Map;
        expect(
          deps['zuraffa_mutation_test'],
          mutationTestConstraint,
          reason: 'root pubspec must interpolate mutationTestConstraint',
        );
        expect(
          deps['zuraffa_ci'],
          zuraffaCiConstraint,
          reason: 'root pubspec must interpolate zuraffaCiConstraint',
        );
        expect(
          deps['zuraffa_mutation_gate'],
          zuraffaMutationGateConstraint,
          reason: 'root pubspec must interpolate zuraffaMutationGateConstraint',
        );
      },
    );
  });
}
