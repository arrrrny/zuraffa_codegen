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
import 'cli_runner.dart';
import 'exit_protocol.dart';
import 'strict_args.dart';

/// The manifest file name the command reads.
const String appManifestFileName = '.zfa.json';

/// Builds the `app` command.
CliCommand appCommand() => CliCommand(
  name: 'app',
  usage: 'compose an application from .zfa.json (--dry-run to plan only)',
  run: (args, context) async => _run(args, context),
);

Future<int> _run(List<String> args, CliRunContext context) async {
  final positionals = rejectUnknownFlags(
    args,
    allowed: const {'--dry-run', '--force', '--json', '--help', '-h'},
  );
  if (args.contains('--help') || args.contains('-h')) {
    context.stdout
      ..writeln('usage: zfa app [--dry-run] [--force] [--json]')
      ..writeln()
      ..writeln(
        'Reads $appManifestFileName from the working directory and emits the',
      )
      ..writeln(
        'application composition: bootstrap, barrel, pubspec, smoke test.',
      )
      ..writeln('--dry-run  print the planned files, write nothing')
      ..writeln('--force    overwrite files that already exist')
      ..writeln('--json     print the plan as JSON');
    return ExitProtocol.success;
  }
  if (positionals.isNotEmpty) {
    throw CliUsageException(
      'app takes no positional arguments, got "${positionals.first}"',
    );
  }

  final dryRun = args.contains('--dry-run');
  final force = args.contains('--force');
  final json = args.contains('--json');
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
      ..writeln('refusing to overwrite existing files: ${existing.join(', ')}')
      ..writeln(ExitProtocol.fixLine('re-run with --force to overwrite them'));
    return ExitProtocol.conflict;
  }

  for (final operation in composition.operations) {
    final target = File(p.join(root, operation.path));
    target.parent.createSync(recursive: true);
    target.writeAsStringSync(operation.content!);
  }
  context.stdout.writeln(
    'wrote ${composition.operations.length} files; next: dart pub get && '
    'dart test test/app_smoke_test.dart',
  );
  return ExitProtocol.success;
}
