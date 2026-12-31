/// The `zfa verify` subcommand (issue #62).
///
/// The gate `zfa init` promises an app passes: `dart pub get` + `dart analyze`
/// + `dart test` in the target project, mapped onto the [ExitProtocol]. The
/// command is the executable form of the issue's acceptance criterion —
/// "Generated app compiles and passes zfa verify".
///
/// Between `pub get` and `analyze` it runs the `proof.v2` header-skew gate
/// (issue #553): every generated artifact's provenance header must name the
/// `zuraffa_core` version `pubspec.lock` resolves, or the command answers
/// [ExitProtocol.drift] with a regeneration diagnostic.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'cli_runner.dart';
import 'exit_protocol.dart';
import 'process_manager.dart';
import 'proof_header_skew.dart';

/// Builds the `verify` command.
///
/// [processManager] defaults to [kLocalZfaProcessManager]; a test injects its
/// own [ZfaProcessManager] so it never invokes the real Dart toolchain.
CliCommand verifyCommand({ZfaProcessManager? processManager}) {
  final processes = processManager ?? kLocalZfaProcessManager;
  return CliCommand(
    name: 'verify',
    usage: 'gate a project: dart pub get + analyze + test',
    execute: (results, context) async => _run(context, processes),
  );
}

Future<int> _run(CliRunContext context, ZfaProcessManager processes) async {
  final base = context.cwd ?? CliRunner.defaultCwd();
  final pubspec = File(p.join(base, 'pubspec.yaml'));
  if (!pubspec.existsSync()) {
    context.stderr
      ..writeln('no pubspec.yaml in "$base"')
      ..writeln(
        ExitProtocol.fixLine(
          'run `zfa init <app>` first, or pass -C <project>',
        ),
      );
    return ExitProtocol.usage;
  }

  // A Flutter app is gated by the Flutter tool, not the Dart VM: `dart test`
  // cannot run a widget test, and `flutter analyze` is the analyzer the
  // project's Flutter plugins are registered with. The pubspec decides.
  final flutter = isFlutterProject(base);
  final tool = flutter ? resolveFlutterExecutable() : resolveDartExecutable();
  final label = flutter ? 'flutter' : 'dart';
  final out = context.stdout;
  out.writeln('verify ${p.basename(base)}${flutter ? ' (flutter)' : ''}');

  Future<int?> runStep(List<String> step) async {
    out.writeln('  $label ${step.join(' ')}');
    final result = await processes.run(tool, step, workingDirectory: base);
    if (result.exitCode == 0) return null;
    context.stderr.writeln(
      '`$label ${step.join(' ')}` failed (exit ${result.exitCode})',
    );
    final stepOut = result.stdout;
    final stepErr = result.stderr;
    if (stepOut.isNotEmpty) {
      context.stderr.writeln(stepOut);
    }
    if (stepErr.isNotEmpty) {
      context.stderr.writeln(stepErr);
    }
    context.stderr.writeln(
      ExitProtocol.fixLine('fix the failing step above and re-run'),
    );
    return ExitProtocol.failure;
  }

  // `pub get` first: it writes the `pubspec.lock` the header-skew gate reads,
  // so a lock-missing verdict would be a false red before it has run.
  final pubGet = await runStep(['pub', 'get']);
  if (pubGet != null) return pubGet;

  // Every generated artifact's `proof.v2` header must name the kernel the
  // lock resolves (issue #553): a skew is drift, and the diagnostic says how
  // to regenerate.
  final skew = checkProofHeaderSkew(base).diagnostic;
  if (skew != null) {
    context.stderr.writeln(skew);
    return ExitProtocol.drift;
  }

  for (final step in <List<String>>[
    const ['analyze'],
    // The fleet's shared-host rule caps test concurrency at 2; Flutter
    // ignores dart_test.yaml, so the flag must be passed explicitly.
    flutter ? const ['test', '--concurrency=2'] : const ['test'],
  ]) {
    final failure = await runStep(step);
    if (failure != null) return failure;
  }
  out.writeln('verify passed');
  return ExitProtocol.success;
}

/// Whether the project at [base] is a Flutter app.
///
/// The pubspec is the only signal that cannot drift: a Flutter package
/// declares the SDK dependency (`flutter:\n  sdk: flutter`), and nothing else
/// in a pure-Dart project does. A missing pubspec is not Flutter (the caller
/// already answered that as a usage error).
bool isFlutterProject(String base) {
  final pubspec = File(p.join(base, 'pubspec.yaml'));
  if (!pubspec.existsSync()) return false;
  Object? decoded;
  try {
    decoded = loadYaml(pubspec.readAsStringSync());
  } on YamlException {
    // A malformed pubspec is not a Flutter project we can reason about —
    // fail closed to pure-Dart rather than throwing out of the gate.
    return false;
  }
  if (decoded is! YamlMap) return false;
  // The SDK dependency can live in `dependencies` or `dev_dependencies`
  // (a dev-only `flutter_test` still means a Flutter app), and a trailing
  // comment must not hide it — the YAML parser handles both.
  for (final section in const ['dependencies', 'dev_dependencies']) {
    final deps = decoded[section];
    if (deps is! YamlMap) continue;
    for (final entry in deps.entries) {
      final constraint = entry.value;
      if (constraint is YamlMap && constraint['sdk'] == 'flutter') {
        return true;
      }
    }
  }
  return false;
}

/// Resolves the `flutter` executable to drive `verify` on a Flutter app.
///
/// `FLUTTER_ROOT` is the declared location when the environment carries it;
/// otherwise the tool is on `PATH` under its own name. Unlike
/// [resolveDartExecutable] there is no running-executable shortcut: `zfa`
/// never runs as `flutter`.
String resolveFlutterExecutable() {
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null && flutterRoot.isNotEmpty) {
    final candidate = p.join(flutterRoot, 'bin', 'flutter');
    if (File(candidate).existsSync()) return candidate;
  }
  return 'flutter';
}

/// Resolves the real `dart` executable to drive `verify`.
///
/// [Platform.resolvedExecutable] is the *running* executable — when `zfa` is
/// installed as a compiled binary that is `zfa`, not `dart`, so spawning it
/// with `pub`/`analyze`/`test` would fail. Resolve the VM's `dart` instead:
/// the running executable when it is a Dart VM, otherwise `dart` from
/// `FLUTTER_ROOT`/PATH, falling back to the VM name.
///
/// Any `dart` name is accepted, including Windows' `.exe`/`.bat` spellings
/// (`dart.exe`, `dart.bat`). The `flutter_tester` harness is not a VM and is
/// excluded — spawning it with `pub get` fails (issue #2180).
///
/// [resolvedExecutable] overrides the running executable: a test seam that
/// exercises the resolution decision without forking the VM.
String resolveDartExecutable({String? resolvedExecutable}) {
  final resolved = resolvedExecutable ?? Platform.resolvedExecutable;
  if (p.basename(resolved).startsWith('dart')) return resolved;
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null && flutterRoot.isNotEmpty) {
    final candidate = p.join(flutterRoot, 'bin', 'dart');
    if (File(candidate).existsSync()) return candidate;
    final cache = p.join(
      flutterRoot,
      'bin',
      'cache',
      'dart-sdk',
      'bin',
      'dart',
    );
    if (File(cache).existsSync()) return cache;
  }
  return 'dart';
}
