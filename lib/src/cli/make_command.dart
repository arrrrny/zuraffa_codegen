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

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../make/make_chain.dart';
import '../make/make_runner.dart';
import '../make/make_step.dart';
import 'cli_runner.dart';
import 'exit_protocol.dart';
import 'strict_args.dart';

const _knownFlags = {
  '--then',
  '--spec',
  '--store',
  '--persistence',
  '--sync',
  '--from',
  '--all',
  '--with-deps',
  '--only',
  '--check',
  '--dry-run',
  '--json',
  '--keep-sandbox',
  '--help',
  '-h',
};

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
  run: (args, context) async => _run(args, context, root: root),
);

Future<int> _run(
  List<String> args,
  CliRunContext context, {
  String? root,
}) async {
  if (args.contains('--help') || args.contains('-h')) {
    context.stdout
      ..writeln(_usage)
      ..writeln()
      ..writeln(
        '--spec   inline JSON (starts with \'{\'), or a .json/.yaml path',
      )
      ..writeln('--then   start another step; its --spec binds to it')
      ..writeln('--from   load the steps from a chain.yaml instead of argv')
      ..writeln('--all    capability closure is on by default; accepted for')
      ..writeln('         explicitness, no behavior change')
      ..writeln(
        '--check  plan, materialise into .dart_tool/zfa_check_sandbox,',
      );
    context.stdout
      ..writeln('         run `dart analyze --fatal-infos`, write nothing')
      ..writeln('--only   disable --with-deps capability closure (default on)')
      ..writeln(
        '--store  emit the store-bound <Entity>Repository over '
        'ZfaStoreAdapter<T>',
      )
      ..writeln(
        '--persistence=<mechanism>  sqlite|fileWal|inMemory: emit the DI '
        'registration',
      )
      ..writeln('         that binds the descriptor and resolves the adapter')
      ..writeln('--sync   wrap every write through the outbox');
    return ExitProtocol.success;
  }

  final argv = _splitValuedAxes(args);
  rejectUnknownFlags(
    argv,
    allowed: _knownFlags,
    valued: const {'--then', '--spec', '--from', '--persistence'},
  );

  final base = root ?? context.cwd ?? CliRunner.defaultCwd();
  final steps = <MakeStep>[];
  var withDeps = true;
  var check = false;
  var dryRun = false;
  var json = false;
  var keepSandbox = false;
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
      case '--all':
        withDeps = true;
      case '--spec':
        i++;
        if (steps.isEmpty) {
          context.stderr
            ..writeln('--spec must follow a plugin step')
            ..writeln(
              ExitProtocol.fixLine('put `entity:Product` before --spec'),
            );
          return ExitProtocol.usage;
        }
        final current = steps.removeLast();
        steps.add(
          MakeStep(
            plugin: current.plugin,
            target: current.target,
            spec: _readSpec(argv[i], base),
          ),
        );
      case '--with-deps':
        withDeps = true;
      case '--only':
        withDeps = false;
      case '--check':
        check = true;
      case '--dry-run':
        dryRun = true;
      case '--json':
        json = true;
      case '--keep-sandbox':
        keepSandbox = true;
      case '--store':
        _foldAxis(steps, 'store', 'true');
      case '--sync':
        _foldAxis(steps, 'sync', 'true');
      case '--persistence':
        i++;
        _foldAxis(steps, 'persistence', argv[i]);
      default:
        steps.add(_stepFrom(arg));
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
