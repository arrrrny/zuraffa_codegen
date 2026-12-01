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
    final options = _Options.parse(rest, context);
    if (options == null) return ExitProtocol.usage;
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
        final result = await SelfHostVerifier().verify(
          manifest: manifest,
          zuraffaDir: zuraffaDir,
          zuraffaFlutterDir: flutterDir,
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
      default:
        context.stderr.writeln(
          'usage: zfa self-host <emit|verify> '
          '[--zuraffa <dir>] [--zuraffa-flutter <dir>] '
          '[--core-barrel <path>]',
        );
        return ExitProtocol.usage;
    }
  },
);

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
  const _Options({this.zuraffaDir, this.flutterDir, this.coreBarrel});

  final String? zuraffaDir;
  final String? flutterDir;
  final String? coreBarrel;

  /// Parses [args], or `null` on a grammar error (a flag missing its value).
  static _Options? parse(List<String> args, CliRunContext context) {
    String? zuraffa;
    String? flutter;
    String? core;
    for (var i = 0; i < args.length; i++) {
      final arg = args[i];
      if (i + 1 >= args.length) {
        context.stderr.writeln('self-host: missing value after $arg');
        return null;
      }
      final value = args[i + 1];
      switch (arg) {
        case '--zuraffa':
          zuraffa = value;
        case '--zuraffa-flutter':
          flutter = value;
        case '--core-barrel':
          core = value;
        default:
          context.stderr.writeln('self-host: unknown option $arg');
          return null;
      }
      i++;
    }
    return _Options(zuraffaDir: zuraffa, flutterDir: flutter, coreBarrel: core);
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
  for (final entry in packages) {
    if (entry is Map && entry['name'] == 'zuraffa_core') {
      var root = entry['rootUri'] as String? ?? '';
      if (root.startsWith('file://')) root = root.substring('file://'.length);
      return p.join(root, 'lib', 'zuraffa_core.dart');
    }
  }
  return null;
}
