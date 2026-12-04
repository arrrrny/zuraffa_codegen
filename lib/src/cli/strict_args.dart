/// Strict flag grammar shared by every `zfa` command.
///
/// The CLI used to validate flags per command: `init` rejected an unknown flag,
/// while `catalog` and `proof` silently ignored it. That asymmetry turns a typo
/// into a **false green** — `zfa proof check --strict` exits `0` although no
/// such flag exists and nothing strict ever ran (zuraffa_codegen#132).
///
/// Every command therefore declares the flags it understands and calls
/// [rejectUnknownFlags] before it reads them. A violation throws
/// [CliUsageException], which [CliRunner] maps onto exit `2` with the
/// `--> fix:` line, so the behaviour is identical across commands and a CI gate
/// cannot pass on a misspelled flag.
library;

import 'cli_runner.dart';

/// Subcommands the flag grammar should treat as positionals.
List<String> rejectUnknownFlags(
  List<String> args, {
  Set<String> allowed = const {},
  Set<String> valued = const {},
}) {
  final positionals = <String>[];
  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    if (!arg.startsWith('-')) {
      positionals.add(arg);
      continue;
    }
    if (allowed.contains(arg)) continue;
    if (valued.contains(arg)) {
      if (i + 1 >= args.length) {
        throw CliUsageException('missing value after $arg');
      }
      i++; // consume the value
      continue;
    }
    throw CliUsageException('unknown flag "$arg"');
  }
  return positionals;
}
