/// The versioned contract an external `zfa` plugin speaks.
///
/// A plugin is discovered through `zfa.yaml` and talks to the generator over
/// stdio JSON-RPC. The wire shape is pinned by [ZfaPluginContract]: a
/// `pluginApiVersion` the host checks before anything else, the plugin's own
/// id and version, and the [GeneratedFileSpec]s it contributes. A host that
/// reads an unknown `pluginApiVersion` refuses the plugin with a
/// [ZfaMisuseError] carrying a fix hint rather than mis-decoding the payload.
library;

import 'package:path/path.dart' as p;
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

part 'zfa_plugin_contract.zorphy.dart';

/// The only plugin API version this build speaks.
const int zfaPluginApiVersion = 1;

/// One file a plugin wants the generator to write.
///
/// The JSON form (`path` + `contents`) is the unit an external plugin
/// returns over the wire; the host stages it into a file operation.
@ZorphyValue()
class $GeneratedFileSpec {
  /// A file at [path] with [contents].
  const $GeneratedFileSpec({required this.path, required this.contents});

  /// The emitted file's package-relative path.
  final String path;

  /// The file's full text.
  final String contents;
}

/// The versioned contract between the generator host and one plugin.
@ZorphyValue()
class $ZfaPluginContract {
  /// A contract with [pluginId], [version] and the [generatedFiles] it emits.
  const $ZfaPluginContract({
    required this.pluginId,
    required this.version,
    this.generatedFiles = const [],
  });

  /// The plugin's stable id.
  final String pluginId;

  /// The plugin's own version string.
  final String version;

  /// The files the plugin contributes to a generation run.
  final List<GeneratedFileSpec> generatedFiles;
}

/// The external-plugin JSON spelling of [GeneratedFileSpec].
extension GeneratedFileSpecJson on GeneratedFileSpec {
  /// This spec as a JSON object.
  Map<String, Object?> toPluginJson() => {'path': path, 'contents': contents};
}

/// The path prefix that marks a Windows drive-absolute path (`C:`, `C:/`,
/// `C:\`).
final RegExp _drivePrefixPath = RegExp(r'^[A-Za-z]:(/|[\\]|$)');

/// Refuses [path] unless it is a non-empty, relative, POSIX-style path that
/// stays inside the package root.
///
/// Rejects an empty path, a leading `/`, a Windows drive prefix, a `\`
/// separator, and a path that normalizes to `.` / `..` or starts with `../`:
/// those are path-traversal shapes an external plugin must not contribute.
void _validateRelativePath(String path) {
  if (path.trim().isEmpty) {
    throw ZfaMisuseError(
      'generated file path is empty or whitespace-only',
      fixHint:
          'a generatedFiles path must be a non-empty relative path inside '
          'the package (e.g. "lib/features/foo.zfa.dart")',
    );
  }
  if (path.startsWith('/')) {
    throw ZfaMisuseError(
      'generated file path "$path" is absolute',
      fixHint:
          'a generatedFiles path must be relative to the package root '
          '(e.g. "lib/features/foo.zfa.dart"), not an absolute filesystem path',
    );
  }
  if (path.contains('\\')) {
    throw ZfaMisuseError(
      'generated file path "$path" contains a backslash',
      fixHint:
          'a generatedFiles path uses POSIX-style "/" separators; '
          'replace "\\" with "/"',
    );
  }
  if (_drivePrefixPath.hasMatch(path)) {
    throw ZfaMisuseError(
      'generated file path "$path" has a Windows drive prefix',
      fixHint:
          'a generatedFiles path must be relative and POSIX-style '
          '(no drive prefix such as "C:/")',
    );
  }
  final normalized = p.posix.normalize(path);
  if (normalized == '.' || normalized == '..' || normalized.startsWith('../')) {
    throw ZfaMisuseError(
      'generated file path "$path" escapes the package root',
      fixHint:
          'a generatedFiles path must stay inside the package '
          '(no ".." segment that climbs above the package root)',
    );
  }
}

/// Reads a [GeneratedFileSpec] from [json], refusing a malformed payload.
///
/// A missing or non-string `path`/`contents` throws a [ZfaMisuseError]
/// whose fix hint names the offending field, and a [path] that is empty,
/// absolute, drive-prefixed, backslash-separated, or escaping the package
/// root throws a [ZfaMisuseError] with a traversal-specific hint, so an
/// external plugin's bad output is actionable rather than a bare [TypeError]
/// or a write outside the package.
GeneratedFileSpec generatedFileSpecFromJson(Map<String, Object?> json) {
  final path = json['path'];
  final contents = json['contents'];
  if (path is! String || path.isEmpty) {
    throw ZfaMisuseError(
      'generated file spec has an empty or non-string "path"',
      fixHint:
          'each generatedFiles entry needs a non-empty string "path" that is '
          'a relative, POSIX-style path inside the package (no leading "/", '
          'no ".." segments, no backslashes)',
    );
  }
  if (contents is! String) {
    throw ZfaMisuseError(
      'generated file spec for "$path" has a non-string "contents"',
      fixHint:
          'each generatedFiles entry needs a string "contents" with '
          'the file text',
    );
  }
  _validateRelativePath(path);
  return GeneratedFileSpec(path: path, contents: contents);
}

/// The external-plugin JSON spelling of [ZfaPluginContract].
extension ZfaPluginContractJson on ZfaPluginContract {
  /// This contract as a JSON object, stamped with [zfaPluginApiVersion].
  Map<String, Object?> toPluginJson() => {
    'pluginApiVersion': zfaPluginApiVersion,
    'pluginId': pluginId,
    'version': version,
    'generatedFiles': generatedFiles.map((f) => f.toPluginJson()).toList(),
  };
}

/// Reads a [ZfaPluginContract] from [json], refusing an unknown version.
///
/// A mismatch throws a [ZfaMisuseError] whose fix hint names both the
/// host's version and the plugin's, so an operator knows which side to
/// upgrade.
ZfaPluginContract zfaPluginContractFromJson(Map<String, Object?> json) {
  final seen = json['pluginApiVersion'];
  if (seen != zfaPluginApiVersion) {
    throw ZfaMisuseError(
      'plugin "${json['pluginId']}" speaks pluginApiVersion $seen, but this '
      'host speaks $zfaPluginApiVersion',
      fixHint:
          'rebuild the plugin against zuraffa_codegen pluginApiVersion '
          '$zfaPluginApiVersion (plugin is on $seen)',
    );
  }
  final pluginId = json['pluginId'];
  final version = json['version'];
  if (pluginId is! String || pluginId.trim().isEmpty) {
    throw ZfaMisuseError(
      'plugin contract has an empty or non-string "pluginId"',
      fixHint:
          'a pluginApiVersion $zfaPluginApiVersion payload must carry a '
          'non-empty string "pluginId" identifying the plugin',
    );
  }
  if (version is! String || version.trim().isEmpty) {
    throw ZfaMisuseError(
      'plugin "${pluginId.trim()}" has an empty or non-string "version"',
      fixHint:
          'a pluginApiVersion $zfaPluginApiVersion payload must carry a '
          'non-empty string "version" for the plugin',
    );
  }
  try {
    final files = (json['generatedFiles']! as List)
        .cast<Map<String, Object?>>()
        .map(generatedFileSpecFromJson)
        .toList();
    return ZfaPluginContract(
      pluginId: pluginId,
      version: version,
      generatedFiles: files,
    );
  } on ZfaMisuseError {
    rethrow;
  } on Object catch (error) {
    throw ZfaMisuseError(
      'plugin payload is malformed: $error',
      fixHint:
          'a pluginApiVersion $zfaPluginApiVersion payload must carry string '
          '"pluginId" and "version" fields and a "generatedFiles" list '
          '(zuraffa_codegen)',
    );
  }
}
