/// Gate 5 — compile smoke for `zfa make --check`.
///
/// `--check` must never write into the project's `lib/`, yet the only honest
/// compile verdict is a real `dart analyze`. So the planned files are
/// materialized into `.dart_tool/zfa_check_sandbox/<digest>/`, the project's
/// `package_config.json` is copied in beside them (its project entry is
/// `rootUri: "../"`, which resolves to the sandbox root — so `lib/…` maps
/// exactly as it does in the project), the analyzer runs there, and the tree is
/// torn down again (zuraffa_codegen#124, locked rule 4).
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../cli/verify_command.dart' show resolveDartExecutable;
import '../core/transaction/file_operation.dart';

part 'check_sandbox.zorphy.dart';

/// The verdict of one sandbox compile.
///
/// A Zorphy value archetype (AGENTS.md rule 7): the generated `CheckOutcome`
/// owns equality, `hashCode`, `copyWith` and the wire codec.
@ZorphyValue()
@immutable
class $CheckOutcome {
  /// A verdict with the analyzer [report] and the kept [sandboxPath].
  const $CheckOutcome({
    required this.ok,
    required this.report,
    this.sandboxPath,
  });

  /// Whether `dart analyze --fatal-infos` accepted the materialized tree.
  final bool ok;

  /// Analyzer output, or a description of why the check could not run.
  final String report;

  /// The sandbox that was used, when it was kept (`--keep-sandbox`).
  final String? sandboxPath;
}

/// Materializes [operations] into an ephemeral package and analyses them.
Future<CheckOutcome> runCheckSandbox({
  required String root,
  required List<FileOperation> operations,
  bool keepSandbox = false,
  Future<ProcessResult> Function(List<String> argv, String workingDirectory)?
  runner,
}) async {
  if (operations.isEmpty) {
    return const CheckOutcome.fromTrusted(
      ok: false,
      report: 'check: nothing was planned, so there is nothing to compile',
    );
  }
  final digest = _digestOf(operations);
  final sandbox = Directory(
    p.join(root, '.dart_tool', 'zfa_check_sandbox', digest),
  );
  if (sandbox.existsSync()) sandbox.deleteSync(recursive: true);
  sandbox.createSync(recursive: true);

  try {
    for (final operation in operations) {
      final target = File(p.join(sandbox.path, operation.path));
      target.parent.createSync(recursive: true);
      target.writeAsStringSync(operation.content ?? '');
    }

    final packageConfig = File(
      p.join(root, '.dart_tool', 'package_config.json'),
    );
    if (!packageConfig.existsSync()) {
      return const CheckOutcome.fromTrusted(
        ok: false,
        report:
            'check: no .dart_tool/package_config.json — run `dart pub get` '
            'first',
      );
    }
    final sandboxConfig = File(
      p.join(sandbox.path, '.dart_tool', 'package_config.json'),
    )..parent.createSync(recursive: true);
    sandboxConfig.writeAsStringSync(packageConfig.readAsStringSync());

    final run = runner ?? _defaultRunner;
    final result = await run([
      'analyze',
      '--fatal-infos',
      sandbox.path,
    ], sandbox.path);
    final output = [
      '${result.stdout}'.trim(),
      '${result.stderr}'.trim(),
    ].where((s) => s.isNotEmpty).join('\n');
    return CheckOutcome.fromTrusted(
      ok: result.exitCode == 0,
      report: output.isEmpty ? 'check: analyze clean' : output,
      sandboxPath: keepSandbox ? sandbox.path : null,
    );
  } finally {
    if (!keepSandbox && sandbox.existsSync()) {
      sandbox.deleteSync(recursive: true);
    }
  }
}

Future<ProcessResult> _defaultRunner(
  List<String> argv,
  String workingDirectory,
) => Process.run(
  resolveDartExecutable(),
  argv,
  workingDirectory: workingDirectory,
);

/// A content digest so a repeated `--check` reuses the same sandbox path.
String _digestOf(List<FileOperation> operations) {
  final entries = [
    for (final operation in operations)
      '${operation.path}\u0000${operation.content ?? ''}',
  ]..sort();
  return sha256
      .convert(utf8.encode(entries.join('\u0001')))
      .toString()
      .substring(0, 16);
}
