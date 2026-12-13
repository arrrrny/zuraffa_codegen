/// The versioned contract an external `zfa` plugin speaks.
///
/// A plugin is discovered through `zfa.yaml` and talks to the generator over
/// stdio JSON-RPC. The wire shape is pinned by [ZfaPluginContract]: a
/// `pluginApiVersion` the host checks before anything else, the plugin's own
/// id and version, and the [GeneratedFileSpec]s it contributes. A host that
/// reads an unknown `pluginApiVersion` refuses the plugin with a
/// [ZfaMisuseError] carrying a fix hint rather than mis-decoding the payload.
library;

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

/// Reads a [GeneratedFileSpec] from [json], refusing a malformed payload.
///
/// A missing or non-string `path`/`contents` throws a [ZfaMisuseError]
/// whose fix hint names the offending field, so an external plugin's bad
/// output is actionable rather than a bare [TypeError].
GeneratedFileSpec generatedFileSpecFromJson(Map<String, Object?> json) {
  try {
    return GeneratedFileSpec(
      path: json['path']! as String,
      contents: json['contents']! as String,
    );
  } on Object catch (error) {
    throw ZfaMisuseError(
      'generated file spec is malformed: $error',
      fixHint:
          'each generatedFiles entry must be an object with string "path" '
          'and "contents" fields (zuraffa_codegen pluginApiVersion '
          '$zfaPluginApiVersion)',
    );
  }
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
  try {
    final files = (json['generatedFiles']! as List)
        .cast<Map<String, Object?>>()
        .map(generatedFileSpecFromJson)
        .toList();
    return ZfaPluginContract(
      pluginId: json['pluginId']! as String,
      version: json['version']! as String,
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
