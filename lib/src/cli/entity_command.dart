/// The `zfa entity <subcommand>` group (issue #71 / ZCG-005).
///
/// Today it carries one subcommand — `migrate <Entity> --from <n> --to <m>` —
/// which emits the upcaster chain for a versioned entity (the codegen half of
/// schema migration). The command is a thin CLI shell over
/// [buildUpcasterLibrary]: it parses and validates the grammar, then writes the
/// deterministic library to `lib/migrations/<entity>_migrate.dart` under the
/// effective working directory.
///
/// **The archetype boundary (#734).** `zfa entity` does not scaffold an
/// archetype, and `zorphy create` does not migrate one:
///
/// - `zorphy create --archetype <entity|value|union|state|intent> --name <Name>`
///   is Layer 0's scaffolder: it writes the `$<Name>` spec and its
///   `<name>.zorphy.dart` part, then `zorphy build` emits the part.
/// - `EntityPlugin` emits that archetype contract (and its paired test) from
///   the descriptors during `zfa make`, so a generated application never
///   hand-writes a `$<Name>` archetype.
/// - `zfa entity migrate` owns the one thing neither does: the versioned
///   upcaster chain for an entity whose wire shape already changed.
library;

import 'package:args/args.dart';
import 'package:code_builder/code_builder.dart';
import 'package:path/path.dart' as p;

import '../core/builder/shared/naming.dart';
import '../core/context/file_system.dart';
import '../core/transaction/file_operation.dart';
import '../core/transaction/generation_transaction.dart';
import '../plugins/migrate/upcaster_emitter.dart';
import '../proof/receipt_verifier.dart';
import 'cli_runner.dart';
import 'exit_protocol.dart';

/// Builds the `entity` command group.
CliCommand entityCommand() => CliCommand(
  name: 'entity',
  usage:
      'entity subcommands: migrate <Entity> --from <n> --to <m>\n'
      '  (a new archetype is scaffolded by `zorphy create` and emitted by '
      '`zfa make`; `zfa entity` owns migration)',
  execute: (results, context) async {
    context.stdout.writeln(
      'usage: zfa entity migrate <Entity> --from <n> --to <m>',
    );
    return ExitProtocol.success;
  },
  children: [
    CliCommand(
      name: 'migrate',
      usage: 'emit the upcaster chain for a versioned entity',
      configure: (parser) => parser
        ..addOption('from', help: 'base schema version (>= 1)')
        ..addOption('to', help: 'target schema version (> --from)'),
      acceptsPositionals: true,
      execute: (results, context) => _runMigrate(results, context),
    ),
  ],
);

Future<int> _runMigrate(ArgResults results, CliRunContext context) async {
  final positional = results.rest;
  final fromRaw = results['from'] as String?;
  final toRaw = results['to'] as String?;
  int? fromVersion;
  int? toVersion;
  if (fromRaw != null) {
    fromVersion = int.tryParse(fromRaw);
    if (fromVersion == null) {
      context.stderr
        ..writeln('invalid integer "--from $fromRaw"')
        ..writeln(ExitProtocol.fixLine('pass a base-10 integer'));
      return ExitProtocol.usage;
    }
  }
  if (toRaw != null) {
    toVersion = int.tryParse(toRaw);
    if (toVersion == null) {
      context.stderr
        ..writeln('invalid integer "--to $toRaw"')
        ..writeln(ExitProtocol.fixLine('pass a base-10 integer'));
      return ExitProtocol.usage;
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
  final transaction = GenerationTransaction(
    extensionPlanner: ReceiptWriter.plan,
  );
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
