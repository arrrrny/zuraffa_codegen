/// The declarative command model every `zfa` subcommand is built from.
///
/// A [CliCommand] is a node in the grammar: a name, a one-line usage string,
/// an optional [configure] callback that declares its flags on an [ArgParser],
/// child commands, and the body. The body receives the parsed [ArgResults],
/// never the raw argv, so a command cannot re-invent flag parsing.
library;

import 'package:args/args.dart';

import 'exit_protocol.dart';

/// The invocation was grammatically wrong: the command could not run at all.
class CliUsageException implements Exception {
  CliUsageException(this.message);
  final String message;

  @override
  String toString() => 'CliUsageException: $message';
}

/// What a command body is handed.
final class CliRunContext {
  const CliRunContext({required this.stdout, required this.stderr, this.cwd});

  /// Where the command writes its report.
  final StringSink stdout;

  /// Where the command writes warnings and failures.
  final StringSink stderr;

  /// The working directory selected with the global `-C` flag, if any.
  final String? cwd;
}

/// One node of the `zfa` command grammar.
final class CliCommand {
  CliCommand({
    required this.name,
    required this.usage,
    this.configure,
    List<CliCommand> children = const [],
    required this.execute,
  }) : children = List<CliCommand>.unmodifiable(children);

  /// The token that selects this command (`make`, `proof`, `verify`, …).
  final String name;

  /// The one-line description shown in help listings.
  final String usage;

  /// Declares this command's flags and options on [ArgParser].
  ///
  /// The parser already carries the framework's `--help` flag when this runs.
  final void Function(ArgParser parser)? configure;

  /// Nested commands, for a resource with more than one operation
  /// (`proof check|boundary|skew`).
  final List<CliCommand> children;

  /// The body, already parsed. The runner calls this.
  final Future<int> Function(ArgResults results, CliRunContext context) execute;

  /// Parses [args] with this command's own declarations and executes it.
  ///
  /// The direct-invocation seam used by tests and embedders; the `zfa` runner
  /// parses through its command tree and calls [execute] instead. `--help`/`-h`
  /// is declared here too, so a direct call answers help exactly like the
  /// runner does.
  Future<int> run(List<String> args, CliRunContext context) {
    final parser = ArgParser()..addFlag('help', abbr: 'h', negatable: false);
    configure?.call(parser);
    final results = parser.parse(args);
    if (results['help'] == true) {
      context.stdout.writeln(usage);
      return Future.value(ExitProtocol.success);
    }
    return execute(results, context);
  }
}
