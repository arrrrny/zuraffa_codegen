/// The `zfa app` subcommand (zuraffa_codegen#234, work item W5).
///
/// Reads the consumer manifest `.zfa.json` and writes what the matching
/// composition plans:
///
/// - an application manifest (`{"app": …}`) writes the composition
///   [AppCompositionFactory] plans: the bootstrap, the barrel, the v8 pubspec
///   and the smoke test;
/// - a package manifest (`{"package": …}`) writes the [PackagePlugin] scaffold
///   (zuraffa_codegen#589);
/// - a v7 project-defaults document is upgraded first with `--migrate`.
///
/// The command is a pure function of the manifest and the tree, so it is
/// exercised end-to-end against temp directories.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../app/app_composition_factory.dart';
import '../app/app_manifest.dart';
import '../app/pubspec_merge.dart';
import '../app/zfa_json.dart';
import '../core/context/file_system.dart';
import '../core/generation/generation_context.dart';
import '../core/transaction/file_operation.dart';
import '../plugins/package/package_plugin.dart';
import 'cli_runner.dart';
import 'exit_protocol.dart';
import 'proof_header_skew.dart';

/// The manifest file name the command reads.
const String appManifestFileName = '.zfa.json';

/// Builds the `app` command.
CliCommand appCommand() => CliCommand(
  name: 'app',
  usage:
      'compose an application or package from .zfa.json '
      '(--dry-run to plan only)',
  configure: (parser) => parser
    ..addFlag(
      'dry-run',
      negatable: false,
      help: 'print the planned files, write nothing',
    )
    ..addFlag(
      'force',
      negatable: false,
      help: 'compose over files that already exist (pubspec.yaml is merged)',
    )
    ..addFlag('json', negatable: false, help: 'print the plan as JSON')
    ..addFlag(
      'migrate',
      negatable: false,
      help: 'upgrade a v7 project-defaults .zfa.json to the v8 shape first',
    )
    ..addFlag(
      'package',
      negatable: false,
      help: 'migrate into package mode ({"package": …})',
    ),
  acceptsPositionals: true,
  execute: (results, context) async {
    if (results.rest.isNotEmpty) {
      throw CliUsageException(
        'app takes no positional arguments, got "${results.rest.first}"',
      );
    }

    final dryRun = results['dry-run'] as bool;
    final force = results['force'] as bool;
    final json = results['json'] as bool;
    final migrate = results['migrate'] as bool;
    final packageMode = results['package'] as bool;

    /// A failed run: the human text goes to stderr and, with `--json`, one JSON
    /// envelope goes to stdout so stdout stays machine-parseable
    /// (zuraffa_codegen#2050). Never prose on stdout.
    void jsonFailure(String error, String fix, int exitCode) {
      context.stderr
        ..writeln(error)
        ..writeln(ExitProtocol.fixLine(fix));
      if (json) {
        context.stdout.writeln(
          jsonEncode({'error': error, 'fix': fix, 'exitCode': exitCode}),
        );
      }
    }

    final root = context.cwd ?? CliRunner.defaultCwd();
    final manifestFile = File(p.join(root, appManifestFileName));
    if (!manifestFile.existsSync()) {
      jsonFailure(
        'no $appManifestFileName in "$root"',
        'write $appManifestFileName with an "app" or "package" object, '
            'or run `zfa init <app>` first',
        ExitProtocol.usage,
      );
      return ExitProtocol.usage;
    }

    Map<String, Object?> document;
    try {
      final decoded = jsonDecode(manifestFile.readAsStringSync());
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('the document root must be a JSON object');
      }
      document = decoded;
    } on FormatException catch (error) {
      jsonFailure(
        '$appManifestFileName: ${error.message}',
        'fix $appManifestFileName and re-run',
        ExitProtocol.usage,
      );
      return ExitProtocol.usage;
    }

    // A v7 document is upgraded in memory first: the rewrite lands only after
    // every conflict and merge check below passes, so a refused run leaves the
    // v7 manifest on disk (#2181).
    var migrated = false;
    if (!ZfaJsonMigration.isV8(document)) {
      if (!migrate) {
        jsonFailure(
          '$appManifestFileName is a v7 project-defaults document, '
              'not a v8 manifest',
          're-run with --migrate to upgrade it '
              '(v7 "plugins.defaults" -> v8 "app.plugins"/"package")',
          ExitProtocol.usage,
        );
        return ExitProtocol.usage;
      }
      final projectName = _pubspecName(root);
      if (projectName == null) {
        jsonFailure(
          'cannot migrate $appManifestFileName: no "name" in pubspec.yaml',
          'add a "name:" to pubspec.yaml, or write a v8 manifest by hand',
          ExitProtocol.usage,
        );
        return ExitProtocol.usage;
      }
      document = ZfaJsonMigration(
        name: projectName,
        packageMode: packageMode,
      ).migrate(document);
      migrated = true;
    }

    final List<FileOperation> operations;
    final String displayName;
    final String? persistence;
    final String? packageModeId;
    try {
      if (document.containsKey('app') && document.containsKey('package')) {
        throw const FormatException(
          'the manifest declares both "app" and "package"; keep exactly one',
        );
      }
      if (document.containsKey('package')) {
        final package = packageManifestFromJson(
          document,
          source: appManifestFileName,
        );
        final plan =
            await PackagePlugin(
              package: PackageSpec(name: package.name, mode: package.mode),
            ).plan(
              GenerationContext.create(
                root: root,
                fileSystem: FileSystem.create(root: root),
              ),
            );
        operations = plan.operations;
        displayName = package.name;
        persistence = null;
        packageModeId = package.mode;
      } else {
        final manifest = AppManifest.parse(
          document,
          source: appManifestFileName,
        );
        // The tree decides what the emission may import and which kernel its
        // proof headers must name: a composed app's pubspec.lock is the
        // resolution its own analyze/manifest gates read back.
        final pubspec = File(p.join(root, 'pubspec.yaml'));
        operations = const AppCompositionFactory()
            .emit(
              manifest,
              coreVersion: lockedCoreVersion(root),
              declaredDependencies: pubspec.existsSync()
                  ? declaredDependencies(pubspec.readAsStringSync())
                  : const <String>{},
            )
            .operations;
        displayName = manifest.name;
        persistence = manifest.persistence.name;
        packageModeId = null;
      }
    } on FormatException catch (error) {
      jsonFailure(
        error.message,
        'fix $appManifestFileName and re-run',
        ExitProtocol.usage,
      );
      return ExitProtocol.usage;
    }

    final planned = operations.map((operation) => operation.path);

    final existing = [
      for (final operation in operations)
        if (File(p.join(root, operation.path)).existsSync()) operation.path,
    ];
    final conflict = !dryRun && existing.isNotEmpty && !force;

    if (conflict) {
      // Refuse before any plan on stdout or disk write (#2181): the migrated
      // manifest rewrite and the plan report both wait for this check and for
      // the pubspec merge below to pass.
      if (json) {
        // One JSON envelope replaces the plan on stdout (#2050): a conflict
        // never prints a plan next to its error.
        context.stdout.writeln(
          jsonEncode({
            'error':
                'refusing to overwrite existing files: ${existing.join(', ')}',
            'fix': 're-run with --force to overwrite them',
            'exitCode': ExitProtocol.conflict,
          }),
        );
      } else {
        jsonFailure(
          'refusing to overwrite existing files: ${existing.join(', ')}',
          're-run with --force to overwrite them',
          ExitProtocol.conflict,
        );
      }
      return ExitProtocol.conflict;
    }

    // Compute every write (the pubspec merge included) before reporting, so a
    // run that refuses prints no plan and touches no disk (#2181). The merge is
    // pure — it reads the existing pubspec and composes content, writing
    // nothing — so a refusal replaces the plan on stdout with one envelope
    // (#2050). The dry run skips it: it never merges today.
    final writes = <(String, String)>[];
    if (!dryRun) {
      for (final operation in operations) {
        final target = File(p.join(root, operation.path));
        var content = operation.content!;
        if (operation.path == 'pubspec.yaml' && target.existsSync()) {
          try {
            content = mergeAppPubspec(
              existing: target.readAsStringSync(),
              composed: content,
            );
          } on FormatException catch (error) {
            jsonFailure(
              error.message,
              'rewrite the pubspec section as a block mapping and re-run',
              ExitProtocol.conflict,
            );
            return ExitProtocol.conflict;
          }
        }
        writes.add((operation.path, content));
      }
    }

    // Every check passed: report the plan (#2050 keeps --json to one document),
    // then write — a dry run writes nothing and so never reaches here.
    if (json) {
      context.stdout.writeln(
        jsonEncode(
          packageModeId == null
              ? {
                  'app': displayName,
                  'persistence': persistence,
                  'files': planned.toList()..sort(),
                  'dryRun': dryRun,
                }
              : {
                  'package': displayName,
                  'mode': packageModeId,
                  'files': planned.toList()..sort(),
                  'dryRun': dryRun,
                },
        ),
      );
    } else {
      final detail = packageModeId == null
          ? ' ($persistence)'
          : ' (package: $packageModeId)';
      context.stdout.writeln(
        '${dryRun ? 'would compose' : 'composing'} $displayName$detail:',
      );
      for (final path in planned) {
        context.stdout.writeln('  $path');
      }
    }
    if (dryRun) return ExitProtocol.success;

    final allWrites = <(String, String)>[
      if (migrated)
        (
          appManifestFileName,
          const JsonEncoder.withIndent('  ').convert(document),
        ),
      ...writes,
    ];
    for (final (path, content) in allWrites) {
      final target = File(p.join(root, path));
      target.parent.createSync(recursive: true);
      target.writeAsStringSync(content);
    }
    if (!json) {
      context.stdout.writeln(
        packageModeId == null
            ? 'wrote ${allWrites.length} files; next: dart pub get && '
                  'dart test test/app_smoke_test.dart'
            : 'wrote ${allWrites.length} files; next: dart pub get',
      );
    }
    return ExitProtocol.success;
  },
);

/// The `name` a pubspec.yaml at [root] declares, or `null` when the file is
/// absent, unreadable, invalid, or carries no string name.
///
/// Parsed as YAML so a quoted or trailing-commented value (`name: "app"`,
/// `name: app # note`) resolves — the regex form rejected both (#2181).
String? _pubspecName(String root) {
  final pubspec = File(p.join(root, 'pubspec.yaml'));
  if (!pubspec.existsSync()) return null;
  try {
    final decoded = loadYaml(pubspec.readAsStringSync());
    if (decoded is YamlMap && decoded['name'] is String) {
      return decoded['name'] as String;
    }
  } on YamlException {
    return null;
  }
  return null;
}
