/// The single definition of "the mutation gate is wired" (#2231).
///
/// The `ZFA019` federated audit and the `zfa doctor` check share this answer:
/// a mutation workflow is wired when it runs the gate in `mode: diff`, or in
/// `mode: sharded` with a committed `scope` manifest that exists and declares
/// the files to sweep. A sharded run without a manifest — or one whose
/// manifest is missing, unreadable, unclosed, or declares no files — is not
/// wired: the sweep would silently grade nothing.
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// The gap that keeps [workflow] unwired, or `null` when it is wired.
///
/// [workflow] is the parsed caller workflow; [root] is the repository root the
/// `scope` manifest path resolves against. A `null` workflow (missing or not a
/// YAML mapping) is unwired with the diff-mode gap, so a caller that cannot be
/// read fails closed like the diff path did.
String? mutationGateWiringGap(YamlMap? workflow, {required String root}) {
  if (workflow == null) return _diffModeGap;
  final modes = <String>{};
  final scopes = <String>{};
  _collectModesAndScopes(workflow, modes, scopes);
  if (modes.contains('diff')) return null;
  if (!modes.contains('sharded')) return _diffModeGap;
  for (final scope in scopes) {
    if (_declaresFiles(_readManifest(root, scope))) return null;
  }
  if (scopes.isEmpty) {
    return 'mode: sharded needs a scope manifest (scope: <path>)';
  }
  return 'mode: sharded needs a scope manifest that declares the files to '
      'sweep (${scopes.map((scope) => '"$scope"').join(', ')} not usable)';
}

const _diffModeGap = 'mode: diff';

/// Every `mode` and `scope` string value under [node], at any depth, so the
/// inputs are read from the AST and not the raw text: a commented-out
/// `# mode: diff` or `# scope:` cannot satisfy the check (#2086).
void _collectModesAndScopes(
  Object? node,
  Set<String> modes,
  Set<String> scopes,
) {
  if (node is YamlMap) {
    for (final entry in node.entries) {
      final key = '${entry.key}';
      final value = entry.value;
      if (key == 'mode' && value is String) modes.add(value);
      if (key == 'scope' && value is String) scopes.add(value);
      _collectModesAndScopes(value, modes, scopes);
    }
  } else if (node is YamlList) {
    for (final item in node) {
      _collectModesAndScopes(item, modes, scopes);
    }
  }
}

/// The manifest [scopePath] names, resolved against [root] (an absolute path
/// is used as given), or `null` when it cannot be read.
String? _readManifest(String root, String scopePath) {
  final path = p.isAbsolute(scopePath) ? scopePath : p.join(root, scopePath);
  try {
    return File(path).readAsStringSync();
  } on FileSystemException {
    return null;
  }
}

/// Whether [contents] is a usable scope manifest: it declares a closed
/// `<files>` section with at least one `<file>` entry. Comments are stripped
/// first so a commented-out entry cannot satisfy the check, and anything the
/// check cannot positively confirm — missing, unreadable, unclosed, or a
/// `<target>`-only manifest — is `false` (fail closed). The shape is the one
/// `--emit-shard-config` and the ratchet emit:
/// `<mutations version="1.2"><files><file>…</file></files><commands>…`.
bool _declaresFiles(String? contents) {
  if (contents == null) return false;
  final body = _stripComments(contents);
  final filesOpen = RegExp(r'<files\b[^>]*>').firstMatch(body);
  if (filesOpen == null) return false;
  final filesClose = body.indexOf('</files>', filesOpen.end);
  if (filesClose < 0) return false; // unclosed: malformed, fail closed
  return RegExp(r'<file\b').hasMatch(body.substring(filesOpen.end, filesClose));
}

/// Removes `<!-- … -->` comments so commented-out entries cannot satisfy the
/// manifest check.
String _stripComments(String contents) =>
    contents.replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');
