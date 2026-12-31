/// The `zfa plugin` command family (zuraffa_codegen#751).
///
/// `create` emits a complete federated plugin workspace from a
/// [FederatedPluginSpec]; `verify` proves an existing workspace clean with the
/// `ZFA019` audit; `ci` re-emits the launch automation (workflow, SIP scripts,
/// hooksman hooks, mutation scope) of a workspace it did not create in this
/// process. All three are pure functions of their arguments and the tree they
/// read, so they are exercised end-to-end against temp directories.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';

import 'scaffold.dart' show isValidAppName;

import 'package:zuraffa_codegen/src/core/context/file_system.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_plugin_spec.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_workspace_emitter.dart';
import 'package:zuraffa_codegen/src/plugins/federated/federated_workspace_reader.dart';
import 'package:zuraffa_codegen/src/proof/boundary_hygiene_auditor.dart';
import 'package:zuraffa_codegen/src/proof/federated_plugin_audit.dart';

const _usage =
    'usage: zfa plugin <create|verify|ci> [--name <plugin>] '
    '[--platforms android,ios] [--flutter|--no-flutter] [--output <dir>]';

/// Builds the `plugin` command.
///
/// [root] overrides the working directory (used by tests); when omitted the
/// global `-C` directory or the process cwd is used.
CliCommand pluginCommand({String? root}) => CliCommand(
  name: 'plugin',
  usage: 'create, verify or harden a federated plugin workspace',
  execute: (results, context) async {
    context.stdout.writeln(_usage);
    return ExitProtocol.success;
  },
  children: [_createCommand(root), _verifyCommand(root), _ciCommand(root)],
);

CliCommand _createCommand(String? root) => CliCommand(
  name: 'create',
  usage: 'emit a complete federated plugin workspace',
  configure: (parser) => parser
    ..addOption('name', help: 'the plugin name, e.g. share')
    ..addOption('org', help: 'the native organization (default com.example)')
    ..addMultiOption(
      'platforms',
      help: 'comma-separated platforms (${_platformVocabulary()})',
    )
    ..addFlag(
      'flutter',
      defaultsTo: true,
      help: 'emit a Flutter plugin (default) or a pure-Dart one',
    )
    ..addOption('version', help: 'the lockstep member version')
    ..addOption('output', help: 'the workspace root to write (default: cwd)')
    ..addFlag('dry-run', negatable: false, help: 'print the paths, write none')
    ..addFlag('force', negatable: false, help: 'overwrite existing files'),
  execute: (results, context) async {
    final name = results['name'] as String?;
    if (name == null || name.trim().isEmpty) {
      throw CliUsageException('plugin create needs --name <plugin>');
    }
    final trimmed = name.trim();
    if (!isValidAppName(trimmed)) {
      throw CliUsageException(
        'plugin create --name "$trimmed" is not a valid package name '
        '(expected a Dart identifier, e.g. share or my_app)',
      );
    }
    final spec = FederatedPluginSpec(
      name: trimmed,
      org: (results['org'] as String?) ?? 'com.example',
      platforms: _parsePlatforms(results['platforms'] as List<String>),
      flutter: results['flutter'] as bool,
      version:
          (results['version'] as String?) ?? FederatedPluginSpec.defaultVersion,
    );
    // Resolve an explicit relative --output against the run context (-C or the
    // test root), never the process cwd (issue #2217).
    final base = root ?? context.cwd ?? Directory.current.path;
    final output = _resolvePathOption(results['output'] as String?, base);
    final plan = FederatedWorkspaceEmitter(spec: spec).plan();
    return _write(
      plan,
      output: output,
      dryRun: results['dry-run'] as bool,
      force: results['force'] as bool,
      context: context,
      summary:
          'Emitted ${plan.length} files for ${spec.packageName} '
          '(${spec.memberDirectories.length} packages).',
    );
  },
);

CliCommand _verifyCommand(String? root) => CliCommand(
  name: 'verify',
  usage: 'prove a federated plugin workspace against ZFA019',
  configure: (parser) => parser
    ..addOption('root', help: 'the workspace root (default: cwd)')
    ..addFlag('json', negatable: false, help: 'print the findings as JSON'),
  execute: (results, context) async {
    // Resolve an explicit relative --root against the run context (-C or the
    // test root), never the process cwd (issue #2217).
    final base = root ?? context.cwd ?? Directory.current.path;
    final workspaceRoot = _resolvePathOption(results['root'] as String?, base);
    if (!Directory(workspaceRoot).existsSync()) {
      throw CliUsageException('no directory at "$workspaceRoot"');
    }
    final findings = FederatedPluginAudit(root: workspaceRoot).findings();
    if (results['json'] as bool) {
      context.stdout.writeln(
        jsonEncode([
          for (final finding in findings)
            {
              'code': BoundaryRule.federatedPluginHygiene.code,
              'path': finding.path,
              'message': finding.message,
            },
        ]),
      );
    } else if (findings.isEmpty) {
      context.stdout.writeln('ZFA019 clean: $workspaceRoot');
    } else {
      for (final finding in findings) {
        context.stdout.writeln(
          '${BoundaryRule.federatedPluginHygiene.code} ${finding.path}: '
          '${finding.message}',
        );
        context.stdout.writeln(
          ExitProtocol.fixLine(BoundaryRule.federatedPluginHygiene.fixHint),
        );
      }
    }
    return findings.isEmpty ? ExitProtocol.success : ExitProtocol.failure;
  },
);

CliCommand _ciCommand(String? root) => CliCommand(
  name: 'ci',
  usage: 're-emit the launch CI, scripts and hooks of a workspace',
  configure: (parser) => parser
    ..addOption('root', help: 'the workspace root (default: cwd)')
    ..addFlag('dry-run', negatable: false, help: 'print the paths, write none')
    ..addFlag('force', negatable: false, help: 'overwrite existing files'),
  execute: (results, context) async {
    // Resolve an explicit relative --root against the run context (-C or the
    // test root), never the process cwd (issue #2217).
    final base = root ?? context.cwd ?? Directory.current.path;
    final workspaceRoot = _resolvePathOption(results['root'] as String?, base);
    final spec = const FederatedWorkspaceReader().read(workspaceRoot);
    if (spec == null) {
      throw CliUsageException(
        'no federated plugin workspace at "$workspaceRoot": expected a '
        'packages/<name>_platform_interface member',
      );
    }
    final plan = FederatedWorkspaceEmitter(spec: spec).ciFiles();
    return _write(
      plan,
      output: workspaceRoot,
      dryRun: results['dry-run'] as bool,
      force: results['force'] as bool,
      context: context,
      summary:
          'Refreshed ${plan.length} automation files for ${spec.packageName}.',
    );
  },
);

/// Resolves an explicit relative path option against [base] (the run
/// context: `-C` or the test root); absolute paths pass through. The process
/// cwd is never the base (issue #2217).
String _resolvePathOption(String? explicit, String base) {
  if (explicit == null) return base;
  return p.isAbsolute(explicit) ? explicit : p.join(base, explicit);
}

/// Writes [plan] under [output], refusing to clobber without [force], and
/// reports through [context].
Future<int> _write(
  List<FileOperation> plan, {
  required String output,
  required bool dryRun,
  required bool force,
  required CliRunContext context,
  required String summary,
}) async {
  final fileSystem = FileSystem.create(root: output);
  final conflicts = [
    for (final operation in plan)
      if (fileSystem.existsSync(operation.path)) operation.path,
  ];
  if (!dryRun && conflicts.isNotEmpty && !force) {
    context.stderr
      ..writeln('${conflicts.length} file(s) already exist under $output:')
      ..writeln(conflicts.map((path) => '  $path').join('\n'))
      ..writeln(ExitProtocol.fixLine('pass --force to overwrite'));
    return ExitProtocol.failure;
  }
  for (final operation in plan) {
    if (dryRun) {
      context.stdout.writeln('would write ${p.join(output, operation.path)}');
      continue;
    }
    await fileSystem.write(operation.path, operation.content!);
  }
  if (!dryRun) context.stdout.writeln(summary);
  return ExitProtocol.success;
}

/// The accepted platform vocabulary, for help text and parsing.
String _platformVocabulary() =>
    FederatedPlatform.values.map((platform) => platform.wireName).join(', ');

/// Every platform named by the repeated/comma-separated `--platforms` values.
List<FederatedPlatform> _parsePlatforms(List<String> values) {
  if (values.isEmpty) {
    return const [FederatedPlatform.android, FederatedPlatform.ios];
  }
  final platforms = <FederatedPlatform>[];
  for (final value in values) {
    for (final token in value.split(',')) {
      final name = token.trim();
      if (name.isEmpty) continue;
      FederatedPlatform? platform;
      for (final candidate in FederatedPlatform.values) {
        if (candidate.wireName == name) platform = candidate;
      }
      if (platform == null) {
        throw CliUsageException(
          'unknown platform "$name" (expected one of: ${_platformVocabulary()})',
        );
      }
      if (!platforms.contains(platform)) {
        platforms.add(platform);
      }
    }
  }
  if (platforms.isEmpty) {
    throw CliUsageException('--platforms named no platform');
  }
  return platforms;
}
