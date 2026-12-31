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

import '../../ci/ci_scaffold.dart';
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
    for (final platform in spec.dedupedPlatforms)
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
    mutationWorkflow(),
    localCiScript(),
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
      'description: ${_quoted(spec.resolvedDescription)}',
      'publish_to: none',
      'version: ${spec.version}',
      'environment:',
      '  sdk: ^3.14.0',
      'workspace:',
      for (final directory in spec.memberDirectories) '  - $directory',
      'dev_dependencies:',
      '  hooksman: ^3.3.0',
      '  zuraffa_mutation_test: $mutationTestConstraint',
      '  sip_cli: ^0.20.0',
      '  zuraffa_ci: $zuraffaCiConstraint',
      '  zuraffa_mutation_gate: $zuraffaMutationGateConstraint',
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
      '  (command): ${spec.flutter ? 'flutter test' : 'dart test -j 2 packages'}',
      '  workspace: ${spec.flutter ? 'flutter test' : 'dart test -j 2 packages'}',
      'verify: zfa plugin verify',
      'manifest: dart run zuraffa_ci:zci manifest-check --profile ecosystem-dart',
      'coverage: dart run zuraffa_ci:zci coverage',
      'mutation: dart run zuraffa_mutation_test --run mutation-scope.xml',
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
                "    commands: (_) => ['${spec.flutter ? 'flutter test' : 'dart test -j 2 packages'}'],\n"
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
      '    <command group="test">${spec.flutter ? 'flutter test' : 'dart test -j 2 packages/${spec.interfacePackage}'}</command>',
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

  /// `.github/workflows/ci.yml` - the thin, SHA-pinned caller of the shared
  /// federated-plugin gate, plus the Flutter gate when the workspace is
  /// Flutter (issue #760).
  FileOperation ciWorkflow() => _text(
    '.github/workflows/ci.yml',
    federatedCiWorkflow(
      flutter: spec.flutter,
      appFacingPackage: spec.packageName,
    ),
  );

  /// `.github/workflows/mutation.yml` - the shared mutation gate in diff mode.
  FileOperation mutationWorkflow() => _ciFile('.github/workflows/mutation.yml');

  /// `scripts/local_ci.sh` - the local adapter over `zuraffa_ci:local_ci`.
  FileOperation localCiScript() => _ciFile('scripts/local_ci.sh');

  /// One file of the shared zci caller set, so this workspace and the other
  /// scaffolds emit byte-identical automation.
  FileOperation _ciFile(String path) {
    final file = ciScaffoldFiles(CiProfile.federatedPlugin)
        .firstWhere((file) => file.path == path);
    return _text(file.path, file.content);
  }

  // Helpers
  // ---------------------------------------------------------------------------

  /// A non-Dart file operation.
  static FileOperation _text(String path, String content) =>
      FileOperation.create(path: path, content: content);

  /// YAML lines with a trailing newline.
  static String _yaml(List<String> lines) => '${lines.join('\n')}\n';

  /// A YAML double-quoted scalar, escaping `\` and `"` so any description
  /// survives a round-trip through a YAML parser (issue #2159).
  static String _quoted(String value) {
    final escaped = value.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
    return '"$escaped"';
  }
}
