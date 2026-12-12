/// The `zfa make` subcommand — one atomic, chainable verb (issue #124).
///
/// \`\`\`bash
/// zfa make entity:Product                      # default spec, one transaction
/// zfa make entity:Product --check              # gate 5 in an ephemeral sandbox
/// zfa make entity:Product --then usecase:UpdateProduct --then di
/// zfa make entity:Product --spec product.json --then usecase:UpdateProduct
/// \`\`\`
///
/// The grammar is deliberately small: every plugin-specific parameter lives in
/// the `--spec` payload, so adding a plugin never changes this surface. Each
/// `--spec` binds to the step before it, which is what makes a multi-step
/// command line produce the same `List<MakeStep>` a `chain.yaml` parses.
library;

import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../make/make_chain.dart';
import '../make/make_runner.dart';
import '../make/make_step.dart';
import 'cli_runner.dart';
import 'exit_protocol.dart';

const _usage =
    'usage: zfa make <plugin[:Target]> [--spec <json|file>] '
    '[--then <plugin[:Target]>]… [--from <chain.yaml>] [--all] '
    '[--store] [--persistence=<sqlite|fileWal|inMemory>] [--sync] '
    '[--check] [--dry-run] [--json] [--with-deps|--only]';

/// Splits the `--persistence=<mechanism>` spelling into the two tokens the
/// shared flag grammar reads.
///
/// The store axes fold into the step's spec before the plugin sees it, so the
/// grammar stays one surface: `--store --persistence=sqlite --sync` and the
/// equivalent `--spec '{"store":true,"persistence":"sqlite","sync":true}'` plan
/// the same operations.
List<String> _splitValuedAxes(List<String> args) => [
  for (final arg in args)
    if (arg.startsWith('--persistence=')) ...[
      '--persistence',
      arg.substring('--persistence='.length),
    ] else
      arg,
];

/// Builds the `make` command.
CliCommand makeCommand({String? root}) => CliCommand(
  name: 'make',
  usage: 'run one plugin atomically, chainable with --then (--check to verify)',
  configure: _configureMake,
  acceptsPositionals: true,
  execute: (results, context) => _run(results, context, root: root),
);

/// Declares `make`'s flags so [ArgParser] owns strictness and help.
///
/// The *binding* of `--spec` to the step before it is order-sensitive, which
/// [ArgParser] does not preserve, so the body still walks the ordered
/// [ArgResults.arguments] for that fold -- the one documented exception to
/// "command bodies never read argv".
void _configureMake(ArgParser parser) => parser
  ..addMultiOption('then', help: 'start another step; its --spec binds to it')
  ..addMultiOption(
    'spec',
    help: "inline JSON (starts with '{'), or a .json/.yaml path",
  )
  ..addOption('from', help: 'load the steps from a chain.yaml instead of argv')
  ..addFlag(
    'all',
    negatable: false,
    help: 'capability closure is on by default; accepted for explicitness',
  )
  ..addFlag(
    'with-deps',
    negatable: false,
    help: 'enable capability closure (the default)',
  )
  ..addFlag('only', negatable: false, help: 'disable capability closure')
  ..addFlag(
    'check',
    negatable: false,
    help:
        'plan, materialise into .dart_tool/zfa_check_sandbox, run '
        '`dart analyze --fatal-infos`, write nothing',
  )
  ..addFlag('dry-run', negatable: false, help: 'plan and print, write nothing')
  ..addFlag('json', negatable: false, help: 'print the outcome as JSON')
  ..addFlag(
    'keep-sandbox',
    negatable: false,
    help: 'keep the --check sandbox after the run',
  )
  ..addFlag(
    'store',
    negatable: false,
    help: 'emit the store-bound <Entity>Repository over ZfaStoreAdapter<T>',
  )
  ..addFlag(
    'sync',
    negatable: false,
    help: 'wrap every write through the outbox',
  )
  ..addOption(
    'persistence',
    allowed: const ['sqlite', 'fileWal', 'inMemory'],
    help:
        'emit the DI registration that binds the descriptor and resolves '
        'the adapter',
  );

Future<int> _run(
  ArgResults results,
  CliRunContext context, {
  String? root,
}) async {
  final argv = _splitValuedAxes(results.arguments);
  final base = root ?? context.cwd ?? CliRunner.defaultCwd();
  final steps = <MakeStep>[];
  // Axis flags folded onto each step, keyed by the step's position. A step is
  // replaced, never mutated, when `--spec` or an axis touches it, so the map is
  // what keeps a later `--spec` from dropping an earlier `--store`
  // (zuraffa_codegen#567): the axis outranks the payload in either order.
  final axes = <int, Map<String, Object?>>{};
  // `--only`, `--with-deps` and `--all` are one axis: ArgParser parses each
  // flag independently, so the last one on the command line wins here, the
  // same fold the argv scan performed before the grammar moved onto `args`.
  var withDeps = true;
  for (final arg in argv) {
    switch (arg) {
      case '--only':
        withDeps = false;
      case '--with-deps' || '--all':
        withDeps = true;
    }
  }
  final check = results['check'] == true;
  final dryRun = results['dry-run'] == true;
  final json = results['json'] == true;
  final keepSandbox = results['keep-sandbox'] == true;
  String? chainFile;

  for (var i = 0; i < argv.length; i++) {
    final arg = argv[i];
    switch (arg) {
      case '--then':
        i++;
        steps.add(_stepFrom(argv[i]));
      case '--from':
        i++;
        chainFile = argv[i];
      case '--spec':
        i++;
        _bindSpec(steps, axes, argv[i], base);
      case '--store':
        _foldAxis(steps, axes, 'store', 'true');
      case '--sync':
        _foldAxis(steps, axes, 'sync', 'true');
      case '--persistence':
        i++;
        _foldAxis(steps, axes, 'persistence', argv[i]);
      default:
        // `--flag=value` spellings the parser accepts must fold here too,
        // otherwise they parse but are silently dropped from the plan.
        if (arg.startsWith('--then=')) {
          steps.add(_stepFrom(arg.substring('--then='.length)));
        } else if (arg.startsWith('--from=')) {
          chainFile = arg.substring('--from='.length);
        } else if (arg.startsWith('--spec=')) {
          _bindSpec(steps, axes, arg.substring('--spec='.length), base);
        } else if (arg.startsWith('--persistence=')) {
          _foldAxis(
            steps,
            axes,
            'persistence',
            arg.substring('--persistence='.length),
          );
        } else if (!arg.startsWith('-')) {
          steps.add(_stepFrom(arg));
        }
    }
  }

  if (chainFile != null) {
    if (steps.isNotEmpty) {
      context.stderr
        ..writeln('--from cannot be combined with argv steps')
        ..writeln(
          ExitProtocol.fixLine(
            'drop the argv steps, or drop --from $chainFile',
          ),
        );
      return ExitProtocol.usage;
    }
    final file = File(
      p.isAbsolute(chainFile) ? chainFile : p.join(base, chainFile),
    );
    if (!file.existsSync()) {
      context.stderr
        ..writeln('chain file not found: ${file.path}')
        ..writeln(
          ExitProtocol.fixLine('pass a path to an existing chain.yaml'),
        );
      return ExitProtocol.usage;
    }
    try {
      steps.addAll(parseChainFile(file));
    } on FormatException catch (error) {
      context.stderr
        ..writeln('invalid chain file ${file.path}: ${error.message}')
        ..writeln(ExitProtocol.fixLine('fix the steps list in ${file.path}'));
      return ExitProtocol.usage;
    }
  }

  if (steps.isEmpty) {
    context.stderr
      ..writeln('missing make step')
      ..writeln(ExitProtocol.fixLine(_usage));
    return ExitProtocol.usage;
  }

  final outcome = await runMake(
    steps: steps,
    root: base,
    withDeps: withDeps,
    check: check,
    dryRun: dryRun,
    keepSandbox: keepSandbox,
  );

  if (json) {
    context.stdout.writeln(makeOutcomeJson(outcome, check: check));
    return outcome.exitCode;
  }
  for (final note in outcome.diagnostics) {
    context.stdout.writeln('info: $note');
  }
  for (final line in outcome.lines) {
    context.stdout.writeln(line);
  }
  if (outcome.exitCode != ExitProtocol.success) {
    context.stderr.writeln(ExitProtocol.fixLine(makeFixLine(check: check)));
  }
  return outcome.exitCode;
}

/// Binds one `--spec` payload to the step before it.
///
/// The payload merges over the step's spec (a later `--spec` wins), except for
/// the keys [axes] already folded onto that step: an axis flag is an explicit
/// request, so it survives a `--spec` that follows it exactly as it survives
/// one that precedes it (zuraffa_codegen#567).
void _bindSpec(
  List<MakeStep> steps,
  Map<int, Map<String, Object?>> axes,
  String raw,
  String base,
) {
  if (steps.isEmpty) {
    throw CliUsageException('--spec must follow a plugin step');
  }
  final current = steps.removeLast();
  final folded = axes[steps.length] ?? const <String, Object?>{};
  steps.add(
    MakeStep(
      plugin: current.plugin,
      target: current.target,
      spec: {...current.spec, ..._readSpec(raw, base), ...folded},
    ),
  );
}

/// Folds one store axis onto the step it precedes, as a spec entry.
///
/// [value] is the literal JSON scalar the axis means: `true` for a boolean axis,
/// the mechanism name for `--persistence`. It is parsed back rather than
/// type-switched so the CLI and a hand-written `--spec` produce the same
/// payload — one grammar, one plan.
///
/// The axis belongs to the `repository` plugin, so the step it binds to must be
/// one: `zfa make repository:X --then entity:Y --store` would otherwise fold
/// `store` into the entity step, where the entity spec ignores it and the flag
/// silently does nothing.
void _foldAxis(
  List<MakeStep> steps,
  Map<int, Map<String, Object?>> axes,
  String key,
  String value,
) {
  if (steps.isEmpty) {
    throw CliUsageException('--$key must follow a plugin step');
  }
  final current = steps.last;
  if (current.plugin != 'repository') {
    throw CliUsageException(
      '--$key must follow a repository step, not ${current.label}',
    );
  }
  steps.removeLast();
  final scalar = _scalar(value);
  (axes[steps.length] ??= <String, Object?>{})[key] = scalar;
  final spec = <String, Object?>{
    for (final entry in {...current.spec, key: scalar}.entries)
      entry.key: entry.value,
  };
  steps.add(
    MakeStep(plugin: current.plugin, target: current.target, spec: spec),
  );
}

/// A folded axis value as the JSON scalar it stands for.
Object? _scalar(String value) => value == 'true' ? true : value;

MakeStep _stepFrom(String token) {
  try {
    return parseStepToken(token);
  } on FormatException catch (error) {
    throw CliUsageException(error.message);
  }
}

/// Reads `--spec`: inline JSON when it starts with `{`, else a file path.
Map<String, Object?> _readSpec(String raw, String base) {
  final trimmed = raw.trim();
  if (trimmed.startsWith('{')) {
    try {
      return decodeInlineSpec(trimmed);
    } on FormatException catch (error) {
      throw CliUsageException('invalid inline spec: ${error.message}');
    }
  }
  final file = File(p.isAbsolute(raw) ? raw : p.join(base, raw));
  if (!file.existsSync()) {
    throw CliUsageException('spec file not found: ${file.path}');
  }
  final text = file.readAsStringSync();
  try {
    final decoded = file.path.endsWith('.yaml') || file.path.endsWith('.yml')
        ? _jsonSafe(loadYaml(text))
        : jsonDecode(text);
    if (decoded is! Map<String, Object?>) {
      throw CliUsageException('spec must be a JSON/YAML object: ${file.path}');
    }
    return decoded;
  } on CliUsageException {
    rethrow;
  } on Object catch (error) {
    throw CliUsageException('cannot parse spec ${file.path}: $error');
  }
}

/// Normalises a `YamlMap` into the plain map the emitters read.
Object? _jsonSafe(Object? value) {
  if (value is YamlMap) {
    return {
      for (final entry in value.entries) '${entry.key}': _jsonSafe(entry.value),
    };
  }
  if (value is YamlList) return [for (final item in value) _jsonSafe(item)];
  return value;
}
