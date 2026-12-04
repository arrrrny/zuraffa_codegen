/// The CLI entry kernel: parse, run, map failures onto the exit protocol.
///
/// [CliRunner] owns the three things every `zfa` subcommand must get right —
/// argument grammar, a single error funnel, and the exit code — so a
/// subcommand cannot invent its own. The staleness probe is wired in here
/// because it must run before ANY command dispatches: an operator debugging
/// with a stale installed binary must be told so once, up front.
library;

import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'binary_staleness.dart';
import 'exit_protocol.dart';
import 'version_command.dart';

/// One `zfa` invocation: the command name and its arguments.
class CliInvocation {
  const CliInvocation({required this.command, this.args = const []});

  /// The subcommand being run (`make`, `entity`, …), or `help`.
  final String command;

  /// Everything after the subcommand.
  final List<String> args;

  /// Splits argv into a command and its arguments, defaulting to `help`.
  factory CliInvocation.parse(List<String> argv) {
    if (argv.isEmpty) return const CliInvocation(command: 'help');
    return CliInvocation(command: argv.first, args: argv.sublist(1));
  }
}

/// A subcommand: a name, a usage line, and a body returning an exit code.
class CliCommand {
  const CliCommand({
    required this.name,
    required this.usage,
    required this.run,
  });

  /// The token that selects this command.
  final String name;

  /// The one-line usage text printed by `help`.
  final String usage;

  /// The body. Returns a [ExitProtocol] code.
  final Future<int> Function(List<String> args, CliRunContext context) run;
}

/// What a command body is handed.
class CliRunContext {
  const CliRunContext({required this.stdout, required this.stderr, this.cwd});

  final StringSink stdout;
  final StringSink stderr;

  /// The effective working directory, when one was supplied with `-C`.
  final String? cwd;
}

/// Registers commands and runs exactly one of them.
class CliRunner {
  CliRunner({
    BinaryStaleness? staleness,
    Map<String, String>? environment,
    bool handleVersionFlag = false,
  }) : _staleness = staleness ?? BinaryStaleness(),
       _environment = environment ?? Platform.environment,
       _handleVersionFlag = handleVersionFlag;

  /// A runner that also answers `zfa --version` / `-v` (issue #130).
  ///
  /// The version flag is handled before command dispatch so it works with no
  /// subcommand registered, the way an operator expects `zfa --version` to.
  CliRunner.withVersionFlag({Map<String, String>? environment})
    : this(environment: environment, handleVersionFlag: true);

  final bool _handleVersionFlag;

  final BinaryStaleness _staleness;
  final Map<String, String> _environment;
  final Map<String, CliCommand> _commands = {};

  /// Adds [command]; a duplicate name replaces the earlier registration only
  /// on an exact-name collision, which is a programming error and throws.
  void add(CliCommand command) {
    if (_commands.containsKey(command.name)) {
      throw ArgumentError('command "${command.name}" registered twice');
    }
    _commands[command.name] = command;
  }

  /// Adds every command in [commands].
  void addAll(Iterable<CliCommand> commands) => commands.forEach(add);

  /// The registered command names, sorted, for `help`.
  List<String> get commandNames => _commands.keys.toList()..sort();

  /// The `-C <dir>` override from [args], with the flag removed.
  ///
  /// A `-C` with no directory after it is a grammar error: it is reported as
  /// a [CliUsageException] rather than left in the arguments for the
  /// subcommand to misinterpret.
  ({String? cwd, List<String> args}) _extractCwd(List<String> args) {
    for (var i = 0; i < args.length; i++) {
      final arg = args[i];
      if (arg == '-C') {
        if (i + 1 >= args.length) {
          throw CliUsageException('missing directory after -C');
        }
        return (cwd: args[i + 1], args: [...args]..removeRange(i, i + 2));
      }
      if (arg.startsWith('-C') && arg.length > 2) {
        return (cwd: arg.substring(2), args: [...args]..removeAt(i));
      }
    }
    return (cwd: null, args: args);
  }

  /// Runs [argv] and returns the process exit code.
  ///
  /// Never throws: every failure — usage, runtime, drift — is mapped onto
  /// [ExitProtocol] and reported on stderr with its `--> fix:` line.
  Future<int> run(List<String> argv, {StringSink? out, StringSink? err}) async {
    final stdoutSink = out ?? stdout;
    final stderrSink = err ?? stderr;
    final ({String? cwd, List<String> args}) extracted;
    try {
      extracted = _extractCwd(argv);
    } on CliUsageException catch (error) {
      stderrSink
        ..writeln(error.message)
        ..writeln(ExitProtocol.fixLine('pass a directory after -C'));
      return ExitProtocol.usage;
    }
    final invocation = CliInvocation.parse(extracted.args);

    await _warnIfStale(extracted.cwd, stderrSink);

    if (_handleVersionFlag &&
        (invocation.command == '--version' || invocation.command == '-v')) {
      // Route through the single versionCommand() builder so --version has one
      // implementation, not a parallel inline branch (issue #130 review).
      final context = CliRunContext(
        stdout: stdoutSink,
        stderr: stderrSink,
        cwd: extracted.cwd,
      );
      return ExitProtocol.canonicalize(
        await versionCommand().run(invocation.args, context),
      );
    }

    if (invocation.command == 'help' || invocation.command == '--help') {
      _printHelp(stdoutSink);
      return ExitProtocol.success;
    }

    final command = _commands[invocation.command];
    if (command == null) {
      stderrSink
        ..writeln('unknown command "${invocation.command}"')
        ..writeln(ExitProtocol.fixLine('run `zfa help` to list commands'));
      return ExitProtocol.usage;
    }

    final context = CliRunContext(
      stdout: stdoutSink,
      stderr: stderrSink,
      cwd: extracted.cwd,
    );
    try {
      return ExitProtocol.canonicalize(
        await command.run(invocation.args, context),
      );
    } on CliUsageException catch (error) {
      stderrSink
        ..writeln(error.message)
        ..writeln(ExitProtocol.fixLine('run `zfa ${command.name} --help`'));
      return ExitProtocol.usage;
    } on Object catch (error, stackTrace) {
      stderrSink
        ..writeln('$error')
        ..writeln(ExitProtocol.fixLine('see the stack trace below'))
        ..writeln(stackTrace);
      return ExitProtocol.failure;
    }
  }

  Future<void> _warnIfStale(String? cwd, StringSink err) async {
    final warning = await _staleness.warningFor(cwd: cwd);
    if (warning != null) err.writeln(warning);
  }

  void _printHelp(StringSink out) {
    out
      ..writeln('zfa — the Zuraffa v8 code generator')
      ..writeln()
      ..writeln('Usage: zfa <command> [args]')
      ..writeln()
      ..writeln('Commands:');
    for (final name in commandNames) {
      out.writeln('  ${name.padRight(10)} ${_commands[name]!.usage}');
    }
    out
      ..writeln()
      ..writeln('Exit codes:')
      ..writeln(ExitProtocol.tableDoc);
  }

  /// The environment this runner reads (the JIT hatch, timeout scale).
  Map<String, String> get environment => _environment;

  /// The cwd reported by [CliRunContext] when no `-C` was supplied.
  static String defaultCwd() => Directory.current.path;

  /// The basename of [path] — exposed so command bodies format paths the
  /// same way the runner does.
  static String basename(String path) => p.basename(path);
}

/// The invocation was grammatically wrong: the command could not run at all.
class CliUsageException implements Exception {
  CliUsageException(this.message);
  final String message;

  @override
  String toString() => 'CliUsageException: $message';
}

/// The result of a strict unknown-flag scan.
typedef FlagScan = ({List<String> positional, CliUsageException? error});

/// Scans [args] for tokens [allowedFlags] does not declare (issue #132).
///
/// Every `zfa` command must reject an unknown flag rather than silently
/// ignoring it — an ignored `--strict` is a false green. A token starting with
/// `-` that is not in [allowedFlags] (and is not a `--flag=value` form of an
/// allowed flag) yields a [CliUsageException] whose message names the bad flag;
/// the [CliRunner] funnel renders it with the per-command `--> fix:` line and
/// exit `2`. Non-flag tokens are returned as [FlagScan.positional].
///
/// `--help`/`-h` are always allowed; a command that handles help itself still
/// passes them through [allowedFlags] when it wants them in the positional set.
FlagScan scanFlags(List<String> args, Set<String> allowedFlags) {
  final positional = <String>[];
  for (final arg in args) {
    if (arg == '--help' || arg == '-h') {
      positional.add(arg);
      continue;
    }
    if (arg.startsWith('-')) {
      final eq = arg.indexOf('=');
      final name = eq < 0 ? arg : arg.substring(0, eq);
      if (!allowedFlags.contains(name)) {
        return (
          positional: positional,
          error: CliUsageException('unknown flag "$arg"'),
        );
      }
      positional.add(arg);
      continue;
    }
    positional.add(arg);
  }
  return (positional: positional, error: null);
}
