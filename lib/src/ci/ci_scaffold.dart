/// The Day-1 CI automation every Zuraffa scaffold emits (zuraffa_codegen#760).
///
/// One [CiProfile] becomes the thin, SHA-pinned caller set the fleet's
/// `zci init` writes:
///
/// - `.github/workflows/ci.yml` - one job calling the profile's reusable
///   workflow in `arrrrny/zuraffa_ci`;
/// - `.github/workflows/mutation.yml` - one job calling
///   `arrrrny/zuraffa_mutation_gate`'s reusable mutation gate;
/// - `scripts/local_ci.sh` - the local adapter over `zuraffa_ci:local_ci`;
/// - `scripts/install_hooks.sh`, `hooks/pre_commit.sh` and
///   `hooks/pre_push.sh` - the hooksman hook sources that install script
///   registers.
///
/// Emission is a pure function of the profile: the same profile yields
/// byte-identical files, so a golden pins it (AGENTS.md rule 3). These are
/// project files, not emitted Zuraffa parts, so line-assembled YAML and shell
/// are allowed - the same exception `scaffold.dart` documents; rule 2 covers
/// emitted parts.
library;

/// The CI stack a scaffold targets.
///
/// [wireName] is exactly `zci init --profile`'s name and `zci
/// manifest-check --profile`'s name, so one vocabulary spans the caller, the
/// hook and the doctor check.
enum CiProfile {
  /// A pure-Dart package.
  ecosystemDart(
    'ecosystem-dart',
    'reusable-dart.yml',
    manifestProfile: 'ecosystem-dart',
  ),

  /// A Flutter package.
  ecosystemFlutter(
    'ecosystem-flutter',
    'reusable-flutter.yml',
    manifestProfile: 'ecosystem-flutter',
  ),

  /// A federated plugin workspace.
  federatedPlugin('federated-plugin', 'reusable-federated-plugin.yml'),

  /// A Zuraffa v8 application.
  app('app', 'reusable-zuraffa-app.yml');

  const CiProfile(this.wireName, this.reusableWorkflow, {this.manifestProfile});

  /// The profile name shared by `zci init` and `zci manifest-check`.
  final String wireName;

  /// The reusable workflow in `arrrrny/zuraffa_ci` the caller names.
  final String reusableWorkflow;

  /// The `manifest-profile` input the reusable workflow takes, or `null` when
  /// it takes none (`federated-plugin` and `app` discover their own layout).
  final String? manifestProfile;
}

/// The `arrrrny/zuraffa_ci` commit every generated CI caller pins.
///
/// The reusable workflows (`reusable-dart.yml` and siblings) shipped after the
/// `v1.0.0` tag, so no tag carries them yet: the pin is the `master` tip they
/// were read from. A commit SHA is immutable, so a generated caller keeps
/// working when the pin goes stale - only a generator release that wants newer
/// gate behavior moves it.
const String zuraffaCiWorkflowRef = '5f934294b1b84426e102887a5ddad921f7cb7c99';

/// The `arrrrny/zuraffa_mutation_gate` commit every generated mutation caller
/// pins: the `v0.12.0` tag commit, matching [zuraffaMutationGateConstraint]
/// (move the pair together).
const String zuraffaMutationGateWorkflowRef =
    '7ee8a21633d8bd3e3d60712544f66ba1a48d5f5c';

/// The `zuraffa_ci` line a generated pubspec declares.
const String zuraffaCiConstraint = '^1.0.0';

/// The `zuraffa_mutation_gate` line a generated pubspec declares.
///
/// Move this and [zuraffaMutationGateWorkflowRef] together: the declared line
/// and the pinned workflow commit are one decision.
const String zuraffaMutationGateConstraint = '^0.12.0';

/// The `mutation_test` line the reusable mutation gate sweeps with.
///
/// `reusable-mutation.yml` documents that its caller must declare
/// `mutation_test` alongside `zuraffa_mutation_gate`; the gate runs it.
const String mutationTestConstraint = '^1.8.1';

/// The dev dependencies the CI wiring needs, in pubspec order.
///
/// The issue names `zuraffa_ci` and `zuraffa_mutation_gate`;
/// `mutation_test` is the engine the mutation caller invokes, so a scaffold
/// that omitted it would ship a mutation workflow that cannot run.
const Map<String, String> ciDevDependencies = <String, String>{
  'mutation_test': mutationTestConstraint,
  'zuraffa_ci': zuraffaCiConstraint,
  'zuraffa_mutation_gate': zuraffaMutationGateConstraint,
};

/// One file a CI scaffold writes, relative to the project root.
class CiScaffoldFile {
  const CiScaffoldFile(this.path, this.content);

  /// Path relative to the project root (e.g. `.github/workflows/ci.yml`).
  final String path;

  /// The file's full text.
  final String content;
}

/// The CI wiring [profile] scaffolds, in path order.
List<CiScaffoldFile> ciScaffoldFiles(CiProfile profile) => <CiScaffoldFile>[
  CiScaffoldFile('.github/workflows/ci.yml', _ciWorkflow(profile)),
  CiScaffoldFile('.github/workflows/mutation.yml', _mutationWorkflow),
  CiScaffoldFile('scripts/local_ci.sh', _localCiScript),
  CiScaffoldFile('scripts/install_hooks.sh', _installHooksScript),
  CiScaffoldFile('hooks/pre_commit.sh', _preCommitHook(profile)),
  CiScaffoldFile('hooks/pre_push.sh', _prePushHook),
];

/// The thin caller: one job, one reusable workflow pinned to a commit SHA.
String _ciWorkflow(CiProfile profile) =>
    '${_ciWorkflowLines(profile).join('\n')}\n';

List<String> _ciWorkflowLines(CiProfile profile) {
  final lines = <String>[
    '# Generated by zuraffa_codegen (`zci` profile: ${profile.wireName}):',
    '# one caller, one shared gate.',
    'name: CI',
    'on:',
    '  pull_request:',
    'permissions:',
    '  contents: read',
    'jobs:',
    '  ci:',
    '    uses: arrrrny/zuraffa_ci/.github/workflows/'
        '${profile.reusableWorkflow}@$zuraffaCiWorkflowRef',
    '    with:',
    '      test-concurrency: 2',
  ];
  final manifestProfile = profile.manifestProfile;
  if (manifestProfile != null) {
    lines.add('      manifest-profile: $manifestProfile');
  }
  return lines;
}

/// The federated workspace's `ci.yml`: the shared federated caller, plus the
/// Flutter gate over the app-facing package when the workspace declares
/// Flutter members.
///
/// `reusable-federated-plugin.yml` installs only the Dart SDK, so a workspace
/// whose members declare `sdk: flutter` cannot even resolve there;
/// `reusable-flutter.yml` is the one shared caller that provisions Flutter, and
/// it runs at the app-facing package because the workspace root itself has no
/// tests.
String federatedCiWorkflow({
  required bool flutter,
  required String appFacingPackage,
}) {
  final lines = _ciWorkflowLines(CiProfile.federatedPlugin);
  if (flutter) {
    lines.addAll(<String>[
      '  flutter:',
      '    uses: arrrrny/zuraffa_ci/.github/workflows/'
          'reusable-flutter.yml@$zuraffaCiWorkflowRef',
      '    with:',
      '      working-directory: packages/$appFacingPackage',
      '      test-concurrency: 2',
    ]);
  }
  return '${lines.join('\n')}\n';
}

/// The mutation caller: the shared gate in diff mode over the changed scope.
const String _mutationWorkflow =
    'name: mutation\n'
    'on: [pull_request]\n'
    'permissions:\n'
    '  contents: read\n'
    'jobs:\n'
    '  mutation:\n'
    '    uses: arrrrny/zuraffa_mutation_gate/.github/workflows/'
    'reusable-mutation.yml@$zuraffaMutationGateWorkflowRef\n'
    '    with:\n'
    '      mode: diff\n'
    '      auto-scope: true\n'
    '      auto-workspace: true\n';

/// The local gate adapter: `zci` reproduces the caller's CI on this machine.
const String _localCiScript = r'''#!/usr/bin/env sh
# The local gate: zci reproduces this repository's pull_request workflows.
# Run it as `sh scripts/local_ci.sh` (or `./scripts/local_ci.sh` once
# scripts/install_hooks.sh has made it executable).
set -eu
exec dart run zuraffa_ci:local_ci "$@"
''';

/// Registers the hook sources: hooksman when installed, `.git/hooks` otherwise.
const String _installHooksScript = r'''#!/usr/bin/env bash
# Register the hooks/ sources. hooksman owns them when it is installed;
# otherwise they are copied into the hooks directory git actually reads.
# Run it as `bash scripts/install_hooks.sh`; it makes the scripts executable.
set -euo pipefail
cd "$(dirname "$0")/.."
chmod +x scripts/*.sh hooks/*.sh
if command -v hooksman >/dev/null 2>&1; then
  hooksman register
  exit 0
fi
hooks_dir="$(git rev-parse --git-path hooks)"
mkdir -p "$hooks_dir"
cp hooks/pre_commit.sh "$hooks_dir/pre-commit"
cp hooks/pre_push.sh "$hooks_dir/pre-push"
chmod +x "$hooks_dir/pre-commit" "$hooks_dir/pre-push"
echo "hooks installed into $hooks_dir"
echo "activate hooksman once with: dart pub global activate hooksman"
''';

/// Format + analyze the staged Dart files, then the manifest contract.
String _preCommitHook(CiProfile profile) =>
    '''#!/usr/bin/env bash
# hooksman pre-commit source: format + analyze the staged Dart files, then the
# manifest contract for the ${profile.wireName} profile.
# Install with `bash scripts/install_hooks.sh`; bypass with HOOKSMAN=0 or SKIP=1.
set -euo pipefail

staged="\$(git diff --cached --name-only --diff-filter=ACM -- '*.dart')"
if [ -n "\$staged" ]; then
  # A staged path may contain spaces, so never feed the list to bare xargs.
  while IFS= read -r file; do
    dart format --output=none --set-exit-if-changed "\$file"
    dart analyze --fatal-infos "\$file"
  done <<< "\$staged"
fi
dart run zuraffa_ci:zci manifest-check --profile ${profile.wireName}
''';

/// Stacked-PR integrity, then the local gate.
const String _prePushHook = r'''#!/usr/bin/env bash
# hooksman pre-push source: stacked-PR integrity, then the local gate.
# A force-push that drops commits already on the upstream branch orphans every
# PR merged into the old tip - GitHub still reports MERGED - so it is refused.
set -euo pipefail

upstream="$(git rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' 2>/dev/null || true)"
if [ -n "$upstream" ] && ! git merge-base --is-ancestor "$upstream" HEAD; then
  echo "pre-push: HEAD does not contain $upstream - a force-push would drop" >&2
  echo "  already-pushed work (stacked-PR integrity). Rebase the whole stack," >&2
  echo "  or push with --force-with-lease after checking every merged PR." >&2
  exit 1
fi
exec sh scripts/local_ci.sh "$@"
''';
