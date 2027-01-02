/// Gate 5 — compile smoke for `zfa make --check`.
///
/// `--check` must never write into the project's `lib/`, yet the only honest
/// compile verdict is a real `dart analyze`. So the planned files are
/// materialized into `.dart_tool/zfa_check_sandbox/<digest>_<nonce>/` (the
/// digest names the plan, the nonce the run, so concurrent checks never share
/// a directory), the project's
/// `lib/` tree and `package_config.json` are copied in beside them (the
/// config's project entry is `rootUri: "../"`, which resolves to the sandbox
/// root — so `lib/…` maps exactly as it does in the project), the analyzer runs
/// over the planned paths only, and the tree is torn down again
/// (zuraffa_codegen#124, locked rule 4). A sandbox an earlier run left behind
/// is reclaimed by a later check once it is [_staleSandboxAge] old.
///
/// The `lib/` copy is what makes an app-local import resolvable: a planned use
/// case names the consumer package's own types, and a sandbox holding only the
/// planned files answered `undefined_class` for every one of them
/// (zuraffa_codegen#349). Analyzing the planned paths rather than the whole
/// sandbox keeps the verdict about the planned slice, not pre-existing app
/// errors.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';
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
///
/// [buildRunnerTimeout] and [analyzeTimeout] bound the two spawned subprocesses:
/// a builder or analyzer that never returns is reported as a failed
/// [CheckOutcome] instead of hanging the command.
Future<CheckOutcome> runCheckSandbox({
  required String root,
  required List<FileOperation> operations,
  bool keepSandbox = false,
  ZfaProcessManager? processManager,
  Duration buildRunnerTimeout = const Duration(minutes: 10),
  Duration analyzeTimeout = const Duration(minutes: 5),
}) async {
  if (operations.isEmpty) {
    return const CheckOutcome.fromTrusted(
      ok: false,
      report: 'check: nothing was planned, so there is nothing to compile',
    );
  }
  final digest = _digestOf(operations);
  // The digest names the PLAN, not the RUN: two concurrent `zfa make --check`
  // invocations for the same operations would otherwise share one directory
  // and tear down each other's files mid-flight. The nonce is per call.
  final sandbox = Directory(
    p.join(
      root,
      '.dart_tool',
      'zfa_check_sandbox',
      '${digest}_${_sandboxNonce()}',
    ),
  );
  _pruneStaleSandboxes(root);
  sandbox.createSync(recursive: true);

  try {
    _seedProjectLibrary(root, sandbox);
    final sandboxRoot = p.canonicalize(sandbox.path);
    final deletedPaths = <String>{};
    for (final operation in operations) {
      final targetPath = p.canonicalize(p.join(sandboxRoot, operation.path));
      if (!p.isWithin(sandboxRoot, targetPath)) {
        return CheckOutcome.fromTrusted(
          ok: false,
          report: 'check: operation escapes sandbox: ${operation.path}',
        );
      }
      final target = File(targetPath);
      switch (operation.type) {
        case FileOperationType.create:
        case FileOperationType.update:
          target.parent.createSync(recursive: true);
          target.writeAsStringSync(operation.content ?? '');
        case FileOperationType.append:
          final existing = target.existsSync() ? target.readAsStringSync() : '';
          target.parent.createSync(recursive: true);
          target.writeAsStringSync(operation.resolvedContent(existing));
        case FileOperationType.delete:
          deletedPaths.add(operation.path);
          if (target.existsSync()) target.deleteSync();
      }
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
      // The root manifest is staged as-is, so its `workspace:` members must be
      // staged too or the staged workspace is incomplete and the sandbox build
      // answers `No workspace packages matching <member>` before the slice
      // compiles (zuraffa_codegen#2708).
      _copyWorkspaceMembers(root, sandbox);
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
      final ZfaProcessResult build;
      try {
        build = await processes.run(
          resolveDartExecutable(),
          ['run', 'build_runner', 'build', '--delete-conflicting-outputs'],
          workingDirectory: sandbox.path,
          timeout: buildRunnerTimeout,
        );
      } on TimeoutException {
        return CheckOutcome.fromTrusted(
          ok: false,
          report:
              'check: build_runner did not finish within '
              '${buildRunnerTimeout.inSeconds}s',
          sandboxPath: keepSandbox ? sandbox.path : null,
        );
      }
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

    final ZfaProcessResult result;
    try {
      result = await processes.run(
        resolveDartExecutable(),
        [
          'analyze',
          '--fatal-infos',
          // Only the planned files: the sandbox now carries a copy of the whole
          // project library, and a pre-existing app error is not this slice's red.
          for (final operation in operations)
            if (!deletedPaths.contains(operation.path))
              p.join(sandbox.path, operation.path),
        ],
        workingDirectory: sandbox.path,
        timeout: analyzeTimeout,
      );
    } on TimeoutException {
      return CheckOutcome.fromTrusted(
        ok: false,
        report:
            'check: dart analyze did not finish within '
            '${analyzeTimeout.inSeconds}s',
        sandboxPath: keepSandbox ? sandbox.path : null,
      );
    }
    final output = [
      result.stdout.trim(),
      result.stderr.trim(),
    ].where((s) => s.isNotEmpty).join('\n');
    return CheckOutcome.fromTrusted(
      ok: result.exitCode == 0,
      report: output.isNotEmpty
          ? output
          : result.exitCode == 0
          ? 'check: analyze clean'
          : 'check: dart analyze failed with exit code '
                '${result.exitCode} (no output)',
      sandboxPath: keepSandbox ? sandbox.path : null,
    );
  } finally {
    if (!keepSandbox) {
      try {
        if (sandbox.existsSync()) sandbox.deleteSync(recursive: true);
      } on FileSystemException {
        // A locked file (a Windows handle, a read-only directory) must not
        // replace the CheckOutcome this check already computed with a
        // cleanup error.
      }
    }
  }
}

/// Copies the project's `lib/` tree into [sandbox] before the planned files
/// are written over it, so an app-local import resolves as it does in the
/// project. A project without a `lib/` (a bare fixture) contributes nothing.
void _seedProjectLibrary(String root, Directory sandbox) {
  final projectLib = Directory(p.join(root, 'lib'));
  if (projectLib.existsSync()) {
    for (final entity in projectLib.listSync(recursive: true)) {
      if (entity is! File) continue;
      final target = File(
        p.join(sandbox.path, p.relative(entity.path, from: root)),
      );
      target.parent.createSync(recursive: true);
      target.writeAsBytesSync(entity.readAsBytesSync());
    }
  }
  // The project's analyzer options must reach the sandbox too, or
  // `dart analyze --fatal-infos` runs without the project's lints, strictness
  // and excludes (#2031).
  final analysisOptions = File(p.join(root, 'analysis_options.yaml'));
  if (analysisOptions.existsSync()) {
    final sandboxOptions = File(p.join(sandbox.path, 'analysis_options.yaml'));
    sandboxOptions.writeAsBytesSync(analysisOptions.readAsBytesSync());
  }
}

/// Whether [pubspec] declares `build_runner` under `dev_dependencies`.
///
/// Parsed, never matched as text: a `build_runner` line under `dependencies`,
/// in a comment, or inside a string is not the dev dependency the sandbox
/// builder needs.
bool _declaresBuildRunner(String pubspec) {
  final Object? document;
  try {
    document = loadYaml(pubspec);
  } on YamlException {
    return false;
  }
  if (document is! YamlMap) return false;
  final devDependencies = document['dev_dependencies'];
  return devDependencies is YamlMap &&
      devDependencies.containsKey('build_runner');
}

/// Copies the project's [name] manifest into [sandbox] when it exists.
///
/// A `path:` dependency or override is rewritten to an absolute path: read
/// verbatim from the sandbox, `../` points inside `.dart_tool/`, and pub
/// answers `No pubspec.yaml found for package …` instead of resolving the
/// package the project resolved (zuraffa_codegen#944). The lockfile is copied
/// as-is: its path entries carry a stale relative `description: {path: …}`
/// that pub re-resolves from the sandbox manifest, so the copy only pins the
/// versions the project already chose.
File? _copyManifest(String root, Directory sandbox, String name) {
  final source = File(p.join(root, name));
  if (!source.existsSync()) return null;
  final content = name == 'pubspec.lock'
      ? source.readAsStringSync()
      : _absolutePathDependencies(source.readAsStringSync(), root);
  return File(p.join(sandbox.path, name))..writeAsStringSync(content);
}

/// The manifest sections whose entries declare a dependency source.
const _dependencySections = {
  'dependencies',
  'dev_dependencies',
  'dependency_overrides',
};

/// [manifest]'s text with every relative `path:` dependency source resolved
/// against [projectRoot].
///
/// The rewrite is structural, never a bare `path:` line match: only the
/// `path:` entry of a dependency in one of [_dependencySections] is a source.
/// A plain `path: ^1.9.0` line constrains the `path` package, and rewriting it
/// textually produced `<root>/^1.9.0`, which pub rejects as an invalid version
/// constraint (zuraffa_codegen#944 review). The document's own text is kept
/// apart from the rewritten values, so comments and formatting survive.
String _absolutePathDependencies(String manifest, String projectRoot) {
  final YamlNode document;
  try {
    document = loadYamlNode(manifest);
  } on YamlException {
    return manifest;
  }
  if (document is! YamlMap) return manifest;
  final replacements = <({int start, int end, String text})>[];
  for (final section in _dependencySections) {
    final entries = document[section];
    if (entries is! YamlMap) continue;
    for (final source in entries.nodes.values) {
      if (source is! YamlMap) continue;
      final pathNode = source.nodes['path'];
      if (pathNode is! YamlScalar) continue;
      final raw = pathNode.value;
      if (raw is! String || raw.startsWith('file:') || p.isAbsolute(raw)) {
        continue;
      }
      final span = pathNode.span;
      final first = span.text.isEmpty ? '' : span.text[0];
      final quote = first == '"' || first == "'" ? first : '';
      final resolved = p.normalize(p.join(projectRoot, raw));
      replacements.add((
        start: span.start.offset,
        end: span.end.offset,
        text: '$quote$resolved$quote',
      ));
    }
  }
  var result = manifest;
  for (final replacement
      in replacements..sort((a, b) => b.start.compareTo(a.start))) {
    result = result.replaceRange(
      replacement.start,
      replacement.end,
      replacement.text,
    );
  }
  return result;
}

/// Materializes the workspace members [root] declares into [sandbox], at
/// their project-relative paths, so the staged root manifest names packages
/// that exist in the sandbox (zuraffa_codegen#2708).
///
/// The root manifest is copied verbatim apart from its path dependencies; its
/// `workspace:` list is not rewritten, so a member missing from the sandbox
/// leaves the staged workspace incomplete and the sandbox build answers
/// `No workspace packages matching <member>`. A member manifest gets the same
/// absolute-path rewrite the root manifest receives: a relative `path:`
/// inside the sandbox would resolve against the sandbox, not the project.
/// Member trees are copied without their own `.dart_tool` — the sandbox
/// resolves through the staged root manifest and the rewritten package config.
void _copyWorkspaceMembers(String root, Directory sandbox) {
  final pubspecFile = File(p.join(root, 'pubspec.yaml'));
  if (!pubspecFile.existsSync()) return;
  final YamlNode document;
  try {
    document = loadYamlNode(pubspecFile.readAsStringSync());
  } on YamlException {
    return;
  }
  if (document is! YamlMap) return;
  final members = document['workspace'];
  if (members is! YamlList) return;
  for (final entry in members) {
    if (entry is! String) continue;
    if (p.isAbsolute(entry)) continue; // workspace members are project-relative
    final source = Directory(p.join(root, entry));
    if (!File(p.join(source.path, 'pubspec.yaml')).existsSync()) continue;
    if (p.equals(p.canonicalize(source.path), p.canonicalize(root))) {
      continue; // the root is not its own member
    }
    _copyMemberTree(source, Directory(p.join(sandbox.path, entry)));
  }
}

/// Copies [source] into [target], rewriting every `pubspec.yaml` in the tree
/// against its own directory and skipping nested `.dart_tool` directories.
void _copyMemberTree(Directory source, Directory target) {
  target.createSync(recursive: true);
  for (final entity in source.listSync(recursive: false)) {
    final relative = p.relative(entity.path, from: source.path);
    if (entity is Directory) {
      if (p.basename(entity.path) == '.dart_tool') continue;
      _copyMemberTree(entity, Directory(p.join(target.path, relative)));
    } else if (entity is File) {
      final content = relative == 'pubspec.yaml'
          ? _absolutePathDependencies(entity.readAsStringSync(), source.path)
          : entity.readAsStringSync();
      File(p.join(target.path, relative)).writeAsStringSync(content);
    }
  }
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
  final project = p.canonicalize(projectRoot);
  for (final entry in packages) {
    if (entry is! Map) continue;
    final uri = entry['rootUri'];
    if (uri is! String) continue;
    final resolved = uri.startsWith('file:')
        ? p.fromUri(uri)
        : p.normalize(p.join(base, uri));
    final target = p.equals(p.canonicalize(resolved), project)
        ? sandboxRoot
        : resolved;
    final directoryUri = p.toUri(p.absolute(target)).toString();
    entry['rootUri'] = directoryUri.endsWith('/')
        ? directoryUri
        : '$directoryUri/';
  }
  return const JsonEncoder.withIndent('  ').convert(decoded);
}

/// A content digest so a repeated `--check` of the same plan is recognizable.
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

/// A per-process, per-call suffix keeping concurrent sandboxes apart.
///
/// The pid separates processes, the counter separates calls in one isolate,
/// and the clock separates isolates that start with the same counter.
int _sandboxCounter = 0;

String _sandboxNonce() =>
    '$pid-${_sandboxCounter++}-${DateTime.now().microsecondsSinceEpoch}';

/// How long an abandoned sandbox may live before a later check reclaims it.
///
/// One run is bounded by the two subprocess timeouts (15 minutes by default),
/// so an entry this old is a crash's leftover or a `--keep-sandbox` tree, never
/// a live run.
const _staleSandboxAge = Duration(hours: 24);

/// Reclaims sandbox directories an earlier run left behind.
///
/// The per-run nonce means a crashed run's directory is never reused, so
/// without this the sandbox root would grow one entry per crash and per
/// `--keep-sandbox`. Only entries older than [_staleSandboxAge] are removed: a
/// concurrent check's directory is minutes old at most and must survive.
void _pruneStaleSandboxes(String root) {
  final sandboxRoot = Directory(
    p.join(root, '.dart_tool', 'zfa_check_sandbox'),
  );
  if (!sandboxRoot.existsSync()) return;
  final cutoff = DateTime.now().subtract(_staleSandboxAge);
  try {
    for (final entity in sandboxRoot.listSync()) {
      try {
        if (entity.statSync().modified.isAfter(cutoff)) continue;
        entity.deleteSync(recursive: true);
      } on FileSystemException {
        // Best effort: a locked entry (or one a concurrent run just removed)
        // must not fail the check.
      }
    }
  } on FileSystemException {
    // The sandbox root itself vanished mid-scan: another run pruned it.
  }
}
