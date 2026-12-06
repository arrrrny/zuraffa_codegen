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

import 'package:path/path.dart' as p;

import '../make/make_chain.dart';
import '../make/make_runner.dart';
import 'cli_runner.dart';
import 'exit_protocol.dart';
import 'scaffold.dart';
import 'verify_command.dart';

/// Runs one external command in [workingDirectory]. Injectable so tests never
/// invoke the real Dart toolchain.
typedef InitRunner = Future<ProcessResult> Function(
  List<String> argv,
  String workingDirectory,
);

/// Builds the `init` command.
///
/// [runner] defaults to a real [Process.run]; tests pass a fake so the unit
/// suite stays hermetic (no pub get / build_runner).
CliCommand initCommand({InitRunner? runner}) {
  final run = runner ?? _defaultRunner;
  return CliCommand(
    name: 'init',
    usage: 'scaffold a starter app: init <app> [--with-flutter]',
    run: (args, context) async => _run(args, context, run),
  );
}

Future<int> _run(
  List<String> args,
  CliRunContext context,
  InitRunner run,
) async {
  final positional = <String>[];
  var withFlutter = false;
  for (final arg in args) {
    if (arg == '--with-flutter') {
      withFlutter = true;
    } else if (arg == '--help' || arg == '-h') {
      context.stdout.writeln('usage: zfa init <app_name> [--with-flutter]');
      return ExitProtocol.success;
    } else if (arg.startsWith('-')) {
      context.stderr
        ..writeln('unknown flag "$arg"')
        ..writeln(ExitProtocol.fixLine('run `zfa init --help`'));
      return ExitProtocol.usage;
    } else {
      positional.add(arg);
    }
  }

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
  for (final step in const <List<String>>[
    ['pub', 'get'],
    ['run', 'build_runner', 'build'],
  ]) {
    final result = await run(step, appDir.path);
    if (result.exitCode != 0) {
      context.stderr
        ..writeln('`dart ${step.join(' ')}` failed (exit ${result.exitCode})')
        ..writeln(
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

Future<ProcessResult> _defaultRunner(
  List<String> argv,
  String workingDirectory,
) => Process.run(
  resolveDartExecutable(),
  argv,
  workingDirectory: workingDirectory,
);
