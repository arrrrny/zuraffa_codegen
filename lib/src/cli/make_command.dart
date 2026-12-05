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

import '../make/chain_file.dart';
import '../make/make_runner.dart';
import '../make/make_step.dart';
import 'cli_runner.dart';
import 'exit_protocol.dart';
import 'strict_args.dart';

const _knownFlags = {
  '--then',
  '--spec',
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
    '[--then <plugin[:Target]>]… [--check] [--dry-run] [--json] '
    '[--with-deps|--only]\n'
    '       zfa make --all --from chain.yaml';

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
      ..writeln(
        '--check  plan, materialise into .dart_tool/zfa_check_sandbox,',
      );
    context.stdout
      ..writeln('         run `dart analyze --fatal-infos`, write nothing')
      ..writeln('--only   disable --with-deps capability closure (default on)')
      ..writeln('--from   read the steps from a chain.yaml (--all runs them)');
    return ExitProtocol.success;
  }

  rejectUnknownFlags(
    args,
    allowed: _knownFlags,
    valued: const {'--then', '--spec', '--from'},
  );

  final base = root ?? context.cwd ?? CliRunner.defaultCwd();
  final steps = <MakeStep>[];
  var withDeps = true;
  var check = false;
  var dryRun = false;
  var json = false;
  var keepSandbox = false;
  var all = false;
  String? from;

  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    switch (arg) {
      case '--then':
        i++;
        steps.add(_stepFrom(args[i]));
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
            spec: _readSpec(args[i], base),
          ),
        );
      case '--from':
        i++;
        from = args[i];
      case '--all':
        all = true;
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
      default:
        steps.add(_stepFrom(arg));
    }
  }

  // A saved chain is data: `--from chain.yaml` replaces the inline steps.
  if (from != null) {
    if (steps.isNotEmpty) {
      context.stderr
        ..writeln('--from cannot be combined with inline steps')
        ..writeln(ExitProtocol.fixLine('use either --from or <plugin> steps'));
      return ExitProtocol.usage;
    }
    final file = File(p.isAbsolute(from) ? from : p.join(base, from));
    if (!file.existsSync()) {
      context.stderr
        ..writeln('chain file not found: ${file.path}')
        ..writeln(ExitProtocol.fixLine('pass a path to a chain.yaml'));
      return ExitProtocol.usage;
    }
    steps.addAll(parseChainYaml(file.readAsStringSync()));
  }

  if (steps.isEmpty) {
    context.stderr
      ..writeln('missing make step')
      ..writeln(ExitProtocol.fixLine(_usage));
    return ExitProtocol.usage;
  }

  // `--all` is the explicit "run the whole chain" spelling; without a chain
  // there is nothing for it to select, so it is accepted only beside --from.
  if (all && from == null) {
    context.stderr
      ..writeln('--all needs --from <chain.yaml>')
      ..writeln(ExitProtocol.fixLine('zfa make --all --from chain.yaml'));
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
