/// `mutation_gate` — the up-front v8 quality gate (ZCG-001 / issue #35).
///
/// Usage:
///   dart run tool/mutation_gate.dart --check-tdd-pairing [dir…]
///   dart run tool/mutation_gate.dart --config mutation-test.xml [--strict]
///
/// `--check-tdd-pairing` fails (exit 1) when any `lib/src/**.dart` lacks a
/// paired `test/**_test.dart`. The config mode applies each textual mutant to
/// the configured targets, runs the configured test command, and — under
/// `--strict` — fails unless `survivedCount == 0` and pairing is clean.
library;

import 'dart:io';

import 'package:zuraffa_codegen/src/mutation/mutation_gate.dart';

Future<void> main(List<String> args) async {
  if (args.contains('--check-tdd-pairing')) {
    final dirs = args
        .skipWhile((a) => a != '--check-tdd-pairing')
        .skip(1)
        .where((a) => !a.startsWith('--'))
        .toList();
    final targets = dirs.isEmpty ? ['lib/src'] : dirs;
    final report = checkTddPairing(Directory.current.path, targets);
    if (report.ok) {
      stdout.writeln('tdd-pairing: OK (${targets.join(', ')})');
      exit(0);
    }
    stderr.writeln(
      'tdd-pairing: ${report.unpaired.length} unpaired source(s):',
    );
    for (final f in report.unpaired) {
      stderr.writeln('  $f -> ${pairedTestPath(f)} (missing)');
    }
    exit(1);
  }

  final configIdx = args.indexOf('--config');
  if (configIdx == -1 || configIdx + 1 >= args.length) {
    stderr.writeln(
      'usage: mutation_gate --check-tdd-pairing [dir…] | '
      '--config <mutation-test.xml> [--strict]',
    );
    exit(64);
  }
  final strict = args.contains('--strict');
  final configPath = args[configIdx + 1];
  final configFile = File(configPath);
  if (!configFile.existsSync()) {
    stderr.writeln('config not found: $configPath');
    exit(66);
  }

  final MutationConfig config;
  try {
    config = parseMutationConfig(configFile.readAsStringSync());
  } on MutationConfigError catch (e) {
    stderr.writeln('invalid config: ${e.message}');
    exit(65);
  }

  stdout.writeln('mutation_gate: targets=${config.targetDirs.join(', ')}');
  stdout.writeln('mutation_gate: test-command="${config.testCommand}"');
  final report = runMutationGate(
    repoRoot: Directory.current.path,
    config: config,
    sourceDirs: config.targetDirs,
  );

  stdout.writeln(
    'mutation_gate: total=${report.total} survived=${report.survived}',
  );
  for (final s in report.survivors) {
    stdout.writeln('  SURVIVED $s');
  }
  if (!report.pairing.ok) {
    stdout.writeln(
      'mutation_gate: unpaired sources: ${report.pairing.unpaired.join(', ')}',
    );
  }

  if (strict && !report.strictOk) {
    stderr.writeln('mutation_gate: STRICT FAILED');
    exit(1);
  }
  stdout.writeln('mutation_gate: PASS');
  exit(0);
}
