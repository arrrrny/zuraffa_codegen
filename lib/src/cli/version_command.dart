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
/// The bound `zuraffa_core` and `zorphy` versions are resolved from the
/// project's `.dart_tool/package_config.json`; an unreadable tree degrades each
/// to `unknown` rather than failing the probe.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'cli_runner.dart';
import 'exit_protocol.dart';
import '../version.dart';

/// Builds the `version` command.
CliCommand versionCommand() => CliCommand(
  name: '--version',
  usage: 'print the generator + bound layer versions',
  run: (args, context) async {
    if (args.contains('--help') || args.contains('-h')) {
      context.stdout.writeln('usage: zfa --version | -v');
      context.stdout.writeln(
        'prints zuraffa_codegen plus the bound '
        'zuraffa_core and zorphy versions',
      );
      return ExitProtocol.success;
    }
    context.stdout.writeln(renderVersion(cwd: context.cwd));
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

/// Resolves the bound layer versions from a project's package config.
Map<String, String> _boundVersions(String root) {
  final config = File(p.join(root, '.dart_tool', 'package_config.json'));
  final resolved = <String, String>{};
  if (!config.existsSync()) return resolved;
  try {
    final decoded = jsonDecode(config.readAsStringSync());
    if (decoded is! Map) return resolved;
    final packages = decoded['packages'];
    if (packages is! List) return resolved;
    final configDir = p.dirname(config.absolute.path);
    for (final entry in packages) {
      if (entry is! Map) continue;
      final name = entry['name'];
      if (name != 'zuraffa_core' && name != 'zorphy') continue;
      final rootUri = entry['rootUri'];
      if (rootUri is! String) continue;
      final version = _readVersion(_resolveRoot(rootUri, configDir));
      if (version != null) resolved[name] = version;
    }
  } on Object {
    return resolved;
  }
  return resolved;
}

String _resolveRoot(String rootUri, String configDir) {
  if (rootUri.startsWith('file://')) {
    final path = Uri.file(
      Uri.decodeComponent(rootUri.substring('file://'.length)),
    ).toFilePath();
    return p.isAbsolute(path) ? path : p.join(configDir, path);
  }
  return p.isAbsolute(rootUri) ? rootUri : p.join(configDir, rootUri);
}

String? _readVersion(String packageRoot) {
  final pubspec = File(p.join(packageRoot, 'pubspec.yaml'));
  if (!pubspec.existsSync()) return null;
  try {
    for (final line in pubspec.readAsStringSync().split('\n')) {
      // Only the top-level `version:` key (no leading indentation) is the
      // package's own version; a nested `version:` under a `dependencies:`
      // block is a constraint and must not be mistaken for it.
      if (line.isEmpty || line[0] == ' ' || line[0] == '\t') continue;
      if (!line.startsWith('version:')) continue;
      final value = trimmedVersion(line.substring('version:'.length));
      if (value.isNotEmpty) return value;
    }
  } on IOException {
    return null;
  }
  return null;
}

/// Trims a `version:` value and strips a single pair of surrounding quotes
/// (`version: "1.2.3"` → `1.2.3`, `version: '1.2.3'` → `1.2.3`).
String trimmedVersion(String raw) {
  var value = raw.trim();
  if (value.length >= 2) {
    final first = value[0];
    final last = value[value.length - 1];
    if ((first == '"' && last == '"') || (first == "'" && last == "'")) {
      value = value.substring(1, value.length - 1).trim();
    }
  }
  return value;
}
