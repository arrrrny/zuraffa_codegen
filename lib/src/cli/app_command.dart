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
    final root = context.cwd ?? CliRunner.defaultCwd();
    final manifestFile = File(p.join(root, appManifestFileName));
    if (!manifestFile.existsSync()) {
      context.stderr
        ..writeln('no $appManifestFileName in "$root"')
        ..writeln(
          ExitProtocol.fixLine(
            'write $appManifestFileName with an "app" or "package" object, '
            'or run `zfa init <app>` first',
          ),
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
      context.stderr
        ..writeln('$appManifestFileName: ${error.message}')
        ..writeln(ExitProtocol.fixLine('fix $appManifestFileName and re-run'));
      return ExitProtocol.usage;
    }

    if (!ZfaJsonMigration.isV8(document)) {
      if (!migrate) {
        context.stderr
          ..writeln(
            '$appManifestFileName is a v7 project-defaults document, '
            'not a v8 manifest',
          )
          ..writeln(
            ExitProtocol.fixLine(
              're-run with --migrate to upgrade it '
              '(v7 "plugins.defaults" -> v8 "app.plugins"/"package")',
            ),
          );
        return ExitProtocol.usage;
      }
      final projectName = _pubspecName(root);
      if (projectName == null) {
        context.stderr
          ..writeln(
            'cannot migrate $appManifestFileName: no "name" in pubspec.yaml',
          )
          ..writeln(
            ExitProtocol.fixLine(
              'add a "name:" to pubspec.yaml, or write a v8 manifest by hand',
            ),
          );
        return ExitProtocol.usage;
      }
      document = ZfaJsonMigration(
        name: projectName,
        packageMode: packageMode,
      ).migrate(document);
      if (!dryRun) {
        manifestFile.writeAsStringSync(
          const JsonEncoder.withIndent('  ').convert(document),
        );
      }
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
      context.stderr
        ..writeln(error.message)
        ..writeln(ExitProtocol.fixLine('fix $appManifestFileName and re-run'));
      return ExitProtocol.usage;
    }

    final planned = operations.map((operation) => operation.path);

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

    final existing = [
      for (final operation in operations)
        if (File(p.join(root, operation.path)).existsSync()) operation.path,
    ];
    if (existing.isNotEmpty && !force) {
      context.stderr
        ..writeln(
          'refusing to overwrite existing files: ${existing.join(', ')}',
        )
        ..writeln(
          ExitProtocol.fixLine('re-run with --force to overwrite them'),
        );
      return ExitProtocol.conflict;
    }

    // Plan every write before writing any: a pubspec the merge cannot edit
    // leaves the tree untouched instead of half-composed.
    final writes = <(String, String)>[];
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
          context.stderr
            ..writeln(error.message)
            ..writeln(
              ExitProtocol.fixLine(
                'rewrite the pubspec section as a block mapping and re-run',
              ),
            );
          return ExitProtocol.conflict;
        }
      }
      writes.add((operation.path, content));
    }
    for (final (path, content) in writes) {
      final target = File(p.join(root, path));
      target.parent.createSync(recursive: true);
      target.writeAsStringSync(content);
    }
    context.stdout.writeln(
      packageModeId == null
          ? 'wrote ${operations.length} files; next: dart pub get && '
                'dart test test/app_smoke_test.dart'
          : 'wrote ${operations.length} files; next: dart pub get',
    );
    return ExitProtocol.success;
  },
);

/// The `name` a pubspec.yaml at [root] declares, or `null` when the file is
/// absent, unreadable, or carries no string name.
String? _pubspecName(String root) {
  final pubspec = File(p.join(root, 'pubspec.yaml'));
  if (!pubspec.existsSync()) return null;
  final match = RegExp(
    r'^name:\s*([A-Za-z0-9_]+)\s*$',
    multiLine: true,
  ).firstMatch(pubspec.readAsStringSync());
  return match?.group(1);
}
