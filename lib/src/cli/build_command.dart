/// The `zfa build` subcommand (issue #2741).
///
/// Runs build_runner over the consumer repo so its colocated `.zorphy.dart`
/// parts regenerate/update — the documented fleet workflow for generated
/// entities (`dart run build_runner build` in the consumer root, the same
/// call `scripts/verify_consumer_fixtures.sh` makes). A consumer with the
/// parts up to date exits 0 without rewriting them; a consumer without a
/// `pubspec.yaml` is a usage error, not a silent no-op.
///
/// ```bash
/// zfa build              # the current directory, or the -C directory
/// zfa build -C path/to/consumer
/// ```
library;

import 'dart:io';

import 'package:path/path.dart' as p;

import 'cli_runner.dart';
import 'exit_protocol.dart';
import 'process_manager.dart';
import 'verify_command.dart' show resolveDartExecutable;

/// Builds the `build` command.
///
/// [processManager] defaults to [kLocalZfaProcessManager]; a test injects its
/// own so it never invokes the real Dart toolchain.
CliCommand buildCommand({ZfaProcessManager? processManager}) {
  final processes = processManager ?? kLocalZfaProcessManager;
  return CliCommand(
    name: 'build',
    usage: 'run build_runner over the consumer repo (regenerate .zorphy.dart parts)',
    help:
        'Restores the generation entrypoint: runs '
        '`dart run build_runner build` in the consumer root, which regenerates '
        'or updates the colocated `.zorphy.dart` parts (and exits 0 when they '
        'are already up to date). Needs build_runner in the consumer\'s '
        'dev_dependencies, as the fleet\'s consumer fixtures ship.',
    execute: (results, context) async => _run(context, processes),
  );
}

Future<int> _run(CliRunContext context, ZfaProcessManager processes) async {
  final base = context.cwd ?? CliRunner.defaultCwd();
  final pubspec = File(p.join(base, 'pubspec.yaml'));
  if (!pubspec.existsSync()) {
    context.stderr
      ..writeln('no pubspec.yaml in "$base"')
      ..writeln(
        ExitProtocol.fixLine(
          'run `zfa build` from a consumer repo root, or pass -C <project>',
        ),
      );
    return ExitProtocol.usage;
  }

  context.stdout.writeln('build ${p.basename(base)}');
  final result = await processes.run(resolveDartExecutable(), [
    'run',
    'build_runner',
    'build',
  ], workingDirectory: base);
  if (result.exitCode != 0) {
    context.stderr.writeln(
      '`dart run build_runner build` failed (exit ${result.exitCode})',
    );
    if (result.stdout.isNotEmpty) context.stderr.writeln(result.stdout);
    if (result.stderr.isNotEmpty) context.stderr.writeln(result.stderr);
    context.stderr.writeln(
      ExitProtocol.fixLine('fix the build error above and re-run'),
    );
    return ExitProtocol.failure;
  }
  context.stdout.writeln('build passed');
  return ExitProtocol.success;
}
