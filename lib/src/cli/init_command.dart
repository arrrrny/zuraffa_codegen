/// The `zfa init <app> [--with-flutter]` subcommand (issue #62).
///
/// Scaffolds a compiling, `zfa verify`-clean starter app plus a
/// `ZfaProofHarness` test into a fresh directory. The command never clobbers
/// an existing non-empty target: a populated directory is a conflict, not a
/// reason to overwrite the operator's work.
library;

import 'dart:io';

import 'package:path/path.dart' as p;

import 'cli_runner.dart';
import 'exit_protocol.dart';
import 'scaffold.dart';

/// Builds the `init` command.
CliCommand initCommand() => CliCommand(
  name: 'init',
  usage: 'scaffold a starter app: init <app> [--with-flutter]',
  run: (args, context) async => _run(args, context),
);

Future<int> _run(List<String> args, CliRunContext context) async {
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

  final out = context.stdout;
  out.writeln('scaffolded $appName${withFlutter ? ' (flutter)' : ''}:');
  for (final file in files) {
    out.writeln('  $appName/${file.path}');
  }
  out.writeln();
  out.writeln('next: cd $appName && dart pub get && zfa verify');
  return ExitProtocol.success;
}
