/// The CLI facade: process concerns around the `args`/`cli_completion` kernel.
///
/// [ZfaCommandRunner] owns the grammar, help and completion; [CliRunner] owns
/// what a process needs on top: the output sinks, the global `-C`/`--verbose`
/// extraction (accepted before or after a subcommand), the staleness probe and
/// the one error funnel mapping failures onto [ExitProtocol].
library;

import 'dart:async';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;
import 'package:stack_trace/stack_trace.dart';

import '../core/errors/zfa_misuse_error.dart';
import 'binary_staleness.dart';
import 'exit_protocol.dart';
import 'zfa_command.dart';
import 'zfa_runner.dart';

export 'zfa_command.dart' show CliCommand, CliRunContext, CliUsageException;

/// Renders the causal chain of an unexpected failure for the CLI error funnel.
///
/// A plain [StackTrace] from an async failure stops at the frame where the
/// current synchronous run started. A [Chain] links each such run to the site
/// that awaited it, so the report can name both the cause and the await.
///
/// The formatter keeps this package's frames plus the innermost frame of every
/// link (the throw site, or the site the link resumed at), and drops the core,
/// async and foreign-package machinery between them: a consumer package's own
/// stack never dominates the report. File-URI frames count as this package's
/// because the CLI entrypoint and the suites that drive it are file-based,
/// while a foreign package arrives as a `package:` URI (issue #164).
class CausalFailureFormatter {
  const CausalFailureFormatter({
    this.packageName = 'zuraffa_codegen',
    this.maxFramesPerLink = 4,
  });

  /// The package whose frames are kept; all others are folded away.
  final String packageName;

  /// The most frames one link may print in the default (terse) mode.
  final int maxFramesPerLink;

  /// Renders [stackTrace], or `null` when no frame survives.
  ///
  /// [verbose] removes the per-link cap; the default keeps each link to
  /// [maxFramesPerLink] frames so one headline plus the chain stays readable.
  String? format(StackTrace stackTrace, {bool verbose = false}) {
    final chain = Chain.forTrace(stackTrace);
    final traces = <Trace>[];
    for (final trace in chain.traces) {
      final filtered = _filter(trace, verbose: verbose);
      if (filtered.frames.isNotEmpty) traces.add(filtered);
    }
    if (traces.isEmpty) return null;
    final rendered = Chain(traces).toString().trimRight();
    return rendered.isEmpty ? null : rendered;
  }

  /// One link with foreign frames dropped, keeping its innermost frame.
  Trace _filter(Trace trace, {required bool verbose}) {
    final frames = trace.frames;
    if (frames.isEmpty) return trace;
    final kept = <Frame>[frames.first];
    for (final frame in frames.skip(1)) {
      if (_isOwnFrame(frame)) kept.add(frame);
    }
    return Trace(verbose ? kept : kept.take(maxFramesPerLink));
  }

  bool _isOwnFrame(Frame frame) =>
      frame.package == packageName || frame.uri.scheme == 'file';
}

/// Registers commands and runs exactly one of them.
final class CliRunner {
  CliRunner({
    BinaryStaleness? staleness,
    Map<String, String>? environment,
    this.handleVersionFlag = false,
  }) : _staleness = staleness ?? BinaryStaleness(),
       _environment = environment ?? Platform.environment;

  /// A runner that also answers `zfa --version` / `-v` (issue #130).
  CliRunner.withVersionFlag({Map<String, String>? environment})
    : this(environment: environment, handleVersionFlag: true);

  final bool handleVersionFlag;
  final BinaryStaleness _staleness;
  final Map<String, String> _environment;
  final Map<String, CliCommand> _commands = {};

  /// Adds [command]; an exact-name collision is a programming error and throws.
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

  /// The global flags from [args], with the flags removed.
  ///
  /// `-C <dir>` (or `-C<dir>`) selects the working directory; `--verbose`
  /// widens an unexpected failure's causal chain to every frame. They are
  /// accepted before or after a subcommand because they are removed here,
  /// before the command parser ever sees the arguments.
  ({String? cwd, bool verbose, List<String> args}) _extractGlobalFlags(
    List<String> args,
  ) {
    String? cwd;
    var verbose = false;
    final rest = <String>[];
    for (var i = 0; i < args.length; i++) {
      final arg = args[i];
      if (arg == '--verbose') {
        verbose = true;
      } else if (arg == '-C') {
        // A nullable lookup, not an index bound check: inside this loop
        // `i + 1` can never exceed `args.length`, so `>=` and `==` are the
        // same guard and a mutant flipping one to the other cannot be killed
        // (AGENTS.md rule 14). The lookup has no such equivalent.
        final dir = i + 1 < args.length ? args[i + 1] : null;
        if (dir == null) {
          throw CliUsageException('missing directory after -C');
        }
        cwd = dir;
        i++;
      } else if (arg.startsWith('-C') && arg.length > 2) {
        cwd = arg.substring(2);
      } else {
        rest.add(arg);
      }
    }
    return (cwd: cwd, verbose: verbose, args: rest);
  }

  /// Runs [argv] and returns the process exit code.
  ///
  /// Never throws: every failure -- usage, runtime, drift -- is mapped onto
  /// [ExitProtocol] and reported on stderr with its `--> fix:` line.
  Future<int> run(List<String> argv, {StringSink? out, StringSink? err}) async {
    final stdoutSink = out ?? stdout;
    final stderrSink = err ?? stderr;
    final ({String? cwd, bool verbose, List<String> args}) extracted;
    try {
      extracted = _extractGlobalFlags(argv);
    } on CliUsageException catch (error) {
      stderrSink
        ..writeln(error.message)
        ..writeln(ExitProtocol.fixLine('pass a directory after -C'));
      return ExitProtocol.usage;
    }

    // --json must keep stderr pure (issue #2294): the staleness warning is a
    // human diagnostic and must not leak onto stderr when the wire form is
    // requested. Every other invocation still prints it.
    if (!extracted.args.contains('--json')) {
      await _warnIfStale(extracted.cwd, stderrSink);
    }

    final runner = ZfaCommandRunner(
      out: stdoutSink,
      err: stderrSink,
      cwd: extracted.cwd,
      environment: _environment,
      handleVersionFlag: handleVersionFlag,
    );
    for (final command in _commands.values) {
      runner.addZfaCommand(command);
    }

    try {
      return ExitProtocol.canonicalize(
        await runner.run(extracted.args) ?? ExitProtocol.success,
      );
    } on UsageException catch (error) {
      stderrSink
        ..writeln(error.message)
        ..writeln(ExitProtocol.fixLine(_fixLineFor(error)));
      return ExitProtocol.usage;
    } on CliUsageException catch (error) {
      stderrSink
        ..writeln(error.message)
        ..writeln(ExitProtocol.fixLine('run `zfa help` to list commands'));
      return ExitProtocol.usage;
    } on ZfaMisuseError catch (error) {
      // Already the correct report: toString() carries the message and the
      // --> fix: hint as its last line, so nothing is appended after it.
      stderrSink.writeln(error);
      return ExitProtocol.failure;
    } on Object catch (error, stackTrace) {
      stderrSink.writeln('$error');
      final chain = const CausalFailureFormatter().format(
        stackTrace,
        verbose: extracted.verbose,
      );
      if (chain != null) stderrSink.writeln(chain);
      stderrSink.writeln(
        ExitProtocol.fixLine(
          extracted.verbose
              ? 'fix the failure named by the innermost frame above'
              : 're-run with --verbose for the full causal chain',
        ),
      );
      return ExitProtocol.failure;
    }
  }

  /// The per-command fix line for a grammar error, derived from the usage the
  /// exception carries (`Usage: zfa self-host verify [...]` -> `zfa self-host`).
  static String _fixLineFor(UsageException error) {
    final firstLine = error.usage.split('\n').first.trim();
    final tokens = firstLine
        .replaceFirst('Usage:', '')
        .trim()
        .split(RegExp(r'\s+'));
    if (tokens.length < 2) return 'run `zfa --help` for the command list';
    return 'run `zfa ${tokens[1]} --help`';
  }

  Future<void> _warnIfStale(String? cwd, StringSink err) async {
    final warning = await _staleness.warningFor(cwd: cwd);
    if (warning != null) err.writeln(warning);
  }

  /// The environment this runner reads (the JIT hatch, timeout scale).
  Map<String, String> get environment => _environment;

  /// The cwd reported by [CliRunContext] when no `-C` was supplied.
  static String defaultCwd() => Directory.current.path;

  /// The basename of [path] -- exposed so command bodies format paths the
  /// same way the runner does.
  static String basename(String path) => p.basename(path);
}
