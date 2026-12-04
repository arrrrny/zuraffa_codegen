/// The `zfa self-host` command (ZCG-011 / issue #45).
///
/// `zfa self-host emit` deterministically generates the `zuraffa` and
/// `zuraffa_flutter` Layer 3 packages from `zuraffa_core`'s allowlist;
/// `zfa self-host verify` re-emits them and diffs SHA-256 hashes against the
/// target checkouts, exiting the repo's drift code on any manual change. The
/// command is a pure function of its arguments and the resolved manifest, so it
/// is exercised end-to-end against temp directories.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/self_host/layer3_manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/self_host_verifier.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_flutter_package_emitter.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_package_emitter.dart';

/// Builds the `self-host` command.
///
/// [coreBarrelPath] overrides the `zuraffa_core` allowlist barrel (used by
/// tests); when omitted it is resolved from the resolved `zuraffa_core`
/// package. The target directories default to `zuraffa` / `zuraffa_flutter`
/// under the run context's working directory.
CliCommand selfHostCommand({String? coreBarrelPath}) => CliCommand(
  name: 'self-host',
  usage: 'emit or verify the Layer 3 zuraffa + zuraffa_flutter packages',
  run: (args, context) async {
    final sub = args.isEmpty ? 'help' : args.first;
    final rest = args.length > 1 ? args.sublist(1) : <String>[];
    // Grammar errors throw CliUsageException so the runner funnel renders the
    // standard `--> fix: run `zfa self-host --help`` line uniformly, whether the
    // bad flag sits in the subcommand position or after a valid subcommand.
    final options = _Options.parse(rest);
    // Reject flags that do not apply to the chosen subcommand rather than
    // parsing and silently ignoring them (e.g. `emit --strict`).
    if (sub == 'emit' && options.strict) {
      context.stderr.writeln('self-host: --strict applies only to verify');
      return ExitProtocol.usage;
    }
    if ((sub == 'help' || sub == '--help') && options.strict) {
      context.stderr.writeln('self-host: --strict applies only to verify');
      return ExitProtocol.usage;
    }
    final barrel =
        coreBarrelPath ?? options.coreBarrel ?? _resolveCoreBarrel(context.cwd);
    if (barrel == null || !File(barrel).existsSync()) {
      context.stderr.writeln(
        'self-host: zuraffa_core allowlist barrel not found'
        '${barrel == null ? '' : ' at $barrel'}',
      );
      context.stderr.writeln(
        ExitProtocol.fixLine(
          'pass --core-barrel <path> or run from a resolved package',
        ),
      );
      return ExitProtocol.usage;
    }

    final manifest = Layer3ManifestReader(coreBarrelPath: barrel).read();
    final zuraffaDir =
        options.zuraffaDir ?? p.join(context.cwd ?? '.', 'zuraffa');
    final flutterDir =
        options.flutterDir ?? p.join(context.cwd ?? '.', 'zuraffa_flutter');

    switch (sub) {
      case 'emit':
        await _writePackage(ZuraffaPackageEmitter().emit(manifest), zuraffaDir);
        await _writePackage(
          ZuraffaFlutterPackageEmitter().emit(manifest),
          flutterDir,
        );
        context.stdout.writeln(
          'self-host emit: zuraffa (${manifest.capabilities.length} '
          'capabilities) + zuraffa_flutter '
          '(${manifest.bridges.length} bridges) -> $zuraffaDir, $flutterDir',
        );
        return ExitProtocol.success;
      case 'verify':
        if (options.help) {
          context.stdout.writeln(_verifyHelp);
          return ExitProtocol.success;
        }
        final result = await SelfHostVerifier().verify(
          manifest: manifest,
          zuraffaDir: zuraffaDir,
          zuraffaFlutterDir: flutterDir,
          strict: options.strict,
        );
        if (result.ok) {
          context.stdout.writeln('self-host verify: OK (byte-identical)');
          return ExitProtocol.success;
        }
        context.stderr.writeln(
          'self-host verify: DRIFT in ${result.drifted.length} file(s):',
        );
        for (final path in result.drifted) {
          context.stderr.writeln('  $path');
        }
        context.stderr.writeln(
          ExitProtocol.fixLine('run `zfa self-host emit` to regenerate'),
        );
        return ExitProtocol.drift;
      case 'help':
      case '--help':
        context.stdout.writeln(_verifyHelp);
        return ExitProtocol.success;
      default:
        if (sub.startsWith('-')) {
          throw CliUsageException('self-host: unknown option $sub');
        }
        context.stderr.writeln(
          'usage: zfa self-host <emit|verify> '
          '[--zuraffa <dir>] [--zuraffa-flutter <dir>] '
          '[--core-barrel <path>] [--strict]',
        );
        return ExitProtocol.usage;
    }
  },
);

/// The `zfa self-host verify --help` text.
const String _verifyHelp =
    'usage: zfa self-host verify [--zuraffa <dir>] '
    '[--zuraffa-flutter <dir>] [--core-barrel <path>] [--strict]\n'
    '\n'
    'Re-emits the Layer 3 packages and diffs them against the target checkouts.\n'
    '  --strict   also flag extra files under the target lib/ the emitter never\n'
    '             produced (manual edit / missing / extra file fails CI)';

/// Writes each file operation under [rootDir].
Future<void> _writePackage(
  List<FileOperation> operations,
  String rootDir,
) async {
  for (final op in operations) {
    final file = File(p.join(rootDir, op.path));
    await file.parent.create(recursive: true);
    await file.writeAsString(op.content!);
  }
}

/// The parsed `--zuraffa` / `--zuraffa-flutter` / `--core-barrel` options.
class _Options {
  const _Options({
    this.zuraffaDir,
    this.flutterDir,
    this.coreBarrel,
    this.strict = false,
    this.help = false,
  });

  final String? zuraffaDir;
  final String? flutterDir;
  final String? coreBarrel;

  /// Whether `--strict` was passed (extra-file gate on `verify`).
  final bool strict;

  /// Whether `--help` was passed (print the `verify` usage and exit 0).
  final bool help;

  /// Parses [args], throwing [CliUsageException] on a grammar error.
  ///
  /// A token that does not start with `--` is a stray positional and is
  /// rejected as such (rather than being mistaken for a flag missing its
  /// value). Both `--flag value` and `--flag=value` forms are accepted for
  /// value-taking flags; `--strict` and `--help` are boolean and take none.
  /// Every grammar error throws so the [CliRunner] funnel prints the standard
  /// per-command `--> fix:` line (issue #134 review).
  static _Options parse(List<String> args) {
    String? zuraffa;
    String? flutter;
    String? core;
    var strict = false;
    var help = false;
    for (var i = 0; i < args.length; i++) {
      final arg = args[i];
      if (!arg.startsWith('--')) {
        throw CliUsageException('self-host: unexpected argument $arg');
      }
      final eq = arg.indexOf('=');
      final name = eq < 0 ? arg : arg.substring(0, eq);
      final inline = eq < 0 ? null : arg.substring(eq + 1);
      // Boolean flags take no value; `--strict=…` is a grammar error.
      if (name == '--strict' || name == '--help') {
        if (inline != null) {
          throw CliUsageException('self-host: $name takes no value');
        }
        if (name == '--strict') strict = true;
        if (name == '--help') help = true;
        continue;
      }
      final String value;
      if (inline != null) {
        value = inline;
      } else {
        if (i + 1 >= args.length) {
          throw CliUsageException('self-host: missing value after $name');
        }
        value = args[++i];
      }
      switch (name) {
        case '--zuraffa':
          zuraffa = value;
        case '--zuraffa-flutter':
          flutter = value;
        case '--core-barrel':
          core = value;
        default:
          throw CliUsageException('self-host: unknown option $name');
      }
    }
    return _Options(
      zuraffaDir: zuraffa,
      flutterDir: flutter,
      coreBarrel: core,
      strict: strict,
      help: help,
    );
  }
}

/// Resolves the `zuraffa_core` allowlist barrel from [cwd]'s resolved
/// `package_config.json`, or `null` when it cannot be found.
String? _resolveCoreBarrel(String? cwd) {
  final config = File(p.join(cwd ?? '.', '.dart_tool', 'package_config.json'));
  if (!config.existsSync()) return null;
  final decoded = jsonDecode(config.readAsStringSync());
  if (decoded is! Map) return null;
  final packages = decoded['packages'];
  if (packages is! List) return null;
  // A `rootUri` is written relative to the `package_config.json` file itself
  // (e.g. `../../zuraffa_core` for a path dep), so it must be resolved against
  // the config's own directory — not the process CWD, which from the package
  // root lands two levels too high.
  final configDir = p.dirname(config.absolute.path);
  for (final entry in packages) {
    if (entry is Map && entry['name'] == 'zuraffa_core') {
      final root = _resolveRootUri(
        entry['rootUri'] as String? ?? '',
        configDir,
      );
      return p.join(root, 'lib', 'zuraffa_core.dart');
    }
  }
  return null;
}

/// Resolves a `package_config.json` `rootUri` against [configDir].
///
/// `file://` URIs are percent-decoded to a filesystem path; relative URIs are
/// joined against [configDir]; absolute paths pass through unchanged.
String _resolveRootUri(String rootUri, String configDir) {
  if (rootUri.startsWith('file://')) {
    final path = Uri.file(
      Uri.decodeComponent(rootUri.substring('file://'.length)),
    ).toFilePath();
    return p.isAbsolute(path) ? path : p.join(configDir, path);
  }
  return p.isAbsolute(rootUri) ? rootUri : p.join(configDir, rootUri);
}
