/// The `zfa migrate` command (issue #555).
///
/// Scans a tree for symbols v8 removed and prints each one's v8 replacement.
/// It is the migration half of the v7 -> v8 diagnostics whose table lives in
/// [V7SymbolMigration]; `zfa doctor` runs the same scan as a health check.
/// Findings exit with the repo's drift code (3): the tree is not migrated yet.
library;

import 'dart:convert';

import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/migration/v7_symbol_migration.dart';

/// Builds the `migrate` command.
CliCommand migrateCommand() => CliCommand(
  name: 'migrate',
  usage: 'scan a tree for removed v7 symbols and print their v8 replacements',
  acceptsPositionals: true,
  configure: (parser) => parser
    ..addOption('path', help: 'directory to scan (default: the run context)')
    ..addFlag(
      'json',
      negatable: false,
      help: 'print the findings as a JSON array',
    ),
  execute: (results, context) async {
    final root = results['path'] as String? ?? context.cwd ?? '.';
    final findings = const V7MigrationScanner().scanDirectory(root);
    final asJson = results['json'] == true;
    if (asJson) {
      context.stdout.writeln(
        jsonEncode([
          for (final finding in findings)
            {
              'path': finding.path,
              'line': finding.line,
              'v7': finding.v7,
              'v8': finding.v8,
              'hint': finding.migration.hint,
            },
        ]),
      );
    } else {
      for (final finding in findings) {
        context.stdout.writeln(finding);
      }
    }
    if (findings.isEmpty) {
      if (!asJson) {
        context.stdout.writeln('migrate: no removed v7 symbols found');
      }
      return ExitProtocol.success;
    }
    if (!asJson) {
      context.stdout.writeln(
        ExitProtocol.fixLine(
          'replace each v7 symbol with its v8 equivalent above',
        ),
      );
    }
    return ExitProtocol.drift;
  },
);
