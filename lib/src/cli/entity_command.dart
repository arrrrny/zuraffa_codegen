/// The `zfa entity <subcommand>` group (issue #71 / ZCG-005).
///
/// Today it carries one subcommand — `migrate <Entity> --from <n> --to <m>` —
/// which emits the upcaster chain for a versioned entity (the codegen half of
/// schema migration). The command is a thin CLI shell over
/// [buildUpcasterLibrary]: it parses and validates the grammar, then writes the
/// deterministic library to `lib/migrations/<entity>_migrate.dart` under the
/// effective working directory.
library;

import 'package:code_builder/code_builder.dart';
import 'package:path/path.dart' as p;

import '../core/builder/shared/naming.dart';
import '../core/context/file_system.dart';
import '../core/transaction/file_operation.dart';
import '../core/transaction/generation_transaction.dart';
import '../plugins/migrate/upcaster_emitter.dart';
import 'cli_runner.dart';
import 'exit_protocol.dart';
import 'strict_args.dart';

/// Builds the `entity` command group.
CliCommand entityCommand() => CliCommand(
  name: 'entity',
  usage: 'entity subcommands: migrate <Entity> --from <n> --to <m>',
  run: (args, context) async => _run(args, context),
);

Future<int> _run(List<String> args, CliRunContext context) async {
  if (args.isEmpty || args.contains('--help') || args.contains('-h')) {
    context.stdout.writeln(
      'usage: zfa entity migrate <Entity> --from <n> --to <m>',
    );
    return ExitProtocol.success;
  }

  rejectUnknownFlags(
    args,
    allowed: const {'--help', '-h'},
    valued: const {'--from', '--to'},
  );
  final subcommand = args.first;
  if (subcommand != 'migrate') {
    context.stderr
      ..writeln('unknown entity subcommand "$subcommand"')
      ..writeln(ExitProtocol.fixLine('run `zfa entity --help`'));
    return ExitProtocol.usage;
  }
  return _runMigrate(args.sublist(1), context);
}

Future<int> _runMigrate(List<String> args, CliRunContext context) async {
  final positional = <String>[];
  int? fromVersion;
  int? toVersion;

  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    if (arg == '--from' || arg == '--to') {
      if (i + 1 >= args.length) {
        context.stderr
          ..writeln('missing value after $arg')
          ..writeln(ExitProtocol.fixLine('run `zfa entity migrate --help`'));
        return ExitProtocol.usage;
      }
      final parsed = int.tryParse(args[i + 1]);
      if (parsed == null) {
        context.stderr
          ..writeln('invalid integer "$arg ${args[i + 1]}"')
          ..writeln(ExitProtocol.fixLine('pass a base-10 integer'));
        return ExitProtocol.usage;
      }
      if (arg == '--from') {
        fromVersion = parsed;
      } else {
        toVersion = parsed;
      }
      i++;
    } else if (arg.startsWith('-')) {
      context.stderr
        ..writeln('unknown flag "$arg"')
        ..writeln(ExitProtocol.fixLine('run `zfa entity migrate --help`'));
      return ExitProtocol.usage;
    } else {
      positional.add(arg);
    }
  }

  if (positional.isEmpty) {
    context.stderr
      ..writeln('missing entity name')
      ..writeln(
        ExitProtocol.fixLine(
          'run `zfa entity migrate <Entity> --from 1 --to 2`',
        ),
      );
    return ExitProtocol.usage;
  }
  if (positional.length > 1) {
    context.stderr
      ..writeln('expected exactly one entity name, got ${positional.length}')
      ..writeln(ExitProtocol.fixLine('run `zfa entity migrate <Entity> …`'));
    return ExitProtocol.usage;
  }

  final entity = positional.single;
  if (!_isValidEntityName(entity)) {
    context.stderr
      ..writeln('invalid entity name "$entity"')
      ..writeln(
        ExitProtocol.fixLine('use a PascalCase Dart type name (e.g. Product)'),
      );
    return ExitProtocol.usage;
  }

  if (fromVersion == null || toVersion == null) {
    context.stderr
      ..writeln('migrate requires both --from and --to')
      ..writeln(
        ExitProtocol.fixLine(
          'run `zfa entity migrate <Entity> --from 1 --to 2`',
        ),
      );
    return ExitProtocol.usage;
  }
  if (fromVersion < 1) {
    context.stderr
      ..writeln(
        '--from must be >= 1 (the base schema version), got $fromVersion',
      )
      ..writeln(ExitProtocol.fixLine('pass a --from of at least 1'));
    return ExitProtocol.usage;
  }
  if (fromVersion >= toVersion) {
    context.stderr
      ..writeln(
        '--to ($toVersion) must be greater than --from ($fromVersion): '
        'migrate only upgrades',
      )
      ..writeln(ExitProtocol.fixLine('pass a --to above --from'));
    return ExitProtocol.usage;
  }

  final library = buildUpcasterLibrary(
    entity: entity,
    fromVersion: fromVersion,
    toVersion: toVersion,
  );
  final source = library.accept(DartEmitter()).toString();

  final base = context.cwd ?? CliRunner.defaultCwd();
  final stem = snakeCase(entity);
  final relative = p.join('lib', 'migrations', '${stem}_migrate.dart');

  // Commit through a GenerationTransaction so the payload passes the same
  // DartFormatterSeam every other emitter uses (issue #127 / L2-006 Gate 3):
  // the written bytes are dart-format clean and the code_builder `, )`
  // artefact is resolved by the formatter.
  final transaction = GenerationTransaction();
  transaction.add(
    FileOperation.create(path: relative, content: source, force: true),
  );
  final result = await transaction.commit(FileSystem.create(root: base));
  if (!result.success) {
    final reasons = [...result.conflicts, ...result.errors];
    context.stderr
      ..writeln('failed to emit migrate$entity: ${reasons.join('; ')}')
      ..writeln(ExitProtocol.fixLine('fix the reported error and re-run'));
    return ExitProtocol.failure;
  }

  context.stdout.writeln(
    'emitted migrate$entity ($fromVersion -> $toVersion): $relative',
  );
  return ExitProtocol.success;
}

/// Whether [name] is a usable entity type name: a non-empty Dart identifier
/// starting with an uppercase letter, with no trailing or consecutive
/// underscores (so it flows into `snakeCase` and the file stem cleanly).
bool _isValidEntityName(String name) =>
    RegExp(r'^[A-Z][A-Za-z0-9]*(_[A-Za-z0-9]+)*$').hasMatch(name);
