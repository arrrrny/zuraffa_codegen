/// The versioned contract an external `zfa` plugin speaks.
///
/// A plugin is discovered through `zfa.yaml` and talks to the generator over
/// stdio JSON-RPC. The wire shape is pinned by [ZfaPluginContract]: a
/// `pluginApiVersion` the host checks before anything else, the plugin's own
/// id and version, and the [GeneratedFileSpec]s it contributes. A host that
/// reads an unknown `pluginApiVersion` refuses the plugin with a
/// [ZfaMisuseError] carrying a fix hint rather than mis-decoding the payload.
library;

import 'package:zuraffa_codegen/src/core/errors/zfa_misuse_error.dart';

/// One file a plugin wants the generator to write.
///
/// The JSON form (`path` + `contents`) is the unit an external plugin
/// returns over the wire; the host stages it into a file operation.
class GeneratedFileSpec {
  /// A file at [path] with [contents].
  const GeneratedFileSpec({required this.path, required this.contents});

  /// The emitted file's package-relative path.
  final String path;

  /// The file's full text.
  final String contents;

  /// This spec as a JSON object.
  Map<String, Object?> toJson() => {'path': path, 'contents': contents};

  /// Reads a spec from [json], refusing a malformed payload.
  ///
  /// A missing or non-string `path`/`contents` throws a [ZfaMisuseError]
  /// whose fix hint names the offending field, so an external plugin's bad
  /// output is actionable rather than a bare [TypeError].
  factory GeneratedFileSpec.fromJson(Map<String, Object?> json) {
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
            '${ZfaPluginContract.pluginApiVersion})',
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      other is GeneratedFileSpec &&
      other.path == path &&
      other.contents == contents;

  @override
  int get hashCode => Object.hash(path, contents);
}

/// The versioned contract between the generator host and one plugin.
class ZfaPluginContract {
  /// A contract with [pluginId], [version] and the [generatedFiles] it emits.
  const ZfaPluginContract({
    required this.pluginId,
    required this.version,
    this.generatedFiles = const [],
  });

  /// The only plugin API version this build speaks.
  static const int pluginApiVersion = 1;

  /// The plugin's stable id.
  final String pluginId;

  /// The plugin's own version string.
  final String version;

  /// The files the plugin contributes to a generation run.
  final List<GeneratedFileSpec> generatedFiles;

  /// This contract as a JSON object, stamped with [pluginApiVersion].
  Map<String, Object?> toJson() => {
    'pluginApiVersion': pluginApiVersion,
    'pluginId': pluginId,
    'version': version,
    'generatedFiles': generatedFiles.map((f) => f.toJson()).toList(),
  };

  /// Reads a contract from [json], refusing an unknown `pluginApiVersion`.
  ///
  /// A mismatch throws a [ZfaMisuseError] whose fix hint names both the
  /// host's version and the plugin's, so an operator knows which side to
  /// upgrade.
  factory ZfaPluginContract.fromJson(Map<String, Object?> json) {
    final seen = json['pluginApiVersion'];
    if (seen != pluginApiVersion) {
      throw ZfaMisuseError(
        'plugin "${json['pluginId']}" speaks pluginApiVersion $seen, but this '
        'host speaks $pluginApiVersion',
        fixHint:
            'rebuild the plugin against zuraffa_codegen pluginApiVersion '
            '$pluginApiVersion (plugin is on $seen)',
      );
    }
    try {
      final files = (json['generatedFiles']! as List)
          .cast<Map<String, Object?>>()
          .map(GeneratedFileSpec.fromJson)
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
            'a pluginApiVersion $pluginApiVersion payload must carry string '
            '"pluginId" and "version" fields and a "generatedFiles" list '
            '(zuraffa_codegen)',
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      other is ZfaPluginContract &&
      other.pluginId == pluginId &&
      other.version == version &&
      _listEquals(other.generatedFiles, generatedFiles);

  @override
  int get hashCode =>
      Object.hash(pluginId, version, Object.hashAll(generatedFiles));

  static bool _listEquals(
    List<GeneratedFileSpec> a,
    List<GeneratedFileSpec> b,
  ) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
