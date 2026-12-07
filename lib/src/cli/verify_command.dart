/// The `zfa verify` subcommand (issue #62).
///
/// The gate `zfa init` promises an app passes: `dart pub get` + `dart analyze`
/// + `dart test` in the target project, mapped onto the [ExitProtocol]. The
/// command is the executable form of the issue's acceptance criterion —
/// "Generated app compiles and passes zfa verify".
library;

import 'dart:io';

import 'package:path/path.dart' as p;

import 'cli_runner.dart';
import 'strict_args.dart';
import 'binary_staleness.dart';
import 'exit_protocol.dart';
import 'process_manager.dart';

/// Builds the `verify` command.
///
/// [processManager] defaults to [kLocalZfaProcessManager]; a test injects its
/// own [ZfaProcessManager] so it never invokes the real Dart toolchain.
CliCommand verifyCommand({ZfaProcessManager? processManager}) {
  final processes = processManager ?? kLocalZfaProcessManager;
  return CliCommand(
    name: 'verify',
    usage: 'gate a project: dart pub get + analyze + test',
    run: (args, context) async => _run(args, context, processes),
  );
}

Future<int> _run(
  List<String> args,
  CliRunContext context,
  ZfaProcessManager processes,
) async {
  rejectUnknownFlags(args, allowed: const {'--help', '-h'});
  if (args.contains('--help') || args.contains('-h')) {
    context.stdout.writeln('usage: zfa verify [-C <project>]');
    return ExitProtocol.success;
  }
  final base = context.cwd ?? CliRunner.defaultCwd();
  final pubspec = File(p.join(base, 'pubspec.yaml'));
  if (!pubspec.existsSync()) {
    context.stderr
      ..writeln('no pubspec.yaml in "$base"')
      ..writeln(
        ExitProtocol.fixLine(
          'run `zfa init <app>` first, or pass -C <project>',
        ),
      );
    return ExitProtocol.usage;
  }

  final dart = resolveDartExecutable();
  final steps = <List<String>>[
    ['pub', 'get'],
    ['analyze'],
    ['test'],
  ];

  final out = context.stdout;
  out.writeln('verify ${p.basename(base)}');
  for (final step in steps) {
    out.writeln('  dart ${step.join(' ')}');
    final result = await processes.run(
      dart,
      step,
      workingDirectory: base,
    );
    if (result.exitCode != 0) {
      context.stderr.writeln(
        '`dart ${step.join(' ')}` failed (exit ${result.exitCode})',
      );
      final stepOut = result.stdout;
      final stepErr = result.stderr;
      if (stepOut.isNotEmpty) {
        context.stderr.writeln(stepOut);
      }
      if (stepErr.isNotEmpty) {
        context.stderr.writeln(stepErr);
      }
      context.stderr.writeln(
        ExitProtocol.fixLine('fix the failing step above and re-run'),
      );
      return ExitProtocol.failure;
    }
  }
  out.writeln('verify passed');
  return ExitProtocol.success;
}

/// Resolves the real `dart` executable to drive `verify`.
///
/// [Platform.resolvedExecutable] is the *running* executable — when `zfa` is
/// installed as a compiled binary that is `zfa`, not `dart`, so spawning it
/// with `pub`/`analyze`/`test` would fail. Resolve the VM's `dart` instead:
/// the running executable when it is already a VM shape ([isVmExecutableName]),
/// otherwise `dart` from `FLUTTER_ROOT`/PATH, falling back to the VM name.
String resolveDartExecutable() {
  final resolved = Platform.resolvedExecutable;
  if (isVmExecutableName(p.basename(resolved))) return resolved;
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null && flutterRoot.isNotEmpty) {
    final candidate = p.join(flutterRoot, 'bin', 'dart');
    if (File(candidate).existsSync()) return candidate;
    final cache = p.join(
      flutterRoot,
      'bin',
      'cache',
      'dart-sdk',
      'bin',
      'dart',
    );
    if (File(cache).existsSync()) return cache;
  }
  return 'dart';
}
