/// The `zfa init <app> [--with-flutter]` subcommand (issue #62; full layout #131).
///
/// Scaffolds a compiling, `zfa verify`-clean starter app into a fresh directory:
/// the project files from [scaffoldFiles], the `lib/src/domain/` feature tree
/// seeded by running `zfa make` over [seedChainYaml], and the generated zorphy
/// parts (via `dart pub get` + `dart run build_runner build`). The command never
/// clobbers an existing non-empty target: a populated directory is a conflict,
/// not a reason to overwrite the operator's work.
library;

import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as p;

import '../make/make_chain.dart';
import '../make/make_runner.dart';
import 'cli_runner.dart';
import 'exit_protocol.dart';
import 'process_manager.dart';
import 'scaffold.dart';
import 'verify_command.dart';

/// Builds the `init` command.
///
/// [processManager] defaults to [kLocalZfaProcessManager]; a test injects its
/// own [ZfaProcessManager] so the unit suite stays hermetic (no pub get /
/// build_runner).
CliCommand initCommand({ZfaProcessManager? processManager}) {
  final processes = processManager ?? kLocalZfaProcessManager;
  return CliCommand(
    name: 'init',
    usage: 'scaffold a starter app: init <app> [--with-flutter]',
    configure: (parser) => parser.addFlag(
      'with-flutter',
      negatable: false,
      help: 'add the companion Flutter package to the scaffold',
    ),
    acceptsPositionals: true,
    execute: (results, context) async => _run(results, context, processes),
  );
}

Future<int> _run(
  ArgResults results,
  CliRunContext context,
  ZfaProcessManager processes,
) async {
  final positional = results.rest;
  final withFlutter = results['with-flutter'] as bool;

  if (positional.isEmpty) {
    context.stderr
      ..writeln('missing app name')
      ..writeln(ExitProtocol.fixLine('run `zfa init <app_name>`'));
    return ExitProtocol.usage;
  }
  if (positional.length > 1) {
    context.stderr
      ..writeln('expected exactly one app name, got ${positional.length}')
      ..writeln(ExitProtocol.fixLine('run `zfa init <app_name>`'));
    return ExitProtocol.usage;
  }

  final appName = positional.single;
  if (!isValidAppName(appName)) {
    context.stderr
      ..writeln('invalid app name "$appName"')
      ..writeln(
        ExitProtocol.fixLine(
          'use a lowercase Dart package name (a-z, 0-9, _; not starting '
          'with a digit)',
        ),
      );
    return ExitProtocol.usage;
  }

  final base = context.cwd ?? CliRunner.defaultCwd();
  final appDir = Directory(p.join(base, appName));
  if (appDir.existsSync() && appDir.listSync().isNotEmpty) {
    context.stderr
      ..writeln('target directory "$appName" already exists and is not empty')
      ..writeln(
        ExitProtocol.fixLine('choose a new name or empty the directory'),
      );
    return ExitProtocol.conflict;
  }

  final files = scaffoldFiles(appName, withFlutter: withFlutter);
  for (final file in files) {
    final target = File(p.join(appDir.path, file.path));
    target.parent.createSync(recursive: true);
    target.writeAsStringSync(file.content);
  }

  // Seed the lib/src/domain/ feature tree through the SAME make path the replay
  // uses, so `zfa make --all --from chain.yaml` reproduces it byte-for-byte
  // (issue #131 acceptance).
  final seedSteps = parseChainYaml(seedChainYaml);
  final seed = await runMake(steps: seedSteps, root: appDir.path);
  if (seed.exitCode != ExitProtocol.success) {
    context.stderr
      ..writeln('failed to seed the $seedEntity feature:')
      ..writeln(seed.lines.join('\n'))
      ..writeln(ExitProtocol.fixLine('fix the seed chain and re-run'));
    return ExitProtocol.failure;
  }

  // Resolve dependencies and generate the zorphy parts so the scaffold analyzes
  // clean out of the box (issue #131: "compiles clean, including generated parts").
  //
  // A Flutter scaffold resolves its dependencies with the Flutter tool — the
  // Dart VM cannot resolve the `flutter` SDK dependency (issue #2180). The
  // build_runner step is a Dart package and stays on the Dart VM. Either way a
  // failing step's own output is relayed, not swallowed.
  for (final step in const <List<String>>[
    ['pub', 'get'],
    ['run', 'build_runner', 'build'],
  ]) {
    final executable = withFlutter && step.first == 'pub'
        ? resolveFlutterExecutable()
        : resolveDartExecutable();
    final result = await processes.run(
      executable,
      step,
      workingDirectory: appDir.path,
    );
    if (result.exitCode != 0) {
      context.stderr.writeln(
        '`${p.basename(executable)} ${step.join(' ')}` failed '
        '(exit ${result.exitCode})',
      );
      if (result.stdout.isNotEmpty) context.stderr.writeln(result.stdout);
      if (result.stderr.isNotEmpty) context.stderr.writeln(result.stderr);
      context.stderr.writeln(
        ExitProtocol.fixLine('fix the failing step above and re-run'),
      );
      return ExitProtocol.failure;
    }
  }

  final out = context.stdout;
  out.writeln('scaffolded $appName${withFlutter ? ' (flutter)' : ''}:');
  for (final file in files) {
    out.writeln('  $appName/${file.path}');
  }
  for (final operation in seed.operations) {
    out.writeln('  $appName/${operation.path}');
  }
  out.writeln();
  out.writeln('next: cd $appName && zfa make --all --from chain.yaml');
  return ExitProtocol.success;
}
