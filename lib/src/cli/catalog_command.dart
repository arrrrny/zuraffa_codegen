/// The `zfa catalog` subcommand: print the registry's symbol set.
///
/// `--json` emits the machine-readable catalog an agent consumes; without it
/// the command prints a human-readable listing. Both forms are derived from
/// the same [ZfaCatalog], so they can never disagree.
library;

import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/strict_args.dart';
import 'package:zuraffa_codegen/src/core/catalog/zfa_catalog.dart';
import 'package:zuraffa_codegen/src/core/plugin_system/plugin_registry.dart';

/// Builds the `catalog` command over [registry].
///
/// [input] carries the resolved symbol inputs; when omitted the command emits
/// the registry-only catalog (plugins, capabilities, contractIds).
CliCommand catalogCommand({
  required PluginRegistry registry,
  ZfaCatalogInput input = const ZfaCatalogInput(),
}) => CliCommand(
  name: 'catalog',
  usage: 'list the symbols a build can emit (--json for machine output)',
  run: (args, context) async {
    rejectUnknownFlags(args, allowed: const {'--json', '--help', '-h'});
    if (args.contains('--help') || args.contains('-h')) {
      context.stdout.writeln(
        'usage: zfa catalog [--json]\n\n'
        '  --json  machine-readable symbol set (plugins, capabilities, '
        'contractIds)',
      );
      return 0;
    }
    // `--json` is boolean and takes no value: `--json=<v>` is a grammar error,
    // not a silent no-op that prints human output (issue #134 review).
    for (final arg in args) {
      if (arg.startsWith('--json=')) {
        throw CliUsageException('catalog: --json takes no value');
      }
    }
    final asJson = args.contains('--json');
    final catalog = ZfaCatalog.fromSymbols(registry: registry, input: input);
    if (asJson) {
      context.stdout.writeln(catalog.toJsonString());
      return 0;
    }
    final out = context.stdout;
    out.writeln('zfa catalog — ${catalog.contractIds.length} plugin(s)');
    for (final plugin in catalog.plugins) {
      final provides = (plugin['provides']! as List).join(', ');
      out.writeln(
        '  ${plugin['id']}  provides: ${provides.isEmpty ? '(none)' : provides}',
      );
    }
    return 0;
  },
);
