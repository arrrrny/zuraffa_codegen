/// The `args` + `cli_completion` kernel behind [CliRunner].
///
/// [ZfaCommandRunner] is the one dispatch surface: it owns the command tree,
/// the global `--version` flag, help rendering, shell completion, and the
/// `Command`/`ArgParser` translation of the declarative [CliCommand] model.
/// [CliRunner] keeps the process-facing concerns around it (sinks, the `-C`
/// extraction, the staleness probe and the exit-code funnel).
library;

import 'package:args/args.dart';
import 'package:args/command_runner.dart';
import 'package:cli_completion/cli_completion.dart';

import 'exit_protocol.dart';
import 'version_command.dart';
import 'zfa_command.dart';

/// The `CommandRunner` every `zfa` invocation goes through.
final class ZfaCommandRunner extends CompletionCommandRunner<int> {
  ZfaCommandRunner({
    required this.out,
    required this.err,
    this.cwd,
    Map<String, String>? environment,
    bool handleVersionFlag = false,
  }) : _handleVersionFlag = handleVersionFlag,
       super('zfa', 'the Zuraffa v8 code generator') {
    environmentOverride = environment;
    // `--version` is a global flag, never a registered command: it answers
    // before dispatch and works with no subcommand at all.
    if (handleVersionFlag) {
      argParser.addFlag(
        'version',
        abbr: 'v',
        negatable: false,
        help: 'Print the generator and bound layer versions.',
      );
    }
  }

  final StringSink out;
  final StringSink err;
  final bool _handleVersionFlag;

  /// The working directory extracted from the global `-C`, if any.
  final String? cwd;

  /// Completion files are installed only on request: a normal invocation (and
  /// every CI run) must stay free of filesystem side effects.
  @override
  bool get enableAutoInstall => false;

  @override
  void printUsage() => out.writeln(usageText);

  /// The help body: the generated runner usage plus the exit-code table.
  String get usageText =>
      '${super.usage}\n\nExit codes:\n${ExitProtocol.tableDoc}';

  /// Registers [command] and its children.
  void addZfaCommand(CliCommand command) =>
      addCommand(_ArgsCommand(command, out: out, err: err, cwd: cwd));

  @override
  Future<int?> runCommand(ArgResults topLevelResults) async {
    if (_handleVersionFlag && topLevelResults['version'] == true) {
      return versionCommand().execute(
        ArgParser().parse(const []),
        CliRunContext(stdout: out, stderr: err, cwd: cwd),
      );
    }
    // A bare `zfa` (or `zfa -C <dir>`) answers help with exit 0, the behavior
    // the hand-rolled dispatcher had before the grammar moved onto `args`;
    // `args` would otherwise raise "Missing subcommand". `--help` keeps its own
    // path so the usage is not printed twice.
    if (topLevelResults.command == null &&
        topLevelResults.rest.isEmpty &&
        topLevelResults['help'] != true) {
      printUsage();
      return ExitProtocol.success;
    }
    return super.runCommand(topLevelResults);
  }
}

/// Adapts one [CliCommand] node (and its children) onto `args`' [Command].
final class _ArgsCommand extends Command<int> {
  _ArgsCommand(
    this.node, {
    required StringSink out,
    required StringSink err,
    this.cwd,
  }) : _out = out,
       _err = err {
    final configure = node.configure;
    if (configure != null) configure(argParser);
    for (final child in node.children) {
      addSubcommand(_ArgsCommand(child, out: out, err: err, cwd: cwd));
    }
  }

  final CliCommand node;
  final StringSink _out;
  final StringSink _err;
  final String? cwd;

  @override
  String get name => node.name;

  @override
  String get description => node.usage;

  @override
  bool get takesArguments => node.acceptsPositionals;

  @override
  void printUsage() {
    _out.writeln(usage);
    final longHelp = node.help;
    if (longHelp != null) _out.writeln('\n$longHelp');
  }

  @override
  Future<int> run() async {
    try {
      return await node.execute(
        _resultsWithInherited(),
        CliRunContext(stdout: _out, stderr: _err, cwd: cwd),
      );
    } on CliUsageException catch (error) {
      _err
        ..writeln(error.message)
        ..writeln(ExitProtocol.fixLine('run `zfa $_rootName --help`'));
      return ExitProtocol.usage;
    }
  }

  /// This command's results with the options an ancestor parsed re-asserted.
  ///
  /// `args` gives a subcommand its own [ArgResults]: an option declared on
  /// both levels (`zfa proof --json check`) is parsed on the parent and would
  /// otherwise be dropped. The nearest ancestor that parsed an option wins,
  /// and only options this command declares are inherited.
  ArgResults _resultsWithInherited() {
    final results = argResults!;
    final inherited = <String>[];
    for (final option in argParser.options.values) {
      if (results.wasParsed(option.name)) continue;
      for (var command = parent; command != null; command = command.parent) {
        final ancestor = command.argResults;
        if (ancestor == null ||
            !ancestor.options.contains(option.name) ||
            !ancestor.wasParsed(option.name)) {
          continue;
        }
        inherited.addAll(optionTokens(option, ancestor[option.name]));
        break;
      }
    }
    if (inherited.isEmpty) return results;
    return argParser.parse([...inherited, ...results.arguments]);
  }

  /// The top-level command name, so every nested command's fix line points at
  /// its group's help (`zfa self-host --help`, not `zfa self-host verify`).
  String get _rootName {
    Command<int> command = this;
    while (command.parent != null) {
      command = command.parent!;
    }
    return command.name;
  }
}
