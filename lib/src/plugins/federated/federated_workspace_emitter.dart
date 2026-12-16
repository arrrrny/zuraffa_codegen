/// Emits the canonical federated plugin workspace (zuraffa_codegen#751).
///
/// One [FederatedPluginSpec] becomes a complete Dart pub workspace:
///
/// - the workspace root (`pubspec.yaml` with `workspace:`, `scripts.yaml`,
///   `hooksman` hooks, `mutation-scope.xml`, `.github/workflows/ci.yml`);
/// - the app-facing package with its `ZfaModule` facade and `api.txt` golden;
/// - the strictly named `<name>_platform_interface` package carrying the
///   token-verified platform contract, a recording fake and the conformance
///   checks every implementation runs;
/// - one `<name>_<platform>` package per platform, each binding itself through
///   `registerWith()` and wrapping native failures in a typed failure.
///
/// Every Dart artifact is emitted through `package:code_builder` and formatted
/// by [CodeBuilderFactory]; YAML files are assembled line by line from values,
/// so the whole plan is a pure function of the spec (AGENTS.md rules 2 and 3).
library;

import 'package:code_builder/code_builder.dart';

import '../../core/builder/code_builder_factory.dart';
import '../../core/transaction/file_operation.dart';
import '../emitter_support.dart';
import 'federated_app_emitter.dart';
import 'federated_platform_emitter.dart';
import 'federated_platform_interface_emitter.dart';
import 'federated_plugin_spec.dart';

/// Emits every file of one federated plugin workspace.
final class FederatedWorkspaceEmitter {
  /// Creates the emitter for [spec].
  const FederatedWorkspaceEmitter({required this.spec});

  /// The workspace to emit.
  final FederatedPluginSpec spec;

  /// The workspace files, root first, each package's files grouped.
  List<FileOperation> plan() => [
    ...workspaceFiles(),
    ...FederatedAppEmitter(spec: spec).files(),
    ...FederatedPlatformInterfaceEmitter(spec: spec).files(),
    for (final platform in spec.platforms)
      ...FederatedPlatformEmitter(spec: spec, platform: platform).files(),
  ];

  /// The root-level files: workspace pubspec, scripts, hooks, CI and scope.
  List<FileOperation> workspaceFiles() => [rootPubspec(), ...ciFiles()];

  /// The launch-automation files `zfa plugin ci` re-emits: scripts, hooks,
  /// ignore rules, mutation scope and the workflow.
  List<FileOperation> ciFiles() => [
    scriptsYaml(),
    preCommitHook(),
    prePushHook(),
    gitignore(),
    mutationScope(),
    ciWorkflow(),
    apiSummaryTool(),
  ];

  // ---------------------------------------------------------------------------
  // Workspace root
  // ---------------------------------------------------------------------------

  /// The workspace root `pubspec.yaml`: private, and the only `workspace:` key.
  FileOperation rootPubspec() => _text(
    'pubspec.yaml',
    _yaml([
      'name: ${spec.packageName}_workspace',
      'description: ${spec.resolvedDescription}',
      'publish_to: none',
      'version: ${spec.version}',
      'environment:',
      '  sdk: ^3.14.0',
      'workspace:',
      for (final directory in spec.memberDirectories) '  - $directory',
      'dev_dependencies:',
      '  hooksman: ^3.3.0',
      '  mutation_test: ^1.8.1',
      '  sip_cli: ^0.20.0',
      '  zuraffa_ci: ^1.0.0',
      '  zuraffa_mutation_gate: ^0.11.1',
    ]),
  );

  /// `scripts.yaml` — the SIP task vocabulary shared by hooks and CI.
  FileOperation scriptsYaml() => _text(
    'scripts.yaml',
    _yaml([
      '# SIP tasks: `sip run <task>` from the workspace root.',
      'format: dart format .',
      'analyze: dart analyze --fatal-infos',
      'test:',
      '  (command): dart test -j 2 packages',
      '  workspace: dart test -j 2 packages',
      'verify: zfa plugin verify',
      'manifest: dart run zuraffa_ci:zci manifest-check --profile ecosystem-dart',
      'coverage: dart run zuraffa_ci:zci coverage',
      'mutation: dart run mutation_test --run mutation-scope.xml',
      'api: dart run tool/api_summary.dart --check',
      'hooks: dart run hooksman register',
      'ci: dart run zuraffa_ci:zci workspace all --packages "packages/*"',
    ]),
  );

  /// `hooks/pre_commit.dart` — format and analyze what the commit touches.
  FileOperation preCommitHook() => generatedFile(
    path: 'hooks/pre_commit.dart',
    spec: Library(
      (b) => b
        ..directives.add(Directive.import('package:hooksman/hooksman.dart'))
        ..body.add(
          Method(
            (m) => m
              ..name = 'main'
              ..returns = refer('Hook')
              ..body = Code(
                'return PreCommitHook(tasks: [\n'
                '  ShellTask(\n'
                "    name: 'Format & analyze',\n"
                "    include: [Glob('**.dart')],\n"
                "    exclude: [Glob('**.g.dart'), Glob('**.zorphy.dart'), "
                "Glob('**.zfa.dart')],\n"
                '    commands: (filePaths) => [\n'
                "      'dart format \${filePaths.join(' ')}',\n"
                "      'dart analyze --fatal-infos \${filePaths.join(' ')}',\n"
                '    ],\n'
                '  ),\n'
                '  ShellTask.always(\n'
                "    name: 'Workspace verification',\n"
                "    commands: (_) => ['zfa plugin verify'],\n"
                '  ),\n'
                ']);',
              ),
          ),
        ),
    ),
  );

  /// `hooks/pre_push.dart` — the full workspace suite before a push.
  FileOperation prePushHook() => generatedFile(
    path: 'hooks/pre_push.dart',
    spec: Library(
      (b) => b
        ..directives.add(Directive.import('package:hooksman/hooksman.dart'))
        ..body.add(
          Method(
            (m) => m
              ..name = 'main'
              ..returns = refer('Hook')
              ..body = Code(
                'return PrePushHook(tasks: [\n'
                '  ShellTask.always(\n'
                "    name: 'Full workspace suite',\n"
                "    commands: (_) => ['dart test -j 2 packages'],\n"
                '  ),\n'
                ']);',
              ),
          ),
        ),
    ),
  );

  /// `.gitignore` for the workspace and the hooksman-managed shims.
  FileOperation gitignore() => _text(
    '.gitignore',
    _yaml([
      '.dart_tool/',
      'build/',
      'coverage/',
      '.packages',
      'hooks/_/',
      '*.lock',
      '!pubspec.lock',
    ]),
  );

  /// `mutation-scope.xml` for the workspace's platform contract.
  FileOperation mutationScope() => _text(
    'mutation-scope.xml',
    _yaml([
      '<?xml version="1.0" encoding="UTF-8"?>',
      '<mutations version="1.2">',
      '  <files>',
      '    <file>packages/${spec.interfacePackage}/lib/src/'
          '${spec.packageName}_platform.dart</file>',
      '  </files>',
      '  <commands>',
      '    <command group="test">dart test -j 2 packages</command>',
      '  </commands>',
      '</mutations>',
    ]),
  );

  /// `tool/api_summary.dart` — checks (or refreshes) the app-facing package's
  /// `api.txt` golden from its barrel's export directives.
  FileOperation apiSummaryTool() => generatedFile(
    path: 'tool/api_summary.dart',
    spec: Library(
      (b) => b
        ..directives.add(Directive.import('dart:io'))
        ..body.add(
          Method(
            (m) => m
              ..name = 'main'
              ..returns = refer('void')
              ..requiredParameters.add(
                Parameter(
                  (p) => p
                    ..name = 'arguments'
                    ..type = refer('List<String>'),
                ),
              )
              ..body = Code(
                "const packageName = '${spec.packageName}';\n"
                r'''final barrel = File('packages/$packageName/lib/$packageName.dart');
final golden = File('packages/$packageName/api.txt');
if (!barrel.existsSync()) {
  stderr.writeln('missing barrel: ${barrel.path}');
  exitCode = 1;
  return;
}
final expected = <String>[
  '# Public API surface of package:$packageName. One export per line.',
  for (final line in barrel.readAsLinesSync())
    if (line.startsWith("export '") && line.endsWith("';"))
      line.substring("export '".length, line.length - 2),
];
if (arguments.contains('--check')) {
  final actual = golden.existsSync()
      ? golden.readAsLinesSync().where((line) => line.isNotEmpty).toList()
      : const <String>[];
  if (actual.join('\n') != expected.join('\n')) {
    stderr.writeln(
      'api.txt is out of date for package:$packageName; '
      'run: dart run tool/api_summary.dart',
    );
    exitCode = 1;
  }
  return;
}
golden.writeAsStringSync('${expected.join('\n')}\n');
''',
              ),
          ),
        ),
    ),
  );

  // ---------------------------------------------------------------------------
  // Launch CI
  // ---------------------------------------------------------------------------

  /// `.github/workflows/ci.yml` — least privilege, SHA-pinned Actions, and one
  /// job per gate the blueprint names.
  FileOperation ciWorkflow() => _text(
    '.github/workflows/ci.yml',
    _yaml([
      'name: CI',
      'on:',
      '  push:',
      '    branches: [master, main]',
      '  pull_request:',
      'permissions:',
      '  contents: read',
      'concurrency:',
      r'  group: ${{ github.workflow }}-${{ github.ref }}',
      '  cancel-in-progress: true',
      'jobs:',
      '  workspace:',
      '    name: Workspace gate',
      '    runs-on: ubuntu-latest',
      '    steps:',
      '      - uses: actions/checkout@$_checkoutSha # v4',
      '      - uses: dart-lang/setup-dart@$_setupDartSha # v1',
      '        with:',
      '          sdk: stable',
      '      - name: Resolve',
      '        run: dart pub get',
      '      - name: Format',
      '        run: dart format --set-exit-if-changed .',
      '      - name: Analyze',
      '        run: dart analyze --fatal-infos',
      '      - name: Test',
      '        run: dart test -j 2 packages',
      '      - name: Manifest',
      '        run: dart run zuraffa_ci:zci manifest-check '
          '--profile ecosystem-dart',
      '      - name: Coverage',
      '        run: dart run zuraffa_ci:zci coverage',
      '      - name: Mutation gate',
      '        run: dart run mutation_test --run mutation-scope.xml',
      '      - name: API golden',
      '        run: dart run tool/api_summary.dart --check',
      if (spec.flutter) ..._flutterCiJobs(),
      ..._nativeCiJob(),
    ]),
  );

  List<String> _flutterCiJobs() => [
    '  flutter:',
    '    name: Flutter gate',
    '    runs-on: ubuntu-latest',
    '    steps:',
    '      - uses: actions/checkout@$_checkoutSha # v4',
    '      - uses: subosito/flutter-action@$_flutterActionSha # v2',
    '        with:',
    '          channel: stable',
    '      - name: Resolve',
    '        run: flutter pub get',
    '      - name: Analyze',
    '        run: flutter analyze',
    '      - name: Test',
    '        run: flutter test --concurrency=2 packages',
  ];

  List<String> _nativeCiJob() {
    final runners = [
      for (final platform in spec.platforms) _nativeRunner(platform),
    ].whereType<String>().toList();
    if (runners.isEmpty) return const [];
    return [
      '  native:',
      '    name: Native \${{ matrix.os }}',
      '    strategy:',
      '      fail-fast: false',
      '      matrix:',
      '        os: [${runners.map((runner) => "'$runner'").join(', ')}]',
      '    runs-on: \${{ matrix.os }}',
      '    steps:',
      '      - uses: actions/checkout@$_checkoutSha # v4',
      '      - uses: subosito/flutter-action@$_flutterActionSha # v2',
      '        with:',
      '          channel: stable',
      '      - name: Resolve',
      '        run: flutter pub get',
      '      - name: Test on the host platform',
      '        run: flutter test --concurrency=2 packages',
    ];
  }

  /// The GitHub runner image for [platform], or `null` when the platform has
  /// no hosted runner (iOS and macOS share `macos-latest`).
  static String? _nativeRunner(FederatedPlatform platform) =>
      switch (platform) {
        FederatedPlatform.android || FederatedPlatform.linux => 'ubuntu-latest',
        FederatedPlatform.windows => 'windows-latest',
        FederatedPlatform.ios || FederatedPlatform.macos => 'macos-latest',
        FederatedPlatform.web => null,
      };

  // Helpers
  // ---------------------------------------------------------------------------

  /// A non-Dart file operation.
  static FileOperation _text(String path, String content) =>
      FileOperation.create(path: path, content: content);

  /// YAML lines with a trailing newline.
  static String _yaml(List<String> lines) => '${lines.join('\n')}\n';

  /// The pinned Actions SHAs (resolved from their release tags).
  static const String _checkoutSha = '11d5960a326750d5838078e36cf38b85af677262';
  static const String _setupDartSha =
      '2286a0c042b44434fe26d292bbce8d34f7ec662b';
  static const String _flutterActionSha =
      '65e5822761c45b7f5db6a348c78e39e77e3ff2dc';
}
