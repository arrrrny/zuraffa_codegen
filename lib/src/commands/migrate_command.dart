/// The `zfa migrate` command (issue #555).
///
/// Scans a tree for symbols v8 removed and prints each one's v8 replacement.
/// It is the migration half of the v7 -> v8 diagnostics whose table lives in
/// [LegacySymbolMigration]; `zfa doctor` runs the same scan as a health check.
/// Findings exit with the repo's drift code (3): the tree is not migrated yet.
///
/// The `v7-to-v8` subcommand (zuraffa_codegen#741) is the codemod half: it
/// rewrites the mechanical v7 shapes and reports the rest with the exact
/// `ZFA0NN` proof code.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/migration/legacy_symbol_migration.dart';
import 'package:zuraffa_codegen/src/plugins/migrate/legacy_to_current_codemod.dart';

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
    final root = _scanRoot(results.rest, results['path'] as String?, context);
    final findings = const LegacyMigrationScanner().scanDirectory(root);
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
  children: [v7ToV8Command()],
);

/// Builds the `v7-to-v8` codemod subcommand (zuraffa_codegen#741).
///
/// Rewrites every mechanical v7 shape the crate can express and prints the
/// sites left for a human with their exact `ZFA0NN` code and fix hint.
/// `--apply` writes the rewritten files; without it the report is a dry run.
/// Exit is the drift code (3) while any file would change or any diagnostic
/// remains, so the command doubles as a gate.
CliCommand v7ToV8Command() => CliCommand(
  name: 'v7-to-v8',
  usage: 'rewrite v7 zuraffa code onto v8 and report what needs a human',
  acceptsPositionals: true,
  configure: (parser) => parser
    ..addOption('path', help: 'directory to migrate (default: the run context)')
    ..addFlag(
      'apply',
      negatable: false,
      help: 'write the rewritten files instead of a dry run',
    )
    ..addFlag(
      'json',
      negatable: false,
      help: 'print the report as a JSON array',
    ),
  execute: (results, context) async {
    final root = _scanRoot(results.rest, results['path'] as String?, context);
    final apply = results['apply'] == true;
    final asJson = results['json'] == true;
    final codemod = LegacyToCurrentCodemod(
      zuraffaMajorVersion: _resolvedZuraffaMajor(root),
    );
    final reports = <LegacyToCurrentFileResult>[];
    for (final path in _dartFilesUnder(root)) {
      final source = File(path).readAsStringSync();
      final report = codemod.migrate(
        path: p.relative(path, from: root),
        source: source,
      );
      if (apply && report.changed) {
        File(path).writeAsStringSync(report.output);
      }
      reports.add(report);
    }
    final changed = reports.where((report) => report.changed).length;
    final remaining = reports.fold<int>(
      0,
      (sum, report) => sum + report.diagnostics.length,
    );
    if (asJson) {
      context.stdout.writeln(
        jsonEncode([
          for (final report in reports)
            {
              'path': report.path,
              'changed': report.changed,
              'edits': [
                for (final edit in report.edits)
                  {'line': edit.line, 'reason': edit.reason},
              ],
              'diagnostics': [
                for (final diagnostic in report.diagnostics)
                  {
                    'code': diagnostic.code,
                    'line': diagnostic.line,
                    'column': diagnostic.column,
                    'message': diagnostic.message,
                    'fix': diagnostic.rule.fixHint,
                  },
              ],
            },
        ]),
      );
    } else {
      for (final report in reports) {
        for (final line in report.reportLines) {
          context.stdout.writeln(line);
        }
      }
      context.stdout.writeln(
        apply
            ? 'migrate v7-to-v8: $changed file(s) rewritten, '
                  '$remaining site(s) need a human'
            : 'migrate v7-to-v8: $changed file(s) would be rewritten, '
                  '$remaining site(s) need a human (re-run with --apply)',
      );
    }
    // A dry run stays in drift while anything WOULD change; an --apply run has
    // already written those changes, so only what it could not rewrite counts.
    final pending = apply ? 0 : changed;
    if (pending == 0 && remaining == 0) return ExitProtocol.success;
    return ExitProtocol.drift;
  },
);

/// The directory a migrate command scans: at most one positional path,
/// mutually exclusive with `--path`, so a stray path can never silently fall
/// back to the cwd.
String _scanRoot(
  List<String> positional,
  String? pathOption,
  CliRunContext context,
) {
  if (positional.length > 1) {
    throw CliUsageException(
      'expected at most one path, got ${positional.length}: '
      '${positional.join(' ')}',
    );
  }
  if (positional.isNotEmpty && pathOption != null) {
    throw CliUsageException(
      'give the directory either as the positional path or with --path, '
      'not both',
    );
  }
  // Resolve an explicit relative path (positional or --path) against the run
  // context (-C), never the process cwd; with no explicit path the root is
  // the run context itself (issue #2217).
  final base = context.cwd ?? Directory.current.path;
  final explicit = positional.isNotEmpty ? positional.first : pathOption;
  if (explicit == null) return p.absolute(base);
  return p.isAbsolute(explicit) ? explicit : p.join(base, explicit);
}

/// Every `.dart` file under [root], sorted, skipping hidden trees and build/.
///
/// Ignore is decided on the path RELATIVE to [root] — only the segments inside
/// the scanned root — so a root that is `.` or sits under a `.worktrees/`/
/// `build/` ancestor does not mark every file ignored.
List<String> _dartFilesUnder(String root) {
  final directory = Directory(root);
  if (!directory.existsSync()) return const <String>[];
  final paths =
      directory
          .listSync(recursive: true, followLinks: false)
          .whereType<File>()
          .map((file) => file.path)
          .where((path) => path.endsWith('.dart'))
          .where(
            (path) =>
                !isIgnoredRelativePath(p.relative(path, from: directory.path)),
          )
          .toList()
        ..sort();
  return paths;
}

/// The major version of the `zuraffa` package [root] resolves, or `null`.
///
/// Read from `.dart_tool/package_config.json` (the one declaration of what a
/// migrated app actually resolves) and the package's own `pubspec.yaml`; a
/// tree that has not run `pub get` reports nothing.
int? _resolvedZuraffaMajor(String root) {
  final config = File(p.join(root, '.dart_tool', 'package_config.json'));
  if (!config.existsSync()) return null;
  try {
    final decoded = jsonDecode(config.readAsStringSync());
    if (decoded is! Map) return null;
    final packages = decoded['packages'];
    if (packages is! List) return null;
    for (final entry in packages) {
      if (entry is! Map || entry['name'] != 'zuraffa') continue;
      final rootUri = entry['rootUri'];
      if (rootUri is! String) return null;
      final uri = Uri.parse(rootUri);
      final directory = uri.isAbsolute
          ? uri.toFilePath()
          : p.normalize(p.join(p.dirname(config.path), uri.path));
      final pubspec = File(p.join(directory, 'pubspec.yaml'));
      if (!pubspec.existsSync()) return null;
      for (final line in pubspec.readAsLinesSync()) {
        if (!line.startsWith('version:')) continue;
        return int.tryParse(
          line.substring('version:'.length).trim().split('.').first,
        );
      }
      return null;
    }
  } on FormatException {
    return null;
  }
  return null;
}
