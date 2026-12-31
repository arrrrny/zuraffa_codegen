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

import 'package:args/args.dart';
import 'package:path/path.dart' as p;

import 'package:zuraffa_codegen/src/cli/cli_runner.dart';
import 'package:zuraffa_codegen/src/cli/exit_protocol.dart';
import 'package:zuraffa_codegen/src/core/transaction/file_operation.dart';
import 'package:zuraffa_codegen/src/self_host/manifest_reader.dart';
import 'package:zuraffa_codegen/src/self_host/persistence_factory.dart';
import 'package:zuraffa_codegen/src/self_host/self_host_axes.dart';
import 'package:zuraffa_codegen/src/self_host/self_host_lockstep.dart';
import 'package:zuraffa_codegen/src/self_host/self_host_verifier.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_flutter_package_emitter.dart';
import 'package:zuraffa_codegen/src/self_host/zuraffa_flutter_testing.dart';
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
  configure: (parser) {
    _configureSelfHost(parser);
    parser.addFlag(
      'all',
      negatable: false,
      help:
          'emit both facades, strictly verify them, and check they are in '
          'lockstep with the pinned zuraffa_core version',
    );
  },
  execute: (results, context) async {
    if (results['all'] == true) {
      return _run(results, context, sub: 'all', coreBarrelPath: coreBarrelPath);
    }
    context.stdout.writeln(_verifyHelp);
    return ExitProtocol.success;
  },
  children: [
    CliCommand(
      name: 'emit',
      usage: 'generate the Layer 3 zuraffa + zuraffa_flutter packages',
      configure: _configureSelfHost,
      execute: (results, context) =>
          _run(results, context, sub: 'emit', coreBarrelPath: coreBarrelPath),
    ),
    CliCommand(
      name: 'verify',
      usage: 're-emit and diff against the target checkouts',
      configure: (parser) => _configureSelfHost(parser, verify: true),
      execute: (results, context) =>
          _run(results, context, sub: 'verify', coreBarrelPath: coreBarrelPath),
    ),
  ],
);

/// Declares the options the self-host operations read.
///
/// [verify] adds `--strict`; `emit` does not declare it, so `emit --strict`
/// The `--axes` vocabulary as the help text states it, derived from the axis
/// list the CLI actually accepts.
///
/// A help string is a promise: naming an axis the CLI no longer accepts sends a
/// consumer looking for a name that is refused, and omitting one it does accept
/// hides a real option. Both directions are drift, so the names come from
/// [SelfHostAxis.ordered] rather than from a second copy of the list (#575
/// dropped the `route` axis and left the prose naming it).
String _axesVocabulary() =>
    SelfHostAxis.ordered.map((axis) => axis.wireName).join(', ');

/// The spelled-out size of the axis vocabulary, for the same reason.
String _axesCountWord() =>
    const <int, String>{
      1: 'one',
      2: 'two',
      3: 'three',
      4: 'four',
      5: 'five',
      6: 'six',
      7: 'seven',
      8: 'eight',
      9: 'nine',
      10: 'ten',
    }[SelfHostAxis.ordered.length] ??
    '${SelfHostAxis.ordered.length}';

/// stays a grammar error instead of being silently ignored.
void _configureSelfHost(ArgParser parser, {bool verify = false}) {
  parser
    ..addOption('zuraffa', help: 'target checkout for the zuraffa package')
    ..addOption('zuraffa-flutter', help: 'target checkout for zuraffa_flutter')
    ..addOption(
      'core-barrel',
      help: 'path to the zuraffa_core allowlist barrel',
    )
    ..addOption(
      'axes',
      help:
          'comma-separated axis selection (${_axesVocabulary()}; '
          'absent = all ${_axesCountWord()})',
    )
    ..addOption(
      'persistence',
      help:
          'comma-separated persistence backend selection '
          '(${PersistenceMechanism.values.map((m) => m.wireName).join(', ')}; '
          'absent = all)',
    );
  if (verify) {
    parser.addFlag(
      'strict',
      negatable: false,
      help:
          'also flag extra files under the target lib/ the emitter never '
          'produced',
    );
  }
}

Future<int> _run(
  ArgResults results,
  CliRunContext context, {
  required String sub,
  String? coreBarrelPath,
}) async {
  // Resolve every explicit relative path option against the run
  // context (-C), never the process cwd (issue #2217). The defaults
  // (zuraffa/zuraffa_flutter under the context) follow the same base.
  final base = context.cwd ?? Directory.current.path;
  String resolve(String? explicit) => explicit == null
      ? base
      : (p.isAbsolute(explicit) ? explicit : p.join(base, explicit));

  final barrelOption = coreBarrelPath ?? results['core-barrel'] as String?;
  final barrel = barrelOption == null
      ? _resolveCoreBarrel(base)
      : resolve(barrelOption);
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

  final manifest = ManifestReader(coreBarrelPath: barrel).read();
  final zuraffaDir = resolve(results['zuraffa'] as String?);
  final flutterDir = resolve(results['zuraffa-flutter'] as String?);
  final axesRaw = results['axes'] as String?;
  final Set<SelfHostAxis> axes;
  if (axesRaw == null) {
    axes = SelfHostAxis.all;
  } else {
    try {
      axes = SelfHostAxis.parse(axesRaw);
    } on SelfHostAxisFormatException catch (error) {
      throw CliUsageException('self-host: ${error.message}');
    }
  }
  final persistenceRaw = results['persistence'] as String?;
  final List<PersistenceMechanism> persistenceMechanisms;
  if (persistenceRaw == null) {
    persistenceMechanisms = PersistenceMechanism.values;
  } else {
    try {
      persistenceMechanisms = PersistenceMechanism.parseSelection(
        persistenceRaw,
      );
    } on FormatException catch (error) {
      throw CliUsageException('self-host: ${error.message}');
    }
  }

  switch (sub) {
    case 'emit':
      await _writePackage(
        ZuraffaPackageEmitter().emit(
          manifest,
          axes: axes,
          persistenceMechanisms: persistenceMechanisms,
        ),
        zuraffaDir,
      );
      await _writePackage(
        ZuraffaFlutterPackageEmitter().emit(manifest),
        flutterDir,
      );
      // Issue 2079: the E2E drivers ship in the dev-only companion package,
      // emitted beside the facade under zuraffa_flutter_testing/.
      await _writePackage(
        const ZuraffaFlutterTestingEmitter().emitCompanionPackage(manifest),
        p.join(flutterDir, 'zuraffa_flutter_testing'),
      );
      context.stdout.writeln(
        'self-host emit: zuraffa (${manifest.capabilities.length} '
        'capabilities) + zuraffa_flutter (${manifest.bridges.length} bridges)'
        ' + zuraffa_flutter_testing (companion) '
        '${_axesSuffix(axes)} -> '
        '$zuraffaDir, $flutterDir',
      );
      return ExitProtocol.success;
    case 'verify':
      final result = await SelfHostVerifier().verify(
        manifest: manifest,
        zuraffaDir: zuraffaDir,
        zuraffaFlutterDir: flutterDir,
        strict: results['strict'] == true,
        axes: axes,
        persistenceMechanisms: persistenceMechanisms,
      );
      if (result.outcome == VerifyOutcome.notV8Target) {
        context.stderr.writeln('self-host verify: ${result.message}');
        context.stderr.writeln(
          ExitProtocol.fixLine(
            'run against a v8 Layer 3 checkout (zuraffa / zuraffa_flutter '
            'generated by `zfa self-host emit`)',
          ),
        );
        return ExitProtocol.usage;
      }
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
    case 'all':
      // Lockstep: the two facades are emitted and verified as one unit, then
      // checked against each other and the pinned kernel (issue #555). The
      // verify is strict by definition: `--all` is the whole-tree contract.
      await _writePackage(
        ZuraffaPackageEmitter().emit(
          manifest,
          axes: axes,
          persistenceMechanisms: persistenceMechanisms,
        ),
        zuraffaDir,
      );
      await _writePackage(
        ZuraffaFlutterPackageEmitter().emit(manifest),
        flutterDir,
      );
      // Issue 2079: the dev-only companion travels with the facade.
      await _writePackage(
        const ZuraffaFlutterTestingEmitter().emitCompanionPackage(manifest),
        p.join(flutterDir, 'zuraffa_flutter_testing'),
      );
      final verify = await SelfHostVerifier().verify(
        manifest: manifest,
        zuraffaDir: zuraffaDir,
        zuraffaFlutterDir: flutterDir,
        strict: true,
        axes: axes,
        persistenceMechanisms: persistenceMechanisms,
      );
      if (verify.outcome == VerifyOutcome.notV8Target) {
        context.stderr.writeln('self-host --all: ${verify.message}');
        return ExitProtocol.usage;
      }
      if (!verify.ok) {
        context.stderr.writeln(
          'self-host --all: DRIFT in ${verify.drifted.length} file(s):',
        );
        for (final path in verify.drifted) {
          context.stderr.writeln('  $path');
        }
        return ExitProtocol.drift;
      }
      final lockstep = const SelfHostLockstep().check(
        manifest: manifest,
        zuraffaDir: zuraffaDir,
        zuraffaFlutterDir: flutterDir,
      );
      if (!lockstep.ok) {
        for (final finding in lockstep.findings) {
          context.stderr.writeln(finding);
        }
        return ExitProtocol.drift;
      }
      context.stdout.writeln(
        'self-host --all: OK (zuraffa + zuraffa_flutter lockstep at '
        'zuraffa_core ${manifest.coreVersion})',
      );
      return ExitProtocol.success;
    default:
      context.stderr.writeln(
        'usage: zfa self-host <emit|verify> [--all] '
        '[--zuraffa <dir>] [--zuraffa-flutter <dir>] '
        '[--core-barrel <path>] [--strict] [--axes <list>] '
        '[--persistence <backends>]',
      );
      return ExitProtocol.usage;
  }
}

/// The `zfa self-host verify --help` text.
///
/// `final`, not `const`: the `--axes` vocabulary and its count are derived from
/// [SelfHostAxis.ordered], so the help cannot name an axis the CLI refuses.
final String _verifyHelp =
    'usage: zfa self-host verify [--zuraffa <dir>] '
    '[--zuraffa-flutter <dir>] [--core-barrel <path>] [--strict] '
    '[--axes <list>] [--persistence <backends>]\n'
    '\n'
    'Re-emits the Layer 3 packages and diffs them against the target checkouts.\n'
    'A target whose pubspec is not on the 8.x line is refused with exit 2\n'
    '("not a v8 Layer 3 checkout") instead of reporting permanent false drift.\n'
    '  --strict   also flag extra files under the target lib/ the emitter never\n'
    '             produced (manual edit / missing / extra file fails CI); a file\n'
    '             of an axis outside --axes is neither expected nor drift\n'
    '  --axes <list>  comma-separated axis selection both `emit` and `verify`\n'
    '             grade: ${_axesVocabulary()}\n'
    '             (absent = all ${_axesCountWord()}, the whole-tree contract)\n'
    '             The selection is the facade\'s accumulated content, because\n'
    '             the barrel and pubspec are derived from it alone: a per-axis\n'
    '             chain step states every axis that already landed plus its own\n'
    '             (persistence, then persistence,capability, ...), never a step\n'
    '             that drops an axis whose files the target still carries —\n'
    '             that tree no longer resolves against the derived pubspec.\n'
    '  --persistence <backends>  comma-separated persistence backend selection\n'
    '             both `emit` and `verify` grade: '
    '${PersistenceMechanism.values.map((m) => m.wireName).join(', ')}\n'
    '             (absent = all)';

/// The `emit` report's selection suffix: empty for the all-axis default, so the
/// default line is unchanged, and the stated names otherwise so a subset run
/// cannot be mistaken for a full one (issue #201).
String _axesSuffix(Set<SelfHostAxis> axes) {
  if (axes.containsAll(SelfHostAxis.ordered)) return '';
  final named = [
    for (final axis in SelfHostAxis.ordered)
      if (axes.contains(axis)) axis.wireName,
  ];
  return ' [axes: ${named.join(', ')}]';
}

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
