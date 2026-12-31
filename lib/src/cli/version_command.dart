/// The `zfa --version` / `-v` command (issue #130).
///
/// Before this landed, `zfa --version` answered `unknown command "--version"`
/// (exit 2) and `dart pub global run zuraffa_codegen:zfa --version` failed the
/// same way, so every script that probes a generator version broke. The command
/// prints the three-layer skew answer in one line:
///
/// ```text
/// zuraffa_codegen 8.0.0-dev.7
/// zuraffa_core 8.0.0-dev.5  zorphy 3.0.3
/// ```
///
/// With a foreign `zfa` first on `PATH`, stderr adds:
///
/// ```text
/// warn: `zfa` resolves to a different package (zuraffa 8.0.0-dev.1) at …
/// --> fix: deactivate the v7 generator …
/// ```
///
/// The bound `zuraffa_core` and `zorphy` versions are resolved from the
/// project's `.dart_tool/package_config.json`; an unreadable tree degrades each
/// to `unknown` rather than failing the probe.
///
/// The version block is stdout and stays machine-parseable. A `zfa` first on
/// `PATH` that belongs to ANOTHER package is named on stderr with the fix line,
/// because that is the one way this report can disagree with
/// `dart pub global list`: every global activation writes its executables into
/// the one shared `~/.pub-cache/bin`, so activating a second package that ships
/// `zfa` (a retired `zuraffa`) silently swaps the tool an operator runs — and
/// then `--version` answered another CLI's version with no hint at all
/// (issue #224).
library;

import 'dart:io';

import '../core/errors/zfa_misuse_error.dart';
import '../skew/package_config_reader.dart';
import '../skew/pubspec_reader.dart';
import '../version.dart';
import 'exit_protocol.dart';
import 'path_shadow.dart';
import 'zfa_command.dart';

/// Builds the `version` command.
///
/// [shadow] is the PATH-shadow probe (issue #224); when omitted the command
/// builds one from the live environment. The probe is advisory here — a shadow
/// is reported on stderr and the command still succeeds, so a script that reads
/// the version off stdout keeps working.
CliCommand versionCommand({PathShadow? shadow}) => CliCommand(
  name: 'version',
  usage: 'print the generator + bound layer versions',
  execute: (results, context) async {
    context.stdout.writeln(renderVersion(cwd: context.cwd));
    final finding = await (shadow ?? PathShadow()).detect();
    if (finding != null) {
      context.stderr
        ..writeln(PathShadow.warningFor(finding))
        ..writeln(PathShadow.fixLine(finding));
    }
    return ExitProtocol.success;
  },
);

/// The full version report, honouring an optional [cwd] for layer resolution.
String renderVersion({String? cwd}) {
  final bound = _boundVersions(cwd ?? Directory.current.path);
  final core = bound['zuraffa_core'] ?? 'unknown';
  final zorphy = bound['zorphy'] ?? 'unknown';
  return 'zuraffa_codegen $packageVersion\n'
      'zuraffa_core $core  zorphy $zorphy';
}

/// Resolves the bound layer versions from a project's package config via the
/// shared [ZfaPackageConfig]/[ZfaPubspec] readers (issue #2222): the readers
/// percent-decode relative `rootUri`s and parse the pubspec YAML, so a quoted
/// or commented version is read correctly and no line scanning happens.
Map<String, String> _boundVersions(String root) {
  final config = _loadConfig(root);
  if (config == null) return const <String, String>{};
  final resolved = <String, String>{};
  for (final name in const ['zuraffa_core', 'zorphy']) {
    final packageRoot = config.rootOf(name);
    if (packageRoot == null) continue;
    try {
      final version = ZfaPubspec.load(packageRoot).version;
      if (version != null) resolved[name] = version.toString();
    } on ZfaMisuseError {
      // A malformed layer pubspec is skipped; the report degrades to
      // 'unknown' rather than failing the probe (unchanged contract).
    } on FileSystemException {
      // Unreadable pubspec: skip, same soft-degrade as before.
    }
  }
  return resolved;
}

/// Loads [root]'s package config, or null when it cannot be read. The version
/// probe degrades to 'unknown' rather than failing (unchanged contract).
ZfaPackageConfig? _loadConfig(String root) {
  try {
    return ZfaPackageConfig.load(root);
  } on ZfaMisuseError {
    return null;
  } on FileSystemException {
    return null;
  }
}
