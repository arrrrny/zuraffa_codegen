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
    final processes = processManager ?? kLocalZfaProcessManager;

    // A planned library carrying `part '*.zorphy.dart'` / `part '*.zfa.dart'`
    // does not analyze until build_runner has generated those parts. When the
    // project configures the builder, run it in the sandbox first; skipping it
    // reported every such plan as a missing-part failure.
    final buildYaml = File(p.join(root, 'build.yaml'));
    final pubspec = File(p.join(root, 'pubspec.yaml'));
    final buildRunner =
        buildYaml.existsSync() &&
        pubspec.existsSync() &&
        _declaresBuildRunner(pubspec.readAsStringSync());
    if (buildRunner) {
      File(p.join(sandbox.path, 'build.yaml'))
          .writeAsStringSync(buildYaml.readAsStringSync());
      // The sandbox is not the project: a relative `path:` dependency would
      // resolve against the sandbox's own ancestors. Copy the manifests that
      // shaped the project's resolution with every path made absolute, so a
      // `pub` run inside the sandbox solves the same local packages
      // (zuraffa_codegen#944).
      for (final manifest in const [
        'pubspec.yaml',
        'pubspec_overrides.yaml',
        'pubspec.lock',
      ]) {
        _copyManifest(root, sandbox, manifest);
      }
    }

    final sandboxConfig = File(
      p.join(sandbox.path, '.dart_tool', 'package_config.json'),
    )..parent.createSync(recursive: true);
    // `rootUri`s are often relative to the ORIGINAL `.dart_tool`, so a verbatim
    // copy points them at the sandbox's own ancestors instead. Rewrite each to
    // an absolute file URI, keeping the project's own entry pointed at the
    // sandbox so `lib/…` is the materialized copy, not the live tree. Written
    // after the manifests so the inherited config is newer than the pubspec a
    // `dart run` compares it against.
    sandboxConfig.writeAsStringSync(
      _rewrittenPackageConfig(
        packageConfig,
        projectRoot: root,
        sandboxRoot: sandbox.path,
      ),
    );

    if (buildRunner) {
      final build = await processes.run(resolveDartExecutable(), [
        'run',
        'build_runner',
        'build',
        '--delete-conflicting-outputs',
      ], workingDirectory: sandbox.path);
      if (build.exitCode != 0) {
        final buildOutput = [
          build.stdout.trim(),
          build.stderr.trim(),
        ].where((s) => s.isNotEmpty).join('\n');
        return CheckOutcome.fromTrusted(
          ok: false,
          report: buildOutput.isEmpty
              ? 'check: build_runner failed (exit ${build.exitCode})'
              : buildOutput,
          sandboxPath: keepSandbox ? sandbox.path : null,
        );
      }
    }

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

/// Whether [pubspec] declares the `build_runner` dev dependency.
bool _declaresBuildRunner(String pubspec) =>
    RegExp(r'^\s*build_runner\s*:', multiLine: true).hasMatch(pubspec);

/// Copies the project's [name] manifest into [sandbox] when it exists.
///
/// A `path:` dependency or override is rewritten to an absolute path: read
/// verbatim from the sandbox, `../` points inside `.dart_tool/`, and pub
/// answers `No pubspec.yaml found for package …` instead of resolving the
/// package the project resolved (zuraffa_codegen#944). A lockfile carries no
/// paths and is copied as-is, so the sandbox solves the versions the project
/// already chose.
File? _copyManifest(String root, Directory sandbox, String name) {
  final source = File(p.join(root, name));
  if (!source.existsSync()) return null;
  final content = name == 'pubspec.lock'
      ? source.readAsStringSync()
      : _absolutePathDependencies(source.readAsStringSync(), root);
  return File(p.join(sandbox.path, name))..writeAsStringSync(content);
}

/// [manifest]'s text with every relative `path:` dependency resolved against
/// [projectRoot].
String _absolutePathDependencies(String manifest, String projectRoot) {
  final pattern = RegExp(
    r'''^(\s*path:\s*)(["']?)([^"'\s#]+)(["']?)(\s*#.*)?$''',
  );
  return manifest
      .split('\n')
      .map((line) {
        final match = pattern.firstMatch(line);
        if (match == null) return line;
        final raw = match.group(3)!;
        if (raw.startsWith('file:') || p.isAbsolute(raw)) return line;
        final resolved = p.normalize(p.join(projectRoot, raw));
        return '${match.group(1)}${match.group(2)}$resolved'
            '${match.group(4)}${match.group(5) ?? ''}';
      })
      .join('\n');
}

/// [config]'s contents with every `rootUri` resolved to an absolute directory
/// URI.
///
/// A relative `rootUri` is resolved against [config]'s own directory (where
/// pub wrote it), never against the sandbox's `.dart_tool`. The package whose
/// root is [projectRoot] is re-pointed at [sandboxRoot] so its `lib/` is the
/// sandbox's materialized copy.
String _rewrittenPackageConfig(
  File config, {
  required String projectRoot,
  required String sandboxRoot,
}) {
  final source = config.readAsStringSync();
  final decoded = jsonDecode(source);
  if (decoded is! Map<String, Object?>) return source;
  final packages = decoded['packages'];
  if (packages is! List) return source;
  final base = config.parent.absolute.path;
  final project = p.normalize(p.absolute(projectRoot));
  for (final entry in packages) {
    if (entry is! Map) continue;
    final uri = entry['rootUri'];
    if (uri is! String) continue;
    final resolved = uri.startsWith('file:')
        ? p.fromUri(uri)
        : p.normalize(p.join(base, uri));
    final target = p.normalize(resolved) == project ? sandboxRoot : resolved;
    final directoryUri = p.toUri(p.absolute(target)).toString();
    entry['rootUri'] = directoryUri.endsWith('/')
        ? directoryUri
        : '$directoryUri/';
  }
  return const JsonEncoder.withIndent('  ').convert(decoded);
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
