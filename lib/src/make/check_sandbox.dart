/// Gate 5 — compile smoke for `zfa make --check`.
///
/// `--check` must never write into the project's `lib/`, yet the only honest
/// compile verdict is a real `dart analyze`. So the planned files are
/// materialized into `.dart_tool/zfa_check_sandbox/<digest>/`, the project's
/// `lib/` tree and `package_config.json` are copied in beside them (the
/// config's project entry is `rootUri: "../"`, which resolves to the sandbox
/// root — so `lib/…` maps exactly as it does in the project), the analyzer runs
/// over the planned paths only, and the tree is torn down again
/// (zuraffa_codegen#124, locked rule 4).
///
/// The `lib/` copy is what makes an app-local import resolvable: a planned use
/// case names the consumer package's own types, and a sandbox holding only the
/// planned files answered `undefined_class` for every one of them
/// (zuraffa_codegen#349). Analyzing the planned paths rather than the whole
/// sandbox keeps the verdict about the planned slice, not pre-existing app
/// errors.
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:zorphy_annotation/zorphy_annotation.dart';

import '../cli/process_manager.dart';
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
  ZfaProcessManager? processManager,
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
    _seedProjectLibrary(root, sandbox);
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

    final processes = processManager ?? kLocalZfaProcessManager;
    final result = await processes.run(resolveDartExecutable(), [
      'analyze',
      '--fatal-infos',
      // Only the planned files: the sandbox now carries a copy of the whole
      // project library, and a pre-existing app error is not this slice's red.
      for (final operation in operations) p.join(sandbox.path, operation.path),
    ], workingDirectory: sandbox.path);
    final output = [
      result.stdout.trim(),
      result.stderr.trim(),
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

/// Copies the project's `lib/` tree into [sandbox] before the planned files
/// are written over it, so an app-local import resolves as it does in the
/// project. A project without a `lib/` (a bare fixture) contributes nothing.
void _seedProjectLibrary(String root, Directory sandbox) {
  final projectLib = Directory(p.join(root, 'lib'));
  if (!projectLib.existsSync()) return;
  for (final entity in projectLib.listSync(recursive: true)) {
    if (entity is! File) continue;
    final target = File(
      p.join(sandbox.path, p.relative(entity.path, from: root)),
    );
    target.parent.createSync(recursive: true);
    target.writeAsBytesSync(entity.readAsBytesSync());
  }
}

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
