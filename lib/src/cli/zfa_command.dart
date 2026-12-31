/// The declarative command model every `zfa` subcommand is built from.
///
/// A [CliCommand] is a node in the grammar: a name, a one-line usage string,
/// an optional [configure] callback that declares its flags on an [ArgParser],
/// child commands, and the body. The body receives the parsed [ArgResults],
/// never the raw argv, so a command cannot re-invent flag parsing.
library;

import 'package:args/args.dart';

import 'exit_protocol.dart';

/// The argv tokens that re-assert [option] with the parsed [value].
///
/// Used to carry an option a parent command parsed across the subcommand
/// boundary: `args` hands a child its own [ArgResults], so `zfa proof --json
/// check` would otherwise lose the `--json` the parent already accepted.
List<String> optionTokens(Option option, Object? value) {
  if (option.isFlag) {
    // A flag parsed as false was spelled `--no-<name>`: only a negatable flag
    // accepts that spelling, so re-assert the negation, not the bare name.
    if (value == false) return ['--no-${option.name}'];
    return ['--${option.name}'];
  }
  if (option.isMultiple) {
    return [
      for (final item in value as List<String>) ...['--${option.name}', item],
    ];
  }
  if (value == null) return const [];
  return ['--${option.name}', '$value'];
}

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
    this.help,
    this.configure,
    this.acceptsPositionals = false,
    List<CliCommand> children = const [],
    required this.execute,
  }) : children = List<CliCommand>.unmodifiable(children);

  /// The token that selects this command (`make`, `proof`, `verify`, …).
  final String name;

  /// The one-line description shown in help listings.
  final String usage;

  /// Optional long help, printed by `--help` after the generated usage.
  ///
  /// [usage] stays one line because the command listings render it in a table;
  /// the grammar and examples that would break that table live here instead.
  final String? help;

  /// Declares this command's flags and options on [ArgParser].
  ///
  /// The parser already carries the framework's `--help` flag when this runs.
  final void Function(ArgParser parser)? configure;

  /// Whether the body reads positional arguments from [ArgResults.rest].
  ///
  /// Defaults to `false`: a command that declares none has a stray positional
  /// rejected as a grammar error instead of silently ignoring it.
  final bool acceptsPositionals;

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
    // A leading subcommand dispatches before this node parses anything: the
    // child owns its flags, which this node's parser must not need to know
    // (`entity migrate --from 1` parses only on `migrate`).
    if (args.isNotEmpty && !args.first.startsWith('-')) {
      final leading = _childNamed(args.first);
      if (leading != null) return leading.run(args.sublist(1), context);
    }
    final parser = ArgParser()..addFlag('help', abbr: 'h', negatable: false);
    configure?.call(parser);
    final ArgResults results;
    try {
      results = parser.parse(args);
    } on ArgParserException catch (error) {
      // The seam's contract is CliUsageException, the type the runner funnel
      // renders with a fix line: callers of run() (tests, embedders) never see
      // args' own exception type.
      throw CliUsageException(error.message);
    }
    if (results['help'] == true) {
      context.stdout
        ..writeln(usage)
        ..writeln(parser.usage.trimRight());
      final longHelp = help;
      if (longHelp != null) context.stdout.writeln('\n$longHelp');
      return Future.value(ExitProtocol.success);
    }
    if (children.isNotEmpty && results.rest.isNotEmpty) {
      // Flags may precede the subcommand (`proof --json check`): they are
      // parsed here and re-asserted ahead of the child's own arguments, so the
      // child's ArgResults carries them too (`args` gives each subcommand its
      // own results and would otherwise drop the parent's values).
      final nested = _childNamed(results.rest.first);
      if (nested == null) {
        context.stderr
          ..writeln(
            'Could not find a subcommand named "${results.rest.first}" '
            'for "zfa $name".',
          )
          ..writeln(ExitProtocol.fixLine('run `zfa $name --help`'));
        return Future.value(ExitProtocol.usage);
      }
      // #2181: locate the subcommand by walking the option grammar. argv.indexOf
      // would match an earlier option VALUE equal to the subcommand name
      // (`proof --target verify verify`) and re-pass the subcommand to the
      // child as a positional.
      final subcommand = results.rest.first;
      return nested.run([
        ..._inheritedTokens(results, parser, nested),
        ...args.sublist(_subcommandIndex(args, parser, subcommand) + 1),
      ], context);
    }
    if (!acceptsPositionals && results.rest.isNotEmpty) {
      throw CliUsageException('unexpected argument "${results.rest.first}"');
    }
    return execute(results, context);
  }

  CliCommand? _childNamed(String name) {
    for (final child in children) {
      if (child.name == name) return child;
    }
    return null;
  }

  /// Re-asserts the options [results] parsed explicitly that [child] declares.
  ///
  /// Only options the child declares are re-asserted, so a parent-only flag
  /// stays out of a child's grammar instead of becoming a spurious usage
  /// error.
  List<String> _inheritedTokens(
    ArgResults results,
    ArgParser parser,
    CliCommand child,
  ) {
    final childParser = ArgParser();
    child.configure?.call(childParser);
    return [
      for (final option in parser.options.values)
        if (childParser.options.containsKey(option.name) &&
            results.wasParsed(option.name))
          ...optionTokens(option, results[option.name]),
    ];
  }
}

/// The index in [argv] of the subcommand token: the first positional, found by
/// walking the real option grammar rather than `argv.indexOf`, which matches
/// an earlier option VALUE equal to the subcommand name and slices from there
/// — `proof --target verify verify` re-passed the subcommand to the child as a
/// positional (#2181). After `--` the rest is positional by grammar.
int _subcommandIndex(List<String> argv, ArgParser parser, String subcommand) {
  for (var index = 0; index < argv.length; index++) {
    if (argv[index] != subcommand) continue;
    // A token equal to the subcommand that sits immediately after a valued
    // option is that option's value, not the subcommand.
    final previous = index == 0 ? '' : argv[index - 1];
    if (previous.isEmpty || !_optionConsumesNext(parser, previous)) {
      return index;
    }
  }
  return argv.length;
}

/// Whether [optionToken] is a non-flag option whose value is the next token.
bool _optionConsumesNext(ArgParser parser, String optionToken) {
  if (optionToken == '--') return false; // terminator: the rest is positional
  if (optionToken.startsWith('-') && optionToken.indexOf('=') > 0) {
    return false; // an inline `--name=value` carries its own value
  }
  final option = _optionNamed(parser, optionToken);
  return option != null && !option.isFlag;
}

/// The [Option] a token declares, or null when it is not an option.
Option? _optionNamed(ArgParser parser, String token) {
  if (token.startsWith('--no-')) {
    // A negated flag re-asserts the option with false and takes no value.
    final negated = parser.options[token.substring(6)];
    if (negated != null && negated.isFlag) return negated;
    return null;
  }
  final body = token.startsWith('--')
      ? token.substring(2)
      : token.startsWith('-') && token.length > 1
      ? token.substring(1)
      : token;
  final byName = parser.options[body];
  if (byName != null) return byName;
  // A short option, matched by abbreviation.
  for (final option in parser.options.values) {
    if (option.abbr == body) return option;
  }
  return null;
}
