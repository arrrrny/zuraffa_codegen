/// The `zfa app` subcommand (zuraffa_codegen#234, work item W5).
///
/// Reads the consumer application manifest `.zfa.json` and writes the
/// composition `AppCompositionFactory` plans: the bootstrap, the barrel, the
/// v8 pubspec and the smoke test. The command is a pure function of the
/// manifest and the tree, so it is exercised end-to-end against temp
/// directories.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../app/app_composition_factory.dart';
import '../app/app_manifest.dart';
import '../app/pubspec_merge.dart';
import 'cli_runner.dart';
import 'exit_protocol.dart';

/// The manifest file name the command reads.
const String appManifestFileName = '.zfa.json';

/// Builds the `app` command.
CliCommand appCommand() => CliCommand(
  name: 'app',
  usage: 'compose an application from .zfa.json (--dry-run to plan only)',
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
    ..addFlag('json', negatable: false, help: 'print the plan as JSON'),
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
    final root = context.cwd ?? CliRunner.defaultCwd();
    final manifestFile = File(p.join(root, appManifestFileName));
    if (!manifestFile.existsSync()) {
      context.stderr
        ..writeln('no $appManifestFileName in "$root"')
        ..writeln(
          ExitProtocol.fixLine(
            'write $appManifestFileName with an "app" object, or run '
            '`zfa init <app>` first',
          ),
        );
      return ExitProtocol.usage;
    }

    final AppManifest manifest;
    try {
      manifest = AppManifest.parse(
        jsonDecode(manifestFile.readAsStringSync()),
        source: appManifestFileName,
      );
    } on FormatException catch (error) {
      context.stderr
        ..writeln(error.message)
        ..writeln(ExitProtocol.fixLine('fix $appManifestFileName and re-run'));
      return ExitProtocol.usage;
    }

    final composition = const AppCompositionFactory().emit(manifest);
    final planned = composition.operations.map((operation) => operation.path);

    if (json) {
      context.stdout.writeln(
        jsonEncode({
          'app': manifest.name,
          'persistence': manifest.persistence.name,
          'files': planned.toList()..sort(),
          'dryRun': dryRun,
        }),
      );
    } else {
      context.stdout.writeln(
        '${dryRun ? 'would compose' : 'composing'} ${manifest.name} '
        '(${manifest.persistence.name}):',
      );
      for (final path in planned) {
        context.stdout.writeln('  $path');
      }
    }
    if (dryRun) return ExitProtocol.success;

    final existing = [
      for (final operation in composition.operations)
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
    for (final operation in composition.operations) {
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
      'wrote ${composition.operations.length} files; next: dart pub get && '
      'dart test test/app_smoke_test.dart',
    );
    return ExitProtocol.success;
  },
);
