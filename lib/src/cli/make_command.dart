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
    '[--force] [--check] [--dry-run] [--json] [--with-deps|--only]';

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
    'force',
    negatable: false,
    help: 're-emit over files that already exist (a create becomes an update)',
  )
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
  )
  ..addOption(
    'domain',
    help: 'the domain the use case is generated under; shapes the output path',
  )
  ..addOption(
    'params',
    help: 'the use case input: a type, or "Type name" fields for a generated input intent',
  )
  ..addOption('returns', help: 'the use case return type');

Future<int> _run(
  ArgResults results,
  CliRunContext context, {
  String? root,
}) async {
  final argv = _splitValuedAxes(results.arguments);
  final base = root ?? context.cwd ?? CliRunner.defaultCwd();
  final steps = <MakeStep>[];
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
  final force = results['force'] == true;
  String? chainFile;

  // `--` terminates option parsing: everything after it is positional
  // (a step), never an option. The manual walk re-reads results.arguments,
  // which still carries the terminator, so it must honor it here — otherwise a
  // token after `--` is misread as a dangling option and crashes with a
  // RangeError (#2181). Every value-taking option also bounds its read.
  var afterDoubleDash = false;
  for (var i = 0; i < argv.length; i++) {
    final arg = argv[i];
    if (afterDoubleDash) {
      steps.add(_stepFrom(arg));
      continue;
    }
    switch (arg) {
      case '--':
        afterDoubleDash = true;
      case '--then':
        if (i + 1 >= argv.length) {
          throw CliUsageException('--then requires a step token');
        }
        i++;
        steps.add(_stepFrom(argv[i]));
      case '--from':
        if (i + 1 >= argv.length) {
          throw CliUsageException('--from requires a chain file');
        }
        i++;
        chainFile = argv[i];
      case '--spec':
        if (i + 1 >= argv.length) {
          throw CliUsageException(
            '--spec requires a JSON object or a file path',
          );
        }
        i++;
        _bindSpec(steps, argv[i], base);
      case '--store':
        _foldAxis(steps, 'store', 'true');
      case '--sync':
        _foldAxis(steps, 'sync', 'true');
      case '--persistence':
        if (i + 1 >= argv.length) {
          throw CliUsageException('--persistence requires a mechanism');
        }
        i++;
        _foldAxis(steps, 'persistence', argv[i]);
      case '--returns':
        if (i + 1 >= argv.length) {
          throw CliUsageException('--returns requires a type');
        }
        i++;
        _foldUsecaseOption(steps, 'outputType', argv[i]);
      case '--params':
        if (i + 1 >= argv.length) {
          throw CliUsageException('--params requires a value');
        }
        i++;
        _foldUsecaseOption(steps, 'params', argv[i]);
      case '--domain':
        if (i + 1 >= argv.length) {
          throw CliUsageException('--domain requires a value');
        }
        i++;
        _foldUsecaseOption(steps, 'domain', argv[i]);
      default:
        // `--flag=value` spellings the parser accepts must fold here too,
        // otherwise they parse but are silently dropped from the plan.
        if (arg.startsWith('--then=')) {
          steps.add(_stepFrom(arg.substring('--then='.length)));
        } else if (arg.startsWith('--from=')) {
          chainFile = arg.substring('--from='.length);
        } else if (arg.startsWith('--spec=')) {
          _bindSpec(steps, arg.substring('--spec='.length), base);
        } else if (arg.startsWith('--persistence=')) {
          _foldAxis(
            steps,
            'persistence',
            arg.substring('--persistence='.length),
          );
        } else if (arg.startsWith('--returns=')) {
          _foldUsecaseOption(
            steps,
            'outputType',
            arg.substring('--returns='.length),
          );
        } else if (arg.startsWith('--params=')) {
          _foldUsecaseOption(
            steps,
            'params',
            arg.substring('--params='.length),
          );
        } else if (arg.startsWith('--domain=')) {
          _foldUsecaseOption(
            steps,
            'domain',
            arg.substring('--domain='.length),
          );
        } else if (!arg.startsWith('-')) {
          // Consumers document the inverse positional spelling `Target plugin`
          // (e.g. `zfa make ResolveSellerForPriceCheck usecase`) alongside the
          // canonical `plugin:Target`. A bare token followed by a known plugin
          // is invalid as two steps today (a bare target names an unknown
          // plugin; a bare plugin has no target), so folding them into one
          // step is a strict fix and cannot regress valid `plugin:Target`
          // usage — those tokens carry a colon and never enter this merge.
          if (i + 1 < argv.length &&
              !arg.contains(':') &&
              !kMakePluginIds.contains(arg) &&
              kMakePluginIds.contains(argv[i + 1])) {
            steps.add(_stepFrom('${argv[i + 1]}:$arg'));
            i++; // consume the plugin token so it is not stepped twice
          } else {
            steps.add(_stepFrom(arg));
          }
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
    force: force,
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
void _bindSpec(List<MakeStep> steps, String raw, String base) {
  if (steps.isEmpty) {
    throw CliUsageException('--spec must follow a plugin step');
  }
  final current = steps.removeLast();
  // MERGE, never replace: the axis flags (--store/--sync/--persistence) fold
  // into this same spec, so replacing it would silently drop them when
  // --spec comes later on the command line (arrrrny/zuraffa_codegen#567).
  steps.add(
    MakeStep(
      plugin: current.plugin,
      target: current.target,
      spec: <String, Object?>{...current.spec, ..._readSpec(raw, base)},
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
void _foldAxis(List<MakeStep> steps, String key, String value) {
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
  final spec = <String, Object?>{
    for (final entry in {...current.spec, key: _scalar(value)}.entries)
      entry.key: entry.value,
  };
  steps.add(
    MakeStep(plugin: current.plugin, target: current.target, spec: spec),
  );
}

/// A folded axis value as the JSON scalar it stands for.
Object? _scalar(String value) => value == 'true' ? true : value;

/// Folds one `--domain`/`--params`/`--returns` value onto the usecase step
/// that precedes it, as a spec entry.
///
/// The axis belongs to the `usecase` plugin, so the step it binds to must be
/// one: `zfa make entity:X --domain=d` would otherwise fold `domain` into the
/// entity step, where the entity spec ignores it and the flag silently does
/// nothing. MERGE, never replace: the value replaces its own key so a repeated
/// flag is last-wins, matching the other axes.
void _foldUsecaseOption(List<MakeStep> steps, String key, String value) {
  if (steps.isEmpty) {
    throw CliUsageException('--$key must follow a usecase step');
  }
  final current = steps.last;
  if (current.plugin != 'usecase') {
    throw CliUsageException(
      '--$key must follow a usecase step, not ${current.label}',
    );
  }
  steps.removeLast();
  steps.add(
    MakeStep(
      plugin: current.plugin,
      target: current.target,
      spec: <String, Object?>{...current.spec, key: value},
    ),
  );
}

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
